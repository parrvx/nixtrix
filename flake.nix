{
  description = "NixOS and Home Manager configuration";

  inputs = {
    # Usa o branch oficial do GitHub para melhor suporte ao flake.lock e cache binário
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";

    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs =
    inputs@{
      self,
      nixpkgs,
      home-manager,
      ...
    }:
    let
      system = "x86_64-linux";

      # Instância única do pkgs reaproveitada por todos os outputs padrão
      pkgs = import nixpkgs {
        inherit system;
        config.allowUnfree = true;
      };

      myPkgs = import ./modules/packages { inherit pkgs; };
    in
    {
      formatter.${system} = pkgs.nixfmt-tree;

      packages.${system} = myPkgs // {
        iso = self.nixosConfigurations.live.config.system.build.isoImage;
      };

      devShells.${system} = {
        default = import ./modules/shell { inherit pkgs; };
        python = import ./modules/shell/python.nix { inherit pkgs; };
        rust = import ./modules/shell/rust.nix { inherit pkgs; };
        pentest = import ./modules/shell/pentest.nix { inherit pkgs; };
      };

      nixosConfigurations = {
        nixtrix = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs myPkgs; };
          modules = [
            # Reutiliza exatamente o mesmo 'pkgs' já avaliado acima (evita avaliação dupla)
            { nixpkgs.pkgs = pkgs; }
            ./modules/hosts/nixtrix
          ];
        };

        live = nixpkgs.lib.nixosSystem {
          inherit system;
          specialArgs = { inherit inputs myPkgs; };
          modules = [
            # Permite pacotes unfree na ISO Live sem conflitar com overlays do instalador
            { nixpkgs.config.allowUnfree = true; }
            ./modules/hosts/live/configuration.nix
          ];
        };
      };

      homeConfigurations."parrvx@nixtrix" = home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = { inherit inputs myPkgs; };
        modules = [
          ./modules/home/users/parrvx
        ];
      };
    };
}
