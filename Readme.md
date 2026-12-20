# Zed Jai

Jai language support for Zed. The default language server is Jails. To use Jacket, select `jailsp` in Zed settings.

This extension is based on [seg4lt/zed-jai](https://github.com/seg4lt/zed-jai).

## Nix and Home Manager

The flake builds a ready-to-load extension bundle from source: the Rust Wasm
component, the pinned Tree-sitter Jai Wasm grammar, and the language definitions.
It does not download or build anything when Zed loads the installed extension.

```sh
nix build                    # result/ contains the compiled extension
nix flake check              # builds and validates both Wasm artifacts
```

`Cargo.lock` and `flake.lock` pin dependencies. The grammar revision is shared
with `extension.toml`; update both when changing the parser. Packages are exposed
as `packages.<system>.default` and `packages.<system>.zed-jai-jacket` for Linux and
macOS on x86-64 and arm64. Builds are currently verified on x86-64 Linux.

Add an input to your configuration:

```nix
inputs.zed-jai-jacket.url = "github:Zebraine/zed-jai-jacket";
```

Then import its Home Manager module:

```nix
{ inputs, pkgs, ... }: {
  imports = [ inputs.zed-jai-jacket.homeModules.default ];
  programs.zed-editor.enable = true;
  programs.zed-jai-jacket.enable = true;
  programs.zed-editor.userSettings.languages.Jai.language_servers = [ "jailsp" ];
  # Also install Jacket's toolchain so jailsp is on Zed's PATH (see below).
}
```

For Home Manager integrated into NixOS, the module can instead go in
`home-manager.sharedModules`. The extension is linked at
`$XDG_DATA_HOME/zed/extensions/installed/jai`; preserve or back up an existing
installation before activation. Restart Zed after installation. Zed may label
the store symlink as a development extension, but it is already compiled:
update through the flake lock file, rather than Zed's **Rebuild Dev Extension**.
No extension-registry publication or binary cache is required.

The plugin and Jacket are independent. Jacket's `packages.<system>.jaic` provides
`jaic`, `jacket`, `jailsp`, `jailint`, and its standard library;
`packages.<system>.jaifmt` adds the formatter. Install both for the full toolchain.

## Install on Zed (as dev extension)
> [!Note]
> You might need rust on your path, as zed extension is rust project and creates a wasm binary from the code.

1. Go to extension page
2. Click on "Install Dev Extension"
3. Select the folder where you cloned this repository

## Jacket support

Install [Jacket](https://github.com/matteopolak/jacket) and check that `jailsp --version` works. Add the following to your Zed settings to use Jacket for Jai files:

```json
{
  "languages": {
    "Jai": {
      "language_servers": ["jailsp"]
    }
  }
}
```

Open a `.jai` file and hover over a symbol or use Go to Definition. Zed starts `jailsp` over standard input and output. If the executable is outside Zed's PATH, set `lsp.jailsp.binary.path` to its absolute path.

## Jails support

To use [Jails](https://github.com/SogoCZE/Jails), put the `jails` executable on your PATH. You can explicitly select it with `"language_servers": ["jails"]` under `languages.Jai`.

Simplified instruction:

1. Clone the repository [Jails](https://github.com/SogoCZE/Jails)
2. Run `jai build.jai - -release`
3. Make sure your `<Jails_Path>/bin` is on your PATH.

> [!Note]
> Please checkout [Jails](https://github.com/SogoCZE/Jails) documentation for more details and latest instructions on how to install / build the project.

## TODO
- [ ] When jails binary can be download, update the code to auto download executable so this Jails setup is not needed.


