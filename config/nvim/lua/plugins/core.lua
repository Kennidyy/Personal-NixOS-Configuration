return {
  { "mason-org/mason.nvim", enabled = false },
  { "mason-org/mason-lspconfig.nvim", enabled = false },
  {
    "nvim-treesitter/nvim-treesitter",
    opts = function(_, opts)
      opts.ensure_installed = {}
      opts.install_dir = vim.g.nix_treesitter_directory
    end,
  },
  {
    "saghen/blink.cmp",
    opts = { fuzzy = { implementation = "lua" } },
  },
  {
    "neovim/nvim-lspconfig",
    opts = {
      servers = {
        nixd = {},
        ts_ls = {},
      },
    },
  },
}
