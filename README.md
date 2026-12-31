# RP2040 Mini Keyboard

A tiny four-key USB keyboard in a USB stick form factor, built around the RP2040 and running [QMK](https://qmk.fm/) firmware.

![RP2040 Mini Keyboard](Images/White_key_RP2040_minikeyboard_with_text.png)

## Version

Version 3.0, for PCB Rev C (1792604589).

## How it works

The keyboard has four keys and two modes. The LED shows which mode is active.

| Key | Normal mode, short press | Normal mode, long press (0.5 s) | Arrow mode (LED on) |
| --- | --- | --- | --- |
| Key 1 | Esc | – | ← Left |
| Key 2 | Tab | – | ↑ Up |
| Key 3 | Enter | – | ↓ Down |
| Key 4 | F2 | Ctrl+Alt+Del | → Right |

- **Switch mode:** press Key 1 and Key 4 at the same time. Press them together again to go back.
- **Long press on Key 4:** Ctrl+Alt+Del is sent once the key has been held for 0.5 seconds. A short press sends F2.
- **Bootloader:** hold Key 1 while plugging the keyboard in. It shows up as the USB drive `RPI-RP2`, ready for new firmware.

The full user manual, in English and Swedish, is in [Manual](Manual/).

## Repository contents

| Folder | Contents |
| --- | --- |
| [Firmware/rppk](Firmware/rppk) | QMK keyboard definition and default keymap |
| [KiCad](KiCad) | Schematic, PCB layout, project file (KiCad 10) and 3D models |
| [Production](Production) | Gerber and drill files (zip), bill of materials (`bom.csv`) and component positions (`.pos`) |
| [3D](3D) | Print-ready enclosure, keycaps, extra keycaps, storage case and assembly jig for Bambu Lab (.3mf) |
| [Manual](Manual) | User manual (Markdown and PDF) |
| [Images](Images) | Product pictures |

## Hardware

| Part | Component |
| --- | --- |
| MCU | Raspberry Pi RP2040 |
| Flash | Winbond W25Q16JVUXIQ, 2 MB (USON-8, 2 × 3 mm) |
| Crystal | Abracon ABM8-272-T3, 12 MHz |
| 3.3 V regulator | Microchip MCP1700T-3302E/MAY |
| USB ESD protection | ST USBLC6-2SC6 |
| USB connector | Molex 48037-2200, USB-A plug |
| Keys | Alps SKHU tactile switches |
| LED | Rohm SML-D12V8WT86 |

GPIO assignment:

| Function | GPIO |
| --- | --- |
| Key 1 (Esc) | GP22 |
| Key 2 (Tab) | GP23 |
| Key 3 (Enter) | GP19 |
| Key 4 (F2 / Ctrl+Alt+Del) | GP20 |
| Arrow mode LED | GP18 |

## Firmware

There are two ways to get the firmware:

- **Download a finished file.** The [latest release](https://github.com/southgrovelab/RP2040_Mini_Keyboard/releases/latest) has one `.uf2` file for each choice of Key 4: F1, F2, F5, F8, F10, F11, F12 and DEL. Nothing needs to be installed. Download the one you want and go to [Flashing](#flashing).
- **Build it yourself with QMK**, if you want to change something or use another key.

## Building the firmware

The firmware is built with QMK. The steps below are for Linux; see the [QMK getting started guide](https://docs.qmk.fm/newbs_getting_started) for Windows and macOS.

### 1. Install QMK

On Debian or Ubuntu:

```bash
sudo apt install pipx git dos2unix
pipx install qmk
pipx ensurepath
```

Open a new terminal, then run:

```bash
qmk setup
```

Answer yes to the questions. This downloads QMK to `~/qmk_firmware` and installs the compiler.

### 2. Add the keyboard to QMK

From the root of this repository:

```bash
cp -r Firmware/rppk ~/qmk_firmware/keyboards/
```

### 3. Compile

```bash
qmk compile -kb rppk -km default
```

The finished firmware is saved as `~/qmk_firmware/rppk_default.uf2`.

## Flashing

1. Put the keyboard in bootloader mode:
   - A new board with empty flash starts in bootloader mode by itself.
   - Otherwise, hold Key 1 while plugging the keyboard in.
2. The keyboard shows up as a USB drive called `RPI-RP2`.
3. Copy the `.uf2` file to the drive, either the one you downloaded or your own `rppk_default.uf2`. The keyboard restarts on its own and is ready to use.

For a firmware you built yourself on Linux:

```bash
cp ~/qmk_firmware/rppk_default.uf2 /media/$USER/RPI-RP2/
```

## Testing the keyboard

On Linux, `evtest` shows exactly what the keyboard sends. With `--grab`, the key presses do not reach the desktop, so Ctrl+Alt+Del is safe to test.

```bash
sudo apt install evtest
sudo evtest --grab
```

Select **RP2040 Mini Keyboard** in the list, then press the keys:

| Action | Expected output |
| --- | --- |
| Key 1, 2, 3 | `KEY_ESC`, `KEY_TAB`, `KEY_ENTER` |
| Key 4, short press | `KEY_F2` |
| Key 4, hold for 0.5 s | `KEY_LEFTCTRL`, `KEY_LEFTALT`, `KEY_DELETE` |
| Key 1 + Key 4 together | No output, the LED turns on or off |
| Key 1, 2, 3, 4 in Arrow mode | `KEY_LEFT`, `KEY_UP`, `KEY_DOWN`, `KEY_RIGHT` |

`value 1` means pressed, `value 0` released and `value 2` repeated while held. Press Ctrl+C on another keyboard to quit.

## Customizing

All settings are in `Firmware/rppk/keymaps/default/`. Recompile and flash after a change.

| What to change | Where |
| --- | --- |
| Key 4, short press (default F2) | Choose it when compiling, see below, or change `KEY4` in `rules.mk` |
| Other key functions | `keymap.c` |
| Long press time (default 500 ms) | `config.h`: `TAPPING_TERM` |
| How close together Key 1 and Key 4 must be pressed (default 50 ms) | `config.h`: `COMBO_TERM` |

To use another key than F2 for Key 4, name it when compiling, without the `KC_` prefix. For example, for F5:

```bash
qmk compile -kb rppk -km default -e KEY4=F5
```

The same works for F1, F11, DEL and so on. Matching keycaps are in [Extra_Keycaps.3mf](3D/Extra_Keycaps.3mf). The long press is always Ctrl+Alt+Del.

Key names are listed in the [QMK keycode reference](https://docs.qmk.fm/keycodes).

## 3D-printed parts

The files are set up for a Bambu Lab X1 Carbon and PLA. The keycaps have their own files because they are printed with a 0.2 mm nozzle, which the small text needs. Everything else uses a 0.4 mm nozzle.

| File | Nozzle | Parts |
| --- | --- | --- |
| [Enclosure_And_Storage.3mf](3D/Enclosure_And_Storage.3mf) | 0.4 mm | Plate 1: storage case, bottom and lid<br>Plate 2: enclosure lid<br>Plate 3: enclosure bottom |
| [Keycaps.3mf](3D/Keycaps.3mf) | 0.2 mm | ESC, TAB, ENT and F2 with two-color text |
| [Extra_Keycaps.3mf](3D/Extra_Keycaps.3mf) | 0.2 mm | Other keycaps for Key 4: F1, F5, F8, F10, F11, F12 and DEL |
| [Assembly_Jig.3mf](3D/Assembly_Jig.3mf) | 0.4 mm | Jig for assembling the enclosure |

Print settings:

| Part | Layer height | Walls | Infill |
| --- | --- | --- | --- |
| Enclosure, lid and bottom | 0.1 mm | 4 | 40% |
| Keycaps | 0.1 mm | 4 | 100% |
| Storage case and assembly jig | 0.2 mm | 2 | 15% |

The extra keycaps have the same size and print settings as the F2 keycap. Delete the ones you don't need in the slicer before printing.

The printed parts are also available on [MakerWorld](https://makerworld.com/en/models/3982670-rp2040-mini-keyboard-4-key-usb-stick-with-case) and [Printables](https://www.printables.com/model/1987045-rp2040-mini-keyboard-4-key-usb-stick-with-case).

## Bill of Materials (3D)

In addition to the 3D-printed parts, you will need:

| Qty | Part | Specification | Used for |
| ---: | --- | --- | --- |
| 4 | Screw | M2 x 6 mm | Enclosure |
| 4 | Nut | M2 | Enclosure |
| 1 | Screw | M2.5 x 16 mm | Storage case hinge |
| 1 | Nut | M2.5 | Storage case hinge |

## Assembling the enclosure

The enclosure is assembled upside down, with the keycaps facing down. [Assembly_Jig.3mf](3D/Assembly_Jig.3mf) is a small printed jig that holds the lid and keeps the keycaps in place, so that both hands are free for the screws.

1. Place the lid in the jig, outside facing down.
2. Put the four M2 nuts in the lid and place the keycaps in their openings.
3. Place the PCB on top, with the switches facing down towards the keycaps.
4. Put the enclosure bottom on and fasten it with the four M2 x 6 mm screws.

## License

| Part | License | File |
| --- | --- | --- |
| Firmware (`Firmware/`) | GPL-2.0-or-later | [Firmware/LICENSE](Firmware/LICENSE) |
| Hardware: KiCad files, Gerbers, enclosure (`KiCad/`, `Production/`, `3D/`) | CERN-OHL-S-2.0 | [LICENSE](LICENSE) |

If you make and distribute a modified version of the hardware, CERN-OHL-S-2.0 requires that you share your modified design files under the same licence.

## Author

Niclas Söderlund, Pickels 3D LAB, 2026
