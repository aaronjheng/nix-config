{
  lib,
  stdenvNoCC,
  fetchurl,
  makeWrapper,
  installAgentSkills,
  nodejs,
}:

stdenvNoCC.mkDerivation (finalAttrs: {
  pname = "chrome-devtools-cli";
  version = "1.17.0";
  strictDeps = true;
  __structuredAttrs = true;

  src = fetchurl {
    url = "https://registry.npmjs.org/chrome-devtools-mcp/-/chrome-devtools-mcp-${finalAttrs.version}.tgz";
    hash = "sha256-wdc528GzNFveQIXM5tke1N5Md8wIDQIBln7tlBvZoAM=";
  };

  sourceRoot = "package";

  nativeBuildInputs = [
    makeWrapper
    installAgentSkills
  ];

  dontBuild = true;

  installPhase = ''
    runHook preInstall

    mkdir -p $out/lib/chrome-devtools-mcp
    # Bundled output + ESM context; skills/ handled by installAgentSkills.
    cp -r out package.json $out/lib/chrome-devtools-mcp/

    # Upstream entry points: chrome-devtools-mcp (MCP), chrome-devtools (CLI).
    for bin in chrome-devtools-mcp chrome-devtools; do
      makeWrapper ${lib.getExe nodejs} $out/bin/$bin \
        --add-flags "$out/lib/chrome-devtools-mcp/out/Default/gen/src/bin/$bin.js"
    done

    runHook postInstall
  '';

  postFixup = ''
    # Silence the upstream update check (misleading "npm install" hint).
    for bin in chrome-devtools-mcp chrome-devtools; do
      wrapProgram $out/bin/$bin --set CHROME_DEVTOOLS_MCP_NO_UPDATE_CHECKS 1
    done
  '';

  meta = {
    description = "Chrome DevTools CLI and MCP server for AI agents";
    homepage = "https://github.com/ChromeDevTools/devtools-frontend/tree/main/for_agents";
    changelog = "https://github.com/ChromeDevTools/devtools-frontend/blob/main/for_agents/CHANGELOG.md";
    license = lib.licenses.asl20;
    mainProgram = "chrome-devtools";
    platforms = lib.platforms.unix;
  };
})
