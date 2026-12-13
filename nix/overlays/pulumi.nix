final: prev: {
  pulumi = prev.pulumi.overrideAttrs (finalAttrs: prevAttrs: {
    version = "3.280.0";
    src = prev.fetchFromGitHub {
      owner = "pulumi";
      repo = "pulumi";
      tag = "v${finalAttrs.version}";
      hash = "sha256-RbNcoVdFjonu3zqAM3vgGzGWeQ/WvbC6zf74uZ1SvhQ=";
      name = "pulumi";
    };
    vendorHash = "sha256-Ud79mdIKooYzaWajM474FON6fLUwBMCbv0cF1IvZz3Y=";
    doCheck = false;
  });
}

