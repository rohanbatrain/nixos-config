{ pkgs, lib, ... }:

{
  home.username = "rohan";
  home.stateVersion = "24.05";

  # 👇 Added: Declarative VS Code extensions managed by home-manager
  programs.vscode = {
    enable = true;
    # 👇 This makes the `vscode-extensions` packages available
    package = pkgs.vscode-with-extensions;
    # 👇 The list of extensions to install
    extensions = with pkgs.vscode-extensions; [
      # Community
      vscode-icons-team.vscode-icons
      # Official
      ms-vscode.cpptools
      ms-python.python
      # From nix-vscode-extensions
      github.copilot
      github.copilot-chat
    ];
  };

  home.packages = with pkgs; [
    nix-update # For keeping flakes up-to-date
    htop
    fzf
  ];

  programs.git = {
    enable = true;
    userName = "Rohan Batra";
    userEmail = "rohan.batra1506@gmail.com";
  };

  programs.zsh = {
      enable = true;
      oh-my-zsh.enable = true;
      oh-my-zsh.theme = "agnoster";
      oh-my-zsh.plugins = [ "git" "zsh-autosuggestions" "zsh-syntax-highlighting" ];
      shellAliases = {
        "g" = "git";
      };
  };
      
  # home.sessionVariables = {
  #   SSH_AUTH_SOCK = "/Users/rohan/.bitwarden-ssh-agent.sock";
  #   SECOND_BRAIN_DATABASE_CONFIG_PATH = "/Users/rohan/Documents/repos/second_brain_database/.sbd";
  # };

  programs.home-manager.enable = true;
  # Enable direnv so projects can auto-load flake dev shells via .envrc
  programs.direnv.enable = true;

  # 👇 Activation hook: clone or update repos (with GIT_SSH_COMMAND)
  home.activation.cloneRepos = lib.hm.dag.entryAfter [ "writeBoundary" ] ''
    reposDir="$HOME/Documents/repos"
    mkdir -p "$reposDir"

    clone_or_update () {
      local url="$1"
      local dest="$reposDir/$(basename "$url" .git)"
      if [ -d "$dest/.git" ]; then
        echo "Pulling latest changes in $dest"
        # Use `git pull` to update the repo
        (cd "$dest" && GIT_SSH_COMMAND="ssh -i ~/.ssh/id_rsa" git pull) || true
      else
        echo "Cloning $url to $dest"
        # Use `git clone` to get the repo
        GIT_SSH_COMMAND="ssh -i ~/.ssh/id_rsa" git clone "$url" "$dest" || true
      fi
    }

    clone_or_update git@github.com:rohanbatrain/emotion_tracker.git
    clone_or_update git@github.com:rohanbatrain/second_brain_database.git
    clone_or_update git@github.com:rohanbatrain/rohan_batra.git
    clone_or_update git@github.com:rohanbatrain/Portfolio.git
    clone_or_update git@github.com:rohanbatrain/docker-compose-setup.git
  '';
  # After cloning repos, run `direnv allow` in the project so the env is trusted
  home.activation.ensureDirenvAllowed = lib.hm.dag.entryAfter [ "cloneRepos" ] ''
    projectDir="$HOME/Documents/repos/rohan_batra"
    if [ -f "$projectDir/.envrc" ]; then
      echo "Running direnv allow in $projectDir"
      # Use the direnv provided by Nix to allow the envrc
      (cd "$projectDir" && ${pkgs.direnv}/bin/direnv allow) || true
    else
      echo "No .envrc in $projectDir; skipping direnv allow"
    fi
  '';
}
