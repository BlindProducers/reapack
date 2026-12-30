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

- **BP Bass Enhancer**: a bass enhancer with a fundamental generator and an octave-down subharmonic generator, each with its own amount, brightness and distortion. The generators are fed from the low band below an adjustable crossover (20 to 200 Hz, 12 to 120 dB/oct, minimum or linear phase). You also get separate levels for the dry signal, the dry lows and the generators, a low cut on the generators and a Solo lows switch. Useful to add weight to a bass or kick that lacks low end.
- **BP Gun Rack** shapes tearout bass hits with layered distortion, three-band compression and a metallic tail. When a synth mixes the sub and the rest of the bass into one output, choose Process then restore to drive the effects with the full signal and bring back the clean lows below 90 Hz. Includes nine presets.
- **BP Sub Chain**: a complete sub bass processing chain: drive, a resonant low-pass filter (12 to 96 dB/oct), a harmonic generator with its own bell EQ, stereo harmonics that stay mono below a frequency you set, noise and ring modulation layers, and a two-band limiter with a clipper on the low band. The input is summed to mono, the limiters have 5 ms of lookahead, and the distortion can run at 2x or 4x oversampling. Useful to turn even a simple saw wave into a powerful sub.

### Dynamics

- **BP Band Clipper**: a multiband or single-band clipper. In multiband mode the low, mid and high bands each have their own gain and a Softness control that goes from hard clipping to soft clipping, with adjustable crossovers. Includes a ceiling, an output clipper, delta monitoring per band and 2x, 4x or 8x oversampling. Useful to control peaks per band ahead of a limiter.
- **BP Carve**: a dynamic resonance suppressor with a sidechain input. It attenuates resonant peaks across the spectrum, and with another track on channels 3-4 it also ducks the frequencies that track occupies. Controls include depth, sharpness, threshold, attack, release and the frequency range to work on. It processes in stereo, left/right or mid/side, and has a dry/wet mix and delta monitoring. Useful to make room for a vocal in a busy mix.
- **BP Compressor**: a compressor with four characters (Clean, Punchy, Smooth and Glue), threshold, ratio, knee, attack, release, auto makeup gain, up to 10 ms of lookahead and a dry/wet mix for parallel compression. Stereo, mid, side or mid/side operation with adjustable stereo link, and an external sidechain with a low cut filter and sidechain listen.
- **BP De-Esser**: a de-esser with wideband and split-band modes, relative or absolute detection and up to 10 ms of lookahead. A third mode, Separate, splits the sibilance from the rest of the voice and gives each its own level, with no threshold to set. In that mode the sibilance gets its own compressor and tone control, and a high shelf can brighten the rest of the voice. You can listen to the detection band, to what is removed, or solo each part.
- **BP Ducker**: a volume shaper and sidechain ducker, triggered by an external sidechain, by the track's own input or by MIDI notes. The ducking curve is drawn with points or learned from the sidechain signal, the low band has a curve of its own, and the curve length can sync to tempo. The detector has low cut and high cut filters, Follow ring-modulates the track with the sidechain, and an inverse mode outputs only what the ducking removes. Useful to duck a bass under a kick without setting up a compressor.
- **BP Gate**: a noise gate, expander and ducker with threshold, range, hysteresis, ratio, attack, hold, release and auto release. Up to 10 ms of lookahead, and an external sidechain with low cut and high cut filters and sidechain listen.
- **BP Lift**: a multiband or single-band upward compressor with two controls, Amount and Time. Useful to bring up low-level detail, reverb tails and room sound without raising the peaks.
- **BP Transient Shaper**: a multiband or single-band transient shaper with transient and body gain per band, adjustable attack time and crossovers, auto gain, delta monitoring and a dry/wet mix.

### EQ

- **BP Air**: a dynamic high-frequency enhancer with a presence band around 5 kHz and an air shelf from 12 kHz. The boost adapts to the signal level, and a sibilance protection control limits it on S sounds. Presence and Air can be linked, and Listen plays only what the plugin adds. Stereo, mid or side operation, with no latency. Useful to brighten a vocal without bringing up the sibilance.
- **BP Analog EQ**: an analog-style equalizer with two models and stepped frequencies. Console has a high-pass filter, a low shelf, a mid band and a high shelf. Tube has a low boost and cut, a high boost with adjustable width, a high cut and three mid bands. An oversampled saturation stage is controlled by Drive: Console adds mostly 3rd harmonics, Tube mostly 2nd.
- **BP Dynamic EQ**: a six-band dynamic equalizer. Each band offers several filter types, such as bell, low/high shelf, low/high cut, notch or tilt. You get gain, Q and slope for every band, with cuts up to 96 dB/oct or brickwall, plus dynamic controls such as threshold, ratio, range, attack and release. Bands can work in stereo, left/right or mid/side, and can be triggered from an external sidechain. There is also up to 10 ms of lookahead so dynamic bands catch fast peaks, a Listen switch to hear what a band is picking up, and an output gain.

### Experimental

- **BP Reverse Reverb**: a reverse reverb that plays a swell before each item on its track, ending at the item's start. The swell length is synced to tempo or set in milliseconds, with optional pre-echoes, tempo-synced tremolo and filter sweep. The reverb has decay, damping, low cut and width controls and a dry/wet mix. Latency equals the swell length, up to 5.3 s at 48 kHz. Useful to lead into a vocal phrase or a drop.

### Filter

