# Everything that recreates the Fedora setup. Imported by configuration.nix.
{ config, lib, pkgs, ... }:

let
  # Quickshell plus the extra QML modules the "ii" bar imports.
  quickshell-ii = pkgs.stdenvNoCC.mkDerivation {
    name = "quickshell-ii";
    dontUnpack = true;
    dontWrapQtApps = true;
    nativeBuildInputs = [ pkgs.makeWrapper pkgs.qt6.wrapQtAppsHook ];
    buildInputs = with pkgs.kdePackages; [
      qtbase qtdeclarative qtwayland qtsvg qt5compat qtimageformats
      qtmultimedia qtpositioning qtsensors qtvirtualkeyboard
      kirigami syntax-highlighting
    ];
    installPhase = ''
      mkdir -p $out/bin
      makeWrapper ${pkgs.quickshell}/bin/quickshell $out/bin/quickshell
      makeWrapper ${pkgs.quickshell}/bin/quickshell $out/bin/qs
    '';
    preFixup = ''
      wrapQtApp $out/bin/quickshell
      wrapQtApp $out/bin/qs
    '';
  };

  # Python for the wallpaper -> colour-scheme scripts.
  iiPython = pkgs.python3.withPackages (ps: with ps; [
    materialyoucolor pillow numpy opencv4 click loguru tqdm pygobject3
  ]);
in
{
  ## Boot / hardware -------------------------------------------------------
  boot.kernelParams = [ "i915.enable_psr=0" "uvcvideo.quirks=0x800" ];
  hardware.enableRedistributableFirmware = true;
  hardware.bluetooth.enable = true;
  hardware.i2c.enable = true;              # ddcutil: external monitor brightness
  services.power-profiles-daemon.enable = true;
  services.upower.enable = true;
  services.thermald.enable = true;
  services.fstrim.enable = true;

  # Fedora's /etc/keyd/default.conf: Copilot key -> Right Ctrl
  services.keyd = {
    enable = true;
    keyboards.default = {
      ids = [ "*" ];
      settings.main."leftmeta+leftshift+f23" = "rightcontrol";
    };
  };

  # Old Fedora disk, read-only. nofail = boot still works without it.
  fileSystems."/mnt" = {
    device = "/dev/disk/by-uuid/e9bc009c-84e6-4ed2-99fe-ec4993079ae1";
    fsType = "btrfs";
    options = [ "ro" "nofail" "noatime" ];
  };

  # Configs that hardcode the old username keep working.
  systemd.tmpfiles.rules = [ "L /home/dimbolierakis - - - - /home/dimitris" ];

  i18n.defaultLocale = "en_GB.UTF-8";

  ## User ------------------------------------------------------------------
  users.users.dimitris.extraGroups = [
    "networkmanager" "video" "input" "i2c" "ydotool"
    "pipewire" # access to system-wide PipeWire (needed by soloist)
    # "docker" "libvirtd"   # uncomment with the matching service below
  ];

  ## Fonts -----------------------------------------------------------------
  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
    nerd-fonts.iosevka
    material-symbols
    material-icons
    rubik
    comfortaa
    twemoji-color-font
    noto-fonts
    noto-fonts-color-emoji
  ];
  fonts.fontconfig.defaultFonts.monospace = [ "JetBrainsMono Nerd Font" ];

  ## Desktop services ------------------------------------------------------
  programs.hyprlock.enable = true;
  # Your Hyprland config already starts hypridle; avoid a second copy.
  services.hypridle.enable = lib.mkForce false;
  programs.dconf.enable = true;
  programs.ydotool.enable = true;
  programs.kdeconnect.enable = true;
  services.gnome.gnome-keyring.enable = true;
  services.geoclue2.enable = true;
  services.gvfs.enable = true;
  services.udisks2.enable = true;
  services.flatpak.enable = true;
  services.printing.enable = true;
  services.avahi = { enable = true; nssmdns4 = true; };

  # Lets Dolphin find applications ("Open with...").
  environment.etc."xdg/menus/plasma-applications.menu".source =
    "${pkgs.kdePackages.plasma-workspace}/etc/xdg/menus/plasma-applications.menu";

  ## Programs --------------------------------------------------------------
  # Runs ordinary Linux binaries (Mason LSPs, rustup, elan, uv...).
  programs.nix-ld.enable = true;
  programs.steam.enable = true;
  services.tailscale.enable = true;

  environment.systemPackages = with pkgs; [
    # Quickshell bar and everything it calls
    quickshell-ii iiPython
    matugen fuzzel wlogout cliphist wl-clipboard hypridle hyprpicker hyprshot
    hyprsunset hyprpaper grim slurp swappy wf-recorder wtype playerctl
    brightnessctl ddcutil pavucontrol lxqt.pavucontrol-qt pulseaudio
    easyeffects libnotify songrec translate-shell tesseract imagemagick
    mpvpaper mpv libqalculate bc jq yq-go psmisc xdg-user-dirs xdg-utils
    glib gsettings-desktop-schemas libsecret cava hyprland-guiutils

    # Theming
    bibata-cursors adw-gtk3 darkly kde-material-you-colors nwg-look
    kdePackages.breeze kdePackages.breeze-icons kdePackages.breeze-gtk
    kdePackages.plasma-integration

    # KDE bits
    kdePackages.dolphin kdePackages.kio-extras kdePackages.kdialog
    kdePackages.kconfig kdePackages.systemsettings kdePackages.bluedevil
    kdePackages.plasma-nm kdePackages.plasma-systemmonitor

    # Terminal and shell
    kitty fish starship eza fzf ripgrep fd yazi btop htop chafa cowsay
    fortune lm_sensors unzip zip p7zip file tree-sitter sshfs herdr
    wiremix

    # Editors and development
    neovide git git-lfs gh lazygit gcc gdb gnumake cmake meson bear nasm
    valgrind cppcheck cloc clang-tools go gopls nim kotlin jdk21 nodejs uv
    rustup elan lua-language-server rars

    # Apps
    thunderbird vivaldi discord vlc libreoffice papers
    mumble gajim jetbrains-toolbox
    (callPackage ./discord-phoenix.nix { })
  ];

  ## Optional: uncomment what you still use ----------------------------------
  # virtualisation.docker.enable = true;
  # virtualisation.vmware.host.enable = true;      # the k22() Ubuntu VM
  services.ollama = {                            # nvim minuet completion
    enable = true;
    loadModels = [ "qwen2.5-coder:1.5b-base-q4_K_M" ];
  };
  # services.mysql = { enable = true; package = pkgs.mariadb; };
  # programs.virt-manager.enable = true;
  # virtualisation.libvirtd.enable = true;
}
