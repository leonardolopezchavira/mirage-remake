# Mirage

Mirage Remake is a recreation of the **Ensoniq Mirage** sampler (1984) for macOS.
It operates on Apple Silicon and Intel computers.
The editor has the same layout as the front panel of the DMS-8 rack unit.
The package contains a standalone app, `Mirage.app`, and **Audio Unit, VST3 and CLAP** plug-ins.

> **Unofficial project.** This project has no connection with Ensoniq or with the companies that came after Ensoniq.

## Description

This project does not write the functions of the Mirage again.
It emulates the hardware of the Mirage and runs the **original boot ROM and operating system**:

| Part | Chip | Emulation |
|---|---|---|
| CPU | Motorola 6809E, 2 MHz | `src/emu/Cpu6809.*`, cycle-counted |
| Timers, keypad, display | MOS 6522 VIA | `src/emu/Via6522.*` |
| MIDI | Motorola 6850 ACIA | `src/emu/Acia6850.h`, paced at 31250 baud |
| Floppy | WD1772 + 3.5" drive | `src/emu/Wd1772.*`, Mirage disk format (80 × 5632 bytes) |
| Sound | Ensoniq ES5503 DOC, 32 oscillators, 128 KB sample RAM | `src/emu/Es5503.*` |
| Filters | 8 × Curtis CEM3328 4-pole low-pass | `src/emu/Cem3328.h` |

Thus, the code from Ensoniq controls all functions of the Mirage.
These functions include the parameters, the keypad, voice allocation, envelopes, the LFO, MIDI and the disks.
The operating system (OS) on the disk in the drive sets the functions of the instrument, as on the hardware.
You can use the stock OS 3.2, MASOS or SoundProcess.

### The filters

When power comes on, the boot ROM tunes each of the eight analog filters.
For each filter, the ROM does these steps:

1. It sends a signal through the DAC that causes the filter to oscillate.
2. It measures the period of the oscillation with the A/D converter.
3. It keeps an offset for that filter in memory.

Thus, the filter model oscillates when the resonance is at its maximum.
The pitch of the oscillation follows the cutoff DAC exponentially at **24 codes per octave**.
This value comes from measurements on the OS.
When filter tracking is 4 ("1 octave per octave"), the cutoff changes by 2 codes for each semitone.
Each filter has a small simulated component tolerance.
The tuning routine in the ROM corrects this tolerance, as on the hardware.

## Operation

The app boots from the built-in OS 3.2 disk (piano, voices and strings) in approximately 1 second.
In the emulated machine, this boot sequence is approximately 6 seconds long.
The emulator runs it faster than real time.

- **Play:** Use MIDI or the on-screen keyboard.
  OS 3.2 receives on all MIDI channels (omni mode) by default.
- **Disk drive:** Click ◀ or ▶ to move through the factory library (A1–C10), the system disks and your disk folder.
  Click **Open…** to put a disk image from a different folder in the drive.
  The app can open raw `.img` files (450 560 bytes) and HxC `.hfe` files (v1).
  The app cannot open `.edm` files.
  Use the `.img` file of the same disk.
- **Your disk folder:** `~/Library/Application Support/Mirage/Disks`.
  The ◀ ▶ list shows the `.img` and `.hfe` files in this folder.
  The app or plug-in reads the folder when it starts.
  To load a sound, use the keys of the Mirage:
  1. Push **LOAD LOWER** (or **LOAD UPPER**).
  2. Push a digit from 1 to 3.
  3. Push **ENTER**.
- **Edit:** Push **PARAM**, push two digits, push **VALUE**, then push ▲ or ▼.
  If you hold ▲ or ▼, the value changes approximately 7 times each second.
  This is the maximum rate that the OS accepts.
  You can hold the key on the panel or the arrow key on the computer keyboard.
  This function is an addition: on the hardware, the value changes one time for each push.
  The Mirage manuals contain the parameter card.
- **Tuning:** Keep Master Tune (parameter 21) at its default value of 50.
  With this value, the factory library plays in tune to ±3 cents of A440.
  The emulated machine (CPU and sound chip) runs 13.5 cents slower than the nominal 8 MHz.
  At exactly 8 MHz, the factory disks play approximately 13.5 cents sharp.
  The machine records and plays your samples on the same clock.
  Thus, the clock speed does not change the pitch of your samples.
  As on the hardware, the OS plays a new sample approximately 3 cents above the recorded pitch.
  For example, an input of 440 Hz plays back at approximately 440.8 Hz.
