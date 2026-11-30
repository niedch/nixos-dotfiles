local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.loop.fs_stat(lazypath) then
	vim.fn.system({
		"git",
		"clone",
		"--filter=blob:none",
		"https://github.com/folke/lazy.nvim.git",
		"--branch=stable", -- latest stable release
		lazypath,
	})
end
vim.opt.rtp:prepend(lazypath)

-- Store-backed config directory, exported by the nvim wrapper.
local conf = os.getenv("NVIM_CONF")

vim.g.has_lsp = vim.loop.fs_stat(vim.fn.expand("$HOME/.config/nvim-lsp-enabled")) ~= nil

local plugins = { { import = "nic.plugins" } }
if vim.g.has_lsp then
	table.insert(plugins, { import = "nic.plugins.lsp" })
end

require("lazy").setup(plugins, {
	lockfile = vim.fn.expand("~/Projects/nixos-dotfiles/flake-modules/home/nvim/nvim-config/lazy-lock.json"),
	change_detection = {
		notify = false,
	},
  performance = {
    rtp = {
      -- Keep the store config dir (and its after/) on the runtimepath even
      -- though lazy.nvim resets rtp to stdpath("config") at startup.
      paths = conf and { conf, conf .. "/after" } or {},
      -- disable some rtp plugins
      disabled_plugins = {
        "gzip",
        -- "matchit",
        -- "matchparen",
        -- "netrwPlugin",
        "tarPlugin",
        "tohtml",
        "tutor",
        "zipPlugin",
      },
    },
  },
})
