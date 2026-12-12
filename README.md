# Blind Producers ReaPack repository

REAPER plugins and scripts from Blind Producers, installed and updated through [ReaPack](https://reapack.com).

## Install

1. In REAPER, choose Extensions > ReaPack > Import repositories.
2. Paste this URL and press OK:

   ```
   https://github.com/BlindProducers/reapack/raw/main/index.xml
   ```

3. Choose Extensions > ReaPack > Browse packages and install the plugins and scripts you want.

## Update

Choose Extensions > ReaPack > Synchronize packages. ReaPack updates every installed package to its latest version.

## Plugins

The effects are grouped by category, as in ReaPack's package browser. In REAPER's FX browser their names all start with "BP". Each package's full description, with its controls and latency, is in ReaPack under About this package.

### Bass

- **BP Bass Enhancer** adds two generators to the low band, one at the original pitch and one an octave below, each with its own distortion.
- **BP Sub Chain** is a sub bass chain in one plugin: drive, a steep low-pass, harmonics, a noise layer, a ring mod layer and a two-band limiter.

### Dynamics

- **BP Band Clipper** clips the low, mid and high bands separately, from hard to soft, with an output clipper for their sum.
- **BP Carve** cuts resonances as they happen, and makes room for another track by dipping the frequencies that track is using.
- **BP Compressor** has four characters (Clean, Punchy, Smooth and Glue), external sidechain, mid/side and a parallel mix.
- **BP De-Esser** is for vocals and dialogue. It turns down the whole signal or only the sibilance band, or splits the sibilance off and sets its level with no threshold.
- **BP Ducker** ducks a track on every hit of a sidechain, of the track itself or of MIDI notes, with a volume curve it can learn from the kick.
- **BP Gate** is a transparent gate, expander and ducker with lookahead, hysteresis and hold.
- **BP Lift** is an upward compressor in three bands or one: it raises the quiet parts and leaves the peaks where they are.
- **BP Transient Shaper** sets the level of each hit's transient and body, in three bands or one.

### EQ

- **BP Air** adds presence and air that follow the material, holding the boost back on loud peaks and S sounds.
- **BP Analog EQ** is a console-style or tube-style equalizer with an output stage that adds harmonics.
- **BP Dynamic EQ** is a six-band equalizer whose bands can follow the level of the track or of a sidechain.

### Experimental

- **BP Reverse Reverb** plays a reverse reverb swell into the start of every item on its track.

### Filter

- **BP Smear** delays each frequency by its own amount, so a click comes out as a chirp: laser-like smears, sweeps and scattered textures.

### OneKnobPlugins/Washout

- **BP Dotted Telephone Flutter** washes a sound out with one knob: a dotted-eighth delay, a reverb, a telephone band, a tremolo and a flanger.

### Pitch

- **BP Band Shift** is a frequency shifter for the mid band, the mid and high bands or the whole signal. MIDI notes can set the shift.
- **BP Live Tune** is real-time pitch correction for vocals and monophonic instruments, to a key and scale or to MIDI notes.
- **BP Remap** moves the notes in polyphonic audio to a key and scale, to MIDI notes or to pitches you choose.

### Space

- **BP Alloy** is a room reverb with a second, metallic reverb that rings in key.
- **BP Glacier** is a lush, modulated reverb from a tight room to endless soundscapes, with Freeze and a granular section.

### Stereo

- **BP Haas Widener** widens a sound with short delays added to the side signal only, so it doesn't change in mono.

### Time

- **BP Tape Stop** slows a track down like a stopping tape or turntable, following the automation of its Playrate.

### Vocal

- **BP Vocal Strip** is a vocal chain in one plugin: high-pass, gate, pitch correction, compressors, de-esser, EQ, saturation, doubler, delay, reverb and limiter.

## Scripts

Scripts are added to REAPER's Actions list.

- **BP Beat Arranger** turns a loop into a full song: you lay out the sections and choose which tracks play in each. It works entirely from the keyboard and speaks through OSARA.
