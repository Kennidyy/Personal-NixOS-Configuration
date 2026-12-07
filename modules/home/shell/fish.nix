{ pkgs, ... }:

{
  programs.fish = {
    enable = true;
    # NixOS already supplies system completions for the login shell.
    generateCompletions = false;

    shellAbbrs = {
      g = "git";
      gst = "git status --short --branch";
      ga = "git add";
      gc = "git commit";
      gp = "git push";
      l = "eza --group-directories-first";
      rbs = "sudo $HOME/Nixos-Config/scripts/rebuild.sh switch --cores 0";
      rbss = "$HOME/Nixos-Config/scripts/deploy-secondary.sh switch --cores 0";
      fullrbs = "sudo $HOME/Nixos-Config/scripts/rebuild.sh main switch --cores 0; and $HOME/Nixos-Config/scripts/deploy-secondary.sh switch --cores 0";
      rmv = "$HOME/Nixos-Config/scripts/start-remote-monitor.sh";
      icat = "kitten icat";
      mpv-kitty = "mpv --profile=sw-fast --vo=kitty --vo-kitty-use-shm=yes --really-quiet";
      ranger =  "ranger & disown; exit";
      zed = "zeditor & disown; exit";
      obs = "obs & disown; exit";
      flame = "flameshot gui & disown; exit";
    };

    functions.ll_mounts = ''
      if test (pwd -P) = (realpath -- "$HOME")
          ${pkgs.eza}/bin/eza --all --long --group-directories-first --ignore-glob 'Kingston|Secondary-HDD' $argv
          set -l listing_status $status

          for directory in ./Secondary-HDD ./Kingston
              if test -d "$directory"
                  set_color red
                  ${pkgs.coreutils}/bin/ls -ld --color=never -- "$directory"
                  set_color normal
              end
          end

          return $listing_status
      end

      ${pkgs.eza}/bin/eza --all --long --group-directories-first $argv
    '';

    interactiveShellInit = ''
      # Replace any older persistent ll abbreviation with the mount-aware command.
      abbr --erase ll 2>/dev/null
      abbr --add ll ll_mounts
    '';
  };

  programs.fzf = {
    enable = true;
    enableFishIntegration = true;
    historyWidget.fish.command = "";
  };

  programs.zoxide = {
    enable = true;
    enableFishIntegration = true;
  };

  programs.atuin = {
    enable = true;
    enableFishIntegration = true;
    # Keep command history local unless synchronization is explicitly configured.
    settings.auto_sync = false;
  };

  xdg.configFile."fish/conf.d/00-nixos-greeting.fish".text = ''
    if status is-interactive
        set -g fish_greeting ""
    end
  '';

}
