local function verify()
  assert(vim.v.errmsg == "", vim.v.errmsg)
  assert(vim.g.colors_name == "catppuccin-mocha", "Unexpected default theme")

  for name, plugin in pairs(require("lazy.core.config").plugins) do
    assert(plugin.dir:match("^/nix/store/"), name .. " is not managed by Nix")
    assert(vim.uv.fs_stat(plugin.dir), name .. " is missing")
  end

  local themes = {
    ["catppuccin-mocha"] = "catppuccin-mocha",
    ["tokyonight-night"] = "tokyonight-night",
    ["kanagawa-dragon"] = "kanagawa",
    ["rose-pine-moon"] = "rose-pine",
    gruvbox = "gruvbox",
    nightfox = "nightfox",
    obsidian = "obsidian",
    aurora = "aurora",
    ember = "ember",
  }
  for theme, expected in pairs(themes) do
    vim.cmd.colorscheme(theme)
    assert(vim.g.colors_name == expected, "Failed to load " .. theme)
  end

  require("lazy").load({ plugins = { "nvim-treesitter", "nvim-lspconfig", "blink.cmp" } })
  for _, lang in ipairs({ "lua", "nix", "typescript" }) do
    assert(LazyVim.treesitter.have(lang, "highlights"), "Missing queries for " .. lang)
    assert(vim.treesitter.language.add(lang), "Missing parser for " .. lang)
  end
  for _, executable in ipairs({ "lua-language-server", "nixd", "typescript-language-server" }) do
    assert(vim.fn.executable(executable) == 1, "Missing " .. executable)
  end
  assert(require("blink.cmp"))
  assert(vim.v.errmsg == "", vim.v.errmsg)
end

local ok, err = pcall(verify)
if not ok then
  io.stderr:write(tostring(err) .. "\n")
  vim.cmd.cquit()
else
  print("LazyVim smoke test passed")
  vim.cmd.qa({ bang = true })
end
