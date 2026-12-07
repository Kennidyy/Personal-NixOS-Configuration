return {
  { "LazyVim/LazyVim", opts = { colorscheme = "catppuccin-mocha" } },
  {
    "catppuccin/nvim",
    name = "catppuccin",
    opts = {
      flavour = "mocha",
      color_overrides = { mocha = { base = "#13151d", mantle = "#10121a", crust = "#0b0d14" } },
      integrations = { snacks = { enabled = true } },
    },
  },
  { "folke/tokyonight.nvim", opts = { style = "night", styles = { comments = { italic = true } } } },
  { "rebelot/kanagawa.nvim", lazy = true, opts = { theme = "dragon", dimInactive = true } },
  { "rose-pine/neovim", name = "rose-pine", lazy = true, opts = { variant = "moon" } },
  { "ellisonleao/gruvbox.nvim", lazy = true, opts = { contrast = "hard" } },
  { "EdenEast/nightfox.nvim", lazy = true, opts = { options = { styles = { comments = "italic" } } } },
  { "nvim-mini/mini.base16", lazy = true },
}
