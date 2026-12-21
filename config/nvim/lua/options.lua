-- See :h option-list
local opt = vim.opt

-- editing
opt.clipboard = "unnamedplus"  -- use the system clipboard
opt.expandtab = true           -- spaces instead of tabs
opt.tabstop = 2
opt.shiftwidth = 2
opt.smartindent = true
opt.undofile = true            -- persistent undo (stored in stdpath("state"))
opt.swapfile = false
opt.fileformat = "unix"        -- line ending for every file; autocmds.lua converts others on save
opt.fileformats = "unix,dos"   -- detect CRLF when reading, so it can be converted
opt.mouse = "a"
opt.whichwrap:append("<,>,[,],h,l") -- move across line ends
opt.formatoptions:append("M1") -- no space when joining multibyte, no break after 1-letter words
opt.iskeyword:append("-")      -- dash-separated-words are one word
opt.iskeyword:remove("_")      -- underscore_separated words are separate

-- search
opt.ignorecase = true
opt.smartcase = true
opt.hlsearch = false
opt.inccommand = "split"

-- display
opt.number = true
opt.relativenumber = true
opt.numberwidth = 4
opt.cursorline = true
opt.signcolumn = "yes"
opt.wrap = false
opt.scrolloff = 8
opt.sidescrolloff = 8
opt.list = true
opt.listchars = { tab = "‣ˑ", trail = "·", nbsp = "␣" }
opt.conceallevel = 0
opt.termguicolors = true
opt.laststatus = 3             -- one global statusline
opt.showmode = false           -- lualine shows the mode
opt.winborder = "rounded"      -- borders on floating windows
opt.pumheight = 10
opt.splitbelow = true
opt.splitright = true
opt.shortmess:append("cI")     -- no completion messages, no intro screen

-- timing
opt.timeoutlen = 500
opt.updatetime = 200

-- diagnostics
vim.diagnostic.config({
  severity_sort = true,
  virtual_text = { spacing = 2, source = "if_many" },
  float = { source = "if_many" },
})

-- skip remote-plugin providers that are never used
for _, provider in ipairs({ "node", "perl", "ruby", "python3" }) do
  vim.g["loaded_" .. provider .. "_provider"] = 0
end
