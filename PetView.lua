-- Atlas de chasse · the "My pet" page: a duel between the hunter's own beast and
-- a beast of the wild, stat by stat, over a searchable list of candidates. The
-- list on the left filters the beasts the way the hunter wants them (faster,
-- same family, tameable at their level); a click feeds the duel card on the
-- right, which compares swing, dps, health and armour with bars. It covers the
-- body under the tabs, like the "Here" and hidden pets pages. Every pet value
-- goes through the guarded readers of Pet.lua: a value the client hides or does
-- not give takes its row with it.
local _, ns = ...

local L = ns.L
local kit = ns.ui.kit
local Guard = ns.Pet.Guard

local PetView = {}
ns.petView = PetView

-- Measurements of the page, in the window's own units.
local PAD = 18
local GAP = 16
local LEFT_W = 310
local SEARCH_H = 24
local CHIP_H = 22
local CHIP_GAP = 6
local ROW_H = 24
local MAX_ROWS = 11
local SPEED_PILL_H = 14
local PORTRAIT = 52
local STAT_ROW_H = 44
local BAR_H = 6
local BAR_LINE = 18
local CENTER_GAP = 52
-- The standard beast swing the "faster" filter is read against when the pet's
-- own swing is unknown.
local STANDARD_SWING = 2
local NAME_W = LEFT_W - 96

local CONTENT_W = kit.pageWidth - 2 * PAD
local RIGHT_W = CONTENT_W - LEFT_W - GAP
local BAR_ZONE = math.floor((RIGHT_W - 24) / 2 - CENTER_GAP)
-- Each side of the duel header keeps clear of the "vs" in the middle.
local HEADER_TEXT_W = math.floor((RIGHT_W - 24) / 2) - PORTRAIT - 12 - 30

local page, emptyText
local search = { chips = {}, text = "" }
local list = { rows = {} }
local duel = { rows = {} }

-- The three filters of the list, all on until the hunter turns one off, and the
-- beast the duel shows (the first row until a click picks another).
local filters = { faster = true, family = true, level = true }
local selectedId
-- What the current render read off the pet and the client, so a search keystroke
-- rebuilds the list without asking the client again.
local current = {}

local Refilter

-- A plain number, or nothing when the client hid it or gave another type.
local function Number(value)
	if issecretvalue and issecretvalue(value) then return nil end
	if type(value) ~= "number" or value ~= value then return nil end
	return value
end

-- The pet's damage range, in whole points.
local function PetDamage()
	local low, high = Guard(UnitDamage, "pet")
	low, high = Number(low), Number(high)
	if low and high then return math.floor(low + 0.5), math.floor(high + 0.5) end
	return nil
end

-- A whole number for display, or nothing when the value is not one.
local function Round(value)
	if type(value) ~= "number" then return nil end
	return math.floor(value + 0.5)
end

-- The display text of a stat value: its whole number, or "?" when missing.
local function ValueText(value)
	if type(value) ~= "number" then return "?" end
	return tostring(Round(value))
end

-- One of a family's percentage modifiers, or nil when the data lacks it.
local function FamilyMod(family, field)
	if type(family) == "table" and type(family[field]) == "number" then
		return family[field]
	end
	return nil
end

-- The tamed beast at the hunter's level would carry the pet's figure adjusted by
-- the two families' modifiers: divide the current family's out, multiply the
-- target's in.
local function Estimate(petValue, targetFamily, currentFamily, field)
	if type(petValue) ~= "number" then return nil end
	local target = FamilyMod(targetFamily, field) or 0
	local base = FamilyMod(currentFamily, field) or 0
	return petValue * (1 + target / 100) / (1 + base / 100)
end

-- Text folded for a case- and accent-insensitive search (ns.Fold, Themes.lua).
local function Fold(text)
	if type(text) ~= "string" then return "" end
	return ns.Fold and ns.Fold(text) or text:lower()
end

local function Matches(entry, query)
	if query == "" then return true end
	return Fold(entry.name):find(query, 1, true) ~= nil
		or Fold(entry.zoneName):find(query, 1, true) ~= nil
end

-- "Griffe 4": the client's name for an ability and the rank it teaches.
local function AbilityText(ability, rank)
	local name = (ability and (ability.localName or ability.en)) or "?"
	if rank then return name .. " " .. rank end
	return name
end

