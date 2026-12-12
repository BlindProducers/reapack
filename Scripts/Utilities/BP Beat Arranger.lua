-- @description BP Beat Arranger
-- @author Blind Producers
-- @version 1.0
-- @changelog Initial release
-- @provides BP Beat Arranger README.md
-- @tags arrange arrangement song structure loop sections regions accessible osara
-- @about
--   An arrangement tool that turns a loop into a full song. You lay out the sections (Verse, Chorus, Drop and so on), choose which tracks play in each one, where they come in or stop, and whether they play reversed or transposed. The script then copies the loop's items into those sections and creates a region for each.
--   - Make a time selection around your loop, or select its items, then run the script.
--   - Track settings belong to the section type, so a change in one Verse applies to every Verse. A single section can have its own settings.
--   - F3 previews the selected section before you build. REAPER's Undo removes the whole build in one step.
--   - Fully keyboard-operated, with speech output through OSARA.
--   - The keys are listed in BP Beat Arranger README.md, installed beside the script.

local r = reaper
local TITLE = "BP Beat Arranger"
local EXT = "Accessible_BeatArranger"
local EPS = 0.0005
local MAX_BARS = 512

local function speak(msg)
  if r.osara_outputMessage then r.osara_outputMessage(msg) end
end

local function clamp(v, lo, hi) return math.max(lo, math.min(hi, v)) end

----------------------------------------------------------------------------
-- Key codes returned by gfx.getchar()
----------------------------------------------------------------------------
local K = {
  BACK = 8, TAB = 9, LF = 10, ENTER = 13, ESC = 27, SPACE = 32,
  UP = 30064, DOWN = 1685026670, LEFT = 1818584692, RIGHT = 1919379572,
  PGUP = 1885828464, PGDN = 1885824110, HOME = 1752132965, END = 6647396,
  INS = 6909555, DEL = 6579564, F2 = 26162, F3 = 26163, F5 = 26165,
}

----------------------------------------------------------------------------
-- Section types and defaults
----------------------------------------------------------------------------
local TYPES = { "Intro", "Verse", "Pre-Chorus", "Chorus", "Bridge", "Breakdown", "Drop", "Outro" }
local TYPE_INDEX = {}
for i, t in ipairs(TYPES) do TYPE_INDEX[t] = i end
local PLACES = { "After the loop", "At the edit cursor", "Replace the loop" }
local LETTER_TYPE = { i = "Intro", v = "Verse", p = "Pre-Chorus", c = "Chorus",
                      b = "Bridge", k = "Breakdown", d = "Drop", o = "Outro" }
local TYPE_COLOR = {
  Intro = { 90, 140, 200 }, Verse = { 80, 170, 100 }, ["Pre-Chorus"] = { 200, 180, 70 },
  Chorus = { 210, 80, 80 }, Bridge = { 150, 100, 200 }, Breakdown = { 80, 170, 180 },
  Drop = { 230, 120, 40 }, Outro = { 120, 120, 140 },
}

-- Which kinds of track play in each section by default (guessed from track names).
local ALL = { other = true, lead = true, kick = true, drums = true, bass = true }
local DEFAULT = {
  Intro        = { other = true, lead = true },
  Verse        = { other = true, kick = true, drums = true, bass = true }, -- lead out (kept if it is the only melody)
  ["Pre-Chorus"] = { other = true, lead = true, drums = true, bass = true }, -- kick out
  Chorus       = ALL,
  Bridge       = { other = true, lead = true, drums = true },             -- kick and bass out
  Breakdown    = { other = true, lead = true },
  Drop         = ALL,
  Outro        = { other = true, lead = true },
}

-- Tracks whose name contains one of these keep their items whole by default.
local TRANSITION_WORDS = { "transition", "riser", "sweep", "impact", "whoosh", "uplifter", "downlifter" }

local function nameHas(name, words)
  local n = name:lower()
  for _, w in ipairs(words) do if n:find(w, 1, true) then return true end end
  return false
end

local function classify(name)
  if nameHas(name, { "808", "bass", "sub" }) then return "bass" end
  if nameHas(name, { "kick" }) then return "kick" end
  if nameHas(name, { "drum", "snare", "clap", "hat", "hh", "perc", "rim", "cymbal", "crash",
                     "ride", "tom", "shaker", "snap", "break" }) then return "drums" end
  if nameHas(name, { "lead", "melody", "melo", "hook", "vox", "vocal", "chop", "arp", "pluck",
                     "bell", "flute", "sample" }) then return "lead" end
  return "other"
end

