-- Atlas de chasse · the window: pet card and ranks on the left, the beasts that
-- teach the chosen rank in the middle, the selected beast's stats card on the
-- right. Every coloured region takes its colour from the active theme, so a
-- theme switch repaints the open window through one function (UI.Paint).
local addonName, ns = ...
local L = ns.L

local UI = {}
ns.ui = UI

-----------------------------------------------------------------------------
-- Measurements (the mock is 880x512)
-----------------------------------------------------------------------------

local W, H = 960, 546
local SIDEBAR_W = 230
local CARD_H = 68
-- The header holds the title, the strip of every rank, then the rank's line.
local HEADER_H = 96
local RANK_PILL_W, RANK_PILL_H = 26, 20
-- Great Stamina and Natural Armor have ten ranks, the most of any ability.
local RANK_PILLS_MAX = 12
local TAB_H = 33
local CHIPS_H = 36
local CHIP_H = 22
local TABLE_HEAD_H = 26
local ROW_H = 21
local GROUP_HEAD_H = 22
local GROUP_GAP = 8
local BEAST_ROW_H = 24
local BEAST_MAX = 24
local TABLE_W = 364
-- The name column of the beast table, and the pill a fast beast adds after it.
local BEAST_NAME_W = 164
local SPEED_PILL_H = 14
-- The detail panel holds a stats card between the table and the window edge.
local DETAIL_W = W - SIDEBAR_W - TABLE_W - 26
local BADGE_H = 15
local BADGE_GAP = 6
local SPEED_BAR_H = 5
local STAT_BOX_H = 38
local STAT_BOX_GAP = 6
local MAP_W, MAP_H = 200, 133
local BUTTON_H = 24

-- The "Here" page: a two-column grid of cards the whole page scrolls through.
local HERE_PAD = 18
local HERE_CARD_H = 56
local HERE_CARD_GAP = 8
local HERE_SECTION_H = 26
-- The whole data set never holds more than 24 now-ranks and 17 later-ranks in
-- one zone, so a card pool this size shows every one of them.
local HERE_MAX = 24
-- Settled ranks are a memory, not a to-do: six of them, then a count.
local HERE_DONE_MAX = 6
local LEGEND_H = 32
local PILL_H = 16

-----------------------------------------------------------------------------
-- Media. Fonts live in Themes.lua so Alerts and Core share the same objects.
-----------------------------------------------------------------------------

local MEDIA = "Interface\\AddOns\\AtlasDeChasse\\Media\\"
local DISC = MEDIA .. "disc"
local WHITE = "Interface\\Buttons\\WHITE8X8"
local Font = ns.Font

local GROUPS = {
	{ key = "now", title = "Can learn now", max = 5 },
	{ key = "later", title = "Later", max = 5 },
	{ key = "trainer", title = "Pet trainer", max = 4 },
}

local CHIPS = {
	{ key = "tameable", label = "Tameable at your level", width = 152 },
	{ key = "faction", label = "My faction", width = 82 },
	{ key = "zone", label = "My zone", width = 74 },
	{ key = "dungeons", label = "Dungeons", width = 66 },
}

-- The "Here" page's sections, in reading order.
local HERE_SECTIONS = {
	{ key = "now", label = "Tame now", max = HERE_MAX },
	{ key = "later", label = "When you have the level", max = HERE_MAX },
	{ key = "done", label = "Already learned here", max = HERE_DONE_MAX },
}

-- What a family is good at and what it eats: the data's keys (role, diet), in
-- the client's language.
local ROLES = {
	offense = L["Offensive"],
	defense = L["Defensive"],
	general = L["General"],
}
local DIET = {
	meat = L["Meat"],
	fish = L["Fish"],
	cheese = L["Cheese"],
	bread = L["Bread"],
	fungus = L["Fungus"],
	fruit = L["Fruit"],
}
-- The family modifiers the stats card reads, and the heading each one gets.
local STAT_FIELDS = { "dmg", "armor", "health" }
local STAT_LABELS = { L["Damage"], L["Armor"], L["Health"] }

-- Where a fact comes from, as the window words it: the pill says where, the
-- meaning is the line the legend and the detail panel put next to it.
local SOURCES = {
	verified = { token = "ok", label = "Verified", meaning = "confirmed by taming" },
	seen = { token = "npc", label = "Seen in game", meaning = "position noted in game" },
	petopia = { token = "muted", label = "Petopia", meaning = "site source" },
	hpj = { token = "muted", label = "HunterPetJournal", meaning = "site source" },
	wowhead = { token = "muted", label = "Wowhead", meaning = "site source" },
	beastmaster = { token = "muted", label = "Beastmaster", meaning = "site source" },
}
local LEGEND_SOURCES = { "verified", "seen", "petopia" }

local frame
local painters = {}      -- static regions painted from the theme tokens
local abilityGroups = {}
local beastRows = {}
local chips = {}
local petPortrait, petName, petStats, familyButton, emptyPetText, familyMenu, familyMenuRows
local headerGradient, titleName, titleRank, subtitle, learnedBadge
local rankStrip, rankPills = nil, {}
local gearButton, closeButton
local headName, headLevel, headZone
local scroll, scrollChild, scrollOffset, tableEmpty
local detailName, detailZone, detailHint, detailSource
local detailHeader, detailPortrait
local detailBadges, detailSpeed, detailTrait, detailStats, detailDiet
local detailStatBoxes = {}
local waypointButton, mapButton
local themeMenu, themeRowList
local fontMenu = { pool = {}, count = 0, offset = 0, max = 0, visibleH = 0, contentH = 0 }
local chipLine

-- Header tabs: the rank planner, the zone the hunter stands in, the hidden
-- pets page, or the hunter's own pet against its family.
local VIEWS = {
	{ key = "abilities", label = "Abilities" },
	{ key = "here", label = "Here" },
	{ key = "secrets", label = "Hidden pets" },
	{ key = "pet", label = "My pet" },
}
local view = "abilities"
local tabs = {}
local secretList, secretBody, secretRows, secretSelected
local secretName, secretTitle, secretZone, secretSteps, secretAbilities, secretSource
local secretMap, secretPills, secretButtons = nil, {}, {}
-- The place the hidden pet page points at: the item to fetch or the pet itself.
local secretPlaceChips, secretPlaceKey, secretPlaceFor = {}, nil, nil
local SECRET_STEPS_MAX = 6
local SECRET_PANEL_W = 224

-- The "Here" page and its parts.
local herePage, hereScroll, hereChild, hereOffset, hereCardW
local hereSections, hereLegend = {}, {}
local hereEmptyZone, hereEmpty, hereData

-----------------------------------------------------------------------------
-- Paint helpers
-----------------------------------------------------------------------------

