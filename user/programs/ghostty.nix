{ config, ... }:
{
  programs.ghostty = {
    enable = true;
    settings = {
      font-family = "VictorMono Nerd Font Mono";
      font-style = "Regular";

      font-size = 14;

      theme = "dark:Catppuccin Frappe,light:Catppuccin Latte";
      cursor-style = "bar";
      keybind = [
        "ctrl+shift+r=prompt_tab_title"
        "ctrl+shift+h=new_split:left"
        "ctrl+shift+j=new_split:down"
        "ctrl+shift+k=new_split:up"
        "ctrl+shift+l=new_split:right"
        "ctrl+alt+key_h=goto_split:left"
        "ctrl+alt+key_j=goto_split:down"
        "ctrl+alt+key_k=goto_split:up"
        "ctrl+alt+key_l=goto_split:right"
      ];
      "custom-shader" = [
        "${config.home.homeDirectory}/.config/ghostty/shaders/ghostty/cursor_warp.glsl"
      ];
      "custom-shader-animation" = "always";
    };
  };

  xdg.configFile = {
    "ghostty/shaders/ghostty/cursor_warp.glsl".source = ./../../submodules/cursor-shaders/ghostty/cursor_warp.glsl;
  };
}
