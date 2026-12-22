 { config, pkgs, inputs, ... }:
{
  imports = [
    ./hardware-configuration.nix
  ];

  # =====================
  # Dconf & Polkit
  # =====================
  programs.dconf.enable = true;
  security.polkit.enable = true;
  services.upower.enable = true;

  # =====================
  # Graphiques Intel UHD Jasper Lake
  # =====================
  hardware.graphics = {
    enable = true;
    enable32Bit = true;

    extraPackages = with pkgs; [
      intel-media-driver
    ];

    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
    ];
  };

  # =====================
  # Bluetooth
  # =====================
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;

    settings = {
      General = {
        Enable = "Source,Sink,Media,Socket";
        Experimental = true;
        AutoEnable = true;
        FastConnectable = true;
      };
    };
  };

  services.blueman.enable = true;

  # =====================
  # XDG Desktop Portal
  # =====================
  xdg.portal = {
    enable = true;

    extraPortals = with pkgs; [
      xdg-desktop-portal-gtk
      xdg-desktop-portal-gnome
    ];

    config.common.default = "*";
  };

  # =====================
  # Nix Helper
  # =====================
  programs.nh = {
    enable = true;
    flake = "/etc/nixos";
  };

  # =====================
  # Nix-LD
  # =====================
  programs.nix-ld = {
    enable = true;

    libraries = with pkgs; [
      stdenv.cc.cc
      zlib
    ];
  };

  # =====================
  # Home Manager
  # =====================
  home-manager = {
    useUserPackages = true;
    useGlobalPkgs = true;
    backupFileExtension = "backup";
    users.jose = import ./home.nix;
  };

  # =====================
  # Boot
  # =====================
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # =====================
  # Réseau
  # =====================
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;

  # =====================
  # Localisation
  # =====================
  time.timeZone = "Africa/Brazzaville";
  i18n.defaultLocale = "fr_FR.UTF-8";
  console.keyMap = "fr";

  # =====================
  # Serveur graphique & SDDM
  # =====================
  services.xserver.enable = true;

  services.displayManager.sddm = {
    enable = true;
    wayland.enable = true;
  };

  # =====================
  # Niri
  # =====================
  programs.niri.enable = true;

  # =====================
  # Variables d'environnement
  # =====================
  environment.sessionVariables = {
    LIBVA_DRIVER_NAME = "iHD";
    NIXOS_OZONE_WL = "1";
    MOZ_ENABLE_WAYLAND = "1";
  };

  # =====================
  # Audio PipeWire
  # =====================
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;

  services.pipewire = {
    enable = true;
    alsa.enable = true;
    pulse.enable = true;
    wireplumber.enable = true;

    extraConfig.pipewire = {
      "10-bluetooth-codecs" = {
        "bluez5.enable-sbc-xq" = true;
        "bluez5.enable-msbc" = true;
        "bluez5.enable-hw-volume" = true;
        "bluez5.headset-roles" = [
          "hsp_hs"
          "hsp_ag"
          "hfp_hf"
          "hfp_ag"
        ];
      };
    };
  };

  # =====================
  # Impression
  # =====================
  services.printing.enable = false;

  # =====================
  # Polices
  # =====================
  fonts.packages = with pkgs; [
    noto-fonts
    liberation_ttf
  ];

  # =====================
  # Utilisateur
  # =====================
  users.users.jose = {
    isNormalUser = true;
    description = "José";

    extraGroups = [
      "wheel"
      "networkmanager"
      "video"
      "audio"
      "vboxusers"
    ];
  };

  # =====================
  # Steam
  # =====================
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    gamescopeSession.enable = true;
  };

  # =====================
  # VirtualBox
  # =====================
  virtualisation.virtualbox.host.enable = true;

  # =====================
  # Programmes
  # =====================
  programs.firefox.enable = false;
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    # Développement
    go
    python3
    gopls
    serve-d
    gcc
    git
    zig
    dub
    dmd
    zls
    clang-tools
    opencode
    ripgrep
    fd
    nil
    nixd
    zed-editor

    # Système
    nautilus
    networkmanager
    brightnessctl
    pamixer
    trash-cli
    fastfetch
    btop
    polkit_gnome

    # Multimédia
    ffmpeg-full
    libva-utils

    # GStreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    gst_all_1.gst-plugins-rs

    # DVD
    libdvdcss
    libdvdread
    libdvdnav

    # Autres
    figlet
    cmatrix
    luanti
    tenacity
    unrar

    # Wayland
    xwayland-satellite

    # Noctalia
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default

    # Outils graphiques
    mesa-demos
    vulkan-tools
  ];

  # =====================
  # Nix & Flakes
  # =====================
  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];

  system.stateVersion = "26.05";
}