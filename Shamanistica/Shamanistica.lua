local ADDON = "Shamanistica"

local DEFAULTS = {
  point = "CENTER",
  x = 0,
  y = 140,
  scale = 1,
  locked = false,
  hidden = false,
}

local SPELLS = {
  earthShock = 8042,
  flameShock = 8050,
  frostShock = 8056,
  searingTotem = 3599,
  magmaTotem = 8190,
  lightningBolt = 403,
  lightningShield = 324,
  windfury = 8232,
  flametongue = 8024,
}

local GOLD = NORMAL_FONT_COLOR or { r = 1, g = 0.82, b = 0 }
local WHITE = HIGHLIGHT_FONT_COLOR or { r = 1, g = 1, b = 1 }
local GRAY = GRAY_FONT_COLOR or { r = 0.5, g = 0.5, b = 0.5 }

local function SetFontColor(fs, c)
  fs:SetTextColor(c.r, c.g, c.b)
end

local frame = CreateFrame("Frame", "ShamanisticaFrame", UIParent)
frame:SetFrameStrata("MEDIUM")
frame:SetSize(250, 60)
frame:SetMovable(true)
frame:EnableMouse(true)
frame:SetClampedToScreen(true)
frame:RegisterForDrag("LeftButton")
frame:Hide()

frame:SetBackdrop({
  bgFile = "Interface\\Tooltips\\UI-Tooltip-Background",
  edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
  tile = true,
  tileSize = 16,
  edgeSize = 16,
  insets = { left = 5, right = 5, top = 5, bottom = 5 },
})
frame:SetBackdropColor(0, 0, 0, 0.85)
frame:SetHighlightTexture("Interface\\Buttons\\UI-Common-MouseHilight")

local slot = CreateFrame("Frame", "ShamanisticaIconSlot", frame)
slot:SetSize(40, 40)
slot:SetPoint("LEFT", frame, "LEFT", 10, 0)
slot:SetBackdrop({
  bgFile = "Interface\\Buttons\\UI-EmptySlot",
  edgeFile = "Interface\\Buttons\\UI-ActionButton-Border",
  tile = false,
  edgeSize = 32,
  insets = { left = 4, right = 4, top = 4, bottom = 4 },
})

local icon = slot:CreateTexture(nil, "ARTWORK")
icon:SetSize(32, 32)
icon:SetPoint("CENTER")
icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
frame.icon = icon

local cd = CreateFrame("Cooldown", nil, slot, "CooldownFrameTemplate")
cd:SetAllPoints(icon)
frame.cd = cd

local title = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
title:SetPoint("TOPLEFT", slot, "TOPRIGHT", 8, -4)
title:SetText(ADDON)
SetFontColor(title, GOLD)

local text = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
text:SetPoint("TOPLEFT", title, "BOTTOMLEFT", 0, -1)
text:SetWidth(192)
text:SetJustifyH("LEFT")
SetFontColor(text, WHITE)
frame.text = text

local sub = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
sub:SetPoint("TOPLEFT", text, "BOTTOMLEFT", 0, -1)
sub:SetWidth(192)
sub:SetJustifyH("LEFT")
SetFontColor(sub, GOLD)
frame.sub = sub

local info = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
info:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -1)
info:SetWidth(192)
info:SetJustifyH("LEFT")
SetFontColor(info, GRAY)
frame.info = info

local function SpellInfo(id)
  if C_Spell and C_Spell.GetSpellInfo then
    local data = C_Spell.GetSpellInfo(id)
    if data then
      return data.name, data.iconID
    end
    return nil
  end
  local name, _, tex = GetSpellInfo(id)
  return name, tex
end

local function KnowsSpell(id)
  if IsPlayerSpell then
    local ok, res = pcall(IsPlayerSpell, id)
    if ok then
      return res == 1 or res == true
    end
  end
  return SpellInfo(id) ~= nil
end

local function CooldownLeft(id)
  local start, duration
  if C_Spell and C_Spell.GetSpellCooldown then
    local data = C_Spell.GetSpellCooldown(id)
    if data then
      start, duration = data.startTime, data.duration
    end
  else
    local s, d = GetSpellCooldown(id)
    start, duration = s, d
  end
  if not start or not duration or start == 0 or duration == 0 then
    return 0
  end
  local left = start + duration - GetTime()
  if left > 0 then
    return left
  end
  return 0
end

local function SpellReady(id)
  if CooldownLeft(id) > 0 then
    return false
  end
  if C_Spell and C_Spell.IsSpellUsable then
    local ok, usable = pcall(C_Spell.IsSpellUsable, id)
    if ok then
      return usable == true
    end
  end
  local usable = IsUsableSpell(id)
  return usable == 1 or usable == true
