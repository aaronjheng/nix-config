{ config, lib, ... }:

let
  cfg = config.screenshots;
  screenshotDir = "/Users/${config.system.primaryUser}/${cfg.directory}";
in
{
  options.screenshots = {
    directory = lib.mkOption {
      type = lib.types.str;
      default = "Pictures/Screenshots";
      description = ''
        Screenshot save directory, relative to the primary user's home
        (System Settings → Screen Capture → "Save to").
      '';
    };
  };

  config = {
    system.defaults.screencapture.location = screenshotDir;

    # macOS does not create the target directory itself, and the activation
    # phase runs as root, so the directory has to be created and handed back
    # to the primary user - otherwise screenshots fail silently.
    system.activationScripts.preActivation.text = ''
      mkdir -p "${screenshotDir}"
      chown "${config.system.primaryUser}" "${screenshotDir}"
    '';
  };
}
