-- Locales.lua — UI strings only (config panel, tooltips, buttons)
PIManager = PIManager or {}
local L = {}
PIManager.L = L

local locale = GetLocale() -- "frFR", "enUS", "deDE", etc.

if locale == "frFR" then
    L["CAST_BTN_PREFIX"]     = "PI → "
    L["CAST_BTN_NONE"]       = "(aucune cible)"
    L["TOOLTIP_SET_TITLE"]   = "PIManager : Définir la cible PI"
    L["TOOLTIP_SET_DESC"]    = "Définit votre cible actuelle comme cible PI."
    L["TOOLTIP_CAST_TITLE"]  = "PIManager : Caster Power Infusion"
    L["TOOLTIP_CAST_ON"]     = "Caste PI sur "
    L["TOOLTIP_CAST_NO_TARGET"] = "Définissez d'abord une cible."
    L["PANEL_SUBTITLE"]      = "Gérez votre Power Infusion facilement."
    L["LABEL_ANNOUNCE_CHANNEL"] = "Canal d'annonce :"
    L["CB_ANNOUNCE_SET"]     = "Annoncer quand la cible PI est définie"
    L["CB_ANNOUNCE_CAST"]    = "Annoncer quand PI est casté"
    L["CB_USE_MOUSEOVER"]    = "Prioriser la souris ([@mouseover,help,nodead]) dans la macro PI Cast"
    L["CB_USE_TRINKET"]      = "Utiliser un trinket lors du cast PI"
    L["LABEL_TRINKET_SLOT"]  = "Slot trinket :"
    L["TRINKET_SLOT_13"]     = "Trinket haut (slot 13)"
    L["TRINKET_SLOT_14"]     = "Trinket bas (slot 14)"
    L["LABEL_TRINKET_TIMING"] = "Timing trinket :"
    L["TIMING_BEFORE"]       = "Avant PI"
    L["TIMING_AFTER"]        = "Après PI"
    L["LABEL_MACRO"]         = "— Macro suggérée pour 'Set Target' —"
else -- fallback enUS
    L["CAST_BTN_PREFIX"]     = "PI → "
    L["CAST_BTN_NONE"]       = "(no target)"
    L["TOOLTIP_SET_TITLE"]   = "PIManager: Set PI Target"
    L["TOOLTIP_SET_DESC"]    = "Sets your current target as the PI target."
    L["TOOLTIP_CAST_TITLE"]  = "PIManager: Cast Power Infusion"
    L["TOOLTIP_CAST_ON"]     = "Cast PI on "
    L["TOOLTIP_CAST_NO_TARGET"] = "Set a target first."
    L["PANEL_SUBTITLE"]      = "Manage your Power Infusion easily."
    L["LABEL_ANNOUNCE_CHANNEL"] = "Announce channel:"
    L["CB_ANNOUNCE_SET"]     = "Announce when PI target is set"
    L["CB_ANNOUNCE_CAST"]    = "Announce when PI is cast"
    L["CB_USE_MOUSEOVER"]    = "Prioritize mouseover ([@mouseover,help,nodead]) in PI Cast macro"
    L["CB_USE_TRINKET"]      = "Use a trinket when casting PI"
    L["LABEL_TRINKET_SLOT"]  = "Trinket slot:"
    L["TRINKET_SLOT_13"]     = "Upper trinket (slot 13)"
    L["TRINKET_SLOT_14"]     = "Lower trinket (slot 14)"
    L["LABEL_TRINKET_TIMING"] = "Trinket timing:"
    L["TIMING_BEFORE"]       = "Before PI"
    L["TIMING_AFTER"]        = "After PI"
    L["LABEL_MACRO"]         = "— Suggested macro for 'Set Target' —"
end
