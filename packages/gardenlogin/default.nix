{
  buildGoModule,
  fetchFromGitHub,
  installShellFiles,
}:
buildGoModule rec {
  pname = "gardenlogin";
  version = "0.12.0";

  src = fetchFromGitHub {
    owner = "gardener";
    repo = "gardenlogin";
    rev = "v${version}";
    hash = "sha256-IOy0FqEXYEkg7R0jxP1k79CZ7pGag3Q4jNJICom/5yU=";
  };
  vendorHash = "sha256-pwzUIke4Lqoz9rPz9Pn/+9etolKv1sRDs3Tm+U/rVRE=";

  postPatch = ''
    substituteInPlace cmd/version.go \
      --replace-fail '"short", o.Short,' '"short", true,'
  '';

  env.CGO_ENABLED = 0;

  doCheck = false;

  ldflags = [
    "-s"
    "-w"
    "-X k8s.io/component-base/version.gitVersion=v${version}"
  ];

  nativeBuildInputs = [ installShellFiles ];

  postInstall = ''
    ln -s $out/bin/${pname} $out/bin/kubectl-${pname}
  '';
}
