local MAJOR_VERSION = "LibGetFrame-1.0"
local MINOR_VERSION = 74
if not LibStub then
  error(MAJOR_VERSION .. " requires LibStub.")
end
local lib = LibStub:NewLibrary(MAJOR_VERSION, MINOR_VERSION)
if not lib then
  return
end

lib.callbacks = lib.callbacks or LibStub("CallbackHandler-1.0"):New(lib)
local callbacks = lib.callbacks

local GetPlayerInfoByGUID, UnitExists, UnitIsUnit, SecureButton_GetUnit, IsAddOnLoaded  =
  GetPlayerInfoByGUID, UnitExists, UnitIsUnit, SecureButton_GetUnit, IsAddOnLoaded
local tinsert, CopyTable, max, wipe = tinsert, CopyTable, math.max, wipe

-- C_Timer mimik
local C_Timer
do
  local Timer = {}
  C_Timer = Timer

  local timers = {}
  local timerCount = 0

  local frame = CreateFrame("Frame")
  frame:Hide()

  local function OnUpdate(self, elapsed)
    for i = timerCount, 1, -1 do
      local t = timers[i]
      t.remaining = t.remaining - elapsed
      if t.remaining <= 0 then
        timers[i] = timers[timerCount]
        timers[timerCount] = nil
        timerCount = timerCount - 1

        local cb = t.callback
        t.callback = nil
        cb()
      end
    end

    if timerCount == 0 then
      self:Hide()
    end
  end

  function C_Timer.After(delay, callback)
    timerCount = timerCount + 1
    timers[timerCount] = {
      remaining = max(0.01, delay),
      callback  = callback,
    }

    frame:Show()
  end
  frame:SetScript("OnUpdate", OnUpdate)
end

local function Mixin(object, ...)
	for i = 1, select("#", ...) do
		local mixin = select(i, ...);
		for k, v in pairs(mixin) do
			object[k] = v;
		end
	end
	return object;
end

local maxDepth = 50

local defaultFramePriorities = {
  -- raid frames
  "^Vd1", -- vuhdo
  "^Vd2", -- vuhdo
  "^Vd3", -- vuhdo
  "^Vd4", -- vuhdo
  "^Vd5", -- vuhdo
  "^Vd", -- vuhdo
  "^HealBot_HealUnit", -- healbot
  "^hbPet_HealUnit", -- healbot
  "^HealBot", -- healbot
  "^GridLayout", -- grid
  "^Grid2Layout", -- grid2
  "^NugRaid%d+UnitButton%d+", -- Aptechka
  "^PlexusLayout", -- plexus
  "^ElvUF_Raid%d*Group", -- elv
  "^ElvUF_RaidGroup", -- elv
  "^oUF_bdGrid", -- bdgrid
  "^oUF_.-Raid", -- generic oUF
  "^LimeGroup", -- lime
  "^InvenRaidFrames3Group%dUnitButton", -- InvenRaidFrames3
  "^SUFHeaderraid", -- suf
  "^LUFHeaderraid", -- luf
  "^AshToAshUnit%d+Unit%d+", -- AshToAsh
  "^Cell", -- Cell
  "^XPerl_Raid_Grp", -- xperl
  "^DandersRaidGroup%dHeader$", -- Danders
  "^DandersRaidGroup%dHeaderUnitButton%d+$", -- Danders
  "^DandersFlatRaidHeader$", -- Danders (alternative style name)
  "^DandersFlatRaidHeaderUnitButton%d+$", -- Danders (alternative style name)
  "^DandersRaidFrame", -- Danders
  -- party frames
  "^AleaUI_GroupHeader", -- Alea
  "^SUFHeaderparty", --suf
  "^LUFHeaderparty", --luf
  "^ElvUF_PartyGroup", -- elv
  "^oUF_.-Party", -- generic oUF
  "^PitBull4_Groups_Party", -- pitbull4
  "^XPerl_party%d", -- xperl
  "^DandersPartyHeader$", -- Danders
  "^DandersPartyHeaderUnitButton%d$", -- Danders
  "^DandersFrames_Party", -- Danders
  "^DandersFrames_Player$", -- Danders (used for party frames)
  "^CompactRaid", -- blizz
  "^CompactParty", -- blizz
  "^PartyFrame", -- blizz
  "^PartyMemberFrame", -- blizz
    -- boss frames
  "^ElvUF_Boss%d$", -- elv
  "^SUFHeaderbossUnitButton%d$", -- suf
  "^LUFHeaderbossUnitButton%d$", -- luf
  "^Boss%dTargetFrame$", -- blizz
  "^UUF_Boss%d$", -- unhalted
  -- player frame
  "^InvenUnitFrames_Player$",
  "^SUFUnitplayer$",
  "^LUFUnitplayer$",
  "^PitBull4_Frames_Player$",
  "^ElvUF_Player$",
  "^oUF_.-Player$",
  "^XPerl_Player$",
  "^UUF_Player$",
  "^PlayerFrame$",
}
local getDefaultFramePriorities = function()
  return CopyTable(defaultFramePriorities)
