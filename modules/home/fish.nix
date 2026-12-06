{ ... }:

{
  xdg.configFile."fish/conf.d/00-nixos-greeting.fish".text = ''
    if status is-interactive
        set -g fish_greeting ""
    end
  '';
}
