![EmDav Sega Y Board](banner.svg)

# EmDav Sega Y Board v0.1.0

Play five Sega Y Board arcade games on Analogue Pocket from **openFPGA → Arcade Multi → Sega Y Board**. EmDav’s port builds on [rossops’ MiSTer core](https://github.com/rossops/Arcade-SegaYBoard_MiSTer).

[**Download the Pocket ZIP**](https://github.com/emdavfpga-code/openFPGA-SegaYBoard/releases/download/v0.1.0/EmDav-SegaYBoard-v0.1.0-Pocket.zip) · [Quartus source and tests](https://github.com/emdavfpga-code/openFPGA-SegaYBoard/releases/download/v0.1.0/EmDav-SegaYBoard-v0.1.0-Source.zip) · [SHA-256 checksums](SHA256SUMS.txt)

**Early release.** Initial Pocket testing was positive. Timing violations remain and may cause intermittent errors. Back up your saves before updating.

## Pocket screenshots

| Galaxy Force II | Power Drift |
| --- | --- |
| ![Galaxy Force II tunnel](gforce2.png) | ![Power Drift course selection](pdrift.png) |
| **Rail Chase** | **Flight game takeoff** |
| ![Rail Chase mine cart](rchase.png) | ![Jet on runway](runway.png) |

## Installation

1. Extract the Pocket ZIP on your computer. Back up any existing Sega Y Board core, presets and saves.
2. Merge **Assets**, **Cores**, **Platforms** and **Presets** into the root of the microSD card. Keep the launcher filenames unchanged so the Pocket can load each game’s settings.
3. Place your own packed game images in `Assets/segaymulti/common/`. Keep any matching images already there. The package contains no game ROMs. Simply renaming a ZIP will not convert it.
4. Safely eject the card, open **openFPGA → Arcade Multi → Sega Y Board** and select an installed game.

## Game files

| Game | Packed image | Bytes | Score saving |
| --- | --- | ---: | --- |
| Galaxy Force II | `gforce2.rom` | 9,502,784 | Experimental |
| G-LOC Air Battle | `gloc.rom` | 22,085,696 | Experimental |
| Power Drift | `pdrift.rom` | 9,502,784 | Experimental |
| Rail Chase | `rchase.rom` | 17,891,392 | Experimental |
| Strike Fighter | `strkfgtr.rom` | 22,085,696 | Unsupported |

Compare your images with the SHA-256 values in [games.json](games.json). The package expects prebuilt images and does not include a ROM builder.

## Controls

| Pocket | Function |
| --- | --- |
| Select / Start | Insert credit / start |
| D-pad | Steer or aim |
| A / B | Game actions |
| X | Change gear or use a third action |
| R / L | Accelerate or slow down |
| Y + R / Y + L | Test / service |

## Core settings

Press the Analogue button and open **Core Settings**. Options vary by game. Choose the display aspect ratio, adjust stick response and range, or change cabinet options such as difficulty and demo sounds. Rail Chase includes crosshair and cursor controls.

Use **Quit** in the Pocket menu to write scores. The four supported games use separate regions of the same `yboard.ybs` file. Back it up before testing. Sleep is disabled.

## Build and credits

Download and extract the **Quartus source and tests** ZIP above. Install Quartus Prime Lite 23.1 Standard with Cyclone V support. Run `./Build.ps1` in PowerShell from the extracted directory. The script builds `fpga/ap_core.qpf` and places the converted bitstream in `SD/Cores/EmDav.SegaYMulti/`.

The build uses 16,046 of 18,480 ALMs on the 5CEBA4F23C8. Setup slack reached −0.977 ns at 0 °C and −0.110 ns at 85 °C. Worst hold slack was +0.029 ns. Some paths remain unconstrained. The bundled verification report predates hardware testing. Synthetic tests passed, though the local Icarus compiler reported an access violation after generating simulation images. See the source archive for test instructions.

EmDav developed the Pocket integration, controls, menus and score storage. Thanks to rossops and the upstream MiSTer contributors. See [LICENSE](LICENSE) and the individual source notices for licensing.

Released bitstream SHA-256 `f5e9702436580e56c3c3393fe483f91ac7c1499f7b9a2f041d8bdb817c81892e`

