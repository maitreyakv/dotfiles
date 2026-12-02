final: prev: {
  pulumiPackages = prev.pulumiPackages.overrideScope (pyFinal: pyPrev: {
    pulumi-python = pyPrev.pulumi-python.overrideAttrs (old: rec {
      version = "3.278.0";
      src = final.fetchFromGitHub {
        owner = "pulumi";
        repo = "pulumi";
        tag = "v${version}";
        hash = "sha256-RNqBv/Uovi2SsNeFkdyGHbrY6he2k/bFRravt3ZolCk=";
      };
      vendorHash = "sha256-6OeLpQNInbcqf1vqYkRGtAGzN8e+QmRHzlRAbNeiiyA=";
    });
  });
}
