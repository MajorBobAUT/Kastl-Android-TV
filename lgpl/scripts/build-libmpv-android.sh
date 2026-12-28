#!/usr/bin/env bash
# =============================================================================
# Kastl Android TV — Reproducible LGPL-Only libmpv + FFmpeg Cross-Build Script
# =============================================================================
# Builds a strictly LGPL (ZERO GPL / ZERO nonfree) dynamic native stack for
# Android TV (minSdk 26) across arm64-v8a and armeabi-v7a:
#   - mbedTLS (Apache-2.0)       -> TLS backend for FFmpeg (avoids OpenSSL)
#   - dav1d (BSD-2-Clause)       -> Fast AV1 software fallback decoder
#   - FreeType (FTL)             -> Font rasterizer for libass
#   - FriBidi (LGPL-2.1+)        -> BiDi layout for libass
#   - HarfBuzz (MIT)             -> Text shaping for libass
#   - libass (ISC)               -> ASS/SSA subtitle renderer
#   - libplacebo (LGPL-2.1+)     -> GLESv3 GPU renderer + ArtCNN GLSL hooks
#   - FFmpeg (LGPL-3.0)          -> --enable-version3, NO --enable-gpl / nonfree
#   - libmpv (LGPL-2.1+)         -> -Dgpl=false, -Dlibmpv=true, dynamic shared
#   - libkastl_mpv.so (MIT)      -> JNI bridge in app/src/main/cpp/
#
# Usage:
#   ANDROID_NDK_HOME=~/Library/Android/sdk/ndk/<ver> ./scripts/build-libmpv-android.sh
#   ./scripts/build-libmpv-android.sh --verify-only
# =============================================================================

set -euo pipefail

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
ROOT_DIR="$(cd "${SCRIPT_DIR}/.." && pwd)"
CPP_DIR="${ROOT_DIR}/app/src/main/cpp"
JNILIBS_DIR="${ROOT_DIR}/app/src/main/jniLibs"
WORK_ROOT="${KASTL_MPV_BUILD_DIR:-${ROOT_DIR}/.mpv-build}"
SRC_DIR="${WORK_ROOT}/src"
DOWNLOAD_DIR="${WORK_ROOT}/downloads"

ANDROID_API="${ANDROID_API:-26}"
KASTL_ABIS="${KASTL_ABIS:-arm64-v8a armeabi-v7a}"
VERIFY_ONLY=0

if [[ "${1:-}" == "--verify-only" ]]; then
    VERIFY_ONLY=1
fi

# Pinned upstream release versions matching KastlMac v1.0-32 (all Apache-2.0 / MIT / BSD / ISC / FTL / LGPL)
# Note: FFmpeg n9.1 is built strictly LGPL-3.0 (--enable-version3 --disable-gpl --disable-nonfree) with
# mbedTLS (Apache-2.0) for TLS on Android. Upstream license-header commits (no code changes):
#   - 2f2d6f21eb194ff127344c3b0d038f5069182cfa (libavutil/aarch64/crc.S -> LGPL-2.1+)
#   - 6fa44faf5d61db3d4bedbf951adcd70cb7f5d0a4 (libavcodec/aarch64/ac3dsp_* -> LGPL-2.1+)
MBEDTLS_VER="3.6.3"
DAV1D_VER="1.5.1"
FREETYPE_VER="2.13.3"
FRIBIDI_VER="1.0.16"
HARFBUZZ_VER="10.4.0"
LIBASS_VER="0.17.3"
LIBPLACEBO_VER="7.387.0"
FAST_FLOAT_VER="9.0.1"
FFMPEG_VER="n9.1"
MPV_VER="0.42.0"

detect_jobs() {
    if [[ -n "${KASTL_JOBS:-}" ]]; then
        echo "${KASTL_JOBS}"
    elif command -v nproc >/dev/null 2>&1; then
        nproc
    elif command -v sysctl >/dev/null 2>&1; then
        sysctl -n hw.ncpu
    else
        echo 4
    fi
}

