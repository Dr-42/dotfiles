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
  boot.loader.systemd-boot.configurationLimit = 5;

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

  nix.gc = {
    automatic = true;
    dates = "weekly";
    options = "--delete-older-than 7d";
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
    xorg.libX11
    xorg.libXcursor
    xorg.libXi
    xorg.libXrandr
  ];

  programs.direnv = {
    enable = true;
    nix-direnv.enable = true;
  };

  documentation.enable = true;
  documentation.man.enable = true;
  documentation.dev.enable = true;
  documentation.man.generateCaches = true;

  programs.adb.enable = true;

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
    freerdp3
    iproute2
    libnotify
    yazi
    tree-sitter
    luarocks
    pandoc
    texlive.combined.scheme-small
    typst
    wkhtmltopdf-bin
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
    nodePackages.nodejs
    lua
    jdk
    ollama-cuda
    ripgrep
    fd
    bat
    bubblewrap
    socat
    cudaPackages.cudatoolkit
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
    protonvpn-gui
    qbittorrent
    telegram-desktop
    v4l-utils
    youtube-music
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
    noto-fonts-emoji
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
