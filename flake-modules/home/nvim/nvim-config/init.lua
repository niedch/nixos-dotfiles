require("nic.core.options")
require("nic.core.keymaps")
require("nic.lazy")

vim.g.lazyvim_check_order = false
-- Matugen generates the theme to Neovim's state dir (outside ~/.config/nvim,
-- which is a read-only Nix symlink tree). See flake-modules/home/dux/matugen.
local matugen_path = vim.fn.stdpath("state") .. "/matugen.lua"

-- Re-fire ColorScheme so after/plugin/transparency.lua re-strips backgrounds
-- (dofile below does not emit the ColorScheme event on its own).
local function apply_transparency()
	vim.cmd("doautocmd ColorScheme")
end

local function source_matugen()
	if vim.loop.fs_stat(matugen_path) then
		dofile(matugen_path)
	else
		-- Fallback until matugen has generated a theme at least once.
		vim.cmd.colorscheme("koyanagi")
	end
end

local function reload_theme()
	source_matugen()
	apply_transparency()
end

-- matugen's post_hook sends SIGUSR1 after regenerating the theme.
vim.api.nvim_create_autocmd("Signal", {
	pattern = "SIGUSR1",
	callback = reload_theme,
})

reload_theme()
