{ pkgs }:
{
  udev = {
    extraRules = ''
      KERNEL=="hidraw*", SUBSYSTEM=="hidraw", ATTRS{idVendor}=="19f5", ATTRS{idProduct}=="1028", MODE="0660", GROUP="plugdev", TAG+="uaccess"
    '';
    packages = [ pkgs.brightnessctl ];
  };

  pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };
  pulseaudio.enable = false;

  displayManager = {
    noctalia-greeter = {
      enable = true;
      settings = {
        session.default = "niri";
        user.default = "linkava";
        appearance.scheme = "Noctalia";
        keyboard.layout = "us";
        clock.enabled = true;
      };
    };
    defaultSession = "niri";
  };

  clamav = {
    updater.enable = true;
  };

  tor = {
    enable = true;
    enableGeoIP = true;

    client.enable = true;
  };

  system76-scheduler.enable = true;

  scx-loader = {
    enable = true;
    config.default_sched = "scx_flash";
  };
  hide-me = {
    enable = false;
    server = "free-us";
  };

  searx = {
    enable = true;
    environmentFile = "/home/linkava/nixos-config/secrets/apis/.searxng.env";
    settings = {
      general = {
        debug = false;
      };
      server = {
        bind_address = "127.0.0.1";
        port = 2202;
      };
      search = {
        formats = [
          "html"
          "json"
        ];
        autocomplete = "";
      };
      preferences.lock = [ "autocomplete" ];
      engines = [
        {
          name = "brave";
          engine = "brave";
          brave_category = "search";
          categories = [ "general" ];
          shortcut = "brave";
          paging = true;
          time_range_support = true;
          disabled = false;
        }
        {
          name = "mojeek";
          engine = "mojeek";
          categories = [ "general" ];
          shortcut = "mojeek";
          paging = true;
          time_range_support = true;
          disabled = false;
        }
        {
          name = "marginalia";
          engine = "marginalia";
          categories = [ "general" ];
          shortcut = "marginalia";
          api_key = "public";
          disabled = false;
        }
      ];
      outgoing = {
        proxies."all://" = "$SEARX_PROXY";
        request_timeout = 3.5;
        max_request_timeout = 5.0;
        extra_proxy_timeout = 1;
      };
    };
  };
}
