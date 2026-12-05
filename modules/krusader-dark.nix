{ pkgs }:
pkgs.symlinkJoin {
  name = "krusader-dark";
  paths = [ pkgs.krusader ];
  nativeBuildInputs = [ pkgs.makeWrapper ];

  postBuild = ''
    mkdir -p "$out/share/krusader-config"
    ln -s ${pkgs.kdePackages.breeze}/share/color-schemes/BreezeDark.colors "$out/share/krusader-config/kdeglobals"
    wrapProgram "$out/bin/krusader" \
      --set QT_STYLE_OVERRIDE Adwaita-Dark \
      --prefix QT_PLUGIN_PATH : ${pkgs.adwaita-qt6}/lib/qt-6/plugins \
      --set-default XDG_CONFIG_DIRS /etc/xdg \
      --prefix XDG_CONFIG_DIRS : "$out/share/krusader-config"
  '';
  meta.mainProgram = "krusader";
}
