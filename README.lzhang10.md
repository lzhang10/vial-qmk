# cheapino

```
qmk compile -kb cheapino -km vial
```

Then press and hold RESET, then BOOT, then release RESET then BOOT.

copy cheapino_vial.uf2 to the device then eject the volume.

# cosmos (lzhang_cosmos_wired)

Split RP2040 keyboard, ported from `lzhang10-v2` of qmk_firmware.
The `vial` keymap layer 0 is the QMK `default` keymap (58 keys);
layers 1-9 start empty. USB VID `0xFEE3`, PID `0x0003`.

```
keyboards/cosmos/lzhang_cosmos_wired/build.sh
```

Builds both halves and checks the two UF2s are handedness
variants of one firmware. The UF2s land in `.build/`:
`cosmos_lzhang_cosmos_wired_vial.uf2` (left) and
`cosmos_lzhang_cosmos_wired_vial_right.uf2` (right). See
`keyboards/cosmos/lzhang_cosmos_wired/readme.md` for flashing.
The `vial` keymap also sets `NUM_WORD_ENABLE`.

## Num word (number layer mode)

The vial keymap builds with `NUM_WORD_ENABLE` (set in
`keyboards/cheapino/keymaps/vial/rules.mk`). It turns a `TG: Layer n` key into a
Caps-Word style number layer mode. Assign one key to `TG: Layer n` in the VIAL
web UI. No keymap code change is needed.

Behavior:

- Tap the assigned key: the mode arms, layer n turns on and stays on. The
  standard `TG` toggle action does not fire (both press and release are
  consumed by the feature).
- While armed, keep-set keys keep the mode on: `0`-`9`, numpad `P0`-`P9`,
  `-`, `+`, `.`, Backspace, and the arrow keys. They type from layer n.
- Layer keys (`MO`, `TO`, `TT`, `OSL`, `DF`, PDF) do not affect the mode.
  One-shot layer keys keep their standard behavior.
- `TG(m)` re-targets the mode to layer m while armed.
- Any other key disarms the mode, turns layer n off, and types itself on the
  previous layer. Note: the trigger key reads its keycode from layer n while
  armed. If it is `KC_NO` (or any non-keep key) on layer n, pressing it
  disarms. Bind `TG(n)` to it on layer n as well if you want a re-target
  instead.
- 5 seconds of idle disarms the mode. Configurable with
  `NUM_WORD_IDLE_TIMEOUT` (ms).

Implementation (board-agnostic, mirrors the Caps Word structure):

- `quantum/num_word.c` / `num_word.h` — mode state, arm/disarm, idle timeout
  task (runs in the housekeeping loop).
- `quantum/process_keycode/process_num_word.c` / `.h` — process_keycode
  handler. Intercepts `TG(n)` before action processing and consumes press and
  release so the stock toggle never fires. A release that fell through would
  be re-derived as `TG` by `process_action_record()` and execute the stock
  toggle, fighting the mode.
- Wiring: `builddefs/generic_features.mk` (`NUM_WORD` in `GENERIC_FEATURES`),
  `builddefs/show_options.mk`, `quantum/quantum.c` (process chain),
  `quantum/keyboard.c` (task).

Behavior change on cheapino: `TG(n)` no longer acts as a true layer toggle.
It arms the num word mode. Other keymaps are unaffected (flag unset).