- **BP Smear**: a dispersion effect, which delays each frequency by a different amount. Classic mode is a zero-latency allpass filter chain with adjustable stages, frequency and Q. Spectral mode is FFT-based, with a delay per octave band, scatter, stereo spread, note tuning with harmonics, and feedback with frequency shift. The delay time can sync to tempo, and there is a dry/wet mix.
- **BP Spectral Gate** gates, expands or ducks individual frequencies using the input or a sidechain on channels 3/4. Ripple moves the threshold in waves across the spectrum. Mist lets frequencies ring, and Droplets turns them into short tones that bend in pitch. Includes ten presets.

### OneKnobPlugins/Washout

- **BP Dotted Telephone Flutter**: a one-knob washout effect. The Wash control brings in a tempo-synced dotted-eighth delay, a reverb, a band-pass filter that narrows to 420 Hz to 2.5 kHz, a tremolo and, above 72 %, a flanger, with level compensation. Useful for transitions: automate Wash at the end of a section.

### Pitch

- **BP Band Shift**: a multiband frequency shifter. It shifts the mid band, the mid and high bands or the full signal by a fixed number of hertz, with Linkwitz-Riley crossovers, input and output filters, a dry/wet mix and an opposite shift on the right channel for stereo width. MIDI notes can control the shift, with glide and pitch bend. The shifter runs at 2x oversampling.
- **BP Harmony** adds up to eight voices to a single vocal. Choose a key and scale for automatic harmony or play chords via MIDI. MIDI over automatic returns to automatic harmony when you release all keys and the sustain pedal. Each voice has its own level, pan, pitch, formant, vibrato, filter and delay.
- **BP Live Tune**: real-time pitch correction for vocals and monophonic instruments. It corrects to a key and scale or to MIDI notes, with correction time, per-note settings, formant preservation, formant shift and vibrato controls. Held keys follows the most recently pressed MIDI key and returns to the previous one on release. Transpose and reference pitch are adjustable. Latency is 6 to 25 ms at 48 kHz, depending on the pitch range you choose.
- **BP Remap**: polyphonic pitch correction and remapping. It snaps the notes in polyphonic audio to a key and scale or to MIDI notes, or maps each pitch class to another. MIDI notes can also gate the audio. Other controls include transpose, expression, portamento and tone balance, and you can limit the processing to a note range or to the mid band. Useful to move a sample or a loop into the key of your song.

### Space

- **BP Alloy**: a 16-line room reverb with early reflections, combined with a bank of eight tuned resonators. The resonators are tuned to a key and chord, to a free pitch in hertz or to incoming MIDI notes, with their own decay, damping and inharmonicity. Strike sets how hard hits excite them, and Metal into room sends them into the reverb. Low cut and high cut filters and ducking on the wet signal, and pre-delay in milliseconds or note values.
- **BP Glacier**: an algorithmic reverb with size, decay, pre-delay, diffusion, modulation, damping, width and freeze, and low cut and high cut filters. A granular section plays grains from the reverb tail or the input, with grain size, density, pitch, reverse, stereo spread and feedback into the reverb.
- **BP Throws** sends individual words or phrases to four slots. Choose Telephone, Wide, Ping Pong or Slap Delay, or Glacier Reverb with a de-esser on its input. Automate each send independently and let the echoes and reverb ring out.

### Stereo

- **BP Haas Widener**: a mono-compatible Haas stereo widener. Independent left and right delays (0.1 to 40 ms) are added to the side signal only, so the mono sum equals the input. Width control, and low cut and high cut filters on the widening. Useful to widen a mono synth or a backing vocal.
- **BP Imager**: a multiband stereo imager with up to four bands, each with its own width and stereoize amount, and minimum or linear phase crossovers. Stereoize widens mono material with an all-pass filter chain instead of a delay, so it adds no echo or comb filtering. Only the side signal changes, so the mono sum always equals the input's. Correlation readouts for the whole output and each band, and the lowest correlation since playback started, can be read by a screen reader. Listen plays the mono sum or the side alone, and Solo band plays one band. Useful to widen a mix, keep the low end mono or give a mono sound some width.
- **BP Widendat** widens mono or stereo audio with a single short delay. The delayed copy cancels in mono. Filter the added signal with Low cut and High cut, or hear it on its own with Listen set to Added side.

### Time

- **BP Halftime**: a tempo-synced half-speed effect. It plays a track at half speed or slower (1.5x to 8x, with the pitch falling with the speed) and restarts on the beat grid every 1/32 note to 16 bars, with triplet and dotted lengths, so it stays in time with the song. Reverse playback, crossfade smoothing with Sustain and Percussive modes, a band split that slows only one frequency range, Power with fade in and fade out from instant to 16 bars, and a dry/wet mix. Useful for half-time drops and octave-down layers.
- **BP Tape Stop**: a tape stop and tape start effect driven by one automatable parameter, Playrate (100 % to 0 %), with sinc interpolation and an optional resync to the track at 100 %. Useful to end a section or to lead into a drop.

### Vocal

- **BP Vocal Strip**: a vocal channel strip with these modules in series: high-pass filter, gate, pitch correction, compressor, de-esser, EQ, saturation, presence and air, doubler, parallel compressor, multiband compressor, delay, reverb, output gain, resonance cut and limiter. Each module has an on/off switch. The compressors learn makeup gain and multiband thresholds from the first 10 seconds of active audio.

### Vocoders

- **BP Vocoder** shapes a carrier with the sound of a voice or instrument across 4 to 40 bands. Use noise, the input itself, a pitch-tracking oscillator or an external carrier on channels 3/4. Each band has its own level control.

## Scripts

Scripts are added to REAPER's Actions list.

- **BP Beat Arranger**: an arrangement tool that turns a loop into a full song structure. You define the sections and which tracks play in each, and the script copies the loop's items into place and creates a region for each section. Fully keyboard-operated, with speech output through OSARA.
