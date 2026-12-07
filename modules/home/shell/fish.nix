{ ... }:

{
  programs.fish = {
    enable = true;
    # NixOS already supplies system completions for the login shell.
    generateCompletions = false;
  };

  xdg.configFile."fish/conf.d/00-nixos-greeting.fish".text = ''
    if status is-interactive
        set -g fish_greeting ""
    end
  '';
}
