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
    rev = "5f2ff474c6cb23fd71ba3e989924be319b65b899";
    hash = "sha256-3th+h8KoUVv9YK5T9szJJnhYkilpOxPO4Y6PGqsl1Nw=";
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
    license = lib.licenses.bsd3;
    maintainers = with lib.maintainers; [ aaronjheng ];
    mainProgram = "skl";
  };
})