- **FACTORY TUNING:** This switch is above the power switch.
  When the LED is off, the clock change is off and the machine runs at exactly 8 MHz, as on the hardware.
  Use this setting for third-party libraries that were tuned on a hardware Mirage.
  For example, Sound Cells plays approximately 20 cents flat when FACTORY TUNING is on.
  In the plug-ins, the host can automate this parameter.
  The app keeps the setting.
- **Computer keys in the editor:**

  | Key | Function |
  |---|---|
  | Digits | Digits |
  | Enter | ENTER |
  | Esc | CANCEL |
  | ↑ ↓ | ▲ ▼ |
  | P | PARAM |
  | V | VALUE |
  | U | LOAD UPPER |
  | L | LOAD LOWER |
  | R | Power off, then power on |

  Hold U and L together to load the two halves.
  On the hardware, you push the two LOAD keys together to do this.
- **POWER:** This function is an addition.
  Click the power switch to stop the Mirage and start it again.
  The Mirage then boots from the disk in the drive.
  On the hardware, this is the procedure to load a different operating system.
  When you put a disk in the drive, the OS that runs does not change.
  Use POWER after you put MASOS, the formatter disk or a different OS disk in the drive.
  The app and the plug-ins keep the name of this disk.
  They boot from it the next time that they start.
  A hardware Mirage does the same when you start it with the disk in the drive.
  To go back to the built-in OS 3.2, select `os32` with ◀ ▶ and click POWER again.
  If the disk is not at its location, the built-in OS 3.2 starts.
- **New disks:** Click **New** (adjacent to **Open…**).
  The app makes a blank formatted disk with OS 3.2 and puts it in the drive.
  The names are `My Disk 1.img`, `My Disk 2.img` and so on, in `~/Library/Application Support/Mirage/Disks`.
  To save a sound on the disk, use the commands of the Mirage:
  1. Push **PARAM 1 1** (lower sound) or **PARAM 1 2** (upper sound).
  2. Push a slot number from **1** to **3**.
  3. Push **ENTER**.

  Each disk holds three lower sounds and three upper sounds.
  Each disk also contains the OS, thus the Mirage can boot from it.
  The Ensoniq formatter disk (`fmt2`) made the blank template (`resources/disks/Template/Blank.img`) in the emulator.
- **Saving:** When the Mirage writes to a disk in your folder, the app changes that disk file.
  The app does not change the bundled disks or `.hfe` files.
  For these disks, the app saves a copy in your folder.
  The copy then shows in the list of the drive.
- **Fast disk:** This function is on by default.
  When the drive operates, the machine runs 8 times faster.
  Thus, a disk loads in approximately 1 second, not 10 seconds.
  Set this function to off to get the loading times of the hardware.

### Install (macOS)