end
lib.getDefaultFramePriorities = getDefaultFramePriorities

local defaultPlayerFrames = {
  "^InvenUnitFrames_Player$",
  "^SUFUnitplayer$",
  "^LUFUnitplayer$",
  "^PitBull4_Frames_Player$",
  "^ElvUF_Player$",
  "^oUF_.-Player$",
  "^oUF_PlayerPlate$",
  "^XPerl_Player$",
  "^UUF_Player$",
  "^PlayerFrame$",
}
local getDefaultPlayerFrames = function()
  return CopyTable(defaultPlayerFrames)
end
lib.getDefaultPlayerFrames = getDefaultPlayerFrames
local defaultTargetFrames = {
  "^InvenUnitFrames_Target$",
  "^SUFUnittarget$",
  "^LUFUnittarget$",
  "^PitBull4_Frames_Target$",
  "^ElvUF_Target$",
  "^oUF_.-Target$",
  "^TargetFrame$",
  "^hbExtra_HealUnit$",
  "^UUF_Target$",
  "^XPerl_Target$"
}
local getDefaultTargetFrames = function()
  return CopyTable(defaultTargetFrames)
end
lib.getDefaultTargetFrames = getDefaultTargetFrames
local defaultTargettargetFrames = {
  "^InvenUnitFrames_TargetTarget$",
  "^SUFUnittargettarget$",
  "^LUFUnittargettarget$",
  "^PitBull4_Frames_Target's target$",
  "^ElvUF_TargetTarget$",
  "^oUF_.-TargetTarget$",
  "^oUF_ToT$",
  "^UUF_TargetTarget$",
  "^TargetTargetFrame$",
  "^XPerl_TargetTarget$",
  "^TargetFrameToT$"
}
local getDefaultTargettargetFrames = function()
  return CopyTable(defaultTargettargetFrames)
end
lib.getDefaultTargettargetFrames = getDefaultTargettargetFrames
local defaultPartyFrames = {
  "^InvenUnitFrames_Party%d",
  "^AleaUI_GroupHeader",
  "^SUFHeaderparty",
  "^LUFHeaderparty",
  "^ElvUF_PartyGroup",
  "^oUF_.-Party",
  "^PitBull4_Groups_Party",
  "^XPerl_party%d",
  "^DandersPartyHeader",
  "^DandersPartyHeaderUnitButton%d$",
  "^DandersFrames_Player$", -- depricated?
  "^DandersFrames_Party", -- depricated?
  "^PartyFrame",
  "^CompactParty",
  "^PartyMemberFrame",
}
local getDefaultPartyFrames = function()
  return CopyTable(defaultPartyFrames)
end
lib.getDefaultPartyFrames = getDefaultPartyFrames
local defaultPartyTargetFrames = {
  "SUFChildpartytarget%d",
  "XPerl_party%dtargetFrame"
}
local getDefaultPartyTargetFrames = function()
  return CopyTable(defaultPartyTargetFrames)
end
lib.getDefaultPartyTargetFrames = getDefaultPartyTargetFrames
local defaultFocusFrames = {
  "^InvenUnitFrames_Focus$",
  "^ElvUF_FocusTarget$",
  "^SUFUnitfocus$",
  "^LUFUnitfocus$",
  "^FocusFrame$",
  "^hbExtra_HealUnit$",
  "^UUF_Focus$",
  "^XPerl_Focus$"
}
local getDefaultFocusFrames = function()
  return CopyTable(defaultFocusFrames)
end
lib.getDefaultFocusFrames = getDefaultFocusFrames
local defaultRaidFrames = {
  "^Vd",
  "^HealBot_HealUnit",
  "^hbPet_HealUnit",
  "^HealBot",
  "^GridLayout",
  "^Grid2Layout",
  "^PlexusLayout",
  "^InvenRaidFrames3Group%dUnitButton",
  "^ElvUF_Raid%d*Group",
  "^ElvUF_RaidGroup",
  "^oUF_.-Raid",
  "^AshToAsh",
  "^Cell",
  "^LimeGroup",
  "^SUFHeaderraid",
  "^LUFHeaderraid",
  "^XPerl_Raid_Grp",
  "^DandersRaidGroup%dHeader$", -- New Danders format
  "^DandersRaidGroup%dHeaderUnitButton%d+$", -- New Danders format
  "^DandersFlatRaidHeader$", -- alternative style name
  "^DandersFlatRaidHeaderUnitButton%d+$", -- alternative style name
  "^DandersRaidFrame", -- depricated
  "^CompactRaid",
  "^RaidPullout",
}
local getDefaultRaidFrames = function()
  return CopyTable(defaultRaidFrames)
