# LGPL libraries: sources, rebuilding and replacing

The `libmpv-arm64-v8a` and `libmpv-armeabi-v7a` APKs of Kastl for Android TV use these libraries under the GNU Lesser General Public License: **mpv 0.42.0, FFmpeg n9.1, libplacebo 7.387.0 and FriBidi 1.0.16**. The `compact-universal` APK contains none of them. Licence texts: [../licenses/](../licenses). Full list of components: [../THIRD_PARTY_LICENSES.md](../THIRD_PARTY_LICENSES.md).

This folder holds the parts needed to rebuild the libraries. It is not the source code of the app.

| File | What it is |
| --- | --- |
| [scripts/build-libmpv-android.sh](scripts/build-libmpv-android.sh) | The build script used for the release, with all versions and build options |
| [app/src/main/cpp/](app/src/main/cpp) | The JNI bridge (`libkastl_mpv.so`) between the app and libmpv |

The script and the JNI bridge are under the [MIT licence](LICENSE).

## Sources

Each release with libmpv APKs comes with `kastl-native-sources-<version>.tar`: the unmodified upstream source archives of every component built by the script, the script and the bridge. The script downloads the same versions from the upstream projects. No source files are patched; for FFmpeg the script only changes the generated `ffbuild/config.mak`, so that the library names carry no version suffix, which Android requires.

The FFmpeg libraries in the release APKs report a short commit hash as their version instead of `n9.1`. FFmpeg takes that text from the git checkout it happens to be built in; the source is the n9.1 release.

## Rebuilding

The release libraries were built on Ubuntu 24.04 with:

- Android NDK `27.2.12479018` (minimum API 26)
- Meson `1.12.1` (1.13.1 fails to link libass), Python 3.12 with `jinja2` and `glad2` 2.0.8
- CMake, Ninja, pkg-config, make, curl, tar

```bash
python3 -m venv venv && . venv/bin/activate
pip install "meson==1.12.1" jinja2 glad2
export PYTHONPATH="$(python -c 'import site; print(":".join(site.getsitepackages()))')"

export ANDROID_NDK_HOME=/path/to/android-ndk
KASTL_ABIS="arm64-v8a armeabi-v7a" ./scripts/build-libmpv-android.sh
```

Run it from this folder. The libraries end up in `app/src/main/jniLibs/<abi>/`.

To build from the copies in the release archive instead of downloading, put them into `.mpv-build/downloads/` under the names the script expects, each ending in `.tar.gz` whatever its real compression: `mbedtls-3.6.3.tar.gz`, `dav1d-1.5.1.tar.gz`, `freetype-2.13.3.tar.gz`, `fribidi-1.0.16.tar.gz`, `harfbuzz-10.4.0.tar.gz`, `libass-0.17.3.tar.gz`, `libplacebo-7.387.0.tar.gz`, `fast_float-9.0.1.tar.gz`, `ffmpeg-n9.1.tar.gz`, `mpv-0.42.0.tar.gz`.

To use your own changes, unpack the sources into `.mpv-build/src/<name>-<version>/` (the names the script uses, for example `.mpv-build/src/ffmpeg-n9.1/`) and edit them before running the script. It keeps folders that already exist.

## Replacing the libraries in the app

Android loads the libraries from inside the APK, so you make your own copy of the APK. Keep the file names and the interface (ABI) compatible. `zipalign` and `apksigner` are part of the Android SDK build tools.

```bash
# 1. Put your libraries into a folder lib/<abi>/ next to the APK, for example lib/arm64-v8a/libavcodec.so
cp kastl-tv-v1.5.1-libmpv-arm64-v8a.apk kastl-own.apk

# 2. Replace them inside the copy, uncompressed (-0)
zip -0 kastl-own.apk lib/arm64-v8a/*.so

# 3. Align and sign with your own key
zipalign -P 16 -f 4 kastl-own.apk kastl-own-aligned.apk
keytool -genkeypair -keystore own.jks -alias own -keyalg RSA -keysize 2048 -validity 10000
apksigner sign --ks own.jks --out kastl-own-signed.apk kastl-own-aligned.apk

# 4. Install
adb uninstall at.kastl.tv
adb install kastl-own-signed.apk
```

Your copy carries your signature, so Android will not install it over the original. Uninstalling deletes the app's data: save a backup first ([how](../README.md#move-your-setup)).

## Your rights

You may modify the LGPL libraries, use your modified versions with Kastl as described above, and reverse engineer the app as far as needed to debug those modifications, for your own use. No term under which Kastl is offered restricts this.

Questions about sources: [majorbobdev@gmail.com](mailto:majorbobdev@gmail.com)
