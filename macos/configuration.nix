{
  pkgs,
  config,
  ...
}:
let
  # Single definition of the primary user's home, referenced everywhere below.
  primaryUserHome = "/Users/${config.system.primaryUser}";
in
{
  imports = [
    <darwin-variant>
    ./module/container.nix
    ./module/power.nix
    ./module/screenshots.nix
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

  # User preferences owned by darwin-rebuild: captured from the manual
  # pre-nix-darwin setup and from the other machine. Grouped by domain;
  # keys without a first-class nix-darwin option live in
  # CustomUserPreferences at the bottom of this section.

  # Finder
  system.defaults.finder = {
    AppleShowAllExtensions = true;
    ShowPathbar = true;
    ShowStatusBar = true;
    FXPreferredViewStyle = "Nlsv"; # list view
    FXDefaultSearchScope = "SCcf"; # search in the current folder
    NewWindowTarget = "Home";
  };

  # Global domain
  system.defaults.NSGlobalDomain = {
    AppleInterfaceStyleSwitchesAutomatically = true; # Auto dark/light
    NSAutomaticCapitalizationEnabled = false;
    NSAutomaticSpellingCorrectionEnabled = false;
    AppleEnableSwipeNavigateWithScrolls = false;
    AppleReduceDesktopTinting = true;
  };

  # Dock
  system.defaults.dock = {
    tilesize = 41;
    show-recents = false; # Hide "recent apps" in the Dock
    mineffect = "scale";
  };

  # Menu bar clock
  system.defaults.menuExtraClock.ShowDate = 0; # 0 hides the date

  # Screenshot save location; setting it enables ./module/screenshots.nix.
  screenshots.directory = "${primaryUserHome}/Pictures/Screenshots";

  # Trackpad. System Settings → Trackpad: "Tap to click" writes two keys -
  # `Clicking` below (read by the driver) and the per-host `tapBehavior`
  # mirrored in CustomUserPreferences (read by the System Settings UI).
  # Set both to keep the toggle and its UI in sync. Trackpad Options:
  # three-finger drag behaviour.
  system.defaults.trackpad = {
    Clicking = true;

    Dragging = true; # Check "Enable dragging"
    DragLock = false; # Do not use the "with drag lock" style
    TrackpadThreeFingerDrag = true; # Dragging style: three finger drag
  };

  # Free-form plist keys that have no first-class nix-darwin options.
  system.defaults.CustomUserPreferences = {
    "NSGlobalDomain" = {
      AppleLanguages = [ "zh-Hans-CN" ];
      AppleLocale = "zh_CN";
    };

    # Per-host mirror of trackpad `Clicking` above.
    "~${config.system.primaryUser}/Library/Preferences/ByHost/.GlobalPreferences" = {
      "com.apple.mouse.tapBehavior" = 1;
    };

    "com.apple.GameController" = {
      bluetoothPrefsMenuLongPressAction = false;
    };

    "com.apple.assistant.support" = {
      "Assistant Enabled" = false; # Siri off
    };

    "com.apple.finder" = {
      ShowRecentTags = false; # Hide recent tags in the sidebar
    };

    # Rex terminal GUI preferences. Values mirror what the Rex settings UI
    # wrote here; they are re-applied on every darwin-rebuild switch, so a
    # change made in the Rex UI is reverted at the next rebuild - edit here
    # instead and mirror any intentional UI change back into this file.
    "com.superlogical.rex" = {
      # Appearance / workspace behaviour
      "Workspace.appearance" = "dark";
      "Workspace.darkThemeID" = "merino-dark";
      "Workspace.lightThemeID" = "merino-light";
      "Workspace.darkUsesExtendedThemePalette" = true;
      "Workspace.lightUsesExtendedThemePalette" = true;
      "Workspace.interfaceStyle" = "useTheme";
      "Workspace.animationStyle" = "off";
      "Workspace.paneDensity" = "compact";
      "Workspace.focusFollowsMouse" = true;
      "Workspace.activityGrouping" = "priority";
      "Workspace.activityGroupingResetToPriority" = true;
      "Workspace.prefersSampledPaneRim" = true;
      # Terminal & toolbar: user-chosen in the Rex UI, app defaults differ
      "Workspace.terminalFontName" = "Consolas";
      "Workspace.terminalFontPointSize" = 14.0;
      "Workspace.terminalCursorStyle" = "block";
      "Workspace.terminalCursorStyleForced" = true; # ignore program cursor-shape requests
      "Workspace.terminalCursorBlinkIntervalMilliseconds" = 0; # blink speed = Off
      "Workspace.terminalCursorBlinkUsesCustomInterval" = false;
      "Workspace.terminalCopyOnSelect" = true;
      "Workspace.terminalCellHeightPercent" = 2.0; # companion of paneDensity = compact
      "Workspace.tabStyle" = "vertical";
      "Workspace.tabIconTintMode" = "off";
      "Workspace.sidebarPosition" = "left";
      # General > Startup: show a window when Rex opens
      "Workspace.showsWindowOnLaunch" = true;
      # CLI remote control & agent behaviour
      "rex.client.remoteControl" = true;
      "rex.agents.names-sessions" = true;
      # Updates: manual, never auto
      "RexAppUpdateAutomation" = "notify";
      "RexAppUpdateCheckFrequency" = "manual";
      "SUEnableAutomaticChecks" = false;
      "SUAutomaticallyUpdate" = false;
      # Skip first-run prompts on new machines
      "Onboarding.firstRun" = "done";
      "Shortcuts.newSessionSwapPrompt" = "asked";
      "Shortcuts.tabMoveArrowsPrompt" = "asked";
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

  programs.zsh = {
    enable = true;
    enableCompletion = true;
    enableGlobalCompInit = false;
    enableSyntaxHighlighting = true;
    enableFzfCompletion = true;
    enableAutosuggestions = true;
  };

  services.openssh.enable = true;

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

  launchd.user.agents.brew-cleanup = {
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

      StandardOutPath = "${primaryUserHome}/Library/Logs/brew-cleanup.log";
      StandardErrorPath = "${primaryUserHome}/Library/Logs/brew-cleanup.log";
    };
  };

  launchd.user.agents.chezmoi-update = {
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

      StandardOutPath = "${primaryUserHome}/Library/Logs/chezmoi-update.log";
      StandardErrorPath = "${primaryUserHome}/Library/Logs/chezmoi-update.log";
    };
  };

  launchd.user.agents.clash = {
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
        "${primaryUserHome}/.config/clash/config.yaml"
        "-d"
        "${primaryUserHome}/.local/state/clash"
      ];

      KeepAlive = true;
      RunAtLoad = true;

      StandardOutPath = "${primaryUserHome}/Library/Logs/clash.log";
      StandardErrorPath = "${primaryUserHome}/Library/Logs/clash.log";
    };
  };

  launchd.user.agents.clipaste = {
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

      StandardOutPath = "${primaryUserHome}/Library/Logs/clipaste.log";
      StandardErrorPath = "${primaryUserHome}/Library/Logs/clipaste.log";
    };
  };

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
    (callPackage ./pkg/container { })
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
    go
    gojq
    golangci-lint
    gopls
    hunk
    imagemagick
    jujutsu
    just
    just-lsp
    k6
    (callPackage ./pkg/kafka-cli { })
    kubectl
    (callPackage ./pkg/m1ddc { })
    mediainfo
    (mysql-shell.override {
      # nixpkgs 默认编译器 (clang 23) 编不过 protobuf 25.9，降到 llvm 21
      protobuf = (protobuf_25.override { abseil-cpp = abseil-cpp_202407; }).override {
        stdenv = pkgs.llvmPackages_21.stdenv;
      };
    })
    nmap
    nix-update
    nixd
    nixfmt
    oath-toolkit
    opencode
    oxfmt
    oxlint
    (callPackage ./pkg/pi-wrapped { })
    pnpm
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
    xh
    zig
    zig-shell-completions
    zls
    (callPackage ./pkg/zoreman { })
    zoxide
  ];
}
