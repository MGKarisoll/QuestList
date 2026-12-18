-- QuestList: a movable window listing the quests in your quest log,
-- replacing the default on-screen quest tracker.
local ADDON_NAME, ns = ...
local L = ns.L -- localized strings (Locales.lua)

-- Chat message with the addon's colored prefix.
local function Say(text)
    print("|cff33ff99QuestList|r: " .. text)
end

local DEFAULTS = {
    shown = true,
    replaceTracker = true, -- hide the default on-screen quest tracker
    -- Default spot: right side of the screen, below the minimap,
    -- where the default quest tracker sits.
    point = { "TOPRIGHT", "TOPRIGHT", -40, -240 },
    width = 300,
    height = 400,
    collapsed = {}, -- [headerTitle] = true for zones collapsed in our window
    collapsedQuests = {}, -- [questID or title] = true for quests with objectives hidden
    minimized = false,    -- whole list collapsed down to the "Quests" heading
    minimap = { hide = false, angle = 225 }, -- angle in degrees around the minimap
    showObjectives = true, -- objective lines under each quest
    showLevels = true,     -- "[12]" before quest titles
    trackedOnly = false,   -- only list quests tracked on the objective tracker
    sortZones = true,      -- location/event/profession ordering (off = quest log order)
    locked = false,        -- window can't be moved or resized
}

local ROW_HEIGHT = 16
local MIN_WIDTH, MIN_HEIGHT = 200, 150
local MAX_WIDTH, MAX_HEIGHT = 800, 1000

