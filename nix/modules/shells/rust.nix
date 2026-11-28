{
  pkgs,
  ...
}:
{
  _class = "perSystem";
  devShells.rust = pkgs.mkShell {
    packages = with pkgs; [
      rustc
      cargo
      rust-analyzer
    ];
    nativeBuildInputs = with pkgs; [
      pkg-config
    ];
    buildInputs = with pkgs; [
      openssl
    ];
  };
}