local function PaintedTexture(parent, layer, token, alpha, sublevel)
	local texture = parent:CreateTexture(nil, layer or "BACKGROUND", nil, sublevel)
	painters[#painters + 1] = { object = texture, kind = "tex", token = token, alpha = alpha }
	return texture
end

local function PaintedText(parent, role, token)
	local text = parent:CreateFontString(nil, "ARTWORK", Font(role))
	painters[#painters + 1] = { object = text, kind = "text", token = token }
	return text
end

local function SetTextureColor(texture, token, alpha)
	local r, g, b = ns.Token(token)
	texture:SetColorTexture(r, g, b, alpha or 1)
end

local function SetTextColor(text, token)
	local r, g, b = ns.Token(token)
	text:SetTextColor(r, g, b)
end

-- A one-pixel line in the theme's hairline colour.
local function Hairline(parent, alpha)
	return PaintedTexture(parent, "BORDER", "line", alpha)
end

-- A pill filling `owner`: two half discs for the round ends and a band between.
-- Its colour is set with SetPillColor, never with SetColorTexture.
local function Pill(owner, layer, sublevel)
	local height = owner:GetHeight()
	local pill = {}
	pill.left = owner:CreateTexture(nil, layer, nil, sublevel)
	pill.left:SetTexture(DISC)
	pill.left:SetTexCoord(0, 0.5, 0, 1)
	pill.left:SetPoint("TOPLEFT")
	pill.left:SetPoint("BOTTOMLEFT")
	pill.left:SetWidth(height / 2)
	pill.right = owner:CreateTexture(nil, layer, nil, sublevel)
	pill.right:SetTexture(DISC)
	pill.right:SetTexCoord(0.5, 1, 0, 1)
	pill.right:SetPoint("TOPRIGHT")
	pill.right:SetPoint("BOTTOMRIGHT")
	pill.right:SetWidth(height / 2)
	pill.middle = owner:CreateTexture(nil, layer, nil, sublevel)
	pill.middle:SetTexture(WHITE)
	pill.middle:SetPoint("TOPLEFT", pill.left, "TOPRIGHT")
	pill.middle:SetPoint("BOTTOMRIGHT", pill.right, "BOTTOMLEFT")
	return pill
end

local function SetPillColor(pill, token, alpha)
	local r, g, b = ns.Token(token)
	for _, part in ipairs({ pill.left, pill.middle, pill.right }) do
		part:SetVertexColor(r, g, b, alpha or 1)
	end
end

-- A rounded button: a pill behind a centred label. Paint sets its colours
-- (accent fill for the primary button, the alternate panel for the other).
local function PillButton(parent, width, label, primary)
	local button = CreateFrame("Button", nil, parent)
	button:SetSize(width, BUTTON_H)
	button.pill = Pill(button, "BACKGROUND")
	button.hover = Pill(button, "HIGHLIGHT")
	button.label = button:CreateFontString(nil, "ARTWORK", Font(primary and "label" or "small"))
	button.label:SetPoint("CENTER")
	button.label:SetText(label)
	button.primary = primary
	return button
end

local function PaintPillButton(button)
	SetPillColor(button.pill, button.primary and "accent" or "alt")
	SetPillColor(button.hover, "text", 0.08)
	SetTextColor(button.label, button.primary and "onAccent" or "dim")
end

local function AbilityName(ability)
	if not ability then return "" end
	return ability.localName or ability.en or "?"
end

-- Where one rank of the selected ability stands for this pet, strongest first:
-- the pet has it, the hunter learned it, it is the next one, the pet is too
-- low for it, or it simply comes later.
local function RankStatus(rank)
	local state = ns.state or {}
	local entry = state.selection
	if not entry then return nil end
	if rank <= (entry.known or 0) then return "known" end
	local record = ns.Planner.RankAt(entry.ability, rank)
	if record and record.spell and state.learnedTable and state.learnedTable[record.spell] then
		return "learned"
	end
	if state.browsing then return "later" end
	if rank == entry.rank then return "next" end
	local petLevel = state.pet and state.pet.level
	if petLevel and record and record.petLevel and record.petLevel > petLevel then return "level" end
	return "later"
end

-- The words that go with a status, for the strip and the pill tooltip.
local function RankStatusText(rank)
	local status = RankStatus(rank)
	if status == "known" then return L["Your pet knows it"] end
	if status == "learned" then return L["Already learned"] end
	if status == "next" then return L["Next rank for your pet"] end
	if status == "level" then
		local record = ns.Planner.RankAt(ns.state.selection.ability, rank)
		return L["Pet level %d needed"]:format(record.petLevel)
	end
	return ""
end

-- The strip's colours: the rank on show is filled, the others say their status.
local RANK_COLORS = {
	known = { pill = "ok", alpha = 0.16, text = "ok" },
	learned = { pill = "ok", alpha = 0.16, text = "ok" },
	next = { pill = "accent", alpha = 0.18, text = "accent" },
	level = { pill = "alt", text = "muted" },
	later = { pill = "alt", text = "dim" },
}

-- A pill with a centred label: the building block of the source and count
-- pills. Paint gives it its colour, so a theme switch repaints it.
local function PillLabel(parent, withMeaning)
	local holder = CreateFrame("Frame", nil, parent)
	holder:SetHeight(PILL_H)
	holder.pill = Pill(holder, "BACKGROUND")
	holder.label = holder:CreateFontString(nil, "ARTWORK", Font("label"))
	holder.label:SetPoint("CENTER", 0, 0)
	if withMeaning then
		holder.meaning = holder:CreateFontString(nil, "ARTWORK", Font("small"))
		holder.meaning:SetPoint("LEFT", holder, "RIGHT", 6, 0)
		holder.meaning:SetJustifyH("LEFT")
		holder.meaning:SetWordWrap(true)
	end
	return holder
end

-- A source pill: which fact a card, the legend or the detail panel rests on.
-- Nothing is known at build, so it starts hidden.
local function SourcePill(parent, withMeaning)
	local holder = PillLabel(parent, withMeaning)
	holder:Hide()
	return holder
end

-- Says which source, or nothing at all when the data does not know one.
local function SetSourcePill(holder, key)
	local definition = key and SOURCES[key]
	holder.key = definition and key or nil
	holder:SetShown(definition ~= nil)
	if not definition then return end
	holder.label:SetText(L[definition.label])
	local width = math.floor((holder.label:GetStringWidth() or 0) + 18)
	holder:SetWidth(math.max(44, width))
	if holder.meaning then holder.meaning:SetText(L[definition.meaning]) end
end

local function PaintSourcePill(holder)
	local definition = holder.key and SOURCES[holder.key]
	if not definition then return end
	SetPillColor(holder.pill, definition.token, 0.16)
	SetTextColor(holder.label, definition.token)
	if holder.meaning then SetTextColor(holder.meaning, "muted") end
end

-- A value that is no secret, or nothing when it is: a secret can be neither
-- compared nor shown.
local function Readable(value)
	if value == nil or (issecretvalue and issecretvalue(value)) then return nil end
	return value
end

-- The client's name for a spell, in the client's language.
local function SpellName(spellID)
	if type(spellID) ~= "number" then return nil end
	local name
	if C_Spell and C_Spell.GetSpellName then
		local ok, value = pcall(C_Spell.GetSpellName, spellID)
		name = ok and Readable(value) or nil
	end
	if type(name) ~= "string" and type(GetSpellInfo) == "function" then
		local ok, value = pcall(GetSpellInfo, spellID)
		name = ok and Readable(value) or nil
	end
	if type(name) == "string" and name ~= "" then return name end
	return nil
end

-- "1,3 s": French, German and Spanish clients write a decimal comma.
local function SpeedText(seconds)
	if type(seconds) ~= "number" then return nil end
	local text = string.format("%.1f s", seconds)
	if ns.lang then text = text:gsub("%.", ",") end
	return text
end

-- How much faster than the standard 2,0 s swing a beast attacks, in percent.
local function SpeedBonus(seconds)
	return math.floor((2 / seconds - 1) * 100 + 0.5)
end

-- The speed bar: full at 1,0 s, empty at the standard 2,0 s and slower.
local function SpeedBarFill(seconds)
	return math.max(0, math.min(1, (2 - seconds) / 1))
end

-- "+54 %", "−20 %", "0 %", with the tone it reads in: good, bad, or beside the
-- point. The game font has no narrow minus: it gets a hyphen.
local function SignedPercent(value)
	if type(value) ~= "number" then return nil, nil end
	if value == 0 then return "0 %", "muted" end
	local sign, tone = "+", "ok"
	if value < 0 then sign, tone = ns.fontReady and "−" or "-", "danger" end
	return sign .. tostring(math.abs(value)) .. " %", tone
end

-- A small zone map for the hidden pet page: the zone art, a pin, and a hint in
-- place of the art when the client gives none.
local function NewMiniMap(parent)
	local mini = { tiles = {}, pin = {} }
	local holder = CreateFrame("Frame", nil, parent)
	holder:SetSize(MAP_W, MAP_H)
	local background = PaintedTexture(holder, "BACKGROUND", "alt")
	background:SetAllPoints()
	local edge = PaintedTexture(holder, "BACKGROUND", "line", nil, -1)
	edge:SetPoint("TOPLEFT", -1, 1)
	edge:SetPoint("BOTTOMRIGHT", 1, -1)
	mini.frame = holder
	mini.hint = PaintedText(holder, "small", "muted")
	mini.hint:SetPoint("TOPLEFT", holder, "TOPLEFT", 8, -8)
	mini.hint:SetWidth(MAP_W - 16)
	mini.hint:SetJustifyH("LEFT")
	mini.hint:SetWordWrap(true)
	-- the pin: an accent ring, a hole of the background colour, an accent dot
	for _, part in ipairs({ { 14, 2, "accent" }, { 9, 3, "bg" }, { 5, 4, "accent" } }) do
		local disc = holder:CreateTexture(nil, "OVERLAY", nil, part[2])
		disc:SetTexture(DISC)
		disc:SetSize(part[1], part[1])
		disc:Hide()
		painters[#painters + 1] = { object = disc, kind = "vertex", token = part[3] }
		mini.pin[#mini.pin + 1] = disc
	end
	return mini
end

-----------------------------------------------------------------------------
-- Build
-----------------------------------------------------------------------------

local function BuildSidebar()
	local sidebar = CreateFrame("Frame", nil, frame)
	sidebar:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -1)
	sidebar:SetPoint("BOTTOMLEFT", frame, "BOTTOMLEFT", 1, 1)
	sidebar:SetWidth(SIDEBAR_W - 1)
	local background = PaintedTexture(sidebar, "BACKGROUND", "sidebar")
	background:SetAllPoints()
	local edge = Hairline(sidebar)
	edge:SetPoint("TOPRIGHT")
	edge:SetPoint("BOTTOMRIGHT")
	edge:SetWidth(1)
	frame.sidebar = sidebar

	-- Pet card: a round portrait in an accent ring, name + level, then what the
	-- client knows.
	local portraitFrame = CreateFrame("Frame", nil, sidebar)
	portraitFrame:SetSize(42, 42)
	portraitFrame:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 14, -13)
	local ring = portraitFrame:CreateTexture(nil, "BACKGROUND")
	ring:SetTexture(DISC)
	ring:SetAllPoints()
	painters[#painters + 1] = { object = ring, kind = "vertex", token = "accent" }
	petPortrait = portraitFrame:CreateTexture(nil, "ARTWORK")
	petPortrait:SetPoint("TOPLEFT", 2, -2)
	petPortrait:SetPoint("BOTTOMRIGHT", -2, 2)
	-- Masks must come from CreateMaskTexture; without one the portrait stays square.
	if portraitFrame.CreateMaskTexture and petPortrait.AddMaskTexture then
		local mask = portraitFrame:CreateMaskTexture()
		mask:SetTexture(DISC, "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		mask:SetAllPoints(petPortrait)
		pcall(petPortrait.AddMaskTexture, petPortrait, mask)
	end

	petName = PaintedText(sidebar, "name", "text")
	petName:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 66, -18)
	petName:SetWidth(150)
	petName:SetJustifyH("LEFT")
	petStats = PaintedText(sidebar, "small", "dim")
	petStats:SetPoint("TOPLEFT", petName, "BOTTOMLEFT", 0, -4)
	petStats:SetWidth(150)
	petStats:SetJustifyH("LEFT")
	petStats:SetWordWrap(true)

	local cardLine = Hairline(sidebar)
	cardLine:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 0, -CARD_H)
	cardLine:SetPoint("TOPRIGHT", sidebar, "TOPRIGHT", -1, -CARD_H)
	cardLine:SetHeight(1)

	-- Only when the hunter has no pet out: pick a family to browse.
	familyButton = PillButton(sidebar, SIDEBAR_W - 28, "", false)
	familyButton:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 14, -(CARD_H + 10))
	familyButton:SetScript("OnClick", function()
		if UI.ToggleFamilyMenu then UI.ToggleFamilyMenu() end
	end)

	emptyPetText = PaintedText(sidebar, "small", "muted")
	emptyPetText:SetPoint("TOPLEFT", familyButton, "BOTTOMLEFT", 0, -8)
	emptyPetText:SetWidth(SIDEBAR_W - 28)
	emptyPetText:SetJustifyH("LEFT")
	emptyPetText:SetWordWrap(true)
	emptyPetText:SetText(L["No pet out — bring out your pet to see what it can learn."])

	-- Rank groups; UI.LayoutSidebar stacks them from what each one shows.
	for _, definition in ipairs(GROUPS) do
		local group = { key = definition.key, rows = {} }
		group.header = PaintedText(sidebar, "label", "muted")
		group.header:SetText(L[definition.title])
		for index = 1, definition.max do
			local row = CreateFrame("Button", nil, sidebar)
			row:SetHeight(ROW_H)
			local hover = PaintedTexture(row, "HIGHLIGHT", "text", 0.05)
			hover:SetAllPoints()
			row.selected = row:CreateTexture(nil, "BACKGROUND")
			row.selected:SetAllPoints()
			row.selected:Hide()
			row.bar = row:CreateTexture(nil, "BACKGROUND", nil, 1)
			row.bar:SetPoint("TOPLEFT", 0, 0)
			row.bar:SetPoint("BOTTOMLEFT", 0, 0)
			row.bar:SetWidth(3)
			row.bar:Hide()
			row.icon = row:CreateTexture(nil, "ARTWORK")
			row.icon:SetPoint("LEFT", 14, 0)
			row.icon:SetSize(15, 15)
			row.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
			row.suffix = row:CreateFontString(nil, "ARTWORK", Font("small"))
			row.suffix:SetPoint("RIGHT", -14, 0)
			row.suffix:SetJustifyH("RIGHT")
			-- The name takes all the room the suffix leaves.
			row.text = row:CreateFontString(nil, "ARTWORK", Font("body"))
			row.text:SetPoint("LEFT", 36, 0)
			row.text:SetPoint("RIGHT", row.suffix, "LEFT", -8, 0)
			row.text:SetJustifyH("LEFT")
			row.text:SetWordWrap(false)
			row:SetScript("OnClick", function(self)
				if self.entry and ns.SelectPlanEntry then ns.SelectPlanEntry(self.entry) end
			end)
			group.rows[index] = row
		end
		abilityGroups[#abilityGroups + 1] = group
	end
end

-- Stacks the rank groups under the pet card: a group without rows takes no room.
local function LayoutSidebar(browsing)
	local sidebar = frame.sidebar
	local y = -(CARD_H + 12)
	if browsing then y = -(CARD_H + 10 + BUTTON_H + 8 + 40) end
	for _, group in ipairs(abilityGroups) do
		local shown = 0
		for _, row in ipairs(group.rows) do
			if row.entry then shown = shown + 1 end
		end
		group.header:SetShown(shown > 0)
		if shown > 0 then
			group.header:ClearAllPoints()
			group.header:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 14, y - 5)
			y = y - GROUP_HEAD_H
			for _, row in ipairs(group.rows) do
				if row.entry then
					row:ClearAllPoints()
					row:SetPoint("TOPLEFT", sidebar, "TOPLEFT", 0, y)
					row:SetPoint("TOPRIGHT", sidebar, "TOPRIGHT", -1, y)
					y = y - ROW_H
				end
			end
			y = y - GROUP_GAP
		end
	end
end

-- Creature portraits: the real face drawn from the beast's display id, the family icon otherwise.
-- Both are masked to a circle; a client without the portrait API or a beast without an id keeps
-- the icon. The texcoord crop trims the icon's painted border, masks are never "TRILINEAR".
local function RoundPortrait(owner, texture)
	if owner.CreateMaskTexture and texture.AddMaskTexture then
		local mask = owner:CreateMaskTexture()
		mask:SetTexture("Interface\\CharacterFrame\\TempPortraitAlphaMask", "CLAMPTOBLACKADDITIVE", "CLAMPTOBLACKADDITIVE")
		mask:SetAllPoints(texture)
		pcall(texture.AddMaskTexture, texture, mask)
	end
end

local function SetBeastPortrait(texture, record, family)
	local display = record and record.display
	if type(display) == "number" and display > 0 and type(SetPortraitTextureFromCreatureDisplayID) == "function" then
		texture:SetTexCoord(0, 1, 0, 1)
		if pcall(SetPortraitTextureFromCreatureDisplayID, texture, display) then return end
	end
	texture:SetTexture(family and (family.iconId or family.icon) or nil)
	texture:SetTexCoord(0.07, 0.93, 0.07, 0.93)
end

-- Detail panel: the selected beast as a stats card, then the two buttons.
local function BuildDetailCard(main, tableTop)
	local detailPanel = PaintedTexture(main, "BACKGROUND", "panel", nil, 1)
	detailPanel:SetPoint("TOPLEFT", main, "TOPLEFT", TABLE_W, -tableTop)
	detailPanel:SetPoint("BOTTOMRIGHT", main, "BOTTOMRIGHT", 0, 0)
	local separator = Hairline(main)
	separator:SetPoint("TOPLEFT", detailPanel, "TOPLEFT")
	separator:SetPoint("BOTTOMLEFT", detailPanel, "BOTTOMLEFT")
	separator:SetWidth(1)

	local detail = CreateFrame("Frame", nil, main)
	detail:SetPoint("TOPLEFT", detailPanel, "TOPLEFT", 12, -12)
	detail:SetPoint("BOTTOMRIGHT", main, "BOTTOMRIGHT", -12, 12)
	frame.detail = detail

	-- Header: the beast's real face in a thin accent ring, its name and the facts under it to the
	-- right. The stats below start under whichever is lower, portrait or zone line.
	detailHeader = CreateFrame("Frame", nil, detail)
	detailHeader:SetPoint("TOPLEFT", detail, "TOPLEFT", 0, 0)
	detailHeader:SetWidth(DETAIL_W)
	detailHeader:SetHeight(44)
	local ring = detailHeader:CreateTexture(nil, "BACKGROUND")
	ring:SetTexture(DISC)
	ring:SetPoint("CENTER", detailHeader, "TOPLEFT", 22, -22)
	ring:SetSize(48, 48)
	painters[#painters + 1] = { object = ring, kind = "vertex", token = "accent" }
	detailHeader.ring = ring
	detailPortrait = detailHeader:CreateTexture(nil, "ARTWORK")
	detailPortrait:SetSize(44, 44)
	detailPortrait:SetPoint("TOPLEFT", detailHeader, "TOPLEFT", 0, 0)
	RoundPortrait(detailHeader, detailPortrait)

	detailName = PaintedText(detail, "name", "npc")
	detailName:SetPoint("TOPLEFT", detailHeader, "TOPLEFT", 54, 0)
	detailName:SetWidth(DETAIL_W - 54)
	detailName:SetJustifyH("LEFT")
	detailZone = PaintedText(detail, "small", "place")
	detailZone:SetPoint("TOPLEFT", detailName, "BOTTOMLEFT", 0, -4)
	detailZone:SetWidth(DETAIL_W - 54)
	detailZone:SetJustifyH("LEFT")
	detailZone:SetWordWrap(true)

	-- Badges: the beast's rarity, then the role its family plays.
	detailBadges = CreateFrame("Frame", nil, detail)
	detailBadges:SetHeight(BADGE_H)
	for index = 1, 3 do
		local badge = CreateFrame("Frame", nil, detailBadges)
		badge:SetHeight(BADGE_H)
		local background = PaintedTexture(badge, "BACKGROUND", "alt")
		background:SetAllPoints()
		badge.label = PaintedText(badge, "label", index < 3 and "accent" or "muted")
		badge.label:SetPoint("CENTER", 0, 0)
		badge:Hide()
		detailBadges[index] = badge
	end
	-- When the hunter last met the beast alive or dead, under its badges.
	detailBadges.seen = PaintedText(detail, "small", "muted")
	detailBadges.seen:SetWidth(DETAIL_W)
	detailBadges.seen:SetJustifyH("LEFT")
	detailBadges.seen:SetWordWrap(false)
	detailBadges.seen:Hide()

	-- Attack speed: the figure over a thin bar, then the trait behind it.
	detailSpeed = CreateFrame("Frame", nil, detail)
	detailSpeed:SetSize(DETAIL_W, BADGE_H + 6 + SPEED_BAR_H)
	detailSpeed.label = PaintedText(detailSpeed, "small", "muted")
	detailSpeed.label:SetPoint("TOPLEFT", 0, 0)
	detailSpeed.label:SetText(L["Attack speed"])
	detailSpeed.value = detailSpeed:CreateFontString(nil, "ARTWORK", Font("strong"))
	detailSpeed.value:SetPoint("TOPRIGHT", 0, 0)
	detailSpeed.value:SetJustifyH("RIGHT")
	local speedBar = PaintedTexture(detailSpeed, "BACKGROUND", "alt")
	speedBar:SetPoint("BOTTOMLEFT", detailSpeed, "BOTTOMLEFT", 0, 0)
	speedBar:SetPoint("BOTTOMRIGHT", detailSpeed, "BOTTOMRIGHT", 0, 0)
	speedBar:SetHeight(SPEED_BAR_H)
	detailSpeed.fill = PaintedTexture(detailSpeed, "BACKGROUND", "ok", nil, 1)
	detailSpeed.fill:SetPoint("TOPLEFT", speedBar, "TOPLEFT", 0, 0)
	detailSpeed.fill:SetPoint("BOTTOMLEFT", speedBar, "BOTTOMLEFT", 0, 0)
	detailSpeed.fill:SetWidth(DETAIL_W)

	detailTrait = CreateFrame("Frame", nil, detail)
	detailTrait:SetSize(DETAIL_W, BADGE_H)
	detailTrait.label = PaintedText(detailTrait, "small", "muted")
	detailTrait.label:SetPoint("LEFT", 0, 0)
	detailTrait.label:SetText(L["Trait"])
	detailTrait.value = PaintedText(detailTrait, "strong", "text")
	detailTrait.value:SetPoint("RIGHT", 0, 0)
	detailTrait.value:SetJustifyH("RIGHT")
	detailTrait:Hide()

	-- Damage, armour and health, each against a standard beast of the family.
	detailStats = CreateFrame("Frame", nil, detail)
	detailStats:SetSize(DETAIL_W, STAT_BOX_H)
	local boxW = math.floor((DETAIL_W - 2 * STAT_BOX_GAP) / 3)
	for index = 1, 3 do
		local box = CreateFrame("Frame", nil, detailStats)
		box:SetSize(boxW, STAT_BOX_H)
		local background = PaintedTexture(box, "BACKGROUND", "alt")
		background:SetAllPoints()
		box.label = PaintedText(box, "small", "muted")
		box.label:SetPoint("TOP", 0, -5)
		box.label:SetText(STAT_LABELS[index])
		box.value = box:CreateFontString(nil, "ARTWORK", Font("strong"))
		box.value:SetPoint("BOTTOM", 0, 6)
		box:Hide()
		detailStatBoxes[index] = box
	end
	detailStats:Hide()

	detailDiet = CreateFrame("Frame", nil, detail)
	detailDiet:SetSize(DETAIL_W, BADGE_H)
	detailDiet.label = PaintedText(detailDiet, "small", "muted")
	detailDiet.label:SetPoint("LEFT", 0, 0)
	detailDiet.label:SetText(L["Eats:"])
	detailDiet.value = PaintedText(detailDiet, "strong", "text")
	detailDiet.value:SetPoint("LEFT", detailDiet.label, "RIGHT", 4, 0)
	detailDiet.value:SetPoint("RIGHT", detailDiet, "RIGHT", 0, 0)
	detailDiet.value:SetJustifyH("LEFT")
	detailDiet.value:SetWordWrap(false)
	detailDiet:Hide()

	-- Where the panel's fact comes from, then the line about the table's order.
	detailSource = SourcePill(detail, true)
	-- the meaning shares the line, so it can never be wider than the panel
	detailSource.meaning:SetPoint("RIGHT", detail, "RIGHT", 0, 0)
	detailHint = PaintedText(detail, "small", "muted")
	detailHint:SetWidth(DETAIL_W)
	detailHint:SetJustifyH("LEFT")
	detailHint:SetWordWrap(true)
	detailHint:SetText(L["Other beasts are sorted by level."])

	waypointButton = PillButton(detail, DETAIL_W, L["Arrow + pin"], true)
	waypointButton:SetPoint("BOTTOMLEFT", detail, "BOTTOMLEFT", 0, BUTTON_H + 8)
	waypointButton:SetScript("OnClick", function() UI.PlaceWaypoint(ns.state and ns.state.beast) end)

	mapButton = PillButton(detail, DETAIL_W, L["Show on map"], false)
	mapButton:SetPoint("BOTTOMLEFT", detail, "BOTTOMLEFT", 0, 0)
	mapButton:SetScript("OnClick", function() UI.OpenMap(ns.state and ns.state.beast) end)
end

local function BuildMain()
	local main = CreateFrame("Frame", nil, frame)
	main:SetPoint("TOPLEFT", frame, "TOPLEFT", SIDEBAR_W, -1)
	main:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)
	frame.main = main

	-- Header band: sky fading into the window background.
	local header = CreateFrame("Frame", nil, main)
	header:SetPoint("TOPLEFT", main, "TOPLEFT", 0, 0)
	header:SetPoint("TOPRIGHT", main, "TOPRIGHT", 0, 0)
	header:SetHeight(HEADER_H)
	headerGradient = header:CreateTexture(nil, "BACKGROUND")
	headerGradient:SetAllPoints()
	headerGradient:SetColorTexture(1, 1, 1, 1) -- white base, tinted by SetGradient in Paint
	frame.header = header

	titleName = PaintedText(header, "title", "text")
	titleName:SetPoint("TOPLEFT", header, "TOPLEFT", 16, -12)
	titleName:SetJustifyH("LEFT")
	titleRank = PaintedText(header, "title", "accent")
	titleRank:SetPoint("LEFT", titleName, "RIGHT", 7, 0)
	titleRank:SetJustifyH("LEFT")
	-- Every rank of the ability, so the hunter can look ahead or back. The
	-- planner's rank shows first; any other is one click away.
	rankStrip = CreateFrame("Frame", nil, header)
	rankStrip:SetHeight(RANK_PILL_H)
	rankStrip:SetPoint("TOPLEFT", titleName, "BOTTOMLEFT", 0, -8)
	rankStrip:SetPoint("RIGHT", header, "RIGHT", -16, 0)
	rankStrip.label = PaintedText(rankStrip, "label", "muted")
	rankStrip.label:SetPoint("LEFT", 0, 0)
	rankStrip.label:SetText(L["Ranks"])
	rankStrip.status = rankStrip:CreateFontString(nil, "ARTWORK", Font("small"))
	rankStrip.status:SetJustifyH("LEFT")
	for index = 1, RANK_PILLS_MAX do
		local pill = CreateFrame("Button", nil, rankStrip)
		pill:SetSize(RANK_PILL_W, RANK_PILL_H)
		pill.pill = Pill(pill, "BACKGROUND")
		pill.hover = Pill(pill, "HIGHLIGHT")
		pill.label = pill:CreateFontString(nil, "ARTWORK", Font("label"))
		pill.label:SetPoint("CENTER", 0, 0)
		pill:SetScript("OnClick", function(self)
			if self.rank and ns.ViewRank then ns.ViewRank(self.rank) end
		end)
		pill:SetScript("OnEnter", function(self) UI.RankPillTooltip(self) end)
		pill:SetScript("OnLeave", function()
			if GameTooltip then GameTooltip:Hide() end
		end)
		pill:Hide()
		rankPills[index] = pill
	end

	subtitle = PaintedText(header, "small", "dim")
	subtitle:SetPoint("TOPLEFT", titleName, "BOTTOMLEFT", 0, -6)
	subtitle:SetJustifyH("LEFT")
	-- Wide enough that a rank description stays on one line: the header is 650 px.
	subtitle:SetWidth(W - SIDEBAR_W - 34)
	subtitle:SetWordWrap(true)
	learnedBadge = PaintedText(header, "label", "ok")
	learnedBadge:SetPoint("TOPLEFT", subtitle, "BOTTOMLEFT", 0, -3)
	learnedBadge:SetWidth(480)
	learnedBadge:SetJustifyH("LEFT")
	learnedBadge:Hide()

	-- Gear and close: flat glyphs in the theme's colours, brighter on hover.
	local function HeaderIcon(offsetX)
		local button = CreateFrame("Button", nil, header)
		button:SetSize(22, 22)
		button:SetPoint("TOPRIGHT", header, "TOPRIGHT", offsetX, -10)
		button.hover = Pill(button, "HIGHLIGHT")
		return button
	end
	gearButton = HeaderIcon(-38)
	gearButton.icon = gearButton:CreateTexture(nil, "ARTWORK")
	gearButton.icon:SetTexture("Interface\\Buttons\\UI-OptionsButton")
	gearButton.icon:SetPoint("CENTER")
	gearButton.icon:SetSize(14, 14)
	if gearButton.icon.SetDesaturated then gearButton.icon:SetDesaturated(true) end
	painters[#painters + 1] = { object = gearButton.icon, kind = "vertex", token = "dim" }
	gearButton:SetScript("OnClick", function() UI.ToggleThemeMenu() end)
	gearButton:SetScript("OnEnter", function(self)
		if not GameTooltip then return end
		GameTooltip:SetOwner(self, "ANCHOR_BOTTOM")
		GameTooltip:AddLine(L["Themes & font"])
		GameTooltip:Show()
	end)
	gearButton:SetScript("OnLeave", function()
		if GameTooltip then GameTooltip:Hide() end
	end)

	closeButton = HeaderIcon(-12)
	closeButton.label = PaintedText(closeButton, "name", "dim")
	closeButton.label:SetPoint("CENTER", 0, 1)
	closeButton.label:SetText("×")
	closeButton:SetScript("OnClick", function() ns.Close() end)

	-- Tabs in their own strip under the header, left-aligned from the edge.
	local tabRow = CreateFrame("Frame", nil, main)
	tabRow:SetPoint("TOPLEFT", main, "TOPLEFT", 0, -HEADER_H)
	tabRow:SetPoint("TOPRIGHT", main, "TOPRIGHT", 0, -HEADER_H)
	tabRow:SetHeight(TAB_H)
	frame.tabRow = tabRow
	local previous
	for index = 1, #VIEWS do
		local definition = VIEWS[index]
		local tab = CreateFrame("Button", nil, tabRow)
		tab.key = definition.key
		tab:SetHeight(24) -- before the pill, which takes its ends from the height
		tab.hover = Pill(tab, "HIGHLIGHT")
		tab.label = tab:CreateFontString(nil, "ARTWORK", Font("label"))
		tab.label:SetPoint("CENTER", 0, 1)
		tab.label:SetText(L[definition.label])
		tab:SetWidth(math.floor((tab.label:GetStringWidth() or 0) + 20))
		if previous then
			tab:SetPoint("LEFT", previous, "RIGHT", 2, 0)
		else
			tab:SetPoint("LEFT", tabRow, "LEFT", 16, 0)
		end
		tab.underline = tab:CreateTexture(nil, "ARTWORK")
		tab.underline:SetPoint("BOTTOMLEFT", 6, -2)
		tab.underline:SetPoint("BOTTOMRIGHT", -6, -2)
		tab.underline:SetHeight(2)
		tab:SetScript("OnClick", function(self) UI.SelectView(self.key) end)
		tabs[index] = tab
		previous = tab
	end
	local tabLine = Hairline(main)
	tabLine:SetPoint("TOPLEFT", main, "TOPLEFT", 0, -(HEADER_H + TAB_H))
	tabLine:SetPoint("TOPRIGHT", main, "TOPRIGHT", 0, -(HEADER_H + TAB_H))
	tabLine:SetHeight(1)

	-- Filter chips: pills sized to their label.
	local chipRow = CreateFrame("Frame", nil, main)
	chipRow:SetPoint("TOPLEFT", main, "TOPLEFT", 0, -(HEADER_H + TAB_H))
	chipRow:SetPoint("TOPRIGHT", main, "TOPRIGHT", 0, -(HEADER_H + TAB_H))
	chipRow:SetHeight(CHIPS_H)
	frame.chipRow = chipRow
	local showFaction = ns.Planner.HasZoneFactions()
	local x = 16
	for _, definition in ipairs(CHIPS) do
		-- Without any zone faction in the data the filter could not change anything.
		if definition.key ~= "faction" or showFaction then
			local chip = CreateFrame("Button", nil, chipRow)
			chip:SetHeight(CHIP_H)
			chip.key = definition.key
			chip.pill = Pill(chip, "BACKGROUND")
			chip.hover = Pill(chip, "HIGHLIGHT")
			chip.label = chip:CreateFontString(nil, "ARTWORK", Font("label"))
			chip.label:SetPoint("CENTER", 0, 0)
			chip.label:SetText(L[definition.label])
			local width = math.max(definition.width, math.floor((chip.label:GetStringWidth() or 0) + 26))
			chip:SetWidth(width)
			chip:SetPoint("LEFT", chipRow, "LEFT", x, 0)
			chip:SetScript("OnClick", function(self)
				if ns.ToggleFilter then ns.ToggleFilter(self.key) end
			end)
			chips[#chips + 1] = chip
			x = x + width + 6
		end
	end
	chipLine = Hairline(main)
	chipLine:SetPoint("TOPLEFT", main, "TOPLEFT", 0, -(HEADER_H + TAB_H + CHIPS_H))
	chipLine:SetPoint("TOPRIGHT", main, "TOPRIGHT", 0, -(HEADER_H + TAB_H + CHIPS_H))
	chipLine:SetHeight(1)

	-- Beast table: a header row on the panel colour, then the rows.
	local tableTop = HEADER_H + TAB_H + CHIPS_H + 1
	local tableHead = PaintedTexture(main, "BACKGROUND", "panel", nil, 1)
	tableHead:SetPoint("TOPLEFT", main, "TOPLEFT", 0, -tableTop)
	tableHead:SetPoint("TOPRIGHT", main, "TOPLEFT", TABLE_W, -tableTop)
	tableHead:SetHeight(TABLE_HEAD_H)
	local headLine = Hairline(main)
	headLine:SetPoint("TOPLEFT", tableHead, "BOTTOMLEFT")
	headLine:SetPoint("TOPRIGHT", tableHead, "BOTTOMRIGHT")
	headLine:SetHeight(1)
	headName = PaintedText(main, "label", "muted")
	headName:SetPoint("LEFT", tableHead, "LEFT", 16, 0)
	headName:SetText(L["Beast"])
	headLevel = PaintedText(main, "label", "muted")
	headLevel:SetPoint("LEFT", tableHead, "LEFT", 182, 0)
	headLevel:SetWidth(40)
	headLevel:SetJustifyH("RIGHT")
	headLevel:SetText(L["Level"])
	headZone = PaintedText(main, "label", "muted")
	headZone:SetPoint("LEFT", tableHead, "LEFT", 234, 0)
	headZone:SetText(L["Zone"])

	scroll = CreateFrame("ScrollFrame", nil, main)
	scroll:SetPoint("TOPLEFT", main, "TOPLEFT", 0, -(tableTop + TABLE_HEAD_H + 1))
	scroll:SetPoint("BOTTOMRIGHT", main, "BOTTOMLEFT", TABLE_W, 0)
	scrollChild = CreateFrame("Frame", nil, scroll)
	scrollChild:SetSize(TABLE_W, BEAST_ROW_H)
	scroll:SetScrollChild(scrollChild)
	scrollOffset = 0

	local function OnWheel(_, delta)
		local maxScroll = math.max(0, (scrollChild:GetHeight() or 0) - (scroll:GetHeight() or 0))
		scrollOffset = math.max(0, math.min(maxScroll, scrollOffset - delta * BEAST_ROW_H * 2))
		scroll:SetVerticalScroll(scrollOffset)
	end
	scroll:SetScript("OnMouseWheel", OnWheel)
	scrollChild:SetScript("OnMouseWheel", OnWheel)

	for index = 1, BEAST_MAX do
		local row = CreateFrame("Button", nil, scrollChild)
		row:SetHeight(BEAST_ROW_H)
		row:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 0, -((index - 1) * BEAST_ROW_H))
		row:SetWidth(TABLE_W)
		local hover = PaintedTexture(row, "HIGHLIGHT", "text", 0.05)
		hover:SetAllPoints()
		row.selected = row:CreateTexture(nil, "BACKGROUND")
		row.selected:SetAllPoints()
		row.selected:Hide()
		local rule = Hairline(row, 0.45)
		rule:SetPoint("BOTTOMLEFT", 0, 0)
		rule:SetPoint("BOTTOMRIGHT", 0, 0)
		rule:SetHeight(1)
		-- The row's round portrait, then the name pushed right by it and the gap.
		row.portrait = row:CreateTexture(nil, "ARTWORK")
		row.portrait:SetPoint("LEFT", 16, 0)
		row.portrait:SetSize(20, 20)
		RoundPortrait(row, row.portrait)
		row.nameBaseW = BEAST_NAME_W - 26
		row.name = row:CreateFontString(nil, "ARTWORK", Font("strong"))
		row.name:SetPoint("LEFT", 42, 0)
		row.name:SetWidth(row.nameBaseW)
		row.name:SetJustifyH("LEFT")
		row.name:SetWordWrap(false)
		-- The pill a fast beast shows right after its name.
		row.speed = CreateFrame("Frame", nil, row)
		row.speed:SetHeight(SPEED_PILL_H)
		row.speed.pill = Pill(row.speed, "BACKGROUND")
		row.speed.label = row.speed:CreateFontString(nil, "ARTWORK", Font("label"))
		row.speed.label:SetPoint("CENTER", 0, 0)
		row.speed:Hide()
		row.level = row:CreateFontString(nil, "ARTWORK", Font("body"))
		row.level:SetPoint("LEFT", 182, 0)
		row.level:SetWidth(40)
		row.level:SetJustifyH("RIGHT")
		row.zone = row:CreateFontString(nil, "ARTWORK", Font("body"))
		row.zone:SetPoint("LEFT", 234, 0)
		row.zone:SetWidth(TABLE_W - 234 - 10)
		row.zone:SetJustifyH("LEFT")
		row.zone:SetWordWrap(false)
		row:SetScript("OnClick", function(self)
			if self.entry and ns.SelectBeast then ns.SelectBeast(self.entry.id) end
		end)
		row:SetScript("OnMouseWheel", OnWheel)
		beastRows[index] = row
	end

	tableEmpty = PaintedText(scrollChild, "small", "muted")
	tableEmpty:SetPoint("TOPLEFT", scrollChild, "TOPLEFT", 16, -10)
	tableEmpty:SetWidth(TABLE_W - 32)
	tableEmpty:SetJustifyH("LEFT")
	tableEmpty:SetWordWrap(true)
	tableEmpty:Hide()

	BuildDetailCard(main, tableTop)
end

-- The hidden pets page: a list over the sidebar, the chosen pet's steps and
-- map over the rest. Both cover what they hide, mouse included.
local function Cover(owner, token)
	local cover = CreateFrame("Frame", nil, owner)
	cover:SetFrameLevel((owner:GetFrameLevel() or 1) + 30)
	cover:EnableMouse(true)
	if cover.EnableMouseWheel then cover:EnableMouseWheel(true) end
	local background = PaintedTexture(cover, "BACKGROUND", token)
	background:SetAllPoints()
	cover:Hide()
	return cover
end

local function BuildSecrets()
	local list = ns.secrets or {}

	secretList = Cover(frame, "sidebar")
	secretList:SetPoint("TOPLEFT", frame.sidebar, "TOPLEFT")
	secretList:SetPoint("BOTTOMRIGHT", frame.sidebar, "BOTTOMRIGHT")
	local edge = Hairline(secretList)
	edge:SetPoint("TOPRIGHT")
	edge:SetPoint("BOTTOMRIGHT")
	edge:SetWidth(1)
	local listHead = PaintedText(secretList, "label", "muted")
	listHead:SetPoint("TOPLEFT", secretList, "TOPLEFT", 14, -16)
	listHead:SetText(L["Found on Forever"])
	secretRows = {}
	for index, secret in ipairs(list) do
		local row = CreateFrame("Button", nil, secretList)
		row:SetHeight(44)
		row:SetPoint("TOPLEFT", secretList, "TOPLEFT", 0, -(36 + (index - 1) * 46))
		row:SetPoint("TOPRIGHT", secretList, "TOPRIGHT", -1, -(36 + (index - 1) * 46))
		row.secret = secret
		local hover = PaintedTexture(row, "HIGHLIGHT", "text", 0.05)
		hover:SetAllPoints()
		row.selected = row:CreateTexture(nil, "BACKGROUND")
		row.selected:SetAllPoints()
		row.bar = row:CreateTexture(nil, "BACKGROUND", nil, 1)
		row.bar:SetPoint("TOPLEFT")
		row.bar:SetPoint("BOTTOMLEFT")
		row.bar:SetWidth(3)
		row.name = PaintedText(row, "name", "npc")
		row.name:SetPoint("TOPLEFT", row, "TOPLEFT", 14, -7)
		row.info = PaintedText(row, "small", "muted")
		row.info:SetPoint("TOPLEFT", row.name, "BOTTOMLEFT", 0, -4)
		row.info:SetWidth(SIDEBAR_W - 28)
		row.info:SetJustifyH("LEFT")
		row:SetScript("OnClick", function(self)
			secretSelected = self.secret
			UI.RenderSecrets()
		end)
		secretRows[index] = row
	end
	secretSelected = list[1]

	secretBody = Cover(frame.main, "bg")
	secretBody:SetPoint("TOPLEFT", frame.main, "TOPLEFT", 0, -(HEADER_H + TAB_H))
	secretBody:SetPoint("BOTTOMRIGHT", frame.main, "BOTTOMRIGHT")
	local headLine = Hairline(secretBody)
	headLine:SetPoint("TOPLEFT")
	headLine:SetPoint("TOPRIGHT")
	headLine:SetHeight(1)
	local columnW = W - SIDEBAR_W - 1 - SECRET_PANEL_W - 32

	secretName = PaintedText(secretBody, "name", "npc")
	secretName:SetPoint("TOPLEFT", secretBody, "TOPLEFT", 16, -14)
	secretName:SetWidth(columnW)
	secretName:SetJustifyH("LEFT")
	secretTitle = PaintedText(secretBody, "small", "muted")
	secretTitle:SetPoint("TOPLEFT", secretName, "BOTTOMLEFT", 0, -3)
	secretTitle:SetWidth(columnW)
	secretTitle:SetJustifyH("LEFT")
	secretZone = PaintedText(secretBody, "small", "place")
	secretZone:SetPoint("TOPLEFT", secretTitle, "BOTTOMLEFT", 0, -3)
	secretZone:SetWidth(columnW)
	secretZone:SetJustifyH("LEFT")

	-- Requirement pills: the hunter's level, the item in the bags.
	local previous
	for index = 1, 2 do
		local pill = CreateFrame("Frame", nil, secretBody)
		pill:SetHeight(CHIP_H)
		pill.pill = Pill(pill, "BACKGROUND")
		pill.label = pill:CreateFontString(nil, "ARTWORK", Font("label"))
		pill.label:SetPoint("CENTER")
		if previous then
			pill:SetPoint("LEFT", previous, "RIGHT", 6, 0)
		else
			pill:SetPoint("TOPLEFT", secretZone, "BOTTOMLEFT", 0, -10)
		end
		secretPills[index] = pill
		previous = pill
	end

	-- Numbered steps, each under the one before so wrapped lines push the next.
	secretSteps = {}
	local above = secretPills[1]
	for index = 1, SECRET_STEPS_MAX do
		local step = {}
		step.text = PaintedText(secretBody, "body", "dim")
		step.text:SetPoint("TOPLEFT", above, "BOTTOMLEFT", index == 1 and 28 or 0, index == 1 and -14 or -10)
		step.text:SetWidth(columnW - 28)
		step.text:SetJustifyH("LEFT")
		step.text:SetWordWrap(true)
		step.disc = secretBody:CreateTexture(nil, "BORDER")
		step.disc:SetTexture(DISC)
		painters[#painters + 1] = { object = step.disc, kind = "vertex", token = "alt" }
		step.disc:SetSize(20, 20)
		step.disc:SetPoint("TOPRIGHT", step.text, "TOPLEFT", -8, 3)
		step.number = PaintedText(secretBody, "label", "text")
		step.number:SetPoint("CENTER", step.disc, "CENTER", 0, 0)
		step.number:SetText(tostring(index))
		secretSteps[index] = step
		above = step.text
	end

	-- Right panel: the map, what the pet knows, the source, the two buttons.
	local panel = PaintedTexture(secretBody, "BACKGROUND", "panel", nil, 1)
	panel:SetPoint("TOPLEFT", secretBody, "TOPRIGHT", -SECRET_PANEL_W, -1)
	panel:SetPoint("BOTTOMRIGHT")
	local separator = Hairline(secretBody)
	separator:SetPoint("TOPLEFT", panel, "TOPLEFT")
	separator:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT")
	separator:SetWidth(1)
	-- Two chips over the map when the pet has an item to fetch first: where the
	-- item lies, where the pet appears. The map and both buttons follow the chip.
	local chipW = math.floor((MAP_W - 6) / 2)
	for index = 1, 2 do
		local chip = CreateFrame("Button", nil, secretBody)
		chip:SetSize(chipW, CHIP_H)
		chip.pill = Pill(chip, "BACKGROUND")
		chip.hover = Pill(chip, "HIGHLIGHT")
		chip.label = chip:CreateFontString(nil, "ARTWORK", Font("label"))
		chip.label:SetPoint("CENTER")
		chip:SetPoint("TOPLEFT", panel, "TOPLEFT", 12 + (index - 1) * (chipW + 6), -12)
		chip:SetScript("OnClick", function(self)
			secretPlaceKey = self.key
			UI.RenderSecrets()
		end)
		chip:Hide()
		secretPlaceChips[index] = chip
	end
	secretMap = NewMiniMap(secretBody)
	secretMap.panel = panel
	secretMap.frame:SetPoint("TOPLEFT", panel, "TOPLEFT", 12, -12)
	local knows = PaintedText(secretBody, "label", "muted")
	knows:SetPoint("TOPLEFT", secretMap.frame, "BOTTOMLEFT", 0, -12)
	knows:SetText(L["It knows"])
	secretAbilities = PaintedText(secretBody, "body", "spell")
	secretAbilities:SetPoint("TOPLEFT", knows, "BOTTOMLEFT", 0, -5)
	secretAbilities:SetWidth(MAP_W)
	secretAbilities:SetJustifyH("LEFT")
	secretAbilities:SetSpacing(3)
	secretSource = PaintedText(secretBody, "small", "muted")
	secretSource:SetPoint("TOPLEFT", secretAbilities, "BOTTOMLEFT", 0, -10)
	secretSource:SetWidth(MAP_W)
	secretSource:SetJustifyH("LEFT")
	secretSource:SetWordWrap(true)

	local waypoint = PillButton(secretBody, MAP_W, L["Arrow + pin"], true)
	waypoint:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 12, 12 + BUTTON_H + 8)
	waypoint:SetScript("OnClick", function() UI.PlaceWaypoint(UI.SecretTarget(secretSelected)) end)
	local show = PillButton(secretBody, MAP_W, L["Show on map"], false)
	show:SetPoint("BOTTOMLEFT", panel, "BOTTOMLEFT", 12, 12)
	show:SetScript("OnClick", function() UI.OpenMap(UI.SecretTarget(secretSelected)) end)
	secretButtons = { waypoint, show }
end

-- The "Here" page: what the zone the hunter stands in can teach the pet's
-- family, one card per (rank, beast) worth the tame. It covers the sidebar and
-- the main area, like the hidden pets page, and scrolls as one block.
local function BuildHere()
	local page = Cover(frame, "bg")
	page:SetPoint("TOPLEFT", frame, "TOPLEFT", 1, -(HEADER_H + TAB_H + 1))
	page:SetPoint("BOTTOMRIGHT", frame, "BOTTOMRIGHT", -1, 1)
	herePage = page
	local pageW = W - 2
	local cardW = math.floor((pageW - 2 * HERE_PAD - HERE_CARD_GAP) / 2)
	hereCardW = cardW

	hereScroll = CreateFrame("ScrollFrame", nil, page)
	hereScroll:SetPoint("TOPLEFT", page, "TOPLEFT", 0, 0)
	hereScroll:SetPoint("BOTTOMRIGHT", page, "BOTTOMLEFT", pageW, LEGEND_H)
	hereChild = CreateFrame("Frame", nil, hereScroll)
	hereChild:SetSize(pageW, 1)
	hereScroll:SetScrollChild(hereChild)
	hereOffset = 0

	local function OnWheel(_, delta)
		local maxScroll = math.max(0, (hereChild:GetHeight() or 0) - (hereScroll:GetHeight() or 0))
		hereOffset = math.max(0, math.min(maxScroll, hereOffset - delta * HERE_CARD_H))
		hereScroll:SetVerticalScroll(hereOffset)
	end
	hereScroll:SetScript("OnMouseWheel", OnWheel)
	hereChild:SetScript("OnMouseWheel", OnWheel)

	-- One card: the rank, the beast and the level it can be tamed at. Its
	-- texts are coloured in Paint, where the section decides their tone.
	local function NewCard()
		local card = CreateFrame("Button", nil, hereChild)
		card:SetSize(cardW, HERE_CARD_H)
		-- the rim first, then the panel over it, so the edge shows as one pixel
		local edge = PaintedTexture(card, "BACKGROUND", "line", nil, -1)
		edge:SetPoint("TOPLEFT", -1, 1)
		edge:SetPoint("BOTTOMRIGHT", 1, -1)
		local background = PaintedTexture(card, "BACKGROUND", "panel")
		background:SetAllPoints()
		local hover = PaintedTexture(card, "HIGHLIGHT", "text", 0.05)
		hover:SetAllPoints()
		card.icon = card:CreateTexture(nil, "ARTWORK")
		card.icon:SetPoint("LEFT", 12, 0)
		card.icon:SetSize(28, 28)
		card.icon:SetTexCoord(0.08, 0.92, 0.08, 0.92)
		card.title = card:CreateFontString(nil, "ARTWORK", Font("strong"))
		card.title:SetPoint("TOPLEFT", card, "TOPLEFT", 50, -11)
		card.title:SetWidth(cardW - 50 - 70)
		card.title:SetJustifyH("LEFT")
		card.title:SetWordWrap(false)
		card.pill = SourcePill(card)
		card.beast = card:CreateFontString(nil, "ARTWORK", Font("small"))
		card.beast:SetPoint("TOPLEFT", card.title, "BOTTOMLEFT", 0, -3)
		card.beast:SetWidth(cardW - 50 - 74)
		card.beast:SetJustifyH("LEFT")
		card.beast:SetWordWrap(false)
		card.level = card:CreateFontString(nil, "ARTWORK", Font("body"))
		card.level:SetPoint("RIGHT", card, "RIGHT", -12, 0)
		card.level:SetJustifyH("RIGHT")
		card:SetScript("OnMouseWheel", OnWheel)
		card:SetScript("OnClick", function(self)
			local entry = self.entry
			if not (entry and ns.FocusRank) then return end
			ns.FocusRank(entry.ability.key, entry.rank, entry.teacher and entry.teacher.id)
		end)
		return card
	end

	for _, definition in ipairs(HERE_SECTIONS) do
		local section = { key = definition.key, label = definition.label, cards = {} }
		section.header = CreateFrame("Frame", nil, hereChild)
		section.header:SetWidth(cardW)
		section.header:SetHeight(PILL_H)
		section.title = PaintedText(section.header, "label", "dim")
		section.title:SetPoint("LEFT", section.header, "LEFT", 0, 0)
		section.count = PillLabel(section.header)
		section.count:SetPoint("LEFT", section.title, "RIGHT", 8, 0)
		for index = 1, definition.max do section.cards[index] = NewCard() end
		section.more = hereChild:CreateFontString(nil, "ARTWORK", Font("small"))
		section.more:SetJustifyH("LEFT")
		section.more:Hide()
		hereSections[#hereSections + 1] = section
	end

	-- The legend explains the three pills, on a hairline over the data's date.
	local line = Hairline(page)
	line:SetPoint("TOPLEFT", page, "BOTTOMLEFT", 0, LEGEND_H)
	line:SetPoint("TOPRIGHT", page, "BOTTOMRIGHT", 0, LEGEND_H)
	line:SetHeight(1)
	local previous
	for index = 1, #LEGEND_SOURCES do
		local group = CreateFrame("Frame", nil, page)
		group:SetHeight(PILL_H)
		group.pill = SourcePill(group, true)
		group.pill:SetPoint("LEFT", group, "LEFT", 0, 0)
		if previous then
			group:SetPoint("LEFT", previous, "RIGHT", 18, 0)
		else
			group:SetPoint("LEFT", page, "BOTTOMLEFT", HERE_PAD, LEGEND_H / 2)
		end
		hereLegend[index] = group
		previous = group
	end
	hereData = PaintedText(page, "small", "muted")
	hereData:SetPoint("RIGHT", page, "BOTTOMRIGHT", -HERE_PAD, LEGEND_H / 2)
	hereData:SetJustifyH("RIGHT")

	-- The two empty states, above the scroll frame so they are never covered.
	local function PageMessage()
		local text = PaintedText(page, "small", "muted")
		text:SetPoint("TOPLEFT", page, "TOPLEFT", HERE_PAD, -20)
		text:SetWidth(pageW - 2 * HERE_PAD)
		text:SetJustifyH("LEFT")
		text:SetWordWrap(true)
		text:Hide()
		return text
	end
	hereEmptyZone, hereEmpty = PageMessage(), PageMessage()
end

function UI.Build()
	if frame then return frame end
	if type(CreateFrame) ~= "function" then return nil end
	frame = CreateFrame("Frame", "AtlasDeChasseFrame", UIParent)
	UI.frame = frame
	ns.ui.frame = frame
	frame:SetSize(W, H)
	frame:SetPoint("CENTER")
	frame:SetFrameStrata("DIALOG")
	frame:SetClampedToScreen(true)
	frame:SetMovable(true)
	frame:EnableMouse(true)
	frame:RegisterForDrag("LeftButton")
	frame:SetScript("OnDragStart", function(self) self:StartMoving() end)
	frame:SetScript("OnDragStop", function(self) self:StopMovingOrSizing() end)
	frame:SetScript("OnHide", function() UI.CloseThemeMenu() end)

	-- Explicit sublevels: on the same sublevel the game may draw the translucent
	-- border over the background, which tinted the whole window.
	local border = PaintedTexture(frame, "BACKGROUND", "line", nil, -8)
	border:SetAllPoints()
	local background = PaintedTexture(frame, "BACKGROUND", "bg", nil, -7)
	background:SetPoint("TOPLEFT", 1, -1)
	background:SetPoint("BOTTOMRIGHT", -1, 1)
	frame.background = background
	frame.border = border

	BuildSidebar()
	BuildMain()
	BuildSecrets()
	BuildHere()

	if type(UISpecialFrames) == "table" then
		local named = true
		for _, name in ipairs(UISpecialFrames) do
			if name == "AtlasDeChasseFrame" then named = false end
		end
		if named then UISpecialFrames[#UISpecialFrames + 1] = "AtlasDeChasseFrame" end
	end

	UI.Paint()
	return frame
end

-----------------------------------------------------------------------------
-- Paint: every colour of the window comes from here
-----------------------------------------------------------------------------

function UI.Paint()
	for _, painter in ipairs(painters) do
		if painter.kind == "text" then
			SetTextColor(painter.object, painter.token)
		elseif painter.kind == "vertex" then
			-- A shaped texture (disc, icon): tint it, keep its shape.
			local r, g, b = ns.Token(painter.token)
			painter.object:SetVertexColor(r, g, b, painter.alpha or 1)
		else
			SetTextureColor(painter.object, painter.token, painter.alpha)
		end
	end
	-- The current theme and font stand out in the gear menu.
	for _, row in ipairs(themeRowList or {}) do
		SetTextColor(row.text, row.key == ns.theme and "accent" or "dim")
	end
	local activeFont = ns.fontKey or "auto"
	for index = 1, fontMenu.count do
		local row = fontMenu.pool[index]
		if row then SetTextColor(row.text, row.key == activeFont and "accent" or "dim") end
	end
	if fontMenu.thumb then
		SetTextureColor(fontMenu.thumb, "muted", 0.55)
	end
	-- The menus can be open without the window (minimap button).
	if not frame then return end

	-- SetGradientAlpha is gone from this client. VERTICAL takes the bottom colour first,
	-- so the sky sits at the top and fades into the background below.
	local skyR, skyG, skyB = ns.Token("sky")
	local bgR, bgG, bgB = ns.Token("bg")
	headerGradient:SetGradient("VERTICAL", CreateColor(bgR, bgG, bgB, 1), CreateColor(skyR, skyG, skyB, 1))

	-- Filter chips: pressed ones are filled with the accent colour.
	for _, chip in ipairs(chips) do
		local pressed = ns.state and ns.state.filters and ns.state.filters[chip.key]
		SetPillColor(chip.pill, pressed and "accent" or "alt")
		SetPillColor(chip.hover, "text", 0.08)
		SetTextColor(chip.label, pressed and "onAccent" or "dim")
	end
	for _, button in ipairs({ waypointButton, mapButton, familyButton }) do
		PaintPillButton(button)
	end

	-- Rank strip: the rank on show is filled with the accent colour.
	for _, pill in ipairs(rankPills) do
		if pill.rank then
			local colors = RANK_COLORS[RankStatus(pill.rank) or "later"]
			if pill.viewed then
				SetPillColor(pill.pill, "accent")
				SetTextColor(pill.label, "onAccent")
			else
				SetPillColor(pill.pill, colors.pill, colors.alpha)
				SetTextColor(pill.label, colors.text)
			end
			SetPillColor(pill.hover, "text", 0.08)
		end
	end
	local statusColors = RANK_COLORS[rankStrip.viewedStatus] or RANK_COLORS.later
	SetTextColor(rankStrip.status, statusColors.text)
	SetPillColor(gearButton.hover, "text", 0.08)
	SetPillColor(closeButton.hover, "text", 0.08)

	-- Rank rows: the selected one carries the accent bar of the mock.
	local selection = ns.state and ns.state.selection
	for _, group in ipairs(abilityGroups) do
		for _, row in ipairs(group.rows) do
			local entry = row.entry
			local selected = entry ~= nil and entry == selection
			row.selected:SetShown(selected)
			row.bar:SetShown(selected)
			if selected then
				SetTextureColor(row.selected, "accent", 0.10)
				SetTextureColor(row.bar, "accent")
			end
			if entry then
				SetTextColor(row.text, selected and "text" or "dim")
				local learned = ns.state and ns.state.learned and not ns.state.viewRank and entry == selection
				if learned then
					SetTextColor(row.suffix, "ok")
				elseif group.key == "now" then
					SetTextColor(row.suffix, "ok")
				elseif group.key == "trainer" then
					SetTextColor(row.suffix, "muted")
				else
					SetTextColor(row.suffix, "muted")
				end
			end
		end
	end

	-- Beast rows: the selected one is tinted, a beast above the player's level
	-- is red, a fast one carries the speed pill.
	local state = ns.state or {}
	for _, row in ipairs(beastRows) do
		local entry = row.entry
		row.selected:SetShown(entry ~= nil and entry == state.beast)
		if entry then
			if entry == state.beast then SetTextureColor(row.selected, "accent", 0.07) end
			SetTextColor(row.name, "npc")
			SetTextColor(row.level, entry.high and "danger" or "dim")
			SetTextColor(row.zone, "place")
			SetPillColor(row.speed.pill, "ok", 0.16)
			SetTextColor(row.speed.label, "ok")
		end
	end

	-- Detail card: the tones it read off the selected beast's data.
	SetTextColor(detailSpeed.value, detailSpeed.value.tone or "text")
	for _, box in ipairs(detailStatBoxes) do
		SetTextColor(box.value, box.value.tone or "muted")
	end

	-- Header tabs: the open one in full text over an accent underline.
	for _, tab in ipairs(tabs) do
		local open = tab.key == view
		SetTextColor(tab.label, open and "text" or "dim")
		tab.underline:SetShown(open)
		SetTextureColor(tab.underline, "accent")
		SetPillColor(tab.hover, "text", 0.06)
	end

	-- Hidden pets: the chosen one carries the accent bar; requirement pills
	-- are green when met, red when not.
	for _, row in ipairs(secretRows or {}) do
		local selected = row.secret == secretSelected
		row.selected:SetShown(selected)
		row.bar:SetShown(selected)
		SetTextureColor(row.selected, "accent", 0.10)
		SetTextureColor(row.bar, "accent")
	end
	for _, pill in ipairs(secretPills) do
		SetPillColor(pill.pill, "alt")
		SetTextColor(pill.label, pill.met and "ok" or "danger")
	end
	for _, button in ipairs(secretButtons) do PaintPillButton(button) end
	for _, chip in ipairs(secretPlaceChips) do
		local active = chip.key ~= nil and chip.key == secretPlaceKey
		SetPillColor(chip.pill, active and "accent" or "alt")
		SetPillColor(chip.hover, "text", 0.08)
		SetTextColor(chip.label, active and "onAccent" or "dim")
	end

	-- Here page: a settled card reads muted, a waiting one dim, and a level the
	-- hunter cannot tame yet is red. The source pills carry their own token.
	for _, section in ipairs(hereSections) do
		SetPillColor(section.count.pill, "alt")
		SetTextColor(section.count.label, "muted")
		SetTextColor(section.more, "muted")
		local settled = section.key == "done"
		local waiting = section.key == "later"
		for _, card in ipairs(section.cards) do
			local entry = card.entry
			if entry then
				SetTextColor(card.title, settled and "muted" or (waiting and "dim" or "text"))
				SetTextColor(card.beast, settled and "muted" or "npc")
				local high = entry.teacher and entry.teacher.high
				SetTextColor(card.level, high and "danger"
					or (settled and "muted" or (waiting and "dim" or "ok")))
				PaintSourcePill(card.pill)
			end
		end
	end
	for _, group in ipairs(hereLegend) do PaintSourcePill(group.pill) end
	if detailSource then PaintSourcePill(detailSource) end

	-- The pet page colours the figures it reads off the pet and the data.
	if ns.petView and ns.petView.Paint then ns.petView.Paint() end
end

-----------------------------------------------------------------------------
-- Beast card of the right panel
-----------------------------------------------------------------------------

-- The zone map is a grid of tiles (row by row, usually 256 px) covering a
-- layer of layerWidth x layerHeight (1002 x 668). Each tile is scaled into the
-- mini map; the last column and row are cropped to the layer's edge.
-- Draws the tiles of `layer` into `mini`; false when there is nothing to draw.
local function DrawMapArt(mini, layer, textures)
	local layerW, layerH = tonumber(layer.layerWidth), tonumber(layer.layerHeight)
	local tileW, tileH = tonumber(layer.tileWidth), tonumber(layer.tileHeight)
	if not (layerW and layerH and tileW and tileH) or layerW <= 0 or layerH <= 0 or tileW <= 0 or tileH <= 0 then
		return false
	end
	local columns = math.ceil(layerW / tileW)
	local scaleX, scaleY = MAP_W / layerW, MAP_H / layerH
	for index, fileID in ipairs(textures) do
		local column, row = (index - 1) % columns, math.floor((index - 1) / columns)
		local shownW = math.min(tileW, layerW - column * tileW)
		local shownH = math.min(tileH, layerH - row * tileH)
		if shownW > 0 and shownH > 0 then
			local tile = mini.tiles[index]
			if not tile then
				tile = mini.frame:CreateTexture(nil, "BORDER")
				mini.tiles[index] = tile
			end
			tile:SetTexture(fileID)
			tile:SetTexCoord(0, shownW / tileW, 0, shownH / tileH)
			tile:SetSize(shownW * scaleX, shownH * scaleY)
			tile:ClearAllPoints()
			tile:SetPoint("TOPLEFT", mini.frame, "TOPLEFT", column * tileW * scaleX, -row * tileH * scaleY)
			tile:Show()
		end
	end
	return true
end

-- entry = { map, x, y (0-100), zoneName } or nil.
local function ShowMiniMap(mini, entry)
	for _, tile in ipairs(mini.tiles) do tile:Hide() end
	for _, part in ipairs(mini.pin) do part:Hide() end
	mini.hint:Show()
	if not entry then
		mini.hint:SetText(L["No map for this beast."])
		return
	end
	mini.hint:SetText(entry.zoneName or "")
	if not (entry.map and entry.x and entry.y) then return end
	if not (C_Map and C_Map.GetMapArtLayers and C_Map.GetMapArtLayerTextures) then return end
	local okLayers, layers = pcall(C_Map.GetMapArtLayers, entry.map)
	if not okLayers or type(layers) ~= "table" or not layers[1] then return end
	local okTiles, tiles = pcall(C_Map.GetMapArtLayerTextures, entry.map, 1)
	if not okTiles or type(tiles) ~= "table" or not tiles[1] then return end
	if not DrawMapArt(mini, layers[1], tiles) then return end
	mini.hint:Hide()
	local px = math.floor((entry.x / 100) * MAP_W + 0.5)
	local py = math.floor((entry.y / 100) * MAP_H + 0.5)
	for _, part in ipairs(mini.pin) do
		part:ClearAllPoints()
		part:SetPoint("CENTER", mini.frame, "TOPLEFT", px, -py)
		part:Show()
	end
end

-----------------------------------------------------------------------------
-- Render: what the window says
-----------------------------------------------------------------------------

local function PetCardText(pet)
	if not pet or not pet.exists then return L["Pet"], "" end
	local familyName = pet.familyName
	local label = familyName or (pet.familyId and ns.Pet.DisplayName(pet.familyId)) or pet.name
	if pet.level and label then label = L["%s %s"]:format(label, tostring(pet.level)) end
	local details = {}
	if pet.points then
		details[#details + 1] = pet.pointsMax
			and L["Points %d / %d"]:format(pet.points, pet.pointsMax)
			or tostring(pet.points)
	end
	if pet.loyalty then details[#details + 1] = L["Loyalty %s"]:format(pet.loyalty) end
	local second
	if #details > 0 then
		second = table.concat(details, " · ")
	else
		second = familyName or ns.Pet.DisplayName(pet.familyId)
	end
	return label, second
end

local function RankSubtitle(rankRecord)
	if not rankRecord then return "" end
	local effect = ns.Planner.Description(rankRecord)
	if rankRecord.petLevel then
		if rankRecord.tp and effect then
			return L["Pet level %d · %d TP · %s"]:format(rankRecord.petLevel, rankRecord.tp, effect)
		elseif rankRecord.tp then
			return L["Pet level %d · %d TP"]:format(rankRecord.petLevel, rankRecord.tp)
		end
		return L["Pet level %d"]:format(rankRecord.petLevel)
	end
	return effect or ""
end

local function SuffixOf(entry, learned)
	if learned then return L["learned"] end
	local rankRecord = ns.Planner.RankAt(entry.ability, entry.rank)
	if not rankRecord then return "" end
	if entry.known and entry.known > 0 then
		local text = L["%d → %d"]:format(entry.known, entry.rank)
		-- The game font has no "→": without Inter, use a glyph it draws.
		if not ns.fontReady then text = text:gsub("→", "»") end
		return text
	end
	if rankRecord.petLevel then
		return L["%d · level %d"]:format(entry.rank, rankRecord.petLevel)
	end
	return tostring(entry.rank)
end

-- The small pill a fast beast shows after its name: its swing speed, in the
-- theme's good colour, and the name column shrinks to make it room.
local function SetSpeedPill(row, atk)
	local fast = type(atk) == "number" and atk > 0 and atk < 2
	row.speed:SetShown(fast)
	if not fast then
		row.name:SetWidth(row.nameBaseW)
		return
	end
	row.speed.label:SetText(SpeedText(atk))
	row.speed:SetWidth(math.floor((row.speed.label:GetStringWidth() or 0) + 12))
	row.name:SetWidth(row.nameBaseW - row.speed:GetWidth() - 6)
	row.speed:ClearAllPoints()
	row.speed:SetPoint("LEFT", row.name, "LEFT",
		math.min(row.name:GetStringWidth() or 0, row.name:GetWidth() or 0) + 6, 0)
end

-- Stacks one block of the stats card under the one above it, wherever that one
-- ended: a hidden block hands its room to the next.
local function Stack(block, above, gap)
	if block.above == above then return end
	block.above = above
	block:ClearAllPoints()
	block:SetPoint("TOPLEFT", above, "BOTTOMLEFT", 0, -gap)
end

-- A stamp read the way the hunter lives it: minutes under the hour, hours under
-- two days, days beyond.
local function AgoText(seconds)
	if seconds < 60 then return L["just now"] end
	if seconds < 3600 then return L["%d min ago"]:format(math.floor(seconds / 60)) end
	if seconds < 172800 then return L["%d h ago"]:format(math.floor(seconds / 3600)) end
	return L["%d d ago"]:format(math.floor(seconds / 86400))
end

-- When the hunter last met this rare alive or dead, in the words the card uses;
-- nil when the atlas has no stamp, so the card keeps its old height.
local function SeenText(aliveAt, deadAt)
	if not aliveAt and not deadAt then return nil end
	local now = type(time) == "function" and time() or nil
	if not now then return nil end
	local parts = {}
	if aliveAt then parts[#parts + 1] = L["seen alive %s"]:format(AgoText(now - aliveAt)) end
	if deadAt then parts[#parts + 1] = L["seen dead %s"]:format(AgoText(now - deadAt)) end
	return table.concat(parts, " · ")
end

-- The stats card: what the selected beast is, how fast it swings, what its
-- family gives and takes, and what it eats. A field the data lacks takes its
-- row with it.
local function RenderDetailCard(beast)
	local record = beast.beast or {}
	local familyId = record.family
	local family = familyId and ns.families and ns.families[familyId] or nil
	local atk = record.atk

	detailName:SetText(beast.name)
	local line = {}
	local zone = beast.zoneName or ""
	if beast.dungeon then zone = L["Dungeon"] .. " · " .. zone end
	if zone ~= "" then line[#line + 1] = zone end
	if beast.levelText then line[#line + 1] = beast.levelText end
	if familyId then line[#line + 1] = ns.Pet.DisplayName(familyId) end
	detailZone:SetText(table.concat(line, " · "))
	-- A position the hunter found themselves is theirs, not the data's.
	detailHint:SetText(beast.seenPosition and L["Position you saw"]
		or L["Other beasts are sorted by level."])

	-- The portrait and the zone line both fill the header; the stats start under the lower one.
	SetBeastPortrait(detailPortrait, record, family)
	detailHeader.ring:SetShown(true)
	detailHeader:SetHeight(math.max(44,
		(detailName:GetStringHeight() or 0) + 4 + (detailZone:GetStringHeight() or 0)))
	local above = detailHeader

	-- Badges: the beast's rarity, then the role its family plays.
	local badges = {}
	if beast.rare then badges[#badges + 1] = L["Rare"] end
	if beast.elite then badges[#badges + 1] = L["Elite"] end
	if family and ROLES[family.role] then badges[#badges + 1] = ROLES[family.role] end
	local x = 0
	for index, badge in ipairs(detailBadges) do
		local text = badges[index]
		badge:SetShown(text ~= nil)
		if text then
			badge.label:SetText(text)
			badge:SetWidth(math.floor((badge.label:GetStringWidth() or 0) + 14))
			badge:ClearAllPoints()
			badge:SetPoint("TOPLEFT", detailBadges, "TOPLEFT", x, 0)
			x = x + badge:GetWidth() + BADGE_GAP
		end
	end
	detailBadges:SetShown(#badges > 0)
	if #badges > 0 then
		detailBadges:SetWidth(x - BADGE_GAP)
		Stack(detailBadges, above, 8)
		above = detailBadges
	end

	-- When the hunter last met this rare, alive or dead: the discovery store
	-- keeps the two stamps, and a beast it never saw keeps the line off.
	local aliveAt, deadAt
	if ns.Discovery and ns.Discovery.RareTimes then
		aliveAt, deadAt = ns.Discovery.RareTimes(beast.id)
	end
	local seen = SeenText(aliveAt, deadAt)
	detailBadges.seen:SetText(seen or "")
	detailBadges.seen:SetShown(seen ~= nil)
	if seen then
		Stack(detailBadges.seen, above, 8)
		above = detailBadges.seen
	end

	-- Attack speed: the figure over a bar that fills as the beast gets faster.
	local timed = type(atk) == "number" and atk > 0
	detailSpeed:SetShown(timed)
	if timed then
		local bonus, tone = SignedPercent(SpeedBonus(atk))
		detailSpeed.value:SetText(SpeedText(atk) .. " · " .. bonus)
		detailSpeed.value.tone = tone
		local fill = SpeedBarFill(atk)
		detailSpeed.fill:SetShown(fill > 0)
		detailSpeed.fill:SetWidth(math.max(1, math.floor(DETAIL_W * fill + 0.5)))
		Stack(detailSpeed, above, 12)
		above = detailSpeed
	end

	-- The swing speed spell behind that figure, which the standard 2,0 s lacks.
	local trait
	if timed and atk ~= 2 and ns.attackSpeedSpells then
		trait = SpellName(ns.attackSpeedSpells[math.floor(atk * 1000 + 0.5)])
	end
	detailTrait:SetShown(trait ~= nil)
	if trait then
		detailTrait.value:SetText(trait)
		Stack(detailTrait, above, 10)
		above = detailTrait
	end

	-- Damage, armour and health against a standard beast of the family.
	local boxes = 0
	x = 0
	for index, box in ipairs(detailStatBoxes) do
		local text, tone = SignedPercent(family and family[STAT_FIELDS[index]])
		box:SetShown(text ~= nil)
		if text then
			box.value:SetText(text)
			box.value.tone = tone
			box:ClearAllPoints()
			box:SetPoint("TOPLEFT", detailStats, "TOPLEFT", x, 0)
			x = x + box:GetWidth() + STAT_BOX_GAP
			boxes = boxes + 1
		end
	end
	detailStats:SetShown(boxes > 0)
	if boxes > 0 then
		Stack(detailStats, above, 10)
		above = detailStats
	end

	local foods = {}
	for _, key in ipairs(family and family.diet or {}) do
		if DIET[key] then foods[#foods + 1] = DIET[key] end
	end
	detailDiet:SetShown(#foods > 0)
	if #foods > 0 then
		detailDiet.value:SetText(table.concat(foods, ", "))
		Stack(detailDiet, above, 10)
		above = detailDiet
	end

	-- Where the selected rank's fact comes from, then the line about the sort.
	local spellID = ns.state and ns.state.rank and ns.state.rank.spell
	SetSourcePill(detailSource, spellID and ns.Planner.Source(beast.id, spellID))
	Stack(detailSource, above, 10)
	if detailSource.key then above = detailSource end
	Stack(detailHint, above, 8)
end

-- Lays out one pill per rank of the selected ability and the status of the
-- rank on show; the line under the title moves below the strip while it shows.
function UI.RenderRankStrip(shown)
	local state = ns.state or {}
	local entry = state.selection
	local numbers = shown and ns.Planner.RankNumbers(entry.ability) or {}
	shown = shown and #numbers > 0
	rankStrip:SetShown(shown)
	local below = shown and rankStrip or titleName
	if subtitle.anchor ~= below then
		subtitle.anchor = below
		subtitle:ClearAllPoints()
		subtitle:SetPoint("TOPLEFT", below, "BOTTOMLEFT", 0, shown and -7 or -6)
	end
	if not shown then return end

	local viewed = state.rank and state.rank.rank or entry.rank
	local x = math.floor((rankStrip.label:GetStringWidth() or 0) + 10)
	local last
	for index, pill in ipairs(rankPills) do
		local rank = numbers[index]
		pill.rank = rank
		pill.viewed = rank ~= nil and rank == viewed
		pill:SetShown(rank ~= nil)
		if rank then
			pill.label:SetText(tostring(rank))
			pill:ClearAllPoints()
			pill:SetPoint("LEFT", rankStrip, "LEFT", x, 0)
			x = x + RANK_PILL_W + 4
			last = pill
		end
	end
	rankStrip.status:ClearAllPoints()
	rankStrip.status:SetPoint("LEFT", last, "RIGHT", 10, 0)
	rankStrip.status:SetText(RankStatusText(viewed))
	rankStrip.viewedStatus = RankStatus(viewed)
end

function UI.RankPillTooltip(pill)
	local entry = ns.state and ns.state.selection
	if not (GameTooltip and pill.rank and entry) then return end
	GameTooltip:SetOwner(pill, "ANCHOR_BOTTOM")
	GameTooltip:AddLine(AbilityName(entry.ability) .. " " .. L["rank %s"]:format(pill.rank))
	local record = ns.Planner.RankAt(entry.ability, pill.rank)
	local line = RankSubtitle(record)
	if line ~= "" then GameTooltip:AddLine(line, 1, 1, 1, true) end
	local status = RankStatusText(pill.rank)
	if status ~= "" then GameTooltip:AddLine(status, 0.6, 0.85, 0.6) end
	GameTooltip:Show()
end

function UI.Render()
	if not frame then return end
	local state = ns.state or {}
	local pet = state.pet or {}

	-- The filter chips belong to the rank table alone: the full-page views
	-- cover the area they sit in.
	local onAbilities = view == "abilities"
	frame.chipRow:SetShown(onAbilities)
	chipLine:SetShown(onAbilities)

	local label, details = PetCardText(pet)
	petName:SetText(label)
	petStats:SetText(details)
	petStats:SetShown(details ~= "")
	familyButton:SetShown(state.browsing and true or false)
	emptyPetText:SetShown(state.browsing and true or false)
	if state.browsing then
		familyButton.label:SetText(L["Family"] .. " : " .. ns.Pet.DisplayName(state.familyId))
	else
		familyButton.label:SetText("")
	end
	local family = state.familyId and ns.families and ns.families[state.familyId]
	if pet.exists and petPortrait then
		if type(SetPortraitTexture) == "function" then
			pcall(SetPortraitTexture, petPortrait, "pet")
		elseif family and family.icon then
			petPortrait:SetTexture(family.icon)
		end
	elseif family and family.icon then
		petPortrait:SetTexture(family.icon)
	end

	-- Rank rows.
	for _, group in ipairs(abilityGroups) do
		local entries = state.plan and state.plan[group.key] or {}
		for index, row in ipairs(group.rows) do
			local entry = entries[index]
			row.entry = entry
			row:SetShown(entry ~= nil)
			if entry then
				-- the badge speaks for the rank on show, which may not be the row's
				local learned = entry == state.selection and state.learned and not state.viewRank and true or false
				row.icon:SetTexture(entry.ability.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
				row.text:SetText(AbilityName(entry.ability))
				row.suffix:SetText(SuffixOf(entry, learned))
			end
		end
	end
	LayoutSidebar(state.browsing)

	-- Title: the chosen rank.
	local ability = state.selection and state.selection.ability
	local rankRecord = state.rank
	if ability and rankRecord then
		titleName:SetText(AbilityName(ability))
		titleRank:SetText(L["rank %s"]:format(rankRecord.rank or (state.selection and state.selection.rank) or "?"))
		subtitle:SetText(RankSubtitle(rankRecord))
	else
		titleName:SetText(L["Hunter's Atlas"])
		titleRank:SetText("")
		if pet.exists and not pet.familyId then
			subtitle:SetText(L["No family recognized for this pet."])
		else
			subtitle:SetText(L["No pet out — bring out your pet to see what it can learn."])
		end
	end

	UI.RenderRankStrip(view == "abilities" and ability and rankRecord and true or false)

	learnedBadge:SetText(state.learned and L["Already learned — teach it in Beast Training"] or "")
	learnedBadge:SetShown(state.learned and true or false)

	-- Beast table.
	local teachers = state.teachers or {}
	for index, row in ipairs(beastRows) do
		local entry = teachers[index]
		row.entry = entry
		row:SetShown(entry ~= nil)
		if entry then
			local name = entry.name
			if entry.rare then name = name .. " *" end
			row.name:SetText(name)
			row.level:SetText(entry.levelText)
			row.zone:SetText(entry.zoneName or "")
			if entry.beast then
				SetBeastPortrait(row.portrait, entry.beast, ns.families and ns.families[entry.beast.family])
			end
			SetSpeedPill(row, entry.beast and entry.beast.atk)
		end
	end
	scrollChild:SetHeight(math.max(1, math.min(#teachers, BEAST_MAX) * BEAST_ROW_H))
	scrollOffset = 0
	if scroll.SetVerticalScroll then scroll:SetVerticalScroll(0) end
	tableEmpty:SetShown(#teachers == 0)
	if #teachers == 0 then
		tableEmpty:SetText(state.browsing
			and L["No pet out — bring out your pet to see what it can learn."]
			or L["No beast matches these filters."])
	end

	-- Detail panel: the beast as a stats card.
	local beast = state.beast
	if beast then
		RenderDetailCard(beast)
		waypointButton:SetShown(beast.map ~= nil and beast.x ~= nil and beast.y ~= nil)
		mapButton:SetShown(beast.map ~= nil)
	else
		detailName:SetText("")
		detailZone:SetText(L["No beast matches these filters."])
		detailHint:SetText("")
		detailPortrait:SetTexture(nil)
		detailHeader.ring:SetShown(false)
		detailHeader:SetHeight(44)
		for _, block in ipairs({ detailBadges, detailSpeed, detailTrait, detailStats, detailDiet, detailSource }) do
			block:Hide()
		end
		detailBadges.seen:Hide()
		waypointButton:Hide()
		mapButton:Hide()
	end

	UI.RenderSecrets()
	UI.RenderHere()
	if ns.petView and ns.petView.Render then ns.petView.Render(view == "pet") end
	UI.Paint()
end

-----------------------------------------------------------------------------
-- Hidden pets page
-----------------------------------------------------------------------------

-- The record's text in the client's language; English clients get no line
-- when the record has no English text. One place decides (ns.Pick, Locale.lua).
local Pick = ns.Pick

local function ItemName(item)
	if C_Item and C_Item.GetItemNameByID then
		local ok, name = pcall(C_Item.GetItemNameByID, item.id)
		name = ok and Readable(name)
		if type(name) == "string" and name ~= "" then return name end
	end
	return Pick(item) or ("item " .. tostring(item.id))
end

local function ItemCount(itemID)
	local reader = (C_Item and C_Item.GetItemCount) or GetItemCount
	if type(reader) ~= "function" then return nil end
	local ok, count = pcall(reader, itemID)
	count = ok and Readable(count)
	return type(count) == "number" and count or nil
end

local function SecretAbilityName(ability)
	local name = C_Spell and C_Spell.GetSpellName and Readable(C_Spell.GetSpellName(ability.spell))
	if type(name) ~= "string" or name == "" then name = Pick(ability) or "?" end
	if ability.rank then name = L["%s %s"]:format(name, tostring(ability.rank)) end
	return name
end

-- The places a hidden pet page can point at, in the order the hunter goes:
-- where the item lies (when the data knows it), then where the pet appears.
local function SecretPlaces(secret)
	local places = {}
	if secret and secret.itemSpot and secret.item then
		places[#places + 1] = { key = "item", spot = secret.itemSpot, name = ItemName(secret.item) }
	end
	if secret and secret.spot then
		places[#places + 1] = { key = "pet", spot = secret.spot, name = Pick(secret.name) or "?" }
	end
	return places
end

-- The place on show. A new pet opens on the item while the bags lack it, on
-- the pet once they hold enough; a chip click picks either.
local function SecretPlace(secret)
	local places = SecretPlaces(secret)
	if #places == 0 then return nil, places end
	if secretPlaceFor ~= secret then
		secretPlaceFor = secret
		local item = secret.item
		local enough = item and (ItemCount(item.id) or 0) >= (item.count or 1)
		secretPlaceKey = (places[1].key == "item" and not enough) and "item" or "pet"
	end
	for _, place in ipairs(places) do
		if place.key == secretPlaceKey then return place, places end
	end
	secretPlaceKey = places[1].key
	return places[1], places
end

-- The point the map buttons take: { map, x, y, name, zoneName }.
function UI.SecretTarget(secret)
	local place = SecretPlace(secret)
	if not place then return nil end
	local spot = place.spot
	return {
		map = spot.map, x = spot.x, y = spot.y,
		name = place.name,
		zoneName = ns.Planner.ZoneName(spot.map, secret.zoneEn),
	}
end

function UI.SelectView(key)
	if key == view then return end
	view = key
	UI.CloseThemeMenu()
	UI.Render()
end

function UI.RenderSecrets()
	if not secretBody then return end
	local open = view == "secrets"
	secretList:SetShown(open)
	secretBody:SetShown(open)
	if not open then return end

	titleName:SetText(L["Hidden pets"])
	titleRank:SetText("")
	subtitle:SetText(L["Beasts that only appear after a hidden step."])
	learnedBadge:Hide()

	for _, row in ipairs(secretRows) do
		local secret = row.secret
		row.name:SetText(Pick(secret.name) or "?")
		row.info:SetText(table.concat({
			ns.Pet.DisplayName(secret.family),
			L["level %d"]:format(secret.level),
			ns.Planner.ZoneName(secret.spot and secret.spot.map, secret.zoneEn) or "",
		}, " · "))
	end

	local secret = secretSelected
	local target = UI.SecretTarget(secret)
	secretName:SetText(secret and Pick(secret.name) or L["No hidden pet known yet."])
	local title = secret and Pick(secret.title)
	secretTitle:SetText(title and ("<" .. title .. ">") or "")
	secretTitle:SetShown(title ~= nil)
	secretZone:SetText(target and (target.zoneName .. " · " .. ns.Coord(target.x) .. " " .. ns.Coord(target.y)) or "")

	local level = ns.PlayerLevel and ns.PlayerLevel() or nil
	local item = secret and secret.item
	local count = item and ItemCount(item.id)
	local itemName = item and ItemName(item)
	local pills = {
		secret and { text = L["Level %d / %d"]:format(level or 0, secret.level), met = (level or 0) >= secret.level },
		item and {
			text = ("%s %s / %d"):format(itemName, count and tostring(count) or "?", item.count),
			met = (count or 0) >= item.count,
		},
	}
	for index, pill in ipairs(secretPills) do
		local want = pills[index]
		pill:SetShown(want ~= nil)
		if want then
			pill.label:SetText(want.text)
			pill:SetWidth(math.floor((pill.label:GetStringWidth() or 0) + 22))
			pill.met = want.met
		end
	end

	local steps = secret and secret.steps or {}
	for index, step in ipairs(secretSteps) do
		local text = Pick(steps[index])
		if text and itemName then text = text:gsub("%%ITEM%%", itemName) end
		step.text:SetText(text or "")
		for _, part in ipairs({ step.text, step.disc, step.number }) do part:SetShown(text ~= nil) end
	end

	local names = {}
	for _, ability in ipairs(secret and secret.abilities or {}) do names[#names + 1] = SecretAbilityName(ability) end
	secretAbilities:SetText(table.concat(names, "\n"))
	secretSource:SetText(secret and secret.source and L["Source: %s"]:format(secret.source) or "")
	for _, button in ipairs(secretButtons) do button:SetShown(target ~= nil) end

	-- The place chips show only when there is a choice; the map sits under them.
	local _, places = SecretPlace(secret)
	local choice = #places > 1
	for index, chip in ipairs(secretPlaceChips) do
		local place = choice and places[index] or nil
		chip.key = place and place.key or nil
		chip:SetShown(place ~= nil)
		if place then
			chip.label:SetText(Pick(place.spot.label) or place.name)
		end
	end
	secretMap.frame:ClearAllPoints()
	secretMap.frame:SetPoint("TOPLEFT", secretMap.panel, "TOPLEFT", 12, choice and -(12 + CHIP_H + 8) or -12)
	ShowMiniMap(secretMap, target)
	UI.Paint()
end

-----------------------------------------------------------------------------
-- Here page: what this zone can teach the pet's family
-----------------------------------------------------------------------------

-- The data's date in the client's order: dd/mm/yyyy on a French or Spanish
-- client, dd.mm.yyyy in German, the data file's own yyyy-mm-dd in English.
local function DataDate()
	local date = ns.dataDate
	if type(date) ~= "string" then return nil end
	local year, month, day = date:match("^(%d%d%d%d)%-(%d%d)%-(%d%d)$")
	if not year then return date end
	if ns.lang == "de" then return ("%s.%s.%s"):format(day, month, year) end
	if ns.lang then return ("%s/%s/%s"):format(day, month, year) end
	return date
end

-- ## Version: from the toc, through whichever reader the client has; a client
-- with neither simply shows no version.
local function AddonVersion()
	local reader = (C_AddOns and C_AddOns.GetAddOnMetadata) or GetAddOnMetadata
	if type(reader) ~= "function" then return nil end
	local ok, version = pcall(reader, addonName, "Version")
	if ok and type(version) == "string" and version ~= "" then return version end
	return nil
end

-- One card: the rank, what the pet already holds, where the fact comes from,
-- the beast and the level it can be tamed at.
local function FillHereCard(card, entry, known)
	local title = L["%s %s"]:format(AbilityName(entry.ability), tostring(entry.rank))
	local have = known[entry.ability.key] or 0
	if have > 0 then title = title .. " · " .. L["you have %d"]:format(have) end
	card.title:SetText(title)
	card.icon:SetTexture(entry.ability.icon or "Interface\\Icons\\INV_Misc_QuestionMark")
	SetSourcePill(card.pill, entry.source)
	-- the pill follows the title, wherever the title ends
	card.pill:ClearAllPoints()
	card.pill:SetPoint("LEFT", card.title, "LEFT",
		math.min(card.title:GetStringWidth() or 0, card.title:GetWidth() or 0) + 6, 0)
	local teacher = entry.teacher or {}
	local beast = teacher.name or ""
	-- A rank the pet is too low for says what level it waits for.
	if entry.status == "petLevel" and entry.record and entry.record.petLevel then
		local needed = L["pet lvl %d needed"]:format(entry.record.petLevel)
		beast = beast ~= "" and (beast .. " · " .. needed) or needed
	end
	card.beast:SetText(beast)
	card.level:SetText(teacher.levelText or "")
end

function UI.RenderHere()
	if not herePage then return end
	local open = view == "here"
	herePage:SetShown(open)
	if not open then return end

	local state = ns.state or {}
	local pet = state.pet or {}
	-- One pass over every beast of the zone, read for the family on show: no
	-- frame ever calls this, only a render.
	local here = ns.Planner.Here({
		mapID = ns.CurrentMap and ns.CurrentMap() or nil,
		familyId = state.familyId,
		petLevel = pet.exists and pet.level or nil,
		spells = pet.spells,
		learned = ns.charDB and ns.charDB.learned or nil,
		playerLevel = ns.PlayerLevel and ns.PlayerLevel() or nil,
		faction = ns.PlayerFaction and ns.PlayerFaction() or nil,
	})
	local known = ns.Planner.Known(pet.spells)

	-- Header: the zone, then the family it is read for and what it holds.
	local zoneName = here.zoneName
	titleName:SetText(zoneName or L["Here"])
	titleRank:SetText("")
	learnedBadge:Hide()
	local summary = ""
	if zoneName then
		local who = state.familyId and ns.Pet.DisplayName(state.familyId) or ""
		if pet.exists and pet.level then
			who = L["%s %s"]:format(who, L["level %d"]:format(pet.level))
		end
		summary = L["%s · %d ranks to take in this zone"]:format(who, #here.now)
	end
	subtitle:SetText(summary)

	-- Sections and their cards, stacked from the top; only what holds
	-- something takes room.
	local y = -10
	for _, section in ipairs(hereSections) do
		local entries = here[section.key] or {}
		local visible = math.min(#entries, #section.cards)
		section.header:SetShown(visible > 0)
		section.more:Hide()
		if visible > 0 then
			section.title:SetText(L[section.label])
			section.count.label:SetText(tostring(#entries))
			section.count:SetWidth(math.max(22, math.floor((section.count.label:GetStringWidth() or 0) + 16)))
			section.header:ClearAllPoints()
			section.header:SetPoint("TOPLEFT", hereChild, "TOPLEFT", HERE_PAD, y)
			local top = y - HERE_SECTION_H
			for index = 1, #section.cards do
				local card = section.cards[index]
				local entry = entries[index]
				card.entry = entry
				card:SetShown(entry ~= nil)
				if entry then
					local column, row = (index - 1) % 2, math.floor((index - 1) / 2)
					card:ClearAllPoints()
					card:SetPoint("TOPLEFT", hereChild, "TOPLEFT",
						HERE_PAD + column * (hereCardW + HERE_CARD_GAP),
						top - row * (HERE_CARD_H + HERE_CARD_GAP))
					FillHereCard(card, entry, known)
				end
			end
			local rows = math.ceil(visible / 2)
			y = top - rows * HERE_CARD_H - (rows - 1) * HERE_CARD_GAP
			local extra = #entries - visible
			if extra > 0 then
				section.more:ClearAllPoints()
				section.more:SetPoint("TOPLEFT", hereChild, "TOPLEFT", HERE_PAD, y - 4)
				section.more:SetText(L["+%d more"]:format(extra))
				section.more:Show()
				y = y - 18
			end
			y = y - 14
		end
	end
	hereChild:SetHeight(math.max(1, -y + 6))
	local maxScroll = math.max(0, (hereChild:GetHeight() or 0) - (hereScroll:GetHeight() or 0))
	hereOffset = math.max(0, math.min(maxScroll, hereOffset))
	hereScroll:SetVerticalScroll(hereOffset)

	-- The two empty states: no zone at all, or a zone with nothing left.
	local total = #here.now + #here.later + #here.done
	local unknownZone = zoneName == nil
	hereEmptyZone:SetShown(unknownZone)
	if unknownZone then
		hereEmptyZone:SetText(L["Unknown zone: the game does not give your position here."])
	end
	local nothing = zoneName ~= nil and total == 0
	hereEmpty:SetShown(nothing)
	if nothing then hereEmpty:SetText(L["Nothing to learn in this zone for your pet."]) end

	-- Legend pills, then the date of the data and the addon version.
	for index, group in ipairs(hereLegend) do
		SetSourcePill(group.pill, LEGEND_SOURCES[index])
		group:SetWidth((group.pill:GetWidth() or 0) + 6 + (group.pill.meaning:GetStringWidth() or 0))
	end
	local date, version = DataDate(), AddonVersion()
	local footer = {}
	if date then footer[#footer + 1] = L["Data from %s"]:format(date) end
	if version then footer[#footer + 1] = "v" .. version end
	hereData:SetText(table.concat(footer, " · "))
end

-----------------------------------------------------------------------------
-- Waypoint and world map
-----------------------------------------------------------------------------

function UI.PlaceWaypoint(entry)
	if not entry then return end
	local mapID, x, y = entry.map, entry.x, entry.y
	if not (mapID and x and y) then
		ns.Print(L["No coordinates."])
		return
	end
	-- TomTom, when the player has it (it is not installed on the verified client)
	if TomTom and type(TomTom.AddWaypoint) == "function" then
		local ok = pcall(TomTom.AddWaypoint, TomTom, mapID, x / 100, y / 100, { title = entry.name })
		if ok then
			ns.Print(L["Pin placed: %s (%s, %s)."]:format(entry.name, ns.Coord(x), ns.Coord(y)))
			return
		end
	end
	if C_Map and C_Map.SetUserWaypoint and UiMapPoint and UiMapPoint.CreateFromCoordinates then
		local ok = pcall(function()
			C_Map.SetUserWaypoint(UiMapPoint.CreateFromCoordinates(mapID, x / 100, y / 100))
		end)
		if ok then
			if C_SuperTrack and C_SuperTrack.SetSuperTrackedUserWaypoint then
				pcall(C_SuperTrack.SetSuperTrackedUserWaypoint, true)
			end
			ns.Print(L["Pin placed: %s (%s, %s)."]:format(entry.name, ns.Coord(x), ns.Coord(y)))
			return
		end
	end
	ns.Print(L["%s (%s, %s) — no pin on this client, look for it on the map."]:format(
		entry.name, ns.Coord(x), ns.Coord(y)))
end

-----------------------------------------------------------------------------
-- Show on map: the world map opens on the beast's zone with the Atlas's own
-- point on it. Forever's user waypoint is not reliable on the map, so the
-- point is a frame on the map canvas, as ForeverDungeonJournal does. It is
-- placed again while the map is open and shows on the beast's zone only.
-----------------------------------------------------------------------------

local WORLD_PIN = 36
local mapTarget -- { map, x, y (0-1), name, place } of the last beast shown
local worldPin  -- { driver, pin } once built

local function MapCanvas()
	if not WorldMapFrame then return nil end
	if type(WorldMapFrame.GetCanvas) == "function" then
		local ok, canvas = pcall(WorldMapFrame.GetCanvas, WorldMapFrame)
		if ok and canvas then return canvas end
	end
	local scroll = WorldMapFrame.ScrollContainer
	return scroll and (scroll.Child or scroll) or nil
end

local function ShownMapID()
	if not (WorldMapFrame and type(WorldMapFrame.GetMapID) == "function") then return nil end
	local ok, mapID = pcall(WorldMapFrame.GetMapID, WorldMapFrame)
	return ok and mapID or nil
end

-- The point is created on the map canvas itself, as ForeverDungeonJournal's
-- pins are: a frame made elsewhere and moved there keeps a strata below the
-- map and is never seen. Its size is in canvas units, so it zooms with the map.
local function CreateWorldPin(canvas)
	local pin = CreateFrame("Button", nil, canvas)
	pin:SetSize(WORLD_PIN, WORLD_PIN)
	pin:SetFrameLevel(10000)
	pin:EnableMouse(true)
	pin:RegisterForClicks("RightButtonUp")
	for _, part in ipairs({ { 34, "bg", 0.6 }, { 24, "accent" }, { 15, "bg" }, { 8, "accent" } }) do
		local disc = pin:CreateTexture(nil, "OVERLAY")
		disc:SetTexture(DISC)
		disc:SetSize(part[1], part[1])
		disc:SetPoint("CENTER")
		painters[#painters + 1] = { object = disc, kind = "vertex", token = part[2], alpha = part[3] }
	end
	pin:SetScript("OnEnter", function(self)
		if not (GameTooltip and mapTarget) then return end
		GameTooltip:SetOwner(self, "ANCHOR_RIGHT")
		GameTooltip:AddLine(mapTarget.name or "")
		if mapTarget.place then GameTooltip:AddLine(mapTarget.place, 1, 1, 1) end
		GameTooltip:AddLine(L["Right-click: remove the point"], 0.6, 0.6, 0.6)
		GameTooltip:Show()
	end)
	pin:SetScript("OnLeave", function()
		if GameTooltip then GameTooltip:Hide() end
	end)
	pin:SetScript("OnClick", function(self)
		mapTarget = nil
		self:Hide()
		if GameTooltip then GameTooltip:Hide() end
	end)
	UI.Paint()
	return pin
end

function UI.UpdateWorldPin()
	if not worldPin then return end
	local canvas = MapCanvas()
	local pin = worldPin.pin
	if not (mapTarget and mapTarget.x and canvas and ShownMapID() == mapTarget.map) then
		if pin then pin:Hide() end
		return
	end
	if not pin or pin:GetParent() ~= canvas then
		if pin then pin:Hide() end
		pin = CreateWorldPin(canvas)
		worldPin.pin = pin
	end
	-- The map's own pin placement when the client has it, else canvas size x spot.
	local placed = false
	if type(WorldMapFrame.SetPinPosition) == "function" then
		placed = pcall(WorldMapFrame.SetPinPosition, WorldMapFrame, pin, mapTarget.x, mapTarget.y)
	end
	if not placed then
		local width, height = canvas:GetWidth() or 0, canvas:GetHeight() or 0
		if width <= 1 or height <= 1 then
			pin:Hide()
			return
		end
		pin:ClearAllPoints()
		pin:SetPoint("CENTER", canvas, "TOPLEFT", width * mapTarget.x, -height * mapTarget.y)
	end
	pin:Show()
end

local function BuildWorldPin()
	-- Parented to the world map, so it only runs while the map is open: the
	-- player may zoom, pan or change zone.
	local driver = CreateFrame("Frame", nil, WorldMapFrame)
	-- Asked for in combat: the map turns to the beast's zone when the player opens it.
	driver:SetScript("OnShow", function()
		if mapTarget and mapTarget.pending and type(WorldMapFrame.SetMapID) == "function" then
			mapTarget.pending = nil
			pcall(WorldMapFrame.SetMapID, WorldMapFrame, mapTarget.map)
		end
	end)
	local wait = 0
	driver:SetScript("OnUpdate", function(_, elapsed)
		wait = wait - (elapsed or 0)
		if wait > 0 then return end
		wait = 0.05
		UI.UpdateWorldPin()
	end)
	worldPin = { driver = driver }
end

function UI.OpenMap(entry)
	if not entry or not entry.map then return end
	local place = entry.zoneName
	if entry.x and entry.y then
		place = (place and place ~= "" and (place .. " · ") or "") .. ns.Coord(entry.x) .. " " .. ns.Coord(entry.y)
	end
	mapTarget = {
		map = entry.map, name = entry.name, place = place,
		x = entry.x and entry.x / 100, y = entry.y and entry.y / 100,
	}

	-- Opening the map is blocked in combat; the point then waits for the player
	-- to open it (M).
	local inCombat = type(InCombatLockdown) == "function" and InCombatLockdown()
	if not inCombat then
		if C_Map and type(C_Map.OpenWorldMap) == "function" then
			pcall(C_Map.OpenWorldMap, entry.map)
		elseif type(OpenWorldMap) == "function" then
			pcall(OpenWorldMap, entry.map)
		end
		if WorldMapFrame and not WorldMapFrame:IsShown() and type(ShowUIPanel) == "function" then
			pcall(ShowUIPanel, WorldMapFrame)
		end
	end
	if not WorldMapFrame then return end
	if WorldMapFrame:IsShown() and type(WorldMapFrame.SetMapID) == "function" then
		pcall(WorldMapFrame.SetMapID, WorldMapFrame, entry.map)
	end
	if not worldPin then BuildWorldPin() end
	UI.UpdateWorldPin()
	if not mapTarget.x then return end
	if WorldMapFrame:IsShown() then
		ns.Print(L["%s shown on the map."]:format(entry.name or ""))
	else
		mapTarget.pending = true
		ns.Print(L["Open the map (M) to see %s: the map cannot open during combat."]:format(entry.name or ""))
	end
end

-----------------------------------------------------------------------------
-- Theme & font menu (gear button, right-click on the minimap button)
-----------------------------------------------------------------------------

do
	local MENU_W = 216
	local FONT_ROW_H = 20
	local FONT_VISIBLE_MAX = 10

	local function UpdateFontScroll(offset)
		local scroll = fontMenu.scroll
		if not scroll then return end
		fontMenu.offset = math.max(0, math.min(offset or 0, fontMenu.max))
		scroll:SetVerticalScroll(fontMenu.offset)
		local thumb = fontMenu.thumb
		if not thumb then return end
		if fontMenu.max <= 0 or fontMenu.contentH <= 0 or fontMenu.visibleH <= 0 then
			thumb:Hide()
			return
		end
		local thumbH = math.max(20, math.floor(fontMenu.visibleH * (fontMenu.visibleH / fontMenu.contentH) + 0.5))
		local track = math.max(0, fontMenu.visibleH - thumbH)
		local top = math.floor(track * (fontMenu.offset / fontMenu.max) + 0.5)
		thumb:SetHeight(thumbH)
		thumb:ClearAllPoints()
		thumb:SetPoint("TOPRIGHT", scroll, "TOPRIGHT", -2, -top)
		thumb:Show()
	end

	local function OnFontWheel(_, delta)
		if fontMenu.max <= 0 then return end
		UpdateFontScroll(fontMenu.offset - delta * (FONT_ROW_H * 2))
	end

	local function AcquireFontRow(index)
		local row = fontMenu.pool[index]
		if row then return row end
		row = CreateFrame("Button", nil, fontMenu.child)
		row:SetHeight(18)
		local hover = PaintedTexture(row, "HIGHLIGHT", "text", 0.08)
		hover:SetAllPoints()
		row.text = row:CreateFontString(nil, "ARTWORK", Font("body"))
		row.text:SetPoint("LEFT", 8, 0)
		row.text:SetPoint("RIGHT", -10, 0)
		row.text:SetJustifyH("LEFT")
		if row.text.SetWordWrap then row.text:SetWordWrap(false) end
		row:SetScript("OnClick", function(self)
			if self.key and ns.SetFont then ns.SetFont(self.key) end
		end)
		row:SetScript("OnMouseWheel", OnFontWheel)
		fontMenu.pool[index] = row
		return row
	end

	local function RefreshFontMenu()
		if not (themeMenu and fontMenu.scroll and fontMenu.child) then return end
		local choices = ns.FontChoices and ns.FontChoices() or {}
		local y = 0
		local shownSharedHeader = false
		local activeY = nil
		local activeFont = ns.fontKey or "auto"
		local needsScroll = #choices > FONT_VISIBLE_MAX
		local rowW = MENU_W - (needsScroll and 14 or 8)
		local sharedHeader = fontMenu.sharedHeader

		fontMenu.count = 0
		if sharedHeader then sharedHeader:Hide() end

		for _, choice in ipairs(choices) do
			if choice.source == "lsm" and not shownSharedHeader and sharedHeader then
				shownSharedHeader = true
				y = y + 4
				sharedHeader:ClearAllPoints()
				sharedHeader:SetPoint("TOPLEFT", fontMenu.child, "TOPLEFT", 8, -y)
				sharedHeader:SetPoint("TOPRIGHT", fontMenu.child, "TOPRIGHT", -8, -y)
				sharedHeader:Show()
				y = y + 16
			end
			fontMenu.count = fontMenu.count + 1
			local row = AcquireFontRow(fontMenu.count)
			row.key = choice.key
			row:ClearAllPoints()
			row:SetPoint("TOPLEFT", fontMenu.child, "TOPLEFT", 0, -y)
			row:SetSize(rowW, 18)
			-- Preview each entry in its own face (also keeps Hangul/CJK SharedMedia
			-- font names readable even while Inter is active).
			local ok, loaded = pcall(row.text.SetFont, row.text, choice.regular, 12, "")
			if not (ok and loaded ~= false) then
				pcall(row.text.SetFontObject, row.text, Font("body"))
			end
			row.text:SetText(choice.name)
			row:Show()
			if choice.key == activeFont then activeY = y end
			y = y + FONT_ROW_H
		end

		for index = fontMenu.count + 1, #fontMenu.pool do
			fontMenu.pool[index]:Hide()
		end

		fontMenu.contentH = math.max(FONT_ROW_H, y)
		fontMenu.visibleH = math.min(fontMenu.contentH, FONT_VISIBLE_MAX * FONT_ROW_H)
		fontMenu.max = math.max(0, fontMenu.contentH - fontMenu.visibleH)
		fontMenu.child:SetSize(rowW, fontMenu.contentH)
		fontMenu.scroll:SetHeight(fontMenu.visibleH)

		local themesH = 28 + #ns.themeList * 20
		local fontSectionTop = themesH + 31
		themeMenu:SetSize(MENU_W, fontSectionTop + fontMenu.visibleH + 8)

		local initialOffset = 0
		if activeY and fontMenu.max > 0 and activeY >= fontMenu.visibleH then
			initialOffset = activeY - math.floor(fontMenu.visibleH / 2)
		end
		UpdateFontScroll(initialOffset)
	end

	local function BuildThemeMenu()
		themeMenu = CreateFrame("Frame", "AtlasDeChasseThemeMenu", UIParent)
		themeMenu:SetFrameStrata("FULLSCREEN_DIALOG")
		themeMenu:SetClampedToScreen(true)
		local themesH = 28 + #ns.themeList * 20
		themeMenu:SetSize(MENU_W, themesH + 80)
		local border = PaintedTexture(themeMenu, "BACKGROUND", "line", nil, -8)
		border:SetAllPoints()
		local background = PaintedTexture(themeMenu, "BACKGROUND", "panel", nil, -7)
		background:SetPoint("TOPLEFT", 1, -1)
		background:SetPoint("BOTTOMRIGHT", -1, 1)

		local title = PaintedText(themeMenu, "label", "muted")
		title:SetPoint("TOPLEFT", 10, -8)
		title:SetText(L["Themes"])
		themeRowList = {}
		for index, theme in ipairs(ns.themeList) do
			local row = CreateFrame("Button", nil, themeMenu)
			row:SetPoint("TOPLEFT", 4, -(8 + index * 20))
			row:SetPoint("TOPRIGHT", -4, -(8 + index * 20))
			row:SetHeight(18)
			row.key = theme.key
			local hover = PaintedTexture(row, "HIGHLIGHT", "text", 0.08)
			hover:SetAllPoints()
			row.text = row:CreateFontString(nil, "ARTWORK", Font("body"))
			row.text:SetPoint("LEFT", 8, 0)
			row.text:SetText(theme.name)
			row:SetScript("OnClick", function()
				ns.SetTheme(theme.key)
				UI.Paint()
			end)
			themeRowList[#themeRowList + 1] = row
		end

		local divider = Hairline(themeMenu, 0.7)
		divider:SetPoint("TOPLEFT", 8, -(themesH + 6))
		divider:SetPoint("TOPRIGHT", -8, -(themesH + 6))
		divider:SetHeight(1)

		local fontTitle = PaintedText(themeMenu, "label", "muted")
		fontTitle:SetPoint("TOPLEFT", 10, -(themesH + 13))
		fontTitle:SetText(L["Font"])

		local scroll = CreateFrame("ScrollFrame", nil, themeMenu)
		scroll:SetPoint("TOPLEFT", 4, -(themesH + 31))
		scroll:SetPoint("TOPRIGHT", -4, -(themesH + 31))
		scroll:SetHeight(FONT_ROW_H)
		scroll:SetScript("OnMouseWheel", OnFontWheel)
		fontMenu.scroll = scroll

		local child = CreateFrame("Frame", nil, scroll)
		child:SetSize(MENU_W - 8, FONT_ROW_H)
		child:SetScript("OnMouseWheel", OnFontWheel)
		scroll:SetScrollChild(child)
		fontMenu.child = child

		local thumb = themeMenu:CreateTexture(nil, "OVERLAY")
		thumb:SetWidth(3)
		thumb:Hide()
		fontMenu.thumb = thumb

		local sharedHeader = PaintedText(child, "small", "muted")
		sharedHeader:SetHeight(14)
		sharedHeader:SetJustifyH("LEFT")
		sharedHeader:SetText("SharedMedia")
		sharedHeader:Hide()
		fontMenu.sharedHeader = sharedHeader

		themeMenu:Hide()
	end

	function UI.OpenThemeMenu(anchor)
		if not themeMenu then BuildThemeMenu() end
		RefreshFontMenu()
		themeMenu:ClearAllPoints()
		themeMenu:SetPoint("TOPRIGHT", anchor or gearButton or UIParent, "BOTTOMRIGHT", 0, -4)
		themeMenu:Show()
		UI.Paint()
	end
end

function UI.CloseThemeMenu()
	if themeMenu then themeMenu:Hide() end
	if familyMenu then familyMenu:Hide() end
end

function UI.ToggleThemeMenu(anchor)
	if not themeMenu then
		UI.OpenThemeMenu(anchor)
		return
	end
	if themeMenu:IsShown() then themeMenu:Hide() else UI.OpenThemeMenu(anchor) end
end

-----------------------------------------------------------------------------
-- Family dropdown, for browsing without a pet
-----------------------------------------------------------------------------

local function BuildFamilyMenu()
	familyMenu = CreateFrame("Frame", "AtlasDeChasseFamilyMenu", UIParent)
	familyMenu:SetFrameStrata("FULLSCREEN_DIALOG")
	local border = PaintedTexture(familyMenu, "BACKGROUND", "line", nil, -8)
	border:SetAllPoints()
	familyMenu.border = border
	local background = PaintedTexture(familyMenu, "BACKGROUND", "panel", nil, -7)
	background:SetPoint("TOPLEFT", 1, -1)
	background:SetPoint("BOTTOMRIGHT", -1, 1)
	familyMenu.background = background
	familyMenuRows = {}
	local order = ns.FamilyOrder()
	local columns = #order > 14 and 2 or 1
	local rows = math.ceil(#order / columns)
	familyMenu:SetSize(columns * 110 + 8, rows * 18 + 8)
	for index, familyId in ipairs(order) do
		local column = math.floor((index - 1) / rows)
		local line = (index - 1) % rows
		local row = CreateFrame("Button", nil, familyMenu)
		row:SetPoint("TOPLEFT", 4 + column * 110, -(4 + line * 18))
		row:SetSize(106, 18)
		row.familyId = familyId
		local hover = PaintedTexture(row, "HIGHLIGHT", "text", 0.08)
		hover:SetAllPoints()
		row.text = PaintedText(row, "body", "dim")
		row.text:SetPoint("LEFT", 6, 0)
		row.text:SetText(ns.Pet.DisplayName(familyId))
		row:SetScript("OnClick", function()
			familyMenu:Hide()
			if ns.BrowseFamily then ns.BrowseFamily(familyId) end
		end)
		familyMenuRows[#familyMenuRows + 1] = row
	end
	familyMenu:Hide()
end

function UI.ToggleFamilyMenu()
	if not familyMenu then BuildFamilyMenu() end
	if familyMenu:IsShown() then
		familyMenu:Hide()
		return
	end
	familyMenu:ClearAllPoints()
	familyMenu:SetPoint("TOPLEFT", familyButton, "BOTTOMLEFT", 0, -4)
	familyMenu:Show()
	UI.Paint()
end

-----------------------------------------------------------------------------
-- The kit of the pet page (PetView.lua): the building blocks and the reads this
-- file owns, handed over as one table so no function of this file grows an
-- upvalue for them.
-----------------------------------------------------------------------------

-- Sets the header of the window for a page this file does not build itself.
local function SetHeader(name, second, line)
	titleName:SetText(name or "")
	titleRank:SetText(second or "")
	subtitle:SetText(line or "")
	learnedBadge:Hide()
end

-- Puts a shaped texture (a disc) under a theme token: the ring a portrait sits
-- in is tinted, never flattened.
local function PaintVertex(object, token, alpha)
	painters[#painters + 1] = { object = object, kind = "vertex", token = token, alpha = alpha }
end

UI.kit = {
	cover = Cover,
	pageTop = HEADER_H + TAB_H + 1,
	pageWidth = W - 2,
	disc = DISC,
	Roles = ROLES,
	Font = Font,
	PaintedText = PaintedText,
	PaintedTexture = PaintedTexture,
	PaintVertex = PaintVertex,
	Pill = Pill,
	SetPillColor = SetPillColor,
	SetTextColor = SetTextColor,
	SetTextureColor = SetTextureColor,
	DIET = DIET,
	RoundPortrait = RoundPortrait,
	SetBeastPortrait = SetBeastPortrait,
	SpeedText = SpeedText,
	SignedPercent = SignedPercent,
	SetHeader = SetHeader,
}
