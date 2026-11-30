#!/usr/bin/env bash
set -euo pipefail

ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
VARIANT="${1:-enforcing}"

case "${VARIANT}" in
    enforcing)
        DEFCONFIG="tanzanite_ksu_defconfig"
        OUT_DIR="${ROOT}/out/enforcing"
        ;;
    permissive)
        DEFCONFIG="tanzanite_ksu_permissive_defconfig"
        OUT_DIR="${ROOT}/out/permissive"
        ;;
    *)
        echo "Usage: $0 [enforcing|permissive]" >&2
        exit 1
        ;;
esac

CLANG_BIN="${CLANG_BIN:-/home/fxxyz73/toolchains/neutron-clang/bin}"
KBT_DIR="${KBT_DIR:-/home/fxxyz73/tanzanite-halium/workdir/downloads/kernel-build-tools/linux-x86}"

if [ ! -x "${CLANG_BIN}/clang" ]; then
    echo "ERROR: clang not found at ${CLANG_BIN}/clang" >&2
    exit 1
fi

if [ ! -e "${ROOT}/KernelSU/.git" ]; then
    echo "ERROR: KernelSU submodule not initialized. Run: git submodule update --init --recursive" >&2
    exit 1
fi

export PATH="${CLANG_BIN}:${KBT_DIR}/bin:${PATH}"
export ARCH=arm64
export SUBARCH=arm64
export KBUILD_BUILD_USER="${KBUILD_BUILD_USER:-fxxyz73}"
export KBUILD_BUILD_HOST="${KBUILD_BUILD_HOST:-evernight}"

MAKE_FLAGS=(
    O="${OUT_DIR}"
    ARCH=arm64
    LLVM=1
    LLVM_IAS=1
    CC=clang
    LD=ld.lld
    AR=llvm-ar
    NM=llvm-nm
    OBJCOPY=llvm-objcopy
    OBJDUMP=llvm-objdump
    STRIP=llvm-strip
    READELF=llvm-readelf
    CROSS_COMPILE=aarch64-linux-gnu-
    CROSS_COMPILE_COMPAT=arm-linux-gnueabi-
    HOSTCC=gcc
    HOSTCXX=g++
)

if [ -d "${KBT_DIR}/include" ] && [ -d "${KBT_DIR}/lib64" ]; then
    MAKE_FLAGS+=(
        HOSTCFLAGS="-I${KBT_DIR}/include"
        HOSTLDFLAGS="-L${KBT_DIR}/lib64 -Wl,-rpath,${KBT_DIR}/lib64"
    )
fi

mkdir -p "${OUT_DIR}"

echo "==> Configuring EvernightKernel KSU (${VARIANT}: ${DEFCONFIG})..."
make -C "${ROOT}" "${MAKE_FLAGS[@]}" "${DEFCONFIG}"

echo "==> Building Image & Image.gz..."
make -C "${ROOT}" "${MAKE_FLAGS[@]}" -j"$(nproc)" Image Image.gz

echo "==> Build complete:"
ls -lh "${OUT_DIR}/arch/arm64/boot/Image" "${OUT_DIR}/arch/arm64/boot/Image.gz"
