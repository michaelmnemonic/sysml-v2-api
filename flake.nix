{
  description = "Experiements with the SysML v2 API";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs?ref=nixos-unstable";
    sbt = {
      url = "github:zaninime/sbt-derivation";
      inputs.nixpkgs.follows = "nixpkgs";
    };
  };

  outputs = {
    self,
    nixpkgs,
    sbt
  }: let
    # Define 'forAllSystems' for properties that shall be build for x86_64 *and* aarch64
    systems = ["x86_64-linux" "aarch64-linux"];
    forAllSystems = nixpkgs.lib.genAttrs systems;
    pkgs = forAllSystems (system: nixpkgs.legacyPackages.${system});
  in {
    packages = forAllSystems (system: {
      sysmlv2-api-services = pkgs.${system}.callPackage packages/sysml-v2-api-services.nix {
        mkSbtDerivation = sbt.mkSbtDerivation.${system};
      };
      default = self.packages.${system}.sysmlv2-api-services;
    });
    devShells = forAllSystems (system: {
      default = pkgs.${system}.mkShell {
        buildInputs = with pkgs.${system}; [
          # basics
          gitMinimal

          # java
          sbt-extras
          jdk11

          nil
          alejandra
        ];
      };
    });
  };
}
