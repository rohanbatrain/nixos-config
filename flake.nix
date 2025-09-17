{
  description = "nix-config: nix-darwin + home-manager system config for sitar-2";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-utils.url = "github:numtide/flake-utils";
    nix-darwin.url = "github:nix-darwin/nix-darwin/master";
    nix-darwin.inputs.nixpkgs.follows = "nixpkgs";
    nix-homebrew.url = "github:zhaofengli/nix-homebrew";
    home-manager.url = "github:nix-community/home-manager";
    home-manager.inputs.nixpkgs.follows = "nixpkgs";
    # 👇 Added: Flake for a large collection of VS Code extensions
    nix-vscode-extensions.url = "github:nix-community/nix-vscode-extensions";
  };

  outputs = inputs@{ self, nixpkgs, nix-darwin, nix-homebrew, home-manager, nix-vscode-extensions, ... }:
    let
      system = "aarch64-darwin";
      user = "rohan";

      pkgs = import nixpkgs {
        inherit system;
        config = {
          allowUnfree = true;
          android_sdk.accept_license = true;
        };
      };

      homeConfiguration = import ./nix/home.nix { inherit pkgs lib; };
      darwinConfiguration = import ./nix/darwin.nix { inherit pkgs lib self nix-vscode-extensions; };

    in {
      darwinConfigurations."sitar-2" = nix-darwin.lib.darwinSystem {
        modules = [
          darwinConfiguration
          nix-homebrew.darwinModules.nix-homebrew
          home-manager.darwinModules.home-manager
          {
            nix-homebrew = {
              enable = true;
              enableRosetta = true;
              inherit user;
              autoMigrate = true;
            };
            home-manager.useGlobalPkgs = true;
            home-manager.useUserPackages = true;
            home-manager.users.${user} = homeConfiguration;
          }
        ];
      };
      # A reproducible TypeScript development shell. Enter with:
      #   nix develop .#aarch64-darwin.typescript
      devShells = {
        aarch64-darwin = {
          typescript = pkgs.mkShell {
            buildInputs = [
              pkgs.nodejs
              pkgs.pnpm
              pkgs.prisma
              pkgs.nodePackages.typescript
              pkgs.nodePackages."typescript-language-server"
              pkgs.nodePackages.eslint
              pkgs.nodePackages.prettier
              pkgs.turso-cli
              pkgs.uv
            ];
            shellHook = ''
              # Minimal, TTY-only welcome message
              if [ -t 1 ]; then
                printf 'Welcome to Nix Shell by RohanBatra\n'
              fi
            '';
          };
          python = pkgs.mkShell {
            buildInputs = let
              pyPkgs = if pkgs.lib.hasAttr "python312Packages" pkgs then pkgs.python312Packages
                       else if pkgs.lib.hasAttr "python311Packages" pkgs then pkgs.python311Packages
                       else pkgs.python38Packages;
              uvPkg = if pkgs.lib.hasAttr "uv" pyPkgs then pyPkgs.uv
                      else if pkgs.lib.hasAttr "pyuv" pyPkgs then pyPkgs.pyuv
                      else null;
            in [ pkgs.python311 pyPkgs.pip ] ++ (if uvPkg != null then [ uvPkg ] else []);
            shellHook = ''
              # Minimal, TTY-only welcome message for Python shell
              if [ -t 1 ]; then
                printf 'Welcome to Python Shell (uv) by RohanBatra\n'
              fi
            '';
          };
          flutter = pkgs.mkShell {
            buildInputs = [
              pkgs.flutter
              # androidsdk is included for emulator/adb tooling when needed
              pkgs.androidsdk
            ];
            shellHook = ''
              if [ -t 1 ]; then
                printf 'Welcome to Flutter Shell by RohanBatra\n'
              fi
            '';
          };
        };
      };
    };
}
