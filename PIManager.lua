-- PIManager.lua
-- Power Infusion target manager for priests

local L = PIManager.L

-- In-game chat / print messages (always English)
local EN = {
    NO_TARGET        = "No target selected.",
    NEED_PLAYER      = "Target must be a player.",
    SET_TARGET       = "PI target set to ",
    ANNOUNCE_SET     = "PI target set to ",
    NO_PI_TARGET_SET = "No PI target set. Use Set Target first.",
    ANNOUNCE_CAST    = "PI casted on ",
    FORCE_TARGET     = "PI casted on ",
    SLASH_HELP_HEADER = "Available commands:",
    SLASH_HELP_CONFIG = "  /pi           — opens config",
    SLASH_HELP_SET    = "  /pi set       — set current target as PI target",
    SLASH_HELP_TARGET = "  /pi target <name> — manually force target name",
    LOADED           = "loaded. Type |cffffff00/pi|r for config.",
}

-- ============================================================
-- DEFAULTS
-- ============================================================
local DEFAULTS = {
    chatChannel   = "PARTY",   -- "SAY", "PARTY", "RAID", "NONE"
    useTrinket    = false,
    trinketSlot   = 13,        -- 13 = upper trinket, 14 = lower trinket
    trinketTiming = "BEFORE",  -- "BEFORE" or "AFTER"
    announceSet   = true,
    announceCast  = true,
    useMouseover  = true,
}

-- ============================================================
-- STATE
-- ============================================================
local PITarget = nil  -- Name of the current PI target

-- ============================================================
-- HELPERS
-- ============================================================
local function GetDB()
    if not PIManagerDB then PIManagerDB = {} end
    for k, v in pairs(DEFAULTS) do
        if PIManagerDB[k] == nil then PIManagerDB[k] = v end
    end
    return PIManagerDB
end

local function Announce(msg)
    local db = GetDB()
    if db.chatChannel == "NONE" then return end
    SendChatMessage(msg, db.chatChannel)
end

local function UseTrinket()
    local db = GetDB()
    UseInventoryItem(db.trinketSlot)
end

local function CreatePIMacros()
    local spellName = C_Spell.GetSpellName(10060) or "Power Infusion"
    local target = PITarget or "player"

    local db = GetDB()
    local castTargets = ""
    if db.useMouseover then
        castTargets = "[@mouseover,help,nodead]"
    end
    castTargets = castTargets .. "[@" .. target .. ",exists,nodead][] "
    local macroText = "#showtooltip\n/cast " .. castTargets .. spellName
    if db.useTrinket then
        macroText = macroText .. "\n/use " .. db.trinketSlot
    end

    if not GetMacroInfo("Cast PI") then
        local numGlobal, numPerChar = GetNumMacros()
        if numPerChar < 18 then
            CreateMacro("Cast PI", "spell_holy_powerinfusion", macroText, true)
        elseif numGlobal < 120 then
            CreateMacro("Cast PI", "spell_holy_powerinfusion", macroText, false)
        else
            print("|cffff6060[PIManager]|r Cannot create macro: Max macros reached.")
        end
    else
        EditMacro("Cast PI", nil, nil, macroText)
    end

    if not GetMacroInfo("Set PI") then
        local numGlobal, numPerChar = GetNumMacros()
        if numPerChar < 18 then
            CreateMacro("Set PI", "spell_holy_powerinfusion_shadow", "/click PIManager_SetTargetButton", true)
        elseif numGlobal < 120 then
            CreateMacro("Set PI", "spell_holy_powerinfusion_shadow", "/click PIManager_SetTargetButton", false)
        else
            print("|cffff6060[PIManager]|r Cannot create macro: Max macros reached.")
        end
    end
end

