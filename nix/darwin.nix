{ pkgs, config, lib, nix-vscode-extensions, ... }:

{
  nixpkgs.config.allowUnfree = true;
  # 👇 Added: This overlay makes the `vscode-extensions` packages available
  nixpkgs.overlays = [
    nix-vscode-extensions.overlays.default
  ];
  
  users.users.rohan = {
    home = "/Users/rohan";
    name = "rohan";
  };

  environment.systemPackages = [
    pkgs.vim
    pkgs.htop
    pkgs.git
    pkgs.wget
    pkgs.curl
    pkgs.unzip
    pkgs.jq
    pkgs.ripgrep
    pkgs.fd
    pkgs.bat
    pkgs.unrar
  ];

  security.pam.services.sudo_local.touchIdAuth = true;
  
  homebrew = {
    user = "rohan";
    enable = true;
    brews = [ "mas" "gh" "docker-compose" "python-tk" "redis"];
    casks = [ "warp" "github" "docker" "utm" "brave-browser" "localsend" "anki" "transmission" ];
    masApps = {
      "Bitwarden"= 1352778147;
    };
    # onActivation.cleanup = "zap";
  };
  
  fonts.packages = [ pkgs.nerd-fonts.jetbrains-mono ];

  nix.settings.experimental-features = [ "nix-command" "flakes" ];

  system.configurationRevision = self.rev or self.dirtyRev or null;
  system.stateVersion = 6;
  nixpkgs.hostPlatform = "aarch64-darwin";

  system.activationScripts.applications.text = let
  in pkgs.lib.mkForce ''
    # Link applications to /Applications
    # This is a bit of a hack to get around the fact that
    # nix-darwin doesn't link applications to /Applications
    # by default.
    for app in /nix/store/*-darwin-system-applications/Applications/*; do
      ln -sf "$app" "/Applications/Nix"
    done
  '';
}
