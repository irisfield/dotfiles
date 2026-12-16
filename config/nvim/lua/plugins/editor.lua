return {
  {
    -- main branch: needs the tree-sitter CLI (brew install tree-sitter-cli)
    "nvim-treesitter/nvim-treesitter",
    branch = "main",
    lazy = false, -- does not support lazy-loading
    build = ":TSUpdate",
    config = function()
      local parsers = { "bash", "lua", "python", "rust", "markdown", "markdown_inline", "toml", "yaml", "json",
        "swift", "kotlin" }
      -- the swift parser is generated from its grammar: use tree-sitter's built-in
      -- JavaScript runtime instead of node
      vim.env.TREE_SITTER_JS_RUNTIME = "native"
      if vim.fn.executable("tree-sitter") == 1 then
        require("nvim-treesitter").install(parsers)
      else
        vim.notify_once("tree-sitter CLI missing: brew install tree-sitter-cli", vim.log.levels.WARN)
      end
      vim.api.nvim_create_autocmd("FileType", {
        group = vim.api.nvim_create_augroup("user_treesitter", { clear = true }),
        callback = function(args)
          -- start highlighting and indenting wherever a parser is available
          if pcall(vim.treesitter.start, args.buf) then
            vim.bo[args.buf].indentexpr = "v:lua.require'nvim-treesitter'.indentexpr()"
          end
        end,
      })
    end,
  },
  {
    "nvim-telescope/telescope.nvim",
    cmd = "Telescope",
    dependencies = { "nvim-lua/plenary.nvim" },
    keys = {
      { "<leader>t", "<Cmd>Telescope find_files<CR>", desc = "Find files" },
      { "<leader>T", "<Cmd>Telescope live_grep<CR>", desc = "Grep" },
      { "<leader>b", "<Cmd>Telescope buffers<CR>", desc = "Buffers" },
      { "<leader>?", "<Cmd>Telescope help_tags<CR>", desc = "Help" },
    },
    opts = {},
  },
  {
    "echasnovski/mini.pairs",
    event = "InsertEnter",
    opts = {},
  },
  {
    -- Edit a directory as a buffer: rename, move, create and delete files by
    -- editing lines, then :w (asks for confirmation). Opened by `vv` and <leader>e.
    "stevearc/oil.nvim",
    lazy = false, -- also opens for `nvim <dir>`, so it must load at startup
    dependencies = { "nvim-tree/nvim-web-devicons" },
    keys = {
      { "<leader>e", "<Cmd>Oil<CR>", desc = "Edit the directory of the current file" },
    },
    opts = {
      view_options = { show_hidden = true },
    },
  },
}