local db
local frame, scrollChild
local rows = {}
local Refresh -- forward declaration (used by row click handlers)
local ToggleSettings -- forward declaration (used by the minimap button)
local SyncSettings   -- forward declaration: refresh settings checkboxes if open
local UpdateScrollBar -- forward declaration (used by Refresh)
local ApplyMinimized  -- forward declaration (used by the window's +/- icon)

-- The window holds secure item buttons, so the game won't let us hide,
-- move or resize it during combat. Returns true (and says so) if blocked.
local function BlockedByCombat()
    if InCombatLockdown() then
        Say(L.COMBAT_BLOCKED)
        return true
    end
end

---------------------------------------------------------------------------
-- Saved variables
---------------------------------------------------------------------------
local function InitDB()
    QuestListDB = QuestListDB or {}
    for k, v in pairs(DEFAULTS) do
        if QuestListDB[k] == nil then
            QuestListDB[k] = type(v) == "table" and CopyTable(v) or v
        end
    end
    db = QuestListDB
end

local function SavePosition()
    local point, _, relPoint, x, y = frame:GetPoint(1)
    db.point = { point, relPoint, x, y }
end

---------------------------------------------------------------------------
-- Quest API compatibility
-- WoW Forever runs on the modern client, so C_QuestLog should exist, but we
-- fall back to the legacy Classic globals just in case.
---------------------------------------------------------------------------
local Q = {}
local HAS_MODERN = C_QuestLog and C_QuestLog.GetInfo ~= nil

if HAS_MODERN then
    function Q.NumEntries()
        local numEntries, numQuests = C_QuestLog.GetNumQuestLogEntries()
        return numEntries, numQuests
    end
    -- Returns title, level, isHeader, isHidden, isComplete, questID
    function Q.Get(i)
        local info = C_QuestLog.GetInfo(i)
        if not info then return end
        local complete = not info.isHeader and C_QuestLog.IsComplete(info.questID)
        return info.title, info.level, info.isHeader, info.isHidden, complete, info.questID
    end
    function Q.IsWatched(i, questID)
        return C_QuestLog.GetQuestWatchType(questID) ~= nil
    end
    function Q.Watch(i, questID) C_QuestLog.AddQuestWatch(questID) end
    function Q.Unwatch(i, questID) C_QuestLog.RemoveQuestWatch(questID) end
    -- Returns a list of { text = string, finished = bool }
    function Q.Objectives(i, questID)
        local list = {}
        local objectives = questID and C_QuestLog.GetQuestObjectives(questID)
        if objectives then
            for _, obj in ipairs(objectives) do
                if obj.text and obj.text ~= "" then
                    list[#list + 1] = { text = obj.text, finished = obj.finished }
                end
            end
        end
        return list
    end
else
    function Q.NumEntries()
        return GetNumQuestLogEntries()
    end
    function Q.Get(i)
        local title, level, _, isHeader, _, isComplete, _, questID = GetQuestLogTitle(i)
        return title, level, isHeader, false, isComplete == 1 or isComplete == true, questID
    end
    function Q.IsWatched(i) return IsQuestWatched(i) end
    function Q.Watch(i) AddQuestWatch(i) end
    function Q.Unwatch(i) RemoveQuestWatch(i) end
    function Q.Objectives(i)
        local list = {}
        for j = 1, GetNumQuestLeaderBoards(i) or 0 do
            local text, _, finished = GetQuestLogLeaderBoard(j, i)
            if text and text ~= "" then
                list[#list + 1] = { text = text, finished = finished and true or false }
            end
        end
        return list
    end
end

-- Open a quest in the game's quest log. Tries the modern map-based quest log
-- first, then the Classic-style quest log window.
function Q.Open(i, questID)
    if questID and QuestMapFrame_OpenToQuestDetails then
        QuestMapFrame_OpenToQuestDetails(questID)
    elseif QuestLog_OpenToQuest then
        QuestLog_OpenToQuest(i)
    elseif QuestLogFrame then
        if SelectQuestLogEntry then SelectQuestLogEntry(i) end
        ShowUIPanel(QuestLogFrame)
        if QuestLog_Update then QuestLog_Update() end
    end
end

-- Usable quest item, if any: returns { link, texture, charges } or nil.
-- Items are hidden once the quest is complete unless the game says otherwise.
function Q.Item(i, isComplete)
    if not GetQuestLogSpecialItemInfo then return end
    local link, texture, charges, showWhenComplete = GetQuestLogSpecialItemInfo(i)
    if not link then return end
    if isComplete and not showWhenComplete then return end
    return { link = link, texture = texture, charges = charges }
end

function Q.ItemCooldown(i)
    if GetQuestLogSpecialItemCooldown then
        return GetQuestLogSpecialItemCooldown(i)
    end
end

---------------------------------------------------------------------------
-- Quest data
---------------------------------------------------------------------------
-- Difficulty color as a "|cffRRGGBB" prefix, matching the default quest log:
-- red (far above you), orange, yellow (your level), green, grey (trivial).
local function DifficultyColorCode(level)
    if not level or level <= 0 then return "|cffffd100" end
    local c
    if GetQuestDifficultyColor then
        c = GetQuestDifficultyColor(level)
    else
        local diff = level - UnitLevel("player")
        local greenRange = GetQuestGreenRange and GetQuestGreenRange() or 8
        if diff >= 5 then c = { r = 1.00, g = 0.10, b = 0.10 }
        elseif diff >= 3 then c = { r = 1.00, g = 0.50, b = 0.25 }
        elseif diff >= -2 then c = { r = 1.00, g = 1.00, b = 0.00 }
        elseif -diff <= greenRange then c = { r = 0.25, g = 0.75, b = 0.25 }
        else c = { r = 0.50, g = 0.50, b = 0.50 }
        end
    end
    return ("|cff%02x%02x%02x"):format(
        math.floor(c.r * 255 + 0.5), math.floor(c.g * 255 + 0.5), math.floor(c.b * 255 + 0.5))
end

---------------------------------------------------------------------------
-- Header classification (for sorting)
-- Quest log headers are zone names, event names ("Seasonal", holidays),
-- profession names, class names, and so on.
---------------------------------------------------------------------------
local CATEGORY_LOCATION, CATEGORY_EVENT, CATEGORY_PROFESSION, CATEGORY_OTHER = 1, 2, 3, 4

local GetSpellNameCompat = (C_Spell and C_Spell.GetSpellName) or function(id)
    return GetSpellInfo and (GetSpellInfo(id)) or nil
end

-- Profession names: English, plus the client's localized names read from
-- each profession's spell.
local professionNames = {}
do
    for _, name in ipairs({
        "Alchemy", "Blacksmithing", "Enchanting", "Engineering", "Herbalism",
        "Inscription", "Jewelcrafting", "Leatherworking", "Mining", "Skinning",
        "Tailoring", "Cooking", "First Aid", "Fishing", "Archaeology",
    }) do
        professionNames[name] = true
    end
    for _, spellID in ipairs({
        2259, 2018, 7411, 4036, 2366, 45357, 25229, 2108, 2575, 8613,
        3908, 2550, 3273, 7620, 78670,
    }) do
        local name = GetSpellNameCompat(spellID)
        if name then professionNames[name] = true end
    end
end

-- Event names: English holiday/seasonal headers, plus holidays the in-game
-- calendar says are running today (localized).
local eventNames = {}
for _, name in ipairs({
    "Seasonal", "Lunar Festival", "Love is in the Air", "Noblegarden",
    "Children's Week", "Midsummer Fire Festival", "Harvest Festival",
    "Hallow's End", "Brewfest", "Pilgrim's Bounty", "Day of the Dead",
    "Feast of Winter Veil", "Darkmoon Faire", "Pirates' Day",
}) do
    eventNames[name] = true
end

local function RefreshCalendarEvents()
    if not (C_Calendar and C_Calendar.GetNumDayEvents and C_DateAndTime) then return end
    pcall(function()
        local today = C_DateAndTime.GetCurrentCalendarTime()
        for i = 1, C_Calendar.GetNumDayEvents(0, today.monthDay) do
            local ev = C_Calendar.GetDayEvent(0, today.monthDay, i)
            if ev and ev.calendarType == "HOLIDAY" and ev.title then
                eventNames[ev.title] = true
            end
        end
    end)
end

-- Zone names -> map IDs, built once from the world map data.
local zoneMapIDs
local function GetZoneMapIDs()
    if zoneMapIDs then return zoneMapIDs end
    zoneMapIDs = {}
    if not (C_Map and C_Map.GetMapChildrenInfo) then return zoneMapIDs end
    local zoneType = Enum and Enum.UIMapType and Enum.UIMapType.Zone or 3
    -- 946 = Cosmic map (modern), 947 = Azeroth (Classic-era clients).
    for _, root in ipairs({ 946, 947 }) do
        local children = C_Map.GetMapChildrenInfo(root, nil, true)
        if children and #children > 0 then
            for _, info in ipairs(children) do
                local existing = zoneMapIDs[info.name]
                -- Prefer real zones over dungeons/subzones with the same name.
                if not existing or (info.mapType == zoneType and existing.mapType ~= zoneType) then
                    zoneMapIDs[info.name] = { mapID = info.mapID, mapType = info.mapType }
                end
            end
            break
        end
    end
    return zoneMapIDs
end

-- The zone the player is in (climbing up from caves/subzone maps).
local function GetPlayerZone()
    if not (C_Map and C_Map.GetBestMapForUnit) then return end
    local mapID = C_Map.GetBestMapForUnit("player")
    local zoneType = Enum and Enum.UIMapType and Enum.UIMapType.Zone or 3
    local playerMapID = mapID
    while mapID do
        local info = C_Map.GetMapInfo(mapID)
        if not info then break end
        if info.mapType <= zoneType then return mapID, info.name, playerMapID end
        mapID = info.parentMapID
    end
    return playerMapID, nil, playerMapID
end

-- World position (continentID, x, y) of a point on a map.
local function WorldPos(mapID, x, y)
    if not (C_Map and C_Map.GetWorldPosFromMapPos and CreateVector2D) then return end
    local ok, continentID, pos = pcall(C_Map.GetWorldPosFromMapPos, mapID, CreateVector2D(x, y))
    if ok and continentID and pos then
        local wx, wy = pos:GetXY()
        return continentID, wx, wy
    end
end

local function GetPlayerWorldPos(playerMapID)
    if not (playerMapID and C_Map.GetPlayerMapPosition) then return end
    local pos = C_Map.GetPlayerMapPosition(playerMapID, "player")
    if not pos then return end -- e.g. inside instances
    return WorldPos(playerMapID, pos:GetXY())
end

-- Returns category and a distance (lower = nearer) for a header.
local function ClassifyHeader(title, player)
    if not title then return CATEGORY_OTHER, math.huge end
    if player.zoneNames[title] then return CATEGORY_LOCATION, -1 end -- current zone on top
    if eventNames[title] then return CATEGORY_EVENT, 0 end
    if professionNames[title] then return CATEGORY_PROFESSION, 0 end

    local zones = GetZoneMapIDs()
    local zone = zones[title]
    if zone then
        local distance = math.huge
        if player.continentID then
            local continentID, x, y = WorldPos(zone.mapID, 0.5, 0.5)
            if continentID == player.continentID then
                distance = (x - player.x) ^ 2 + (y - player.y) ^ 2
            end
        end
        return CATEGORY_LOCATION, distance
    end
    -- No map data at all: assume unknown headers are places.
    if next(zones) == nil then return CATEGORY_LOCATION, math.huge end
    return CATEGORY_OTHER, 0
end

---------------------------------------------------------------------------
-- Quest list
---------------------------------------------------------------------------
-- Returns a flat list of entries:
-- { text = string, isHeader = bool, logIndex = number?, questID = number? }
-- Zone groups are ordered: current zone, other zones by distance,
-- events, professions, everything else. Quests keep their log order
-- inside each group.
local function CollectQuests()
    -- 1. Read the quest log into groups (one per header).
    local groups = {}
    local group
    for i = 1, Q.NumEntries() do
        local title, level, isHeader, isHidden, isComplete, questID = Q.Get(i)
        if title and not isHidden then
            if isHeader then
                group = { title = title, quests = {}, order = #groups + 1 }
                groups[#groups + 1] = group
            elseif not db.trackedOnly or Q.IsWatched(i, questID) then
                if not group then -- quests before any header
                    group = { quests = {}, order = #groups + 1 }
                    groups[#groups + 1] = group
                end
                group.quests[#group.quests + 1] = {
                    index = i, title = title, level = level,
                    isComplete = isComplete, questID = questID,
                }
            end
        end
    end

    -- Forget collapsed state of quests that have left the log. Skipped when
    -- the log reads as empty (it can, briefly, while the game is loading).
    if #groups > 0 then
        local present = {}
        for _, g in ipairs(groups) do
            for _, q in ipairs(g.quests) do present[q.questID or q.title] = true end
        end
        for key in pairs(db.collapsedQuests) do
            if not present[key] then db.collapsedQuests[key] = nil end
        end
    end

    -- 2. Where is the player?
    local player = { zoneNames = {} }
    local zoneMapID, zoneName, playerMapID = GetPlayerZone()
    if zoneName then player.zoneNames[zoneName] = true end
    for _, name in ipairs({ GetRealZoneText and GetRealZoneText(), GetZoneText and GetZoneText() }) do
        if name and name ~= "" then player.zoneNames[name] = true end
    end
    player.continentID, player.x, player.y = GetPlayerWorldPos(playerMapID or zoneMapID)

    -- Tracked-only mode: drop zones that have no tracked quests.
    if db.trackedOnly then
        local kept = {}
        for _, g in ipairs(groups) do
            if #g.quests > 0 then kept[#kept + 1] = g end
        end
        groups = kept
    end

    -- 3. Sort groups.
    for _, g in ipairs(groups) do
        g.category, g.distance = ClassifyHeader(g.title, player)
    end
    if db.sortZones then
        table.sort(groups, function(a, b)
            if a.category ~= b.category then return a.category < b.category end
            if a.distance ~= b.distance then return a.distance < b.distance end
            return a.order < b.order
        end)
    end

    -- Inside each group: highest level first; equal levels keep log order.
    -- Quests without a level count as 0 and go last.
    for _, g in ipairs(groups) do
        table.sort(g.quests, function(a, b)
            local la, lb = a.level or 0, b.level or 0
            if la ~= lb then return la > lb end
            return a.index < b.index
        end)
    end

    -- 4. Build the rows.
    local entries = {}
    for _, g in ipairs(groups) do
        local header
        if g.title then
            header = {
                isHeader = true,
                headerTitle = g.title,
                collapsed = db.collapsed[g.title] and true or false,
                count = #g.quests,
                completed = 0,
            }
            for _, q in ipairs(g.quests) do
                if q.isComplete then header.completed = header.completed + 1 end
            end
            -- "Zone (1/3)": 1 of 3 complete; green when all are done.
            -- The +/- icon beside it is drawn by the row's toggle button.
            local countColor = (header.count > 0 and header.completed == header.count)
                and "|cff00ff00" or "|cffaaaaaa"
            header.text = ("%s %s(%d/%d)|r"):format(
                g.title, countColor, header.completed, header.count)
            entries[#entries + 1] = header
        end

        if not (header and header.collapsed) then
            for _, q in ipairs(g.quests) do
                local suffix = q.isComplete and (" |cff00ff00(%s)|r"):format(L.COMPLETE) or ""
                local objectives = db.showObjectives and Q.Objectives(q.index, q.questID) or {}
                local questKey = q.questID or q.title
                local questCollapsed = #objectives > 0 and db.collapsedQuests[questKey] and true or false
                -- A collapsed quest shows its objective progress instead: "(1/3)".
                if questCollapsed then
                    local done = 0
                    for _, obj in ipairs(objectives) do
                        if obj.finished then done = done + 1 end
                    end
                    suffix = suffix .. (" |cffaaaaaa(%d/%d)|r"):format(done, #objectives)
                end
                entries[#entries + 1] = {
                    text = db.showLevels
                        and ("%s[%d] %s|r%s"):format(DifficultyColorCode(q.level), q.level or 0, q.title, suffix)
                        or ("%s%s|r%s"):format(DifficultyColorCode(q.level), q.title, suffix),
                    logIndex = q.index,
                    questID = q.questID,
                    questKey = questKey,
                    -- Only quests with objectives get a +/- toggle.
                    hasToggle = #objectives > 0,
                    questCollapsed = questCollapsed,
                    item = Q.Item(q.index, q.isComplete),
                }
                if questCollapsed then objectives = {} end
                for _, obj in ipairs(objectives) do
                    local color = obj.finished and "|cff00ff00" or "|cffaaaaaa"
                    entries[#entries + 1] = {
                        text = ("%s- %s|r"):format(color, obj.text),
                        isObjective = true,
                    }
                end
            end
        end
    end
    return entries
end

---------------------------------------------------------------------------
-- UI
---------------------------------------------------------------------------
local function GetRow(index)
    local row = rows[index]
    if not row then
        row = CreateFrame("Button", nil, scrollChild)
        row:SetHeight(ROW_HEIGHT)
        row:SetPoint("TOPLEFT", 0, -(index - 1) * ROW_HEIGHT)
        row:SetPoint("RIGHT")
        row.text = row:CreateFontString(nil, "OVERLAY", "GameFontHighlightSmall")
        row.text:SetPoint("LEFT", 4, 0)
        row.text:SetPoint("RIGHT", -4, 0)
        row.text:SetJustifyH("LEFT")
        row.text:SetWordWrap(false) -- long lines end in "..." when the window is narrow
        row:SetHighlightTexture("Interface\\QuestFrame\\UI-QuestTitleHighlight", "ADD")

        -- +/- button left of a quest title: show/hide its objectives.
        row.toggle = CreateFrame("Button", nil, row)
        row.toggle:SetSize(12, 12)
        row.toggle:SetPoint("LEFT", 1, 0)
        row.toggle:SetScript("OnClick", function()
            if row.headerTitle then
                db.collapsed[row.headerTitle] = not db.collapsed[row.headerTitle] or nil
            elseif row.questKey then
                db.collapsedQuests[row.questKey] = not db.collapsedQuests[row.questKey] or nil
            end
            Refresh()
        end)
        row:SetScript("OnClick", function(self)
            if self.headerTitle then
                -- Collapse/expand this zone in our window only
                -- (the game's own quest log is left untouched).
                db.collapsed[self.headerTitle] = not db.collapsed[self.headerTitle] or nil
                Refresh()
            elseif self.logIndex then
                if IsShiftKeyDown() then
                    -- Shift-click: toggle the quest on the objective tracker.
                    if Q.IsWatched(self.logIndex, self.questID) then
                        Q.Unwatch(self.logIndex, self.questID)
                    else
                        Q.Watch(self.logIndex, self.questID)
                    end
                else
                    -- Click: open the quest in the quest log.
                    Q.Open(self.logIndex, self.questID)
                end
            end
        end)
        row:SetScript("OnEnter", function(self)
            if not self.logIndex then return end
            GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
            GameTooltip:AddLine(self.text:GetText())
            GameTooltip:AddLine(L.TIP_QUEST_OPEN, 0.8, 0.8, 0.8)
            GameTooltip:AddLine(L.TIP_QUEST_TRACK, 0.8, 0.8, 0.8)
            GameTooltip:Show()
        end)
        row:SetScript("OnLeave", function() GameTooltip:Hide() end)
        rows[index] = row
    end
    return row
end

---------------------------------------------------------------------------
-- Quest item buttons
-- These are secure buttons (they use items), so the game only lets us
-- create, move, show or hide them out of combat. Changes during combat
-- are queued and applied when combat ends.
---------------------------------------------------------------------------
local ITEM_BUTTON_SIZE = 18
local itemButtons = {}
local pendingItemEntries -- latest entries waiting for combat to end
local itemRegenFrame = CreateFrame("Frame")

local function UpdateItemCooldown(b)
    if not b.logIndex then return end
    local start, duration, enable = Q.ItemCooldown(b.logIndex)
    if start and duration then
        if CooldownFrame_Set then
            CooldownFrame_Set(b.cooldown, start, duration, enable)
        else
            b.cooldown:SetCooldown(start, duration)
        end
    else
        b.cooldown:Clear()
    end
end

local function GetItemButton(index)
    local b = itemButtons[index]
    if b then return b end

    b = CreateFrame("Button", "QuestListItemButton" .. index, scrollChild, "SecureActionButtonTemplate")
    b:SetSize(ITEM_BUTTON_SIZE, ITEM_BUTTON_SIZE)
    b:SetFrameLevel(scrollChild:GetFrameLevel() + 5)
    -- Newer clients may fire secure actions on key/mouse down.
    local useKeyDown = C_CVar and C_CVar.GetCVarBool and C_CVar.GetCVarBool("ActionButtonUseKeyDown")
    b:RegisterForClicks(useKeyDown and "AnyDown" or "AnyUp")
    b:SetAttribute("type", "item")

    b.icon = b:CreateTexture(nil, "ARTWORK")
    b.icon:SetAllPoints()
    b.icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)
    b:SetHighlightTexture("Interface\\Buttons\\ButtonHilight-Square", "ADD")
    b:SetPushedTexture("Interface\\Buttons\\UI-Quickslot-Depress")

    b.count = b:CreateFontString(nil, "OVERLAY", "NumberFontNormalSmall")
    b.count:SetPoint("BOTTOMRIGHT", 1, -1)

    b.cooldown = CreateFrame("Cooldown", nil, b, "CooldownFrameTemplate")
    b.cooldown:SetAllPoints()

    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        if GameTooltip.SetQuestLogSpecialItem then
            GameTooltip:SetQuestLogSpecialItem(self.logIndex)
        else
            GameTooltip:SetHyperlink(self.itemLink)
        end
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)

    itemButtons[index] = b
    return b
end

local function UpdateItemButtons(entries)
    if InCombatLockdown() then
        pendingItemEntries = entries
        itemRegenFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    pendingItemEntries = nil

    local used = 0
    for rowIndex, entry in ipairs(entries) do
        if entry.item then
            used = used + 1
            local b = GetItemButton(used)
            b.logIndex = entry.logIndex
            b.itemLink = entry.item.link
            b:SetAttribute("item", entry.item.link)
            b.icon:SetTexture(entry.item.texture)
            b.count:SetText((entry.item.charges or 0) > 1 and entry.item.charges or "")
            b:ClearAllPoints()
            b:SetPoint("RIGHT", scrollChild, "TOPRIGHT", -2, -(rowIndex - 0.5) * ROW_HEIGHT)
            b:Show()
            UpdateItemCooldown(b)
        end
    end
    for i = used + 1, #itemButtons do
        itemButtons[i]:Hide()
        itemButtons[i].logIndex = nil
    end
end

itemRegenFrame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    if pendingItemEntries then UpdateItemButtons(pendingItemEntries) end
end)

local function UpdateAllItemCooldowns()
    for _, b in ipairs(itemButtons) do
        if b:IsShown() then UpdateItemCooldown(b) end
    end
end

function Refresh()
    if not frame or not frame:IsShown() then return end

    local entries = CollectQuests()
    UpdateItemButtons(entries)
    for i, entry in ipairs(entries) do
        local row = GetRow(i)
        row.questID = entry.questID
        row.logIndex = entry.logIndex
        row.headerTitle = entry.headerTitle
        row.questKey = entry.questKey
        -- Indents: zone icon 1, zone text 16; quest icon 13, quest text 28;
        -- objectives 40.
        if entry.isHeader or entry.hasToggle then
            local collapsed = entry.isHeader and entry.collapsed or entry.questCollapsed
            row.toggle:SetNormalTexture(collapsed and "Interface\\Buttons\\UI-PlusButton-Up"
                or "Interface\\Buttons\\UI-MinusButton-Up")
            row.toggle:SetHighlightTexture("Interface\\Buttons\\UI-PlusButton-Hilight", "ADD")
            row.toggle:SetPoint("LEFT", entry.isHeader and 1 or 13, 0)
            row.toggle:Show()
        else
            row.toggle:Hide()
        end
        row.text:SetText(entry.text)
        row.text:SetFontObject(entry.isHeader and "GameFontNormal" or "GameFontHighlightSmall")
        row.text:SetPoint("LEFT", entry.isHeader and 16 or entry.isObjective and 40 or 28, 0)
        -- Leave room on the right for the item button.
        row.text:SetPoint("RIGHT", entry.item and -(ITEM_BUTTON_SIZE + 6) or -4, 0)
        row:Show()
    end
    for i = #entries + 1, #rows do
        rows[i]:Hide()
    end

    scrollChild:SetHeight(math.max(#entries * ROW_HEIGHT, 1))
    UpdateScrollBar()
    local numQuests = select(2, Q.NumEntries()) or 0
    frame.TitleText:SetText(("%s (%d)"):format(L.TITLE, numQuests))
end

-- Show the scrollbar only when the list is taller than the window.
function UpdateScrollBar()
    if not frame or not frame.scrollBar then return end
    local needed = scrollChild:GetHeight() > frame.scroll:GetHeight() + 1
    frame.scrollBar:SetShown(needed)
    if not needed then frame.scroll:SetVerticalScroll(0) end
end

local HOVER_BG_ALPHA = 0.35

-- Show the list or collapse it to the heading, per db.minimized.
-- Hiding the list hides secure item buttons, which isn't allowed in
-- combat; if that happens (e.g. /reload mid-fight) it waits for combat to end.
local minimizeRegenFrame = CreateFrame("Frame")
function ApplyMinimized()
    if not frame then return end
    if InCombatLockdown() then
        minimizeRegenFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    frame.scroll:SetShown(not db.minimized)
    frame.minButton:SetNormalTexture(db.minimized and "Interface\\Buttons\\UI-PlusButton-Up"
        or "Interface\\Buttons\\UI-MinusButton-Up")
    -- The hover background covers just the heading when minimized.
    frame.bg:ClearAllPoints()
    frame.bg:SetAllPoints(db.minimized and frame.titleBar or frame)
    frame.hoverDirty = true
end
minimizeRegenFrame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    ApplyMinimized()
end)

local function CreateMainFrame()
    -- A bare frame with no border or background, like the default tracker.
    -- The frame itself ignores the mouse so clicks on empty space go through
    -- to the game world; only the title bar, rows and controls take clicks.
    frame = CreateFrame("Frame", "QuestListFrame", UIParent)
    frame:SetSize(db.width, db.height)
    local p = db.point
    frame:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    frame:SetClampedToScreen(true)
    frame:SetMovable(true)
    frame:SetScript("OnShow", function()
        db.shown = true
        Refresh()
        if SyncSettings then SyncSettings() end
    end)
    frame:SetScript("OnHide", function()
        db.shown = false
        if SyncSettings then SyncSettings() end
    end)

    -- Faint background, shown only while the mouse is over the window.
    frame.bg = frame:CreateTexture(nil, "BACKGROUND")
    frame.bg:SetAllPoints()
    frame.bg:SetColorTexture(0, 0, 0, 1)
    frame.bg:SetAlpha(0)

    -- Title bar: drag handle with the "Quests (n)" heading.
    local titleBar = CreateFrame("Button", nil, frame)
    titleBar:SetPoint("TOPLEFT")
    titleBar:SetPoint("TOPRIGHT")
    titleBar:SetHeight(20)
    titleBar:RegisterForDrag("LeftButton")
    titleBar:SetScript("OnDragStart", function()
        if not db.locked and not BlockedByCombat() then frame:StartMoving() end
    end)
    titleBar:SetScript("OnDragStop", function(self)
        self.dragStopTime = GetTime()
        if InCombatLockdown() then return end
        frame:StopMovingOrSizing()
        SavePosition()
    end)
    -- Slightly larger heading font where the client has it.
    local titleFont = _G.GameFontNormalMed2 and "GameFontNormalMed2" or "GameFontNormal"
    frame.TitleText = titleBar:CreateFontString(nil, "OVERLAY", titleFont)
    frame.TitleText:SetPoint("LEFT", 16, 0)
    frame.TitleText:SetText(L.TITLE)
    frame.titleBar = titleBar

    -- +/- icon before the heading: collapse the whole list to the heading.
    local minButton = CreateFrame("Button", nil, titleBar)
    minButton:SetSize(12, 12)
    minButton:SetPoint("LEFT", 1, 0)
    minButton:SetHighlightTexture("Interface\\Buttons\\UI-PlusButton-Hilight", "ADD")
    local function ToggleMinimized()
        -- The list holds secure item buttons, so it can't be hidden in combat.
        if BlockedByCombat() then return end
        db.minimized = not db.minimized
        ApplyMinimized()
    end
    minButton:SetScript("OnClick", ToggleMinimized)
    frame.minButton = minButton

    -- Clicking anywhere on the heading does the same. Releasing the mouse
    -- after dragging the window can also count as a click, so ignore
    -- clicks that come right after a drag.
    titleBar:SetScript("OnClick", function(self)
        if self.dragStopTime and GetTime() - self.dragStopTime < 0.2 then return end
        ToggleMinimized()
    end)

    -- Close button (shown on hover). Escape doesn't close the window: it
    -- replaces the quest tracker, and hiding it in combat would be blocked.
    local close = CreateFrame("Button", nil, frame, "UIPanelCloseButton")
    close:SetSize(22, 22)
    close:SetPoint("TOPRIGHT", 2, 1)
    close:SetFrameLevel(titleBar:GetFrameLevel() + 2)
    close:SetScript("OnClick", function()
        if not BlockedByCombat() then frame:Hide() end
    end)
    frame.closeButton = close

    local scroll = CreateFrame("ScrollFrame", "QuestListScrollFrame", frame, "UIPanelScrollFrameTemplate")
    scroll:SetPoint("TOPLEFT", 0, -22)
    scroll:SetPoint("BOTTOMRIGHT", -18, 4)
    frame.scroll = scroll
    scroll.scrollBarHideable = true -- template hides the bar when nothing to scroll
    frame.scrollBar = scroll.ScrollBar or _G["QuestListScrollFrameScrollBar"]

    scrollChild = CreateFrame("Frame", nil, scroll)
    scrollChild:SetSize(db.width - 18, 1)
    scroll:SetScrollChild(scrollChild)
    scroll:HookScript("OnSizeChanged", UpdateScrollBar)

    -- Resizing: limits, a grip in the bottom-right corner, and saved size.
    frame:SetResizable(true)
    if frame.SetResizeBounds then
        frame:SetResizeBounds(MIN_WIDTH, MIN_HEIGHT, MAX_WIDTH, MAX_HEIGHT)
    else -- older clients
        frame:SetMinResize(MIN_WIDTH, MIN_HEIGHT)
        frame:SetMaxResize(MAX_WIDTH, MAX_HEIGHT)
    end

    local grip = CreateFrame("Button", nil, frame)
    grip:SetSize(16, 16)
    grip:SetPoint("BOTTOMRIGHT", -4, 4)
    grip:SetFrameLevel(frame:GetFrameLevel() + 10)
    grip:SetNormalTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Up")
    grip:SetHighlightTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Highlight")
    grip:SetPushedTexture("Interface\\ChatFrame\\UI-ChatIM-SizeGrabber-Down")
    grip:SetScript("OnMouseDown", function(_, button)
        if button == "LeftButton" and not db.locked and not BlockedByCombat() then
            frame:StartSizing("BOTTOMRIGHT")
        end
    end)
    grip:SetScript("OnMouseUp", function()
        if InCombatLockdown() then return end
        frame:StopMovingOrSizing()
        db.width, db.height = math.floor(frame:GetWidth() + 0.5), math.floor(frame:GetHeight() + 0.5)
        SavePosition() -- sizing can re-anchor the frame
    end)

    frame.grip = grip

    -- Keep the list as wide as the window while resizing.
    frame:SetScript("OnSizeChanged", function(_, width)
        scrollChild:SetWidth(math.max(width - 18, 1))
    end)

    -- Hover: fade in the background and show the controls. Polled because
    -- moving onto a row would otherwise count as leaving the window.
    -- A locked window shows none of this: it stays fully transparent.
    -- (Polling also means toggling the lock takes effect within 0.1s.)
    -- When minimized only the heading counts, and there's no resize grip.
    local hovered, elapsedSince = nil, 0
    frame:SetScript("OnUpdate", function(self, elapsed)
        elapsedSince = elapsedSince + elapsed
        if elapsedSince < 0.1 then return end
        elapsedSince = 0
        if self.hoverDirty then hovered, self.hoverDirty = nil, nil end
        local area = db.minimized and self.titleBar or self
        local over = not db.locked
            and (area:IsMouseOver() or (IsMouseButtonDown("LeftButton") and hovered))
            or false
        if over ~= hovered then
            hovered = over
            self.bg:SetAlpha(over and HOVER_BG_ALPHA or 0)
            self.closeButton:SetShown(over)
            self.grip:SetShown(over and not db.minimized)
        end
    end)
    frame.closeButton:Hide()
    grip:Hide()

    ApplyMinimized()
    frame:SetShown(db.shown)
end

local function ToggleWindow()
    if frame and not BlockedByCombat() then frame:SetShown(not frame:IsShown()) end
end

---------------------------------------------------------------------------
-- Minimap button (no libraries; drag it around the minimap edge)
---------------------------------------------------------------------------
local minimapButton

local function UpdateMinimapButtonPosition()
    local angle = math.rad(db.minimap.angle)
    local radius = (Minimap:GetWidth() / 2) + 5
    minimapButton:ClearAllPoints()
    minimapButton:SetPoint("CENTER", Minimap, "CENTER", math.cos(angle) * radius, math.sin(angle) * radius)
end

local function MinimapButtonOnDragUpdate()
    local mx, my = Minimap:GetCenter()
    local cx, cy = GetCursorPosition()
    local scale = Minimap:GetEffectiveScale()
    cx, cy = cx / scale, cy / scale
    db.minimap.angle = math.deg(math.atan2(cy - my, cx - mx)) % 360
    UpdateMinimapButtonPosition()
end

local function CreateMinimapButton()
    local b = CreateFrame("Button", "QuestListMinimapButton", Minimap)
    b:SetSize(31, 31)
    b:SetFrameStrata("MEDIUM")
    b:SetFrameLevel(8)
    b:RegisterForClicks("LeftButtonUp", "RightButtonUp")
    b:RegisterForDrag("LeftButton")
    b:SetHighlightTexture("Interface\\Minimap\\UI-Minimap-ZoomButton-Highlight")

    local bg = b:CreateTexture(nil, "BACKGROUND")
    bg:SetTexture("Interface\\Minimap\\UI-Minimap-Background")
    bg:SetSize(20, 20)
    bg:SetPoint("TOPLEFT", 7, -5)

    local icon = b:CreateTexture(nil, "ARTWORK")
    icon:SetTexture("Interface\\Icons\\INV_Misc_Book_08")
    icon:SetSize(17, 17)
    icon:SetPoint("TOPLEFT", 7, -6)
    icon:SetTexCoord(0.07, 0.93, 0.07, 0.93)

    local border = b:CreateTexture(nil, "OVERLAY")
    border:SetTexture("Interface\\Minimap\\MiniMap-TrackingBorder")
    border:SetSize(53, 53)
    border:SetPoint("TOPLEFT")

    b:SetScript("OnClick", function(_, button)
        if button == "LeftButton" then
            ToggleWindow()
        elseif button == "RightButton" then
            ToggleSettings()
        end
    end)
    b:SetScript("OnDragStart", function(self)
        self:SetScript("OnUpdate", MinimapButtonOnDragUpdate)
    end)
    b:SetScript("OnDragStop", function(self)
        self:SetScript("OnUpdate", nil)
    end)
    b:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_LEFT")
        GameTooltip:AddLine("QuestList")
        GameTooltip:AddLine(L.TIP_MINIMAP_TOGGLE, 0.8, 0.8, 0.8)
        GameTooltip:AddLine(L.TIP_MINIMAP_SETTINGS, 0.8, 0.8, 0.8)
        GameTooltip:AddLine(L.TIP_MINIMAP_DRAG, 0.8, 0.8, 0.8)
        GameTooltip:Show()
    end)
    b:SetScript("OnLeave", function() GameTooltip:Hide() end)

    minimapButton = b
    UpdateMinimapButtonPosition()
    b:SetShown(not db.minimap.hide)
end

---------------------------------------------------------------------------
-- Default quest tracker replacement
-- The tracker has different names across client versions, so we handle
-- whichever ones exist. It can hold secure item buttons, which can't be
-- shown/hidden in combat, so changes made in combat wait until it ends.
---------------------------------------------------------------------------
local hookedTrackers = {}
local trackerUpdatePending = false
local regenFrame = CreateFrame("Frame")

local function GetDefaultTrackers()
    local list = {}
    -- Modern client, Classic-era client, Wrath-era client.
    for _, name in ipairs({ "ObjectiveTrackerFrame", "QuestWatchFrame", "WatchFrame" }) do
        local f = _G[name]
        if f and f.Hide then list[#list + 1] = f end
    end
    return list
end

-- restoring = true when the user just turned replacement off, so the
-- default tracker should be shown again right away.
local function ApplyTrackerReplacement(restoring)
    if InCombatLockdown() then
        trackerUpdatePending = restoring and "restore" or true
        regenFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
        return
    end
    for _, tracker in ipairs(GetDefaultTrackers()) do
        if not hookedTrackers[tracker] then
            hookedTrackers[tracker] = true
            -- Blizzard code re-shows the tracker often; hide it again each time.
            tracker:HookScript("OnShow", function(self)
                if db.replaceTracker then
                    if InCombatLockdown() then
                        trackerUpdatePending = true
                        regenFrame:RegisterEvent("PLAYER_REGEN_ENABLED")
                    else
                        self:Hide()
                    end
                end
            end)
        end
        if db.replaceTracker then
            tracker:Hide()
        elseif restoring then
            tracker:Show()
        end
    end
end

regenFrame:SetScript("OnEvent", function(self)
    self:UnregisterEvent("PLAYER_REGEN_ENABLED")
    if trackerUpdatePending then
        local restoring = trackerUpdatePending == "restore"
        trackerUpdatePending = false
        ApplyTrackerReplacement(restoring)
    end
end)

---------------------------------------------------------------------------
-- Settings: shared setters (used by slash commands and the settings window)
---------------------------------------------------------------------------
local function ResetWindow()
    if BlockedByCombat() then return end
    db.point = CopyTable(DEFAULTS.point)
    db.width, db.height = DEFAULTS.width, DEFAULTS.height
    local p = db.point
    frame:ClearAllPoints()
    frame:SetPoint(p[1], UIParent, p[2], p[3], p[4])
    frame:SetSize(db.width, db.height)
    frame:Show()
    Say(L.RESET_DONE)
end

local function SetReplaceTracker(replace)
    db.replaceTracker = replace
    ApplyTrackerReplacement(not replace)
    Say(replace and L.TRACKER_HIDDEN or L.TRACKER_RESTORED)
    SyncSettings()
end

local function SetMinimapShown(show)
    db.minimap.hide = not show
    minimapButton:SetShown(show)
    Say(show and L.MINIMAP_SHOWN or L.MINIMAP_HIDDEN)
    SyncSettings()
end

---------------------------------------------------------------------------
-- Settings window (right-click the minimap button, or /ql settings)
---------------------------------------------------------------------------
local settingsFrame
local settingsChecks = {}

-- Each option: label, current value, and what to do when it's toggled.
-- A setter returning false means the change was refused (e.g. in combat).
local OPTIONS = {
    {
        label = "OPT_SHOW_WINDOW",
        get = function() return frame:IsShown() end,
        set = function(v)
            if BlockedByCombat() then return false end
            frame:SetShown(v)
        end,
    },
    {
        label = "OPT_REPLACE_TRACKER",
        get = function() return db.replaceTracker end,
        set = function(v) SetReplaceTracker(v) end,
    },
    {
        label = "OPT_SHOW_MINIMAP",
        get = function() return not db.minimap.hide end,
        set = function(v) SetMinimapShown(v) end,
    },
    {
        label = "OPT_SHOW_OBJECTIVES",
        get = function() return db.showObjectives end,
        set = function(v) db.showObjectives = v; Refresh() end,
    },
    {
        label = "OPT_SHOW_LEVELS",
        get = function() return db.showLevels end,
        set = function(v) db.showLevels = v; Refresh() end,
    },
    {
        label = "OPT_TRACKED_ONLY",
        get = function() return db.trackedOnly end,
        set = function(v) db.trackedOnly = v; Refresh() end,
    },
    {
        label = "OPT_SORT_ZONES",
        get = function() return db.sortZones end,
        set = function(v) db.sortZones = v; Refresh() end,
    },
    {
        label = "OPT_LOCK_WINDOW",
        get = function() return db.locked end,
        set = function(v) db.locked = v end,
    },
}

function SyncSettings()
    if not (settingsFrame and settingsFrame:IsShown()) then return end
    for _, check in ipairs(settingsChecks) do
        check:SetChecked(check.option.get() and true or false)
    end
end

local function CreateSettingsFrame()
    local f = CreateFrame("Frame", "QuestListSettingsFrame", UIParent, "BasicFrameTemplateWithInset")
    f:SetSize(320, 90 + #OPTIONS * 26)
    f:SetPoint("CENTER")
    f:SetFrameStrata("DIALOG")
    f:SetClampedToScreen(true)
    f:SetMovable(true)
    f:EnableMouse(true)
    f:RegisterForDrag("LeftButton")
    f:SetScript("OnDragStart", f.StartMoving)
    f:SetScript("OnDragStop", f.StopMovingOrSizing)
    f:SetScript("OnShow", SyncSettings)
    if f.TitleText then f.TitleText:SetText(L.SETTINGS_TITLE) end
    tinsert(UISpecialFrames, f:GetName()) -- close with Escape

    for i, option in ipairs(OPTIONS) do
        local check = CreateFrame("CheckButton", nil, f, "UICheckButtonTemplate")
        check:SetSize(26, 26)
        check:SetPoint("TOPLEFT", 14, -30 - (i - 1) * 26)
        check.option = option
        local label = check:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
        label:SetPoint("LEFT", check, "RIGHT", 2, 1)
        label:SetText(L[option.label])
        check:SetScript("OnClick", function(self)
            if option.set(self:GetChecked() and true or false) == false then
                self:SetChecked(option.get() and true or false) -- refused: undo
            end
        end)
        settingsChecks[#settingsChecks + 1] = check
    end

    local reset = CreateFrame("Button", nil, f, "UIPanelButtonTemplate")
    reset:SetSize(220, 24)
    reset:SetPoint("BOTTOM", 0, 14)
    reset:SetText(L.BTN_RESET)
    reset:SetScript("OnClick", ResetWindow)

    f:Hide()
    return f
end

function ToggleSettings()
    settingsFrame = settingsFrame or CreateSettingsFrame()
    settingsFrame:SetShown(not settingsFrame:IsShown())
end

---------------------------------------------------------------------------
-- Events
---------------------------------------------------------------------------
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGIN")
events:RegisterEvent("QUEST_LOG_UPDATE")
events:RegisterEvent("BAG_UPDATE_COOLDOWN")
-- Tracking changes (event names differ between client versions).
for _, ev in ipairs({ "QUEST_WATCH_LIST_CHANGED", "QUEST_WATCH_UPDATE" }) do
    pcall(events.RegisterEvent, events, ev)
end
-- Re-sort when the player changes zone, and when holiday data arrives.
events:RegisterEvent("ZONE_CHANGED_NEW_AREA")
events:RegisterEvent("ZONE_CHANGED")
events:RegisterEvent("ZONE_CHANGED_INDOORS")
events:RegisterEvent("CALENDAR_UPDATE_EVENT_LIST")
events:RegisterEvent("PLAYER_REGEN_DISABLED")
events:SetScript("OnEvent", function(_, event, arg1)
    if event == "ADDON_LOADED" and arg1 == ADDON_NAME then
        InitDB()
        events:UnregisterEvent("ADDON_LOADED")
    elseif event == "PLAYER_LOGIN" then
        CreateMainFrame()
        CreateMinimapButton()
        ApplyTrackerReplacement()
        -- Ask the server for calendar data so today's holidays are known.
        if C_Calendar and C_Calendar.OpenCalendar then C_Calendar.OpenCalendar() end
        RefreshCalendarEvents()
        Refresh()
    elseif event == "QUEST_LOG_UPDATE" or event == "QUEST_WATCH_LIST_CHANGED"
        or event == "QUEST_WATCH_UPDATE" or event == "ZONE_CHANGED_NEW_AREA"
        or event == "ZONE_CHANGED" or event == "ZONE_CHANGED_INDOORS" then
        Refresh()
    elseif event == "CALENDAR_UPDATE_EVENT_LIST" then
        RefreshCalendarEvents()
        Refresh()
    elseif event == "BAG_UPDATE_COOLDOWN" then
        UpdateAllItemCooldowns()
    elseif event == "PLAYER_REGEN_DISABLED" and frame then
        -- Fires just before combat lockdown: finish any drag/resize now.
        frame:StopMovingOrSizing()
        db.width, db.height = math.floor(frame:GetWidth() + 0.5), math.floor(frame:GetHeight() + 0.5)
        SavePosition()
    end
end)

---------------------------------------------------------------------------
-- Slash commands
---------------------------------------------------------------------------
SLASH_QUESTLIST1 = "/questlist"
SLASH_QUESTLIST2 = "/ql"
SlashCmdList.QUESTLIST = function(msg)
    msg = (msg or ""):lower():trim()
    if not frame then return end
    if msg == "reset" then
        ResetWindow()
    elseif msg == "tracker" then
        SetReplaceTracker(not db.replaceTracker)
    elseif msg == "minimap" then
        SetMinimapShown(db.minimap.hide)
    elseif msg == "settings" or msg == "config" or msg == "options" then
        ToggleSettings()
    else
        ToggleWindow()
    end
end
