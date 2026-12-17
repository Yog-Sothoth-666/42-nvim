-- [[ Norminette diagnostics ]]--
-- Runs norminette on C files and shows its errors as diagnostics.
-- Uses norminette's JSON output, so no color codes end up in the messages.

local M = {}

local ns = vim.api.nvim_create_namespace("42norme")
local opts = { runOnSave = true, maxErrorsToShow = nil }
local enabled = true

local function run(bufnr)
	if not enabled or not vim.api.nvim_buf_is_valid(bufnr) then
		return
	end
	local file = vim.api.nvim_buf_get_name(bufnr)
	if file == "" or vim.fn.filereadable(file) == 0 then
		return
	end
	vim.system({ "norminette", "-f", "json", file }, { text = true }, function(res)
		local ok, data = pcall(vim.json.decode, res.stdout or "")
		vim.schedule(function()
			if not enabled or not vim.api.nvim_buf_is_valid(bufnr) then
				return
			end
			if not ok or type(data) ~= "table" or not data.files then
				return
			end
			local diagnostics = {}
			for _, f in ipairs(data.files) do
				for _, err in ipairs(f.errors or {}) do
					if opts.maxErrorsToShow and #diagnostics >= opts.maxErrorsToShow then
						break
					end
					local hl = (err.highlights or {})[1] or {}
					local lnum = math.max((hl.lineno or 1) - 1, 0)
					local col = math.max((hl.column or 1) - 1, 0)
					table.insert(diagnostics, {
						lnum = lnum,
						col = col,
						end_col = col + (type(hl.length) == "number" and hl.length or 1),
						message = err.text,
						code = err.name,
						source = "norminette",
						severity = err.level == "Notice" and vim.diagnostic.severity.WARN
							or vim.diagnostic.severity.ERROR,
					})
				end
			end
			vim.diagnostic.set(ns, bufnr, diagnostics)
		end)
	end)
end

function M.enable()
	enabled = true
	vim.diagnostic.enable(true, { ns_id = ns })
	for _, buf in ipairs(vim.api.nvim_list_bufs()) do
		if vim.api.nvim_buf_is_loaded(buf) and vim.bo[buf].filetype:match("^c") then
			run(buf)
		end
	end
end

function M.disable()
	enabled = false
	vim.diagnostic.reset(ns)
end

function M.toggle()
	if enabled then
		M.disable()
	else
		M.enable()
	end
	vim.notify("Norminette " .. (enabled and "enabled" or "disabled"))
end

function M.setup(args)
	args = args or {}
	if args.active == false then
		return
	end
	if args.runOnSave == false then
		opts.runOnSave = false
	end
	opts.maxErrorsToShow = args.maxErrorsToShow

	local events = { "BufEnter" }
	if opts.runOnSave then
		table.insert(events, "BufWritePost")
	end
	vim.api.nvim_create_autocmd(events, {
		group = vim.api.nvim_create_augroup("Norminette42", { clear = true }),
		pattern = { "*.c", "*.h" },
		callback = function(ev)
			run(ev.buf)
		end,
	})

	vim.api.nvim_create_user_command("NorminetteEnable", M.enable, { force = true })
	vim.api.nvim_create_user_command("NorminetteDisable", M.disable, { force = true })
	vim.api.nvim_create_user_command("NorminetteToggle", M.toggle, { force = true })
	vim.keymap.set("n", "<leader>tn", M.toggle, { desc = "[T]oggle [N]orminette" })
end

return M
