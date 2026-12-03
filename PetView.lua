-- Atlas de chasse · the pet page: the hunter's own beast against its family,
-- then the beasts of that family that swing faster and can be tamed at the
-- hunter's level. It covers the body under the tabs, like the "Here" and hidden
-- pets pages. Every pet value goes through the guarded readers of Pet.lua: a
-- value the client hides or does not give takes its field with it.
local _, ns = ...

local L = ns.L
local kit = ns.ui.kit
local Guard = ns.Pet.Guard

local PetView = {}
ns.petView = PetView

-- Measurements of the page, in the window's own units.
local PAD = 18
local GAP = 12
local CARD_H = 104
local PET_CARD_W = 300
local PORTRAIT = 56
local BADGE_H = 15
local BADGE_GAP = 6
local LIST_HEAD_H = 26
local ROW_H = 24
local MAX_ROWS = 8
local NAME_W = 250
local SPEED_PILL_H = 14
-- The standard beast swing the family is read against.
local STANDARD_SWING = 2
-- What the client calls the three states of a pet's happiness, worst first.
local HAPPINESS = { L["Unhappy"], L["Content"], L["Happy"] }

local page, emptyText
local petCard, petPortrait, petName, petLine, petBadges
local familyCard, familyRows = nil, {}
local listCard, listRows, listSummary = nil, {}, nil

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