-- ============================================================
-- CORE ACTIONS
-- ============================================================
local function SetPITarget()
    local unit = "target"
    if not UnitExists(unit) then
        print("|cffff6060[PIManager]|r " .. EN.NO_TARGET)
        return
    end
    if not UnitIsPlayer(unit) then
        print("|cffff6060[PIManager]|r " .. EN.NEED_PLAYER)
        return
    end

    PITarget = UnitName(unit)
    print("|cff00ccff[PIManager]|r " .. EN.SET_TARGET .. "|cffffd700" .. PITarget .. "|r")

    CreatePIMacros()

    local db = GetDB()
    if db.announceSet then
        Announce(EN.ANNOUNCE_SET .. PITarget)
    end

    if PIManager_CastButton then
        PIManager_CastButton:SetText(L["CAST_BTN_PREFIX"] .. PITarget)
        PIManager_CastButton:Enable()
    end
end

local function CastPI()
    local db = GetDB()
    if not PITarget then
        print("|cffff6060[PIManager]|r " .. EN.NO_PI_TARGET_SET)
        return
    end

    if db.useTrinket and db.trinketTiming == "BEFORE" then
        UseTrinket()
    end

    if db.useTrinket and db.trinketTiming == "AFTER" then
        C_Timer.After(0.1, UseTrinket)
    end

    if db.announceCast then
        Announce(EN.ANNOUNCE_CAST .. PITarget)
    end
end

-- ============================================================
-- ACTIONBAR BUTTONS (créés au démarrage, placables dans les barres)
-- ============================================================
local function CreateActionButtons()
    local setBtn = CreateFrame("Button", "PIManager_SetTargetButton", UIParent, "ActionButtonTemplate")
    setBtn:SetSize(36, 36)
    setBtn:SetPoint("CENTER", UIParent, "CENTER", -20, 0)
    setBtn:SetNormalTexture("Interface\\Icons\\spell_holy_powerinfusion")
    setBtn:SetScript("OnClick", SetPITarget)
    setBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["TOOLTIP_SET_TITLE"])
        GameTooltip:AddLine(L["TOOLTIP_SET_DESC"], 1, 1, 1)
        GameTooltip:Show()
    end)
    setBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)
    setBtn:Hide()

    local castBtn = CreateFrame("Button", "PIManager_CastButton", UIParent, "UIPanelButtonTemplate")
    castBtn:SetSize(120, 24)
    castBtn:SetPoint("CENTER", UIParent, "CENTER", 0, -200)
    castBtn:SetText(L["CAST_BTN_PREFIX"] .. L["CAST_BTN_NONE"])
    castBtn:Disable()
    castBtn:SetScript("OnClick", CastPI)
    castBtn:SetScript("OnEnter", function(self)
        GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
        GameTooltip:SetText(L["TOOLTIP_CAST_TITLE"])
        if PITarget then
            GameTooltip:AddLine(L["TOOLTIP_CAST_ON"] .. PITarget, 1, 1, 1)
        else
            GameTooltip:AddLine(L["TOOLTIP_CAST_NO_TARGET"], 1, 0.2, 0.2)
        end
        GameTooltip:Show()
    end)
    castBtn:SetScript("OnLeave", function() GameTooltip:Hide() end)

    PIManager_CastButton = castBtn
end

