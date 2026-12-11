-- General keymaps. LSP keymaps are set in plugins/lsp.lua when a server attaches.
-- Neovim's defaults already cover: gcc/gc (comment), grn (rename), gra (code action),
-- grr (references), gri (implementation), K (hover), [d ]d (diagnostics).
local map = vim.keymap.set

map("", "<C-z>", "<Nop>")                      -- never suspend nvim
map({ "n", "i", "v" }, "<C-z>", "<Cmd>w<CR><Esc>", { desc = "Write buffer" })
map("n", "<A-d>", "<Cmd>bdelete<CR>", { desc = "Delete buffer" })

-- keep the cursor centered when jumping between matches
map("n", "n", "nzz")
map("n", "N", "Nzz")

-- tabs and buffers
map("n", "<A-h>", "<Cmd>tabprevious<CR>", { desc = "Previous tab" })
map("n", "<A-l>", "<Cmd>tabnext<CR>", { desc = "Next tab" })
map("n", "<A-j>", "<Cmd>bprevious<CR>", { desc = "Previous buffer" })
map("n", "<A-k>", "<Cmd>bnext<CR>", { desc = "Next buffer" })

-- windows
map("n", "<C-h>", "<C-w>h")
map("n", "<C-j>", "<C-w>j")
map("n", "<C-k>", "<C-w>k")
map("n", "<C-l>", "<C-w>l")
map("t", "<C-h>", [[<C-\><C-n><C-w>h]])
map("t", "<C-j>", [[<C-\><C-n><C-w>j]])
map("t", "<C-k>", [[<C-\><C-n><C-w>k]])
map("t", "<C-l>", [[<C-\><C-n><C-w>l]])
map("n", "<C-Up>", "<Cmd>resize +2<CR>")
map("n", "<C-Down>", "<Cmd>resize -2<CR>")
map("n", "<C-Left>", "<Cmd>vertical resize +2<CR>")
map("n", "<C-Right>", "<Cmd>vertical resize -2<CR>")

-- visual mode
map("x", "p", [["_dP]], { desc = "Paste without yanking the selection" })
map("x", "<", "<gv")
map("x", ">", ">gv")
map("x", "<A-j>", ":move '>+1<CR>gv=gv", { silent = true, desc = "Move selection down" })
map("x", "<A-k>", ":move '<-2<CR>gv=gv", { silent = true, desc = "Move selection up" })

-- diagnostics
map("n", "<leader>q", vim.diagnostic.setloclist, { desc = "Diagnostics to loclist" })
map("n", "<leader>k", vim.diagnostic.open_float, { desc = "Line diagnostics" })
