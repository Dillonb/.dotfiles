{
  pkgs,
  inputs,
  config,
}:
let
  optionals = pkgs.lib.optionals;
  isLinux = pkgs.stdenv.hostPlatform.isLinux;
  isDarwin = pkgs.stdenv.hostPlatform.isDarwin;
  isPipewireEnabled = config.services.pipewire.enable;
  isMinimalSystem = config.dgbCustom.minimal;
  isGamingEnabled = config.dgbCustom.enableGaming;

  # Filter packages based on a condition.
  # `skip` is a marker that is both a boolean and a function that returns itself, allowing filters to be chained.
  skip = {
    __skip = true;
    __functor = self: _: self;
  };
  filter = condition: package: if (package ? __skip) || !condition then skip else package;

  big = filter (!isMinimalSystem);
  x64 = filter pkgs.stdenv.hostPlatform.isx86_64;
  needsPipewire = filter isPipewireEnabled;
  gaming = filter isGamingEnabled;

  pwndbg = inputs.pwndbg.packages."${pkgs.stdenv.hostPlatform.system}".default;
  pwndbg-lldb = inputs.pwndbg.packages."${pkgs.stdenv.hostPlatform.system}".pwndbg-lldb;

  sable-desktop = inputs.sable.packages."${pkgs.stdenv.hostPlatform.system}".sable-desktop;

  clice = inputs.clice.packages."${pkgs.stdenv.hostPlatform.system}".clice;

  obsidian-headless =
    inputs.self.packages."${pkgs.stdenv.hostPlatform.system}".obsidian-headless or skip;

  slop = inputs.slop.packages."${pkgs.stdenv.hostPlatform.system}";

  linuxWorkstationPackages = (
    optionals isLinux (
      with pkgs;
      [
        # Terminal
        # alacritty
        # kitty
        unstable.ghostty

        # Mail
        (big thunderbird)

        # Util
        scrot
        feh
        (big keymapp) # flashing ZSA keyboards
        (big wally-cli) # also for flashing ZSA keyboards (cli tool)
        # freerdp
        wl-clipboard # Wayland clipboard from cli
        xclip # X11 clipboard from cli
        parsec-bin
        gparted
        # (big calibre)

        # Gaming
        # (big stable.chiaki-ng) # ps5 remote play
        (big kdePackages.kpat)

        # Chat
        # (big unstable.vesktop)
        (big signal-desktop)
        # hexchat
        # (big element-desktop)
        (big sable-desktop)

        # Dev
        docker-compose
        (big vscode-fhs)
        (big stable.ghidra)
        sublime-merge
        zeal
        gdb
        # (big cargo)
        # (big qtcreator)
        (big unstable.unsloth-desktop)

        # Sec
        tcpdump
        nmap
        # (big burpsuite)
        foremost
        # (big proxmark3)
        (big pwndbg)
        (big pwndbg-lldb)
        (big pwntools)

        # Notes
        obsidian

        # Misc/Media
        (big gimp)
        # (big audacity)
        # gnuradio
        # simplescreenrecorder
        # protonvpn-gui
        mpv

        # Editor
        # neovim-qt
        # (big zed-editor)

        # Misc utils
        xkill
        # iodine
        # networkmanager-iodine
        stable.tsocks
        # mitmproxy
        pavucontrol
        # distrobox
        # posting

        # x64 only stuff
        (x64 big protonmail-desktop)
        (x64 big google-chrome)
        (x64 discord)
        (x64 big jellyfin-desktop)
        # (x64 big slack)
        # (x64 big renderdoc)
        (x64 big spotify)
        (x64 big stable.teamspeak6-client)
        # (x64 big gaming lutris)
        (x64 big gaming faugus-launcher)

        (gaming x64 gamescope)
        (gaming x64 mangohud)
      ]
    )
  );

  darwinWorkstationPackages = optionals isDarwin (
    with pkgs;
    [
      mpv-unwrapped # mpv has a broken .app bundle
      # pwndbg-lldb
      nowplaying-cli
      sqlitebrowser
    ]
  );

  commonWorkstationPackages = with pkgs; [
    # Dev/Editor
    # vim-full # vim-full includes gvim compared to the regular vim package
    # unstable.imhex

    # Gaming
    (big moonlight-qt)
  ];

  # Linux specific
  linuxCommonPkgs = optionals isLinux (
    with pkgs;
    [
      # Dev
      (big valgrind)
      (big gdb)
      (big bubblewrap)

      # System status
      iotop
      nethogs
      sysstat
      lm_sensors

      # Misc utils
      usbutils # for lsusb
      pciutils # for lspci
      nvme-cli
      smartmontools
      vtm
      (needsPipewire x64 easyeffects)
      (needsPipewire qpwgraph)
    ]
  );

  # Mac specific
  darwinCommonPkgs = optionals isDarwin (
    with pkgs;
    [
      # these programs are installed through programs.whatever.enable on Linux, but that is unavailable on Darwin, so install manually
      git
      git-lfs
      mosh
      unstable.neovim
      coreutils-prefixed # GNU coreutils - prefixed with g
    ]
  );

  # Linux and Mac
  commonCommonPkgs =
    with pkgs;
    [
      # Dev
      (big nasm)
      (big pyright) # python language server
      # (big pipenv)
      (big python3)
      (big mypy)
      (big gh) # github cli
      (big lua-language-server)
      ripgrep
      fd
      # (big bear)
      (big bash-language-server)
      lazygit
      (big nuget)
      (big powershell)
      (big nodejs)
      delta
      (big slop.copilot-cli)
      (big slop.pi)
      (big clice)

      # Notes
      obsidian-headless

      # Theming
      oh-my-posh

      # System status
      htop
      btop
      (big fastfetch)
      nload
      ncdu

      # Misc utils
      wget
      fzf
      tmux
      bat
      dos2unix
      jq
      yq
      killall
      file
      netcat-gnu
      inetutils
      (big asciinema)
      unzip
      zip
      p7zip
      rclone
      sqlite
      sshfs
      dig
      chezmoi
      (big unstable.yt-dlp)
      (big mediainfo)
      television
      nvd
      fend
      zoxide
      zstd
      dua
      (big difftastic)
      (big ffmpeg)
      toilet
      tree-sitter

      # Nix utils
      (big nixfmt)
      unstable.attic-client
      (big nix-search-tv)
      (big nixd) # nix language server
      nix-tree
      (big statix)
      (big nix-search-cli)
      nix-index
      nix-output-monitor
      nix-your-shell

      # Fun
      stable.fortune
      dwt1-shell-color-scripts
    ]
    ++ [ inputs.detectcharset.packages."${pkgs.stdenv.hostPlatform.system}".default ];

in
{
  workstationPackages = builtins.filter (pkg: !(pkg ? __skip)) (
    linuxWorkstationPackages ++ darwinWorkstationPackages ++ commonWorkstationPackages
  );

  commonPackages = builtins.filter (pkg: !(pkg ? __skip)) (
    linuxCommonPkgs ++ darwinCommonPkgs ++ commonCommonPkgs
  );
}
