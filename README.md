<p align="center">
  <img src="docs/icon_512.png" width="128" alt="Resident Evil 2 Android Icon" />
</p>

# Resident Evil 2 — Android ARM64 (Clean-Room Lazy JIT)

**[Deutsch (README.de.md)](README.de.md)**

A clean-room on-device x86-64 → ARM64 recompilation runtime for **Resident Evil 2 / Biohazard RE:2** (PC Steam **DirectX 11 non-RT** branch, AppID `883710`) on Android — no Wine, no Box64, no x86 emulator, and **zero copyrighted game files** in this repository or APK.

> **Legal Notice:** You must own a legal PC copy of *Resident Evil 2 / Biohazard RE:2* (Steam DX11 non-RT beta branch: `dx11_non-rt`). The APK contains only open-source engine/runtime code and compiles functions on-device from your own `re2.exe` into a persistent local cache.

## Android ARM64 Hardware Screenshots (AYN Odin3 · Snapdragon 8 Elite · Adreno 830)

| Playable 3D Gas Station (`59.8 fps` · 720p Balanced) | MIZOIL Interior & Flashlight (`59.8 fps` · 720p Balanced) |
|---|---|
| ![Gas Station 3D Gameplay](docs/images/android-gas-station-3d.jpg) | ![Gas Station Flashlight Interior](docs/images/android-gas-station-flashlight.jpg) |

| Native 720p High (`50.5 fps` · 4 GB Tex) | Verified `8.00 GB` VRAM & Graphics Settings |
|---|---|
| ![Gas Station 720p High](docs/images/android-gas-station-high.jpg) | ![Graphics VRAM Settings](docs/images/android-graphics-vram.jpg) |

| 3D Rain Character Select & Touch Pad | Bilingual Android Launcher (DE / EN) |
|---|---|
| ![Leon 3D Rain Menu](docs/images/android-leon-menu-3d.jpg) | ![Android Launcher](docs/images/android-launcher-de.jpg) |

> **Hardware Verification (`v0.3.0`):** Verified live on physical ARM64 Android hardware (**AYN Odin3**, Snapdragon 8 Elite / Adreno 830, Android 15) across all graphics presets — **`59.7–59.8 fps`** at **720p Low** (`1 GB` crisp textures, `59%` GPU), **`58.9–59.8 fps`** at **720p Balanced** (Default: `3 GB` High textures, HBAO+, SSR, SSSS, Contact Shadows, `75–78%` GPU, `thermal=0`), **`55.6–56.4 fps`** at **900p Balanced** (`p99 19.0 ms`), and **`50.3–50.5 fps`** at **720p High** (`4 GB` textures, Max Mesh/Shadows, Mid Volumetrics, Native 100%) — with clean AAudio (`0/1000` short blocks), offline async saves & cold-restart `Continue`, and clean in-game Exit/Relaunch without Force-Stop. See [port/RECOMP_STATUS.md](port/RECOMP_STATUS.md) for the full benchmark matrix.

## Architecture
- **On-Device Cranelift ARM64 Lazy JIT (`jit/`, `re2jit-v4`):** `iced-x86` decoder + Cranelift `0.138` ARM64 backend with automatic mega-function chunk splitting (`MAX_INSNS = 4096`), full live `XMM0–XMM15` NEON vectorization, inline `LOCK`/atomic RMW/CAS, fused `CMP`/`TEST` branches, ARM64 x86-TSO acquire/release ordering default ON (`SE64_JIT_TSO=3`), per-thread L1 `CodeTable` cache, W^X 4 MiB slabs, Win64 SEH (`eh64.c`), cross-frame `setjmp`/`longjmp`, and persistent disk code cache (auto-cleaning older cache versions).
- **Direct3D 11 → Vulkan (`gfx/dxvk/`, `gfx/hp_d3d11.cpp`):** DXVK-Native `1.9.2b` with mobile TBDR fixes (`HP_DXVK_IMPLICIT_FLUSH=0`, `d3d11.floatControls = False`, `d3d11.relaxedBarriers = True`, `dxgi.maxFrameLatency = 3`, Adreno `VK_EXT_memory_budget == 0` UMA fallback, mega compute uber-shader guard, zero-copy `ID3D11DeviceContext` fast paths, fence-based `DxvkGpuEvent`, opaque swapchain alpha, `libadrenotools` Auto-Turnip on Adreno 6xx + System on Adreno 7xx/8xx & Mali + Custom `.zip`/`.so` driver import).
- **Win64 Runtime (`runtime/src/`):** Real per-thread Win32 message queues (`PostThreadMessageW`), thread-safe `re2_config.ini` INI persistence (`game_overlay/` COW with `DirectX11` guard), real `SetupDi`/`D3DKMT` VRAM reporting (`8.00 GB` on Odin3), lock-free atomic+futex SRW locks, WASAPI 48 kHz stereo float → SDL3 AAudio, native XInput + Raw Input, and offline async `ISteamRemoteStorage014` saves in `Android/media/ch.plum.re2recomp/saves/`.
- **Storage, Presets & Lifecycle (`Launcher.java`, `Re2Activity.java`, `GameImporter.java`):** Automatically detects removable SD cards (`getExternalFilesDirs`) for the ~23.5 GB `re_chunk_000.pak`, supports SAF folder import, ZIP/ZIP64 packs, USB/SD copy, `Low / Balanced / High` presets, `540p / 720p / 900p / Native` scaling, isolated `:game` process for clean restarts without Force-Stop, and 1-Tap Copy Log.

## Required PC Files
Switch your Steam copy to the **`dx11_non-rt`** beta branch (DirectX 11, non-raytraced) and provide your PC folder containing at minimum:
- `re2.exe` (~150.7 MB, DX11 non-RT build)
- `re_chunk_000.pak` (~23.0 GB) + any `patch_*.pak` and `re2_config_default.ini`

## Building the Clean-Room APK
```sh
./build.sh --lazy
```
Outputs a 16-KiB-aligned, v2+v3-signed clean-room ARM64 APK to `out/ResidentEvil2-Android-Lazy-0.3.0.apk` alongside `out/SHA256SUMS.txt`.

Run the clean-tree check before committing:
```sh
python3 tools/audit_clean_tree.py
```

## License
Original runtime, JIT glue, Android launcher, and tools are licensed under the [MIT License](LICENSE). Third-party dependencies fetched at build time (`dxvk-native`, `SDL3`, `libadrenotools`, `Mesa Turnip`, `Cranelift`, `iced-x86`) retain their respective open-source licenses.
