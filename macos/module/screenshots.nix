{ config, lib, ... }:
{
  options.screenshots = {
    directory = lib.mkOption {
      type = lib.types.str;
      default = "/Users/${config.system.primaryUser}/Pictures/Screenshots";
      description = ''
        Screenshot save directory (System Settings → Screen Capture → "Save to").
        Must be an absolute path; ~ is not expanded in the plist.
      '';
    };
  };

  config = {
    system.defaults.screencapture.location = config.screenshots.directory;

    # macOS does not create the target directory itself, and the activation
    # phase runs as root, so the directory has to be created and handed back
    # to the primary user - otherwise screenshots fail silently.
    system.activationScripts.preActivation.text = ''
      mkdir -p "${config.screenshots.directory}"
      chown "${config.system.primaryUser}" "${config.screenshots.directory}"
    '';
  };
}
