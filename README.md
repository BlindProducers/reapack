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

- **BP Bass Enhancer**: splits the signal at a crossover between 20 and 200 Hz and adds two generators to the low band, one at the original pitch and one an octave below. Useful to add weight to a bass or kick that lacks low end.
- **BP Sub Chain**: a sub bass chain in one plugin, with a clipping drive, a 12 to 96 dB/oct low-pass, a harmonics generator, parallel noise and ring modulation layers, and a two-band limiter with a clipper. Useful to turn even a simple saw wave into a powerful sub.

### Dynamics

- **BP Band Clipper**: a clipper for one band or three, from hard to soft, with 2x to 8x oversampling and an output clipper for the sum of the bands. Useful to control peaks band by band before a limiter.
- **BP Carve**: a spectral resonance suppressor. With another track sent to channels 3-4, it also attenuates the frequencies that track occupies. Useful to make room for a vocal in a busy mix.
- **BP Compressor**: four compression modes (Clean, Punchy, Smooth and Glue), adjustable stereo link, mid/side processing, an external sidechain on channels 3-4, up to 10 ms of lookahead and a dry/wet mix.
- **BP De-Esser**: reduces the whole signal or only the sibilance band above a threshold. A third mode separates the sibilance from the rest of the voice and sets a level for each.
- **BP Ducker**: applies a volume curve on each trigger from a sidechain, from the track's own input or from MIDI notes, with a separate curve for the low band. It can learn both curves from the sidechain. Useful to duck a bass under a kick without setting up a compressor.
- **BP Gate**: a gate, expander and ducker with range, hysteresis, hold, automatic release, an external sidechain and up to 10 ms of lookahead.
- **BP Lift**: an upward compressor for one band or three. Useful to bring up quiet details, tails and room sound without raising the peaks.
- **BP Transient Shaper**: sets separate levels for the transient and the body of each hit, in one band or three.

### EQ

- **BP Air**: a level-dependent boost of a presence band around 5 kHz and a shelf from 12 kHz. Quiet signal gets the full boost, and loud peaks and sibilance get less. Useful to brighten a vocal without bringing up the S sounds.
- **BP Analog EQ**: two styles, Console and Tube, each with its own bands on stepped frequencies, and a saturating output stage controlled by Drive.
- **BP Dynamic EQ**: six bands (bell, shelf, cut, notch or tilt) on the stereo signal or on left, right, mid or side. Each band can be static or dynamic, and a dynamic band responds to the track or to an external sidechain on channels 3-4.

### Experimental

- **BP Reverse Reverb**: generates a reverse reverb before each item on its track, ending at the item's start. Its latency equals the length of the reverb, up to 5.3 s at 48 kHz. Useful to lead into a vocal phrase or a drop.

### Filter

- **BP Smear**: a frequency-dependent delay. Classic mode is a chain of allpass filters with no latency. Spectral mode is FFT-based and sets a delay for each octave band, with scatter, stereo spread and feedback.

### OneKnobPlugins/Washout

- **BP Dotted Telephone Flutter**: a single control, Wash, fades in a tempo-synced dotted-eighth delay and a reverb, narrows the signal to a band from 420 Hz to 2.5 kHz, deepens a tremolo and, from 72 %, sweeps a flanger. The output stays close to the level of the dry signal. Useful for transitions: automate Wash at the end of a section.

### Pitch

- **BP Band Shift**: a frequency shifter, which shifts by a number of hertz rather than by an interval, for the mid band, the mid and high bands or the whole signal. MIDI notes can set the amount of shift.
- **BP Live Tune**: real-time pitch correction for monophonic sources, to a key and scale or to held MIDI notes, with formant preservation and vibrato controls.
- **BP Remap**: pitch mapping for polyphonic audio. It moves each note to a key and scale, to held MIDI notes or to a chosen pitch class, and can mute pitch classes. Useful to move a sample or a loop into the key of your song.

### Space

- **BP Alloy**: a 16-line room reverb with early reflections, combined with eight resonators tuned to a key and chord, to a frequency in hertz or to incoming MIDI notes.
- **BP Glacier**: an algorithmic reverb with modulation, freeze and a granular section that plays grains from the reverb tail or from the input.

### Stereo

- **BP Haas Widener**: adds delayed copies of the signal to the side channel only, with a separate delay of 0.1 to 40 ms for left and right, so the mono sum is identical to the input. Useful to widen a mono synth or a backing vocal.

### Time

- **BP Tape Stop**: changes playback speed and pitch together through one parameter, Playrate, from 100 % down to 0 %. Automating Playrate draws the stop or start curve. Useful to end a section or to lead into a drop.

### Vocal

- **BP Vocal Strip**: a channel strip whose modules run in a fixed order: high-pass, gate, pitch correction, compressor, de-esser, EQ, saturation, presence and air, doubler, parallel compressor, multiband compressor, delay, reverb, output gain, resonance cut and limiter. Useful to get a vocal mix done in a few seconds.

## Scripts

Scripts are added to REAPER's Actions list.

- **BP Beat Arranger**: builds a song arrangement from a loop. You define the sections and which tracks play in each, and it copies the loop's items into place and creates a region for each section. It is operated from the keyboard and reports through OSARA.
