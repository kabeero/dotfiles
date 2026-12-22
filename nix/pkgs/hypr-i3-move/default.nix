# i3-style focus/move for Hyprland: crosses into and out of groups
# instead of stopping at them.

{ lib, buildGoModule }:

buildGoModule {
  pname = "hypr-i3-move";
  version = "0.1.0";

  src = ./.;

  # no third-party Go modules (empty `require` in go.mod)
  vendorHash = null;

  meta = {
    description = "i3-like window focus/move across Hyprland groups";
    license = lib.licenses.mit;
    mainProgram = "hypr-i3-move";
    platforms = lib.platforms.linux;
  };
}