end

local function AuraInfo(unit, id, filter)
  local targetName = SpellInfo(id)
  if not targetName then
    return nil
  end
  for i = 1, 40 do
    local data = { UnitAura(unit, i, filter) }
    if data[1] == nil then
      return nil
    end
    local name, count, expires, caster
    if type(data[1]) == "table" then
      local a = data[1]
      name, count, expires, caster = a.name, a.applications, a.expirationTime, a.sourceUnit
    else
      name, count, expires, caster = data[1], data[4], data[7], data[8]
    end
    if name == targetName then
      local left = 0
      if expires and expires > 0 then
        left = expires - GetTime()
        if left < 0 then
          left = 0
        end
      end
      return left, count or 0, caster
    end
  end
  return nil
end

local function FireTotemLeft()
  if not GetTotemInfo then
    return 0
  end
  local ok, have, _, start, duration = pcall(GetTotemInfo, 1)
  if not ok or not have or not start or not duration or duration <= 0 then
    return 0
  end
  local left = start + duration - GetTime()
  if left > 0 then
    return left
  end
  return 0
end

local function FormatSeconds(s)
  return string.format("%.0fs", s)
end

local function BuffRecommendation()
  local mh, _, _, oh = GetWeaponEnchantInfo()
  if KnowsSpell(SPELLS.windfury) and not mh and SpellReady(SPELLS.windfury) then
    return SPELLS.windfury, "Windzorn auf der Haupthand fehlt"
  end
  if KnowsSpell(SPELLS.flametongue) and not oh and SpellReady(SPELLS.flametongue) then
    return SPELLS.flametongue, "Flammenzunge auf der Schildhand fehlt"
  end
  if KnowsSpell(SPELLS.lightningShield) then
    local left = AuraInfo("player", SPELLS.lightningShield, "HELPFUL")
    if (not left or left <= 0) and SpellReady(SPELLS.lightningShield) then
      return SPELLS.lightningShield, "Blitzschlag-Schild fehlt"
    end
  end
  return nil
end

local function CombatRecommendation()
  local searingKnown = KnowsSpell(SPELLS.searingTotem)
  if searingKnown and FireTotemLeft() <= 3 then
    return SPELLS.searingTotem, "Searing Totem erneuern"
  end

  local fsLeft, _, fsCaster = AuraInfo("target", SPELLS.flameShock, "HARMFUL")
  local fsOurs = (fsCaster == "player" or fsCaster == nil) and fsLeft ~= nil and fsLeft > 0

  if KnowsSpell(SPELLS.flameShock) and SpellReady(SPELLS.flameShock) and (not fsOurs or fsLeft < 4.5) then
    if not fsOurs then
      return SPELLS.flameShock, "Flammenschock aufziehen"
    end
    return SPELLS.flameShock, "Flammenschock erneuern (" .. FormatSeconds(fsLeft) .. ")"
  end

  if KnowsSpell(SPELLS.earthShock) and SpellReady(SPELLS.earthShock) then
    return SPELLS.earthShock, "Erdschock auf Cooldown"
  end

  if searingKnown and FireTotemLeft() <= 6 then
    return SPELLS.searingTotem, "Searing Totem erneuern"
  end

  return nil
end

local function GetRecommendation()
  if UnitIsDeadOrGhost("player") then
    return nil
  end
  local hasTarget = UnitExists("target") and not UnitIsDead("target") and UnitCanAttack("player", "target")
  if hasTarget then
    return CombatRecommendation()
  end
  if not UnitAffectingCombat("player") then
    return BuffRecommendation()
  end
  return nil
end

local function IsEnhancement()
  if GetTalentTabInfo then
    local ok, _, _, spent = pcall(GetTalentTabInfo, 2)
    if ok and type(spent) == "number" then
      return spent >= 20
    end
  end
  return true
end

local function ApplyPosition()
  frame:ClearAllPoints()
  frame:SetPoint(ShamanisticaDB.point, UIParent, ShamanisticaDB.point, ShamanisticaDB.x, ShamanisticaDB.y)
  frame:SetScale(ShamanisticaDB.scale)
end

local function SetLocked(locked)
  ShamanisticaDB.locked = locked
  if locked then
    frame:RegisterForDrag(nil)
    frame:EnableMouse(false)
  else
    frame:RegisterForDrag("LeftButton")
    frame:EnableMouse(true)
  end
end

