# Edit this configuration file to define what should be installed on
# your system.  Help is available in the configuration.nix(5) man page
# and in the NixOS manual (accessible by running ‘nixos-help’).

{ _config, pkgs, lib, ... }:

let
  # TODO: deduplicate w/ nix/apps.nix
  ckb-next-custom = pkgs.ckb-next.overrideAttrs (final: prev: {
    cmakeFlags = prev.cmakeFlags ++ [ "-DUSE_DBUS_MENU=0" ];
  });

  addNatalia = (builtins.getEnv "ADD_NATALIA") == "1";
  rtx3070 = (builtins.getEnv "RTX_3070") == "1";
in

{
  imports =
    [ # Include the results of the hardware scan.
      /etc/nixos/hardware-configuration.nix
    ] ++ lib.optionals rtx3070 [
      ../../nix/nvidia.nix
      ../../nix/ollama.nix
    ];

  # Bootloader.
  boot.loader.systemd-boot.enable = true;
  boot.loader.efi.canTouchEfiVariables = true;

  networking.hostName = "nixos"; # Define your hostname.
  # networking.wireless.enable = true;  # Enables wireless support via wpa_supplicant.

  # Configure network proxy if necessary
  # networking.proxy.default = "http://user:password@proxy:port/";
  # networking.proxy.noProxy = "127.0.0.1,localhost,internal.domain";

  # Enable networking
  networking.networkmanager.enable = true;

  # Allow Temporal server traffic for Krevera Cloud development
  networking.firewall.interfaces."br-krevera".allowedTCPPorts = [ 7233 ];

  # Set your time zone.
  time.timeZone = "America/New_York";

  # Select internationalisation properties.
  i18n.defaultLocale = "en_US.UTF-8";

  i18n.extraLocaleSettings = {
    LC_ADDRESS = "en_US.UTF-8";
    LC_IDENTIFICATION = "en_US.UTF-8";
    LC_MEASUREMENT = "en_US.UTF-8";
    LC_MONETARY = "en_US.UTF-8";
    LC_NAME = "en_US.UTF-8";
    LC_NUMERIC = "en_US.UTF-8";
    LC_PAPER = "en_US.UTF-8";
    LC_TELEPHONE = "en_US.UTF-8";
    LC_TIME = "en_US.UTF-8";
  };

  # Enable the X11 windowing system.
  services.xserver.enable = true;

  # Enable envfs for binary links
  services.envfs.enable = true;

  # Enable the GNOME Desktop Environment.
  services.displayManager.gdm.enable = true;
  services.desktopManager.gnome.enable = true;

  # Configure keymap in X11
  services.xserver.xkb = {
    layout = "us";
    variant = "";
  };

  # Enable CUPS to print documents.
  services.printing.enable = true;

  # Enable sound with pipewire.
  services.pulseaudio.enable = false;
  security.rtkit.enable = true;
  services.pipewire = {
    enable = true;
    alsa.enable = true;
    alsa.support32Bit = true;
    pulse.enable = true;
    # If you want to use JACK applications, uncomment this
    #jack.enable = true;

    # use the example session manager (no others are packaged yet so this is enabled by default,
    # no need to redefine it in your config for now)
    #media-session.enable = true;
  };

  # Enable touchpad support (enabled default in most desktopManager).
  # services.xserver.libinput.enable = true;

  # Allow certain unfree applications for work
  nixpkgs.config.allowUnfreePredicate = pkg: builtins.elem (lib.getName pkg) [
    "cccl"
    "cuda_crt"
    "cuda_cudart"
    "cuda_nvcc"
    "cuda_nvrtc"
    "libcublas"
    "libnvvm"
    "nvidia-settings"
    "nvidia-x11"
    "slack"
    "steam"
    "steam-unwrapped"
  ];

  nixpkgs.overlays = [
    (import  ../../nix/overlays/pulumi.nix)
    (import  ../../nix/overlays/pulumi-python.nix)
  ];

  # Define a user account. Don't forget to set a password with ‘passwd’.
  users.users.maitreya = {
    isNormalUser = true;
    description = "Maitreya";
    extraGroups = [ "networkmanager" "wheel" "docker" ];
    shell = pkgs.zsh;
    packages = [] 
      ++ import ../../nix/tools.nix { inherit pkgs; }
      ++ import ../../nix/apps.nix { inherit pkgs; };
  };

  # TODO: Fix Redshift?

  # Provide geographic location
  location.provider = "manual";
  location.latitude = 42.37;
  location.longitude = 71.19;

  # Enable Redshift for nice lighting in the evening
  services.redshift.enable = true;
  services.redshift.temperature.night = 1000;

  # Natalia's account for home machine
  users.users.natalia = lib.mkIf addNatalia {
    isNormalUser = true;
    description = "Natalia";
    shell = pkgs.zsh;
  };

  # Use a one-shot systemd service to create SSH key
  systemd.services.generateSshKey = {
    description = "Generate RSA SSH Key";
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      Type = "oneshot";
      RemainAfterExit = true;
      ExecStart = "${pkgs.bash}/bin/bash -c 'test -f $HOME/.ssh/id_rsa || ${pkgs.openssh}/bin/ssh-keygen -t rsa -b 4096 -f $HOME/.ssh/id_rsa'";
      User = "maitreya";
    };
  };


  # ckb-next for corsair keyboard lights
  systemd.services.ckb-next-daemon = {
    enable = true;
    wantedBy = [ "multi-user.target" ];
    serviceConfig = {
      ExecStart = "${ckb-next-custom}/bin/ckb-next-daemon --hwload=always";
    };
  };

  # Start ckb-next, https://wiki.nixos.org/wiki/Corsair#Limitations
  environment.etc."xdg/autostart/ckb-next.desktop".text = ''
    [Desktop Entry]
    Type=Application
    Name=ckb-next
    Exec=${ckb-next-custom}/bin/ckb-next -b
    X-GNOME-Autostart-enabled=true
  '';

  systemd.user.services.rustup-default-stable = {
    description = "Install, update, and repair the stable Rust toolchain";
    wantedBy = [ "default.target" ];
    after = [ "network-online.target" ];
    unitConfig.ConditionUser = "maitreya";
    path = [ pkgs.rustup ];
    serviceConfig = {
      Type = "oneshot";
    };
    script = ''
      rustup default stable
      rustup update stable
      if ! rustup run stable cargo --version ||
        ! rustup run stable rustc --version; then
        echo "Stable Rust toolchain is broken; reinstalling"
        rustup toolchain uninstall stable
        rustup default stable
      fi
      rustup run stable cargo --version
      rustup run stable rustc --version
    '';
  };

  fonts.packages = with pkgs; [
    nerd-fonts.jetbrains-mono
  ];

  # GNOME configuration
  programs.dconf.profiles.user.databases = [
    {
      lockAll = true; # prevents overriding
      settings = {
        "org/gnome/desktop/interface" = {
          monospace-font-name = "JetBrainsMono Nerd Font";
          color-scheme = "prefer-dark";
        };
        "org/gnome/desktop/session".idle-delay = lib.gvariant.mkUint32 0;
        "org/gnome/settings-daemon/plugins/power" = {
          sleep-inactive-ac-type = "nothing";
          sleep-inactive-battery-type = "nothing";
        };
      };
    }
  ];

  # Steam LOL
  programs.steam.enable = true;
  hardware.graphics = {
    enable = true;
    enable32Bit = true;
  };

  # JAVA install
  programs.java.enable = true;
  programs.java.package = pkgs.jdk;

  virtualisation.docker.enable = true;

  programs.zsh.enable = true;

  # Configure Antidote to run with ZSH shells
  programs.zsh.interactiveShellInit = ''
    source ${pkgs.antidote}/share/antidote/antidote.zsh
    antidote load
  '';

  # Install firefox and set as default browser
  programs.firefox.enable = true;
  xdg.mime.defaultApplications = {
    "x-scheme-handler/http" = "firefox.desktop";
    "x-scheme-handler/https" = "firefox.desktop";
    "text/html" = "firefox.desktop";
  };

  # Allow OpenClaw install
  nixpkgs.config.permittedInsecurePackages = [
    "openclaw-2026.5.7"
  ];


  # Fix for uv dynamically-linked Python
  # https://nixos.org/manual/nixpkgs/unstable/#sec-uv
  programs.nix-ld.enable = true;

  # List packages installed in system profile. To search, run:
  # $ nix search wget
  environment.systemPackages = with pkgs; [
    gnomeExtensions.pop-shell
    gnome-network-displays
  ];

  # Required for Miracast support in GNOME Network Displays
  xdg.portal.enable = true;
  xdg.portal.xdgOpenUsePortal = true;
  xdg.portal.extraPortals = [
    pkgs.xdg-desktop-portal-gnome
    pkgs.xdg-desktop-portal-wlr
  ];
  networking.firewall.trustedInterfaces = [ "p2p-wl+" ];
  networking.firewall.allowedTCPPorts = [ 7236 7250 ];
  networking.firewall.allowedUDPPorts = [ 7236 5353 ];

  # Some programs need SUID wrappers, can be configured further or are
  # started in user sessions.
  # programs.mtr.enable = true;
  # programs.gnupg.agent = {
  #   enable = true;
  #   enableSSHSupport = true;
  # };

  # List services that you want to enable:

  # Enable the OpenSSH daemon.
  # services.openssh.enable = true;

  # Open ports in the firewall.
  # networking.firewall.allowedTCPPorts = [ ... ];
  # networking.firewall.allowedUDPPorts = [ ... ];
  # Or disable the firewall altogether.
  # networking.firewall.enable = false;

  # Blacklist for exposed certificates
  security.pki.caCertificateBlacklist = [
    "Comodo AAA Services root"
  ];

  # TODO: Figure out how to install latest version of pulumi

  # This value determines the NixOS release from which the default
  # settings for stateful data, like file locations and database versions
  # on your system were taken. It‘s perfectly fine and recommended to leave
  # this value at the release version of the first install of this system.
  # Before changing this value read the documentation for this option
  # (e.g. man configuration.nix or on https://nixos.org/nixos/options.html).
  system.stateVersion = "25.11"; # Did you read the comment?

  nix.settings.experimental-features = [
    "nix-command"
    "flakes"
  ];
}