end
lib.getDefaultRaidFrames = getDefaultRaidFrames
local defaultBossFrames = {
  "^ElvUF_Boss%d$",
  "^SUFHeaderbossUnitButton%d$",
  "^LUFHeaderbossUnitButton%d$",
  "^UUF_Boss%d$",
  "^Boss%dTargetFrame$",
}
local getDefaultBossFrames = function()
  return CopyTable(defaultBossFrames)
end
lib.getDefaultBossFrames = getDefaultBossFrames

--
local CacheMonitorMixin = {}
function CacheMonitorMixin:Init(makeDiff)
  self.data = {}
  self.cache = {}
  if makeDiff then
    self.makeDiff = makeDiff
    self.added = {}
    self.updated = {}
    self.removed = {}
  end
end
-- fill cache, added, updated
function CacheMonitorMixin:Add(key, ...)
  local args = select("#", ...)
  if args > 1 then
    if self.makeDiff then
      if type(self.data[key]) == "table" then
        for i = 1, args do
          local arg = select(i, ...)
          if self.data[key][i] ~= arg then
            self.updated[key] = self.data[key]
            break
          end
        end
      else
        self.added[key] = true
      end
    end
    self.cache[key] = {...}
  else
    local value = ...
    if self.makeDiff then
      if self.data[key] ~= value then
        if self.data[key] == nil then
          self.added[key] = true
        else
          self.updated[key] = self.data[key]
        end
      end
    end
    self.cache[key] = value
  end
end
function CacheMonitorMixin:CalcRemoved()
  if not self.makeDiff then return end
  for key, value in pairs(self.data) do
    if self.cache[key] == nil then
      self.removed[key] = value
    end
  end
end
function CacheMonitorMixin:WriteCache()
  local tmp = self.data
  self.data = self.cache
  self.cache = tmp
  wipe(self.cache)
end
function CacheMonitorMixin:Reset()
  if self.makeDiff then
    wipe(self.updated)
    wipe(self.removed)
    wipe(self.added)
  end
end
--
local FrameToFrameName = {}   -- frame adress => frame name
local FrameToUnit = {}        -- frame adress => unitToken
Mixin(FrameToFrameName, CacheMonitorMixin)
Mixin(FrameToUnit, CacheMonitorMixin)
FrameToFrameName:Init()
FrameToUnit:Init(true)

local profiling = false
local profileData

local function doNothing()
end

local StartProfiling = doNothing
local StopProfiling = doNothing

local function _StartProfiling(id)
  if not profileData[id] then
    profileData[id] = {}
    profileData[id].count = 1
    profileData[id].start = debugprofilestop()
    profileData[id].elapsed = 0
    profileData[id].spike = 0
    return
  end

  if profileData[id].count == 0 then
    profileData[id].count = 1
    profileData[id].start = debugprofilestop()
  else
    profileData[id].count = profileData[id].count + 1
  end
end

local function _StopProfiling(id)
  profileData[id].count = profileData[id].count - 1
  if profileData[id].count == 0 then
    local elapsed = debugprofilestop() - profileData[id].start
    profileData[id].elapsed = profileData[id].elapsed + elapsed
    if elapsed > profileData[id].spike then
      profileData[id].spike = elapsed
    end
  end
end

function lib.StartProfile()
  if profiling then
    print(MAJOR_VERSION, " (StartProfile) Profiling already started")
    return false
  end
  profiling = true
  profileData = {}
  StartProfiling = _StartProfiling
  StopProfiling = _StopProfiling
end

function lib.StopProfile()
  if not profiling then
    print(MAJOR_VERSION, " (StopProfile) Profiling not running")
    return false
  end
  profiling = false
  StartProfiling = doNothing
  StopProfiling = doNothing
end

function lib.GetProfileData()
  return profileData or {}
end

-- if frame doesn't have a name, try to use the key from it's parent
-- No coroutine or recursive sibling/parent walk. Only complete jobs publish.
local scannerFrame = CreateFrame("Frame")
scannerFrame:Hide()
local Scanner = {
  state = "IDLE", generation = 0, worldEpoch = 0, faults = 0,
  -- Keep a single native multiple-return call below Lua 5.1 C-stack limits.
  limits = { depth = maxDepth, nodes = 65536, children = 6000, references = 131072,
    parentFields = 262144, nameDepth = 50, nameLength = 4096, ops = 128, sliceMS = 1 },
  stats = { requests = 0, started = 0, completed = 0, aborted = 0, retries = 0,
    operations = 0, maxSliceMS = 0, slowSlices = 0, maxCallbackMS = 0,
    callbackErrors = 0, maxNodes = 0, maxReferences = 0 },
  trace = {}, frame = scannerFrame,
}
local function now() return GetTime and GetTime() or 0 end
local function clock() return debugprofilestop and debugprofilestop() end
local function elapsed(start) local finish = clock(); return start and finish and math.max(0, finish - start) or 0 end
local function message(value) return type(value) == "string" and value:sub(1, 200) or type(value) end
function Scanner:Record(kind, detail)
  local index = (self.traceIndex or 0) % 32 + 1
  self.traceIndex = index
  self.trace[index] = { event = kind, detail = detail, generation = self.generation, at = now() }
