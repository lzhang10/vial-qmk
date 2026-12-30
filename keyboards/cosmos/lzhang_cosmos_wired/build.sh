#!/bin/sh
# Build both halves of cosmos/lzhang_cosmos_wired (vial keymap) and
# check the two UF2s are handedness variants of one firmware.
#
# uf2-split-left / uf2-split-right are flash targets: without a
# physical RP2040 in bootloader mode, uf2conv --wait --deploy polls
# forever. PROGRAM_CMD=true stubs out the flash step, so the build
# stops after producing the handedness-specific UF2.
#
# Usage: keyboards/cosmos/lzhang_cosmos_wired/build.sh
set -eu

KB=cosmos/lzhang_cosmos_wired
KM=vial
LEFT=.build/cosmos_lzhang_cosmos_wired_vial.uf2
RIGHT=.build/cosmos_lzhang_cosmos_wired_vial_right.uf2

# Resolve the repository root from this script's location, then build there.
cd "$(dirname "$0")/../../.."

if [ ! -f lib/chibios/os/common/startup/ARMCMx/compilers/GCC/mk/startup_rp2040.mk ]; then
    echo "lib/chibios submodule is not initialized; running git submodule update --init" >&2
    git submodule update --init
fi
if [ ! -f lib/chibios/os/common/startup/ARMCMx/compilers/GCC/mk/startup_rp2040.mk ]; then
    echo "error: lib/chibios submodule is still not initialized after git submodule update --init" >&2
    exit 1
fi

qmk compile -kb "$KB" -km "$KM" -t uf2-split-left \
    -e PROGRAM_CMD=true -j 4
qmk compile -kb "$KB" -km "$KM" -t uf2-split-right \
    -e TARGET=cosmos_lzhang_cosmos_wired_vial_right \
    -e PROGRAM_CMD=true -j 4

# qmk compile also copies each UF2 to the repository root. Keep only .build/.
rm -f cosmos_lzhang_cosmos_wired_vial.uf2 \
       cosmos_lzhang_cosmos_wired_vial_right.uf2

python3 - "$LEFT" "$RIGHT" <<'EOF'
import struct, sys

left, right = sys.argv[1], sys.argv[2]
blobs = []
for path in (left, right):
    data = open(path, "rb").read()
    assert len(data) > 0, f"{path} is empty"
    assert data[:4] == b"UF2\n", f"{path} is not a UF2 file"
    assert struct.unpack("<I", data[4:8])[0] == 0x9E5D5157, \
        f"{path} has a bad UF2 magic"
    blobs.append(data)
assert len(blobs[0]) == len(blobs[1]), "left and right UF2 sizes differ"
diffs = [i for i, (a, b) in enumerate(zip(*blobs)) if a != b]
assert diffs, "left and right UF2 are identical (handedness not set)"
assert len(diffs) <= 16, f"left and right UF2 differ in {len(diffs)} bytes"
print(f"OK: {left} and {right} are {len(diffs)}-byte handedness variants")
EOF
