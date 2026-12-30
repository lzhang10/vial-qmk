# cosmos_wired

Cosmos-generated split keyboard (RP2040, Lemon wired microcontrollers),
ported from `keyboards/cosmos/lzhang_cosmos_wired/` in `lzhang10-v2`
of qmk_firmware. The keyboard definition (`keyboard.json`, `config.h`,
`rules.mk`, `vik/`) is copied verbatim except for the USB identity:
VID `0xFEE3`, PID `0x0003`, so the Vial build is distinct from the
QMK build (`0x0001` / `0x0001`).

## Vial keymap

`keymaps/vial/` is the only keymap in this tree. `vial.json`
uses the KLE layout from `via-cosmotyl-v1.json` (rotations
included); only the name, VID/PID, and matrix are set here. Layer 0 is
the custom base layer (58 keys). Layers 1-9 start empty. Edit layers in
the browser at https://vial.rocks/ after flashing. The Vial unlock
combo is the two inner thumb keys, `OSM(KC_LSFT)` and `OSM(KC_RSFT)`
on Layer 0.

The keymap sets `NUM_WORD_ENABLE`, like cheapino: assign a key to
`TG: Layer n` in the Vial UI to arm the number layer mode. No
keymap code change is needed. See `README.lzhang10.md` at the
repository root for the num-word behavior.

RGB is mood-only `rgblight` (WS2812, `rainbow_mood`), as in the QMK
build. The keymap keeps the GP11 relay code for the Lemon Wired v5
relay, which is active-high (low on v4). The relay follows
`rgblight_is_enabled() && rgblight_get_val() > 0`, so the LEDs power
only while rgblight is on in Vial; the default is off, and the
on/off and brightness settings persist in EEPROM. Per-key RGB is
not enabled.

## Build

```sh
keyboards/cosmos/lzhang_cosmos_wired/build.sh
```

The script builds each half separately and checks that the two
UF2s are handedness variants of one firmware. The UF2s land in
`.build/`: `cosmos_lzhang_cosmos_wired_vial.uf2` (left) and
`cosmos_lzhang_cosmos_wired_vial_right.uf2` (right).

Manual equivalent, from the root of this repository. The
`uf2-split-left` and `uf2-split-right` targets build the
handedness-specific UF2 and then attempt to flash it, so they
require the microcontroller in bootloader mode (RP2-RP2 drive).
`PROGRAM_CMD=true` skips the flash attempt when building without
hardware:

```sh
qmk compile -kb cosmos/lzhang_cosmos_wired -km vial -t uf2-split-left -e PROGRAM_CMD=true
qmk compile -kb cosmos/lzhang_cosmos_wired -km vial -t uf2-split-right -e TARGET=cosmos_lzhang_cosmos_wired_vial_right -e PROGRAM_CMD=true
```

Flash both halves: enter bootloader mode on each microcontroller
(double-tap reset) and copy the matching `.uf2` file to the
RP2-RP2 drive.
