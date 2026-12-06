{ config, lib, ... }:
{
  options.screenshots = {
    directory = lib.mkOption {
      type = lib.types.nullOr lib.types.str;
      default = null;
      example = "/Users/johndoe/Pictures/Screenshots";
      description = ''
        Screenshot save directory (System Settings → Screen Capture → "Save to").
        Must be an absolute path; ~ is not expanded in the plist.

        Setting it enables the module; leaving it `null` makes the import a
        no-op.
      '';
    };
  };

  config = lib.mkIf (config.screenshots.directory != null) {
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
