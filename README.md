# DARK WHISPER — FULL EDITION UPGRADE (Adaptive Android)

**Engine:** Godot 4.3+  
**Platform target:** Android landscape + desktop testing  
**Genre:** First-person survival horror / story  
**Rendering:** Mobile-compatible GL Compatibility renderer

## Project contents
- Procedurally generated abandoned-hospital corridor and horror atmosphere.
- First-person controller, touch look, virtual joystick and mobile action controls.
- Flashlight, sprint, stamina and health systems.
- Collectible story note, storage key, access card, medkit and battery pickup.
- Monster pursuit, proximity heartbeat and jumpscare stinger.
- Hiding interaction, exit condition, pause, win and game-over screens.
- Persistent save data for player position, health, stamina, collected objectives, inventory and item pickup state.
- Automatic save on pause-to-close/application pause and after collecting items.
- Adaptive graphics profile: AUTO, LOW, BALANCED and HIGH.
- Graphics profile and frame cap are selected for mobile/desktop; lighting shadows are adjusted by profile.

## Open and test
1. Extract this ZIP.
2. Install Godot 4.3 or newer on a PC.
3. Open Godot > Import > select `project.godot`.
4. Press Play Project.

Desktop controls: WASD move, right mouse drag look, Shift sprint, E interact, Escape pause.  
Android controls: left joystick move, drag right side look, SENTER flashlight, LARI sprint, AKSI interact, JEDA pause.

## Save data
Save and settings are stored in the device's Godot user data folder, not inside the project ZIP:
- `user://dark_whisper_save.cfg`
- `user://settings.cfg`

The save is local to the device. It is not cloud-synced.

## Android APK export
1. Install matching Godot export templates.
2. Configure Android SDK and JDK for your Godot version.
3. In Godot, open Project > Export and add an Android preset.
4. Set a unique package name and app icon.
5. Export APK for testing, or AAB for Play Store publishing.
6. Test on real devices and tune performance before release.

## Termux workflow
Termux can extract, edit and back up the source. Use Godot Editor on a PC or a configured remote build machine for reliable Android export.

```bash
pkg update && pkg upgrade -y
pkg install unzip nano zip -y
termux-setup-storage
mkdir -p ~/DARK-WHISPER
cp /sdcard/Download/DARK-WHISPER-FULL-EDITION-ADAPTIVE.zip ~/
unzip ~/DARK-WHISPER-FULL-EDITION-ADAPTIVE.zip -d ~/DARK-WHISPER
cd ~/DARK-WHISPER
```

## Important production status
This is an expanded playable prototype/source foundation, not a finished commercial-grade game or prebuilt APK. The environment and creature still use procedural placeholder geometry. Professional rigged monster animation, authored multi-chapter story content, advanced puzzles, voice acting, cloud accounts, remote content delivery, secure owner administration and production QA are not included. Do not advertise online auto-update until a secure update manifest, hosting, integrity verification and download flow have been implemented.

## Stage 1 — Story Foundation (December 2026)
- Added an interactive Indonesian prologue dialogue sequence before gameplay.
- Added the first player decision: trust the damaged radio or trust nobody.
- The selected path is stored in the local save data and changes the wording of the first patient-note discovery.
- Expanded Patient 17's note with the memory-erasure procedure and Dr. Voss clue.
- Updated the Chapter 01 completion hook with a story tease for the next chapter.

**Story scope in this stage:** the prologue and Chapter 01 story hooks are implemented as the first installment. Chapters 02 onward, cinematic cutscenes, recorded voice acting and fully branching endings are still planned work; they are not represented as completed.


## Stage 1.1 — Cinematic HD Loading Screen (December 2026)
- Added a custom 1600×900 abandoned-hospital background artwork for the opening screen.
- Replaced the plain dark title panel with a cinematic horror splash: layered dark overlays, red emergency accent, story tagline, controls footer and build label.
- Added an animated loading progress bar and a start button that becomes available after the intro sequence.
- The loading animation is a presentation sequence, not a real-time asset download or asynchronous resource loader; the scene initializes before the splash is shown.
- The image is bundled locally, so the screen works offline and does not require an internet connection.


## RYU DEVELOPER — unified Full Edition integration
- Added RYU DEVELOPER branding to the cinematic title screen and project credit label. A scalable logo asset is included at `art/branding/ryu-developer-logo.svg`.
- Added an in-game Journal panel. Patient note, storage key and access card discoveries are recorded and saved locally.
- Added `scripts/campaign_data.gd` as the canonical four-chapter story/evidence/ending data source for the unified campaign.
- Journal entries are persisted with the existing local save file.

## Honest implementation status
This archive is a unified Godot source project based on the supplied Stage 01.1 ZIP. Chapter 01 remains the only implemented 3D playable level in the supplied source. Chapter 02–04 currently have integrated campaign narrative/data definitions, not finished 3D levels, enemy encounters, puzzles or cinematic sequences. The three additional chapter maps and their gameplay still require implementation and testing. No APK is included. Godot 4.3+ and Android export templates are required to build an APK.

## Build APK otomatis lewat GitHub Actions
1. Buat repository GitHub baru, misalnya `dark-whisper-android`.
2. Upload seluruh isi folder project ini ke root repository (pastikan `project.godot`, `export_presets.cfg`, dan folder `.github` berada di root).
3. Buka tab **Actions**. Jika diminta, pilih **I understand my workflows, go ahead and enable them**.
4. Pilih workflow **DARK WHISPER Android APK**, lalu tekan **Run workflow**.
5. Tunggu sampai job hijau. Buka hasil run dan unduh artifact **DARK-WHISPER-Android-APK**.
6. Ekstrak ZIP artifact di HP, lalu instal APK. Jika Android meminta izin, aktifkan izin instal aplikasi dari sumber tersebut.

Workflow ini memakai Godot 4.3-stable, Android SDK API 35, Java 17, dan export preset Android ARM64. APK yang dihasilkan adalah build debug untuk pengujian, bukan APK release Play Store. Jika proses export gagal karena konfigurasi SDK atau preset berubah pada runner, periksa log job di tab Actions.