-- Every beast of the family that swings faster than `swing` and can be tamed
-- at the hunter's level, fastest first, then the lowest level. Read through
-- Planner.Evaluate, the filter the "Tameable at your level" chip applies.
local function FasterBeasts(familyId, swing, playerLevel, faction)
	local found = {}
	if type(familyId) ~= "number" then return found end
	for id, beast in pairs(ns.beasts or {}) do
		if type(beast) == "table" and beast.family == familyId then
			local atk = beast.atk
			if type(atk) == "number" and atk > 0 and atk < swing then
				local entry = ns.Planner.Evaluate(id, beast, {
					playerLevel = playerLevel,
					faction = faction,
					filters = { tameable = true },
				})
				if entry then found[#found + 1] = entry end
			end
		end
	end
	table.sort(found, function(a, b)
		if a.beast.atk ~= b.beast.atk then return a.beast.atk < b.beast.atk end
		if a.minLevel ~= b.minLevel then return a.minLevel < b.minLevel end
		if a.name ~= b.name then return a.name < b.name end
		return (a.id or 0) < (b.id or 0)
	end)
	return found
end

-- The pill a fast beast shows after its name: its swing, and the name column
-- shrinks to make it room.
local function SetSpeedPill(row, atk)
	local fast = type(atk) == "number" and atk > 0 and atk < STANDARD_SWING
	row.speed:SetShown(fast)
	if not fast then
		row.name:SetWidth(NAME_W)
		return
	end
	row.speed.label:SetText(kit.SpeedText(atk))
	row.speed:SetWidth(math.floor((row.speed.label:GetStringWidth() or 0) + 12))
	row.name:SetWidth(NAME_W - row.speed:GetWidth() - 6)
	row.speed:ClearAllPoints()
	row.speed:SetPoint("LEFT", row.name, "LEFT",
		math.min(row.name:GetStringWidth() or 0, NAME_W) + 6, 0)
end

-- The one line under the list: what the pet already swings at, and how far the
-- family goes faster at the hunter's level.
local function SummaryText(familyName, swing, count, firstName)
	if count == 0 then return L["No faster %s at your level."]:format(familyName) end
	if not swing then return L["%d beasts under 2.0 s at your level."]:format(count) end
	local speed = kit.SpeedText(swing)
	if count == 1 then
		return L["Your pet already swings at %s: only %s is faster."]:format(speed, firstName)
	end
	return L["Your pet already swings at %s: %d beasts are faster."]:format(speed, count)
end

-- A card of the page: the panel colour inside a one-pixel rim.
local function Panel(parent, width, height)
	local card = CreateFrame("Frame", nil, parent)
	card:SetSize(width, height)
	local edge = kit.PaintedTexture(card, "BACKGROUND", "line", nil, -1)
	edge:SetPoint("TOPLEFT", -1, 1)
	edge:SetPoint("BOTTOMRIGHT", 1, -1)
	local background = kit.PaintedTexture(card, "BACKGROUND", "panel")
	background:SetAllPoints()
	return card
end

-- The hunter's pet: its face in an accent ring, its name, family, level and
-- role, then the badges the client can fill.
local function BuildPetCard(parent)
	local card = Panel(parent, PET_CARD_W, CARD_H)
	card:SetPoint("TOPLEFT", parent, "TOPLEFT", PAD, -16)

	local holder = CreateFrame("Frame", nil, card)
	holder:SetSize(PORTRAIT, PORTRAIT)
	holder:SetPoint("TOPLEFT", card, "TOPLEFT", 16, -20)
	local ring = holder:CreateTexture(nil, "BACKGROUND")
	ring:SetTexture(kit.disc)
	ring:SetAllPoints()
	kit.PaintVertex(ring, "accent")
	petPortrait = holder:CreateTexture(nil, "ARTWORK")
	petPortrait:SetPoint("TOPLEFT", 2, -2)
	petPortrait:SetPoint("BOTTOMRIGHT", -2, 2)
	if holder.CreateMaskTexture and petPortrait.AddMaskTexture then
		local mask = holder:CreateMaskTexture()
		mask:SetTexture(kit.disc, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		mask:SetAllPoints(petPortrait)
		pcall(petPortrait.AddMaskTexture, petPortrait, mask)
	end

	local textW = PET_CARD_W - 16 - PORTRAIT - 30
	petName = kit.PaintedText(card, "title", "text")
	petName:SetPoint("TOPLEFT", holder, "TOPRIGHT", 14, -4)
	petName:SetWidth(textW)
	petName:SetJustifyH("LEFT")
	petName:SetWordWrap(false)
	petLine = kit.PaintedText(card, "small", "muted")
	petLine:SetPoint("TOPLEFT", petName, "BOTTOMLEFT", 0, -4)
	petLine:SetWidth(textW)
	petLine:SetJustifyH("LEFT")
	petLine:SetWordWrap(true)

	petBadges = CreateFrame("Frame", nil, card)
	petBadges:SetHeight(BADGE_H)
	petBadges:SetPoint("TOPLEFT", holder, "BOTTOMLEFT", 0, -10)
	for index = 1, 2 do
		local badge = CreateFrame("Frame", nil, petBadges)
		badge:SetHeight(BADGE_H)
		local background = kit.PaintedTexture(badge, "BACKGROUND", "alt")
		background:SetAllPoints()
		badge.label = kit.PaintedText(badge, "label", "muted")
		badge.label:SetPoint("CENTER", 0, 0)
		badge:Hide()
		petBadges[index] = badge
	end
	return card
end

-- The pet against its family: its swing, its damage, its health and armour,
-- each beside what the family gives or takes.
local function BuildFamilyCard(parent, width)
	local card = Panel(parent, width, CARD_H)
	card:SetPoint("TOPLEFT", petCard, "TOPRIGHT", GAP, 0)
	card.title = kit.PaintedText(card, "label", "muted")
	card.title:SetPoint("TOPLEFT", 14, -12)
	card.title:SetText(L["Your pet against its family"])
	for index = 1, 3 do
		local row = CreateFrame("Frame", nil, card)
		row:SetPoint("TOPLEFT", card, "TOPLEFT", 14, -(32 + (index - 1) * 22))
		row:SetPoint("TOPRIGHT", card, "TOPRIGHT", -14, -(32 + (index - 1) * 22))
		row:SetHeight(18)
		row.label = kit.PaintedText(row, "small", "muted")
		row.label:SetPoint("LEFT", 0, 0)
		row.label:SetWidth(108)
		row.label:SetJustifyH("LEFT")
		row.value = row:CreateFontString(nil, "ARTWORK", kit.Font("strong"))
		row.value:SetPoint("LEFT", 116, 0)
		row.value:SetWidth(140)
		row.value:SetJustifyH("LEFT")
		row.hint = kit.PaintedText(row, "small", "muted")
		row.hint:SetPoint("LEFT", 262, 0)
		row.hint:SetPoint("RIGHT", row, "RIGHT", 0, 0)
		row.hint:SetJustifyH("LEFT")
		row:Hide()
		familyRows[index] = row
	end
	return card
end

-- The beasts of the family that swing faster: one clickable row each, the same
-- row the abilities table draws, and the summary line under the card.
local function BuildListCard(parent, width)
	local card = Panel(parent, width, LIST_HEAD_H + ROW_H)
	card:SetPoint("TOPLEFT", parent, "TOPLEFT", PAD, -(16 + CARD_H + GAP))
	card.title = kit.PaintedText(card, "label", "text")
	card.title:SetPoint("TOPLEFT", 16, -11)

	for index = 1, MAX_ROWS do
		local row = CreateFrame("Button", nil, card)
		row:SetHeight(ROW_H)
		row:SetPoint("TOPLEFT", card, "TOPLEFT", 0, -(LIST_HEAD_H + (index - 1) * ROW_H))
		row:SetPoint("TOPRIGHT", card, "TOPRIGHT", 0, -(LIST_HEAD_H + (index - 1) * ROW_H))
		local hover = kit.PaintedTexture(row, "HIGHLIGHT", "text", 0.05)
		hover:SetAllPoints()
		row.portrait = row:CreateTexture(nil, "ARTWORK")
		row.portrait:SetPoint("LEFT", 16, 0)
		row.portrait:SetSize(20, 20)
		kit.RoundPortrait(row, row.portrait)
		row.name = row:CreateFontString(nil, "ARTWORK", kit.Font("strong"))
		row.name:SetPoint("LEFT", 44, 0)
		row.name:SetWidth(NAME_W)
		row.name:SetJustifyH("LEFT")
		row.name:SetWordWrap(false)
		row.speed = CreateFrame("Frame", nil, row)
		row.speed:SetHeight(SPEED_PILL_H)
		row.speed.pill = kit.Pill(row.speed, "BACKGROUND")
		row.speed.label = row.speed:CreateFontString(nil, "ARTWORK", kit.Font("label"))
		row.speed.label:SetPoint("CENTER", 0, 0)
		row.speed:Hide()
		row.level = row:CreateFontString(nil, "ARTWORK", kit.Font("body"))
		row.level:SetPoint("LEFT", 600, 0)
		row.level:SetWidth(48)
		row.level:SetJustifyH("RIGHT")
		row.zone = row:CreateFontString(nil, "ARTWORK", kit.Font("body"))
		row.zone:SetPoint("LEFT", 664, 0)
		row.zone:SetPoint("RIGHT", row, "RIGHT", -16, 0)
		row.zone:SetJustifyH("LEFT")
		row.zone:SetWordWrap(false)
		row:SetScript("OnClick", function(self)
			if self.teach and ns.FocusRank then
				ns.FocusRank(self.teach.ability.key, self.teach.rank, self.id)
			end
		end)
		row:Hide()
		listRows[index] = row
	end

	listSummary = kit.PaintedText(parent, "small", "muted")
	listSummary:SetPoint("TOPLEFT", card, "BOTTOMLEFT", 2, -9)
	listSummary:SetWidth(width - 4)
	listSummary:SetJustifyH("LEFT")
	listSummary:SetWordWrap(true)
	return card
end

function PetView.Build()
	if page then return page end
	local UI = ns.ui
	if not (UI and UI.frame and kit and type(CreateFrame) == "function") then return nil end
	page = kit.cover(UI.frame, "bg")
	page:SetPoint("TOPLEFT", UI.frame, "TOPLEFT", 1, -kit.pageTop)
	page:SetPoint("BOTTOMRIGHT", UI.frame, "BOTTOMRIGHT", -1, 1)
	local contentW = kit.pageWidth - 2 * PAD
	petCard = BuildPetCard(page)
	familyCard = BuildFamilyCard(page, contentW - PET_CARD_W - GAP)
	listCard = BuildListCard(page, contentW)
	emptyText = kit.PaintedText(page, "small", "muted")
	emptyText:SetPoint("TOPLEFT", page, "TOPLEFT", PAD, -20)
	emptyText:SetWidth(contentW)
	emptyText:SetJustifyH("LEFT")
	emptyText:SetWordWrap(true)
	emptyText:Hide()
	return page
end

-- The pet card: its face, name, family line and the badges.
local function RenderPet(pet, family)
	local familyName = pet.familyId and ns.Pet.DisplayName(pet.familyId) or nil
	petName:SetText(pet.name or familyName or L["Pet"])
	local line = {}
	if familyName then line[#line + 1] = familyName end
	if pet.level then line[#line + 1] = L["level %d"]:format(pet.level) end
	local role = family and kit.Roles[family.role]
	if role then line[#line + 1] = role end
	petLine:SetText(table.concat(line, " · "))

	local badges = {}
	local happiness = Number(Guard(GetPetHappiness))
	if happiness and HAPPINESS[happiness] then badges[#badges + 1] = HAPPINESS[happiness] end
	if pet.loyalty then badges[#badges + 1] = L["Loyalty %s"]:format(pet.loyalty) end
	local x = 0
	for index, badge in ipairs(petBadges) do
		local text = badges[index]
		badge:SetShown(text ~= nil)
		if text then
			badge.label:SetText(text)
			badge:SetWidth(math.floor((badge.label:GetStringWidth() or 0) + 14))
			badge:ClearAllPoints()
			badge:SetPoint("TOPLEFT", petBadges, "TOPLEFT", x, 0)
			x = x + badge:GetWidth() + BADGE_GAP
		end
	end
	petBadges:SetShown(#badges > 0)

	if type(SetPortraitTexture) == "function" then
		pcall(SetPortraitTexture, petPortrait, "pet")
	elseif family and (family.icon or family.iconId) then
		petPortrait:SetTexture(family.icon or family.iconId)
	end
end

-- The family card: each figure the client gives, beside the family's own.
local function RenderFamily(family, swing)
	if not family then
		familyCard:Hide()
		return
	end
	familyCard:Show()
	local rows = {}
	if swing then
		rows[#rows + 1] = {
			label = L["Speed"],
			value = kit.SpeedText(swing),
			tone = swing < STANDARD_SWING and "ok" or "muted",
			hint = L["family: %s"]:format(kit.SpeedText(STANDARD_SWING)),
		}
	end
	local low, high = PetDamage()
	if low and high then
		local modifier, tone = kit.SignedPercent(family.dmg)
		rows[#rows + 1] = {
			label = L["Damage"],
			value = ("%d - %d"):format(low, high),
			hint = modifier and L["family: %s"]:format(modifier) or nil,
			hintTone = tone,
		}
	end
	local health = Number(Guard(UnitHealthMax, "pet"))
	local armor = Number(Guard(UnitArmor, "pet"))
	if health or armor then
		local modifier, tone = kit.SignedPercent(family.health)
		rows[#rows + 1] = {
			label = L["Health / Armor"],
			value = (health and tostring(health) or "?") .. " / " .. (armor and tostring(armor) or "?"),
			hint = modifier and L["family: %s"]:format(modifier) or nil,
			hintTone = tone,
		}
	end
	for index, row in ipairs(familyRows) do
		local data = rows[index]
		row:SetShown(data ~= nil)
		if data then
			row.label:SetText(data.label)
			row.value:SetText(data.value)
			row.value.tone = data.tone or "text"
			row.hint:SetText(data.hint or "")
			row.hint.tone = data.hintTone or "muted"
		end
	end
end

-- The list card: the faster beasts of the family, then the summary line.
local function RenderList(familyId, familyName, family, swing, level, faction)
	if not family then
		listCard:Hide()
		listSummary:Hide()
		return
	end
	listCard:Show()
	listCard.title:SetText(L["%s faster tameable at your level"]:format(familyName))
	local found = FasterBeasts(familyId, swing or STANDARD_SWING, level, faction)
	local shown = math.min(#found, MAX_ROWS)
	listCard:SetHeight(LIST_HEAD_H + math.max(1, shown) * ROW_H)
	for index, row in ipairs(listRows) do
		local entry = found[index]
		row.entry = entry
		row:SetShown(entry ~= nil)
		if entry then
			row.id = entry.id
			row.name:SetText(entry.name)
			row.level:SetText(entry.levelText or "")
			row.zone:SetText(entry.zoneName or "")
			kit.SetBeastPortrait(row.portrait, entry.beast, ns.families and ns.families[entry.beast.family])
			SetSpeedPill(row, entry.beast.atk)
			row.teach = ns.Planner.Teaches(entry.id)[1]
		end
	end
	listSummary:SetText(SummaryText(familyName, swing, #found, found[1] and found[1].name))
	listSummary:Show()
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
	local familyName = familyId and ns.Pet.DisplayName(familyId) or L["Pet"]
	local level = ns.PlayerLevel and ns.PlayerLevel() or nil
	local swing = Number(Guard(UnitAttackSpeed, "pet"))
	local faction = ns.PlayerFaction and ns.PlayerFaction() or nil

	if not pet.exists then
		kit.SetHeader(L["My pet"], "", L["No pet out — bring out your pet to see what it can learn."])
		for _, block in ipairs({ petCard, familyCard, listCard, listSummary }) do block:Hide() end
		emptyText:SetText(L["No pet out — bring out your pet to see what it can learn."])
		emptyText:Show()
		return
	end
	emptyText:Hide()

	local header = {}
	if familyName then header[#header + 1] = familyName end
	if pet.level then header[#header + 1] = L["level %d"]:format(pet.level) end
	kit.SetHeader(L["My pet"], "", table.concat(header, " · "))

	petCard:Show()
	RenderPet(pet, family)
	RenderFamily(family, swing)
	RenderList(familyId, familyName, family, swing, level, faction)
end

-- The tones read off the data and the pet: the family card's figures, the
-- list's rows and their speed pills.
function PetView.Paint()
	if not page then return end
	for _, row in ipairs(familyRows) do
		kit.SetTextColor(row.value, row.value.tone or "text")
		kit.SetTextColor(row.hint, row.hint.tone or "muted")
	end
	for _, row in ipairs(listRows) do
		if row.entry then
			kit.SetTextColor(row.name, "npc")
			kit.SetTextColor(row.level, "dim")
			kit.SetTextColor(row.zone, "place")
			kit.SetPillColor(row.speed.pill, "ok", 0.16)
			kit.SetTextColor(row.speed.label, "ok")
		end
	end
end
