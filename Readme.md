# Zed Jai

Jai language support for Zed. The default language server is Jails. To use Jacket, select `jailsp` in Zed settings.

This extension is based on [seg4lt/zed-jai](https://github.com/seg4lt/zed-jai).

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


