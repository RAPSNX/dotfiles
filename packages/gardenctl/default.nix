{
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:
buildGoModule rec {
  pname = "gardenctl";
  version = "2.20.0";

  src = fetchFromGitHub {
    owner = "gardener";
    repo = "gardenctl-v2";
    rev = "v${version}";
    hash = "sha256-8SM0ffULYmqpMv17LkRsxNWf0szU9z77Eot6BykjxOI=";
  };

  vendorHash = "sha256-fEOZK1ci37gFUkbnx7J3ThhgtNMr36xZfu4DkyE7/IA=";

  postPatch = ''
    substituteInPlace pkg/cmd/version/version.go \
      --replace-fail '"short", o.Short,' '"short", true,'
  '';

  subPackages = [ "/" ];

  env.CGO_ENABLED = 0;

  doCheck = false;

  ldflags = [
    "-s"
    "-w"
    "-X k8s.io/component-base/version.gitVersion=v${version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    mv $out/bin/{gardenctl-v2,${pname}}

    installShellCompletion --cmd ${pname} \
        --zsh  <($out/bin/${pname} completion zsh) \
        --bash <($out/bin/${pname} completion bash) \
        --fish <($out/bin/${pname} completion fish)
  '';
}
