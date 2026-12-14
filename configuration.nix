# Edit this configuration file to define what should be installed on
# your system. Help is available in the configuration.nix(5) man page, on
# https://search.nixos.org/options and in the NixOS manual (`nixos-help`).

{ config, lib, pkgs, inputs, ... }:

{
  imports =
    [ # Include the results of the hardware scan.
      ./hardware-configuration.nix
      ./fedora.nix
      ./kernel-dev.nix
    ];

  # Use the systemd-boot EFI boot loader.
  boot.loader.grub = {
    enable = true;
    efiSupport = true;
    device = "nodev";
    useOSProber = true;
  };
  boot.loader.efi.canTouchEfiVariables = true;

  # Use latest kernel.
  boot.kernelPackages = pkgs.linuxPackages_latest;

  networking.hostName = "nixos";

  # Configure network connections interactively with nmcli or nmtui.
  networking.networkmanager.enable = true;
  networking.firewall.allowedTCPPorts = [ 45735 ];

  nixpkgs.config.allowUnfree = true;

  # Set your time zone.
  time.timeZone = "Europe/Athens";

  # Select internationalisation properties.
  # i18n.defaultLocale = "en_US.UTF-8";
  # console = {
  #   font = "Lat2-Terminus16";
  #   keyMap = "us";
  #   useXkbConfig = true; # use xkb.options in tty.
  # };

  # Enable the X11 windowing system.
  # services.xserver.enable = true;


  # Configure keymap in X11
  # services.xserver.xkb.layout = "us";
  # services.xserver.xkb.options = "eurosign:e,caps:escape";

  # Enable CUPS to print documents.
  # services.printing.enable = true;
  # Enable sound.
  # services.pulseaudio.enable = true;
  # OR
  services.flatpak.enable = true;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    pulse.enable = true;
    systemWide = true;
    alsa.enable = true;
    alsa.support32Bit = true;

    wireplumber.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  services.libinput.enable = true;

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.dimitris = {
    isNormalUser = true;
    extraGroups = [ "wheel" ]; # Enable ‘sudo’ for the user.
    packages = with pkgs; [
      gimp
    ];
  };


  programs.zsh.enable = true;
  users.users.dimitris.shell = pkgs.zsh;


  programs.firefox.enable = true;

  programs.hyprland = {
    enable = true;
    xwayland.enable = true;
  };

  services.xserver.enable = true;

  # Enable and configure the Spotify Soloist daemon
  services.soloist = {
    enable = true;
    apiKeyFile = "/etc/nixos/soloist-key"; # Path to your API key file
    deviceName = "NixOS Speaker";        # Name shown in your Spotify app
  };

  xdg.portal = {
    enable = true;
    extraPortals = with pkgs; [
      xdg-desktop-portal-hyprland
      xdg-desktop-portal-gtk
    ];

    config.common.default = ["hyprland" "gtk"];
  };

  services.displayManager = {
    enable = true;
    defaultSession = "hyprland";

    sddm = {
      enable = true;
      settings.General.GreeterEnvironment = "QT_SCALE_FACTOR=1.5,QT_FONT_DPI=144";
    };
  };

  environment.sessionVariables = {
    MOZ_ENABLE_WAYLAND = "1";
    NIXOS_OZONE_WL = "1";
    HYPRLAND_NO_RT = "1";
    LANGUAGE = "en_GB";
  };


  # List packages installed in system profile.
  # You can use https://search.nixos.org/ to find more packages (and options).
  environment.systemPackages = with pkgs; [
    neovim # Do not forget to add an editor to edit configuration.nix! The Nano editor is also installed by default.
    wget
    # Remove the hardcoded blue focus border around the active pane.
    (contour.overrideAttrs (old: {
      postPatch = (old.postPatch or "") + ''
        substituteInPlace src/contour/qml/TerminalPane.qml \
          --replace-fail 'border.width: pane.paneActive ? 1 : 0' 'border.width: 0'
      '';
    }))
    ghostty
    os-prober
    fastfetch
    claude-code
    soloist
    inputs.zen-browser.packages.${pkgs.stdenv.hostPlatform.system}.default
    (spotatui.overrideAttrs (old: {
      cargoBuildFeatures = (old.cargoBuildFeatures or [ ]) ++ [ "soloist" ];
      # Adds the note visualizer used by the Welcome page plugin.
      patches = (old.patches or [ ]) ++ [ ./patches/spotatui-visualizer.patch ];
    }))
    rquickshare
    lsd
    hunspell
        hunspellDicts.en_GB-large
        hunspellDicts.en_US
        hunspellDicts.el_GR

# Libraries & Headers
  elfutils
  openssl
  zlib
  ncurses
  pahole

  # Parsers & Scripting
  bison
  flex
  bc
  perl
  python3

  # Packaging & Compression
  kmod
  cpio
  xz
  zstd
  lz4
  bzip2
  gzip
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

  # Copy the NixOS configuration file and link it from the resulting system
  # (/run/current-system/configuration.nix). This is useful in case you
  # accidentally delete configuration.nix.
  # system.copySystemConfiguration = true;

  # This option defines the first version of NixOS you have installed on this particular machine,
  # and is used to maintain compatibility with application data (e.g. databases) created on older NixOS versions.
  #
  # Most users should NEVER change this value after the initial install, for any reason,
  # even if you've upgraded your system to a new NixOS release.
  #
  # This value does NOT affect the Nixpkgs version your packages and OS are pulled from,
  # so changing it will NOT upgrade your system - see https://nixos.org/manual/nixos/stable/#sec-upgrading for how
  # to actually do that.
  #
  # This value being lower than the current NixOS release does NOT mean your system is
  # out of date, out of support, or vulnerable.
  #
  # Do NOT change this value unless you have manually inspected all the changes it would make to your configuration,
  # and migrated your data accordingly.
  #
  # For more information, see `man configuration.nix` or https://nixos.org/manual/nixos/stable/options#opt-system.stateVersion .
  system.stateVersion = "26.11"; # Did you read the comment?
  services.logind.settings.Login.HandlePowerKey = "ignore";
}

