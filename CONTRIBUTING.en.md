# How to contribute

[Espanol](CONTRIBUTING.md) | **English**

Thanks for wanting to help. The kit has one rule: **every change has to be reversible and, if it
promises performance, it has to come with a measurement**. Issues and pull requests in English or
Spanish are both fine.

## Report a problem

Use the "Bug report" template and include:

- The output of `.\CS2-Tuning-Kit.ps1 -List` (it includes your hardware profile).
- Today's log, in `%LOCALAPPDATA%\CS2TuningKit\logs\` (**Open logs** button).

## Propose a tweak

1. Measure before and after with CapFrameX: at least 3 runs of 60 s on the same map and route.
2. Open an issue with the "Tweak or improvement proposal" template and paste average FPS, 1% low
   and 0.1% low (you can summarize your captures with `tools/Measure-Benchmarks.ps1`).
3. If it fits the FACEIT Ready profile, it gets implemented.

## Implement a tweak

In `src/lib/Tweaks.ps1`:

1. `Invoke-MyTweak -Apply $true/$false`. Write with `Set-RegValue` / `Remove-RegValue`, or call a
   `Backup-*` / `Add-JournalEntry` before touching services, `powercfg` or anything else, so the
   original value is backed up.
2. `Test-MyTweak`, which returns `New-State "ok"|"no"|"partial"|"other"|"na" "detail"`.
3. An entry in `$script:Tweaks` (short Id, name, description with the evidence, impact).
4. If it does not suit some hardware, a rule in `$script:TweakFit` that returns the reason.

Guide texts: `src/data/guides.psd1`. Use `When="tags"` for blocks that depend on the hardware and
`{CPU}`, `{GPU}`, `{HZ}`, `{RAM}`, `{CAP}` instead of fixed values.

## Translations

The code is written in Spanish and the interface is translated when it is shown (`T "text"`, or
`TF "template {0}" value` when there are variable parts). The English translations are in:

- `src/data/i18n.en.psd1`: texts from the code and from `MainWindow.xaml`.
- `src/data/i18n.en.guides.psd1`: blocks from `guides.psd1` and items from `bios-checklist.psd1`.

If you add or change a visible text, add or update its `@{ es = '...'; en = '...' }` pair. `{0}`,
`{1}` and `{CPU}`, `{HZ}`... must stay the same in both versions. `SelfTest.ps1` opens the window
in English and fails if any text is still in Spanish.

## Before opening the PR

```powershell
powershell -ExecutionPolicy Bypass -File .\tests\SelfTest.ps1
```

- Everything in Windows PowerShell 5.1, with no external dependencies.
- Code texts in Spanish, without accents (PowerShell 5.1 reads .ps1 files without BOM as ANSI).
  Translation files are ASCII too.
- Add a line to `CHANGELOG.md`.
