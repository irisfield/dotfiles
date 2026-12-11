-- Neovim 0.12+ configuration
-- Layout:
--   lua/options.lua   editor options
--   lua/keymaps.lua   general keymaps (LSP keymaps live in plugins/lsp.lua)
--   lua/autocmds.lua  autocommands
--   lua/plugins/*.lua plugin specs, loaded by lazy.nvim

vim.g.mapleader = " "
vim.g.maplocalleader = " "

require("options")
require("keymaps")
require("autocmds")

-- bootstrap lazy.nvim
local lazypath = vim.fn.stdpath("data") .. "/lazy/lazy.nvim"
if not vim.uv.fs_stat(lazypath) then
  local out = vim.fn.system({
    "git", "clone", "--filter=blob:none", "--branch=stable",
    "https://github.com/folke/lazy.nvim.git", lazypath,
  })
  if vim.v.shell_error ~= 0 then
    vim.api.nvim_echo({ { "Failed to clone lazy.nvim:\n" .. out, "ErrorMsg" } }, true, {})
    return
  end
end
vim.opt.rtp:prepend(lazypath)

require("lazy").setup("plugins", {
  install = { colorscheme = { "tokyonight-night", "habamax" } },
  checker = { enabled = false },
  change_detection = { notify = false },
  ui = { border = "rounded", size = { width = 0.9, height = 0.9 } },
  performance = {
    rtp = {
      -- only plugins with a replacement here; leave ftplugin/syntax/matchparen alone
      disabled_plugins = { "gzip", "tarPlugin", "tohtml", "tutor", "zipPlugin" },
    },
  },
})