-- ============================================================
-- CONFIG PANEL (Interface > AddOns)
-- ============================================================
local function CreateConfigPanel()
    local panel = CreateFrame("Frame", "PIManagerConfigPanel", UIParent)
    panel.name = "PIManager"

    local title = panel:CreateFontString(nil, "ARTWORK", "GameFontNormalLarge")
    title:SetPoint("TOPLEFT", 16, -16)
    title:SetText("|cff00ccffPIManager|r — Power Infusion Manager")

    local subtitle = panel:CreateFontString(nil, "ARTWORK", "GameFontHighlightSmall")
    subtitle:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -4)
    subtitle:SetText(L["PANEL_SUBTITLE"])

    local y = -70

    local function Label(text, offsetY)
        local lbl = panel:CreateFontString(nil, "ARTWORK", "GameFontNormal")
        lbl:SetPoint("TOPLEFT", 16, offsetY)
        lbl:SetText(text)
        return lbl
    end

    Label(L["LABEL_ANNOUNCE_CHANNEL"], y)
    y = y - 24

    local channels = { "SAY", "PARTY", "RAID", "NONE" }
    local channelBtns = {}
    for i, ch in ipairs(channels) do
        local rb = CreateFrame("CheckButton", "PIManagerChan_" .. ch, panel, "UIRadioButtonTemplate")
        rb:SetPoint("TOPLEFT", 16 + (i - 1) * 90, y)
        rb.text:SetText(ch)
        rb.channel = ch
        rb:SetScript("OnClick", function(self)
            GetDB().chatChannel = self.channel
            for _, b in ipairs(channelBtns) do b:SetChecked(b.channel == self.channel) end
        end)
        table.insert(channelBtns, rb)
    end
    y = y - 36

    local cbAnnounceSet = CreateFrame("CheckButton", "PIManagerCbAnnounceSet", panel, "UICheckButtonTemplate")
    cbAnnounceSet:SetPoint("TOPLEFT", 12, y)
    cbAnnounceSet:SetSize(20, 20)
    cbAnnounceSet.text:SetPoint("LEFT", cbAnnounceSet, "RIGHT", 4, 0)
    cbAnnounceSet.text:SetText(L["CB_ANNOUNCE_SET"])
    cbAnnounceSet:SetScript("OnClick", function(self) GetDB().announceSet = self:GetChecked() end)
    y = y - 38

    local cbAnnounceCast = CreateFrame("CheckButton", "PIManagerCbAnnounceCast", panel, "UICheckButtonTemplate")
    cbAnnounceCast:SetPoint("TOPLEFT", 12, y)
    cbAnnounceCast:SetSize(20, 20)
    cbAnnounceCast.text:SetPoint("LEFT", cbAnnounceCast, "RIGHT", 4, 0)
    cbAnnounceCast.text:SetText(L["CB_ANNOUNCE_CAST"])
    cbAnnounceCast:SetScript("OnClick", function(self) GetDB().announceCast = self:GetChecked() end)
    y = y - 38

    local cbMouseover = CreateFrame("CheckButton", "PIManagerCbMouseover", panel, "UICheckButtonTemplate")
    cbMouseover:SetPoint("TOPLEFT", 12, y)
    cbMouseover:SetSize(20, 20)
    cbMouseover.text:SetPoint("LEFT", cbMouseover, "RIGHT", 4, 0)
    cbMouseover.text:SetText(L["CB_USE_MOUSEOVER"])
    cbMouseover:SetScript("OnClick", function(self)
        GetDB().useMouseover = self:GetChecked()
        CreatePIMacros()
    end)
    y = y - 36

    local cbTrinket = CreateFrame("CheckButton", "PIManagerCbTrinket", panel, "UICheckButtonTemplate")
    cbTrinket:SetPoint("TOPLEFT", 12, y)
    cbTrinket:SetSize(20, 20)
    cbTrinket.text:SetPoint("LEFT", cbTrinket, "RIGHT", 4, 0)
    cbTrinket.text:SetText(L["CB_USE_TRINKET"])
    y = y - 38

    local slotLabel = Label(L["LABEL_TRINKET_SLOT"], y)
    local slotBtns = {}
    local slotLabels = { [13] = L["TRINKET_SLOT_13"], [14] = L["TRINKET_SLOT_14"] }
    for i, slot in ipairs({ 13, 14 }) do
        local rb = CreateFrame("CheckButton", "PIManagerSlot_" .. slot, panel, "UIRadioButtonTemplate")
        rb:SetPoint("TOPLEFT", 16 + (i - 1) * 170, y - 22)
        rb.text:SetText(slotLabels[slot])
        rb.slot = slot
        rb:SetScript("OnClick", function(self)
            GetDB().trinketSlot = self.slot
            for _, b in ipairs(slotBtns) do b:SetChecked(b.slot == self.slot) end
        end)
        table.insert(slotBtns, rb)
    end
    y = y - 62

    local timingLabel = Label(L["LABEL_TRINKET_TIMING"], y)
    local timingBtns = {}
    local timings = { BEFORE = L["TIMING_BEFORE"], AFTER = L["TIMING_AFTER"] }
    local timingOrder = { "BEFORE", "AFTER" }
    for i, t in ipairs(timingOrder) do
        local rb = CreateFrame("CheckButton", "PIManagerTiming_" .. t, panel, "UIRadioButtonTemplate")
        rb:SetPoint("TOPLEFT", 16 + (i - 1) * 130, y - 22)
        rb.text:SetText(timings[t])
        rb.timing = t
        rb:SetScript("OnClick", function(self)
            GetDB().trinketTiming = self.timing
            for _, b in ipairs(timingBtns) do b:SetChecked(b.timing == self.timing) end
        end)
        table.insert(timingBtns, rb)
    end
    y = y - 52

    cbTrinket:SetScript("OnClick", function(self)
        local checked = self:GetChecked()
        GetDB().useTrinket = checked
        for _, b in ipairs(slotBtns) do
            b:SetEnabled(checked)
            if checked then b:Show() else b:Hide() end
        end
        for _, b in ipairs(timingBtns) do
            b:SetEnabled(checked)
            if checked then b:Show() else b:Hide() end
        end
        if checked then slotLabel:Show() else slotLabel:Hide() end
        if checked then timingLabel:Show() else timingLabel:Hide() end
    end)

    panel:SetScript("OnShow", function()
        local db = GetDB()
        for _, b in ipairs(channelBtns) do b:SetChecked(b.channel == db.chatChannel) end
        cbAnnounceSet:SetChecked(db.announceSet)
        cbAnnounceCast:SetChecked(db.announceCast)
        cbMouseover:SetChecked(db.useMouseover)
        cbTrinket:SetChecked(db.useTrinket)
        for _, b in ipairs(slotBtns) do
            b:SetChecked(b.slot == db.trinketSlot)
            b:SetEnabled(db.useTrinket)
        end
        for _, b in ipairs(timingBtns) do
            b:SetChecked(b.timing == db.trinketTiming)
            b:SetEnabled(db.useTrinket)
        end

        local trinketVisible = db.useTrinket
        for _, b in ipairs(slotBtns) do
            if trinketVisible then b:Show() else b:Hide() end
        end
        for _, b in ipairs(timingBtns) do
            if trinketVisible then b:Show() else b:Hide() end
        end
        if trinketVisible then slotLabel:Show() else slotLabel:Hide() end
        if trinketVisible then timingLabel:Show() else timingLabel:Hide() end
    end)

    local category = Settings.RegisterCanvasLayoutCategory(panel, panel.name)
    Settings.RegisterAddOnCategory(category)
    panel._categoryID = category:GetID()

    return panel