local function Update()
  local _, class = UnitClass("player")
  if class ~= "SHAMAN" or not IsEnhancement() then
    frame:Hide()
    return
  end
  if ShamanisticaDB.hidden then
    frame:Hide()
    return
  end
  frame:Show()
  local rec, reason = GetRecommendation()
  if rec then
    local name, tex = SpellInfo(rec)
    icon:SetTexture(tex or "Interface\\Icons\\INV_Misc_QuestionMark")
    text:SetText(name or "?")
    sub:SetText(reason or "")
    local start, duration
    if C_Spell and C_Spell.GetSpellCooldown then
      local data = C_Spell.GetSpellCooldown(rec)
      if data then
        start, duration = data.startTime, data.duration
      end
    else
      start, duration = GetSpellCooldown(rec)
    end
    if start and duration and start > 0 and duration > 1.5 then
      cd:SetCooldown(start, duration)
    else
      cd:Hide()
    end
  else
    icon:SetTexture("Interface\\Icons\\INV_Misc_QuestionMark")
    text:SetText("Bereit")
    sub:SetText("")
    cd:Hide()
  end
  local totemLeft = FireTotemLeft()
  if totemLeft > 0 then
    info:SetText("Feuertotem: " .. FormatSeconds(totemLeft))
  else
    info:SetText("")
  end
end

local elapsed = 0
frame:SetScript("OnUpdate", function(self, e)
  elapsed = elapsed + e
  if elapsed >= 0.25 then
    elapsed = 0
    Update()
  end
end)

frame:SetScript("OnEvent", function(self, event, arg1)
  if event == "PLAYER_LOGIN" then
    if not ShamanisticaDB then
      ShamanisticaDB = {}
    end
    for k, v in pairs(DEFAULTS) do
      if ShamanisticaDB[k] == nil then
        ShamanisticaDB[k] = v
      end
    end
    ApplyPosition()
    SetLocked(ShamanisticaDB.locked)
    Update()
    return
  end
  if event == "UNIT_AURA" and arg1 ~= "player" and arg1 ~= "target" then
    return
  end
  Update()
end)

frame:SetScript("OnDragStart", function(self)
  if not ShamanisticaDB.locked then
    self:StartMoving()
  end
end)

frame:SetScript("OnDragStop", function(self)
  self:StopMovingOrSizing()
  local point, _, _, x, y = self:GetPoint()
  ShamanisticaDB.point = point
  ShamanisticaDB.x = x
  ShamanisticaDB.y = y
end)

frame:RegisterEvent("PLAYER_LOGIN")
frame:RegisterEvent("PLAYER_TALENT_UPDATE")
frame:RegisterEvent("UNIT_AURA")
frame:RegisterEvent("SPELL_UPDATE_COOLDOWN")
frame:RegisterEvent("PLAYER_TARGET_CHANGED")
frame:RegisterEvent("PLAYER_REGEN_DISABLED")
frame:RegisterEvent("PLAYER_REGEN_ENABLED")

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff66aaff[Shamanistica]|r " .. msg)
end

local function SlashHandler(msg)
  local cmd, arg = string.match(msg or "", "^(%S*)%s*(.-)$")
  cmd = string.lower(cmd)
  if cmd == "lock" then
    SetLocked(true)
    Print("Fixiert. /sham unlock zum Verschieben.")
  elseif cmd == "unlock" then
    SetLocked(false)
    Print("Verschiebbar. /sham lock zum Fixieren.")
  elseif cmd == "reset" then
    ShamanisticaDB.point = DEFAULTS.point
    ShamanisticaDB.x = DEFAULTS.x
    ShamanisticaDB.y = DEFAULTS.y
    ApplyPosition()
    Print("Position zurueckgesetzt.")
  elseif cmd == "scale" then
    local s = tonumber(arg)
    if s and s >= 0.5 and s <= 2.5 then
      ShamanisticaDB.scale = s
      frame:SetScale(s)
      Print("Scale: " .. s)
    else
      Print("Usage: /sham scale 0.5-2.5")
    end
  elseif cmd == "hide" then
    ShamanisticaDB.hidden = true
    frame:Hide()
    Print("Versteckt. /sham show zum Anzeigen.")
  elseif cmd == "show" then
    ShamanisticaDB.hidden = false
    Update()
    Print("Angezeigt.")
  else
    if ShamanisticaDB.locked then
      SetLocked(false)
      Print("Verschiebbar. /sham lock zum Fixieren.")
    else
      SetLocked(true)
      Print("Fixiert. /sham unlock zum Verschieben.")
    end
  end
end

SLASH_SHAMANISTICA1 = "/shamanistica"
SLASH_SHAMANISTICA2 = "/sham"
SlashCmdList["SHAMANISTICA"] = SlashHandler
