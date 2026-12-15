# CS2 Tuning Kit

[Espanol](README.md) | **English**

[![CI](https://github.com/MatiasSeb/CS2-Optimisation-Guide-For-CS2-forked/actions/workflows/ci.yml/badge.svg)](https://github.com/MatiasSeb/CS2-Optimisation-Guide-For-CS2-forked/actions/workflows/ci.yml)
![Version](https://img.shields.io/badge/version-8.1.0-4C8DFF)
![PowerShell](https://img.shields.io/badge/Windows%20PowerShell-5.1-5391FE)
[![License: MIT](https://img.shields.io/badge/license-MIT-green)](LICENSE)

Gets a Windows PC ready to play **competitive Counter-Strike 2 on FACEIT**. It applies only the
settings that have measurements behind them, adapts to the hardware it detects, saves every value
it changes so it can be undone, and walks you through the BIOS, the GPU and the game settings.

The interface is in English and Spanish: it opens in Spanish on a Spanish Windows and in English
on any other, and you can switch with the **Espanol / English** selector in the sidebar.

![CS2 Tuning Kit main window](docs/img/ventana.png)

- [Why it exists](#why-it-exists)
- [FACEIT Ready profile](#faceit-ready-profile)
- [Before you use it](#before-you-use-it)
- [Usage](#usage)
- [It adapts to your hardware](#it-adapts-to-your-hardware)
- [Backup and restore](#backup-and-restore)
- [Tweaks](#tweaks)
- [What the benchmarks show](#what-the-benchmarks-show)
- [FAQ](#faq)
- [Structure and development](#structure-and-development)
- [Roadmap](ROADMAP.en.md)

## Why it exists

This repo started as a fork of
[cs2kitchen/CS2-Optimisation-Guide-For-CS2](https://github.com/cs2kitchen/CS2-Optimisation-Guide-For-CS2):
**299 CapFrameX captures across 70 configurations** of BIOS and Windows, measured on a Ryzen 7
9800X3D with an RTX 5070 Ti. It is not a guide; it is one person's test log.

The hardware was close to mine (7800X3D + 5070 Ti), so instead of repeating the tests I used them
to decide which settings are worth it, and built a tool that applies them reversibly. Version 8
generalizes it: the kit detects your PC and adjusts what it recommends, because what works on a
single-CCD X3D is not the same as on a two-CCD one, on a hybrid Intel or on a laptop.

The original captures are in [`benchmarks/`](benchmarks) (see [its notice](benchmarks/NOTICE.md))
and the summary in [`docs/RESULTS.en.md`](docs/RESULTS.en.md).

## FACEIT Ready profile

FACEIT Anti-cheat asks for **Secure Boot, TPM 2.0, HVCI (memory integrity), SVM/IOMMU and an
up-to-date Windows**. The kit never turns any of those off and warns you if one is missing
(*FACEIT and Windows Update* tab).

In the benchmarks, turning those protections back on cost about **9% of average FPS but only 2%
of the 1% low**, which is what you feel in a match. It is the price of playing FACEIT, and the kit
does not try to dodge it.

The only exception is Windows Defender, which has its own tab with a ladder of options from less
to more risk: exclusions for CS2 and Steam, cloud at minimum, a shortcut that turns it off only
while you play and turns it back on when you close the game, and fully off. None of that is
applied automatically.

## Before you use it

- **It needs administrator rights.** Almost everything it changes lives in `HKLM`, in services or
  in `powercfg`. `Ejecutar.cmd` asks for permission through the Windows prompt (UAC); the command
  line needs a console opened as administrator.
- **What it touches:** the registry keys in the [Tweaks](#tweaks) table, the startup type of some
  services (SysMain, DiagTrack, WerSvc and Spooler, only if you pick them), the power plan, two NTFS
  settings through `fsutil`, and hibernation. It creates shortcuts on your desktop. Windows
  Defender only changes if you ask for it in its tab.
- **What it never touches:** HVCI, Secure Boot, TPM, SVM/IOMMU, Windows Update, the BIOS, drivers,
  or the game's files or memory.
- **Backup:** before writing, it saves your original value (see [Backup and restore](#backup-and-restore)).
  The first time, also create a **restore point** with the button in the Windows tab.
- **How to undo:** **Revert selected**, **Restore all** or `-RestoreAll`. If the kit would not open,
  the Windows restore point undoes everything it did.
- **No internet:** the kit downloads nothing, connects to no server and sends no data. The WinUtil
  button only copies the command to the clipboard.

### Uninstall

1. Open the kit and press **Restore all** (or `.\CS2-Tuning-Kit.ps1 -RestoreAll` as administrator).
2. Delete the folder where you unzipped the kit.
3. Delete `%LOCALAPPDATA%\CS2TuningKit` (backup, logs, checklist and language setting) and, if you
   created the launcher without Defender, `%ProgramData%\CS2TuningKit` and its desktop shortcut.

Nothing stays installed: the kit has no installer and no services of its own.

## Usage

1. Download **`CS2-Tuning-Kit-vX.Y.Z.zip`** from the [latest release](https://github.com/MatiasSeb/CS2-Optimisation-Guide-For-CS2-forked/releases/latest)
   (under 1 MB; do not download the whole repo, which carries 3 GB of captures).
   Download it only from that page: any other copy may have been modified.
   To check it, compare the SHA256 in the release notes (or in `SHA256SUMS.txt`) with:
   ```powershell
   (Get-FileHash .\CS2-Tuning-Kit-vX.Y.Z.zip -Algorithm SHA256).Hash
   ```
2. Unzip it and double-click **`Ejecutar.cmd`**. Accept the administrator prompt.
   If Windows shows "Windows protected your PC", press *More info* > *Run anyway*.
3. **Restore point** (optional, recommended the first time).
4. **Detect state** > **Select recommended** > review the list > **Apply selected**.
5. Restart if you applied HAGS, hibernation or services.

Requires Windows 10 or 11 and **Windows PowerShell 5.1**, the one that ships with Windows (not
PowerShell 7). It installs nothing and needs no internet connection.

### Command line

```powershell
.\CS2-Tuning-Kit.ps1 -List                     # state of each tweak and whether it is recommended for your PC
.\CS2-Tuning-Kit.ps1 -Apply recommended        # applies the ones recommended for your hardware
.\CS2-Tuning-Kit.ps1 -Apply mouse,usbsus       # individual tweaks (Ids from -List)
.\CS2-Tuning-Kit.ps1 -Revert hags              # back to your original value
.\CS2-Tuning-Kit.ps1 -RestoreAll               # undoes everything the kit changed
.\CS2-Tuning-Kit.ps1 -List -Lang en            # forces the language (es or en)
```

`-Apply`, `-Revert` and `-RestoreAll` need a console opened as administrator. The exit code is
the number of errors (0 = all good), so it works in scripts.

### What each tab is for

| Tab | What for |
|---|---|
| Windows | The tweaks: detected state, apply, revert, restore all |
| FACEIT and Windows Update | Secure Boot, TPM, HVCI, SVM/IOMMU, Defender, patches and pending restarts |
| PC status | CPU, board, BIOS, GPUs and video output, RAM (with an EXPO/XMP warning), disks, power plan |
| Defender and gaming | The Defender ladder and the Tamper Protection state |
| Steam and CS2 | Paths, accounts, analyzed launch options, backup of your config |
| Launch options, Settings, Audio/mouse/network | What helps and what is left over from CS:GO |
| GPU, BIOS, BIOS checklist | Guides filtered by your hardware and a checklist that is saved |
| Stability, How to measure | OCCT, TestMem5, CoreCycler and how to measure with CapFrameX |
| What NOT to do, Sources | What the repo tested that you should not copy, and where each figure comes from |

## It adapts to your hardware

On launch, the kit builds a profile of your PC (shown in the log and in `-List`):

```
Detected hardware: AMD Ryzen 7 7800X3D | NVIDIA GeForce RTX 5070 Ti | 144 Hz | tags: amd, x3d, zen4, 1ccd, smt, nvidia, ddr5, expo, desktop
```

| What it detects | What changes |
|---|---|
| CPU topology | The mask of the "CS2 without Core 0" shortcut: every thread except core 0; on a **two-CCD X3D** only the V-Cache CCD; on **hybrid Intel** only the P-cores; without SMT a single thread is removed |
| Monitor refresh rate | `-refresh` and the FPS cap for G-Sync/FreeSync (Hz - 3) |
| RAM at JEDEC speed | A warning that EXPO/XMP is not on, which is the BIOS setting with the biggest effect on the 1% low |
| Laptop | Does not recommend Ultimate Performance, disabling hibernation or USB suspend |
| Hard drive | Does not recommend disabling SysMain |
| Local printer | Does not recommend disabling the Spooler |
| No dedicated GPU | Does not recommend HAGS |
| AMD or Intel, Zen 3/4/5, X3D, NVIDIA/AMD/Intel Arc, DDR4/DDR5 | The guides and the BIOS checklist show only what applies: EXPO or XMP, SVM or VT-x, PBO or offset undervolt, NVIDIA panel or Adrenalin |

A tweak that does not fit your PC is shown with the reason and left out of "recommended", but you
can still apply it.

## Backup and restore

Before writing any value (registry, services, power plan, `fsutil`, Defender), the kit saves the
previous one in `%LOCALAPPDATA%\CS2TuningKit\backup.json`.

- **Revert selected** goes back to *your* value, not the Windows default. If you apply twice, the original is kept.
- **Restore all** (or `-RestoreAll`) undoes everything, most recent first.
- If something cannot be restored, it stays in the backup to retry; it is never lost.
- If a tweak has no backup (another tool or v7 applied it), reverting uses the Windows default and the log says so.

Everything is logged in `%LOCALAPPDATA%\CS2TuningKit\logs\` (**Open logs** button).

## Tweaks

| Id | Setting | Impact | Recommended |
|---|---|---|---|
| `affin` | Shortcut that launches CS2 without core 0 | **High**: 1% low +7% in the benchmarks | yes |
| `mouse` | No mouse acceleration | High (aim consistency) | yes |
| `usbsus` | No USB selective suspend | High (mouse micro-stutters) | yes, except laptops |
| `power` | Ultimate Performance plan | Medium | yes, except laptops |
| `dvr` | No Game Bar or background recording | Medium | yes |
| `gmode` | Game Mode **on** | Low (turning it off was noise) | yes |
| `pthrot` | No Power Throttling | Medium | yes |
| `mmcss` | MMCSS without a background CPU reserve | Medium | yes |
| `games` | MMCSS: high priority for the Games task | Medium | yes |
| `cs2prio` | Permanent High priority for cs2.exe (IFEO) | Medium | |
| `hags` | Hardware-accelerated GPU scheduling | Variable, needs a restart | |
| `nagle` | No Nagle's algorithm | Low | |
| `netthr` | No multimedia network throttling | Low | |
| `prio` | Win32PrioritySeparation 0x26 | Low, debated | |
| `hiber` | No hibernation or Fast Startup | Low | |
| `sysmain` | No SysMain | Low | except HDD |
| `ntfs` | NTFS without last access or 8.3 names | Low | |
| `telem` | No telemetry (DiagTrack) | Privacy | |
| `wer` | No Windows Error Reporting | Marginal | |
| `spool` | No print queue | Marginal | |
| `visual` | Visual effects at minimum | None in CS2 | |

## What the benchmarks show

Full summary in [`docs/RESULTS.en.md`](docs/RESULTS.en.md). What shaped how the kit works:

- **Windows tweaks barely move the numbers.** Game Mode, power plan, exclusive fullscreen, chipset
  driver and Chris Titus's utility all stayed within run-to-run noise (around 1%).
- **The exception is where the game runs.** Removing core 0 raised the 1% low ~7%, and putting it
  back in another configuration lowered it ~6%. That is why the affinity shortcut is the only
  high-impact tweak, and its mask depends on your CPU.
- **Memory matters.** EXPO plus timing tuning raised the 1% low ~4%.
- **BCLK above 100 is not worth it.** From +1% to -3% depending on the test, with risk to NVMe
  drives on boards without an external clock generator.
- **FACEIT costs ~2% of the 1% low.** Accepted.

Remember that the numbers come from another PC: use them as a direction and measure yours with
CapFrameX (*How to measure* tab).

## FAQ

**Can I get banned for using this?**
It does not touch the game or its memory: it changes Windows settings, creates shortcuts and reads
Steam files. Neither VAC nor FACEIT treats any of that as cheating, and the profile is designed
precisely so it does not break FACEIT's requirements.

**Windows says the script is not signed or will not let it run.**
Use `Ejecutar.cmd`, which opens it with `-ExecutionPolicy Bypass` for that process only. It does
not change your system's policy.

**I turned Defender off from the kit and it is still on.**
Tamper Protection silently blocks it. You have to turn it off by hand in Windows Security; the kit
does not do it on purpose. The Defender tab tells you whether it is on.

**Revert did not leave things as they were.**
If v7 or another tool applied the tweak, there is no backup and the Windows default is used. Check
the log; if it was something else, open an issue with the log attached.

**My monitor is 240/300 Hz and the kit says 144.**
The kit shows what Windows has configured. Raise it in Settings > Display > Advanced display, and
check that the cable is DisplayPort.

**How do I change the language?**
With the **Espanol / English** selector in the sidebar (the window reopens in the new language and
the choice is saved), or with `-Lang en` on the command line.

## Structure and development

```
CS2-Tuning-Kit.ps1        entry point: interface or command line
Ejecutar.cmd              double-click
src/
  CS2TuningKit.psd1/.psm1 module (version)
  lib/Core.ps1            paths, log, backup of original values, Steam/CS2
  lib/I18n.ps1            language: T / TF translate the Spanish source texts
  lib/Hardware.ps1        hardware profile, affinity mask, tags
  lib/Tweaks.ps1          each tweak (apply/detect), catalog and hardware rules
  lib/Diagnostics.ps1     FACEIT, Windows Update, Defender, CS2, PC
  ui/MainWindow.xaml      WPF interface
  ui/Gui.ps1              interface events
  data/guides.psd1        guide texts, filtered by hardware
  data/bios-checklist.psd1
  data/i18n.en*.psd1      English translations
tests/SelfTest.ps1        tests (they do not touch the system)
tools/Measure-Benchmarks.ps1
tools/Build-Release.ps1   distribution ZIP and release notes
benchmarks/               original CapFrameX captures (by cs2kitchen)
docs/                     results and images
```

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\SelfTest.ps1   # tests
powershell -ExecutionPolicy Bypass -File .\tools\Build-Release.ps1   # distribution ZIP in dist\
```

To publish a version: bump `ModuleVersion` in `src\CS2TuningKit.psd1`, add its section to
`CHANGELOG.md` and push a `vX.Y.Z` tag. GitHub Actions runs the tests, builds the ZIP and creates
the release with the changelog notes.

The tests cover hardware detection with sample CPUs, affinity masks, backup and restore (on a test
key in HKCU), the guide data, the full window being built in Spanish and in English, and that the
English window shows no Spanish text. GitHub Actions runs them on every push together with
PSScriptAnalyzer.

The source code and its comments are in Spanish. To contribute, read
[CONTRIBUTING.en.md](CONTRIBUTING.en.md). To report a security problem, read
[SECURITY.md](SECURITY.md#english). What is coming is in [ROADMAP.en.md](ROADMAP.en.md) and the
changes in [CHANGELOG.md](CHANGELOG.md).

## Credits

- Benchmarks: [cs2kitchen/CS2-Optimisation-Guide-For-CS2](https://github.com/cs2kitchen/CS2-Optimisation-Guide-For-CS2).
- Several tweak ideas: [WinUtil by Chris Titus Tech](https://github.com/ChrisTitusTech/winutil). The kit does not run it, it only copies the command.
- Tools recommended by the guides: CapFrameX, OCCT, TestMem5, y-cruncher, CoreCycler, HWiNFO.

## License and disclaimer

MIT for the kit (see [LICENSE](LICENSE)). The captures in `benchmarks/` belong to the original
cs2kitchen repo and are not covered by that license (see [benchmarks/NOTICE.md](benchmarks/NOTICE.md)).

The kit changes system settings. Everything is reversible from the kit itself, but use it at your
own risk and measure before and after: what works on one PC does not always work on another.