-- Everything one beast teaches, read off the planner's reverse index.
local function TeachText(id)
	local names = {}
	for _, teach in ipairs(ns.Planner and ns.Planner.Teaches(id) or {}) do
		names[#names + 1] = AbilityText(teach.ability, teach.rank)
	end
	return table.concat(names, ", ")
end

-- What a family eats, in the client's language (the window's own diet labels).
local function DietText(family)
	local foods = {}
	for _, key in ipairs(family and family.diet or {}) do
		if kit.DIET[key] then foods[#foods + 1] = kit.DIET[key] end
	end
	return table.concat(foods, ", ")
end

-- The pill a fast beast shows after its name: its swing, and the name column
-- shrinks to make it room.
local function SetSpeedPill(row, atk)
	local fast = type(atk) == "number" and atk > 0 and atk < STANDARD_SWING
	row.speed:SetShown(fast)
	if not fast then
		row.name:SetWidth(row.nameBaseW)
		return
	end
	row.speed.label:SetText(kit.SpeedText(atk))
	row.speed:SetWidth(math.floor((row.speed.label:GetStringWidth() or 0) + 12))
	row.name:SetWidth(row.nameBaseW - row.speed:GetWidth() - 6)
	row.speed:ClearAllPoints()
	row.speed:SetPoint("LEFT", row.name, "LEFT",
		math.min(row.name:GetStringWidth() or 0, row.name:GetWidth() or 0) + 6, 0)
end

-- A card of the page: the panel colour inside a one-pixel rim.
local function PanelBox(parent)
	local card = CreateFrame("Frame", nil, parent)
	local edge = kit.PaintedTexture(card, "BACKGROUND", "line", nil, -1)
	edge:SetPoint("TOPLEFT", -1, 1)
	edge:SetPoint("BOTTOMRIGHT", 1, -1)
	local background = kit.PaintedTexture(card, "BACKGROUND", "panel")
	background:SetAllPoints()
	return card
end

-- The search row: an edit box and the three filter chips, from the right.
local function BuildSearch(parent)
	local row = CreateFrame("Frame", nil, parent)
	row:SetPoint("TOPLEFT", parent, "TOPLEFT", PAD, -12)
	row:SetPoint("TOPRIGHT", parent, "TOPRIGHT", -PAD, -12)
	row:SetHeight(SEARCH_H)
	search.row = row

	local box = CreateFrame("EditBox", nil, row)
	box:SetHeight(SEARCH_H)
	box:SetPoint("TOPLEFT", row, "TOPLEFT", 0, 0)
	box:SetPoint("BOTTOMLEFT", row, "BOTTOMLEFT", 0, 0)
	box:SetAutoFocus(false)
	box:EnableMouse(true)
	if box.SetMaxLetters then box:SetMaxLetters(48) end
	if box.SetTextInsets then box:SetTextInsets(9, 9, 0, 0) end
	if box.SetFontObject then pcall(box.SetFontObject, box, kit.Font("body")) end
	local background = kit.PaintedTexture(box, "BACKGROUND", "panel")
	background:SetAllPoints()
	local edge = kit.PaintedTexture(box, "BACKGROUND", "line", nil, -1)
	edge:SetPoint("TOPLEFT", -1, 1)
	edge:SetPoint("BOTTOMRIGHT", 1, -1)

	local placeholder = box:CreateFontString(nil, "ARTWORK", kit.Font("small"))
	placeholder:SetPoint("LEFT", 9, 0)
	placeholder:SetPoint("RIGHT", box, "RIGHT", -9, 0)
	placeholder:SetJustifyH("LEFT")
	placeholder:SetWordWrap(false)
	placeholder:SetText(L["Search a beast (name or zone)…"])
	search.box = box
	search.placeholder = placeholder

	local function RefreshPlaceholder()
		placeholder:SetShown((search.text == "") and not search.focused)
	end
	box:SetScript("OnEditFocusGained", function()
		search.focused = true
		RefreshPlaceholder()
	end)
	box:SetScript("OnEditFocusLost", function()
		search.focused = false
		RefreshPlaceholder()
	end)
	box:SetScript("OnEscapePressed", function(self) self:ClearFocus() end)
	box:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
	box:SetScript("OnTextChanged", function(self)
		search.text = self:GetText() or ""
		RefreshPlaceholder()
		Refilter()
	end)
	placeholder:Show()

	local definitions = {
		{ key = "faster", label = L["Faster"] },
		{ key = "family", label = L["Same family"] },
		{ key = "level", label = L["At my level"] },
	}
	local total = 0
	for index, definition in ipairs(definitions) do
		local chip = CreateFrame("Button", nil, row)
		chip:SetHeight(CHIP_H)
		chip.key = definition.key
		chip.pill = kit.Pill(chip, "BACKGROUND")
		chip.hover = kit.Pill(chip, "HIGHLIGHT")
		chip.label = chip:CreateFontString(nil, "ARTWORK", kit.Font("label"))
		chip.label:SetPoint("CENTER", 0, 0)
		chip.label:SetText(definition.label)
		chip.width = math.max(58, math.floor((chip.label:GetStringWidth() or 0) + 24))
		chip:SetWidth(chip.width)
		chip:SetScript("OnClick", function(self)
			filters[self.key] = not filters[self.key]
			PetView.Paint()
			Refilter()
		end)
		search.chips[index] = chip
		total = total + chip.width + (index > 1 and CHIP_GAP or 0)
	end
	local offset = 0
	for index = #definitions, 1, -1 do
		local chip = search.chips[index]
		chip:SetPoint("RIGHT", row, "RIGHT", -offset, 0)
		offset = offset + chip.width + CHIP_GAP
	end
	box:SetPoint("RIGHT", row, "RIGHT", -(total + GAP), 0)
end

-- The results list: one clickable row per beast, then a count of the rest.
local function BuildList(parent)
	local card = PanelBox(parent)
	card:SetPoint("TOPLEFT", parent, "TOPLEFT", PAD, -(12 + SEARCH_H + GAP))
	card:SetPoint("BOTTOMLEFT", parent, "BOTTOMLEFT", PAD, 14)
	card:SetWidth(LEFT_W)
	list.card = card

	for index = 1, MAX_ROWS do
		local row = CreateFrame("Button", nil, card)
		row:SetHeight(ROW_H)
		row:SetPoint("TOPLEFT", card, "TOPLEFT", 0, -((index - 1) * ROW_H))
		row:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, -((index - 1) * ROW_H))
		local hover = kit.PaintedTexture(row, "HIGHLIGHT", "text", 0.05)
		hover:SetAllPoints()
		row.selected = row:CreateTexture(nil, "BACKGROUND")
		row.selected:SetAllPoints()
		row.selected:Hide()
		row.portrait = row:CreateTexture(nil, "ARTWORK")
		row.portrait:SetPoint("LEFT", 10, 0)
		row.portrait:SetSize(20, 20)
		kit.RoundPortrait(row, row.portrait)
		row.name = row:CreateFontString(nil, "ARTWORK", kit.Font("strong"))
		row.name:SetPoint("LEFT", 36, 0)
		row.name:SetWidth(NAME_W)
		row.name:SetJustifyH("LEFT")
		row.name:SetWordWrap(false)
		row.nameBaseW = NAME_W
		row.speed = CreateFrame("Frame", nil, row)
		row.speed:SetHeight(SPEED_PILL_H)
		row.speed.pill = kit.Pill(row.speed, "BACKGROUND")
		row.speed.label = row.speed:CreateFontString(nil, "ARTWORK", kit.Font("label"))
		row.speed.label:SetPoint("CENTER", 0, 0)
		row.speed:Hide()
		row.level = row:CreateFontString(nil, "ARTWORK", kit.Font("body"))
		row.level:SetPoint("RIGHT", -10, 0)
		row.level:SetWidth(46)
		row.level:SetJustifyH("RIGHT")
		row.level:SetWordWrap(false)
		row:SetScript("OnClick", function(self)
			if self.id then
				selectedId = self.id
				Refilter()
			end
		end)
		row:Hide()
		list.rows[index] = row
	end

	list.more = kit.PaintedText(card, "small", "muted")
	list.more:SetPoint("TOPLEFT", card, "TOPLEFT", 36, -(MAX_ROWS * ROW_H))
	list.more:SetWidth(LEFT_W - 46)
	list.more:SetJustifyH("LEFT")
	list.more:Hide()

	list.empty = kit.PaintedText(card, "small", "muted")
	list.empty:SetPoint("TOPLEFT", card, "TOPLEFT", 16, -10)
	list.empty:SetWidth(LEFT_W - 32)
	list.empty:SetJustifyH("LEFT")
	list.empty:SetWordWrap(true)
	list.empty:SetText(L["No beast matches these filters."])
	list.empty:Hide()