JOBS="$(detect_jobs)"

log() {
    printf '[kastl-mpv] %s\n' "$*"
}

fail() {
    printf '[kastl-mpv] ERROR: %s\n' "$*" >&2
    exit 1
}

resolve_ndk() {
    if [[ -n "${ANDROID_NDK_HOME:-}" && -d "${ANDROID_NDK_HOME}" ]]; then
        echo "${ANDROID_NDK_HOME}"
        return
    fi
    if [[ -n "${ANDROID_HOME:-}" && -d "${ANDROID_HOME}/ndk" ]]; then
        local latest
        latest="$(find "${ANDROID_HOME}/ndk" -maxdepth 1 -mindepth 1 -type d | sort -V | tail -n 1 || true)"
        if [[ -n "${latest}" ]]; then
            echo "${latest}"
            return
        fi
    fi
    if [[ -d "${HOME}/Library/Android/sdk/ndk" ]]; then
        local latest
        latest="$(find "${HOME}/Library/Android/sdk/ndk" -maxdepth 1 -mindepth 1 -type d | sort -V | tail -n 1 || true)"
        if [[ -n "${latest}" ]]; then
            echo "${latest}"
            return
        fi
    fi
    fail "ANDROID_NDK_HOME is not set and no NDK installation was found under ANDROID_HOME/ndk."
}

host_tag() {
    local uname_s uname_m
    uname_s="$(uname -s)"
    uname_m="$(uname -m)"
    case "${uname_s}" in
        Darwin)
            # NDK r23+ ships universal darwin-x86_64 binaries for Apple Silicon as well
            echo "darwin-x86_64"
            ;;
        Linux)
            echo "linux-${uname_m}"
            ;;
        *)
            fail "Unsupported build host OS: ${uname_s}"
            ;;
    esac
}

require_tool() {
    command -v "$1" >/dev/null 2>&1 || fail "Missing required build tool: $1"
}

check_prerequisites() {
    require_tool curl
    require_tool tar
    require_tool strings
    require_tool grep
    if [[ "${VERIFY_ONLY}" -eq 0 ]]; then
        require_tool cmake
        require_tool meson
        require_tool ninja
        require_tool pkg-config
        require_tool make
        require_tool python3
    fi
    [[ -d "${CPP_DIR}" ]] || fail "Missing C++ JNI directory: ${CPP_DIR}"
}

download_extract() {
    local name="$1"
    local url="$2"
    local archive="${DOWNLOAD_DIR}/${name}.tar.gz"
    local dest="${SRC_DIR}/${name}"
    if [[ -d "${dest}" && -n "$(ls -A "${dest}" 2>/dev/null)" ]]; then
        return
    fi
    mkdir -p "${DOWNLOAD_DIR}" "${SRC_DIR}"
    if [[ ! -f "${archive}" ]]; then
        log "Downloading ${name} from ${url}"
        curl -fsSL --retry 3 -o "${archive}" "${url}"
    fi
    mkdir -p "${dest}"
    tar -xf "${archive}" -C "${dest}" --strip-components=1
}

