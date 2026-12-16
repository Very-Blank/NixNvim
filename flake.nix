{
  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    nvf.url = "github:NotAShelf/nvf";
    nvf.inputs.nixpkgs.follows = "nixpkgs";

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
