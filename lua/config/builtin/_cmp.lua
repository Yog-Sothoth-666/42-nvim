-- [[ Configure nvim-cmp ]]--
-- See `:help cmp`
local cmp = require 'cmp'
local luasnip = require 'luasnip'
require('luasnip.loaders.from_vscode').lazy_load()
luasnip.config.setup {}

-- nvim-cmp's docs popup still calls vim.lsp.util.stylize_markdown(), which is
-- deprecated and gets removed in Neovim 0.14. Replace it with a treesitter version.
-- Can be dropped once nvim-cmp stops using it.
---@diagnostic disable-next-line: duplicate-set-field
vim.lsp.util.stylize_markdown = function(bufnr, contents, opts)
	local lines = vim.split(table.concat(contents, '\n'), '\n', { trimempty = true })
	-- Draw `---` separators as a full-width divider
	local width = vim.lsp.util._make_floating_popup_size(lines, opts)
	for i, line in ipairs(lines) do
		if line:match '^%-%-%-+%s*$' then
			lines[i] = string.rep('─', width)
		end
	end
	vim.api.nvim_buf_set_lines(bufnr, 0, -1, false, lines)
	vim.treesitter.start(bufnr, 'markdown')
	return lines
end

cmp.setup {
	snippet = {
		expand = function(args)
			luasnip.lsp_expand(args.body)
		end,
	},
	mapping = cmp.mapping.preset.insert {
		['<C-n>'] = cmp.mapping.select_next_item(),
		['<C-p>'] = cmp.mapping.select_prev_item(),
		['<C-d>'] = cmp.mapping.scroll_docs(-4),
		['<C-f>'] = cmp.mapping.scroll_docs(4),
		['<C-Space>'] = cmp.mapping.complete {},
		['<CR>'] = cmp.mapping.confirm {
			behavior = cmp.ConfirmBehavior.insert,
			select = false,
		},
		['<S-Tab>'] = cmp.mapping(function(fallback)
			if cmp.visible() then
				cmp.select_next_item()
			elseif luasnip.expand_or_locally_jumpable() then
				luasnip.expand_or_jump()
			else
				fallback()
			end
		end, { 'i', 's' }),
	},
	sources = {
		{ name = 'nvim_lsp' },
		{ name = 'luasnip' },
	},
}
