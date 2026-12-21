local group = vim.api.nvim_create_augroup("user", { clear = true })
local autocmd = vim.api.nvim_create_autocmd

autocmd("TextYankPost", {
  group = group,
  desc = "Highlight yanked text",
  callback = function() vim.hl.hl_op({ higroup = "Visual", timeout = 180 }) end,
})

autocmd("BufWritePre", {
  group = group,
  desc = "Convert line endings to the configured fileformat",
  callback = function(args)
    local bo = vim.bo[args.buf]
    if bo.binary or not bo.modifiable then return end
    if bo.fileformat ~= vim.go.fileformat then bo.fileformat = vim.go.fileformat end
    -- a file that mixes CRLF and LF is read as unix, with a literal CR left on the CRLF lines
    if bo.filetype == "diff" then return end -- there the CR belongs to the patched file
    local view = vim.fn.winsaveview()
    vim.cmd([[keepjumps keeppatterns silent! %s/\r\+$//e]])
    vim.fn.winrestview(view)
  end,
})

autocmd("BufWritePre", {
  group = group,
  desc = "Strip trailing whitespace and trailing blank lines",
  callback = function(args)
    if vim.tbl_contains({ "markdown", "diff" }, vim.bo[args.buf].filetype) then return end
    local view = vim.fn.winsaveview()
    vim.cmd([[keepjumps keeppatterns silent! %s/\s\+$//e]])
    vim.cmd([[keepjumps keeppatterns silent! %s/\n\+\%$//e]])
    vim.fn.winrestview(view)
  end,
})

autocmd("BufReadPost", {
  group = group,
  desc = "Return to the last cursor position",
  callback = function(args)
    local mark = vim.api.nvim_buf_get_mark(args.buf, '"')
    if mark[1] > 0 and mark[1] <= vim.api.nvim_buf_line_count(args.buf) then
      pcall(vim.api.nvim_win_set_cursor, 0, mark)
    end
  end,
})

autocmd("VimResized", {
  group = group,
  desc = "Equalize splits when the terminal resizes",
  command = "tabdo wincmd =",
})
