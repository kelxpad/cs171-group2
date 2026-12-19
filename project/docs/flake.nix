{
  description = "A Nix development shell for Typst projects";

  inputs = {
    nixpkgs.url = "github:nixos/nixpkgs/nixos-unstable";

    nvf = {
      url = "github:NotAShelf/nvf";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    
    flake-utils.url = "github:numtide/flake-utils";
  };

  outputs =
    { self, nixpkgs, nvf, flake-utils }:
    flake-utils.lib.eachDefaultSystem (
      system:
      let
        pkgs = import nixpkgs { inherit system; };
        nv = nvf.lib.neovimConfiguration {
          inherit pkgs;
          modules = [
            ({ ... }: {
              vim.spellcheck.enable = true;
              vim.lsp.enable = true;
              vim.autocomplete.nvim-cmp.enable = true;
              vim.treesitter.enable = true;
              vim.telescope.enable = true;

              vim.languages = {
                typst = {
                  enable = true;

                  extensions.typst-preview-nvim.enable = true;
                };
              };
            })
          ];
        };
      in
      {
        devShells.default = pkgs.mkShellNoCC {
          buildInputs = [ nv.neovim ];

          packages = with pkgs; [
            typst
            tinymist
            just

            self.formatter.${system}
          ];

          env = { };

          shellHook = ''
            TYPST_DATA_DIR="$PWD/.nix/typst/"
            TYPST_PACKAGE_PATH="$TYPST_DATA_DIR/packages/"
            TYPST_FONT_PATHS="$TYPST_DATA_DIR/fonts/"

            if [ ! -d "$TYPST_PACKAGE_PATH" ]; then
              echo "Setting up package path..."
              mkdir -p $TYPST_PACKAGE_PATH
            fi

            if [ ! -d "$TYPST_FONT_PATHS" ]; then
              echo "Setting up font paths..."
              mkdir -p $TYPST_FONT_PATHS
            fi

            export TYPST_PACKAGE_PATH
            export TYPST_FONT_PATHS
          '';
        };

        formatter = pkgs.nixfmt;
      }
    );
}
