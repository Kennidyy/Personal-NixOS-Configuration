{ pkgs, ... }:

let
  prettierFormatter = {
    external = {
      command = "prettier";
      arguments = [
        "--stdin-filepath"
        "{buffer_path}"
      ];
    };
  };
in

{
  programs.zed-editor = {
    enable = true;

    # Zed uses extension names from its own registry, not VS Code identifiers.
    extensions = [
      "agnix"
      "bookmark"
      "catppuccin"
      "cspell"
      "docker-compose"
      "dockerfile"
      "editorconfig"
      "github-actions"
      "i18n-lens-language-server"
      "import-cost-lsp"
      "markdownlint"
      "material-icon-theme"
      "mermaid"
      "nix"
      "openapi-lsp"
      "postgres-language-server"
      "prisma"
      "react-snippets-es7"
      "sql"
      "toml"
      "vitest-snippets"
      "yayamlls"
    ];

    userSettings.languages = {
      CSS.formatter = prettierFormatter;
      HTML.formatter = prettierFormatter;
      JavaScript.formatter = prettierFormatter;
      JSON.formatter = prettierFormatter;
      JSONC.formatter = prettierFormatter;
      Markdown.formatter = prettierFormatter;
      Nix = {
        formatter.external = {
          command = "nixfmt";
          arguments = [ ];
        };
        language_servers = [ "nixd" ];
      };
      TSX.formatter = prettierFormatter;
      TypeScript.formatter = prettierFormatter;
      YAML.formatter = prettierFormatter;
    };

    extraPackages = with pkgs; [
      dockerfile-language-server
      eslint
      nixd
      nixfmt
      postgres-language-server
      prettier
      sqls
      tailwindcss-language-server
      yaml-language-server
    ];
  };
}
