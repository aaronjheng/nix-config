{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  installAgentSkills,
  nodejs,
  versionCheckHook,
  nix-update-script,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "chrome-devtools";
  version = "1.17.0";
  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://registry.npmjs.org/chrome-devtools/-/chrome-devtools-${finalAttrs.version}.tgz";
    hash = "sha256-xw3yupg6nLCvWvvk2HbSsMo8YXjkMrgqKfskWKLFTjs=";
  };

  sourceRoot = "package";

  nativeBuildInputs = [
    makeWrapper
    installAgentSkills
  ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/chrome-devtools
    # Bundled output + ESM context; skills/ handled by installAgentSkills.
    cp -r out package.json $out/lib/chrome-devtools/

    # Upstream entry points: chrome-devtools-mcp (MCP), chrome-devtools (CLI).
    for bin in chrome-devtools-mcp chrome-devtools; do
      makeWrapper ${lib.getExe nodejs} $out/bin/$bin \
        --add-flags "$out/lib/chrome-devtools/out/Default/gen/src/bin/$bin.js"
    done

    runHook postInstall
  '';

  postFixup = ''
    # Silence the upstream update check (misleading "npm install" hint).
    for bin in chrome-devtools-mcp chrome-devtools; do
      wrapProgram $out/bin/$bin --set CHROME_DEVTOOLS_MCP_NO_UPDATE_CHECKS 1
    done
  '';

  nativeInstallCheckInputs = [ versionCheckHook ];
  doInstallCheck = true;

  passthru.updateScript = nix-update-script { };

  meta = {
    description = "Chrome DevTools CLI and MCP server for AI agents";
    homepage = "https://github.com/ChromeDevTools/devtools-frontend/tree/main/for_agents";
    changelog = "https://github.com/ChromeDevTools/devtools-frontend/blob/main/for_agents/CHANGELOG.md";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ aaronjheng ];
    mainProgram = "chrome-devtools";
    platforms = lib.platforms.unix;
  };
})