end
function Scanner:Diagnostics()
  local out = { revision = "2026.12.05.3", state = self.state, generation = self.generation,
    worldEpoch = self.worldEpoch, faults = self.faults, lastComplete = self.lastComplete,
    lastError = self.lastError, pending = self.pending and true or false, superseded = self.superseded }
  for key, value in pairs(self.stats) do out[key] = value end
  return out
end
function Scanner:Context()
  local raid = GetNumRaidMembers and GetNumRaidMembers() or 0
  local party = GetNumPartyMembers and GetNumPartyMembers() or 0
  local values = { tostring(raid), tostring(party) }
  if UnitGUID then
    values[#values + 1] = UnitGUID("player") or ""
    for i = 1, math.min(raid > 0 and raid or party, 40) do
      values[#values + 1] = UnitGUID((raid > 0 and "raid" or "party") .. i) or ""
    end
  end
  return table.concat(values, ":")
end
function Scanner:Request(delay, force)
  if self.disposed or not self:CheckOwner() then return end
  self.stats.requests = self.stats.requests + 1
  local context = self:Context()
  if force or self.context ~= context then
    self.context = context; self.faults = 0; self.warned = nil
    if self.state == "DEGRADED" or self.state == "BACKOFF" then self.state = "IDLE" end
  end
  if self.state == "DEGRADED" then return end
  if self.job or self.state == "COMMITTING" then self.pending = true; return end
  local due = now() + (delay or 0)
  if self.state == "IDLE" then self.state = "DEBOUNCING"; self.due = due
  elseif self.state == "DEBOUNCING" then self.due = math.min(self.due, due) end
  scannerFrame:Show()
end
function Scanner:WorldChanged()
  if self.disposed then return end
  self.worldEpoch = self.worldEpoch + 1; self.generation = self.generation + 1
  self.faults = 0; self.warned = nil; self.pending = nil
  if self.state == "COMMITTING" then self.pending = true; return end
  self.job = nil; self.state = "IDLE"; self:Record("world")
  self:Request(0)
end
function Scanner:Begin()
  self.generation = self.generation + 1
  self.job = { generation = self.generation, epoch = self.worldEpoch,
    stack = { { frame = UIParent, depth = 0, phase = "enter" } },
    visited = {}, names = {}, units = {}, parentIndexes = {}, nodes = 0,
    references = 1, fields = 0, added = {}, updated = {}, removed = {} }
  self.state = "SCANNING"; self.due = nil; self.pending = nil
  self.stats.started = self.stats.started + 1; self:Record("begin")
end
function Scanner:Abort(problem)
  self.stats.aborted = self.stats.aborted + 1
  self.lastError = message(problem); self.faults = self.faults + 1
  self:Record("abort", self.lastError)
  self.job = nil; self.pending = nil
  if self.faults <= 2 then
    self.state = "BACKOFF"; self.due = now() + (self.faults == 1 and 1 or 4)
    self.stats.retries = self.stats.retries + 1
  else
    self.state = "DEGRADED"; self.due = nil; scannerFrame:Hide()
    if not self.warned and DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
      self.warned = true
      pcall(DEFAULT_CHAT_FRAME.AddMessage, DEFAULT_CHAT_FRAME,
        "WeakAuras: unit-frame scan paused after repeated errors. Existing valid frames remain available; inspect LibGetFrame scan diagnostics.")
    end
  end
end
function Scanner:Pop(job)
  job.stack[#job.stack] = nil
end
function Scanner:FinishName(job, resolver, name)
  if name then
    for i = #resolver.keys, 1, -1 do
      name = name .. "." .. resolver.keys[i]
      if #name > self.limits.nameLength then error("LGF name length capacity") end
    end
    job.names[resolver.frame] = name; job.units[resolver.frame] = resolver.unit
  end
  job.resolver = nil; self:Pop(job)
end
function Scanner:NameStep(job)
  local r = job.resolver; local frame = r.current
  if not r.parent then
    if r.seen[frame] or r.depth >= self.limits.nameDepth then error("LGF parent cycle/depth") end
    r.seen[frame] = true; r.depth = r.depth + 1
    local name = frame.GetName and frame:GetName()
    if name then
      if type(name) ~= "string" or #name > self.limits.nameLength then error("LGF invalid frame name") end
      self:FinishName(job, r, name); return
    end
    local parent = frame.GetParent and frame:GetParent()
    if not parent then self:FinishName(job, r); return end
    r.parent = parent
  end
  local parent = r.parent
  local index = job.parentIndexes[parent]
  if not index then index = { byChild = {} }; job.parentIndexes[parent] = index end
  if not index.complete then
    local key, child = next(parent, index.cursor)
    index.cursor = key
    if key == nil then index.complete = true
    else
      job.fields = job.fields + 1
      if job.fields > self.limits.parentFields then error("LGF parent fields capacity") end
      if (type(key) == "string" or type(key) == "number") and
        (type(child) == "table" or type(child) == "userdata") and index.byChild[child] == nil then
        index.byChild[child] = key
      end
    end
    return
  end
  local key = index.byChild[frame]
  if key == nil then self:FinishName(job, r); return end
  -- A Lua parent key may have changed while this job was sliced.
  if parent[key] ~= frame then error("LGF parent field changed") end
  r.keys[#r.keys + 1] = tostring(key); r.current = parent; r.parent = nil
end
function Scanner:ScanStep(job)
  if job.resolver then self:NameStep(job); return end
  local cursor = job.stack[#job.stack]
  if not cursor then self.state = "DIFFING"; job.diffPhase = "new"; return end
  local frame = cursor.frame
  if cursor.phase == "enter" then
    if not frame or cursor.depth >= self.limits.depth or job.visited[frame] then self:Pop(job); return end
    job.visited[frame] = true; job.nodes = job.nodes + 1
    if job.nodes > self.limits.nodes then error("LGF node capacity") end
    self.stats.maxNodes = math.max(self.stats.maxNodes, job.nodes)
    if (frame.IsForbidden and frame:IsForbidden()) or (frame.CanBeAccessedInContext and not frame:CanBeAccessedInContext()) then self:Pop(job); return end
    cursor.kind = frame:GetObjectType(); cursor.phase = "leave"
    if cursor.kind == "Frame" or cursor.kind == "Button" then
      local count = frame.GetNumChildren and frame:GetNumChildren()
      if count and count > self.limits.children then error("LGF child capacity") end
      local children = { frame:GetChildren() }
      if #children > self.limits.children then error("LGF child capacity") end
      job.references = job.references + #children
      if job.references > self.limits.references then error("LGF reference capacity") end
      self.stats.maxReferences = math.max(self.stats.maxReferences, job.references)
      cursor.children = children; cursor.count = #children; cursor.index = 1; cursor.phase = "children"
    end
  elseif cursor.phase == "children" then
    if cursor.index <= cursor.count then
      local child = cursor.children[cursor.index]
      cursor.children[cursor.index] = nil; cursor.index = cursor.index + 1
      if child then job.stack[#job.stack + 1] = { frame = child, depth = cursor.depth + 1, phase = "enter" } end
    else
      job.references = job.references - cursor.count
      cursor.children = nil; cursor.phase = "leave"
    end
  else
    if cursor.kind == "Button" then
      local unit = SecureButton_GetUnit(frame)
      if unit and frame:IsVisible() then
        job.resolver = { frame = frame, current = frame, unit = unit, seen = {}, keys = {}, depth = 0 }
        return
      end
    end
    self:Pop(job)
  end
end
function Scanner:DiffStep(job)
  if job.diffPhase == "new" then
    local frame, unit = next(job.units, job.diffCursor); job.diffCursor = frame
    if frame then
      local previous = FrameToUnit.data[frame]
      if previous == nil then job.added[#job.added + 1] = { frame, unit }
      elseif previous ~= unit then job.updated[#job.updated + 1] = { frame, unit, previous } end
    else job.diffPhase = "old"; job.diffCursor = nil end
  else
    local frame, unit = next(FrameToUnit.data, job.diffCursor); job.diffCursor = frame
    if frame then
      if job.units[frame] == nil then job.removed[#job.removed + 1] = { frame, unit } end
    else self:Commit(job) end
  end
end
function Scanner:Commit(job)
  if self.job ~= job or job.generation ~= self.generation or job.epoch ~= self.worldEpoch then return end
  self.state = "COMMITTING"
  FrameToFrameName.data = job.names; FrameToUnit.data = job.units
  self.lastComplete = now(); self.stats.completed = self.stats.completed + 1
  self.faults = 0; self.lastError = nil
  local started = clock()
  local function fire(event, ...)
    local ok = pcall(callbacks.Fire, callbacks, event, ...)
    if not ok then self.stats.callbackErrors = self.stats.callbackErrors + 1 end
  end
  fire("GETFRAME_REFRESH")
  for _, row in ipairs(job.added) do fire("FRAME_UNIT_ADDED", row[1], row[2]) end
  for _, row in ipairs(job.updated) do fire("FRAME_UNIT_UPDATE", row[1], row[2], row[3]) end
  for _, row in ipairs(job.removed) do fire("FRAME_UNIT_REMOVED", row[1], row[2]) end
  local callbackMS = elapsed(started)
  self.sliceCallbackMS = (self.sliceCallbackMS or 0) + callbackMS
  self.stats.maxCallbackMS = math.max(self.stats.maxCallbackMS, callbackMS)
  self:Record("complete", job.nodes)
  self.job = nil
  if self.disposed then self.state = "DISPOSED"; scannerFrame:Hide(); return end
  local pending = self.pending; self.pending = nil; self.state = "IDLE"; scannerFrame:Hide()
  if pending then self:Request(0.1) end
end
function Scanner:Step()
  if self.disposed or not self:CheckOwner() then return end
  if not self.job then
    if self.state ~= "DEBOUNCING" and self.state ~= "BACKOFF" then scannerFrame:Hide(); return end
    if now() < self.due then return end
    self:Begin()
  end
  local job = self.job; local started = clock(); local ops = 0
  while self.job == job and ops < self.limits.ops do
    if ops > 0 and started and elapsed(started) >= self.limits.sliceMS then break end
    if job.generation ~= self.generation or job.epoch ~= self.worldEpoch then return end
    ops = ops + 1
    self.stats.operations = self.stats.operations + 1
    if self.state == "SCANNING" then self:ScanStep(job)
    elseif self.state == "DIFFING" then self:DiffStep(job)
    else break end
  end
end
function Scanner:Dispose()
  self.disposed = true; self.job = nil; self.pending = nil; self.state = "DISPOSED"
  scannerFrame:SetScript("OnUpdate", nil); scannerFrame:Hide()
  if self.listener and self.listener.UnregisterAllEvents then self.listener:UnregisterAllEvents() end
end
function Scanner:CheckOwner()
  local selected, minor = LibStub:GetLibrary(MAJOR_VERSION, true)
  if selected == lib and minor == MINOR_VERSION then return true end
  self.superseded = minor or "missing"; self:Record("superseded", self.superseded)
  self:Dispose()
  if DEFAULT_CHAT_FRAME and DEFAULT_CHAT_FRAME.AddMessage then
    pcall(DEFAULT_CHAT_FRAME.AddMessage, DEFAULT_CHAT_FRAME,
      "WeakAuras: LibGetFrame scan fix superseded by another library. Check the selected implementation before raid testing.")
  end
  return false
end
scannerFrame:SetScript("OnUpdate", function()
  local started = clock(); Scanner.sliceCallbackMS = 0
  local ok, problem = pcall(Scanner.Step, Scanner)
  local spent = math.max(0, elapsed(started) - Scanner.sliceCallbackMS)
  Scanner.stats.maxSliceMS = math.max(Scanner.stats.maxSliceMS, spent)
  if spent > 2 then Scanner.stats.slowSlices = Scanner.stats.slowSlices + 1 end
  if not ok then Scanner:Abort(problem) end
end)
local function ScanForUnitFrames(noDelay) Scanner:Request(noDelay and 0 or 1) end
function lib.ScanForUnitFrames() Scanner:Request(0, true) end

local function isFrameFiltered(name, ignoredFrames)
  for _, filter in pairs(ignoredFrames) do
    if name:find(filter) then
      return true
    end
  end
  return false
end

local function GetUnitFrames(target, ignoredFrames)
  if not UnitExists(target) then
    if type(target) ~= "string" then
      return
    end
    if target:sub(1, 2) == "0x" then
      target = select(6, GetPlayerInfoByGUID(target)) or target
    end
    if not UnitExists(target) then
      return
    end
  end

  local frames
  for frame, frameName in pairs(FrameToFrameName.data) do
    local unit = SecureButton_GetUnit(frame)
    if unit and UnitIsUnit(unit, target) and not isFrameFiltered(frameName, ignoredFrames) then
      frames = frames or {}
      frames[frame] = frameName
    end
  end
  return frames
end

local function ElvuiWorkaround(frame)
  if IsAddOnLoaded("ElvUI") and frame and frame:GetName() and frame:GetName():find("^ElvUF_") and frame.Health then
    return frame.Health
  else
    return frame
  end
end

local function CellGetUnitFrames(target, frames, framePriorities)
  if not IsAddOnLoaded("Cell") or not Cell.GetUnitFramesForLGF then
    return frames
  end
  return Cell.GetUnitFramesForLGF(target, frames, framePriorities)
end

local defaultOptions = {
  framePriorities = defaultFramePriorities,
  ignorePlayerFrame = true,
  ignoreTargetFrame = true,
  ignoreTargettargetFrame = true,
  ignorePartyFrame = false,
  ignorePartyTargetFrame = true,
  ignoreFocusFrame = true,
  ignoreRaidFrame = false,
  ignoreBossFrame = false,
  playerFrames = defaultPlayerFrames,
  targetFrames = defaultTargetFrames,
  targettargetFrames = defaultTargettargetFrames,
  partyFrames = defaultPartyFrames,
  partyTargetFrames = defaultPartyTargetFrames,
  focusFrames = defaultFocusFrames,
  raidFrames = defaultRaidFrames,
  bossFrames = defaultBossFrames,
  ignoreFrames = {
    "PitBull4_Frames_Target's target's target",
    "ElvUF_PartyGroup%dUnitButton%dTarget",
    "RavenButton",
    "RavenOverlay",
    "AshToAshUnit%d+ShadowGroupHeaderUnitButton%d+",
    "InvenUnitFrames_TargetTargetTarget",
    "CellQuickCastButton",
  },
  skipCellOverrides = false,
  returnAll = false,
}
local getDefaultOptions = function()
  return CopyTable(defaultOptions)
end
lib.getDefaultOptions = getDefaultOptions

local IterateGroupMembers = function(reversed, forceParty)
  local unit = (not forceParty and GetNumRaidMembers() > 0) and 'raid' or 'party'
  local numGroupMembers = unit == 'party' and GetNumPartyMembers() or GetNumRaidMembers()
  local i = reversed and numGroupMembers or (unit == 'party' and 0 or 1)
  return function()
    local ret
    if i == 0 and unit == 'party' then
      ret = 'player'
    elseif i <= numGroupMembers and i > 0 then
      ret = unit .. i
    end
    i = i + (reversed and -1 or 1)
    return ret
  end
end

local unitPetState = {} -- track if unit's pet exists

local saveGetUnitFrame
local function fixGetUnitFrameIntegrity()
  if not Scanner:CheckOwner() then return end
  lib.GetUnitFrame = saveGetUnitFrame
  lib.GetFrame = saveGetUnitFrame
  if WeakAuras and WeakAuras.GetUnitFrame then
    WeakAuras.GetUnitFrame = saveGetUnitFrame
  end
end

local GetFramesCacheListener
local function Init(noDelay)
  GetFramesCacheListener = CreateFrame("Frame")
  Scanner.listener = GetFramesCacheListener
  GetFramesCacheListener:RegisterEvent("PLAYER_REGEN_DISABLED")
  GetFramesCacheListener:RegisterEvent("PLAYER_REGEN_ENABLED")
  GetFramesCacheListener:RegisterEvent("PLAYER_ENTERING_WORLD")
  GetFramesCacheListener:RegisterEvent("RAID_ROSTER_UPDATE")
  GetFramesCacheListener:RegisterEvent("PARTY_MEMBERS_CHANGED")
  GetFramesCacheListener:RegisterEvent("UNIT_PET")
  GetFramesCacheListener:RegisterEvent("INSTANCE_ENCOUNTER_ENGAGE_UNIT")
  GetFramesCacheListener:SetScript("OnEvent", function(self, event, unit, ...)
    if event == "PLAYER_ENTERING_WORLD" then Scanner:WorldChanged() end
    fixGetUnitFrameIntegrity()
    if event == "RAID_ROSTER_UPDATE" or event == "PARTY_MEMBERS_CHANGED" then
      wipe(unitPetState)
      for member in IterateGroupMembers() do
        unitPetState[member] = UnitExists(member .. "pet") and true or nil
      end
    end
    if event == "UNIT_PET" then
      if not (UnitIsUnit("player", unit) or UnitInParty(unit) or UnitInRaid(unit)) then
        return
      end
      -- skip if unit's pet existance has not changed
      local exists = UnitExists(unit .. "pet") and true or nil
      if unitPetState[unit] == exists then
        return
      else
        unitPetState[unit] = exists
      end
    end
    ScanForUnitFrames(false)
  end)
  ScanForUnitFrames(noDelay)
end

function lib.GetUnitFrame(target, opt)
  if type(GetFramesCacheListener) ~= "table" then
    Init(true)
  end
  local defaultOpt
  if not opt then
    opt = {}
    defaultOpt = true
  end
  setmetatable(opt, { __index = defaultOptions })

  if not target then
    return
  end

  local ignoredFrames = CopyTable(opt.ignoreFrames)
  if opt.ignorePlayerFrame then
    for _, v in pairs(opt.playerFrames) do
      tinsert(ignoredFrames, v)
    end
  end
  if opt.ignoreTargetFrame and not (defaultOpt and target == "target") then
    for _, v in pairs(opt.targetFrames) do
      tinsert(ignoredFrames, v)
    end
  end
  if opt.ignoreTargettargetFrame and not (defaultOpt and target == "targettarget") then
    for _, v in pairs(opt.targettargetFrames) do
      tinsert(ignoredFrames, v)
    end
  end
  if opt.ignorePartyFrame then
    for _, v in pairs(opt.partyFrames) do
      tinsert(ignoredFrames, v)
    end
  end
  if opt.ignorePartyTargetFrame then
    for _, v in pairs(opt.partyTargetFrames) do
      tinsert(ignoredFrames, v)
    end
  end
  if opt.ignoreFocusFrame and not (defaultOpt and target == "focus") then
    for _, v in pairs(opt.focusFrames) do
      tinsert(ignoredFrames, v)
    end
  end
  if opt.ignoreRaidFrame then
    for _, v in pairs(opt.raidFrames) do
      tinsert(ignoredFrames, v)
    end
  end
  if opt.ignoreBossFrame then
    for _, v in pairs(opt.bossFrames) do
      tinsert(ignoredFrames, v)
    end
  end

  local frames = GetUnitFrames(target, ignoredFrames)

  if not (opt.ignoreRaidFrame or opt.skipCellOverrides) then
    frames = CellGetUnitFrames(target, frames, opt.framePriorities)
  end

  if not frames then
    return
  end

  if not opt.returnAll then
    for i = 1, #opt.framePriorities do
      for frame, frameName in pairs(frames) do
        if frameName:find(opt.framePriorities[i]) then
          return ElvuiWorkaround(frame)
        end
      end
    end
    local next = next
    return ElvuiWorkaround(next(frames))
  else
    for frame in pairs(frames) do
      frames[frame] = ElvuiWorkaround(frame)
    end
    return frames
  end
end
saveGetUnitFrame = lib.GetUnitFrame
lib.GetFrame = lib.GetUnitFrame
-- A retained LibStub table/marker alone is not proof of the selected implementation.
do
  local expected = lib.GetUnitFrame
  local expectedWorker = scannerFrame:GetScript("OnUpdate")
  lib.MortoizeScanFix = {
    revision = "2026.12.05.3", upstreamMinor = MINOR_VERSION,
    GetDiagnostics = function() return Scanner:Diagnostics() end,
    IsCurrent = function()
      local selected, minor = LibStub:GetLibrary(MAJOR_VERSION, true)
      return selected == lib and minor == MINOR_VERSION and lib.GetUnitFrame == expected
        and lib.GetFrame == expected and scannerFrame:GetScript("OnUpdate") == expectedWorker
        and not Scanner.disposed
    end,
    Dispose = function() Scanner:Dispose() end,
  }
end
 -- compatibility

-- nameplates
function lib.GetUnitNameplate(unit)
  if not unit then
    return
  end
  local nameplate = C_NamePlate.GetNamePlateForUnit(unit)
  if nameplate then
    -- credit to Exality for https://wago.io/explosiveorbs
    if nameplate.UnitFrame and nameplate.UnitFrame.Health then
      -- ElvUI Bunny
      return nameplate.UnitFrame.Health:IsShown() and nameplate.UnitFrame.Health
          or nameplate.UnitFrame.Name:IsShown() and nameplate.UnitFrame.Name
          or nameplate

    elseif nameplate.unitFrame and nameplate.unitFrame.Health then
      -- ElvUI Crum
      return nameplate.unitFrame.Health:IsShown() and nameplate.unitFrame.Health
          or nameplate.unitFrame.Name and nameplate.unitFrame.Name:IsShown() and nameplate.unitFrame.Name
          or nameplate

    elseif nameplate.unitFramePlater and nameplate.unitFramePlater.healthBar then
      -- Plater
      -- fallback to default nameplate in case plater is not on screen and uses blizzard default (module disabled, force-blizzard functionality)
      return nameplate.unitFramePlater.PlaterOnScreen
          and nameplate.unitFramePlater.healthBar
          and nameplate.unitFramePlater.healthBar:IsShown() and nameplate.unitFramePlater.healthBar
          or (nameplate.UnitFrame and nameplate.UnitFrame.healthBar and nameplate.UnitFrame.healthBar:IsShown() and nameplate.UnitFrame.healthBar)
          or nameplate

    elseif nameplate.kui and nameplate.kui.HealthBar then
      -- KuiNameplates
      return nameplate.kui.HealthBar:IsShown() and nameplate.kui.HealthBar
          or nameplate

    elseif nameplate.extended and nameplate.extended.visual and nameplate.extended.visual.healthbar then
      -- TidyPlates
      return nameplate.extended.visual.healthbar:IsShown() and nameplate.extended.visual.healthbar
          or nameplate

    elseif nameplate.TPFrame and nameplate.TPFrame.visual and nameplate.TPFrame.visual.healthbar then
      -- Threat Plates
      return nameplate.TPFrame.visual.healthbar:IsShown() and nameplate.TPFrame.visual.healthbar
          or nameplate

    elseif nameplate.ouf and nameplate.ouf.Health then
      -- bdNameplates
      return nameplate.ouf.Health:IsShown() and nameplate.ouf.Health
          or nameplate

    elseif nameplate.slab
        and nameplate.slab.components
        and nameplate.slab.components.healthBar
        and nameplate.slab.components.healthBar.frame then
      -- Slab
      return nameplate.slab.components.healthBar.frame:IsShown() and nameplate.slab.components.healthBar.frame
          or nameplate

    elseif nameplate.UnitFrame and nameplate.UnitFrame.healthBar then
      -- default
      return nameplate.UnitFrame.healthBar:IsShown() and nameplate.UnitFrame.healthBar
          or nameplate

    else
      return nameplate
    end
  end
end
