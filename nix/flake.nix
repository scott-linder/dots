{
  description = "scott's dots";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixpkgs-unstable";
    flake-parts.url = "github:hercules-ci/flake-parts";
    easy-hosts.url = "github:tgirlcloud/easy-hosts";
    neovim-nightly-overlay = {
      url = "github:nix-community/neovim-nightly-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    nix-darwin = {
      url = "github:nix-darwin/nix-darwin/master";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    home-manager = {
      url = "github:nix-community/home-manager";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    cm = {
      url = "github:ROCm/cm";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    praddle = {
      url = "github:slinder1/praddle";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    v = {
      url = "github:scott-linder/v";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    telescope-find-pickers-nvim = {
      url = "github:chenkeyv/telescope-find-pickers.nvim";
      flake = false;
    };
  };

  outputs =
    inputs@{
      self,
      flake-parts,
      easy-hosts,
      neovim-nightly-overlay,
      home-manager,
      ...
    }:
    flake-parts.lib.mkFlake { inherit inputs; } {
      imports = [
        easy-hosts.flakeModule
        home-manager.flakeModules.home-manager
        ./modules/home
        ./modules/shells
      ];
      systems = [
        "x86_64-linux"
        "aarch64-darwin"
      ];
      perSystem =
        {
          self',
          inputs',
          system,
          lib,
          ...
        }:
        let
          pkgs = import inputs.nixpkgs {
            inherit system;
            config.allowUnfree = true;
            overlays = [
              inputs.neovim-nightly-overlay.overlays.default
              (final: prev: {
                cm = inputs'.cm.packages.default;
                # FIXME: praddle doesn't expose a default package?
                praddle = inputs'.praddle.packages.praddle;
                v = inputs'.v.packages.default;
                pythonWithVEnv = final.python3.withPackages (
                  ps: with ps; [
                    pip
                    virtualenv
                  ]
                );
                uvFHS = final.buildFHSEnv {
                  name = "uv";
                  runScript = "${pkgs.uv}/bin/uv";
                  targetPkgs =
                    pkgs: with pkgs; [
                      stdenv.cc.cc
                      zlib
                      glibc
                      libgcc
                      glib
                    ];
                };
                vimPlugins = prev.vimPlugins // {
                  telescope-find-pickers-nvim = final.vimUtils.buildVimPlugin {
                    name = "telescope-find-pickers-nvim";
                    src = inputs.telescope-find-pickers-nvim;
                  };
                };
              })
            ];
          };
        in
        {
          _module.args.pkgs = pkgs;
          formatter = pkgs.nixfmt-tree;
        };
      easy-hosts = {
        autoConstruct = true;
        path = ./hosts;
        shared.modules = [ ./modules/shared ];
        perClass = class: { modules = [ ./modules/${class} ]; };
      };
    };
}
