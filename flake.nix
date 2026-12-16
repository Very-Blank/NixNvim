{
  inputs = {
    nixpkgs = {
      url = "https://channels.nixos.org/nixos-unstable/nixexprs.tar.zst";
    };

    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };

    colors = {
      url = "github:Very-Blank/colors";
    };
  };

  outputs = {
    self,
    nixpkgs,
    ...
  } @ inputs: let
    systems = [
      "x86_64-linux"
      "aarch64-linux"
      "x86_64-darwin"
      "aarch64-darwin"
    ];

    forAllSystems = nixpkgs.lib.genAttrs systems;
  in {
    formatter = forAllSystems (system: nixpkgs.legacyPackages.${system}.alejandra);

    packages = forAllSystems (system: {
      default = let
        pkgs = nixpkgs.legacyPackages.${system};
        lib = pkgs.lib;
      in
        lib.makeOverridable (
          module:
            (inputs.nvf.lib.neovimConfiguration {
              inherit pkgs;
              extraSpecialArgs = {colors = inputs.colors;};

              modules = [
                ({...}: {
                  imports = [
                    inputs.colors.nixosModules.default
                    module
                    ./modules
                  ];
                })
              ];
            }).neovim
        ) {};
    });
  };
}
