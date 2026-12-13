local ADDON = "Shamanistica"

local DEFAULTS = {
  point = "CENTER",
  x = 0,
  y = 140,
  scale = 1,
  locked = false,
}

local SPELLS = {
  stormstrike = 17364,
  lavaLash = 60103,
  earthShock = 8042,
  flameShock = 8050,
  searingTotem = 3599,
  magmaTotem = 8190,
  lightningBolt = 403,
  chainLightning = 421,
  lightningShield = 324,
  windfury = 8232,
  flametongue = 8024,
  feralSpirit = 51533,
  shamanisticRage = 30823,
  elementalMastery = 16166,
  maelstromBuff = 53817,
}

local GOLD = NORMAL_FONT_COLOR or { r = 1, g = 0.82, b = 0 }
local WHITE = HIGHLIGHT_FONT_COLOR or { r = 1, g = 1, b = 1 }
local GRAY = GRAY_FONT_COLOR or { r = 0.5, g = 0.5, b = 0.5 }

local function SetFontColor(fs, c)
  fs:SetTextColor(c.r, c.g, c.b)
end

local frame = CreateFrame("Frame", "ShamanisticaFrame", UIParent)
frame:SetFrameStrata("MEDIUM")
frame:SetSize(250, 72)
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

local cds = frame:CreateFontString(nil, "OVERLAY", "GameFontNormalSmall")
cds:SetPoint("TOPLEFT", sub, "BOTTOMLEFT", 0, -1)
cds:SetWidth(192)
cds:SetJustifyH("LEFT")
SetFontColor(cds, GRAY)
frame.cds = cds

local function SpellName(id)
  local name = GetSpellInfo(id)
  return name
end

local function KnowsSpell(id)
  if IsPlayerSpell then
    return IsPlayerSpell(id) == 1 or IsPlayerSpell(id) == true
  end
  return GetSpellInfo(id) ~= nil
end

local function CooldownLeft(id)
  local start, duration, enable = GetSpellCooldown(id)
  if not enable or enable == 0 or not start or start == 0 or not duration or duration == 0 then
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
  local usable = IsUsableSpell(id)
  return usable == 1 or usable == true
end

local function AuraInfo(unit, id, filter)
  local targetName = SpellName(id)
  if not targetName then
    return nil
  end
  for i = 1, 40 do
    local name, _, _, count, _, _, expires, caster = UnitAura(unit, i, filter)
    if not name then
      return nil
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
  local have, _, start, duration = GetTotemInfo(1)
  if have and start and duration and duration > 0 then
    local left = start + duration - GetTime()
    if left > 0 then
      return left
    end
  end
  return 0
end

local function FormatSeconds(s)
  return string.format("%.0fs", s)
end

local function BuffRecommendation()
  local mh, _, _, oh = GetWeaponEnchantInfo()
  if KnowsSpell(SPELLS.windfury) and not mh and SpellReady(SPELLS.windfury) then
    return SPELLS.windfury, "Waffenbuff auf der Haupthand fehlt"
  end
  if KnowsSpell(SPELLS.flametongue) and not oh and SpellReady(SPELLS.flametongue) then
    return SPELLS.flametongue, "Waffenbuff auf der Schildhand fehlt"
  end
  if KnowsSpell(SPELLS.lightningShield) then
    local left = AuraInfo("player", SPELLS.lightningShield, "HELPFUL")
    if (not left or left <= 0) and SpellReady(SPELLS.lightningShield) then
      return SPELLS.lightningShield, "Schild-Zauber fehlt"
    end
  end
  return nil
end

