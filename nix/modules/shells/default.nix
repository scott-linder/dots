{ ... }: {
  _class = "flake";
  perSystem = { ... }: {
    imports = [
      ./llvm.nix
      ./rock.nix
      ./rust.nix
    ];
  };
}
