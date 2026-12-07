<p align="center">
  <img src="docs/icon_512.png" width="128" alt="Resident Evil 2 Android Icon" />
</p>

# Resident Evil 2 — Android ARM64 (Clean-Room Lazy JIT)

**[English (README.md)](README.md)**

Eine Clean-Room-On-Device-Rekompilierung (x86-64 → ARM64) von **Resident Evil 2 / Biohazard RE:2** (PC-Steam-Branch **DirectX 11 Non-RT**, AppID `883710`) für Android — ohne Wine, ohne Box64, ohne x86-Emulator und mit **null urheberrechtlich geschützten Spieldateien** im Repository oder in der APK.

> **Rechtlicher Hinweis:** Es wird deine eigene, legal erworbene PC-Version von *Resident Evil 2 / Biohazard RE:2* (Steam-Beta-Branch `dx11_non-rt`) benötigt. Die APK enthält ausschließlich Open-Source-Runtime-/JIT-Code und kompiliert Funktionen direkt auf dem Gerät aus deiner eigenen `re2.exe` in einen lokalen Cache.

## Host-verifizierte Screenshots (Linux x86-64 · Cranelift Lazy JIT · DXVK-Native D3D11)

| RE-Engine-Start | 3D-Regen-Charakterauswahl (Leon S. Kennedy) |
|---|---|
| ![RE Engine Logo](docs/images/host-re-engine-logo.jpg) | ![Leon 3D-Regen-Menü](docs/images/host-leon-menu-3d.jpg) |

| Ersteinrichtung (XInput) | Schwierigkeitsgrad |
|---|---|
| ![Initial Settings](docs/images/host-initial-settings.jpg) | ![Difficulty Select](docs/images/host-difficulty-select.jpg) |

> **Verifizierungsstatus:** Auf dem Linux-x86-64-Host verifiziert bis Boot-Logos, Setup-Assistent, Echtzeit-3D-Charakterauswahl, Schwierigkeitsauswahl und 3D-Level-Load (`55.000+` JIT-Funktionen, `61` Compute-Shader, Live-WASAPI-Audio). Details zur Trennung zwischen Host- und Android-Hardware-Verifizierung stehen in [port/RECOMP_STATUS.md](port/RECOMP_STATUS.md).

## Architektur & Features
- **On-Device Cranelift ARM64 Lazy JIT (`jit/`):** `iced-x86`-Decoder + Cranelift-`0.138`-ARM64-Backend mit automatischem Splitting für RE-Engine-Megafunktionen (`MAX_INSNS = 4096`), W^X-4-MiB-Slabs, Win64-SEH, Cross-Frame-`setjmp`/`longjmp` und persistentem Disk-Cache (`re2jit-v1`).
- **Direct3D 11 → Vulkan (`gfx/dxvk/`):** DXVK-Native `1.9.2b` mit Mobil-Fixes (`d3d11.floatControls = False` auf Qualcomm-Treibern, Fence-basiertes `DxvkGpuEvent`, opakes Present-Alpha, `IDXGIFactory1`-Cache, `libadrenotools` mit Auto-Turnip für Adreno 6xx, System-Vulkan für Adreno 7xx/8xx & Mali sowie Import eigener `.zip`/`.so`-Vulkan-Treiber).
- **Audio & Steuerung:** WASAPI 48 kHz Stereo-Float → SDL3 AAudio, natives XInput-Gamepad (blendet Touch automatisch aus) sowie RE2-Touch-Overlay inkl. D-Pad-Schnellwaffen-Slots.
- **Speicher & Spielstände:** Automatische SD-Karten-Erkennung (`getExternalFilesDirs`) für das ~23,5 GB große `re_chunk_000.pak`, Ordner- & ZIP64-Import im zweisprachigen Launcher (EN/DE), Offline-Spielstände unter `Android/media/ch.plum.re2recomp/saves/` und 1-Tap-Diagnose-Log-Kopie.

## Benötigte PC-Dateien
Wähle in Steam den Beta-Branch **`dx11_non-rt`** (DirectX 11 ohne Raytracing) und importiere den PC-Ordner mit mindestens:
- `re2.exe` (~150,7 MB, DX11-Non-RT-Build)
- `re_chunk_000.pak` (~23,0 GB) + ggf. `patch_*.pak` & `re2_config_default.ini`

## Clean-Room-APK selbst bauen
```sh
./build.sh --lazy
```
Erzeugt eine 16-KiB-ausgerichtete, v2+v3-signierte Clean-Room-ARM64-APK unter `out/ResidentEvil2-Android-Lazy-0.1.0.apk` inkl. `out/SHA256SUMS.txt`.
