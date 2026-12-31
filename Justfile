set dotenv-load

install-nix:
    curl --proto '=https' --tlsv1.2 -sSf -L https://install.determinate.systems/nix | sh -s -- install --no-confirm

uninstall-nix:
    sudo /nix/nix-installer uninstall

[macos]
install-brew:
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"

[macos]
uninstall-brew:
    NONINTERACTIVE=1 /bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/uninstall.sh)"

[macos]
show-darwin-variant:
    @echo "Darwin variant: {{ env('DARWIN_VARIANT') }}"

[macos]
confirm-darwin-variant:
    #!/usr/bin/env bash
    echo "Darwin variant: {{ env('DARWIN_VARIANT') }}"
    read -p "Are you sure you want to continue? [y/N] " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then exit 1; fi

[macos]
setup-darwin: show-darwin-variant
    #!/usr/bin/env bash
    variant="{{ env('DARWIN_VARIANT') }}"
    sudo nix-channel --add https://nixos.org/channels/nixpkgs-unstable nixpkgs
    sudo nix-channel --add https://github.com/nix-darwin/nix-darwin/archive/master.tar.gz darwin
    sudo nix-channel --update

    sudo rsync -a --delete macos/ /etc/nix-darwin

    nix-build '<darwin>' -A darwin-rebuild
    ./result/bin/darwin-rebuild switch -I darwin-config=/etc/nix-darwin/configuration.nix -I darwin-variant=/etc/nix-darwin/variant/${variant}.nix
    rm -rf ./result

[macos]
rebuild: show-darwin-variant
    #!/usr/bin/env bash
    variant="{{ env('DARWIN_VARIANT') }}"
    sudo rsync -a --delete macos/ /etc/nix-darwin
    sudo darwin-rebuild switch -I darwin-config=/etc/nix-darwin/configuration.nix -I darwin-variant=/etc/nix-darwin/variant/${variant}.nix

[linux]
rebuild:
    nixos-rebuild switch --sudo

update:
    sudo nix-channel --update

rebuild-dotfiles:
    chezmoi update --apply --force

update-pi:
    pi update --extensions
    pi update --models

[macos]
upgrade: update rebuild rebuild-dotfiles update-pi
    brew update
    brew upgrade -y
    skl install

# 独立升级技能并同步 chezmoi（含 git commit/push）
[macos]
skills-upgrade:
    skl update
    chezmoi add ~/.agents/skills.yaml ~/.agents/skills.lock
    chezmoi apply --force ~/.agents/skills.yaml ~/.agents/skills.lock
    git -C ~/.local/share/chezmoi commit -S -m "sync: skills.yaml and skills.lock"
    git -C ~/.local/share/chezmoi push --force-with-lease

[linux]
upgrade: update rebuild rebuild-dotfiles update-pi

[macos]
upgrade-nix:
    sudo -i nix upgrade-nix
    sudo launchctl kickstart -k system/org.nixos.nix-daemon

# macOS: 用户级 + root 级旧代际 + store GC
[macos]
gc-nix:
    nix-collect-garbage -d
    sudo nix-collect-garbage -d
    sudo sh -c 'rm -rf /nix/var/nix/builds/*'

# Linux/NixOS: root 跑一次,连系统代际和旧启动项一起清
[linux]
gc-nix:
    sudo nix-collect-garbage -d

[macos]
uninstall-darwin:
    darwin-uninstaller
