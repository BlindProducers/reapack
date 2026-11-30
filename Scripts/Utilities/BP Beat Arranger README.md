# BP Beat Arranger

A REAPER script that turns a loop into a full song. You lay out the sections (Verse, Chorus, Drop and so on), choose which tracks play in each one, where they come in or stop, and whether they play reversed or transposed. It then copies the loop's items into those sections and creates a region for each. It speaks through OSARA and works entirely from the keyboard.

## Use

1. Make a time selection around your loop, or select its items.
2. Run `Script: BP Beat Arranger.lua` from the Actions list.
3. In the Sections list, press Return to add an Intro as long as the loop. Return again duplicates the selected section. Set its type with a letter and its length with Plus and Minus.
4. Choose the tracks for each section.
5. Press F3 to hear the selected section.
6. Press Build arrangement. REAPER's Undo removes the whole build in one step.

The arrangement and track settings are saved in the project. When you close the window, the arrangement is also kept as your last arrangement, and a project without one starts from it.

## The window

Controls in Tab order:

- **Loop length**: the loop as detected, in bars. Change it if the detection is off.
- **Arrangement**: the Sections list, then Section type, Section length and Own track settings for the selected section. Section length counts bars and beats, so a section can be 1 beat or 2 bars 2 beats long.
- **Tracks in all Verses** (or the selected section's type): the tracks of the loop, then Starts at, Stops at, Reverse, Pitch and Keep full item length for the selected track.
- **Place arrangement**: After the loop, At the edit cursor, or Replace the loop.
- **Create regions**, **Build arrangement**, **Close**.

## Track settings

The Tracks list reads each track's status first: "off, Kick, 1 of 5", "on, Hi-hat, from bar 2 beat 1, 2 of 5".

Which tracks play, and how, belongs to the section type: a change to the Hi-hat in Verse 1 applies to every Verse. Check **Own track settings** to give one section its own settings, starting as a copy of its type's. Unchecking it discards them and the section follows its type again.

**Starts at** is where the track comes in, counted from the section start. Set the Hi-hat to start at bar 2 beat 1 and it stays silent for the first bar of the section.

**Stops at** is where the track drops out. It is kept as a distance from the section end, so it still works in sections of a different length. Moving it one beat back in an 8-bar Chorus reads "bar 8 beat 4, 1 beat before the end".

Positions are read as bar, beat and percent of the beat, counted from the section start: "bar 1 beat 3 50%".

**Reverse** plays the track's items backwards. Audio is reversed the way REAPER's Toggle take reverse does it, without adding undo points. In MIDI items the notes are mirrored; other MIDI events stay where they are.

**Pitch** transposes the track's items in semitones, up to 2 octaves each way. Audio keeps its length; in MIDI items the notes move.

**Keep full item length** copies the track's items whole instead of cutting them at the loop edges and the section end, so reverb tails and swells into the downbeat stay intact and ring into the next section. With Starts at or Stops at set, a whole item plays only if its part inside the loop begins between those two points. It is on by default for tracks whose name contains transition, riser, sweep, impact, whoosh, uplifter or downlifter.

A whole item that runs into the loop's last beat ends the section the way it ends the loop. With an 8-bar loop and a transition from bar 8 into bar 9, a 2-bar Intro gets it from bar 2 into bar 3. In a section that isn't a whole number of loops long, the last copy ends with the section. If the item's part inside the loop doesn't fit there, it keeps its place in the loop instead.

## Preview

F3, or Space in the Sections list, builds the selected section after the end of the project and plays it in a loop. The preview follows the section you select and every change you make. Press F3 or Space again, or stop REAPER, to end it. Its items are then removed, and the time selection, loop points, repeat and edit cursor are put back. The preview adds no undo points.

## Selecting and copying

In the Sections and Tracks lists, Shift with Up, Down, Home or End extends the selection, and Command A selects everything. Edits then apply to every selected section or track and say how many changed. The fields below each list follow its selection: Section type, Section length and Own track settings change the selected sections; Starts at, Stops at, Reverse, Pitch and Keep full item length change the selected tracks. Command A, C, X and V work in those fields as in their list.

Command C copies the selected sections, Command X cuts them, and Command V pastes them after the selected sections.

In the Tracks list, Command C copies the selected tracks' settings in the current section. With one track copied, Command V pastes its settings onto every selected track, for example the Hi-hat's start onto the Snare. With several copied, each goes back onto its own track, so you can copy a Verse's setup into the Chorus.

Copied sections and tracks last until you close the window.

## Keys

On Windows, use Control wherever these tables say Command.

Everywhere:

| Key | Action |
| --- | --- |
| Tab, Shift Tab | Next or previous control, wrapping around |
| F2 | Speak the song summary |
| F3 | Play or stop the preview of the selected section |
| F5 | Read the loop again from the time selection or selected items |
| Escape | Cancel typing, or close the window |

In fields, Return starts typing. Return, Tab or any other key applies what you typed; Escape cancels it.

Loop length and Section length:

| Key | Action |
| --- | --- |
| Up, Down (or Right, Left) | One bar more or less |
| Shift with those | One beat more or less, in Section length |
| Page Up, Page Down | 4 bars for Loop length, one loop length for Section length |
| Home, End | Minimum, maximum |
| Backspace, Delete | The detected loop length, or the loop length for a section |
| Digits and period | Type a length in bars, or as bars.beats in Section length: 2.2 is 2 bars 2 beats |

Starts at and Stops at:

| Key | Action |
| --- | --- |
| Up, Down (or Right, Left) | One beat later or earlier |
| Shift with those | One grid step: the project grid when it is finer than a beat, otherwise half a beat |
| Page Up, Page Down | One bar |
| Home, End | Earliest, latest |
| Backspace, Delete | Section start, or end of section |
| Digits and period | Type a position as bar, bar.beat or bar.beat.percent, for example 2.1 or 2.3.50 |

Pitch:

| Key | Action |
| --- | --- |
| Up, Down (or Right, Left) | One semitone up or down |
| Page Up, Page Down | One octave up or down |
| Home, End | Down 2 octaves, up 2 octaves |
| Backspace, Delete | 0 semitones |
| Digits | Type semitones, with Minus first to go down |

Combo boxes: Up and Down or Left and Right choose, Home and End jump to the first and last choice. Check boxes: Space or Return. Buttons: Space or Return. Build arrangement asks for a second press when items are already in the way.

Sections list:

| Key | Action |
| --- | --- |
| Up, Down, Home, End | Move between sections |
| Shift with Up, Down, Home, End | Extend the selection |
| Command Up, Command Down | Move the selected sections earlier or later |
| Command A | Select all sections |
| Command C, Command X | Copy or cut the selected sections |
| Command V | Paste after the selected sections |
| Left, Right | Change the section type |
| I, V, P, C, B, K, D, O | Intro, Verse, Pre-Chorus, Chorus, Bridge, Breakdown, Drop, Outro |
| Plus, Minus | One bar longer or shorter |
| Page Up, Page Down | One loop length longer or shorter |
| Digits and period, then Return | Type the section length as bars or bars.beats |
| Return, Insert | Duplicate the section, or add an Intro to an empty list |
| Delete, Backspace | Remove the section |
| Space | Play or stop the preview |

Tracks list:

| Key | Action |
| --- | --- |
| Up, Down, Home, End | Move between tracks |
| Shift with Up, Down, Home, End | Extend the selection |
| Command A | Select all tracks |
| Command C, Command V | Copy and paste the selected tracks' settings |
| Left, Right | Previous or next section |
| Space | Turn the track on or off |
| A, N | All tracks on, all tracks off |
| Return | Speak the sections the track plays in |
