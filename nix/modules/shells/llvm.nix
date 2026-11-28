{
  pkgs,
  ...
}:
{
  _class = "perSystem";
  devShells.llvm =
    let
      venvPath = ".venv";
      gccForLibs = pkgs.stdenv.cc.cc;
      bwrapBuildTool =
        wrapper: wrapped:
        pkgs.writeShellScriptBin wrapper ''
          [ -n "${wrapped}" ] && [ -n "''${LLVM_BWRAPPED:-}" ] && exec ${wrapped} "$@"
          exec ${pkgs.bubblewrap}/bin/bwrap \
            --ro-bind /nix/store /nix/store \
            --ro-bind "$HOME" "$HOME" \
            --bind "$LLVM_PROJECT_ROOT" "$LLVM_PROJECT_ROOT" \
            --bind "$CCACHE_DIR" "$CCACHE_DIR" \
            --bind /tmp /tmp \
            --dev /dev \
            --proc /proc \
            --unshare-net \
            --setenv LLVM_BWRAPPED 1 \
            --chdir "$PWD" \
            ${wrapped} "$@"
        '';
      bwrappedBuildTools = pkgs.symlinkJoin {
        name = "bwrapped-build-tools";
        paths = [
          (bwrapBuildTool "llvmdev-bwrap" "")
          (bwrapBuildTool "cm" "${pkgs.cm}/bin/cm")
          (bwrapBuildTool "cmake" "${pkgs.cmake}/bin/cmake")
          (bwrapBuildTool "ninja" "${pkgs.ninja}/bin/ninja")
        ];
      };
    in
    pkgs.mkShell.override { stdenv = pkgs.clangStdenv; } {
      name = "llvm";
      packages = with pkgs; [
        ccache
        cmake
        git
        graphviz
        llvmPackages.bintools
        mold
        ninja
        perl
        zlib
        pythonWithVEnv
        (pkgs.writeShellApplication {
          name = "llvmdev-update-python";
          text = ''
            set -x
            python -m ensurepip --default-pip
            pip install --upgrade pip
            pip install --upgrade -r llvm/docs/requirements.txt
            pip install --upgrade swig black=='23.*' darker pyright types-docutils
          '';
        })
      ];
      shellHook = ''
        if [ ! -d "$PWD/llvm" ]; then
          printf 'error: this directory does not appear to be an llvm-project root? exiting...' >&2
          exit 1
        fi
        export LLVM_PROJECT_ROOT="$PWD"
        export CCACHE_DIR="$HOME/.cache/ccache"
        export CCACHE_BASEDIR="$HOME"
        export CCACHE_COMPILERCHECK=none
        export PATH="${bwrappedBuildTools}/bin:$PATH"
        export CC=clang
        export CXX=clang++
        export NIX_HARDENING_ENABLE=""
        export NIX_LDFLAGS="-L${gccForLibs}/lib/gcc/${pkgs.stdenv.targetPlatform.config}/${gccForLibs.version} $NIX_LDFLAGS"
        export CFLAGS="-B${gccForLibs}/lib/gcc/${pkgs.stdenv.targetPlatform.config}/${gccForLibs.version} -B${pkgs.stdenv.cc.libc}/lib $CFLAGS"
        export CXXFLAGS="-B${gccForLibs}/lib/gcc/${pkgs.stdenv.targetPlatform.config}/${gccForLibs.version} -B${pkgs.stdenv.cc.libc}/lib $CXXFLAGS"
        [ ! -d ${venvPath} ]; FIRST_RUN=$?
        if [ $FIRST_RUN = 0 ]; then
          printf "[shell_hook] Creating ${venvPath}\n"
          virtualenv ${venvPath}
        fi
        printf "[shell_hook] Activating ${venvPath}\n"
        source ${venvPath}/bin/activate
        if [ $FIRST_RUN = 0 ]; then
          llvmdev-update-python
        fi
        printf "[shell_hook] Helper commands available:\n"
        compgen -c llvmdev- | sed 's/^/\t/'
      '';
    };
}