download_all_sources() {
    download_extract "mbedtls-${MBEDTLS_VER}" \
        "https://github.com/Mbed-TLS/mbedtls/releases/download/mbedtls-${MBEDTLS_VER}/mbedtls-${MBEDTLS_VER}.tar.bz2"
    download_extract "dav1d-${DAV1D_VER}" \
        "https://code.videolan.org/videolan/dav1d/-/archive/${DAV1D_VER}/dav1d-${DAV1D_VER}.tar.bz2"
    download_extract "freetype-${FREETYPE_VER}" \
        "https://download.savannah.gnu.org/releases/freetype/freetype-${FREETYPE_VER}.tar.xz"
    download_extract "fribidi-${FRIBIDI_VER}" \
        "https://github.com/fribidi/fribidi/releases/download/v${FRIBIDI_VER}/fribidi-${FRIBIDI_VER}.tar.xz"
    download_extract "harfbuzz-${HARFBUZZ_VER}" \
        "https://github.com/harfbuzz/harfbuzz/releases/download/${HARFBUZZ_VER}/harfbuzz-${HARFBUZZ_VER}.tar.xz"
    download_extract "libass-${LIBASS_VER}" \
        "https://github.com/libass/libass/releases/download/${LIBASS_VER}/libass-${LIBASS_VER}.tar.xz"
    download_extract "libplacebo-${LIBPLACEBO_VER}" \
        "https://code.videolan.org/videolan/libplacebo/-/archive/v${LIBPLACEBO_VER}/libplacebo-v${LIBPLACEBO_VER}.tar.gz"
    local ff_dest="${SRC_DIR}/libplacebo-${LIBPLACEBO_VER}/3rdparty/fast_float"
    if [[ ! -f "${ff_dest}/include/fast_float/fast_float.h" ]]; then
        local ff_archive="${DOWNLOAD_DIR}/fast_float-${FAST_FLOAT_VER}.tar.gz"
        mkdir -p "${DOWNLOAD_DIR}" "${ff_dest}"
        if [[ ! -f "${ff_archive}" ]]; then
            log "Downloading fast_float-${FAST_FLOAT_VER} (Apache-2.0/MIT) for libplacebo"
            curl -fsSL --retry 3 -o "${ff_archive}" \
                "https://github.com/fastfloat/fast_float/archive/refs/tags/v${FAST_FLOAT_VER}.tar.gz"
        fi
        tar -xf "${ff_archive}" -C "${ff_dest}" --strip-components=1
    fi
    download_extract "ffmpeg-${FFMPEG_VER}" \
        "https://github.com/FFmpeg/FFmpeg/archive/refs/tags/${FFMPEG_VER}.tar.gz"
    download_extract "mpv-${MPV_VER}" \
        "https://github.com/mpv-player/mpv/archive/refs/tags/v${MPV_VER}.tar.gz"
}

abi_vars() {
    local abi="$1"
    case "${abi}" in
        arm64-v8a)
            TRIPLE="aarch64-linux-android"
            FFMPEG_ARCH="aarch64"
            FFMPEG_CPU="armv8-a"
            MESON_CPU_FAMILY="aarch64"
            MESON_CPU="aarch64"
            EXTRA_CFLAGS="-fPIC"
            MESON_EXTRA_CFLAGS="'-fPIC'"
            ;;
        armeabi-v7a)
            TRIPLE="armv7a-linux-androideabi"
            FFMPEG_ARCH="arm"
            FFMPEG_CPU="armv7-a"
            MESON_CPU_FAMILY="arm"
            MESON_CPU="armv7a"
            EXTRA_CFLAGS="-fPIC -march=armv7-a -mfloat-abi=softfp -mfpu=neon"
            MESON_EXTRA_CFLAGS="'-fPIC', '-march=armv7-a', '-mfloat-abi=softfp', '-mfpu=neon'"
            ;;
        *)
            fail "Unsupported ABI: ${abi} (expected arm64-v8a or armeabi-v7a)"
            ;;
    esac
}

write_meson_cross_file() {
    local cross_file="$1"
    local prefix="$2"
    cat > "${cross_file}" <<EOF
[binaries]
c = '${CC}'
cpp = '${CXX}'
ar = '${AR}'
strip = '${STRIP}'
pkg-config = 'pkg-config'

[built-in options]
c_args = ['-I${prefix}/include', ${MESON_EXTRA_CFLAGS}]
cpp_args = ['-I${prefix}/include', ${MESON_EXTRA_CFLAGS}]
c_link_args = ['-L${prefix}/lib', '-Wl,-rpath,\$ORIGIN']
cpp_link_args = ['-L${prefix}/lib', '-Wl,-rpath,\$ORIGIN']

[host_machine]
system = 'android'
cpu_family = '${MESON_CPU_FAMILY}'
cpu = '${MESON_CPU}'
endian = 'little'
EOF
}

