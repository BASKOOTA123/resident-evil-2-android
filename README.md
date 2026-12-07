<p align="center">
  <img src="docs/icon_512.png" width="128" alt="Resident Evil 2 Android Icon" />
</p>

# Resident Evil 2 — Android ARM64 (Clean-Room Lazy JIT)

**[Deutsch (README.de.md)](README.de.md)**

A clean-room on-device x86-64 → ARM64 recompilation runtime for **Resident Evil 2 / Biohazard RE:2** (PC Steam **DirectX 11 non-RT** branch, AppID `883710`) on Android — no Wine, no Box64, no x86 emulator, and **zero copyrighted game files** in this repository or APK.

> **Legal Notice:** You must own a legal PC copy of *Resident Evil 2 / Biohazard RE:2* (Steam DX11 non-RT beta branch: `dx11_non-rt`). The APK contains only open-source engine/runtime code and compiles functions on-device from your own `re2.exe` into a persistent local cache.

## Android ARM64 Hardware Screenshots (AYN Odin3 · Snapdragon 8 Elite · Adreno 830)

| Playable 3D Gas Station (`52.5 fps` displayed) | MIZOIL Interior & Volumetric Flashlight |
|---|---|
| ![Gas Station 3D Gameplay](docs/images/android-gas-station-3d.jpg) | ![Gas Station Flashlight Interior](docs/images/android-gas-station-flashlight.jpg) |

| 3D Rain Character Select & Touch Pad | Bilingual Android Launcher (DE / EN) |
|---|---|
| ![Leon 3D Rain Menu](docs/images/android-leon-menu-3d.jpg) | ![Android Launcher](docs/images/android-launcher-de.jpg) |

> **Hardware Verification:** Verified live on physical ARM64 Android hardware (**AYN Odin3**, Snapdragon 8 Elite / Adreno 830, Android 15) from cold boot through setup wizard, 3D Character Select (`121 fps`), 3D Opening Cutscene (`60–88 fps`), and playable **3D Gas Station exterior & MIZOIL interior with flashlight (`52.5 fps` SurfaceFlinger displayed at 720p Low)**, walking/camera/interact controls, clean AAudio (`0/1000` short blocks), and offline async autosaves (`Android/media/ch.plum.re2recomp/saves/`). See [port/RECOMP_STATUS.md](port/RECOMP_STATUS.md) for the full ledger.

## Architecture
- **On-Device Cranelift ARM64 Lazy JIT (`jit/`):** `iced-x86` decoder + Cranelift `0.138` ARM64 backend with automatic mega-function chunk splitting (`MAX_INSNS = 4096`), ARM64 x86-TSO acquire/release ordering default ON (`re2jit-v3`), W^X 4 MiB slabs, Win64 SEH (`eh64.c`), cross-frame `setjmp`/`longjmp`, and persistent disk code cache (auto-cleaning stale cache versions).
- **Direct3D 11 → Vulkan (`gfx/dxvk/`, `gfx/hp_d3d11.cpp`):** DXVK-Native `1.9.2b` with mobile fixes (`d3d11.floatControls = False` and `d3d11.relaxedBarriers = True` on Qualcomm proprietary drivers, mega compute uber-shader guard for Qualcomm Adreno compiler hang protection, fence-based `DxvkGpuEvent`, opaque swapchain alpha, cached `IDXGIFactory1`, `libadrenotools` Auto-Turnip on Adreno 6xx + System on Adreno 7xx/8xx & Mali + Custom `.zip`/`.so` driver import).
- **Audio (`runtime/src/wasapi.c`):** WASAPI 48 kHz stereo float → SDL3 AAudio with adaptive queue sizing and non-low-latency fallback.
- **Input (`runtime/src/xinput.c`, `PadView.java`):** Native XInput 1.3/1.4 + Raw Input, hardware gamepad support (auto-hides touch overlay) and RE2 touch controls with 4-way D-Pad quick-weapon slots and right-side drag look.
- **Storage, Saves & Lifecycle (`Launcher.java`, `Re2Activity.java`, `GameImporter.java`):** Automatically detects removable SD cards (`getExternalFilesDirs`) for the ~23.5 GB `re_chunk_000.pak`, supports SAF folder import, ZIP/ZIP64 packs, USB/SD copy, isolated `:game` process for clean restarts without Force-Stop, and offline async `ISteamRemoteStorage014` saves in `Android/media/ch.plum.re2recomp/saves/`.

## Required PC Files
Switch your Steam copy to the **`dx11_non-rt`** beta branch (DirectX 11, non-raytraced) and provide your PC folder containing at minimum:
- `re2.exe` (~150.7 MB, DX11 non-RT build)
- `re_chunk_000.pak` (~23.0 GB) + any `patch_*.pak` and `re2_config_default.ini`

## Building the Clean-Room APK
```sh
./build.sh --lazy
```
Outputs a 16-KiB-aligned, v2+v3-signed clean-room ARM64 APK to `out/ResidentEvil2-Android-Lazy-0.2.1.apk` alongside `out/SHA256SUMS.txt`.

Run the clean-tree check before committing:
```sh
python3 tools/audit_clean_tree.py
```

## License
Original runtime, JIT glue, Android launcher, and tools are licensed under the [MIT License](LICENSE). Third-party dependencies fetched at build time (`dxvk-native`, `SDL3`, `libadrenotools`, `Mesa Turnip`, `Cranelift`, `iced-x86`) retain their respective open-source licenses.
