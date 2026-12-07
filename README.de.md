<p align="center">
  <img src="docs/icon_512.png" width="128" alt="Resident Evil 2 Android Icon" />
</p>

# Resident Evil 2 — Android ARM64 (Clean-Room Lazy JIT)

**[English (README.md)](README.md)**

Eine Clean-Room-On-Device-Rekompilierung (x86-64 → ARM64) von **Resident Evil 2 / Biohazard RE:2** (PC-Steam-Branch **DirectX 11 Non-RT**, AppID `883710`) für Android — ohne Wine, ohne Box64, ohne x86-Emulator und mit **null urheberrechtlich geschützten Spieldateien** im Repository oder in der APK.

> **Rechtlicher Hinweis:** Es wird deine eigene, legal erworbene PC-Version von *Resident Evil 2 / Biohazard RE:2* (Steam-Beta-Branch `dx11_non-rt`) benötigt. Die APK enthält ausschließlich Open-Source-Runtime-/JIT-Code und kompiliert Funktionen direkt auf dem Gerät aus deiner eigenen `re2.exe` in einen lokalen Cache.

## Android-ARM64-Hardware-Screenshots (AYN Odin3 · Snapdragon 8 Elite · Adreno 830)

| Spielbare 3D-Tankstelle (`52,5 fps` angezeigt) | MIZOIL-Innenraum & volumetrische Taschenlampe |
|---|---|
| ![3D-Tankstellen-Gameplay](docs/images/android-gas-station-3d.jpg) | ![Tankstelle Innenraum Taschenlampe](docs/images/android-gas-station-flashlight.jpg) |

| 3D-Regen-Charakterauswahl & Touch-Overlay | Zweisprachiger Android-Launcher (DE / EN) |
|---|---|
| ![Leon 3D-Regen-Menü](docs/images/android-leon-menu-3d.jpg) | ![Android-Launcher](docs/images/android-launcher-de.jpg) |

> **Hardware-Verifizierung:** Live auf physischer ARM64-Android-Hardware (**AYN Odin3**, Snapdragon 8 Elite / Adreno 830, Android 15) verifiziert — vom Kaltstart über den Setup-Assistenten, 3D-Charakterauswahl (`121 fps`) und 3D-Intro-Cutscene (`60–88 fps`) bis ins spielbare **3D-Tankstellen-Gameplay draußen & im MIZOIL-Innenraum mit Taschenlampe (`52,5 fps` via SurfaceFlinger bei 720p Niedrig)**, Laufen/Kamera/Interaktion, fehlerfreiem AAudio (`0/1000` Aussetzer) und Offline-Autosaves (`Android/media/ch.plum.re2recomp/saves/`). Details in [port/RECOMP_STATUS.md](port/RECOMP_STATUS.md).

## Architektur & Features
- **On-Device Cranelift ARM64 Lazy JIT (`jit/`):** `iced-x86`-Decoder + Cranelift-`0.138`-ARM64-Backend mit automatischem Splitting für RE-Engine-Megafunktionen (`MAX_INSNS = 4096`), standardmäßig aktivierter ARM64-x86-TSO-Speicherordnung (`re2jit-v3`), W^X-4-MiB-Slabs, Win64-SEH, Cross-Frame-`setjmp`/`longjmp` und persistentem Disk-Cache (inkl. automatischer Bereinigung alter Cache-Versionen).
- **Direct3D 11 → Vulkan (`gfx/dxvk/`):** DXVK-Native `1.9.2b` mit Mobil-Fixes (`d3d11.floatControls = False` und `d3d11.relaxedBarriers = True` auf Qualcomm-Treibern, Mega-Compute-Shader-Guard gegen Qualcomm-Adreno-Compiler-Hangs, Fence-basiertes `DxvkGpuEvent`, opakes Present-Alpha, `IDXGIFactory1`-Cache, `libadrenotools` mit Auto-Turnip für Adreno 6xx, System-Vulkan für Adreno 7xx/8xx & Mali sowie Import eigener `.zip`/`.so`-Vulkan-Treiber).
- **Audio & Steuerung:** WASAPI 48 kHz Stereo-Float → SDL3 AAudio mit adaptiver Queue-Größe und Fallback, natives XInput-Gamepad (blendet Touch automatisch aus) sowie RE2-Touch-Overlay inkl. D-Pad-Schnellwaffen-Slots und Kamera-Drag.
- **Speicher, Spielstände & Lifecycle:** Automatische SD-Karten-Erkennung (`getExternalFilesDirs`) für das ~23,5 GB große `re_chunk_000.pak`, Ordner- & ZIP64-Import im zweisprachigen Launcher (EN/DE), isolierter `:game`-Prozess für saubere Neustarts ohne Force-Stop, asynchrone Offline-Spielstände (`ISteamRemoteStorage014`) unter `Android/media/ch.plum.re2recomp/saves/` und 1-Tap-Diagnose-Log-Kopie.

## Benötigte PC-Dateien
Wähle in Steam den Beta-Branch **`dx11_non-rt`** (DirectX 11 ohne Raytracing) und importiere den PC-Ordner mit mindestens:
- `re2.exe` (~150,7 MB, DX11-Non-RT-Build)
- `re_chunk_000.pak` (~23,0 GB) + ggf. `patch_*.pak` & `re2_config_default.ini`

## Clean-Room-APK selbst bauen
```sh
./build.sh --lazy
```
Erzeugt eine 16-KiB-ausgerichtete, v2+v3-signierte Clean-Room-ARM64-APK unter `out/ResidentEvil2-Android-Lazy-0.2.1.apk` inkl. `out/SHA256SUMS.txt`.
