{
  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    antigravity-nix = {
      url = "github:jacopone/antigravity-nix";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    antigravity-usage-monitor = {
      url = "github:juswa005/antigravity-usage-monitor";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    sonora = {
      url = "github:nolight132/sonora";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    herdr = {
      url = "github:herdrdev/herdr";
    };
    nix-minecraft = {
      url = "github:Infinidoge/nix-minecraft/b1f2c99fe8e1c6792d6d49add9315c68cd7b11fa";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    mc-serve = {
      url = "git+file:///home/amiel/Projects/RANDOM_PROJS/mc-serve";
      inputs.nixpkgs.follows = "nixpkgs";
      inputs.nix-minecraft.follows = "nix-minecraft";
    };
  };

  outputs = { self, nixpkgs, antigravity-nix, antigravity-usage-monitor, sonora, herdr, nix-minecraft, mc-serve, ... }: {
    nixosConfigurations.nixos = nixpkgs.lib.nixosSystem {
      system = "x86_64-linux";
      specialArgs = { inherit antigravity-nix antigravity-usage-monitor nix-minecraft mc-serve; };
      modules = [
        ./configuration.nix
        antigravity-usage-monitor.nixosModules.default
        {
          environment.systemPackages = [
            antigravity-nix.packages.x86_64-linux.default # Base App
            antigravity-nix.packages.x86_64-linux.google-antigravity-ide # IDE
            antigravity-nix.packages.x86_64-linux.google-antigravity-cli # CLI
            sonora.packages.x86_64-linux.default
            herdr.packages.x86_64-linux.default
          ];
        }
      ];
    };
  };
}
