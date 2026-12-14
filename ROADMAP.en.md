# Roadmap

[Espanol](ROADMAP.md) | **English**

What is coming, in order. Each item comes from a real limitation of v8 or from what the benchmarks
showed. New proposals: open an issue with the "Tweak or improvement proposal" template.

## v8.1: polish what already exists

- [x] **GitHub releases**: a ZIP with just the kit (without the 3 GB of `benchmarks/`) built by CI
      on every tag.
- [ ] **Optional installer**: desktop and Start menu shortcut with its own icon, and an uninstall
      that offers "Restore all" before deleting.
- [x] **SHA256 hash** of the ZIP in every release, to check the download.
- [ ] **Code signing** for the scripts, so Windows SmartScreen does not flag them as unknown.
- [ ] **Exact monitor refresh rate**: read it with the Windows display API instead of WMI, which
      truncates the Hz and cannot tell which monitor is the main one.
- [ ] **"Your PC" tab** in the interface: the detected profile and what each tag changes, instead
      of a single line in the log.
- [ ] **Preview before applying** (`-WhatIf` and a dialog in the UI): which values will be written
      and which ones are there today.
- [ ] Tab names that depend on the hardware ("GPU / NVIDIA" only with NVIDIA).
- [x] Also back up the delayed start of services (before, they came back as Automatic).

## v9: measure instead of guessing

- [ ] **Built-in benchmark**: run a PresentMon capture on a test map and save average FPS, 1% and
      0.1% low before and after applying, with the same math as `tools/Measure-Benchmarks.ps1`.
      The idea is that each user confirms on THEIR PC what the repo's benchmarks say on another.
- [ ] **Profiles**: FACEIT Ready (the current one), Valve matchmaking only (allows more in
      Defender) and Laptop (prioritizes temperature and battery).
- [ ] **Export and import** the tweak selection to replicate it on another PC.
- [x] Interface and guides in **English**, with a language selector (taken from the Windows language).

## Later

- [ ] **Community results**: let anyone who wants to send their before/after measurements together
      with the hardware profile (anonymous and optional), so the recommendations come from many
      PCs and not just one.
- [ ] BIOS guides with exact paths per motherboard maker (ASUS, MSI, Gigabyte, ASRock).
- [ ] GPU driver settings (cs2.exe profile in NVIDIA/AMD), reversible.

## Out of scope

- Turning off HVCI, Secure Boot, TPM, SVM/IOMMU or Windows Update: it breaks the FACEIT profile.
- Automatic BIOS changes: they are explained and validated, but you apply them.
- Touching game files or memory.
