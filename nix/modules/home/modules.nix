{
  self,
  ...
}:
{
  _class = "flake";
  flake.homeModules = {
    core = { pkgs, ... }: {
      home.packages = with pkgs; [
        atuin
        bat
        ccache
        coreutils
        delta
        fd
        fzf
        gh
        git
        hyperfine
        neovim
        ov
        ripgrep
        starship
        tree-sitter
        xxd
        pythonWithVEnv
        uvFHS
        v
      ];
      programs.neovim = {
        enable = true;
        package = pkgs.neovim-unwrapped;
        sideloadInitLua = true;
        withPython3 = false;
        withRuby = false;
        plugins = with pkgs.vimPlugins; [
          telescope-find-pickers-nvim
          clangd_extensions-nvim
          conform-nvim
          diffs-nvim
          lazydev-nvim
          leap-nvim
          lualine-nvim
          nvim-lspconfig
          nvim-treesitter
          nvim-treesitter-context
          nvim-web-devicons
          plenary-nvim
          sonokai
          telescope-fzf-native-nvim
          telescope-nvim
          telescope-undo-nvim
          vim-abolish
          vim-bbye
          vim-better-whitespace
          vim-fugitive
          vim-gitgutter
          vim-sleuth
          yanky-nvim
        ];
      };
    };
    core-src = { pkgs, ... }: {
      home.packages = with pkgs; [
        cm
        praddle
      ];
    };
    lsp = { pkgs, ... }: {
      home.packages = with pkgs; [
        cargo
        clang-tools
        lua-language-server
        rust-analyzer
        rustc
        rustfmt
      ];
    };
    nvimd = { pkgs, config, ... }: {
      systemd.user.services.nvimd = {
        Unit.Description = "nvim daemon";
        Install.WantedBy = [ "default.target" ];
        Service = {
          RuntimeDirectory = "nvimd";
          ExecStartPre = "/bin/rm -f \${RUNTIME_DIRECTORY}/sock";
          ExecStart = "/bin/bash -l -c '. %h/.bashrc && exec ${config.programs.neovim.finalPackage}/bin/nvim --listen \${RUNTIME_DIRECTORY}/sock --headless -c \"let &titlestring = hostname() | set title\"'";
          Restart = "always";
        };
      };
    };
    llvm-build = { pkgs, ... }: {
      systemd.user.services."llvm-build@" = {
        Unit.Description = "build llvm in %h/llvm-project/%i";
        Service = {
          Type = "oneshot";
          WorkingDirectory = "%h/llvm-project/%i";
          StandardOutput = "journal";
          StandardError = "journal";
          ExecStart = "${pkgs.nix}/bin/nix develop --impure path:${self.outPath}#llvm --command ${pkgs.writeShellScript "llvm-build" ''
            rm -rf build || exit 1
            git fetch https://github.com/llvm/llvm-project.git main || exit 1
            git switch --detach FETCH_HEAD || exit 1
            cm c || exit 1
            cm b || exit 1
            cm l -ga || exit 1
          ''}";
        };
      };
    };
  };
}
