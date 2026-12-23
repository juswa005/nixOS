{ config, pkgs, ... }:

{
  environment.shellAliases = {
    # Basic commands
    l = "ls -l";
    la = "ls -la";
    c = "clear";
    n = "nvim";
    dps = "docker ps";
    dcu = "docker compose up --build -d";
    dcd = "docker compose down"; 
    fz = "fzf --preview='bat --style=plain --color=always {}'";
    f = "frieren";
    ctf = "/home/amiel/Documents/H4G_26/start_ctf.sh";
    dm = "cd ~/Notebooks && python3 -m venv .venv && source .venv/bin/activate.fish && jupyter-notebook";


    # System update
    nrs = "nh os switch";

    # System Delete Garbage
    ngc = "nh clean all";
  };

  environment.systemPackages = [
    (pkgs.writeShellScriptBin "ghc" ''
      if [ -z "$1" ]; then
        echo "Error: Commit message required."
        echo "Usage: ghc \"your commit message\""
        exit 1
      fi
      
      sudo git add .
      sudo git commit -m "$1"
      sudo git push
    '')
  ];
}
