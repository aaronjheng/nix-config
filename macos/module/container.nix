# Apple container runtime: user-session API server.
#
# launchd-managed here so darwin-rebuild rewrites the plist and it always
# points at the current nix store path. Upstream's `container system start`
# registers a one-shot plist hardcoded to the install location, which goes
# stale after every rebuild (and the old path eventually gets GC'd).
{ pkgs, ... }:

let
  # The repo's container package; nixpkgs' own `container` is older (1.5.0).
  container = pkgs.callPackage ../pkg/container { };
in
{
  launchd.user.agents.container-apiserver = {
    environment.CONTAINER_INSTALL_ROOT = "${container}";
    serviceConfig = {
      # Upstream label so `container system status/stop` recognize the job
      # (nix-darwin would otherwise name it org.nixos.container-apiserver)
      Label = "com.apple.container.apiserver";
      ProgramArguments = [
        "${container}/bin/container-apiserver"
        "start"
      ];
      RunAtLoad = true;
      MachServices."com.apple.container.apiserver" = true;
      LimitLoadToSessionType = [
        "Aqua"
        "Background"
        "System"
      ];
    };
  };
}
