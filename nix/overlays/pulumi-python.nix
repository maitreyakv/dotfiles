final: prev: {
  pulumiPackages = prev.pulumiPackages.overrideScope (pyFinal: pyPrev: {
    pulumi-python = pyPrev.pulumi-python.overrideAttrs (old: rec {
      version = "3.280.0";
      src = final.fetchFromGitHub {
        owner = "pulumi";
        repo = "pulumi";
        tag = "v${version}";
        hash = "sha256-RbNcoVdFjonu3zqAM3vgGzGWeQ/WvbC6zf74uZ1SvhQ=";
      };
      vendorHash = "sha256-rDL0ffmuIB+jvBF7uoWC/VnEJm7EzhblsB/M0ZwaUpc=";
    });
  });
}
