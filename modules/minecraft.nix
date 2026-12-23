{ mc-serve, ... }:

{
  # ==========================================
  # Declarative Minecraft Server Configuration
  # Project Root: /home/amiel/Projects/RANDOM_PROJS/mc-serve
  # ==========================================
  imports = [
    mc-serve.nixosModules.default
  ];
}
