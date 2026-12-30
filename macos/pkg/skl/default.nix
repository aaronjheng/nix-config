{
  lib,
  stdenv,
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
  go_1_27,
}:

(buildGoModule.override { go = go_1_27; }) (finalAttrs: {
  pname = "skl";
  version = "1.0.0";

  src = fetchFromGitHub {
    owner = "aaronjheng";
    repo = "skl";
    rev = "a1511a1b8f65b1ec58f33978f06e558547f6eddb";
    hash = "sha256-Wi3hZ4uTDcsbjDZkg7+lAAWf9NV5JxxvoUI9C22NDK4=";
  };

  vendorHash = "sha256-uomQ1ydcT57Z0c+ZAIVubUquijbrLL513dF5ur3kE6U=";

  nativeBuildInputs = [
    installShellFiles
  ];

  ldflags = [
    "-s"
  ];

  postInstall = lib.optionalString (stdenv.buildPlatform.canExecute stdenv.hostPlatform) ''
    installShellCompletion --cmd skl \
      --bash <($out/bin/skl completion bash) \
      --fish <($out/bin/skl completion fish) \
      --zsh <($out/bin/skl completion zsh)
  '';

  meta = {
    homepage = "https://github.com/aaronjheng/skl";
    description = "Skill manager for agent skills (vercel/skills replacement)";
    license = lib.licenses.asl20;
    maintainers = with lib.maintainers; [ aaronjheng ];
    mainProgram = "skl";
  };
})
