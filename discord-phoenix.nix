{ lib, buildFHSEnv, stdenvNoCC, fetchurl, brotli, discord, makeDesktopItem }:
let
  pname = "discord-phoenix";
  source = lib.importJSON ./discord-phoenix.json;
  inherit (source) version;

  unpacked = stdenvNoCC.mkDerivation {
    pname = "${pname}-unpacked";
    inherit version;
    src = fetchurl { inherit (source) url hash; };
    nativeBuildInputs = [ brotli ];
    unpackPhase = "brotli -dc $src | tar -x --no-same-owner";
    installPhase = "cp -r files $out";
    dontFixup = true; # leave Discord's binaries unmodified
  };

  desktopItem = makeDesktopItem {
    name = pname;
    desktopName = "Discord Phoenix";
    exec = "${pname} %U";
    icon = "discord";
    categories = [ "Network" "InstantMessaging" ];
    startupWMClass = pname;
  };
in
buildFHSEnv {
  inherit pname version;
  targetPkgs = pkgs:
    discord.unwrappedDiscord.targetPkgs pkgs
    ++ (with pkgs; [
      alsa-lib at-spi2-core cairo cups dbus expat fontconfig freetype glib gtk3
      libdrm libgbm libGL libpulseaudio libsecret libxkbcommon nspr nss openssl
      pango pipewire stdenv.cc.cc.lib systemd vulkan-loader wayland zlib curl
      libx11 libxcb libxcomposite libxcursor libxdamage libxext libxfixes libxi
      libxrandr libxscrnsaver libxtst libxkbfile libxshmfence
    ]);
  runScript = "${unpacked}/bin/discord-phoenix";
  extraInstallCommands = ''
    mkdir -p $out/share
    ln -s ${desktopItem}/share/applications $out/share/applications
  '';
  passthru = { inherit unpacked; };
  meta = {
    description = "Discord's official Rust desktop client";
    homepage = "https://discord.com";
    license = lib.licenses.unfree;
    mainProgram = pname;
    platforms = [ "x86_64-linux" ];
    sourceProvenance = [ lib.sourceTypes.binaryNativeCode ];
  };
}
