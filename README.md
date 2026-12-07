# Halcyon Kyria — experimental RMK port

**Compilation experiment only — do not flash the stock cloud-built UF2 or HEX files.**

Port of the five layers from [my ZMK configuration](https://github.com/smcateer/zmk-halcyon-config/blob/main/config/halcyon_kyria.keymap), source keymap blob `ca1dcd66f250cabd9af613f88ba4fa4be52e656a`. Uses the existing [RMK cloud compilation template](https://rmk.rs/docs/user_guide/create_firmware/cloud_compilation). See [Actions](../../actions) for builds.

## Hardware and limitations

- Two nRF52840 wireless Halcyon halves and a matrix-less nRF52840 split central dongle. Left peripheral index 0, right index 1. The RMK dedicated host dongle feature is not needed for this topology.
- Matrix and encoder GPIOs are translated from [Splitkb's board definitions](https://github.com/splitkb/zmk-halcyon-module/tree/main/boards). 50 normal matrix positions, identical physical ordering to ZMK. Encoder rotation pins are P0.05/P0.04, 4 transitions per detent inferred from ZMK's 80 steps / 20 triggers; direction needs hardware confirmation.
- The two push switches use the separate VIK direct input P0.25, outside the scanned 4×7 matrix. The stock TOML generator does not provide a combined direct-pin and matrix scan; neither push switch is wired in this build. Left encoder press (GUI+Tab) is therefore omitted, right press was unused.
- Bootloader: Splitkb specifies application flash `0x26000..0xEC000`, settings `0xEC000..0xF4000`, bootloader `0xF4000..0x100000`. The generic RMK nRF52840 example instead links at `0x1000`. The cloud template does not establish compatibility with the existing Halcyon UF2 bootloader. A custom linker/build and bootloader investigation are mandatory before flashing any of the three controllers. The storage partition is specified here but does not fix the linker address.
- Coin-cell ADC and voltage-divider disable are translated from Splitkb's coin-cell overlay. Battery percentage calibration, regulator configuration, sleep behaviour and VIK power state are not hardware-tested.

## Behaviour mapping

| Feature | Port |
|---|---|
| Base / Number / Function / Navigation / Symbols | All 50 matrix positions translated |
| Home row mods | RMK Morse flow tap, 500 ms prior idle, 280 ms permissive hold, unilateral tap |
| Other positional holds | Same 280 ms policy without flow tap |
| Eager Ctrl / Shift | Not implemented in RMK; ordinary mod-taps instead ([RMK #975](https://github.com/rmk-rs/rmk/issues/975)) |
| Thumb layers and one-shot Shift | OSL / OSM, 1 s timeout, lazy activation, quick release |
| Punctuation morphs | Forks with unique F23/F24 triggers |
| Encoder modes | Six transparent helper layers; 250 ms hold-tap. Left B also holds Alt via LM. Both sides' modes can coexist, subject to RMK layer priority and lifetime semantics. Fast scroll approximated by five wheel taps, not exact ZMK speed. |
| Reset and ampersand-c-dot | RMK macros |
| Battery/build-info typing | Not ported; Function LT1 intentionally inactive |

The one-shot layer and hold-tap timing semantics are approximations, not an exact emulation of ZMK. Opposite-hand encoder interruption, one-shot NAV expiry while encoder modes are held, and duplicate one-shot use must be tested. The helper layers are transparent for all keys and for the other encoder. Physical keymap positions are hand-tagged for unilateral tap.

The Vial JSON is a simplified physical representation of the matrix, not an exact staggered drawing. The existing cloud workflow is retained and tracks RMK main. Compilation and flashing are different milestones; even a successful CI build does not prove hardware compatibility.

## Next steps

Verify compilation; inspect ELF/UF2 addresses, adapt linker/bootloader safely, then add the separate push-button input and validate on hardware. Preserve the original ZMK firmware for rollback. Do not flash any generated files until the bootloader and flash layout have been verified.