end

-- ============================================================
-- SLASH COMMANDS
-- ============================================================
local function RegisterSlashCommands(panel)
    SLASH_PIMANAGER1 = "/pi"
    SlashCmdList["PIMANAGER"] = function(msg)
        local cmd = strtrim(msg):lower()
        if cmd == "" or cmd == "config" or cmd == "options" then
            Settings.OpenToCategory(panel._categoryID)
        elseif cmd:match("^set$") then
            SetPITarget()
        elseif cmd:match("^target (.+)$") then
            local name = cmd:match("^target (.+)$")
            PITarget = name
            print("|cff00ccff[PIManager]|r " .. EN.FORCE_TARGET .. "|cffffd700" .. name .. "|r")
            if PIManager_CastButton then
                PIManager_CastButton:SetText(L["CAST_BTN_PREFIX"] .. name)
                PIManager_CastButton:Enable()
            end
        else
            print("|cff00ccff[PIManager]|r " .. EN.SLASH_HELP_HEADER)
            print(EN.SLASH_HELP_CONFIG)
            print(EN.SLASH_HELP_SET)
            print(EN.SLASH_HELP_CAST)
            print(EN.SLASH_HELP_TARGET)
        end
    end
end

-- ============================================================
-- INIT
-- ============================================================

local initFrame = CreateFrame("Frame")
initFrame:RegisterEvent("ADDON_LOADED")
initFrame:RegisterEvent("PLAYER_LOGIN")
initFrame:SetScript("OnEvent", function(self, event, addonName)
    if event == "ADDON_LOADED" and addonName == "PIManager" then
        GetDB()
    elseif event == "PLAYER_LOGIN" then
        CreateActionButtons()
        CreatePIMacros()
        local panel = CreateConfigPanel()
        RegisterSlashCommands(panel)
        print("|cff00ccff[PIManager]|r " .. EN.LOADED)
    end
end)