end

-- The duel card: the pet and the beast face to face, then four bars, a note
-- when both share a family, and the footer with what the beast teaches.
local function BuildDuel(parent)
	local card = PanelBox(parent)
	card:SetPoint("TOPLEFT", parent, "TOPLEFT", PAD + LEFT_W + GAP, -(12 + SEARCH_H + GAP))
	card:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", -PAD, 14)
	duel.card = card

	local header = CreateFrame("Frame", nil, card)
	header:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -12)
	header:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, -12)
	header:SetHeight(PORTRAIT)
	duel.header = header

	local petHolder = CreateFrame("Frame", nil, header)
	petHolder:SetSize(PORTRAIT, PORTRAIT)
	petHolder:SetPoint("LEFT", 0, 0)
	local petRing = petHolder:CreateTexture(nil, "BACKGROUND")
	petRing:SetTexture(kit.disc)
	petRing:SetAllPoints()
	kit.PaintVertex(petRing, "accent")
	duel.petPortrait = petHolder:CreateTexture(nil, "ARTWORK")
	duel.petPortrait:SetPoint("TOPLEFT", 2, -2)
	duel.petPortrait:SetPoint("BOTTOMRIGHT", -2, 2)
	kit.RoundPortrait(petHolder, duel.petPortrait)
	duel.petName = card:CreateFontString(nil, "ARTWORK", kit.Font("name"))
	duel.petName:SetPoint("TOPLEFT", petHolder, "TOPRIGHT", 12, -4)
	duel.petName:SetWidth(HEADER_TEXT_W)
	duel.petName:SetJustifyH("LEFT")
	duel.petName:SetWordWrap(false)
	duel.petLine = card:CreateFontString(nil, "ARTWORK", kit.Font("small"))
	duel.petLine:SetPoint("TOPLEFT", duel.petName, "BOTTOMLEFT", 0, -4)
	duel.petLine:SetWidth(HEADER_TEXT_W)
	duel.petLine:SetJustifyH("LEFT")
	duel.petLine:SetWordWrap(false)

	local targetHolder = CreateFrame("Frame", nil, header)
	targetHolder:SetSize(PORTRAIT, PORTRAIT)
	targetHolder:SetPoint("RIGHT", 0, 0)
	local targetRing = targetHolder:CreateTexture(nil, "BACKGROUND")
	targetRing:SetTexture(kit.disc)
	targetRing:SetAllPoints()
	kit.PaintVertex(targetRing, "alt")
	duel.targetPortrait = targetHolder:CreateTexture(nil, "ARTWORK")
	duel.targetPortrait:SetPoint("TOPLEFT", 2, -2)
	duel.targetPortrait:SetPoint("BOTTOMRIGHT", -2, 2)
	kit.RoundPortrait(targetHolder, duel.targetPortrait)
	duel.targetName = card:CreateFontString(nil, "ARTWORK", kit.Font("name"))
	duel.targetName:SetPoint("TOPRIGHT", targetHolder, "TOPLEFT", -12, -4)
	duel.targetName:SetWidth(HEADER_TEXT_W)
	duel.targetName:SetJustifyH("RIGHT")
	duel.targetName:SetWordWrap(false)
	duel.targetLine = card:CreateFontString(nil, "ARTWORK", kit.Font("small"))
	duel.targetLine:SetPoint("TOPRIGHT", duel.targetName, "BOTTOMRIGHT", 0, -4)
	duel.targetLine:SetWidth(HEADER_TEXT_W)
	duel.targetLine:SetJustifyH("RIGHT")
	duel.targetLine:SetWordWrap(false)

	duel.vs = card:CreateFontString(nil, "ARTWORK", kit.Font("label"))
	duel.vs:SetPoint("CENTER", header, "CENTER", 0, 0)
	duel.vs:SetText(L["vs"])

	local top = 12 + PORTRAIT + 16
	for index = 1, 4 do
		local row = CreateFrame("Frame", nil, card)
		row:SetHeight(STAT_ROW_H)
		row:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -(top + (index - 1) * STAT_ROW_H))
		row:SetPoint("TOPRIGHT", card, "TOPRIGHT", -12, -(top + (index - 1) * STAT_ROW_H))
		row.label = row:CreateFontString(nil, "ARTWORK", kit.Font("label"))
		row.label:SetPoint("CENTER", row, "TOP", 0, -(BAR_LINE + BAR_H / 2))
		row.tag = row:CreateFontString(nil, "ARTWORK", kit.Font("small"))
		row.tag:SetPoint("TOP", row.label, "BOTTOM", 0, -2)
		row.tag:Hide()
		row.petValue = row:CreateFontString(nil, "ARTWORK", kit.Font("strong"))
		row.petValue:SetPoint("TOPRIGHT", row, "TOP", -CENTER_GAP, 0)
		row.petValue:SetJustifyH("RIGHT")
		row.targetValue = row:CreateFontString(nil, "ARTWORK", kit.Font("strong"))
		row.targetValue:SetPoint("TOPLEFT", row, "TOP", CENTER_GAP, 0)
		row.targetValue:SetJustifyH("LEFT")
		row.delta = row:CreateFontString(nil, "ARTWORK", kit.Font("small"))
		row.delta:SetPoint("LEFT", row.targetValue, "RIGHT", 6, 0)
		row.delta:SetJustifyH("LEFT")
		row.petBar = row:CreateTexture(nil, "BACKGROUND")
		row.petBar:SetHeight(BAR_H)
		row.petBar:SetPoint("TOPRIGHT", row, "TOP", -CENTER_GAP, -BAR_LINE)
		row.targetBar = row:CreateTexture(nil, "BACKGROUND")
		row.targetBar:SetHeight(BAR_H)
		row.targetBar:SetPoint("TOPLEFT", row, "TOP", CENTER_GAP, -BAR_LINE)
		row:Hide()
		duel.rows[index] = row
	end

	duel.same = kit.PaintedText(card, "small", "muted")
	duel.same:SetPoint("TOPLEFT", card, "TOPLEFT", 12, -(top + 4 * STAT_ROW_H + 4))
	duel.same:SetWidth(RIGHT_W - 24)
	duel.same:SetJustifyH("LEFT")
	duel.same:SetWordWrap(true)
	duel.same:SetText(L["Same family: only the speed changes."])
	duel.same:Hide()

	local footer = CreateFrame("Frame", nil, card)
	footer:SetPoint("BOTTOMLEFT", card, "BOTTOMLEFT", 12, 12)
	footer:SetPoint("BOTTOMRIGHT", card, "BOTTOMRIGHT", -12, 12)
	footer:SetHeight(22)
	duel.mapButton = CreateFrame("Button", nil, footer)
	duel.mapButton:SetHeight(22)
	duel.mapButton.pill = kit.Pill(duel.mapButton, "BACKGROUND")
	duel.mapButton.hover = kit.Pill(duel.mapButton, "HIGHLIGHT")
	duel.mapButton.label = duel.mapButton:CreateFontString(nil, "ARTWORK", kit.Font("label"))
	duel.mapButton.label:SetPoint("CENTER", 0, 0)
	duel.mapButton.label:SetText(L["Show on map"])
	duel.mapButton:SetWidth(math.floor((duel.mapButton.label:GetStringWidth() or 0) + 24))
	duel.mapButton:SetPoint("RIGHT", footer, "RIGHT", 0, 0)
	duel.mapButton:SetScript("OnClick", function()
		if duel.target and ns.ui.OpenMap then ns.ui.OpenMap(duel.target) end
	end)
	duel.footer = footer:CreateFontString(nil, "ARTWORK", kit.Font("small"))
	duel.footer:SetPoint("LEFT", 0, 0)
	duel.footer:SetPoint("RIGHT", duel.mapButton, "LEFT", -10, 0)
	duel.footer:SetJustifyH("LEFT")
	duel.footer:SetWordWrap(false)

	duel.empty = kit.PaintedText(card, "small", "muted")
	duel.empty:SetPoint("CENTER", card, "CENTER", 0, 0)
	duel.empty:SetWidth(RIGHT_W - 40)
	duel.empty:SetJustifyH("CENTER")
	duel.empty:SetWordWrap(true)
	duel.empty:SetText(L["No beast matches these filters."])
	duel.empty:Hide()
