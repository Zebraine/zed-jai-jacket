{
  description = "Jai language support for Zed with Jacket's jailsp";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
    rust-overlay = {
      url = "github:oxalica/rust-overlay";
      inputs.nixpkgs.follows = "nixpkgs";
    };
    tree-sitter-jai = {
      url = "github:constantitus/tree-sitter-jai/082bcdb9e33c2c466e2979cabd4b9c0d79e59ea6";
      flake = false;
    };
  };

  outputs =
    {
      self,
      nixpkgs,
      rust-overlay,
      tree-sitter-jai,
    }:
    let
      systems = [
        "x86_64-linux"
        "aarch64-linux"
        "x86_64-darwin"
        "aarch64-darwin"
      ];
      forAllSystems = nixpkgs.lib.genAttrs systems;
      pkgsFor =
        system:
        import nixpkgs {
          inherit system;
          overlays = [ rust-overlay.overlays.default ];
        };
    in
    {
      packages = forAllSystems (
        system:
        let
          pkgs = pkgsFor system;
          manifest = builtins.fromTOML (builtins.readFile ./extension.toml);
          rust = pkgs.rust-bin.stable.latest.minimal.override {
            targets = [ "wasm32-wasip2" ];
          };
          rustPlatform = pkgs.makeRustPlatform {
            cargo = rust;
            rustc = rust;
          };
          grammar = pkgs.pkgsCross.wasi32.tree-sitter.buildGrammar {
            language = "jai";
            version = "0-unstable-${builtins.substring 0 7 tree-sitter-jai.rev}";
            src = tree-sitter-jai;
          };
          extension =
            assert manifest.grammars.jai.commit == tree-sitter-jai.rev;
            rustPlatform.buildRustPackage {
              pname = "zed-jai-jacket";
              version = manifest.version;
              src = pkgs.lib.fileset.toSource {
                root = ./.;
                fileset = pkgs.lib.fileset.unions [
                  ./Cargo.toml
                  ./Cargo.lock
                  ./extension.toml
                  ./src
                  ./languages
                  ./LICENSE
                ];
              };
              cargoLock.lockFile = ./Cargo.lock;
              # The standard cargo hook also passes the host target. Build only
              # the component; proc macros still compile for the build host.
              buildPhase = ''
                runHook preBuild
                cargo build --frozen --release --target wasm32-wasip2 -j "$NIX_BUILD_CORES"
                runHook postBuild
              '';
              auditable = false;
              doCheck = false;
              nativeBuildInputs = [ pkgs.wasm-tools ];
              # A Wasm component cannot be processed by the host ELF strip hook.
              dontStrip = true;
              installPhase = ''
                runHook preInstall
                mkdir -p $out/grammars
                cp extension.toml LICENSE $out/
                cp -r languages $out/
                cp target/wasm32-wasip2/release/jai.wasm $out/extension.wasm
                cp ${grammar}/parser.wasm $out/grammars/jai.wasm
                runHook postInstall
              '';
              doInstallCheck = true;
              installCheckPhase = ''
                runHook preInstallCheck
                wasm-tools validate $out/extension.wasm
                wasm-tools validate $out/grammars/jai.wasm
                wasm-tools dump $out/extension.wasm > extension.dump
                grep -q 'zed:api-version' extension.dump
                runHook postInstallCheck
              '';
              meta = {
                description = "Zed Jai extension with Jails and Jacket language server support";
                homepage = "https://github.com/Zebraine/zed-jai-jacket";
                license = pkgs.lib.licenses.mit;
                platforms = systems;
              };
            };
        in
        {
          default = extension;
          zed-jai-jacket = extension;
        }
      );
      checks = forAllSystems (system: {
        extension = self.packages.${system}.default;
      });
      formatter = forAllSystems (system: (pkgsFor system).nixfmt);
      homeModules.default = import ./nix/home-manager.nix self;
    };
}
