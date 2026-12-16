-- Language servers use Neovim's built-in client (vim.lsp.config / vim.lsp.enable).
-- nvim-lspconfig only supplies the default server configs; mason installs the
-- binaries and mason-lspconfig enables every server mason has installed.
-- Add a server: :Mason, or append it to ensure_installed below.
return {
  {
    "mason-org/mason-lspconfig.nvim",
    event = { "BufReadPre", "BufNewFile" },
    dependencies = {
      { "mason-org/mason.nvim", opts = {} },
      "neovim/nvim-lspconfig",
    },
    opts = {
      ensure_installed = { "lua_ls", "kotlin_lsp" } -- bashls needs node,
    },
    config = function(_, opts)
      vim.api.nvim_create_autocmd("LspAttach", {
        group = vim.api.nvim_create_augroup("user_lsp", { clear = true }),
        callback = function(args)
          local map = function(lhs, rhs, desc)
            vim.keymap.set("n", lhs, rhs, { buffer = args.buf, desc = desc })
          end
          map("gd", vim.lsp.buf.definition, "Go to definition")
          map("gD", vim.lsp.buf.declaration, "Go to declaration")
          map("<leader>f", function() vim.lsp.buf.format({ async = true }) end, "Format buffer")
          map("<leader>h", vim.lsp.buf.hover, "Hover")
          map("<leader>H", vim.lsp.buf.signature_help, "Signature help")
          map("<leader>c", vim.lsp.buf.code_action, "Code action")
          map("<leader>r", vim.lsp.buf.rename, "Rename")
          map("<leader>R", vim.lsp.buf.references, "References")
        end,
      })
      require("mason-lspconfig").setup(opts)
      -- Swift: sourcekit-lsp ships with Xcode and the Command Line Tools, not mason
      vim.lsp.enable("sourcekit")
    end,
  },
  {
    -- completion, docs and types for the Neovim Lua API when editing this config
    "folke/lazydev.nvim",
    ft = "lua",
    opts = { library = { { path = "${3rd}/luv/library", words = { "vim%.uv" } } } },
  },
}