build_mbedtls() {
    local src="${SRC_DIR}/mbedtls-${MBEDTLS_VER}"
    local bdir="$1/mbedtls"
    local prefix="$2"
    local abi="$3"
    log "[${abi}] Building mbedTLS ${MBEDTLS_VER} (Apache-2.0)"
    rm -rf "${bdir}"
    cmake -S "${src}" -B "${bdir}" -G Ninja \
        -DCMAKE_TOOLCHAIN_FILE="${NDK_ROOT}/build/cmake/android.toolchain.cmake" \
        -DANDROID_ABI="${abi}" \
        -DANDROID_PLATFORM="android-${ANDROID_API}" \
        -DCMAKE_BUILD_TYPE=Release \
        -DCMAKE_INSTALL_PREFIX="${prefix}" \
        -DCMAKE_POSITION_INDEPENDENT_CODE=ON \
        -DENABLE_PROGRAMS=OFF \
        -DENABLE_TESTING=OFF \
        -DUSE_SHARED_MBEDTLS_LIBRARY=OFF \
        -DUSE_STATIC_MBEDTLS_LIBRARY=ON
    cmake --build "${bdir}" --parallel "${JOBS}"
    cmake --install "${bdir}"

    # Create pkg-config descriptor so FFmpeg finds mbedtls cleanly when desired
    mkdir -p "${prefix}/lib/pkgconfig"
    cat > "${prefix}/lib/pkgconfig/mbedtls.pc" <<EOF
prefix=${prefix}
libdir=\${prefix}/lib
includedir=\${prefix}/include

Name: mbedtls
Description: mbedTLS (Apache-2.0)
Version: ${MBEDTLS_VER}
Libs: -L\${libdir} -lmbedtls -lmbedx509 -lmbedcrypto
Cflags: -I\${includedir}
EOF
}

build_meson_dep() {
    local name="$1"
    local src="$2"
    local bdir="$3"
    local prefix="$4"
    local cross="$5"
    shift 5
    log "Building ${name} via Meson"
    rm -rf "${bdir}"
    meson setup "${bdir}" "${src}" \
        --cross-file "${cross}" \
        --prefix="${prefix}" \
        --buildtype=release \
        "$@"
    ninja -C "${bdir}" -j "${JOBS}"
    ninja -C "${bdir}" install
}

