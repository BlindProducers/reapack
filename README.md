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

Two plugins for the low end. BP Bass Enhancer splits off the low band and adds two generators to it, one at the original pitch and one an octave below. BP Sub Chain is a complete sub bass chain: drive, a steep low-pass, harmonics, noise and ring mod layers, and a two-band limiter.

### Dynamics

Eight plugins for level control. BP Compressor and BP Gate cover the basics: a compressor with four characters, and a transparent gate, expander and ducker, both with external sidechain. BP De-Esser and BP Carve tame sibilance and resonances, and Carve can also make room for another track by dipping the frequencies that track is using. BP Ducker ducks a track on every hit of a sidechain, of the track itself or of MIDI notes. BP Lift raises the quiet parts, BP Transient Shaper sets the level of each hit's transient and body, and BP Band Clipper clips the peaks, each in three bands or one.

### EQ

Three equalizers. BP Analog EQ has the sound of analog hardware, in a console or a tube style, with an output stage that adds harmonics. BP Dynamic EQ has six bands that can also follow the level of the track or of a sidechain. BP Air adds presence and air, and holds the boost back on loud peaks and S sounds so the top end doesn't get harsh.

### Experimental

BP Reverse Reverb plays a reverse reverb swell before every item on its track, rising into the item's first sound in sync with the project.

### Filter

BP Smear delays each frequency by its own amount, so a click comes out as a chirp. It makes laser-like smears, sweeps, rising or falling echoes and scattered textures.

### OneKnobPlugins/Washout

One-knob effects that wash a sound out, for example into a transition. BP Dotted Telephone Flutter fades in a dotted-eighth delay and a reverb as the knob goes up, narrows the sound to a telephone band, and adds a tremolo and a flanger.

### Pitch

Three plugins that change pitch. BP Live Tune corrects vocals and monophonic instruments in real time, to a key and scale or to MIDI notes. BP Remap works on polyphonic audio, moving every note to a key and scale, to MIDI notes or to pitches you choose. BP Band Shift is a frequency shifter that moves a band, or the whole signal, up or down by a number of hertz, which MIDI notes can set.

### Space

Two reverbs. BP Glacier is lush and modulated, from a tight room to endless soundscapes, with Freeze to hold the tail and a granular section. BP Alloy puts sounds in a room and adds a second, metallic reverb that rings at the notes of a key and chord, or follows MIDI notes.

### Stereo

BP Haas Widener widens a sound with a short delay on each side, added to the side signal only, so the sound doesn't change in mono.

### Time

BP Tape Stop slows a track down like a stopping tape or turntable. You automate its Playrate, and the envelope is the stop curve.

### Vocal

BP Vocal Strip is a vocal chain in one plugin: high-pass, gate, pitch correction, compressors, de-esser, EQ, saturation, doubler, delay, reverb and limiter. Each module has its own on/off switch.

## Scripts

Scripts are added to REAPER's Actions list. BP Beat Arranger turns a loop into a full song: you lay out the sections and choose which tracks play in each one. It works entirely from the keyboard and speaks through OSARA.
