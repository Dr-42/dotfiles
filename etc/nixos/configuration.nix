{ config, pkgs, ... }:

{
  imports = [
    <home-manager/nixos>
    ./hardware-configuration.nix
  ];

  # ------------------------------------------------------------
  # Bootloader
  # ------------------------------------------------------------
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;
  # 256GB OS partition hosts /nix — keep only current+previous generations.
  boot.loader.systemd-boot.configurationLimit = 2;

  # ------------------------------------------------------------
  # Kernel and kernel modules
  # ------------------------------------------------------------
  boot.kernelPackages = pkgs.linuxPackages;
  boot.extraModulePackages = [
    config.boot.kernelPackages.xpadneo
    config.boot.kernelPackages.v4l2loopback
  ];
  boot.kernelModules = [ "v4l2loopback" ];
  boot.extraModprobeConfig = ''
    options v4l2loopback exclusive_caps=1 video_nr=2 card_label="Nothing_Phone_Telephoto"
  '';
  boot.kernelParams = [ "btusb.enable_autosuspend=n" "pcie_aspm=off" "pcie_port_pm=off" ];

  # ------------------------------------------------------------
  # Network
  # ------------------------------------------------------------
  networking.hostName = "nixos";
  networking.networkmanager.enable = true;
  networking.firewall = {
    enable = true;
    allowedTCPPorts = [ 80 443 2222 3000 8000 8080 8006 3389 11204 8765 ];
    allowedUDPPorts = [ 3389 8765 11204 ];
    checkReversePath = false;
    trustedInterfaces = [ "docker0" ];
  };
  networking.nameservers = [ "8.8.8.8" "8.8.4.4" ];
  networking.networkmanager.dns = "none";

  # ------------------------------------------------------------
  # Locale and timezone
  # ------------------------------------------------------------
  time.timeZone = "Asia/Kolkata";
  i18n.defaultLocale = "en_IN";
  i18n.supportedLocales = [ "en_US.UTF-8/UTF-8" "en_IN/UTF-8" ];
  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_IN";
    LC_IDENTIFICATION = "en_IN";
    LC_MEASUREMENT = "en_IN";
    LC_MONETARY = "en_IN";
    LC_NAME = "en_IN";
    LC_NUMERIC = "en_IN";
    LC_PAPER = "en_IN";
    LC_TELEPHONE = "en_IN";
    LC_TIME = "en_IN";
  };

  # ------------------------------------------------------------
  # X server, SSH, udev
  # ------------------------------------------------------------
  services.xserver.enable = true;
  services.openssh.enable = true;
  services.udev.extraRules = ''
    KERNEL=="uinput", GROUP="video", MODE="0660", OPTIONS+="static_node=uinput"
  '';
  services.tailscale.enable = true;

  # ------------------------------------------------------------
  # Btrfs deduplication on /home
  # ------------------------------------------------------------
  systemd.services.duperemove-home = {
    description = "Btrfs deduplication on /home";
    serviceConfig = {
      Type = "oneshot";
      IOSchedulingClass = "idle";
      CPUSchedulingPolicy = "batch";
      Nice = 19;
      ExecStartPre = "${pkgs.coreutils}/bin/touch /var/cache/duperemove_home.sqlite";
      ExecStart = "${pkgs.duperemove}/bin/duperemove -drq --hashfile=/var/cache/duperemove_home.sqlite --dedupe-options=same /home";
    };
  };

  systemd.timers.duperemove-home = {
    description = "Monthly Btrfs deduplication on /home";
    wantedBy = [ "timers.target" ];
    timerConfig = {
      OnCalendar = "monthly";
      Persistent = true;
    };
  };

  systemd.coredump.enable = false;

  # ------------------------------------------------------------
  # NVIDIA
  # ------------------------------------------------------------
  services.xserver.videoDrivers = [ "nvidia" ];

  hardware.nvidia-container-toolkit.enable = true;
  hardware.nvidia = {
    modesetting.enable = true;
    powerManagement.enable = false;
    powerManagement.finegrained = false;
    open = false;
    nvidiaSettings = true;
    package = config.boot.kernelPackages.nvidiaPackages.stable;
    gsp.enable = false;

    prime = {
      offload = {
        enable = true;
        enableOffloadCmd = true;
      };
      intelBusId = "PCI:0:2:0";
      nvidiaBusId = "PCI:2:0:0";
    };
  };

  # ------------------------------------------------------------
  # Desktop
  # ------------------------------------------------------------
  services.displayManager.sddm.enable = true;
  services.desktopManager.plasma6.enable = true;
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };
  services.printing.enable = true;

  # Cap the persistent journal: it grew to 70G on the 256GB OS partition
  # (NixOS keeps /var/log/journal by default; nothing capped it).
  # services.journald.extraConfig = ''
  #   SystemMaxUse=500M
  #   RuntimeMaxUse=200M
  # '';

  # ------------------------------------------------------------
  # Audio
  # ------------------------------------------------------------
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;

    wireplumber.extraConfig."10-bluez" = {
      "monitor.bluez.properties" = {
        "bluez5.roles" = [ "a2dp_sink" "a2dp_source" ];
        "bluez5.autoswitch-profile" = false;
      };
      "monitor.bluez.rules" = [{
        matches = [{ "device.name" = "~bluez_card.*"; }];
        actions = {
          update-props = {
            "bluez5.reconnect-intervals" = [ 1 2 4 8 16 ];
          };
        };
      }];
    };
  };

  # ------------------------------------------------------------
  # User
  # ------------------------------------------------------------
  users.users.spandan = {
    isNormalUser = true;
    description = "Spandan Roy";
    extraGroups = [ "networkmanager" "wheel" "kvm" "adbusers" "video" "audio" "render" "docker" ];
    shell = pkgs.zsh;
    packages = with pkgs; [ kdePackages.kate pnpm ];
  };

  users.defaultUserShell = pkgs.zsh;

  # ------------------------------------------------------------
  # Home Manager
  # ------------------------------------------------------------
  home-manager.backupFileExtension = "bak";

  home-manager.users.spandan = { pkgs, ... }: {
    # Single source of neovim (the systemPackages override was removed).
    programs.neovim = {
      enable = true;
      defaultEditor = true;
      viAlias = true;
      vimAlias = true;
      extraLuaPackages = ps: [ ps.magick ];
      extraPackages = with pkgs; [ imagemagick xclip wl-clipboard ];
      withPython3 = true;  # keep the python provider explicit (hm flipped these defaults)
      withRuby = false;     # lua-only config; silences the hm default-change warning
    };

    xdg.desktopEntries.imeye = {
      name = "imeye";
      genericName = "Image Viewer";
      comment = "Rust OpenGL image viewer";
      # %f (single local path), not %F (file URLs): imeye-rs does
      # PathBuf::from(arg) with no file:// stripping, so URLs break it.
      exec = "/home/spandan/.cargo/bin/imeye-rs %f";
      terminal = false;
      categories = [ "Graphics" "Viewer" ];
      mimeType = [
        "image/jpeg"
        "image/png"
        "image/gif"
        "image/bmp"
        "image/tiff"
        "image/x-sony-arw"
      ];
    };

    # Default applications for images. home-manager generates this read-only
    # at ~/.local/share/applications/mimeapps.list (all hm versions since
    # 24.05 use xdg.dataFile here). The previous /etc/xdg/mimeapps.list
    # version lost to any user-level mimeapps.list, which is where Plasma
    # stores defaults, so Dolphin kept opening the old default instead of
    # imeye. Post-switch check: if ~/.config/mimeapps.list exists with
    # competing image entries (System Settings writes it), remove those.
    xdg.mimeApps = {
      enable = true;
      defaultApplications = {
        "image/jpeg" = "imeye.desktop";
        "image/jpg" = "imeye.desktop";
        "image/png" = "imeye.desktop";
        "image/gif" = "imeye.desktop";
        "image/bmp" = "imeye.desktop";
        "image/tiff" = "imeye.desktop";
        "image/x-sony-arw" = "imeye.desktop";
      };
    };

    home.enableNixpkgsReleaseCheck = false;
    home.stateVersion = "24.05";
  };

  # ------------------------------------------------------------
  # Applications and services
  # ------------------------------------------------------------
  programs.firefox.enable = true;
  programs.kdeconnect.enable = true;
  programs.partition-manager.enable = true;
  nixpkgs.config.allowUnfree = true;

  nix.settings = {
    max-substitution-jobs = 128;
    http-connections = 128;
    substituters = [
      "https://cache.nixos.org"
      "https://nix-mirror.freetls.fastly.net"
    ];
    experimental-features = [ "nix-command" "flakes" ];
    auto-optimise-store = true;
  };

  # Daily GC with 3-day retention: this system's generations are tens of GB
  # each and /nix lives on the 256GB OS partition.
  nix.gc = {
    automatic = true;
    dates = "daily";
    options = "--delete-older-than 3d";
  };

  programs.nix-ld.enable = true;
  programs.nix-ld.libraries = with pkgs; [
    libGL
    libGLU
    stdenv.cc.cc
    zlib
    fuse3
    icu
    nss
    openssl
    curl
    expat
    wayland
    libxkbcommon
    libx11
    libxcursor
    libxi
    libxrandr
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  documentation.enable = true;
  documentation.man.enable = true;
  documentation.dev.enable = true;
  documentation.man.cache.enable = true; # renamed from documentation.man.generateCaches

  # programs.adb removed: dead in nixpkgs 26.11 (systemd 258 handles uaccess
  # rules automatically; the module asserts if set). adb comes from
  # android-tools in systemPackages instead.

  environment.systemPackages = with pkgs; [
    tree
    wget
    zip
    rar
    unrar
    unzip
    imagemagick
    wl-clipboard
    (python3.withPackages (ps: with ps; [ websockets ]))
    btrfs-progs
    helix
    lazygit
    man-pages
    man-pages-posix
    alsa-utils
    tenacity
    lmms
    watchexec
    fastfetch
    eza
    fzf
    zoxide
    starship
    btop
    gtop
    tmux
    jq
    freerdp
    iproute2
    libnotify
    yazi
    tree-sitter
    luarocks
    pandoc
    texliveSmall # top-level scheme; texlive.combined.* is deprecated (removal in 27.05)
    typst
    wkhtmltopdf
    poppler-utils
    flatpak
    appimage-run
    git
    opentimestamps-client
    github-cli
    nasm
    gcc
    gnumake
    bear
    cmake
    pkg-config
    openssl
    gnupg
    pinentry-curses
    llvm
    clang
    gdb
    gf
    lldb
    rustup
    elan
    go
    nodejs
    lua
    jdk
    ollama-cuda
    ripgrep
    fd
    bat
    chafa # telescope image previews (preview.mime_hook in the nvim config)
    bubblewrap
    socat
    # cudaPackages.cudatoolkit removed: /nix lives on the 256GB OS partition
    # and merged CUDA 13.5 alone is 10-20GB of store paths (unfree, so not
    # in cache.nixos.org — it got repackaged locally on every upgrade,
    # filling the disk). CUDA dev happens in a dev shell / NDK / ollama-cuda
    # instead, none of which need the standalone toolkit.
    wine
    winetricks
    samba
    dialog
    blender
    freecad
    openscad
    darktable
    discord-ptb
    eww
    ffmpeg
    gimp
    tailscale
    google-chrome
    tor-browser
    chromium
    inkscape
    kitty
    mpv
    vlc
    obs-studio
    obsidian
    proton-vpn
    qbittorrent
    telegram-desktop
    v4l-utils
    pear-desktop # renamed from youtube-music
    calibre
    yt-dlp
    hollywood
    cmatrix
    cava
    kdePackages.qtmultimedia
    kdePackages.kdenlive
    kdePackages.filelight
    kdePackages.kamera
    kdePackages.kio-gdrive
    kdePackages.kaccounts-integration
    kdePackages.kaccounts-providers
    kdePackages.qtwebsockets
    geeqie
    hyprland
    hyprlock # screen lock for the hypridle listeners
    android-studio
    android-tools # adb (replaces the removed programs.adb module)
    scrcpy
    google-cloud-sdk
    lua-language-server
    clang-tools
    rust-analyzer
    gopls
    typescript-language-server
    vscode-langservers-extracted
    stylua
    black
    shfmt
    prettierd
  ];

  fonts.packages = with pkgs; [
    noto-fonts
    noto-fonts-color-emoji
    fira-code
    nerd-fonts.jetbrains-mono
  ];

  # ------------------------------------------------------------
  # Shell
  # ------------------------------------------------------------
  programs.zsh = {
    enable = true;
    enableCompletion = true;
    autosuggestions.enable = true;
    syntaxHighlighting.enable = true;

    shellAliases = {
      ls = "eza --icons --group-directories-first";
      ll = "eza -l --icons --group-directories-first";
      l = "eza -la --icons --group-directories-first";
      imeye = "imeye-rs";
    };

    interactiveShellInit = ''
      eval "$(${pkgs.zoxide}/bin/zoxide init zsh --cmd cd)"
    '';
  };

  # ------------------------------------------------------------
  # Virt and Docker
  # ------------------------------------------------------------
  virtualisation.docker = {
    enable = true;
    autoPrune.enable = true;
  };

  # ------------------------------------------------------------
  # Bluetooth
  # ------------------------------------------------------------
  hardware.bluetooth = {
    enable = true;
    powerOnBoot = true;
    settings = {
      General = {
        Experimental = true;
        Enable = "Source,Sink,Media,Socket";
        FastConnectable = true;
      };
    };
  };

  # ------------------------------------------------------------
  # Graphics and Steam
  # ------------------------------------------------------------
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  programs.steam = {
    enable = true;
    remotePlay.openFirewall = true;
    dedicatedServer.openFirewall = true;
    localNetworkGameTransfers.openFirewall = true;
  };

  services.sunshine = {
    enable = true;
    autoStart = true;
    capSysAdmin = true;
    openFirewall = true;
    settings = { capture_method = "wayland"; };
  };

  services.flatpak.enable = true;

  # ------------------------------------------------------------
  # Video
  # ------------------------------------------------------------
  programs.droidcam.enable = true;

  programs.obs-studio = {
    enable = true;
    enableVirtualCamera = true;
    package = (pkgs.obs-studio.override { cudaSupport = true; });

    plugins = with pkgs.obs-studio-plugins; [
      wlrobs
      obs-backgroundremoval
      obs-pipewire-audio-capture
      obs-vaapi
      obs-gstreamer
      obs-vkcapture
      droidcam-obs
    ];
  };

  # ------------------------------------------------------------
  # Filesystem
  # ------------------------------------------------------------
  fileSystems."/home" = {
    device = "/dev/disk/by-uuid/31138b81-898c-4d7a-bea0-5b545770d9c1";
    fsType = "btrfs";
    options = [ "subvol=@home" "compress=zstd" "noatime" ];
  };

  system.stateVersion = "26.05";
  system.autoUpgrade = {
    enable = true;
    allowReboot = false;
  };
}