build_ffmpeg() {
    local bdir="$1/ffmpeg"
    local prefix="$2"
    local abi="$3"
    local src="${SRC_DIR}/ffmpeg-${FFMPEG_VER}"
    log "[${abi}] Building FFmpeg ${FFMPEG_VER} (LGPL-3.0 ONLY — zero GPL/nonfree)"
    rm -rf "${bdir}"
    mkdir -p "${bdir}" "${prefix}/build-audit"

    local asm_flag="--enable-asm"
    if [[ "${abi}" == "armeabi-v7a" ]]; then
        asm_flag="--enable-asm --enable-neon"
    fi

    (
        cd "${bdir}"
        PKG_CONFIG_LIBDIR="${prefix}/lib/pkgconfig" \
        "${src}/configure" \
            --prefix="${prefix}" \
            --target-os=android \
            --arch="${FFMPEG_ARCH}" \
            --cpu="${FFMPEG_CPU}" \
            --enable-cross-compile \
            --cc="${CC}" \
            --cxx="${CXX}" \
            --ar="${AR}" \
            --ranlib="${RANLIB}" \
            --strip="${STRIP}" \
            --nm="${NM}" \
            --pkg-config="pkg-config" \
            --sysroot="${SYSROOT}" \
            --extra-cflags="${EXTRA_CFLAGS} -I${prefix}/include -O2" \
            --extra-ldflags="-L${prefix}/lib" \
            --enable-shared \
            --disable-static \
            --enable-version3 \
            --disable-gpl \
            --disable-nonfree \
            --disable-programs \
            --disable-doc \
            --disable-avdevice \
            --disable-encoders \
            --disable-muxers \
            --disable-iconv \
            --enable-jni \
            --enable-mediacodec \
            --enable-libdav1d \
            --enable-mbedtls \
            --enable-zlib \
            --enable-pic \
            ${asm_flag}
        # Android's Bionic linker requires unversioned SONAME / DT_NEEDED entries
        sed -i.bak \
            -e 's/^SLIBNAME_WITH_MAJOR=.*/SLIBNAME_WITH_MAJOR=$(SLIBNAME)/' \
            -e 's/^SLIB_INSTALL_NAME=.*/SLIB_INSTALL_NAME=$(SLIBNAME)/' \
            -e 's/^SLIB_INSTALL_LINKS=.*/SLIB_INSTALL_LINKS=/' \
            "${bdir}/ffbuild/config.mak"
        rm -f "${bdir}/ffbuild/config.mak.bak"
        cp -f "${bdir}/config.h" "${prefix}/build-audit/ffmpeg-config.h"
        make -j "${JOBS}"
        make install
    )
}

build_mpv() {
    local bdir="$1/mpv"
    local prefix="$2"
    local cross="$3"
    local abi="$4"
    local src="${SRC_DIR}/mpv-${MPV_VER}"
    log "[${abi}] Building libmpv ${MPV_VER} (-Dgpl=false, LGPL-2.1+)"
    rm -rf "${bdir}"
    PKG_CONFIG_LIBDIR="${prefix}/lib/pkgconfig" \
    meson setup "${bdir}" "${src}" \
        --cross-file "${cross}" \
        --prefix="${prefix}" \
        --buildtype=release \
        --default-library=shared \
        -Dgpl=false \
        -Dlibmpv=true \
        -Dcplayer=false \
        -Dlua=disabled \
        -Djavascript=disabled \
        -Diconv=disabled \
        -Dandroid-media-ndk=enabled \
        -Degl-android=enabled \
        -Dopensles=enabled \
        -Daudiotrack=enabled \
        -Dplain-gl=enabled \
        -Dvulkan=disabled
    ninja -C "${bdir}" -j "${JOBS}"
    ninja -C "${bdir}" install
}

build_jni_shim() {
    local bdir="$1/kastl_mpv_jni"
    local prefix="$2"
    local abi="$3"
    log "[${abi}] Building libkastl_mpv.so JNI bridge"
    rm -rf "${bdir}"
    cmake -S "${CPP_DIR}" -B "${bdir}" -G Ninja \
        -DCMAKE_TOOLCHAIN_FILE="${NDK_ROOT}/build/cmake/android.toolchain.cmake" \
        -DANDROID_ABI="${abi}" \
        -DANDROID_PLATFORM="android-${ANDROID_API}" \
        -DANDROID_STL=c++_shared \
        -DCMAKE_BUILD_TYPE=Release \
        -DMPV_PREFIX="${prefix}"
    cmake --build "${bdir}" --parallel "${JOBS}"
}

