{ pkgs, ... }:

{
  i18n.inputMethod = {
    enable = true;
    type = "ibus";
    ibus.engines = with pkgs.ibus-engines; [ rime ];
    # COSMIC is a Wayland session and uses the Wayland input-method protocol.
    ibus.waylandFrontend = true;
  };
}
