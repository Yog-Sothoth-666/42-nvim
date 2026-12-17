-- [[ 42 Settings! ]]--

-- NOTE: If you are from 42, **you might want to edit these** :)
--
-- 42 Global Variables.
vim.g.user42 = 'ykhaldou'
vim.g.mail42 = 'ykhaldou@student.1337.ma'

require("config.42.norminette").setup({
	runOnSave = true,
	maxErrorsToShow = 15,
	-- NOTE: Edit this to true if you want integrated Normiette!
	-- Make sure to have it installed first (eg. with pip)
	active = true,
})

-- The plugin's own :Header42 reads git's user.email and rejects long addresses.
-- Point it to :Stdheader, which uses user42 and mail42 from above.
vim.api.nvim_create_user_command('Header42', 'Stdheader', { force = true })
