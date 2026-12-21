# RustFiles

<img src="crates/app/assets/brand/arke-96.png" width="80" alt="RustFiles logo">

![RustFiles feature gallery](installer/gallery.png)

A Windows file manager built in Rust. Browse folders, inspect archives, organize the interface and manage connected devices.

## Install

Download the RustFiles setup executable from the release page and choose your installation folder. The installer shows progress while copying the bundled files.

## Performance

The following measurements come from the upstream Arke 0.14.0-rc.2 benchmark on an ARM Windows 11 PC with Microsoft Defender. RustFiles has not been independently measured after the branding changes. Lower times are better.

| Operation | Upstream | Windows Explorer |
|---|---:|---:|
| Copy 20,034 files | 7.1 s | 41.6 s |
| Move 20,000 files | 7.0 s | 19.9 s |
| Extract 10,293 files | 20.8 s | 27.7 s |

See the [measurement method and hardware](docs/benchmarks.md). Results vary by machine and workload.

![Upstream copy benchmark](docs/performance.svg)

## Build

With Rust 1.100 and Visual Studio C++ build tools installed, run

```powershell
cargo build --locked --release -p arke-app --bin rustfiles
.\target\release\rustfiles.exe
```

## License

AGPL-3.0-only. RustFiles is a modified distribution of Arke by Koimsurai and contributors. See [LICENSE](LICENSE), [NOTICE](NOTICE), [third-party notices](THIRD_PARTY_NOTICES.md) and [licenses](THIRD_PARTY_LICENSES.md). Original documentation is in [README.upstream.md](README.upstream.md).