local function CombatRecommendation()
  local searingKnown = KnowsSpell(SPELLS.searingTotem)
  if searingKnown and FireTotemLeft() <= 3 then
    return SPELLS.searingTotem, "Feuertotem erneuern"
  end

  if KnowsSpell(SPELLS.stormstrike) and SpellReady(SPELLS.stormstrike) then
    return SPELLS.stormstrike, "Abklingzeit bereit"
  end

  local fsLeft, _, fsCaster = AuraInfo("target", SPELLS.flameShock, "HARMFUL")
  local fsOurs = fsCaster == "player" and fsLeft ~= nil and fsLeft > 0

  if KnowsSpell(SPELLS.flameShock) and SpellReady(SPELLS.flameShock) and (not fsOurs or fsLeft < 6) then
    if not fsOurs then
      return SPELLS.flameShock, "Flammenschock aufziehen"
    end
    return SPELLS.flameShock, "Flammenschock erneuern (" .. FormatSeconds(fsLeft) .. ")"
  end

  if fsOurs and KnowsSpell(SPELLS.lavaLash) and SpellReady(SPELLS.lavaLash) then
    return SPELLS.lavaLash, "Flammenschock aktiv"
  end

  local _, mwStacks = AuraInfo("player", SPELLS.maelstromBuff, "HELPFUL")
  if mwStacks and mwStacks >= 5 and KnowsSpell(SPELLS.lightningBolt) and SpellReady(SPELLS.lightningBolt) then
    return SPELLS.lightningBolt, "Maelstrom voll (" .. mwStacks .. " Stapel)"
  end

  if KnowsSpell(SPELLS.earthShock) and SpellReady(SPELLS.earthShock) then
    return SPELLS.earthShock, "Erdschock als Fueller"
  end

  if searingKnown and FireTotemLeft() <= 6 then
    return SPELLS.searingTotem, "Feuertotem erneuern"
  end

  return SPELLS.stormstrike, "Auf Stormstrike warten"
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

local function BuildCooldownLine()
  local parts = {}
  local function Add(id, label)
    if KnowsSpell(id) then
      local left = CooldownLeft(id)
      if left > 0 then
        table.insert(parts, label .. " " .. FormatSeconds(left))
      end
    end
  end
  Add(SPELLS.feralSpirit, "Geisterwoelfe:")
  Add(SPELLS.elementalMastery, "Elem-Meisterschaft:")
  Add(SPELLS.shamanisticRage, "Schamanistische Wut:")
  return table.concat(parts, "  ")
end

local function IsEnhancement()
  return KnowsSpell(SPELLS.stormstrike) or KnowsSpell(SPELLS.lavaLash)
end

local function ApplyPosition()
  frame:ClearAllPoints()
  frame:SetPoint(ShamanisticaDB.point, UIParent, ShamanisticaDB.point, ShamanisticaDB.x, ShamanisticaDB.y)
  frame:SetScale(ShamanisticaDB.scale)
end

local function Update()
  local _, class = UnitClass("player")
  if class ~= "SHAMAN" or not IsEnhancement() then
    frame:Hide()
    return
  end
  frame:Show()
  local rec, reason = GetRecommendation()
  if rec then
    local name, _, tex = GetSpellInfo(rec)
    icon:SetTexture(tex or "Interface\\Icons\\INV_Misc_QuestionMark")
    text:SetText(name or "?")
    sub:SetText(reason or "")
    local start, duration, enable = GetSpellCooldown(rec)
    if enable == 1 and duration and duration > 1.5 and start and start > 0 then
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
  cds:SetText(BuildCooldownLine())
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
    frame:RegisterForDrag(ShamanisticaDB.locked and nil or "LeftButton")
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
frame:RegisterEvent("UNIT_DISPLAYPOWER")

local function Print(msg)
  DEFAULT_CHAT_FRAME:AddMessage("|cff66aaff[Shamanistica]|r " .. msg)
end

local function SlashHandler(msg)
  local cmd, arg = string.match(msg or "", "^(%S*)%s*(.-)$")
  cmd = string.lower(cmd)
  if cmd == "lock" then
    ShamanisticaDB.locked = true
    frame:RegisterForDrag(nil)
    Print("Fixiert. /sham unlock zum Verschieben.")
  elseif cmd == "unlock" then
    ShamanisticaDB.locked = false
    frame:RegisterForDrag("LeftButton")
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
    frame:Hide()
    Print("Versteckt. /sham show zum Anzeigen.")
  elseif cmd == "show" then
    Update()
    Print("Angezeigt.")
  else
    if ShamanisticaDB.locked then
      ShamanisticaDB.locked = false
      frame:RegisterForDrag("LeftButton")
      Print("Verschiebbar. /sham lock zum Fixieren.")
    else
      ShamanisticaDB.locked = true
      frame:RegisterForDrag(nil)
      Print("Fixiert. /sham unlock zum Verschieben.")
    end
  end
end

SLASH_SHAMANISTICA1 = "/shamanistica"
SLASH_SHAMANISTICA2 = "/sham"
SlashCmdList["SHAMANISTICA"] = SlashHandler
