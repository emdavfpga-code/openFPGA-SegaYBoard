![EmDav Sega Y Board](banner.svg)

# EmDav Sega Y Board v0.1.1

Choose **Arcade Multi > Sega Y Board** for the five-game menu or open a game directly under **Arcade**. Enable platform grouping on your Pocket to see both categories. This port by EmDav is based on [rossops' MiSTer core](https://github.com/rossops/Arcade-SegaYBoard_MiSTer).

[**Download the Pocket ZIP**](https://github.com/emdavfpga-code/openFPGA-SegaYBoard/releases/download/v0.1.1/EmDav-SegaYBoard-v0.1.1-Pocket.zip) | [Source and release notes](https://github.com/emdavfpga-code/openFPGA-SegaYBoard/releases/tag/v0.1.1) | [Checksum](SHA256SUMS.txt)

**Early release.** This update adds five standalone launchers and six EmDav platform cards. All entries use the same bitstream tested in v0.1.0. The standalone launchers still need testing on Pocket. Timing violations remain and may cause intermittent errors.

## Installation

1. Back up your core, presets and saves. Extract the Pocket ZIP and merge **Assets**, **Cores**, **Platforms** and **Presets** into the microSD root. Keep existing game files.
2. For **Arcade Multi**, put your own packed images in `Assets/segaymulti/common/`. Keep the launcher filenames unchanged.
3. For **Arcade**, put each packed image in the folder shown below. To use both menus, keep a copy in both locations. Create missing folders if needed.
4. Safely eject the card. Open **openFPGA**, then select a game or the collection.

| Game | Packed image | Individual game folder | Year |
| --- | --- | --- | --- |
| Galaxy Force II | `gforce2.rom` | `Assets/sygforce2/common/` | 1988 |
| G-LOC Air Battle | `gloc.rom` | `Assets/sygloc/common/` | 1990 |
| Power Drift | `pdrift.rom` | `Assets/sypdrift/common/` | 1988 |
| Rail Chase | `rchase.rom` | `Assets/syrchase/common/` | 1991 |
| Strike Fighter | `strkfgtr.rom` | `Assets/systrkfgtr/common/` | 1991 |

No commercial ROMs are included. Renaming a ZIP will not convert it. Check image sizes and SHA-256 values against [games.json](games.json).

## Pocket screenshots

| Galaxy Force II | Power Drift |
| --- | --- |
| ![Galaxy Force II](gforce2.png) | ![Power Drift](pdrift.png) |
| **Rail Chase** | **Takeoff** |
| ![Rail Chase](rchase.png) | ![Takeoff](runway.png) |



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

Use **Quit** in the Pocket menu to write scores. The collection uses separate regions of the same `yboard.ybs` file. Standalone games use independent saves. Strike Fighter does not save scores. Back up your files before testing. Sleep is disabled.

## Build and credits

Download the tagged source ZIP from the release page. Install Quartus Prime Lite 23.1 Standard with Cyclone V support. Run `./Build.ps1` in PowerShell from the extracted directory. The script builds `fpga/ap_core.qpf` and places the converted bitstream in `SD/Cores/EmDav.SegaYMulti/`.

Run `./Package.ps1` with PowerShell 7 on Windows to generate the six launchers under `dist/`. Use a fresh output directory for each build. The verification report covers the original bitstream. The build uses 16,046 of 18,480 ALMs on the 5CEBA4F23C8. Setup slack reached -0.977 ns at 0 °C and -0.110 ns at 85 °C. Worst hold slack was +0.029 ns. Some paths remain unconstrained. The bundled verification report predates hardware testing. Synthetic tests passed, though the local Icarus compiler reported an access violation after generating simulation images. See the source archive for test instructions.

EmDav developed the Pocket integration, controls, menus and score storage. Thanks to rossops and the upstream MiSTer contributors. See [LICENSE](LICENSE) and the individual source notices for licensing.

Released bitstream SHA-256 `f5e9702436580e56c3c3393fe483f91ac7c1499f7b9a2f041d8bdb817c81892e`

## Support

This core is free and always will be. If you'd like to support my Pocket porting work, you can [buy me a coffee](https://buymeacoffee.com/emdavfpgav).

<a href="https://buymeacoffee.com/emdavfpgav"><img src="https://raw.githubusercontent.com/emdavfpga-code/openFPGA-Battletoads/1a2ee0d9f5565688d263b91995d32ef1c2679331/docs/images/buy-me-a-coffee-qr.png" alt="Buy Me a Coffee QR code" width="180"></a>
