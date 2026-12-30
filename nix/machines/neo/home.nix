{ config, pkgs, ... }:

{
  # UTM's virgl GPU only exposes desktop GL 3.0 / GLSL 1.30, and kitty needs
  # GL 3.1+. Render kitty on the CPU (llvmpipe) here; Hyprland keeps the GPU.
  programs.kitty.package = pkgs.symlinkJoin {
    name = "kitty-swgl";
    paths = [ pkgs.kitty ];
    nativeBuildInputs = [ pkgs.makeWrapper ];
    postBuild = ''
      wrapProgram $out/bin/kitty --set LIBGL_ALWAYS_SOFTWARE 1
    '';
  };
}
