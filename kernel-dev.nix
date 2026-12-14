# Kernel building and C development with system-wide headers.
# Imported by configuration.nix. (gcc, gnumake, bc, git, bear and clang-tools
# are already in fedora.nix.)
{ config, lib, pkgs, ... }:

let
  sw = "/run/current-system/sw";
in
{
  environment.systemPackages = with pkgs; [
    # What `make` in a kernel tree needs
    flex bison perl python3 cpio kmod pahole rsync
    elfutils     # libelf / gelf.h (objtool, BTF)
    openssl      # module signing, certs/extract-cert
    ncurses      # make menuconfig
    pkg-config
    zstd xz lz4 lzop gzip   # kernel / module compression
    ccache

    # Headers for the running kernel, for out-of-tree modules
    config.boot.kernelPackages.kernel.dev

    # Userspace <linux/*.h>, and man pages for libc / syscalls
    linuxHeaders
    man-pages man-pages-posix
  ];

  # Install the headers (dev outputs) of every system package into
  # /run/current-system/sw/include and make the compilers search there.
  environment.extraOutputsToInstall = [ "dev" ];
  environment.variables = {
    C_INCLUDE_PATH = "${sw}/include";
    CPLUS_INCLUDE_PATH = "${sw}/include";
    PKG_CONFIG_PATH = "${sw}/lib/pkgconfig:${sw}/share/pkgconfig";
    # Link against system libs and record an rpath, so binaries built this way
    # (e.g. the kernel's objtool/sign-file) also find them at run time.
    NIX_LDFLAGS_x86_64_unknown_linux_gnu = "-L${sw}/lib -rpath ${sw}/lib";
  };
  documentation.dev.enable = true;

  # Make `make -C /lib/modules/$(uname -r)/build M=$PWD` work as on other distros.
  systemd.tmpfiles.rules = [
    "L+ /lib/modules - - - - /run/booted-system/kernel-modules/lib/modules"
  ];
}
