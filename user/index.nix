{
  pkgs,
  inputs,
  config,
  ...
}:
{
  imports = [
    ./desktop-environment.nix
    ./programs/vscode.nix
    ./programs/opencode.nix
    ./programs/nvim/index.nix
    ./programs/ghostty.nix
    inputs.noctalia.homeModules.default
  ];

  xdg.configFile."niri/config.kdl".force = true;

  fonts.fontconfig.enable = true;

  home = {
    username = "linkava";
    homeDirectory = "/home/linkava";
    stateVersion = "25.11";
    sessionPath = [ "$HOME/.local/bin" ];

    sessionVariables = {
      OPENCODE_API_KEY = "$(cat ~/nixos-config/secrets/apis/opencode)";
      ENGY_API_KEY = "$(cat ~/nixos-config/secrets/apis/engy)";
      KIMI_API_KEY = "$(cat ~/nixos-config/secrets/apis/kimi)";
      KIMI_CODE_GLOBAL_API_KEY = "$(cat ~/nixos-config/secrets/apis/kimi)";
      EXA_API_KEY = "$(cat ~/nixos-config/secrets/apis/exa)";
      # Native Bedrock provider must use SigV4 from the AWS profile.
      # AWS_BEARER_TOKEN_BEDROCK would force API-key auth, which the project SCP
      # denies outside the selected region (us-east-1 included).
      # AWS_BEARER_TOKEN_BEDROCK = "$(cat ~/nixos-config/secrets/apis/aws)";
      VOXTYPE_WHISPER_API_KEY = "$(cat ~/nixos-config/secrets/apis/whisper)";
    };
  };

  services = {
    voxtype = {
      enable = true;

      settings = {
        engine = "whisper";
        whisper = {
          mode = "remote";
          remote_endpoint = "https://api.groq.com/openai";
          remote_model = "whisper-large-v3-turbo";
          language = "uk";
          remote_timeout_secs = 60;
        };
      };
    };
  };

  programs = {
    ssh = import ./programs/ssh.nix;
    zsh = import ./programs/zsh.nix;

    yazi = {
      enable = true;
      enableZshIntegration = true;
      shellWrapperName = "y";
      keymap.mgr.prepend_keymap = [
        {
          on = [
            "c"
            "y"
          ];
          run = "shell -- [ -f %h ] && wl-copy < %h || true";
          desc = "copy contents of the file";
        }
      ];
    };

    rbw = {
      enable = true;

      settings = {
        email = "const.time.flow@gmail.com";
        pinentry = pkgs.pinentry-gnome3;
      };
    };

    git = {
      enable = true;

      settings = {
        user.name = "DanFromUkraine";
        user.email = "ovsannikovdana91@gmail.com";
      };
    };

    firefox = {
      enable = true;
      configPath = "${config.xdg.configHome}/mozilla/firefox";
    };

    nh = {
      enable = true;

      clean = {
        enable = true;
        extraArgs = "--keep-since 4d --keep 3";
      };

      flake = "/home/linkava/nixos-config";
    };
    zoxide = {
      enable = true;
      enableZshIntegration = true;
    };

    home-manager.enable = true;
  };
}
