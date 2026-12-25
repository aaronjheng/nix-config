{
  lib,
  stdenv,
  fetchFromGitHub,
  zig_0_17,
  testers,
  installShellFiles,
}:
let
  zig = zig_0_17;
in
stdenv.mkDerivation (finalAttrs: {
  pname = "zoreman";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "aaronjheng";
    repo = "zoreman";
    rev = "dd933f44f7372e06d82bda6860d8b67ce2834a2b";
    hash = "sha256-dH/hkFKEYIy14CJIDb2Un2GTeNNLLEKAKojGkS6gtEA=";
  };

  zigDeps = zig.fetchDeps {
    inherit (finalAttrs) src pname version;
    hash = "sha256-lXzUBSvIwwih+FyAuTZIWfqomCu9bj2pVHydQk7esHY=";
  };

  postConfigure = ''
    ln -sf ${finalAttrs.zigDeps} "$ZIG_GLOBAL_CACHE_DIR/p"
  '';

  nativeBuildInputs = [
    zig
    installShellFiles
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd zoreman \
      --bash <($out/bin/zoreman completion bash) \
      --zsh <($out/bin/zoreman completion zsh) \
      --fish <($out/bin/zoreman completion fish)
  '';

  passthru.tests.version = testers.testVersion {
    package = finalAttrs.finalPackage;
    command = "zoreman version";
  };

  meta = {
    description = "Foreman clone in Zig";
    homepage = "https://github.com/aaronjheng/zoreman";
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ aaronjheng ];
    mainProgram = "zoreman";
  };
})
