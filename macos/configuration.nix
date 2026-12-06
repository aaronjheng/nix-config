{
  pkgs,
  config,
  ...
}:
{
  imports = [
    <darwin-variant>
    ./module/power.nix
  ];

  nix.enable = false;

  nixpkgs.config = {
    allowUnfree = true;
  };

  documentation.enable = false;

  # Used for backwards compatibility, please read the changelog before changing.
  # $ darwin-rebuild changelog
  system.stateVersion = 6;
  system.primaryUser = "aaron";

  system.tools.darwin-uninstaller.enable = false;

  system.defaults.finder = {
    AppleShowAllExtensions = true; # Show all filename extensions
    ShowPathbar = true; # Show the path bar
    ShowStatusBar = true; # Show the status bar
    FXPreferredViewStyle = "Nlsv"; # Default to list view
    FXDefaultSearchScope = "SCcf"; # Search defaults to current folder
    NewWindowTarget = "Home"; # New windows open in home
  };

  # Mirror the current manual preferences so darwin-rebuild owns them.
  system.defaults.NSGlobalDomain.AppleInterfaceStyleSwitchesAutomatically = true; # Auto dark/light
  system.defaults.dock.tilesize = 41;
  system.defaults.menuExtraClock.ShowDate = 0; # Hide date in the menu bar clock

  # Save screenshots and screen recordings to ~/Pictures/Screenshots.
  # The value must be an absolute path; ~ in the plist is not expanded.
  system.defaults.screencapture.location = "/Users/${config.system.primaryUser}/Pictures/Screenshots";

  # Make sure the screenshot save directory exists and is owned by the user
  # (activation runs as root, so chown is needed after mkdir).
  system.activationScripts.preActivation.text = ''
    mkdir -p "/Users/${config.system.primaryUser}/Pictures/Screenshots"
    chown "${config.system.primaryUser}" "/Users/${config.system.primaryUser}/Pictures/Screenshots"
  '';

  # System Settings → Trackpad → Point & Click: enable tap to click.
  # macOS writes two keys when this toggle is clicked; mirror both so behavior
  # and the UI toggle display stay consistent:
  # - `Clicking` (AppleMultitouchTrackpad + Bluetooth domains): read by the driver;
  # - `com.apple.mouse.tapBehavior` (per-host ByHost domain): read by the UI toggle.
  system.defaults.trackpad.Clicking = true;
  system.defaults.CustomUserPreferences."~${config.system.primaryUser}/Library/Preferences/ByHost/.GlobalPreferences" =
    {
      "com.apple.mouse.tapBehavior" = 1;
    };

  # System Settings → Accessibility → Pointer Control → Trackpad Options:
  # enable dragging with the three-finger drag style
  system.defaults.trackpad = {
    Dragging = true; # Check "Enable dragging"
    DragLock = false; # Do not use the "with drag lock" style
    TrackpadThreeFingerDrag = true; # Dragging style: three finger drag
  };

  # Free-form plist keys that have no official nix-darwin options.
  # (The ByHost tapBehavior entry above stays next to trackpad.Clicking on
  # purpose - the two keys form one toggle.)
  system.defaults.CustomUserPreferences = {
    "com.apple.GameController" = {
      bluetoothPrefsMenuLongPressAction = false;
    };

    "com.apple.assistant.support" = {
      "Assistant Enabled" = false; # Siri off
    };

    "com.apple.finder" = {
      ShowRecentTags = false; # Hide recent tags in the sidebar
    };
  };

  security.sudo.extraConfig = ''
    %admin       ALL=(ALL) NOPASSWD: ALL

    Defaults:%admin env_keep += "HTTP_PROXY HTTPS_PROXY ALL_PROXY NO_PROXY"
    Defaults:%admin env_keep += "http_proxy https_proxy all_proxy no_proxy"
    Defaults:%admin env_keep += "EDITOR VISUAL"
    Defaults:%admin env_keep += "TERMINFO TERMINFO_DIRS"
  '';

  environment.etc = {
    "resolver/stg.g123.jp.private".text = ''
      domain stg.g123.jp.private
      search stg.g123.jp.private
      nameserver 10.0.0.2
    '';
  };

  # claude-code (nixpkgs) bakes in CLAUDE_CODE_CERT_STORE=system, which on
  # darwin makes Bun read only certs explicitly trusted in the keychain search
  # list — Apple's built-in roots in
  # /System/Library/Keychains/SystemRootCertificates.keychain are excluded, so
  # every public TLS verification fails with UNABLE_TO_GET_ISSUER_CERT_LOCALLY.
  # "bundled,system" restores the bundled Mozilla roots while still honouring
  # CAs added to the keychain (corporate proxies etc.).
  # https://github.com/NixOS/nixpkgs/issues/579204
  environment.variables.CLAUDE_CODE_CERT_STORE = "bundled,system";

  environment.shells = with pkgs; [
    zsh
  ];

  environment.systemPackages = with pkgs; [
    curl
    delta
    git
    gnupg
    inetutils
    iproute2mac
    less
    lsof
    rsync
    tmux
    vim
    zsh-completions
  ];

  fonts.packages = with pkgs; [
    vista-fonts
  ];

  launchd.daemons.nix-collect-garbage = {
    serviceConfig = {
      ProgramArguments = [
        "/nix/var/nix/profiles/default/bin/nix-collect-garbage"
        "--delete-older-than"
        "3d"
      ];

      StartCalendarInterval = {
        Hour = 0;
        Minute = 1;
      };

      StandardOutPath = "/var/log/nix-collect-garbage.log";
      StandardErrorPath = "/var/log/nix-collect-garbage.log";
    };
  };

  launchd.user.agents = {
    brew-cleanup = {
      serviceConfig = {
        ProgramArguments = [
          "/opt/homebrew/bin/brew"
          "cleanup"
          "--prune"
          "all"
        ];

        StartCalendarInterval = {
          Hour = 0;
          Minute = 1;
        };

        StandardOutPath = "/Users/${config.system.primaryUser}/Library/Logs/brew-cleanup.log";
        StandardErrorPath = "/Users/${config.system.primaryUser}/Library/Logs/brew-cleanup.log";
      };
    };

    chezmoi-update = {
      serviceConfig = {
        ProgramArguments = [
          "${pkgs.chezmoi}/bin/chezmoi"
          "update"
          "--apply"
        ];

        StartCalendarInterval = {
          Hour = 0;
          Minute = 1;
        };

        StandardOutPath = "/Users/${config.system.primaryUser}/Library/Logs/chezmoi-update.log";
        StandardErrorPath = "/Users/${config.system.primaryUser}/Library/Logs/chezmoi-update.log";
      };
    };

    clash = {
      serviceConfig = {
        LimitLoadToSessionType = [
          "Aqua"
          "Background"
          "LoginWindow"
          "StandardIO"
          "System"
        ];

        SoftResourceLimits = {
          NumberOfFiles = 65536;
        };

        ProgramArguments = [
          "${pkgs.clash-rs}/bin/clash"
          "-f"
          "/Users/${config.system.primaryUser}/.config/clash/config.yaml"
          "-d"
          "/Users/${config.system.primaryUser}/.local/state/clash"
        ];

        KeepAlive = true;
        RunAtLoad = true;

        StandardOutPath = "/Users/${config.system.primaryUser}/Library/Logs/clash.log";
        StandardErrorPath = "/Users/${config.system.primaryUser}/Library/Logs/clash.log";
      };
    };

    clipaste = {
      serviceConfig = {
        LimitLoadToSessionType = [
          "Aqua"
          "Background"
          "LoginWindow"
          "StandardIO"
          "System"
        ];

        SoftResourceLimits = {
          NumberOfFiles = 65536;
        };

        ProgramArguments = [
          "${pkgs.clipaste}/bin/clipaste"
        ];

        KeepAlive = true;
        RunAtLoad = true;

        StandardOutPath = "/Users/${config.system.primaryUser}/Library/Logs/clipaste.log";
        StandardErrorPath = "/Users/${config.system.primaryUser}/Library/Logs/clipaste.log";
      };
    };
  };

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    enableGlobalCompInit = false;
    enableSyntaxHighlighting = true;
    enableFzfCompletion = true;
    enableAutosuggestions = true;
  };

  services.openssh.enable = true;

  users.users.aaron.openssh.authorizedKeys.keys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIOX8ktOiPEPgsSBqx8OKMSYJ7opYbQe34aT0wmwfyUiX aaron@aarons"
  ];

  users.users.aaron.packages = with pkgs; [
    _7zz
    grafana-alloy
    argocd
    atuin
    awscli2
    bat
    bind
    broot
    btop
    buf
    chezmoi
    (callPackage ./pkg/chrome-devtools-mcp { })
    clash-rs
    claude-code
    clipaste
    cue
    datadog-pup
    dingtalk-workspace-cli
    duckdb
    dust
    duf
    fd
    ffmpeg
    file
    gcx
    gh
    ghostscript
    glow
    go
    gojq
    golangci-lint
    gopls
    hunk
    imagemagick
    jd-diff-patch
    jujutsu
    just
    just-lsp
    k6
    (callPackage ./pkg/kafka-cli { })
    kubectl
    mediainfo
    mysql-shell
    nmap
    nix-update
    nixd
    nixfmt
    oath-toolkit
    opencode
    oxfmt
    oxlint
    (callPackage ./pkg/pi-wrapped { })
    pnpm_10
    postgresql
    pyright
    ripgrep
    (callPackage ./pkg/redis-cli { })
    ruff
    rustup
    skills
    socat
    swiftlint
    teleport
    temporal-cli
    ty
    typescript
    typescript-language-server
    uv
    vault-bin
    viu
    wire
    xh
    zig
    zig-shell-completions
    zls
    (callPackage ./pkg/zoreman { })
    zoxide
  ];
}