1. Download the DMG file from the
   [latest release](https://github.com/leonardolopezchavira/mirage-remake/releases/latest).
   The [mac-latest release](https://github.com/leonardolopezchavira/mirage-remake/releases/tag/mac-latest)
   contains a ZIP file with the build of the most recent change.
2. Open the DMG file.
3. Drag `Mirage.app` onto the `Applications` link.
4. Copy the plug-ins from the `Plug-Ins` folder to the `Components`, `VST3` and `CLAP` folders in `~/Library/Audio/Plug-Ins/`.
5. Remove the quarantine flag one time with this command:

```sh
xattr -dr com.apple.quarantine /Applications/Mirage.app ~/Library/Audio/Plug-Ins/Components/Mirage.component \
  ~/Library/Audio/Plug-Ins/VST3/Mirage.vst3 ~/Library/Audio/Plug-Ins/CLAP/Mirage.clap
```

### Sampling

1. **Select the input** (standalone app):
   1. Select **Mirage → Settings… (⌘,)**.
   2. Select the audio device in *Sampling input*.
      You can select any audio device, for example an audio interface.
   3. Select one input or a pair of inputs in *Input channel*.
      The app mixes a pair of inputs to mono.

   macOS asks for permission to use the microphone one time.
   In a DAW, the plug-in samples the signal that the host sends to its audio input.
   The **INPUT** meter on the panel shows the input signal.
2. **Set the input level:** Set parameter 75 to on for line level.
   Set parameter 75 to off for a microphone with the Mirage compressor.
   Parameter 74 is the input filter.
   Parameter 76 is the threshold.
   Parameter 73 is the sampling rate.
3. Push **SAMPLE LOWER** (or **SAMPLE UPPER**).
   "SL" flashes, then the display shows the level meter of the Mirage.
4. Adjust the level of the source until the top bar flickers a small quantity only.
5. Push **ENTER**, then play the sound.
   Recording starts when the signal goes above the threshold.
   Recording continues for approximately 2 seconds.
   At the end, the display shows "SF".
6. Play the sample on that half of the keyboard.
   The original pitch is on the E below middle C.

As on the hardware, the input signal goes through the filter of voice 7 (the input filter) to the 8-bit converter.
The VIA timer controls the rate of the converter.

### The built-in editor

Click **Editor** (adjacent to the disk drive).
The editor replaces the on-screen keyboard.
It shows all the parameters of the selected half on one page:

- The program (parameters 27–38)
- The two envelopes, with graphs (parameters 40–59)
- The selected wavesample, with its waveform (parameters 60–72)

To change a value, drag a bar.
To change a value by one step, use the scroll wheel.
To change a switch, click it.

To set the start and the end of the sample, drag the red **S** and **E** markers (upper half of the waveform).
Drag the white **L** markers (lower half) to move the loop.
The view shows a dim area around the sample.
This area gives the markers space to move.
When the end of the sample changes, the Mirage moves the loop to the new end, as on the front panel.

Use **Lower/Upper**, **Program 1–4** and **Wavesample 1–8** to select the item to edit and play.
These controls operate as the keys of the Mirage.

The **keymap** below the program shows which wavesample plays which keys in the selected program.
The keymap starts from the initial wavesample of the program (▸).
Click a band to select that wavesample.
Drag a white line to move the top key of the wavesample.

Click **Key map** (in the header of the editor) to show a full key map of all 16 wavesamples.
This view has the same layout as BoxedEar Visage.
There is one row for each wavesample (U8–U1, L8–L1).
Each row is full from the bottom C to the top key of the wavesample.
Click a row to select it.
Then click or drag in the row, or use ‹ ›, to set its top key.

The editor shows the values as the display of the Mirage shows them.
When you edit on the front panel, the editor shows the change immediately.
Click **Editor** again to show the keyboard again.

The editor operates with **OS 3.2** and with **MASOS_BE**.
It connects automatically to the OS that runs.
For OS 3.2, use the built-in disk `os32` or the factory disks A1–C9.
Disk C10 contains a different OS.
The editor cannot identify this OS at this time.

- **OS 3.2:** OS 3.2 keeps the sound of each half in memory in the same layout as the MASOS SysEx dump.
  Thus, the editor reads each value directly.
  The editor writes most changes directly into memory.
  OS 3.2 must calculate some values again: 27 (initial wavesample), 60–65 (sample and loop) and 72 (top key).
  For these values, and to select the half, program and wavesample, the editor pushes front-panel keys.
  Thus, the OS does its usual checks, as when you push the keys.
  Each of these changes takes approximately 1 second.
  During the change, the display shows the parameter.
- **MASOS_BE:** The editor uses the MIDI protocol from BoxedEar.
  Click **Open…**, select `MASOS_BE-v1.0.0.hfe`, then click **POWER**.
  MASOS v2 shows the values, but it ignores changes.

Load your sounds as usual.
The editor follows the loaded sounds.
As on the hardware, the edits change the sound in memory only.
To keep the edits, push **PARAM 1 1** or **PARAM 1 2**, push a slot number, then push **ENTER**.
The editor also operates in the plug-ins.

### Import an audio file

Click **Import…** in the header of the editor to sample a WAV or AIFF file.
The file goes into the half that you select with **Lower / Upper**.
The file can have any sample rate, mono or stereo, and 8–32-bit or float data.

The app does not copy the data digitally.
The app plays the file into the sampling input of the Mirage and pushes **SAMPLE** and **ENTER** for you.
Thus, the signal goes through these items:

- The input filter (VCF 7, parameter 74)
- The 8-bit converter
- The sampling routine of the OS

The current settings apply: 73 (sampling time), 75 (line/mic), 76 (threshold) and 77 (multisample).
The result is the same as for a sound at the input jack.
Recording starts where the signal of the file goes above the threshold.
The recording has the length of a usual sample (approximately 2 seconds at the default rate).
The app plays the file at a fixed level (peak −7 dB).
Then play, loop and save the sample as usual: push **PARAM 1 1** or **PARAM 1 2**, a slot number, then **ENTER**.

The import operates only when **OS 3.2** runs.
The emulated Mirage cannot sample under MASOS at this time.
MASOS shows a message and records nothing.
Thus, the app does not start the import under MASOS.

### Editors (BoxedEar Visage) and MIDI out

The standalone app makes a virtual MIDI port with the name **Mirage Remake**.
The port is a source and a destination.
It operates as the two MIDI sockets of the emulated Mirage:

- The source sends all the data that the OS sends through its MIDI OUT.
  This data includes SysEx dumps, parameter changes, program and wavesample status, and MIDI echo.
- The destination sends data to the MIDI IN of the Mirage.
  The keyboards that you select in Settings also send data to the MIDI IN.

All editors, librarians and DAWs on the Mac can use this port.

To use [BoxedEar Visage](https://boxedear.com/software/visage.html), do these steps:

1. Download Visage and the MASOS_BE disk from BoxedEar.
   BoxedEar owns these items, and this project does not contain them.
2. In Mirage, click **Open…** and select `MASOS_BE-v1.0.0.hfe`.
3. Click **POWER** (or push R).
   The Mirage boots from the disk, as a hardware Mirage does when you start it with the disk in the drive.
4. Load your sounds from your sound disks as usual.
5. In Visage, select **Mirage Remake** for the MIDI input and for the MIDI output.

MASOS_BE sends its configuration and the two program dumps when it boots.
It also answers the requests in the MIDI specification from BoxedEar.
Stock OS 3.2 sends only notes and program changes.
The port is available only in the standalone app.
In a DAW, use the MIDI routing of the DAW.
The plug-ins have no MIDI output at this time.

## Known limits

- **Sampling under MASOS** (v2 or MASOS_BE) does not operate in the emulator at this time.
  After SAMPLE, MASOS waits for keys and does not read the input.
  Then it shows a message.
  OS 3.2 can sample.
- **The DSK-8 keyboard controller** (R6500/11) has no emulation.
  Play from MIDI, as with the DMS-8 rack.
- **Plug-in state** keeps only the path of the disk in the drive.
  It does not keep the full state of the machine.
  If you edit a sound in a project and do not save it to disk, the sound goes back to the version on the disk.

## Build

Use these commands to build the project and do a check of the engine:

```sh
git clone --recursive https://github.com/leonardolopezchavira/mirage-remake
cmake -S mirage-remake -B build -DCMAKE_BUILD_TYPE=Release
cmake --build build
./build/mirage_engine_check     # boots, plays a chord, checks speed
```

To make a DMG disk image of a build, use `tools/make_dmg.sh build Mirage.dmg`.

`build/mirage_cli` runs the machine without a user interface.
Use it for tests, for example:

```sh
./build/mirage_cli resources/rom/mirage.bin disk resources/disks/OS/os32.img run 8 show \
    key PARAM key 3 key 8 key VALUE show midi 90,3c,64 wav note.wav 2 filters
```

## Release

The `release` workflow builds the DMG disk image and publishes the release on GitHub.
To make a release, do these steps:

1. Set the new version in `project(mirage VERSION x.y.z)` in `CMakeLists.txt`.
2. Write the release notes in `release-notes/vx.y.z.md`.
3. Push the two changes to `main`.

The workflow starts when a change to `release-notes/` goes on `main`.
You can also start it from the Actions tab.
If the release for the version is already on GitHub, the workflow does not change it.

## Credits

- Memory map, I/O layout and ES5503 data: MAME `enmirage.cpp` and `es5503.cpp`
  (R. Belmont, tim lindner; BSD-3-Clause).
- ROM disassembly: Tim Victor, Gordon JC Pearce, and
  [AlfaSoniQMirage](https://github.com/alfa95139/AlfaSoniQMirage) by Alessandro Fasan.
- Disk images and manuals: the [ZAPPPP/Mirage](https://github.com/ZAPPPP/Mirage) collection.
- Plug-in framework: [DPF](https://github.com/DISTRHO/DPF).
  The standalone settings window comes from [sq80-remake](https://github.com/leonardolopezchavira/sq80-remake).