----------------------------------------------------------------------------
-- Settings saved for every project
----------------------------------------------------------------------------
local S = { loopBars = 8, placeIdx = 1, regions = true }
-- Keys left over from the song template of earlier versions
local OLD_KEYS = { "total", "firstIdx", "bridge", "secLen", "intro", "outro" }
for _, t in ipairs(TYPES) do OLD_KEYS[#OLD_KEYS + 1] = "len_" .. t end

local function loadSettings()
  S.placeIdx = clamp(tonumber(r.GetExtState(EXT, "placeIdx")) or S.placeIdx, 1, #PLACES)
  S.regions = r.GetExtState(EXT, "regions") ~= "0"
end

local function saveSettings()
  r.SetExtState(EXT, "placeIdx", tostring(S.placeIdx), true)
  r.SetExtState(EXT, "regions", S.regions and "1" or "0", true)
  for _, k in ipairs(OLD_KEYS) do r.DeleteExtState(EXT, k, true) end
end

----------------------------------------------------------------------------
-- Time helpers
----------------------------------------------------------------------------
local src = nil -- { start, m0, offset, bars (as detected), tracks }
local sig = { num = 4, beatQN = 1 } -- time signature at the loop, for bar and beat readouts

-- Section lengths and positions in the song are counted in beats of the loop's time signature.
local function mt(m) return r.TimeMap2_beatsToTime(0, 0, m) end
local function beatTime(m, x) return r.TimeMap2_beatsToTime(0, x % sig.num, m + x // sig.num) end
local function barsDur(n)
  local b = src and src.m0 or 0
  return mt(b + n) - mt(b)
end
local function beatsDur(x)
  local b = src and src.m0 or 0
  return beatTime(b, x) - mt(b)
end
local function srcLen() return barsDur(S.loopBars) end
local function loopBeats() return S.loopBars * sig.num end
local function maxBeats() return MAX_BARS * sig.num end
local function barQN() return sig.num * sig.beatQN end

local function readSig(t)
  local n, d = r.TimeMap_GetTimeSigAtTime(0, t)
  sig.num = math.floor(n + 0.5)
  sig.beatQN = 4 / d
end

-- The finer step for start and stop points: the project grid when it is finer than a beat.
local function fineQN()
  local _, div = r.GetSetProjectGrid(0, false)
  local g = (div or 0) * 4
  if g > 0.001 and g < sig.beatQN - 0.001 then return g end
  return sig.beatQN / 2
end

local function plural(n, word) return n .. " " .. word .. (n == 1 and "" or "s") end
local function numText(n) return plural(n, "bar") end

-- A length in beats: "4 bars", "1 beat", "2 bars 2 beats".
local function lenText(n)
  local bars, beats = n // sig.num, n % sig.num
  if beats == 0 then return plural(bars, "bar") end
  if bars == 0 then return plural(beats, "beat") end
  return plural(bars, "bar") .. " " .. plural(beats, "beat")
end

-- A length in beats as saved and typed: "4" for 4 bars, "2.2" for 2 bars 2 beats.
local function lenCode(n)
  local bars, beats = n // sig.num, n % sig.num
  return beats == 0 and tostring(bars) or (bars .. "." .. beats)
end
local function parseLen(str)
  local bars, beats = str:match("^(%d+)%.?(%d*)$")
  local n = bars and tonumber(bars) * sig.num + (tonumber(beats) or 0)
  if not n or n < 1 then return nil end
  return n
end

-- Seconds in words, to a tenth under 10 seconds: "0.5 seconds", "26 seconds", "1 minute 4 seconds".
local function timeWords(sec)
  sec = math.max(0, sec)
  if sec < 9.95 then
    local s = string.format("%.1f", sec):gsub("%.0$", "")
    return s .. (s == "1" and " second" or " seconds")
  end
  local t = math.floor(sec + 0.5)
  local m = t // 60
  local s = t - m * 60
  if m == 0 then return plural(s, "second") end
  if s == 0 then return plural(m, "minute") end
  return plural(m, "minute") .. " " .. plural(s, "second")
end

local function clock(sec)
  local t = math.floor(math.max(0, sec) + 0.5)
  return string.format("%d:%02d", t // 60, t % 60)
end

-- A position inside a section, in quarter notes from its start: "bar 2 beat 1", "bar 1 beat 3 50%".
local function posText(qn)
  local h = math.floor(qn / sig.beatQN * 100 + 0.5)
  local perBar = sig.num * 100
  local bar, rest = h // perBar, h % perBar
  local beat, pct = rest // 100, rest % 100
  local s = string.format("bar %d beat %d", bar + 1, beat + 1)
  if pct > 0 then s = s .. " " .. pct .. "%" end
  return s
end

-- A duration in quarter notes: "1 beat", "1 bar 1.5 beats".
local function durText(qn)
  local beats = qn / sig.beatQN
  local bars = math.floor(beats / sig.num + 0.0001)
  local rest = beats - bars * sig.num
  local parts = {}
  if bars > 0 then parts[1] = plural(bars, "bar") end
  if rest > 0.005 then
    local s = string.format("%.2f", rest):gsub("%.?0+$", "")
    parts[#parts + 1] = s .. (s == "1" and " beat" or " beats")
  end
  return table.concat(parts, " ")
end

-- "bar", "bar.beat" or "bar.beat.percent", as typed, to quarter notes from the section start.
local function parsePos(str)
  local b, bt, pc = str:match("^(%d+)%.?(%d*)%.?(%d*)$")
  b, bt, pc = tonumber(b), tonumber(bt) or 1, tonumber(pc) or 0
  if not b or b < 1 or bt < 1 then return nil end
  return ((b - 1) * sig.num + (bt - 1) + pc / 100) * sig.beatQN
end

local function pitchText(n)
  if n == 0 then return "0 semitones" end
  local dir = n > 0 and "up " or "down "
  if n % 12 == 0 then return dir .. plural(math.abs(n) // 12, "octave") end
  return dir .. plural(math.abs(n), "semitone")
end

----------------------------------------------------------------------------
-- Source loop and track settings
----------------------------------------------------------------------------
-- typeSet[guid][type] = { on, start, stop, rev, pitch }: whether the track plays in that section
-- type and where (start counted from the section start, stop back from its end, in quarter
-- notes), whether its items are reversed, and their pitch change in semitones.
local typeSet = {}
local fullLen = {} -- fullLen[guid] = true when the track's items are copied whole
local OFF = { on = false, start = 0, stop = 0, rev = false, pitch = 0 }
local changes = 0 -- counts every change, so the preview knows when to rebuild

local function copySet(s) return { on = s.on, start = s.start, stop = s.stop, rev = s.rev, pitch = s.pitch } end
local function assignSet(d, s) d.on, d.start, d.stop, d.rev, d.pitch = s.on, s.start, s.stop, s.rev, s.pitch end
local function encodeSet(s)
  return string.format("%d:%.10g:%.10g:%d:%d", s.on and 1 or 0, s.start, s.stop, s.rev and 1 or 0, s.pitch)
end
local function decodeSet(str)
  local f = {}
  for x in (str .. ":"):gmatch("([^:]*):") do f[#f + 1] = x end
  if f[1] ~= "0" and f[1] ~= "1" then return nil end
  return { on = f[1] == "1", start = tonumber(f[2]) or 0, stop = tonumber(f[3]) or 0,
           rev = f[4] == "1", pitch = math.floor(tonumber(f[5]) or 0) }
end

local function overlapsLoop(p, l, L0, L1) return p < L1 - EPS and p + l > L0 + EPS end

local function collectTracks()
  local list = {}
  if not src then return list end
  local L0, L1 = src.start, src.start + srcLen()
  for i = 0, r.CountTracks(0) - 1 do
    local tr = r.GetTrack(0, i)
    for j = 0, r.CountTrackMediaItems(tr) - 1 do
      local it = r.GetTrackMediaItem(tr, j)
      if overlapsLoop(r.GetMediaItemInfo_Value(it, "D_POSITION"), r.GetMediaItemInfo_Value(it, "D_LENGTH"), L0, L1) then
        local _, name = r.GetTrackName(tr)
        list[#list + 1] = { tr = tr, name = name, guid = r.GetTrackGUID(tr), class = classify(name) }
        break
      end
    end
  end
  return list
end

local function tracksList() return src and src.tracks or {} end

local function initTrackSettings()
  local tracks = tracksList()
  local hasOther = false
  for _, tk in ipairs(tracks) do
    if tk.class == "other" then hasOther = true end
    typeSet[tk.guid] = typeSet[tk.guid] or {}
    if fullLen[tk.guid] == nil then
      local _, v = r.GetProjExtState(0, EXT, tk.guid .. "|full")
      if v == "" then fullLen[tk.guid] = nameHas(tk.name, TRANSITION_WORDS) else fullLen[tk.guid] = v == "1" end
    end
  end
  for _, t in ipairs(TYPES) do
    local fresh, anyOn = 0, false
    for _, tk in ipairs(tracks) do
      local ts = typeSet[tk.guid]
      if not ts[t] then
        local _, saved = r.GetProjExtState(0, EXT, tk.guid .. "|" .. t)
        ts[t] = decodeSet(saved)
        if not ts[t] then
          local on = DEFAULT[t][tk.class] and true or false
          if t == "Verse" and tk.class == "lead" and not hasOther then on = true end
          ts[t] = { on = on, start = 0, stop = 0, rev = false, pitch = 0 }
          fresh = fresh + 1
        end
      end
      if ts[t].on then anyOn = true end
    end
    -- If the name guesses leave a section type empty, every track plays in it.
    if not anyOn and fresh > 0 and fresh == #tracks then
      for _, tk in ipairs(tracks) do typeSet[tk.guid][t].on = true end
    end
  end
end

local function detectSource()
  local L0, L1 = r.GetSet_LoopTimeRange(false, false, 0, 0, false)
  local how = "time selection"
  if L1 - L0 < 0.01 then
    local n = r.CountSelectedMediaItems(0)
    if n == 0 then
      src = nil
      readSig(0)
      return "No loop found."
    end
    L0, L1 = math.huge, -math.huge
    for i = 0, n - 1 do
      local it = r.GetSelectedMediaItem(0, i)
      local p = r.GetMediaItemInfo_Value(it, "D_POSITION")
      L0 = math.min(L0, p)
      L1 = math.max(L1, p + r.GetMediaItemInfo_Value(it, "D_LENGTH"))
    end
    how = "selected items"
  end
  local b0, m0, cml0 = r.TimeMap2_timeToBeats(0, L0)
  local b1, m1, cml1 = r.TimeMap2_timeToBeats(0, L1)
  local bars = (m1 - m0) + (b1 / cml1) - (b0 / cml0)
  bars = math.max(1, math.floor(bars + 0.5))
  if b0 > cml0 / 2 then m0 = m0 + 1 end -- selection starts just before a bar line
  src = { start = L0, m0 = m0, offset = L0 - mt(m0), bars = bars }
  S.loopBars = bars
  readSig(L0)
  src.tracks = collectTracks()
  initTrackSettings()
  changes = changes + 1
  if #src.tracks == 0 then
    return string.format("Loop from %s at bar %d, no items in it.", how, m0 + 1)
  end
  return string.format("Loop from %s at bar %d, %s.", how, m0 + 1, plural(#src.tracks, "track"))
end

----------------------------------------------------------------------------
-- Arrangement
----------------------------------------------------------------------------
-- arr[i] = { type = "Verse", beats = 64, own = nil or { [guid] = { on, start, stop, rev, pitch } } }
-- A section with "own" uses its own track settings instead of its type's.
-- The arrangement is saved in the project on every edit, and on closing as the last arrangement,
-- for projects without one.
local arr = {}
local arrSel, trackSel = 1, 1 -- the cursors of the Sections and Tracks lists
-- Selected sections are marked with sec.sel, selected tracks in trackPicked[guid]. With nothing
-- marked, the selection is the item at the cursor. Shift extends a selection from its anchor.
local secAnchor, trackAnchor = nil, nil
local trackPicked = {}

local function curSec() return arr[arrSel] end
local function curTrack() return tracksList()[trackSel] end

-- Indices of the selected sections, in order.
local function selectedSecs()
  local list = {}
  for i, s in ipairs(arr) do if s.sel then list[#list + 1] = i end end
  if #list == 0 and arr[arrSel] then list[1] = arrSel end
  return list
end

local function selectedTracks()
  local list = {}
  for _, tk in ipairs(tracksList()) do if trackPicked[tk.guid] then list[#list + 1] = tk end end
  if #list == 0 then list[1] = curTrack() end
  return list
end

-- Moves a cursor to i. With extend, everything from the anchor to i is selected, otherwise only i.
local function selectSecs(i, extend)
  secAnchor = extend and (secAnchor or arrSel) or nil
  arrSel = i
  for k, s in ipairs(arr) do
    s.sel = extend and k >= math.min(secAnchor, i) and k <= math.max(secAnchor, i) or nil
  end
end

local function selectTracks(i, extend)
  trackAnchor = extend and (trackAnchor or trackSel) or nil
  trackSel = i
  trackPicked = {}
  if extend then
    local tracks = tracksList()
    for k = math.min(trackAnchor, i), math.max(trackAnchor, i) do trackPicked[tracks[k].guid] = true end
  end
end

local function selectAllSecs()
  for _, s in ipairs(arr) do s.sel = true end
  secAnchor = nil
end

local function selectAllTracks()
  for _, tk in ipairs(tracksList()) do trackPicked[tk.guid] = true end
  trackAnchor = nil
end

local function arrangementString()
  local parts = {}
  for _, sec in ipairs(arr) do
    local s = sec.type .. "," .. lenCode(sec.beats)
    if sec.own then
      local e = {}
      for g, v in pairs(sec.own) do e[#e + 1] = g .. "=" .. encodeSet(v) end
      s = s .. ",+" .. table.concat(e, "/")
    end
    parts[#parts + 1] = s
  end
  return table.concat(parts, ";")
end

local function saveArrangement() r.SetProjExtState(0, EXT, "arrangement", arrangementString()) end
local function rememberArrangement() r.SetExtState(EXT, "lastArrangement", arrangementString(), true) end

local function parseArrangement(str)
  local list = {}
  for part in str:gmatch("[^;]+") do
    local t, len, rest = part:match("^([^,]+),([%d%.]+),?(.*)$")
    local beats = len and parseLen(len)
    if beats and TYPE_INDEX[t] then
      local sec = { type = t, beats = clamp(beats, 1, maxBeats()) }
      if rest:sub(1, 1) == "+" then
        sec.own = {}
        for e in rest:sub(2):gmatch("[^/]+") do
          local g, v = e:match("^(.-)=(.*)$")
          local st = g and decodeSet(v)
          if st then sec.own[g] = st end
        end
      end
      list[#list + 1] = sec
    end
  end
  return list
end

local function loadArrangement()
  local _, str = r.GetProjExtState(0, EXT, "arrangement")
  arr = parseArrangement(str)
  if #arr == 0 then arr = parseArrangement(r.GetExtState(EXT, "lastArrangement")) end
end

local function markEdited()
  saveArrangement()
  changes = changes + 1
end

local function setFor(sec, guid)
  if sec.own and sec.own[guid] then return sec.own[guid] end
  local ts = typeSet[guid]
  return ts and ts[sec.type] or OFF
end

-- The settings an edit of this track in this section changes.
local function editSet(sec, guid)
  if sec.own then
    sec.own[guid] = sec.own[guid] or copySet(setFor(sec, guid))
    return sec.own[guid]
  end
  return typeSet[guid][sec.type]
end

-- Saves the settings of the tracks in list for this section after an edit.
local function saveTracks(sec, list)
  if sec.own then markEdited() return end
  for _, tk in ipairs(list) do
    r.SetProjExtState(0, EXT, tk.guid .. "|" .. sec.type, encodeSet(typeSet[tk.guid][sec.type]))
  end
  changes = changes + 1
end

-- Calls fn(settings, track) for the tracks in list, in the selected section, and saves them.
-- Returns how many tracks it changed.
local function editTracks(list, fn)
  local sec = curSec()
  for _, tk in ipairs(list) do fn(editSet(sec, tk.guid), tk) end
  saveTracks(sec, list)
  return #list
end

local function setOwn(sec, on)
  if on then
    local own = {}
    for _, tk in ipairs(tracksList()) do own[tk.guid] = copySet(setFor(sec, tk.guid)) end
    sec.own = own
  else
    sec.own = nil
  end
end

local function copySection(s)
  local c = { type = s.type, beats = s.beats }
  if s.own then
    c.own = {}
    for g, v in pairs(s.own) do c.own[g] = copySet(v) end
  end
  return c
end

-- Inserts copies of the sections in list after position pos and selects them, with the cursor
-- on the last one.
local function insertSections(list, pos)
  for _, s in ipairs(arr) do s.sel = nil end
  for k, s in ipairs(list) do
    local c = copySection(s)
    c.sel = #list > 1 or nil
    table.insert(arr, pos + k, c)
  end
  secAnchor = #list > 1 and pos + 1 or nil
  arrSel = pos + #list
  markEdited()
end

-- Removes the sections at the indices in sel (in order). The cursor goes to the one after them.
local function deleteSections(sel)
  for k = #sel, 1, -1 do table.remove(arr, sel[k]) end
  for _, s in ipairs(arr) do s.sel = nil end
  secAnchor = nil
  arrSel = clamp(sel[1], 1, math.max(1, #arr))
  markEdited()
end

-- Moves the selected sections, which are always neighbours, one place earlier (dir -1) or later.
local function moveSections(dir)
  local sel = selectedSecs()
  local lo, hi = sel[1], sel[#sel]
  if lo + dir < 1 or hi + dir > #arr then return false end
  if dir < 0 then
    table.insert(arr, hi, table.remove(arr, lo - 1))
  else
    table.insert(arr, lo, table.remove(arr, hi + 1))
  end
  arrSel = arrSel + dir
  if secAnchor then secAnchor = secAnchor + dir end
  markEdited()
  return true
end

local function sumBeats()
  local n = 0
  for _, s in ipairs(arr) do n = n + s.beats end
  return n
end

-- Beats from the song start to the start of section i.
local function startOf(i)
  local b = 0
  for j = 1, i - 1 do b = b + arr[j].beats end
  return b
end


local function typeLabel(i)
  local t, n = arr[i].type, 0
  for j = 1, i do if arr[j].type == t then n = n + 1 end end
  return t .. " " .. n
end

local function typePlural(t) return t .. (t:sub(-1) == "s" and "es" or "s") end
local function secQN(sec) return sec.beats * sig.beatQN end

----------------------------------------------------------------------------
-- Spoken texts
----------------------------------------------------------------------------
local function songText()
  return string.format("Song now %s, %s.", lenText(sumBeats()), timeWords(beatsDur(sumBeats())))
end

-- The bars a span of len beats covers, starting x beats after measure m, counting both ends:
-- "bar 3", "bars 3 to 6", "bar 3 beat 3 to bar 4 beat 2", "bar 3 beat 1".
local function spanText(m, x, len)
  local num = sig.num
  local function beatAt(y) return string.format("bar %d beat %d", m + 1 + y // num, y % num + 1) end
  local e = x + len
  if x % num == 0 and e % num == 0 then
    local a, b = m + 1 + x // num, m + e // num
    return a == b and ("bar " .. a) or string.format("bars %d to %d", a, b)
  end
  if len == 1 then return beatAt(x) end
  local first = x % num == 0 and ("bar " .. (m + 1 + x // num)) or beatAt(x)
  local last = e % num == 0 and ("bar " .. (m + e // num)) or beatAt(e - 1)
  return first .. " to " .. last
end

local function sectionText(i)
  local s = arr[i]
  if not s then return "No sections" end
  local x = startOf(i)
  return string.format("%s, %s, %s, starts at %s%s, %d of %d",
    typeLabel(i), lenText(s.beats), spanText(0, x, s.beats), timeWords(beatsDur(x)),
    s.own and ", own track settings" or "", i, #arr)
end

-- "Verse 2" for one section, "3 sections" for more.
local function secsName(sel) return #sel == 1 and typeLabel(sel[1]) or (#sel .. " sections") end

-- The bars sections lo to hi cover.
local function secsSpan(lo, hi)
  local x = startOf(lo)
  return spanText(0, x, startOf(hi) + arr[hi].beats - x)
end

-- After n sections were inserted or pasted, ending at the cursor.
local function insertedText(verb, n)
  if n == 1 then return verb .. " " .. sectionText(arrSel) .. ". " .. songText() end
  return string.format("%s %d sections, %s. %s", verb, n, secsSpan(arrSel - n + 1, arrSel), songText())
end

local function selText(n) return n > 1 and (", " .. n .. " selected") or "" end

local function scopeText(sec)
  return sec.own and typeLabel(arrSel) or ("all " .. typePlural(sec.type))
end

local function trackText(i)
  local tracks = tracksList()
  local tk = tracks[i]
  if not tk then return "No tracks" end
  local sec = curSec()
  local parts = {}
  local st = sec and setFor(sec, tk.guid)
  if st then parts[1] = st.on and "on" or "off" end
  parts[#parts + 1] = tk.name
  if st then
    if st.start > 0.0001 then parts[#parts + 1] = "from " .. posText(st.start) end
    if st.stop > 0.0001 then parts[#parts + 1] = "until " .. posText(secQN(sec) - st.stop) end
    if st.rev then parts[#parts + 1] = "reversed" end
    if st.pitch ~= 0 then parts[#parts + 1] = pitchText(st.pitch) end
  end
  if fullLen[tk.guid] then parts[#parts + 1] = "full length" end
  parts[#parts + 1] = i .. " of " .. #tracks
  return table.concat(parts, ", ")
end

local function summary()
  local parts = {}
  for i, s in ipairs(arr) do parts[#parts + 1] = typeLabel(i) .. " for " .. lenText(s.beats) end
  local loop = src and string.format("Loop %s on %s.", numText(S.loopBars), plural(#src.tracks, "track"))
    or "No loop found."
  return string.format("Song: %s, %s, %s. %s. %s Placement: %s.",
    lenText(sumBeats()), timeWords(beatsDur(sumBeats())), plural(#arr, "section"),
    #parts > 0 and table.concat(parts, ", ") or "empty", loop, PLACES[S.placeIdx])
end

----------------------------------------------------------------------------
-- Copying items
----------------------------------------------------------------------------
local function newGuids(chunk)
  local function fresh(prefix) return prefix .. r.genGuid("") end
  chunk = chunk:gsub("(\n%s*IGUID%s+){[%x%-]+}", fresh)
  chunk = chunk:gsub("(\n%s*GUID%s+){[%x%-]+}", fresh)
  chunk = chunk:gsub("(\n%s*POOLEDEVTS%s+){[%x%-]+}", fresh) -- unpooled MIDI copies
  chunk = chunk:gsub("(\n%s*FXID%s+){[%x%-]+}", fresh)
  return chunk
end

local function isAudioKind(kind) return kind ~= "EMPTY" and not kind:find("MIDI", 1, true) end

-- Reverses the audio sources of every take in an item chunk, the way REAPER's "Toggle take
-- reverse" does: a plain source is wrapped in a reversed section, a section has its reverse
-- flag flipped. The take offsets are mirrored afterwards, in addCopy. len is the new item length.
local function reverseAudioSources(chunk, len)
  local lines = {}
  for line in (chunk .. "\n"):gmatch("(.-)\r?\n") do lines[#lines + 1] = line end
  local out, depth, rate, k = {}, 0, 1, 1
  while k <= #lines do
    local t = lines[k]:match("^%s*(.-)%s*$")
    local kind = depth == 1 and t:match("^<SOURCE (%S+)")
    if kind then
      local j, d = k, 0 -- find the end of this source block
      repeat
        local tj = lines[j]:match("^%s*(.-)%s*$")
        if tj:sub(1, 1) == "<" then d = d + 1 elseif tj == ">" then d = d - 1 end
        j = j + 1
      until d == 0 or j > #lines
      if kind == "SECTION" then
        -- Flip the reverse flag (2) on the section's own MODE line, or add one.
        local block, inner, hasMode = {}, 0, false
        for b = k, j - 1 do
          local tb = lines[b]:match("^%s*(.-)%s*$")
          local mode = inner == 1 and tb:match("^MODE (%d+)$")
          if mode then
            block[#block + 1] = "MODE " .. (tonumber(mode) ~ 2)
            hasMode = true
          else
            block[#block + 1] = lines[b]
          end
          if tb:sub(1, 1) == "<" then inner = inner + 1 elseif tb == ">" then inner = inner - 1 end
        end
        if not hasMode then table.insert(block, 2, "MODE 2") end
        for _, l in ipairs(block) do out[#out + 1] = l end
      elseif isAudioKind(kind) then
        out[#out + 1] = "<SOURCE SECTION"
        out[#out + 1] = string.format("LENGTH %.14g", len * rate)
        out[#out + 1] = "MODE 3"
        out[#out + 1] = "STARTPOS 0"
        out[#out + 1] = "OVERLAP 0.01"
        for b = k, j - 1 do out[#out + 1] = lines[b] end
        out[#out + 1] = ">"
      else
        for b = k, j - 1 do out[#out + 1] = lines[b] end
      end
      k = j
    else
      if depth == 1 then rate = tonumber(t:match("^PLAYRATE (%S+)")) or rate end
      if t:sub(1, 1) == "<" then depth = depth + 1 elseif t == ">" then depth = depth - 1 end
      out[#out + 1] = lines[k]
      k = k + 1
    end
  end
  return table.concat(out, "\n")
end

-- Transposes the notes of a MIDI take, and mirrors them inside the item when reversing.
local function editMidi(tk, it, st)
  local a, b = 0, 0
  if st.rev then
    local p = r.GetMediaItemInfo_Value(it, "D_POSITION")
    a = r.MIDI_GetPPQPosFromProjTime(tk, p)
    b = r.MIDI_GetPPQPosFromProjTime(tk, p + r.GetMediaItemInfo_Value(it, "D_LENGTH"))
  end
  local _, notes = r.MIDI_CountEvts(tk)
  for i = 0, notes - 1 do
    local _, _, _, s, e, _, pitch = r.MIDI_GetNote(tk, i)
    if st.rev then s, e = a + b - e, a + b - s end
    r.MIDI_SetNote(tk, i, nil, nil, s, e, nil, clamp(pitch + st.pitch, 0, 127), nil, true)
  end
  r.MIDI_Sort(tk)
end

-- Copies loop item s so that its start lands on "origin", keeping only the part from p to e,
-- with the track's reverse and pitch settings st applied.
local function addCopy(tr, s, st, origin, p, e)
  local len = e - p
  local chunk = newGuids(s.chunk)
  if st.rev then chunk = reverseAudioSources(chunk, len) end
  local it = r.AddMediaItemToTrack(tr)
  r.SetItemStateChunk(it, chunk, false)
  r.SetMediaItemInfo_Value(it, "D_POSITION", p)
  r.SetMediaItemInfo_Value(it, "D_LENGTH", len)
  r.SetMediaItemInfo_Value(it, "B_UISEL", 0)
  local trim = p - origin
  for t = 0, r.CountTakes(it) - 1 do
    local tk = r.GetTake(it, t)
    if tk then
      local rate = r.GetMediaItemTakeInfo_Value(tk, "D_PLAYRATE")
      local offs = r.GetMediaItemTakeInfo_Value(tk, "D_STARTOFFS") + trim * rate
      local source = r.GetMediaItemTake_Source(tk)
      local midi = r.TakeIsMIDI(tk)
      local audio = not midi and isAudioKind(r.GetMediaSourceType(source))
      if st.rev and audio then offs = r.GetMediaSourceLength(source) - offs - len * rate end
      r.SetMediaItemTakeInfo_Value(tk, "D_STARTOFFS", offs)
      if midi and (st.rev or st.pitch ~= 0) then
        editMidi(tk, it, st)
      elseif audio and st.pitch ~= 0 then
        r.SetMediaItemTakeInfo_Value(tk, "D_PITCH", r.GetMediaItemTakeInfo_Value(tk, "D_PITCH") + st.pitch)
      end
    end
  end
  for _, f in ipairs({ "D_FADEINLEN", "D_FADEOUTLEN" }) do
    if r.GetMediaItemInfo_Value(it, f) > len then r.SetMediaItemInfo_Value(it, f, 0) end
  end
  return it
end

-- Copies loop item s for one loop repetition. Tk is where the repetition starts, repEnd where
-- it ends (the section end when the section is shorter than the loop), lo and hi the track's
-- start and stop points. A normal item is cut to fit. A whole item plays in full when its part
-- inside the loop starts between lo and hi; one that runs into the loop's last beat is placed
-- from the end of the repetition, so it still leads into the next section, if it fits there.
local function placeCopy(tr, s, st, Tk, repEnd, lo, hi, whole, loopLen)
  local origin = Tk + s.rel
  if whole and s.toEnd then
    local anchored = repEnd - loopLen + s.rel
    if anchored > Tk - EPS then origin = anchored end
  end
  local first = origin + math.max(0, -s.rel)
  local p, e
  if whole then
    if first < lo - EPS or first >= hi - EPS then return nil end
    p, e = math.max(origin, 0), origin + s.len
  else
    p, e = math.max(first, lo), math.min(origin + s.len, hi, repEnd)
  end
  if e - p < EPS then return nil end
  return addCopy(tr, s, st, origin, p, e)
end

-- The loop's items on every loop track, as chunks with their place in the loop.
local function readLoopItems()
  local loopLen = srcLen()
  local L0, L1 = src.start, src.start + loopLen
  local beat = barsDur(1) / sig.num
  local items = {}
  for _, tk in ipairs(src.tracks) do
    local list = {}
    for j = 0, r.CountTrackMediaItems(tk.tr) - 1 do
      local it = r.GetTrackMediaItem(tk.tr, j)
      local p = r.GetMediaItemInfo_Value(it, "D_POSITION")
      local l = r.GetMediaItemInfo_Value(it, "D_LENGTH")
      if overlapsLoop(p, l, L0, L1) then
        local _, chunk = r.GetItemStateChunk(it, "", false)
        local rel = p - L0
        list[#list + 1] = { item = it, chunk = chunk, rel = rel, len = l,
                            toEnd = rel >= 0 and rel + l > loopLen - beat + EPS }
      end
    end
    items[tk.guid] = list
  end
  return items
end

-- Places section i from x beats after measure m. The new items are added to out.
local function layoutSection(i, m, x, loopItems, out)
  local sec = arr[i]
  local loopLen, perLoop = srcLen(), loopBeats()
  local secEnd = beatTime(m, x + sec.beats) + src.offset
  local qS = r.TimeMap2_timeToQN(0, beatTime(m, x))
  local qE = r.TimeMap2_timeToQN(0, beatTime(m, x + sec.beats))
  for _, tk in ipairs(src.tracks) do
    local st = setFor(sec, tk.guid)
    if st.on then
      local lo = r.TimeMap2_QNToTime(0, qS + st.start) + src.offset
      local hi = r.TimeMap2_QNToTime(0, qE - st.stop) + src.offset
      local whole = fullLen[tk.guid]
      for k = 0, (sec.beats - 1) // perLoop do
        local Tk = beatTime(m, x + k * perLoop) + src.offset
        local repEnd = math.min(Tk + loopLen, secEnd)
        for _, s in ipairs(loopItems[tk.guid]) do
          local it = placeCopy(tk.tr, s, st, Tk, repEnd, lo, hi, whole, loopLen)
          if it then out[#out + 1] = it end
        end
      end
    end
  end
end

----------------------------------------------------------------------------
-- Preview: the selected section, built after the end of the project and played in a loop.
-- It rebuilds when anything changes, and is removed when it stops.
----------------------------------------------------------------------------
local preview = nil -- { m, items, sel, changes, saved, age }

local function deletePreviewItems()
  for _, it in ipairs(preview.items) do
    if r.ValidatePtr2(0, it, "MediaItem*") then r.DeleteTrackMediaItem(r.GetMediaItem_Track(it), it) end
  end
  preview.items = {}
end

local function placePreview()
  r.PreventUIRefresh(1)
  deletePreviewItems()
  layoutSection(arrSel, preview.m, 0, readLoopItems(), preview.items)
  local s0 = mt(preview.m) + src.offset
  local s1 = beatTime(preview.m, arr[arrSel].beats) + src.offset
  r.GetSet_LoopTimeRange(true, true, s0, s1, false)
  if r.GetPlayState() & 1 == 1 then
    local pos = r.GetPlayPosition()
    if pos < s0 - EPS or pos >= s1 then r.SetEditCurPos(s0, false, true) end
  end
  preview.sel, preview.changes = arrSel, changes
  r.PreventUIRefresh(-1)
  r.UpdateArrange()
end

local function startPreview()
  if not src then speak("No loop found.") return end
  if #src.tracks == 0 then speak("No items in the loop.") return end
  if not curSec() then speak("No sections") return end
  local ls, le = r.GetSet_LoopTimeRange(false, true, 0, 0, false)
  local ts, te = r.GetSet_LoopTimeRange(false, false, 0, 0, false)
  local _, mEnd = r.TimeMap2_timeToBeats(0, r.GetProjectLength(0))
  preview = { m = mEnd + 2, items = {}, age = 0,
              saved = { ls, le, ts, te, r.GetSetRepeat(-1), r.GetCursorPosition() } }
  placePreview()
  r.GetSetRepeat(1)
  r.SetEditCurPos(mt(preview.m) + src.offset, false, false)
  r.OnPlayButton()
  speak("Playing " .. typeLabel(arrSel))
end

local function stopPreview(silent)
  if not preview then return end
  r.OnStopButton()
  r.PreventUIRefresh(1)
  deletePreviewItems()
  local sv = preview.saved
  r.GetSet_LoopTimeRange(true, true, sv[1], sv[2], false)
  r.GetSet_LoopTimeRange(true, false, sv[3], sv[4], false)
  r.GetSetRepeat(sv[5])
  r.SetEditCurPos(sv[6], false, false)
  r.PreventUIRefresh(-1)
  r.UpdateArrange()
  preview = nil
  if not silent then speak("Stopped") end
end

local function togglePreview()
  if preview then stopPreview() else startPreview() end
end

-- Called every frame while the preview runs.
local function updatePreview()
  preview.age = preview.age + 1
  if not curSec() or (preview.age > 5 and r.GetPlayState() & 1 == 0) then
    stopPreview(true) -- stopped from elsewhere, or nothing left to play
  elseif preview.sel ~= arrSel or preview.changes ~= changes then
    placePreview()
  end
end

----------------------------------------------------------------------------
-- Building
----------------------------------------------------------------------------
local function build(_, confirmed)
  if not src then speak("No loop found.") return end
  if #src.tracks == 0 then speak("No items in the loop.") return end
  if #arr == 0 then speak("No sections.") return end
  stopPreview(true)

  local L0, L1 = src.start, src.start + srcLen()
  local replace = S.placeIdx == 3
  local destM
  if S.placeIdx == 1 then
    destM = src.m0 + S.loopBars
  elseif S.placeIdx == 2 then
    local _, m = r.TimeMap2_timeToBeats(0, r.GetCursorPosition())
    destM = m
  else
    destM = src.m0
  end
  local total = sumBeats()
  local destStart = mt(destM) + src.offset
  local destEnd = beatTime(destM, total) + src.offset

  -- Anything already in the way? Loop items that are replaced or kept whole don't count.
  if not confirmed then
    local count = 0
    for _, tk in ipairs(src.tracks) do
      for j = 0, r.CountTrackMediaItems(tk.tr) - 1 do
        local it = r.GetTrackMediaItem(tk.tr, j)
        local p = r.GetMediaItemInfo_Value(it, "D_POSITION")
        local l = r.GetMediaItemInfo_Value(it, "D_LENGTH")
        local inDest = p < destEnd - EPS and p + l > destStart + EPS
        if inDest and not (overlapsLoop(p, l, L0, L1) and (replace or fullLen[tk.guid])) then count = count + 1 end
      end
    end
    if count > 0 then
      speak(string.format("%s already on these tracks in %s. Press again to build on top of them.",
        plural(count, "item"), spanText(destM, 0, total)))
      return true -- arm confirmation
    end
  end

  r.Undo_BeginBlock()
  r.PreventUIRefresh(1)
  local loopItems = readLoopItems() -- before anything is deleted

  -- Replace mode: remove the original loop. Normal items lose only the part inside the loop.
  if replace then
    for _, tk in ipairs(src.tracks) do
      for _, s in ipairs(loopItems[tk.guid]) do
        local it = s.item
        if not fullLen[tk.guid] then
          if r.GetMediaItemInfo_Value(it, "D_POSITION") < L0 - EPS then it = r.SplitMediaItem(it, L0) end
          if it then
            local p = r.GetMediaItemInfo_Value(it, "D_POSITION")
            if p + r.GetMediaItemInfo_Value(it, "D_LENGTH") > L1 + EPS then r.SplitMediaItem(it, L1) end
          end
        end
        if it then r.DeleteTrackMediaItem(tk.tr, it) end
      end
    end
  end

  local created, x = {}, 0
  for i, sec in ipairs(arr) do
    layoutSection(i, destM, x, loopItems, created)
    if S.regions then
      local c = TYPE_COLOR[sec.type]
      r.AddProjectMarker2(0, true, beatTime(destM, x) + src.offset, beatTime(destM, x + sec.beats) + src.offset,
        typeLabel(i), -1, r.ColorToNative(c[1], c[2], c[3]) | 0x1000000)
    end
    x = x + sec.beats
  end
  saveArrangement() -- the project keeps the arrangement it was built from

  r.PreventUIRefresh(-1)
  r.SetEditCurPos(destStart, true, false)
  r.UpdateArrange()
  r.Undo_EndBlock(TITLE .. ": build " .. #arr .. " sections", -1)

  speak(string.format("Built %s, %s, %s. %s%s.",
    plural(#arr, "section"), spanText(destM, 0, total), timeWords(destEnd - destStart),
    plural(#created, "item"), S.regions and (", " .. plural(#arr, "region")) or ""))
end

----------------------------------------------------------------------------
-- Controls
----------------------------------------------------------------------------
local quit = false

-- A setting of the track at the cursor in the selected section; setting it changes every
-- selected track.
local function trackValue(field)
  return function() return setFor(curSec(), curTrack().guid)[field] end
end
local function setTrackValue(field)
  return function(v) editTracks(selectedTracks(), function(st) st[field] = v end) end
end

local function setSections(field, v)
  for _, k in ipairs(selectedSecs()) do arr[k][field] = v end
  markEdited()
end

local controls = {
  { kind = "num", label = "Loop length", min = 1, max = MAX_BARS, big = 4,
    default = function() return src and src.bars or 8 end,
    get = function() return S.loopBars end,
    set = function(v)
      S.loopBars = v
      if src then
        src.tracks = collectTracks()
        initTrackSettings()
        selectTracks(clamp(trackSel, 1, math.max(1, #src.tracks)))
      end
      changes = changes + 1
    end,
    text = function() return numText(S.loopBars) .. ", " .. timeWords(srcLen()) end,
    after = function() return src and (", " .. plural(#src.tracks, "track")) or "" end },

  -- scope: what the control edits, and what Command A, C, X and V act on while it has the focus
  { group = "Arrangement", kind = "sections", label = "Sections", scope = "sections" },
  { group = "Arrangement", kind = "choice", label = "Section type", choices = TYPES,
    scope = "sections", needsSection = true,
    get = function() return TYPE_INDEX[curSec().type] end,
    set = function(i) setSections("type", TYPES[i]) end,
    text = function() return typeLabel(arrSel) end },
  -- In beats: Up and Down step a bar, with Shift a beat. Typed as bars or bars.beats.
  { group = "Arrangement", kind = "num", label = "Section length", scope = "sections", needsSection = true,
    min = 1, max = maxBeats, step = function() return sig.num end, fine = 1, big = loopBeats,
    default = loopBeats, dotted = true, parse = parseLen,
    get = function() return curSec().beats end,
    set = function(v) setSections("beats", v) end,
    text = function() return lenText(curSec().beats) .. ", " .. timeWords(beatsDur(curSec().beats)) end,
    after = function() return ". " .. songText() end },
  { group = "Arrangement", kind = "check", label = "Own track settings", scope = "sections", needsSection = true,
    get = function() return curSec().own ~= nil end,
    set = function(v)
      for _, k in ipairs(selectedSecs()) do setOwn(arr[k], v) end
      markEdited()
    end },

  { kind = "tracks", scope = "tracks",
    label = function()
      local sec = curSec()
      if not sec then return "Tracks" end
      return "Tracks in " .. scopeText(sec)
    end },
  { kind = "pos", label = "Starts at", which = "start", scope = "tracks", needsSection = true, needsTrack = true },
  { kind = "pos", label = "Stops at", which = "stop", scope = "tracks", needsSection = true, needsTrack = true },
  { kind = "check", label = "Reverse", scope = "tracks", needsSection = true, needsTrack = true,
    get = trackValue("rev"), set = setTrackValue("rev") },
  { kind = "num", label = "Pitch", min = -24, max = 24, big = 12, default = 0, signed = true,
    scope = "tracks", needsSection = true, needsTrack = true,
    get = trackValue("pitch"), set = setTrackValue("pitch"),
    text = function() return pitchText(setFor(curSec(), curTrack().guid).pitch) end },
  { kind = "check", label = "Keep full item length", scope = "tracks", needsTrack = true,
    get = function() return fullLen[curTrack().guid] end,
    set = function(v)
      for _, tk in ipairs(selectedTracks()) do
        fullLen[tk.guid] = v
        r.SetProjExtState(0, EXT, tk.guid .. "|full", v and "1" or "0")
      end
      changes = changes + 1
    end },

  { kind = "choice", label = "Place arrangement", choices = PLACES,
    get = function() return S.placeIdx end,
    set = function(i) S.placeIdx = i end },
  { kind = "check", label = "Create regions",
    get = function() return S.regions end,
    set = function(v) S.regions = v end },
  { kind = "button", label = "Build arrangement", action = build },
  { kind = "button", label = "Close", action = function() quit = true end },
}

local ROLE = { num = "edit", pos = "edit", choice = "combo box", check = "check box",
               sections = "list", tracks = "list", button = "button" }

local focusCtrl = controls[1]
local editBuf = nil  -- digits typed into the focused field, not yet applied
local armedFor = nil -- the button waiting for a second press

local function missing(c)
  if c.needsSection and not curSec() then return "No sections" end
  if c.needsTrack and not curTrack() then return "No tracks" end
end

-- Start and stop points as positions from the section start: min, max, default and current.
local function posRange(c, sec, st)
  local total, fine = secQN(sec), fineQN()
  if c.which == "start" then
    return 0, math.max(0, total - st.stop - fine), 0, st.start
  end
  return math.min(total, st.start + fine), total, total, total - st.stop
end

local function valueText(c)
  local miss = missing(c)
  if miss then return miss end
  if editBuf and c == focusCtrl and c.kind ~= "sections" then
    return "typing " .. (editBuf == "" and "blank" or editBuf)
  end
  if c.kind == "num" then return c.text and c.text() or numText(c.get()) end
  if c.kind == "choice" then return c.text and c.text() or c.choices[c.get()] end
  if c.kind == "check" then return c.get() and "checked" or "not checked" end
  if c.kind == "sections" then return sectionText(arrSel) .. selText(#selectedSecs()) end
  if c.kind == "tracks" then return trackText(trackSel) .. selText(#selectedTracks()) end
  if c.kind == "pos" then
    local sec = curSec()
    local st = setFor(sec, curTrack().guid)
    if c.which == "start" then return posText(st.start) end
    if st.stop < 0.0001 then return "end of section" end
    return posText(secQN(sec) - st.stop) .. ", " .. durText(st.stop) .. " before the end"
  end
  return ""
end

local function labelOf(c) return type(c.label) == "function" and c.label() or c.label end

local function announceText(c)
  local v = valueText(c)
  return labelOf(c) .. ", " .. ROLE[c.kind] .. (v ~= "" and (", " .. v) or "")
end

local function selCount(scope)
  if scope == "sections" then return #selectedSecs() end
  if scope == "tracks" then return #selectedTracks() end
  return 1
end

-- How many sections or tracks an edit changed, when it is more than one: ", 3 tracks".
local function countText(c)
  local n = selCount(c.scope)
  return n > 1 and (", " .. n .. " " .. c.scope) or ""
end

-- A control setting that is either a value or a function returning one.
local function val(x) if type(x) == "function" then return x() end return x end

local function setNumber(c, v)
  v = clamp(math.floor(v + 0.5), val(c.min), val(c.max))
  local changed = v ~= c.get() or selCount(c.scope) > 1
  if changed then c.set(v) end
  return valueText(c) .. countText(c) .. (changed and c.after and c.after() or "")
end

-- Sets a start or stop point on every selected track, each kept inside its own range.
local function setPos(c, p)
  local sec, list, changed = curSec(), selectedTracks(), false
  p = math.floor(p * 10000 + 0.5) / 10000
  for _, tk in ipairs(list) do
    local lo, hi, _, cur = posRange(c, sec, setFor(sec, tk.guid))
    local q = clamp(p, math.min(lo, hi), hi)
    if math.abs(q - cur) > 0.00001 then
      local st = editSet(sec, tk.guid)
      if c.which == "start" then st.start = q else st.stop = math.max(0, secQN(sec) - q) end
      changed = true
    end
  end
  if changed then saveTracks(sec, list) end
  return valueText(c) .. countText(c)
end

local function commitTyping(c)
  local buf = editBuf or ""
  editBuf = nil
  if c.kind == "pos" then
    local p = parsePos(buf)
    if not p then return "Cancelled, " .. valueText(c) end
    return setPos(c, p)
  end
  if c.kind == "sections" then
    local v = parseLen(buf)
    if not v then return "Cancelled, " .. valueText(c) end
    local n = #selectedSecs()
    setSections("beats", clamp(v, 1, maxBeats()))
    if n == 1 then return sectionText(arrSel) .. ". " .. songText() end
    return string.format("%d sections, %s each. %s", n, lenText(curSec().beats), songText())
  end
  local v = (c.parse or tonumber)(buf)
  if not v then return "Cancelled, " .. valueText(c) end
  return setNumber(c, v)
end

----------------------------------------------------------------------------
-- Key handling per control kind
----------------------------------------------------------------------------
local function numKey(c, ch, shift)
  local step = shift and c.fine or val(c.step) or 1
  local v = c.get()
  if ch == K.UP or ch == K.RIGHT then v = v + step
  elseif ch == K.DOWN or ch == K.LEFT then v = v - step
  elseif ch == K.PGUP then v = v + val(c.big)
  elseif ch == K.PGDN then v = v - val(c.big)
  elseif ch == K.HOME then v = val(c.min)
  elseif ch == K.END then v = val(c.max)
  elseif ch == K.BACK or ch == K.DEL then v = val(c.default)
  elseif ch == K.SPACE then speak(valueText(c)) return
  else return end
  speak(setNumber(c, v))
end

local function stepPos(v, step, dir)
  local n = v / step
  if dir > 0 then n = math.floor(n + 0.001) + 1 else n = math.ceil(n - 0.001) - 1 end
  return n * step
end

local function posKey(c, ch, shift)
  local sec = curSec()
  local lo, hi, def, cur = posRange(c, sec, setFor(sec, curTrack().guid))
  local step = shift and fineQN() or sig.beatQN
  local p
  if ch == K.UP or ch == K.RIGHT then p = stepPos(cur, step, 1)
  elseif ch == K.DOWN or ch == K.LEFT then p = stepPos(cur, step, -1)
  elseif ch == K.PGUP then p = stepPos(cur, barQN(), 1)
  elseif ch == K.PGDN then p = stepPos(cur, barQN(), -1)
  elseif ch == K.HOME then p = lo
  elseif ch == K.END then p = hi
  elseif ch == K.BACK or ch == K.DEL then p = def
  elseif ch == K.SPACE then speak(valueText(c)) return
  else return end
  speak(setPos(c, p))
end

local function choiceKey(c, ch)
  local i = c.get()
  if ch == K.UP or ch == K.LEFT then i = i - 1
  elseif ch == K.DOWN or ch == K.RIGHT then i = i + 1
  elseif ch == K.HOME then i = 1
  elseif ch == K.END then i = #c.choices
  elseif ch == K.SPACE or ch == K.ENTER then speak(valueText(c)) return
  else return end
  i = clamp(i, 1, #c.choices)
  if i ~= c.get() or selCount(c.scope) > 1 then c.set(i) end
  speak(valueText(c) .. countText(c))
end

local function checkKey(c, ch)
  if ch == K.SPACE or ch == K.ENTER then
    c.set(not c.get())
    speak(valueText(c) .. countText(c))
  end
end

local function sectionsKey(ch, shift, cmd)
  if ch == K.INS or ch == K.ENTER or ch == K.LF then -- Return for keyboards without Insert
    if #arr == 0 then
      insertSections({ { type = "Intro", beats = loopBeats() } }, 0)
      speak(insertedText("Inserted", 1))
      return
    end
    local sel, list = selectedSecs(), {}
    for _, k in ipairs(sel) do list[#list + 1] = arr[k] end
    insertSections(list, sel[#sel])
    speak(insertedText("Inserted", #list))
    return
  end
  if #arr == 0 then speak("No sections") return end
  local sel = selectedSecs()
  local lower = (ch >= 65 and ch <= 90) and ch + 32 or ch
  local letterType = lower < 256 and LETTER_TYPE[string.char(lower)]
  local to = (ch == K.UP and arrSel - 1) or (ch == K.DOWN and arrSel + 1)
    or (ch == K.HOME and 1) or (ch == K.END and #arr)

  if cmd and (ch == K.UP or ch == K.DOWN) then
    if not moveSections(ch == K.UP and -1 or 1) then speak("Can't move further") return end
    sel = selectedSecs()
    speak(#sel == 1 and ("Moved, " .. sectionText(arrSel))
      or string.format("Moved %d sections, %s", #sel, secsSpan(sel[1], sel[#sel])))
  elseif to then
    selectSecs(clamp(to, 1, #arr), shift)
    speak(sectionText(arrSel) .. (shift and selText(#selectedSecs()) or ""))
  elseif ch == K.LEFT or ch == K.RIGHT or letterType then
    local t = letterType
    if not t then
      local idx = TYPE_INDEX[curSec().type]
      t = TYPES[(ch == K.RIGHT) and (idx % #TYPES + 1) or ((idx - 2) % #TYPES + 1)]
    end
    setSections("type", t)
    speak(#sel == 1 and sectionText(arrSel) or (t .. ", " .. #sel .. " sections"))
  elseif ch == 43 or ch == 61 or ch == 45 or ch == K.PGUP or ch == K.PGDN then
    local d = (ch == 43 or ch == 61) and sig.num or (ch == 45) and -sig.num
      or (ch == K.PGUP) and loopBeats() or -loopBeats()
    for _, k in ipairs(sel) do arr[k].beats = clamp(arr[k].beats + d, 1, maxBeats()) end
    markEdited()
    if #sel == 1 then
      speak(sectionText(arrSel) .. ". " .. songText())
    else
      speak(string.format("%d sections %s %s. %s", #sel, lenText(math.abs(d)),
        d > 0 and "longer" or "shorter", songText()))
    end
  elseif ch == K.DEL or ch == K.BACK then
    local name = secsName(sel)
    deleteSections(sel)
    speak("Deleted " .. name .. ". " .. sectionText(arrSel) .. ". " .. songText())
  elseif ch == K.SPACE then
    togglePreview()
  end
end

local function tracksKey(ch, shift)
  local tracks = tracksList()
  if #tracks == 0 then speak("No tracks") return end
  trackSel = clamp(trackSel, 1, #tracks)
  local sec = curSec()
  local tk = tracks[trackSel]
  local lower = (ch >= 65 and ch <= 90) and ch + 32 or ch
  local to = (ch == K.UP and trackSel - 1) or (ch == K.DOWN and trackSel + 1)
    or (ch == K.HOME and 1) or (ch == K.END and #tracks)
  if to then
    selectTracks(clamp(to, 1, #tracks), shift)
    speak(trackText(trackSel) .. (shift and selText(#selectedTracks()) or ""))
  elseif ch == K.ENTER then
    local plays = {}
    for i, s in ipairs(arr) do
      if setFor(s, tk.guid).on then plays[#plays + 1] = typeLabel(i) end
    end
    local where = #plays == 0 and "no sections" or (#plays == #arr and "all sections") or table.concat(plays, ", ")
    speak(tk.name .. " plays in " .. where)
  elseif not sec then
    if ch == K.LEFT or ch == K.RIGHT or ch == K.SPACE or lower == 97 or lower == 110 then speak("No sections") end
  elseif ch == K.LEFT or ch == K.RIGHT then
    selectSecs(clamp(arrSel + ((ch == K.RIGHT) and 1 or -1), 1, #arr))
    speak(typeLabel(arrSel) .. ", " .. trackText(trackSel))
  elseif ch == K.SPACE then
    local on = not setFor(sec, tk.guid).on
    local n = editTracks(selectedTracks(), function(st) st.on = on end)
    speak(string.format("%s%s in %s", n > 1 and (n .. " tracks ") or "", on and "on" or "off", scopeText(sec)))
  elseif lower == 97 or lower == 110 then -- a / n: all on or all off
    editTracks(tracks, function(st) st.on = lower == 97 end)
    speak(string.format("All tracks %s in %s", lower == 97 and "on" or "off", scopeText(sec)))
  end
end

-- Command A, C, X and V (Control on Windows) act on the sections or the tracks, whichever
-- the focused control edits. The clipboards last while the window is open.
local secClip = {}   -- copies of sections
local trackClip = {} -- { guid, set }: track settings, from one section
local EDIT_LETTERS = { a = true, c = true, x = true, v = true }

-- The letter of a Command key, which REAPER reports as 1 to 26 or as the letter itself.
local function cmdLetter(ch)
  if ch >= 1 and ch <= 26 then return string.char(ch + 96) end
  if ch >= 65 and ch <= 90 then return string.char(ch + 32) end
  if ch >= 97 and ch <= 122 then return string.char(ch) end
end

local function sectionsEdit(letter)
  if letter == "v" then
    if #secClip == 0 then speak("Nothing copied") return end
    local sel = selectedSecs()
    insertSections(secClip, sel[#sel] or 0)
    speak(insertedText("Pasted", #secClip))
    return
  end
  if #arr == 0 then speak("No sections") return end
  local sel = selectedSecs()
  if letter == "a" then
    selectAllSecs()
    speak("All " .. plural(#arr, "section") .. " selected")
    return
  end
  secClip = {}
  for _, k in ipairs(sel) do secClip[#secClip + 1] = copySection(arr[k]) end
  local name = secsName(sel)
  if letter == "c" then speak("Copied " .. name) return end
  deleteSections(sel)
  speak("Cut " .. name .. ". " .. sectionText(arrSel) .. ". " .. songText())
end

local function tracksEdit(letter)
  local tracks = tracksList()
  if #tracks == 0 then speak("No tracks") return end
  if letter == "a" then
    selectAllTracks()
    speak("All " .. plural(#tracks, "track") .. " selected")
    return
  end
  if letter == "x" then return end
  local sec = curSec()
  if not sec then speak("No sections") return end
  if letter == "c" then
    local list = selectedTracks()
    trackClip = {}
    for _, tk in ipairs(list) do trackClip[#trackClip + 1] = { guid = tk.guid, set = copySet(setFor(sec, tk.guid)) } end
    speak("Copied " .. (#list == 1 and list[1].name or (#list .. " tracks")))
  elseif #trackClip == 0 then
    speak("Nothing copied")
  elseif #trackClip == 1 then -- one copied track pastes onto every selected track
    local from = trackClip[1].set
    local n = editTracks(selectedTracks(), function(st) assignSet(st, from) end)
    speak(n == 1 and ("Pasted, " .. trackText(trackSel)) or string.format("Pasted onto %d tracks in %s", n, scopeText(sec)))
  else -- several copied tracks paste each onto itself
    local from, list = {}, {}
    for _, e in ipairs(trackClip) do from[e.guid] = e.set end
    for _, x in ipairs(tracks) do if from[x.guid] then list[#list + 1] = x end end
    if #list == 0 then speak("Copied tracks aren't in this loop") return end
    editTracks(list, function(st, x) assignSet(st, from[x.guid]) end)
    speak(string.format("Pasted %s into %s", plural(#list, "track"), scopeText(sec)))
  end
end

local function moveFocus(back)
  local idx = 1
  for i, c in ipairs(controls) do if c == focusCtrl then idx = i end end
  idx = back and ((idx - 2) % #controls + 1) or (idx % #controls + 1)
  local prevGroup = focusCtrl.group
  focusCtrl = controls[idx]
  local g = focusCtrl.group
  return (g and g ~= prevGroup) and (g .. ", ") or ""
end

local function handleKey(ch)
  local shift = gfx.mouse_cap & 8 ~= 0
  local cmd = gfx.mouse_cap & 4 ~= 0 -- Command on macOS, Control on Windows
  local wasArmed = armedFor
  armedFor = nil
  local c = focusCtrl
  local pre = ""

  -- Typing a value into a field, or a length into the section list
  local typeable = (c.kind == "num" or c.kind == "pos" or (c.kind == "sections" and #arr > 0)) and not missing(c)
  if typeable then
    local digit = ch >= 48 and ch <= 57
    local dot = ch == 46 and (c.kind == "pos" or c.kind == "sections" or c.dotted)
    local minus = ch == 45 and c.signed and (editBuf or "") == ""
    if digit or dot or minus then
      editBuf = (editBuf or "") .. string.char(ch)
      speak(minus and "minus" or string.char(ch))
      return
    end
    if editBuf then
      if ch == K.BACK then
        editBuf = editBuf:sub(1, -2)
        speak(editBuf == "" and "blank" or editBuf)
        return
      end
      if ch == K.ESC then editBuf = nil; speak("Cancelled, " .. valueText(c)) return end
      -- Any other key applies the typed value. Tab also moves on.
      local msg = commitTyping(c)
      if ch ~= K.TAB then speak(msg) return end
      pre = msg .. ". "
    elseif (ch == K.ENTER or ch == K.LF) and c.kind ~= "sections" then
      editBuf = ""
      speak("Typing")
      return
    end
  end

  if ch == K.TAB then
    local group = moveFocus(shift)
    speak(pre .. group .. announceText(focusCtrl))
    return
  end
  if ch == K.ESC then quit = true return end
  if ch == K.F2 then speak(summary()) return end
  if ch == K.F3 then togglePreview() return end
  if ch == K.F5 then
    stopPreview(true) -- the preview moves the time selection the loop is read from
    local msg = detectSource()
    selectTracks(1)
    speak(src and (msg .. " " .. valueText(controls[1]) .. ".") or msg)
    return
  end

  local letter = cmd and cmdLetter(ch)
  if letter and EDIT_LETTERS[letter] then
    if c.scope == "sections" then sectionsEdit(letter)
    elseif c.scope == "tracks" then tracksEdit(letter) end
    return
  end

  local miss = missing(c)
  if miss then speak(miss) return end
  if c.kind == "num" then numKey(c, ch, shift)
  elseif c.kind == "pos" then posKey(c, ch, shift)
  elseif c.kind == "choice" then choiceKey(c, ch)
  elseif c.kind == "check" then checkKey(c, ch)
  elseif c.kind == "sections" then sectionsKey(ch, shift, cmd)
  elseif c.kind == "tracks" then tracksKey(ch, shift)
  elseif c.kind == "button" and (ch == K.ENTER or ch == K.SPACE) then
    if c.action(c, wasArmed == c) then armedFor = c end
  end
end

----------------------------------------------------------------------------
-- Drawing, for sighted helpers. Everything is also spoken.
----------------------------------------------------------------------------
local ROW = 22
local rows = {}

local function draw()
  gfx.set(0.12, 0.12, 0.14, 1)
  gfx.rect(0, 0, gfx.w, gfx.h, 1)
  gfx.setfont(1, "Arial", 15)
  rows = {}
  local y, lastGroup = 8, nil
  for _, c in ipairs(controls) do
    if c.group and c.group ~= lastGroup then
      gfx.set(0.6, 0.75, 1, 1)
      gfx.x, gfx.y = 10, y
      gfx.drawstr(c.group)
      y = y + ROW
    end
    lastGroup = c.group
    rows[#rows + 1] = { c = c, y = y }
    if c == focusCtrl then
      gfx.set(0.22, 0.42, 0.72, 1)
      gfx.rect(4, y - 3, gfx.w - 8, ROW - 2, 1)
    end
    gfx.set(1, 1, 1, 1)
    gfx.x, gfx.y = c.group and 24 or 10, y
    local v = valueText(c)
    gfx.drawstr(labelOf(c) .. (v ~= "" and (": " .. v) or ""))
    y = y + ROW
  end
  local parts = {}
  for i, s in ipairs(arr) do parts[#parts + 1] = typeLabel(i) .. " (" .. lenCode(s.beats) .. ")" end
  gfx.set(0.7, 0.85, 1, 1)
  gfx.x, gfx.y = 10, y + 8
  gfx.drawstr(string.format("Song %s, %s: %s", lenText(sumBeats()), clock(beatsDur(sumBeats())), table.concat(parts, "  ")))
  gfx.update()
end

----------------------------------------------------------------------------
-- Main
----------------------------------------------------------------------------
local frames, welcome = 0, ""
local dirty, lastW, lastH, lastMouse = true, 0, 0, 0

local function onExit()
  stopPreview(true)
  saveSettings()
  rememberArrangement()
end

local function mainLoop()
  local ch = gfx.getchar()
  if ch < 0 then return end -- window closed
  while ch > 0 do
    handleKey(ch)
    dirty = true
    if quit then break end
    ch = gfx.getchar()
  end
  if quit then gfx.quit() return end -- onExit cleans up
  if preview then updatePreview() end
  if frames < 8 then
    frames = frames + 1
    if frames == 8 then speak(welcome) end -- after the screen reader has announced the window
  end
  local down = gfx.mouse_cap & 1
  if down == 1 and lastMouse == 0 then
    for _, row in ipairs(rows) do
      if gfx.mouse_y >= row.y - 3 and gfx.mouse_y < row.y - 3 + ROW then
        focusCtrl = row.c
        editBuf = nil
        speak(announceText(focusCtrl))
        dirty = true
      end
    end
  end
  lastMouse = down
  if dirty or gfx.w ~= lastW or gfx.h ~= lastH then
    draw()
    dirty, lastW, lastH = false, gfx.w, gfx.h
  end
  r.defer(mainLoop)
end

if not r.osara_outputMessage then
  r.ShowMessageBox("OSARA isn't installed, so " .. TITLE .. " can't speak.", TITLE, 0)
end

loadSettings()
local msg = detectSource()
loadArrangement()
welcome = msg .. " " .. announceText(focusCtrl)
r.atexit(onExit)
gfx.init(TITLE, 760, 460)
mainLoop()