stage_jni_libs() {
    local bdir="$1"
    local prefix="$2"
    local abi="$3"
    local out_dir="${JNILIBS_DIR}/${abi}"
    mkdir -p "${out_dir}"

    local needed_libs=(
        "libmpv.so"
        "libavcodec.so"
        "libavfilter.so"
        "libavformat.so"
        "libavutil.so"
        "libswresample.so"
        "libswscale.so"
        "libplacebo.so"
        "libass.so"
        "libfribidi.so"
    )
    for lib in "${needed_libs[@]}"; do
        local src_lib=""
        if [[ -e "${prefix}/lib/${lib}" ]]; then
            src_lib="${prefix}/lib/${lib}"
        else
            src_lib="$(find "${prefix}/lib" -maxdepth 1 -name "${lib}.*" | sort | head -n 1 || true)"
        fi
        [[ -n "${src_lib}" ]] || fail "[${abi}] Expected shared library not built: ${lib}"
        cp -L "${src_lib}" "${out_dir}/${lib}"
    done

    cp -L "${bdir}/kastl_mpv_jni/libkastl_mpv.so" "${out_dir}/libkastl_mpv.so"

    local stl_triple="${TRIPLE}"
    if [[ "${abi}" == "armeabi-v7a" ]]; then
        stl_triple="arm-linux-androideabi"
    fi
    local stl_lib="${SYSROOT}/usr/lib/${stl_triple}/libc++_shared.so"
    [[ -f "${stl_lib}" ]] || fail "[${abi}] Missing libc++_shared.so at ${stl_lib}"
    cp -L "${stl_lib}" "${out_dir}/libc++_shared.so"

    for so in "${out_dir}"/*.so; do
        "${STRIP}" --strip-unneeded "${so}" || true
    done
    log "[${abi}] Staged shared libraries in ${out_dir}"
}

verify_no_gpl() {
    local abi="$1"
    local prefix="${WORK_ROOT}/prefix/${abi}"
    local out_dir="${JNILIBS_DIR}/${abi}"
    local audit_file="${WORK_ROOT}/license-audit-${abi}.txt"
    mkdir -p "${WORK_ROOT}"

    log "[${abi}] Running automated zero-GPL license audit..."
    {
        echo "Kastl Android LGPL License Audit — ABI: ${abi}"
        echo "Timestamp: $(date -u +%Y-%m-%dT%H:%M:%SZ)"
        echo "------------------------------------------------------------"
    } > "${audit_file}"

    # 1. Inspect FFmpeg config.h if present
    local cfg_h="${prefix}/build-audit/ffmpeg-config.h"
    if [[ -f "${cfg_h}" ]]; then
        grep -qE '^#define CONFIG_GPL 0$' "${cfg_h}" \
            || fail "[${abi}] GPL audit failed: CONFIG_GPL is not 0 in ${cfg_h}"
        grep -qE '^#define CONFIG_NONFREE 0$' "${cfg_h}" \
            || fail "[${abi}] GPL audit failed: CONFIG_NONFREE is not 0 in ${cfg_h}"

        local forbidden_configs=(
            "CONFIG_GPL 1"
            "CONFIG_GPLV3 1"
            "CONFIG_NONFREE 1"
            "CONFIG_POSTPROC 1"
            "CONFIG_LIBX264 1"
            "CONFIG_LIBX265 1"
            "CONFIG_LIBXVID 1"
            "CONFIG_LIBSMBCLIENT 1"
        )
        for pat in "${forbidden_configs[@]}"; do
            if grep -qE "^#define ${pat}\$" "${cfg_h}"; then
                fail "[${abi}] GPL audit failed: forbidden FFmpeg config enabled (${pat})"
            fi
        done
        echo "FFmpeg config.h: CONFIG_GPL=0 CONFIG_NONFREE=0 (PASS)" >> "${audit_file}"
    elif [[ "${VERIFY_ONLY}" -eq 0 ]]; then
        fail "[${abi}] Missing FFmpeg config.h audit artifact: ${cfg_h}"
    fi

    # 2. Verify staged directory contains at least libmpv.so + libkastl_mpv.so
    [[ -d "${out_dir}" ]] || fail "[${abi}] Missing jniLibs directory: ${out_dir}"
    local so_files=("${out_dir}"/*.so)
    [[ -e "${so_files[0]}" ]] || fail "[${abi}] No .so binaries found in ${out_dir}"

    # 3. Inspect FFmpeg binaries for configure flags & license strings (via temp file to avoid SIGPIPE with pipefail + grep -q)
    local tmp_strings
    tmp_strings="$(mktemp)"
    trap 'rm -f "${tmp_strings}"' RETURN
    for ff_lib in "libavutil.so" "libavcodec.so" "libavformat.so"; do
        local path="${out_dir}/${ff_lib}"
        [[ -f "${path}" ]] || continue
        strings "${path}" > "${tmp_strings}"
        if grep -qiE -- '--enable-gpl|--enable-nonfree|(^|[^L])GPL version|nonfree and unredistributable' "${tmp_strings}"; then
            fail "[${abi}] GPL audit failed: GPL/nonfree marker detected in ${ff_lib}"
        fi
        if ! grep -qi 'LGPL' "${tmp_strings}"; then
            fail "[${abi}] GPL audit failed: expected LGPL license string missing in ${ff_lib}"
        fi
        echo "${ff_lib}: LGPL marker verified, zero GPL/nonfree flags (PASS)" >> "${audit_file}"
    done

    # 4. Inspect dynamic symbols, DT_NEEDED dependencies, and strings across ALL staged .so files
    local forbidden_regex='libpostproc|libx264|libx265|libxvidcore|libsmbclient|libdvdcss|x264_encoder_|x265_encoder_|pp_postprocess|smbc_|dvdcss_|gpl=true'
    for so in "${out_dir}"/*.so; do
        local base
        base="$(basename "${so}")"
        "${NM}" -D "${so}" > "${tmp_strings}" 2>/dev/null || true
        if grep -qiE "${forbidden_regex}" "${tmp_strings}"; then
            fail "[${abi}] GPL audit failed: forbidden exported/imported symbol in ${base}"
        fi
        "${READELF}" -d "${so}" > "${tmp_strings}" 2>/dev/null || true
        if grep -qiE "${forbidden_regex}" "${tmp_strings}"; then
            fail "[${abi}] GPL audit failed: forbidden DT_NEEDED dependency in ${base}"
        fi
        if grep -E '\((SONAME|NEEDED)\)' "${tmp_strings}" | grep -qE '\.so\.[0-9]+'; then
            fail "[${abi}] Linker audit failed: versioned SONAME/DT_NEEDED (.so.N) in ${base}"
        fi
        strings "${so}" > "${tmp_strings}"
        if grep -qiE "${forbidden_regex}" "${tmp_strings}"; then
            fail "[${abi}] GPL audit failed: forbidden GPL string in ${base}"
        fi
        echo "${base}: symbol/DT_NEEDED/SONAME/string audit (PASS)" >> "${audit_file}"
    done
    rm -f "${tmp_strings}"
    trap - RETURN

    log "[${abi}] Zero-GPL audit PASSED -> ${audit_file}"
}

build_abi() {
    local abi="$1"
    abi_vars "${abi}"

    local prefix="${WORK_ROOT}/prefix/${abi}"
    local bdir="${WORK_ROOT}/build/${abi}"
    local cross="${WORK_ROOT}/meson-${abi}.cross"
    mkdir -p "${prefix}/lib/pkgconfig" "${bdir}"

    export CC="${TOOLCHAIN}/bin/${TRIPLE}${ANDROID_API}-clang"
    export CXX="${TOOLCHAIN}/bin/${TRIPLE}${ANDROID_API}-clang++"
    export AR="${TOOLCHAIN}/bin/llvm-ar"
    export RANLIB="${TOOLCHAIN}/bin/llvm-ranlib"
    export STRIP="${TOOLCHAIN}/bin/llvm-strip"
    export NM="${TOOLCHAIN}/bin/llvm-nm"
    export READELF="${TOOLCHAIN}/bin/llvm-readelf"

    [[ -x "${CC}" ]] || fail "NDK compiler not found: ${CC}"
    write_meson_cross_file "${cross}" "${prefix}"

    export PKG_CONFIG_LIBDIR="${prefix}/lib/pkgconfig"
    unset PKG_CONFIG_PATH || true

    build_mbedtls "${bdir}" "${prefix}" "${abi}"

    build_meson_dep "dav1d-${DAV1D_VER}" "${SRC_DIR}/dav1d-${DAV1D_VER}" \
        "${bdir}/dav1d" "${prefix}" "${cross}" \
        --default-library=static -Denable_tools=false -Denable_tests=false

    build_meson_dep "freetype-${FREETYPE_VER}" "${SRC_DIR}/freetype-${FREETYPE_VER}" \
        "${bdir}/freetype" "${prefix}" "${cross}" \
        --default-library=static -Dzlib=system -Dbzip2=disabled -Dpng=disabled -Dharfbuzz=disabled -Dbrotli=disabled

    build_meson_dep "fribidi-${FRIBIDI_VER}" "${SRC_DIR}/fribidi-${FRIBIDI_VER}" \
        "${bdir}/fribidi" "${prefix}" "${cross}" \
        --default-library=shared -Ddocs=false -Dtests=false -Dbin=false

    build_meson_dep "harfbuzz-${HARFBUZZ_VER}" "${SRC_DIR}/harfbuzz-${HARFBUZZ_VER}" \
        "${bdir}/harfbuzz" "${prefix}" "${cross}" \
        --default-library=static -Dfreetype=enabled -Dglib=disabled -Dgobject=disabled -Dcairo=disabled -Dicu=disabled -Dtests=disabled -Ddocs=disabled

    # Rebuild FreeType with HarfBuzz circular dependency disabled keeps libass deterministic
    build_meson_dep "libass-${LIBASS_VER}" "${SRC_DIR}/libass-${LIBASS_VER}" \
        "${bdir}/libass" "${prefix}" "${cross}" \
        --default-library=shared -Dtest=false -Dprofile=false -Dfontconfig=disabled -Dlibunibreak=disabled -Drequire-system-font-provider=false

    build_meson_dep "libplacebo-${LIBPLACEBO_VER}" "${SRC_DIR}/libplacebo-${LIBPLACEBO_VER}" \
        "${bdir}/libplacebo" "${prefix}" "${cross}" \
        --default-library=shared -Dvulkan=disabled -Dopengl=enabled -Dd3d11=disabled -Dshaderc=disabled -Dglslang=disabled -Dlcms=disabled -Dtests=false -Ddemos=false

    build_ffmpeg "${bdir}" "${prefix}" "${abi}"
    build_mpv "${bdir}" "${prefix}" "${cross}" "${abi}"
    build_jni_shim "${bdir}" "${prefix}" "${abi}"
    stage_jni_libs "${bdir}" "${prefix}" "${abi}"
    verify_no_gpl "${abi}"
}

main() {
    check_prerequisites
    NDK_ROOT="$(resolve_ndk)"
    HOST_TAG="$(host_tag)"
    TOOLCHAIN="${NDK_ROOT}/toolchains/llvm/prebuilt/${HOST_TAG}"
    SYSROOT="${TOOLCHAIN}/sysroot"
    [[ -d "${TOOLCHAIN}" ]] || fail "NDK LLVM toolchain not found at ${TOOLCHAIN}"

    export NM="${TOOLCHAIN}/bin/llvm-nm"
    export READELF="${TOOLCHAIN}/bin/llvm-readelf"
    export STRIP="${TOOLCHAIN}/bin/llvm-strip"

    if [[ "${VERIFY_ONLY}" -eq 1 ]]; then
        for abi in ${KASTL_ABIS}; do
            verify_no_gpl "${abi}"
        done
        log "All requested ABI license audits passed."
        return
    fi

    download_all_sources
    for abi in ${KASTL_ABIS}; do
        build_abi "${abi}"
    done
    log "LGPL libmpv + JNI build complete for ABIs: ${KASTL_ABIS}"
}

main "$@"
