# Third-party licences

Kastl for Android TV and Kastl for Android (phones and tablets) are © 2026 and free to use. They contain the open-source components below. Each keeps its own licence; nothing on this page or elsewhere in this repository limits the rights those licences give you.

The list describes version 1.9.1. The phone app has no `libmpv` download, so the native libraries below are only in the TV app.

## Native libraries under the LGPL

Only in the `libmpv-arm64-v8a` and `libmpv-armeabi-v7a` downloads. Each is a separate shared library (`.so`) inside the APK and can be rebuilt and replaced: see [lgpl/README.md](lgpl/README.md). The exact source archives are attached to the release.

| Library | Version | Licence | Files in the APK | Project |
| --- | --- | --- | --- | --- |
| mpv (libmpv), built with `-Dgpl=false` | 0.42.0 | [LGPL 2.1 or later](licenses/LGPL-2.1.txt) ([notices](licenses/mpv-Copyright.txt)) | `libmpv.so` | <https://github.com/mpv-player/mpv> |
| FFmpeg, built without GPL or non-free parts | n9.1 | [LGPL 3.0 or later](licenses/LGPL-3.0.txt), which adds to the [GPL 3.0](licenses/GPL-3.0.txt) text ([notes](licenses/FFmpeg.md)) | `libavcodec.so`, `libavfilter.so`, `libavformat.so`, `libavutil.so`, `libswresample.so`, `libswscale.so` | <https://ffmpeg.org> |
| libplacebo | 7.387.0 | [LGPL 2.1 or later](licenses/libplacebo-LGPL-2.1.txt) | `libplacebo.so` | <https://code.videolan.org/videolan/libplacebo> |
| GNU FriBidi | 1.0.16 | [LGPL 2.1 or later](licenses/FriBidi-LGPL-2.1.txt) | `libfribidi.so` | <https://github.com/fribidi/fribidi> |

## Other native components

Only in the `libmpv` downloads.

| Component | Version | Licence | Where | Project |
| --- | --- | --- | --- | --- |
| libass | 0.17.3 | [ISC](licenses/libass-ISC.txt) | `libass.so` | <https://github.com/libass/libass> |
| FreeType | 2.13.3 | [FreeType License](licenses/FreeType-FTL.txt) | inside `libass.so` | <https://freetype.org> |
| HarfBuzz | 10.4.0 | [MIT](licenses/HarfBuzz-MIT.txt) | inside `libass.so` | <https://github.com/harfbuzz/harfbuzz> |
| dav1d | 1.5.1 | [BSD 2-Clause](licenses/dav1d-BSD-2-Clause.txt) | inside FFmpeg | <https://code.videolan.org/videolan/dav1d> |
| Mbed TLS | 3.6.3 | [Apache 2.0](licenses/Apache-2.0.txt) (chosen from [Apache 2.0 or GPL 2.0](licenses/mbedTLS.txt)) | inside FFmpeg | <https://github.com/Mbed-TLS/mbedtls> |
| fast_float | 9.0.1 | [Apache 2.0](licenses/Apache-2.0.txt) or [MIT](licenses/fast_float-MIT.txt) | inside `libplacebo.so` | <https://github.com/fastfloat/fast_float> |
| libc++ (Android NDK) | 27.2.12479018 | [Apache 2.0 with LLVM exception](licenses/libcxx-Apache-2.0-LLVM.txt) | `libc++_shared.so` | <https://libcxx.llvm.org> |

Portions of this software are copyright © The FreeType Project (<https://freetype.org>). All rights reserved.

## Android libraries

In all downloads, under the [Apache License 2.0](licenses/Apache-2.0.txt) unless noted.

| Library | Version |
| --- | --- |
| Kotlin standard library | 2.3.21 |
| kotlinx.coroutines | 1.10.2 |
| kotlinx.serialization | 1.10.0 |
| AndroidX Core | 1.17.0 |
| AndroidX Activity Compose | 1.12.4 |
| AndroidX Lifecycle | 2.10.0 |
| Jetpack Compose (BOM) | 2026.06.01 |
| AndroidX TV Foundation / TV Material | 1.0.0 / 1.1.0 |
| AndroidX TvProvider | 1.1.0 |
| Jetpack Compose Material 3 and Material Icons | as in the Compose BOM |
| AndroidX Media3 (ExoPlayer) | 1.11.1 |
| AndroidX Room | 2.8.5 |
| AndroidX DataStore | 1.2.1 |
| AndroidX ProfileInstaller | 1.4.1 |
| OkHttp and Okio | OkHttp 5.4.0 |
| Coil | 3.4.0 |
| Protocol Buffers, as used by DataStore ([BSD 3-Clause](licenses/protobuf-BSD-3-Clause.txt)) | — |

OkHttp includes the [Public Suffix List](https://publicsuffix.org/list/public_suffix_list.dat), licensed under the [Mozilla Public License 2.0](https://mozilla.org/MPL/2.0/).

## Shaders and fonts

In all downloads.

- **ArtCNN** upscaling shaders: [MIT](licenses/ArtCNN-MIT.txt), <https://github.com/Artoriuz/ArtCNN>
- Subtitle fonts **Arimo, Inter, Lato, Noto Sans, Open Sans**: [SIL Open Font License 1.1](licenses/fonts-OFL-1.1.txt)

## Data

- Award winners: compiled from [Wikidata](https://www.wikidata.org) (CC0) and facts from Wikipedia.
- *This product uses the TMDB API but is not endorsed or certified by TMDB.* Movie and series data and images come from TMDB when you add your own key.
