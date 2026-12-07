<p align="center">
  <img src="docs/icon_512.png" width="128" alt="Resident Evil 2 Android Icon" />
</p>

# Resident Evil 2 — Android ARM64 (Clean-Room Lazy JIT)

**[Deutsch (README.de.md)](README.de.md)**

A clean-room on-device x86-64 → ARM64 recompilation runtime for **Resident Evil 2 / Biohazard RE:2** (PC Steam **DirectX 11 non-RT** branch, AppID `883710`) on Android — no Wine, no Box64, no x86 emulator, and **zero copyrighted game files** in this repository or APK.

> **Legal Notice:** You must own a legal PC copy of *Resident Evil 2 / Biohazard RE:2* (Steam DX11 non-RT beta branch: `dx11_non-rt`). The APK contains only open-source engine/runtime code and compiles functions on-device from your own `re2.exe` into a persistent local cache.

## Host-Verified Screenshots (Linux x86-64 · Cranelift Lazy JIT · DXVK-Native D3D11)

| RE Engine Boot | 3D Rain Character Select (Leon S. Kennedy) |
|---|---|
| ![RE Engine Logo](docs/images/host-re-engine-logo.jpg) | ![Leon 3D Rain Menu](docs/images/host-leon-menu-3d.jpg) |

| Initial Settings (XInput) | Difficulty Select |
|---|---|
| ![Initial Settings](docs/images/host-initial-settings.jpg) | ![Difficulty Select](docs/images/host-difficulty-select.jpg) |

> **Verification Status:** Verified on Linux x86-64 host through boot logos, setup wizard, real-time 3D Character Select, Difficulty Select, and 3D level load (`55,000+` JIT functions, `61` compute shaders, live WASAPI audio). See [port/RECOMP_STATUS.md](port/RECOMP_STATUS.md) for host vs. Android hardware verification details.

## Architecture
- **On-Device Cranelift ARM64 Lazy JIT (`jit/`):** `iced-x86` decoder + Cranelift `0.138` ARM64 backend with automatic mega-function chunk splitting (`MAX_INSNS = 4096`), W^X 4 MiB slabs, Win64 SEH (`eh64.c`), cross-frame `setjmp`/`longjmp`, and persistent disk code cache (`re2jit-v1`).
- **Direct3D 11 → Vulkan (`gfx/dxvk/`, `gfx/hp_d3d11.cpp`):** DXVK-Native `1.9.2b` with mobile fixes (`d3d11.floatControls = False` on Qualcomm proprietary drivers, fence-based `DxvkGpuEvent`, opaque swapchain alpha, cached `IDXGIFactory1`, `libadrenotools` Auto-Turnip on Adreno 6xx + System on Adreno 7xx/8xx & Mali + Custom `.zip`/`.so` driver import).
- **Audio (`runtime/src/wasapi.c`):** WASAPI 48 kHz stereo float → SDL3 AAudio/OpenSLES.
- **Input (`runtime/src/xinput.c`, `PadView.java`):** Native XInput 1.3/1.4 + Raw Input, hardware gamepad support (auto-hides touch overlay) and RE2 touch controls with 4-way D-Pad quick-weapon slots.
- **Storage & Saves (`Launcher.java`, `GameImporter.java`):** Automatically detects removable SD cards (`getExternalFilesDirs`) for the ~23.5 GB `re_chunk_000.pak`, supports SAF folder import, ZIP/ZIP64 packs, and USB/SD copy. Saves persist offline in `Android/media/ch.plum.re2recomp/saves/`.

## Required PC Files
Switch your Steam copy to the **`dx11_non-rt`** beta branch (DirectX 11, non-raytraced) and provide your PC folder containing at minimum:
- `re2.exe` (~150.7 MB, DX11 non-RT build)
- `re_chunk_000.pak` (~23.0 GB) + any `patch_*.pak` and `re2_config_default.ini`

## Building the Clean-Room APK
```sh
./build.sh --lazy
```
Outputs a 16-KiB-aligned, v2+v3-signed clean-room ARM64 APK to `out/ResidentEvil2-Android-Lazy-0.1.0.apk` alongside `out/SHA256SUMS.txt`.

Run the clean-tree check before committing:
```sh
python3 tools/audit_clean_tree.py
```

## License
Original runtime, JIT glue, Android launcher, and tools are licensed under the [MIT License](LICENSE). Third-party dependencies fetched at build time (`dxvk-native`, `SDL3`, `libadrenotools`, `Mesa Turnip`, `Cranelift`, `iced-x86`) retain their respective open-source licenses.
