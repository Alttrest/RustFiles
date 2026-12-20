# RustFiles

A Windows file manager based on [Arke v0.14.1](https://github.com/Koimsurai/Arke/releases/tag/v0.14.1), by Koimsurai and contributors.

RustFiles retains the upstream application and its internal crate names. The Windows executable is named `rustfiles.exe`. Some upstream wording remains in the interface and documentation.

## Build

Install the Rust 1.100.0 MSVC toolchain and Visual Studio C++ build tools, then run

```powershell
cargo build --locked --release -p arke-app --bin rustfiles
.\target\release\rustfiles.exe
```

## License

GNU Affero General Public License v3.0 only. See [LICENSE](LICENSE), [NOTICE](NOTICE), [third-party notices](THIRD_PARTY_NOTICES.md) and [third-party licenses](THIRD_PARTY_LICENSES.md). This is a modified version of Arke. Original documentation is in [README.upstream.md](README.upstream.md).
