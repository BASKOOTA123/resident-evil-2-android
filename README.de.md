<p align="center">
  <img src="docs/icon_512.png" width="128" alt="Resident Evil 2 Android Icon" />
</p>

# Resident Evil 2 — Android ARM64 (Clean-Room Lazy JIT)

**[English (README.md)](README.md)**

Eine Clean-Room-On-Device-Rekompilierung (x86-64 → ARM64) von **Resident Evil 2 / Biohazard RE:2** (PC-Steam-Branch **DirectX 11 Non-RT**, AppID `883710`) für Android — ohne Wine, ohne Box64, ohne x86-Emulator und mit **null urheberrechtlich geschützten Spieldateien** im Repository oder in der APK.

> **Rechtlicher Hinweis:** Es wird deine eigene, legal erworbene PC-Version von *Resident Evil 2 / Biohazard RE:2* (Steam-Beta-Branch `dx11_non-rt`) benötigt. Die APK enthält ausschließlich Open-Source-Runtime-/JIT-Code und kompiliert Funktionen direkt auf dem Gerät aus deiner eigenen `re2.exe` in einen lokalen Cache.

## Android-ARM64-Hardware-Screenshots (AYN Odin3 · Snapdragon 8 Elite · Adreno 830)

| Spielbare 3D-Tankstelle (`59,8 fps` · 720p Ausgewogen) | MIZOIL-Innenraum & Taschenlampe (`59,8 fps` · 720p Ausgewogen) |
|---|---|
| ![3D-Tankstellen-Gameplay](docs/images/android-gas-station-3d.jpg) | ![Tankstelle Innenraum Taschenlampe](docs/images/android-gas-station-flashlight.jpg) |

| Natives 720p Hoch (`50,5 fps` · 4 GB Tex) | Verifiziertes `8,00 GB` VRAM & Grafikmenü |
|---|---|
| ![Tankstelle 720p Hoch](docs/images/android-gas-station-high.jpg) | ![Grafik VRAM Menü](docs/images/android-graphics-vram.jpg) |

| 3D-Regen-Charakterauswahl & Touch-Overlay | Zweisprachiger Android-Launcher (DE / EN) |
|---|---|
| ![Leon 3D-Regen-Menü](docs/images/android-leon-menu-3d.jpg) | ![Android-Launcher](docs/images/android-launcher-de.jpg) |

> **Hardware-Verifizierung (`v0.3.0`):** Live auf physischer ARM64-Android-Hardware (**AYN Odin3**, Snapdragon 8 Elite / Adreno 830, Android 15) über alle Grafik-Presets verifiziert — **`59,7–59,8 fps`** bei **720p Niedrig** (`1 GB` scharfe Texturen, `59%` GPU), **`58,9–59,8 fps`** bei **720p Ausgewogen** (Standard: `3 GB` High-Texturen, HBAO+, SSR, SSSS, Contact Shadows, `75–78%` GPU, `thermal=0`), **`55,6–56,4 fps`** bei **900p Ausgewogen** (`p99 19,0 ms`) und **`50,3–50,5 fps`** bei **720p Hoch** (`4 GB` Texturen, Max Mesh/Schatten, Mid-Volumetrics, Nativ 100%) — mit fehlerfreiem AAudio (`0/1000` Aussetzer), Offline-Autosaves inkl. Kaltstart-`Continue` und sauberem Beenden/Neustart ohne Force-Stop. Vollständige Benchmark-Matrix in [port/RECOMP_STATUS.md](port/RECOMP_STATUS.md).

## Architektur & Features
- **On-Device Cranelift ARM64 Lazy JIT (`jit/`, `re2jit-v4`):** `iced-x86`-Decoder + Cranelift-`0.138`-ARM64-Backend mit automatischem Splitting für RE-Engine-Megafunktionen (`MAX_INSNS = 4096`), voller `XMM0–XMM15`-NEON-Vektorisierung, Inline-`LOCK`/Atomics, fusionierten `CMP`/`TEST`-Sprüngen, standardmäßig aktivierter ARM64-x86-TSO-Speicherordnung (`SE64_JIT_TSO=3`), Per-Thread-L1-`CodeTable`-Cache, W^X-4-MiB-Slabs, Win64-SEH, Cross-Frame-`setjmp`/`longjmp` und persistentem Disk-Cache (inkl. automatischer Bereinigung alter Cache-Versionen).
- **Direct3D 11 → Vulkan (`gfx/dxvk/`, `gfx/hp_d3d11.cpp`):** DXVK-Native `1.9.2b` mit Mobil-TBDR-Fixes (`HP_DXVK_IMPLICIT_FLUSH=0`, `d3d11.floatControls = False`, `d3d11.relaxedBarriers = True`, `dxgi.maxFrameLatency = 3`, Adreno-UMA-`VK_EXT_memory_budget`-Fallback, Mega-Compute-Shader-Guard, Zero-Copy-`ID3D11DeviceContext`-Fastpaths, Fence-basiertes `DxvkGpuEvent`, opakes Present-Alpha, `libadrenotools` mit Auto-Turnip für Adreno 6xx, System-Vulkan für Adreno 7xx/8xx & Mali sowie Import eigener `.zip`/`.so`-Vulkan-Treiber).
- **Win64-Runtime (`runtime/src/`):** Echte Per-Thread-Win32-Message-Queues (`PostThreadMessageW`), echte `re2_config.ini`-INI-Persistenz (`game_overlay/` COW mit `DirectX11`-Guard), echte `SetupDi`/`D3DKMT`-VRAM-Meldung (`8,00 GB` auf Odin3), lock-free Atomic+Futex-SRW-Locks, WASAPI 48 kHz Stereo-Float → SDL3 AAudio, natives XInput-Gamepad + RE2-Touch-Overlay und asynchrone Offline-Spielstände (`ISteamRemoteStorage014`) unter `Android/media/ch.plum.re2recomp/saves/`.
- **Speicher, Presets & Lifecycle:** Automatische SD-Karten-Erkennung (`getExternalFilesDirs`) für das ~23,5 GB große `re_chunk_000.pak`, Ordner- & ZIP64-Import im zweisprachigen Launcher (EN/DE), Presets (`Niedrig / Ausgewogen / Hoch`), Skalierung (`540p / 720p / 900p / Nativ`), isolierter `:game`-Prozess für saubere Neustarts ohne Force-Stop und 1-Tap-Diagnose-Log-Kopie.

## Benötigte PC-Dateien
Wähle in Steam den Beta-Branch **`dx11_non-rt`** (DirectX 11 ohne Raytracing) und importiere den PC-Ordner mit mindestens:
- `re2.exe` (~150,7 MB, DX11-Non-RT-Build)
- `re_chunk_000.pak` (~23,0 GB) + ggf. `patch_*.pak` & `re2_config_default.ini`

## Clean-Room-APK selbst bauen
```sh
./build.sh --lazy
```
Erzeugt eine 16-KiB-ausgerichtete, v2+v3-signierte Clean-Room-ARM64-APK unter `out/ResidentEvil2-Android-Lazy-0.3.0.apk` inkl. `out/SHA256SUMS.txt`.
