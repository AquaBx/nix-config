# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ config, pkgs, inputs, ... }:

{
  imports = [
    # Include the results of the hardware scan.
    ./hardware-configuration.nix
    inputs.dms-plugin-registry.modules.default
  ];

  # =========================================
  # BOOT & KERNEL
  # =========================================
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  # Early KMS for NVIDIA (Crucial for Wayland/Niri)
  boot.initrd.kernelModules = [
    "nvidia"
    "nvidia_modeset"
    "nvidia_uvm"
    "nvidia_drm"
  ];
  boot.kernelParams = [
    "nvidia_drm.modeset=1"
    "nvidia_drm.fbdev=1"
  ];

  # =========================================
  # NIX SETTINGS
  # =========================================
  # Allow unfree packages
  nixpkgs.config.allowUnfree = true;

  # =========================================
  # NETWORKING & BLUETOOTH
  # =========================================
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # =========================================
  # LOCALIZATION
  # =========================================
  time.timeZone = "Europe/Paris";
  i18n = {
    defaultLocale = "en_GB.UTF-8";
    extraLocaleSettings = {
      LC_ADDRESS = "fr_FR.UTF-8";
      LC_IDENTIFICATION = "fr_FR.UTF-8";
      LC_MEASUREMENT = "fr_FR.UTF-8";
      LC_MONETARY = "fr_FR.UTF-8";
      LC_NAME = "fr_FR.UTF-8";
      LC_NUMERIC = "fr_FR.UTF-8";
      LC_PAPER = "fr_FR.UTF-8";
      LC_TELEPHONE = "fr_FR.UTF-8";
      LC_TIME = "fr_FR.UTF-8";
    };
  };
  console.keyMap = "fr"; # Configure console keymap

  # =========================================
  # GRAPHICS & NVIDIA CONFIGURATION
  # =========================================
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };
  services.xserver.videoDrivers = [ "nvidia" ];
  hardware.nvidia = {
    open = false;
    modesetting.enable = true;
    powerManagement.enable = true;
    powerManagement.finegrained = false;
  };

  # =========================================
  # DESKTOP ENVIRONMENT (NIRI / WAYLAND)
  # =========================================
  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "fr";
    variant = "azerty";
  };

  programs.niri.enable = true;

  environment.sessionVariables.NIXOS_OZONE_WL = "1"; # force electron to use wayland

  services.displayManager.dms-greeter = {
    enable = true;
    compositor.name = "niri";
  };

  programs.dms-shell = {
    enable = true;
    quickshell.package = pkgs.quickshell;

    enableSystemMonitoring = true;
    enableCalendarEvents = true;
    enableClipboardPaste = true;

    plugins = {
      dankKDEConnect.enable = true;
      dockerManager.enable = true;
      # dockerManager.enable = true;
    };
  };

  # =========================================
  # FONTS
  # =========================================
  fonts.packages = with pkgs; [
  ];

  # =========================================
  # AUDIO (PIPEWIRE)
  # =========================================
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
  };

  # =========================================
  # SERVICES & PROGRAMS
  # =========================================
  services.gnome.gnome-keyring.enable = true;
  programs.kdeconnect.enable = true;
  # services.syncthing = {
  #   enable = true;
  #   user = "aquabx";
  #   dataDir = "/home/aquabx/external/sync"; # Default folder
  #   configDir = "/home/aquabx/.config/syncthing";
  # };

  # Steam requires dedicated program enabling, not just the package
  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
  };

  # =========================================
  # USERS
  # =========================================
  users.users.aquabx = {
    isNormalUser = true;
    description = "aquabx";
    extraGroups = [
      "networkmanager"
      "wheel"
      "audio"
      "video"
    ];
    packages = with pkgs; [ ];
  };

  fileSystems."/home/aquabx/external" = {
    device = "/dev/disk/by-uuid/4adb6372-37fb-4b3a-94aa-8a78f8da0e22";
    fsType = "ext4";
  };

  # =========================================
  # SYSTEM PACKAGES
  # =========================================

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    git
    vscode
    discord
    ghostty
    cups-pk-helper
    xwayland-satellite
    nixfmt
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    nautilus
    fastfetch
    direnv

    bibata-cursors
    papirus-icon-theme
  ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;



  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  # =========================================
  # SYSTEM VERSION
  # =========================================
  nix.settings.experimental-features = [ "nix-command" "flakes" ];
  system.stateVersion = "25.11"; # Did you read the comment?
}
