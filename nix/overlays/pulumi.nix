final: prev: {
  pulumi = prev.pulumi.overrideAttrs (finalAttrs: prevAttrs: {
    version = "3.280.0";
    src = prev.fetchFromGitHub {
      owner = "pulumi";
      repo = "pulumi";
      tag = "v${finalAttrs.version}";
      hash = "sha256-RNqBv/Uovi2SsNeFkdyGHbrY6he2k/bFRravt3ZolCk=";
      name = "pulumi";
    };
    vendorHash = "sha256-m+3pueWgVihPnxGG4yUfmt73l2WaJ7c50jtZdVGN3d4=";
    doCheck = false;
  });
}

