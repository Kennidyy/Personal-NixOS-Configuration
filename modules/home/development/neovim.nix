{ pkgs, lib, ... }:

let
  plugins = with pkgs.vimPlugins; {
    LazyVim = LazyVim;
    "lazy.nvim" = lazy-nvim;
    "snacks.nvim" = snacks-nvim;
    "mini.pairs" = mini-pairs;
    "ts-comments.nvim" = ts-comments-nvim;
    "mini.ai" = mini-ai;
    "lazydev.nvim" = lazydev-nvim;
    "bufferline.nvim" = bufferline-nvim;
    "lualine.nvim" = lualine-nvim;
    "noice.nvim" = noice-nvim;
    "mini.icons" = mini-icons;
    "nui.nvim" = nui-nvim;
    "conform.nvim" = conform-nvim;
    "nvim-lint" = nvim-lint;
    "nvim-treesitter" = nvim-treesitter;
    "nvim-treesitter-textobjects" = nvim-treesitter-textobjects;
    "nvim-ts-autotag" = nvim-ts-autotag;
    "nvim-lspconfig" = nvim-lspconfig;
    "grug-far.nvim" = grug-far-nvim;
    "flash.nvim" = flash-nvim;
    "which-key.nvim" = which-key-nvim;
    "gitsigns.nvim" = gitsigns-nvim;
    "trouble.nvim" = trouble-nvim;
    "todo-comments.nvim" = todo-comments-nvim;
    "persistence.nvim" = persistence-nvim;
    "plenary.nvim" = plenary-nvim;
    "tokyonight.nvim" = tokyonight-nvim;
    catppuccin = catppuccin-nvim;
    "blink.cmp" = blink-cmp;
    friendly-snippets = friendly-snippets;
    "kanagawa.nvim" = kanagawa-nvim;
    "rose-pine" = rose-pine;
    "gruvbox.nvim" = gruvbox-nvim;
    "nightfox.nvim" = nightfox-nvim;
    "mini.base16" = mini-base16;
  };
  pluginDirectory = pkgs.linkFarm "lazyvim-plugins" (
    lib.mapAttrsToList (name: path: { inherit name path; }) plugins
  );
  treesitter = pkgs.vimPlugins.nvim-treesitter.withPlugins (p: with p; [
    bash c diff html javascript jsdoc json lua luadoc luap markdown markdown_inline
    printf python query regex toml tsx typescript vim vimdoc xml yaml nix
  ]);
  parserDirectory = pkgs.symlinkJoin {
    name = "lazyvim-treesitter-parsers";
    paths = treesitter.dependencies;
  };
in
{
  programs.neovim = {
    enable = true;
    extraPackages = with pkgs; [
      git ripgrep fd lua-language-server stylua shfmt nixd
      typescript-language-server
    ];
    initLua = ''
      vim.g.mapleader = " "
      vim.g.maplocalleader = "\\"
      vim.g.lazyvim_picker = "snacks"
      vim.g.lazyvim_cmp = "blink.cmp"
      vim.g.lazyvim_json = vim.fn.stdpath("state") .. "/lazyvim.json"
      vim.fn.mkdir(vim.fn.stdpath("state"), "p")
      vim.opt.rtp:prepend("${plugins."lazy.nvim"}")
      vim.opt.rtp:prepend("${plugins.LazyVim}")
      vim.opt.rtp:append("${parserDirectory}")
      vim.g.nix_treesitter_directory = "${parserDirectory}"
      require("lazy").setup({
        spec = {
          { "LazyVim/LazyVim", import = "lazyvim.plugins" },
          { import = "plugins" },
        },
        dev = { path = "${pluginDirectory}", patterns = { "" }, fallback = false },
        install = { missing = false },
        checker = { enabled = false },
        change_detection = { enabled = false },
        rocks = { enabled = false },
        pkg = { enabled = false },
        local_spec = false,
        lockfile = vim.fn.stdpath("state") .. "/lazy-lock.json",
        performance = { rtp = { reset = false } },
      })
    '';
  };

  xdg.configFile."nvim/lua/plugins".source = ../../../config/nvim/lua/plugins;
  xdg.configFile."nvim/colors".source = ../../../config/nvim/colors;
}
