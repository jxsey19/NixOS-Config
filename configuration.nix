{ config, pkgs, inputs, ... }:
{
  imports = [
    ./hardware-configuration.nix
  ];

  # =====================
  # Dconf (Nécessaire pour les thèmes GTK & Home Manager)
  # =====================
  programs.dconf.enable = true;

  # Polkit pour l'authentification sous un Window Manager
  security.polkit.enable = true;
  services.upower.enable = true;

  # =====================
  # Graphiques & Accélération Matérielle
  # =====================
  hardware.graphics = {
    enable = true;
    enable32Bit = true; # nécessaire pour Steam (libs 32-bit)
    extraPackages = with pkgs; [
      intel-media-driver
      intel-vaapi-driver
      vpl-gpu-rt
    ];
    extraPackages32 = with pkgs.pkgsi686Linux; [
      intel-media-driver
    ];
  };

  # =====================
  # Bluetooth (Correction KidiPod Max & Noctalia Scan)
  # =====================
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Enable = "Source,Sink,Media,Socket";
        Experimental = true;
        AutoEnable = true;
        FastConnectable = true; # Accélère la détection et la connexion
      };
    };
  };

  services.blueman.enable = true;

  # =====================
  # XDG Desktop Portal
  # =====================
  xdg.portal = {
    enable = true;
    extraPortals = [ pkgs.xdg-desktop-portal-gtk pkgs.xdg-desktop-portal-gnome ];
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
  # Dynamic Linker (Nix-LD)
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
  # Niri (Wayland Compositor)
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
  # Audio (PipeWire + WirePlumber)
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
        "bluez5.headset-roles" = [ "hsp_hs" "hsp_ag" "hfp_hf" "hfp_ag" ];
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
  # Programmes & Dépendances
  # =====================
  programs.firefox.enable = false;
  virtualisation.virtualbox.host.enable = true;
  nixpkgs.config.allowUnfree = true;

  environment.systemPackages = with pkgs; [
    go
    nautilus
    git
    python3
    figlet
    opencode-desktop
    networkmanager
    luanti
    gcc
    opencode
    ripgrep
    fd
    brightnessctl
    pamixer
    trash-cli
    fastfetch
    nil
    nixd
    zed-editor
    btop
    tenacity
    polkit_gnome
    cmatrix
    ffmpeg-full
    libva-utils
    mesa-demos
    vulkan-tools
    xwayland-satellite
    inputs.noctalia.packages.${pkgs.stdenv.hostPlatform.system}.default

    # =====================
    # Codecs Multimédias
    # =====================
    gst_all_1.gstreamer
    gst_all_1.gst-plugins-base
    gst_all_1.gst-plugins-good
    gst_all_1.gst-plugins-bad
    gst_all_1.gst-plugins-ugly
    gst_all_1.gst-libav
    libdvdcss
    libdvdread
    libdvdnav
    unrar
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
