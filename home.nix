{ config, pkgs, lib, inputs, ... }:

let
  system = pkgs.stdenv.hostPlatform.system;
  spicePkgs = inputs.spicetify-nix.legacyPackages.${system};
in
{
  home.username = "jose";
  home.homeDirectory = "/home/jose";

  home.stateVersion = "26.05";

  imports = [
    inputs.spicetify-nix.homeManagerModules.default
    inputs.noctalia.homeModules.default
  ];

  programs.home-manager.enable = true;
  home.sessionPath = [
    "/usr/bin"
    "${config.home.homeDirectory}/.config/emacs/bin"
  ];

  # =====================
  # Applications
  # =====================
  home.packages = with pkgs; [
    vesktop
    kitty
    cava
    fetch
    home-manager
    # Fonts
    nerd-fonts.jetbrains-mono
    nerd-fonts.fira-code

    element-desktop

    blender
    obs-studio
    vlc

    (pkgs.callPackage "${inputs.helium}/helium.nix" {
      flags = [
        "--ozone-platform=wayland"
        "--use-gl=angle"
        "--use-angle=gl"
        "--enable-features=AcceleratedVideoDecodeLinuxGL,AcceleratedVideoDecodeLinuxZeroCopyGL"
        "--disable-features=Dav1dVideoDecoder,MediaRouter"
      ];
    })
  ];

  # =====================
  # GTK
  # =====================
  gtk = {
    enable = true;

    iconTheme = {
      name = "Papirus-Dark";
      package = pkgs.papirus-icon-theme;
    };

    font = {
      name = "JetBrainsMono Nerd Font";
      size = 11;
    };
  };

  # =====================
  # Spicetify
  # =====================
  programs.spicetify = {
    enable = true;

    # =====================
    # Kanagawa
    # =====================
    theme = {
      name = "kanagawa";
      src = inputs.kanagawa;

      injectCss = true;
      injectThemeJs = true;
      replaceColors = true;

      sidebarConfig = true;
      homeConfig = true;

      overwriteAssets = false;

      # =====================
      # Font + Transparence
      # =====================
      additionalCss = ''
        /*
         * ============================
         * JetBrainsMono Nerd Font
         * ============================
         */

        * {
          font-family: "JetBrainsMono Nerd Font", monospace !important;
        }

        /*
         * ============================
         * Transparent Spotify
         * ============================
         */

        html,
        body,
        #main,
        #main-view,
        .Root,
        .Root__main-view,
        .Root__nav-bar,
        .main-view-container,
        .main-view-container__scroll-node,
        .main-view-container__scroll-node-child,
        .os-host,
        .os-padding,
        .os-viewport,
        .main-topBar-container {
          background: transparent !important;
          background-color: transparent !important;
        }

        /*
         * Main Spotify surfaces
         */

        .main-view-container,
        .Root__main-view {
          backdrop-filter: blur(12px);
          -webkit-backdrop-filter: blur(12px);
        }

        /*
         * Sidebar
         */

        .Root__nav-bar {
          background: rgba(22, 22, 29, 0.55) !important;
          backdrop-filter: blur(15px);
          -webkit-backdrop-filter: blur(15px);
        }

        /*
         * Player
         */

        .now-playing-bar {
          background: rgba(22, 22, 29, 0.65) !important;
          backdrop-filter: blur(15px);
          -webkit-backdrop-filter: blur(15px);
        }

        /*
         * Top bar
         */

        .main-topBar-background {
          background: transparent !important;
        }

        /*
         * Cards
         */

        .main-card-card {
          background: rgba(42, 42, 55, 0.45) !important;
          backdrop-filter: blur(10px);
          -webkit-backdrop-filter: blur(10px);
        }
      '';
    };

    # =====================
    # Kanagawa Colors
    # =====================
    colorScheme = "custom";

    customColorScheme = {
      text = "DCD7BA";
      subtext = "C8C093";
      sidebar-text = "C8C093";

      main = "1F1F28";
      sidebar = "16161D";
      background = "1F1F28";
      player = "16161D";

      card = "2A2A37";
      shadow = "16161D";

      selected-row = "2D4F67";

      button = "7E9CD8";
      button-active = "98BB6C";
      button-disabled = "54546D";

      tab-active = "7E9CD8";

      notification = "7E9CD8";
      notification-error = "E82424";

      misc = "727169";
    };

    # =====================
    # Adblockify
    # =====================
    enabledExtensions = with spicePkgs.extensions; [
      adblockify
    ];
  };

  # =====================
  # Noctalia Shell
  # =====================
  programs.noctalia = {
    enable = true;
    settings = {
      bar.widgets.right = [
        {
          id = "Battery";
          alwaysShowPercentage = true;
          warningThreshold = 20;
        }
      ];
    };
  };
}