end

-- No beast to show: the duel card keeps its panel, emptied.
local function HideDuel()
	duel.petName:SetText("")
	duel.petLine:SetText("")
	duel.targetName:SetText("")
	duel.targetLine:SetText("")
	duel.petPortrait:SetTexture(nil)
	duel.targetPortrait:SetTexture(nil)
	for _, row in ipairs(duel.rows) do row:Hide() end
	duel.same:Hide()
	duel.footer:SetText("")
	duel.mapButton:Hide()
	duel.target = nil
	duel.empty:Show()
end

-- The duel: the two identities, then the four bars normalised to the larger of
-- the two values. A figure the client hides shows "?" and keeps its target off.
local function RenderDuel(entry)
	local target = entry.beast or {}
	local targetFamily = ns.families and ns.families[target.family] or nil
	local petFamily = current.family
	local swing = current.swing
	local targetSwing = (type(target.atk) == "number" and target.atk > 0) and target.atk or STANDARD_SWING

	duel.target = entry
	duel.petName:SetText(current.pet.name or current.familyName or L["Pet"])
	local petParts = {}
	if current.familyName then petParts[#petParts + 1] = current.familyName end
	if current.pet.level then petParts[#petParts + 1] = L["level %d"]:format(current.pet.level) end
	petParts[#petParts + 1] = L["current"]
	duel.petLine:SetText(table.concat(petParts, " · "))

	duel.targetName:SetText(entry.name or "?")
	local targetParts = {}
	if target.family then targetParts[#targetParts + 1] = ns.Pet.DisplayName(target.family) end
	if entry.levelText then targetParts[#targetParts + 1] = L["level %s"]:format(entry.levelText) end
	if entry.zoneName and entry.zoneName ~= "" then targetParts[#targetParts + 1] = entry.zoneName end
	duel.targetLine:SetText(table.concat(targetParts, " · "))

	if type(SetPortraitTexture) == "function" then
		pcall(SetPortraitTexture, duel.petPortrait, "pet")
	elseif current.family and (current.family.icon or current.family.iconId) then
		duel.petPortrait:SetTexture(current.family.icon or current.family.iconId)
	end
	kit.SetBeastPortrait(duel.targetPortrait, target, targetFamily)

	local low, high = PetDamage()
	local average = (low and high) and (low + high) / 2 or nil
	local health = Number(Guard(UnitHealthMax, "pet"))
	local armor = Number(Guard(UnitArmor, "pet"))
	local petDps = (average and swing) and average / swing or nil
	local targetDps
	if average and targetFamily then
		local targetMod = FamilyMod(targetFamily, "dmg") or 0
		local currentMod = FamilyMod(petFamily, "dmg") or 0
		targetDps = average * (1 + targetMod / 100) / (1 + currentMod / 100) / targetSwing
	end
	local targetHealth = Estimate(health, targetFamily, petFamily, "health")
	local targetArmor = Estimate(armor, targetFamily, petFamily, "armor")

	local rows = {
		{
			label = L["Hits / s"],
			petValue = (swing and swing > 0) and 1 / swing or nil,
			targetValue = 1 / targetSwing,
			petText = swing and kit.SpeedText(swing) or "?",
			targetText = kit.SpeedText(targetSwing),
		},
		{
			label = L["DPS"],
			tag = L["estimated"],
			petValue = petDps,
			targetValue = targetDps,
			petText = ValueText(petDps),
			targetText = ValueText(targetDps),
		},
		{
			label = L["Health"],
			petValue = health,
			targetValue = targetHealth,
			petText = ValueText(health),
			targetText = ValueText(targetHealth),
		},
		{
			label = L["Armor"],
			petValue = armor,
			targetValue = targetArmor,
			petText = ValueText(armor),
			targetText = ValueText(targetArmor),
		},
	}

	for index, row in ipairs(duel.rows) do
		local data = rows[index]
		row:Show()
		row.label:SetText(data.label)
		row.tag:SetShown(data.tag ~= nil)
		if data.tag then row.tag:SetText(data.tag) end
		row.petValue:SetText(data.petText)
		local hasPet = data.petValue ~= nil
		local targetShown = hasPet and data.targetValue ~= nil
		row.targetValue:SetShown(targetShown)
		if targetShown then row.targetValue:SetText(data.targetText) end
		local deltaText, tone
		if hasPet and data.targetValue then
			deltaText, tone = kit.SignedPercent(Round((data.targetValue / data.petValue - 1) * 100))
		end
		row.delta:SetShown(deltaText ~= nil)
		if deltaText then row.delta:SetText(deltaText) end
		row.deltaTone = tone
		row.targetTone = tone or "muted"
		local maxValue = math.max(data.petValue or 0, data.targetValue or 0)
		local draw = hasPet and maxValue > 0
		row.petBar:SetShown(draw)
		row.targetBar:SetShown(draw and data.targetValue ~= nil)
		if draw then
			row.petBar:SetWidth(math.max(1, math.floor(BAR_ZONE * data.petValue / maxValue + 0.5)))
			if data.targetValue then
				row.targetBar:SetWidth(math.max(1, math.floor(BAR_ZONE * data.targetValue / maxValue + 0.5)))
			end
		end
	end

	duel.same:SetShown(target.family ~= nil and target.family == current.familyId)

	local teach = TeachText(entry.id)
	local diet = DietText(targetFamily)
	duel.footer:SetText(L["Teaches: %s"]:format(teach ~= "" and teach or "—")
		.. " · " .. L["Eats:"] .. " " .. (diet ~= "" and diet or "—"))
	duel.mapButton:SetShown(entry.map ~= nil)
	duel.empty:Hide()
end

-- Every beast the filters keep, fastest first, then the lowest level. The
-- "tameable at your level" filter is the same rule Planner.Evaluate applies.
local function BuildFound()
	local found = {}
	local swing = current.swing or STANDARD_SWING
	local familyId = current.familyId
	local query = Fold(search.text)
	-- A name the hunter types comes before the level: the level part of the
	-- "At my level" filter then steps aside, so a beast above their level still
	-- shows, marked as such in the list.
	local levelCap = filters.level and query == "" and current.level or nil
	for id, beast in pairs(ns.beasts or {}) do
		if type(beast) == "table" then
			local atk = beast.atk
			local keep = true
			if filters.faster then
				keep = type(atk) == "number" and atk > 0 and atk < swing
			end
			if keep and filters.family then
				keep = type(familyId) == "number" and beast.family == familyId
			end
			if keep then
				local entry = ns.Planner.Evaluate(id, beast, {
					playerLevel = levelCap,
					faction = current.faction,
					filters = filters.level and { tameable = true } or {},
				})
				if entry and Matches(entry, query) then found[#found + 1] = entry end
			end
		end
	end
	table.sort(found, function(a, b)
		local left, right = a.beast.atk or STANDARD_SWING, b.beast.atk or STANDARD_SWING
		if left ~= right then return left < right end
		if a.minLevel ~= b.minLevel then return a.minLevel < b.minLevel end
		if a.name ~= b.name then return a.name < b.name end
		return (a.id or 0) < (b.id or 0)
	end)
	return found
end

-- Rebuilds the list and the duel from the filters and the search box. Called by
-- the search keystroke, a chip click, a row click and the page's own render.
function Refilter()
	if not (list.card and duel.card and current.pet) then return end
	local found = BuildFound()
	local total = #found
	local shown = math.min(total, MAX_ROWS)
	local chosen
	if selectedId then
		for index = 1, shown do
			if found[index].id == selectedId then chosen = found[index] end
		end
	end
	if not chosen and shown > 0 then chosen = found[1] end
	selectedId = chosen and chosen.id or nil

	for index, row in ipairs(list.rows) do
		local entry = found[index]
		row.entry = entry
		row:SetShown(entry ~= nil)
		if entry then
			row.id = entry.id
			row.name:SetText(entry.name)
			row.level:SetText(entry.levelText or "")
			kit.SetBeastPortrait(row.portrait, entry.beast, ns.families and ns.families[entry.beast.family])
			SetSpeedPill(row, entry.beast.atk)
		else
			row.id = nil
		end
	end

	list.empty:SetShown(total == 0)
	if total > shown then
		list.more:SetText(L["+%d others"]:format(total - shown))
		list.more:ClearAllPoints()
		list.more:SetPoint("TOPLEFT", list.card, "TOPLEFT", 36, -(shown * ROW_H + 4))
		list.more:Show()
	else
		list.more:Hide()
	end

	if chosen then RenderDuel(chosen) else HideDuel() end
	PetView.Paint()
end

function PetView.Build()
	if page then return page end
	local UI = ns.ui
	if not (UI and UI.frame and kit and type(CreateFrame) == "function") then return nil end
	page = kit.cover(UI.frame, "bg")
	page:SetPoint("TOPLEFT", UI.frame, "TOPLEFT", 1, -kit.pageTop)
	page:SetPoint("BOTTOMRIGHT", UI.frame, "BOTTOMRIGHT", -1, 1)
	emptyText = kit.PaintedText(page, "small", "muted")
	emptyText:SetPoint("TOPLEFT", page, "TOPLEFT", PAD, -20)
	emptyText:SetWidth(kit.pageWidth - 2 * PAD)
	emptyText:SetJustifyH("LEFT")
	emptyText:SetWordWrap(true)
	emptyText:Hide()
	BuildSearch(page)
	BuildList(page)
	BuildDuel(page)
	return page
end

function PetView.Render(open)
	if not open then
		if page then page:Hide() end
		return
	end
	if not page and not PetView.Build() then return end
	page:Show()

	local state = ns.state or {}
	local pet = state.pet or {}
	local familyId = pet.familyId
	local family = familyId and ns.families and ns.families[familyId] or nil
	local familyName = familyId and ns.Pet.DisplayName(familyId) or nil
	local level = ns.PlayerLevel and ns.PlayerLevel() or nil
	local swing = Number(Guard(UnitAttackSpeed, "pet"))
	local faction = ns.PlayerFaction and ns.PlayerFaction() or nil

	if not pet.exists then
		kit.SetHeader(L["My pet"], "", L["No pet out — bring out your pet to see what it can learn."])
		search.row:Hide()
		list.card:Hide()
		duel.card:Hide()
		emptyText:SetText(L["No pet out — bring out your pet to see what it can learn."])
		emptyText:Show()
		return
	end
	emptyText:Hide()
	search.row:Show()
	list.card:Show()
	duel.card:Show()

	local header = {}
	if familyName then header[#header + 1] = familyName end
	if pet.level then header[#header + 1] = L["level %d"]:format(pet.level) end
	kit.SetHeader(L["My pet"], "", table.concat(header, " · "))

	current.pet = pet
	current.familyId = familyId
	current.family = family
	current.familyName = familyName
	current.level = level
	current.faction = faction
	current.swing = swing

	Refilter()
end

-- The tones read off the filters and the duel: chips, selection, bars and the
-- delta beside the target's value. Paint runs after every render and on a theme
-- switch, so the whole page repaints at once.
function PetView.Paint()
	if not page then return end
	-- A beast above the hunter's level shows only while the search text hides
	-- the level filter: its level then reads in the warning tone.
	local overLevel = filters.level and Fold(search.text) ~= "" and current.level ~= nil
	if search.box then kit.SetTextColor(search.box, "text") end
	if search.placeholder then kit.SetTextColor(search.placeholder, "muted") end
	for _, chip in ipairs(search.chips) do
		local on = filters[chip.key]
		kit.SetPillColor(chip.pill, on and "accent" or "alt")
		kit.SetPillColor(chip.hover, "text", 0.08)
		kit.SetTextColor(chip.label, on and "onAccent" or "dim")
	end
	for _, row in ipairs(list.rows) do
		local chosen = row.id ~= nil and row.id == selectedId
		row.selected:SetShown(chosen)
		if chosen then kit.SetTextureColor(row.selected, "accent", 0.10) end
		if row.entry then
			local above = overLevel and (row.entry.minLevel or 0) > current.level
			kit.SetTextColor(row.name, "npc")
			kit.SetTextColor(row.level, above and "danger" or "dim")
			kit.SetPillColor(row.speed.pill, "ok", 0.16)
			kit.SetTextColor(row.speed.label, "ok")
		end
	end
	kit.SetTextColor(duel.petName, "text")
	kit.SetTextColor(duel.petLine, "muted")
	kit.SetTextColor(duel.vs, "accent")
	kit.SetTextColor(duel.targetName, "npc")
	kit.SetTextColor(duel.targetLine, "place")
	for _, row in ipairs(duel.rows) do
		if row:IsShown() then
			kit.SetTextColor(row.label, "muted")
			kit.SetTextColor(row.tag, "dim")
			kit.SetTextColor(row.petValue, "text")
			kit.SetTextColor(row.targetValue, "text")
			kit.SetTextColor(row.delta, row.deltaTone or "muted")
			kit.SetTextureColor(row.petBar, "accent")
			kit.SetTextureColor(row.targetBar, row.targetTone or "muted")
		end
	end
	kit.SetTextColor(duel.same, "muted")
	kit.SetTextColor(duel.footer, "dim")
	kit.SetPillColor(duel.mapButton.pill, "alt")
	kit.SetPillColor(duel.mapButton.hover, "text", 0.08)
	kit.SetTextColor(duel.mapButton.label, "dim")
end
