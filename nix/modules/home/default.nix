{
  inputs,
  self,
  ...
}:
{
  _class = "flake";
  imports = [
    ./modules.nix
  ];
  perSystem =
    {
      pkgs,
      ...
    }:
    {
      legacyPackages.homeConfigurations.default = inputs.home-manager.lib.homeManagerConfiguration {
        inherit pkgs;
        extraSpecialArgs = {
          homeModules = self.homeModules;
        };
        modules = [
          {
            home.stateVersion = "25.11";
            nix.registry = {
              # We want `nix` commands to use the same (already cached)
              # nixpkgs so e.g. `nix develop` doesn't first have to
              # download the latest nixpkgs archive.
              nixpkgs.flake = inputs.nixpkgs;
              # A shorter shorthand for the nixpkgs flake
              np.flake = inputs.nixpkgs;
            };
          }
          ./impure.nix
        ];
      };
    };
}
