-- Atlas de chasse · the addon's own colour themes.
-- One token table per theme; every coloured region of the window reads its
-- colour from here through ns.Token, so switching a theme repaints the whole
-- open window at once. Inspired by Polestar's look, no code taken from it.
local _, ns = ...

local function Hex(value)
	local r = tonumber(value:sub(1, 2), 16) / 255
	local g = tonumber(value:sub(3, 4), 16) / 255
	local b = tonumber(value:sub(5, 6), 16) / 255
	return { r = r, g = g, b = b }
end

-- Every token a theme must provide. "line" is the hairline colour.
local TOKENS = {
	"bg", "panel", "alt", "sidebar", "sky", "line",
	"text", "dim", "muted", "accent", "onAccent",
	"ok", "danger", "npc", "place", "spell",
}

local function Theme(key, name, colors)
	local tokens = {}
	for _, token in ipairs(TOKENS) do
		local value = colors[token]
		if type(value) ~= "string" then
			error("theme " .. key .. " misses the token " .. token, 2)
		end
		tokens[token] = Hex(value)
	end
	return { key = key, name = name, tokens = tokens }
end

ns.themeList = {
	Theme("crepuscule", ns.L["Twilight"], {
		bg = "181d2d", panel = "1c2234", alt = "232a3f", sidebar = "121624",
		sky = "283254", line = "3a4360",
		text = "f7f8fd", dim = "c3cadd", muted = "9aa2b9",
		accent = "e6ba66", onAccent = "0a0d14",
		ok = "6bd999", danger = "f57373", npc = "94c9ff", place = "f5ad85", spell = "78dbed",
	}),
	Theme("nuit", ns.L["Night"], {
		bg = "0b0e17", panel = "10141f", alt = "161c2a", sidebar = "070910",
		sky = "1a2340", line = "28324b",
		text = "eef1fa", dim = "b6bdd0", muted = "7d859b",
		accent = "8fb2ff", onAccent = "070a14",
		ok = "6bd999", danger = "f58a8a", npc = "a9d4ff", place = "f2b795", spell = "86e6f5",
	}),
	Theme("graphite", ns.L["Graphite"], {
		bg = "1b1b1d", panel = "222225", alt = "2b2b2f", sidebar = "141416",
		sky = "34343a", line = "44444b",
		text = "f2f2f4", dim = "c6c6cc", muted = "9a9aa2",
		accent = "d9d9df", onAccent = "141416",
		ok = "8fd7a6", danger = "ef8a8a", npc = "b9d4ea", place = "e6c39f", spell = "a9dbe6",
	}),
	Theme("parchemin", ns.L["Parchment"], {
		bg = "f4ecd8", panel = "fbf6e8", alt = "e9dec3", sidebar = "e6d8b7",
		sky = "f7e3b6", line = "c2b08a",
		text = "2a2118", dim = "4c4030", muted = "6d5c46",
		accent = "8a5a12", onAccent = "fdf6e6",
		ok = "2f7a4a", danger = "a83232", npc = "1f5f8b", place = "8a4a20", spell = "1e6d7a",
	}),
}

ns.themeByKey = {}
ns.themeOrder = {}

-- Accents folded so "/atlas theme crepuscule" finds "Crépuscule".
local FOLD = { ["é"] = "e", ["è"] = "e", ["ê"] = "e", ["à"] = "a", ["â"] = "a", ["î"] = "i", ["ô"] = "o", ["û"] = "u", ["ç"] = "c" }

local function Fold(text)
	return (tostring(text):lower():gsub("[éèêàâîôûç]", FOLD))
end
ns.Fold = Fold

for _, theme in ipairs(ns.themeList) do
	ns.themeByKey[Fold(theme.key)] = theme
	ns.themeByKey[Fold(theme.name)] = theme
	ns.themeOrder[#ns.themeOrder + 1] = theme.key
end

-- Theme by key or display name ("parchemin", "Parchemin", "crepuscule").
function ns.Theme(key)
	if type(key) ~= "string" then return nil end
	return ns.themeByKey[Fold(key)]
end

-- The colour of a token in the active theme, as r, g, b.
function ns.Token(token)
	local theme = ns.activeTheme or ns.themeList[1]
	local color = theme.tokens[token]
	if not color then return 1, 0, 1 end
	return color.r, color.g, color.b
end

-----------------------------------------------------------------------------
-- Fonts: Inter on Latin/Cyrillic clients, the client's own font on Korean
-- and Chinese clients (Inter has no Hangul or CJK glyphs), plus the WoW
-- native fonts and any LibSharedMedia-3.0 fonts the player already has.
-----------------------------------------------------------------------------

local L = ns.L
local MEDIA_FONTS = "Interface\\AddOns\\AtlasDeChasse\\Media\\Fonts\\"
local INTER_FACES = {
	regular = MEDIA_FONTS .. "Inter-Regular.ttf",
	semibold = MEDIA_FONTS .. "Inter-SemiBold.ttf",
}
local CJK_LOCALES = { koKR = true, zhCN = true, zhTW = true }
local FONT_SPECS = {
	title = { "AtlasDeChasseFontTitle", "semibold", 17 },
	name = { "AtlasDeChasseFontName", "semibold", 13 },
	body = { "AtlasDeChasseFontBody", "regular", 12 },
	strong = { "AtlasDeChasseFontStrong", "semibold", 12 },
	small = { "AtlasDeChasseFontSmall", "regular", 11 },
	label = { "AtlasDeChasseFontLabel", "semibold", 11 },
}

local NATIVE_BY_LOCALE = {
	koKR = {
		{ key = "2002", name = "2002", path = "Fonts\\2002.TTF" },
		{ key = "2002b", name = "2002 Bold", path = "Fonts\\2002B.TTF" },
		{ key = "k_pagetext", name = "K Pagetext", path = "Fonts\\K_Pagetext.TTF" },
		{ key = "k_damage", name = "K Damage", path = "Fonts\\K_Damage.TTF" },
	},
	zhCN = {
		{ key = "arkai_t", name = "ARKai", path = "Fonts\\ARKai_T.ttf" },
		{ key = "arkai_c", name = "ARKai Combat", path = "Fonts\\ARKai_C.ttf" },
		{ key = "arhei", name = "ARHei", path = "Fonts\\ARHei.ttf" },
	},
	zhTW = {
		{ key = "blei00d", name = "bLEI00D", path = "Fonts\\blei00d.TTF" },
		{ key = "bkai00m", name = "bKAI00M", path = "Fonts\\bKAI00M.ttf" },
		{ key = "bhei01b", name = "bHEI01B", path = "Fonts\\bHEI01B.ttf" },
		{ key = "bhei00m", name = "bHEI00M", path = "Fonts\\bHEI00M.ttf" },
	},
	ruRU = {
		{ key = "frizqt", name = "Friz Quadrata", path = "Fonts\\FRIZQT___CYR.TTF" },
		{ key = "arialn", name = "Arial Narrow", path = "Fonts\\ARIALN.TTF" },
		{ key = "morpheus", name = "Morpheus", path = "Fonts\\MORPHEUS_CYR.TTF" },
		{ key = "skurri", name = "Skurri", path = "Fonts\\SKURRI_CYR.TTF" },
	},
}
local NATIVE_WESTERN = {
	{ key = "frizqt", name = "Friz Quadrata", path = "Fonts\\FRIZQT__.TTF" },
	{ key = "arialn", name = "Arial Narrow", path = "Fonts\\ARIALN.TTF" },
	{ key = "morpheus", name = "Morpheus", path = "Fonts\\MORPHEUS.TTF" },
	{ key = "skurri", name = "Skurri", path = "Fonts\\skurri.ttf" },
}

local probeFont
local fontSupportCache = {}
local lsmWatched = false
local lsmHandle = {}

local function NormalizePath(path)
	if type(path) ~= "string" then return "" end
	return (path:gsub("/", "\\"):lower())
end

local function GameFontPath()
	if type(STANDARD_TEXT_FONT) == "string" and STANDARD_TEXT_FONT ~= "" then
		return STANDARD_TEXT_FONT
	end
	if GameFontNormal and type(GameFontNormal.GetFont) == "function" then
		local ok, path = pcall(GameFontNormal.GetFont, GameFontNormal)
		if ok and type(path) == "string" and path ~= "" then return path end
	end
	return "Fonts\\FRIZQT__.TTF"
end

-- Tests a font path once on a reusable probe object so the menu never offers
-- a file absent from this client.
local function CanLoadFont(path)
	if type(path) ~= "string" or path == "" then return false end
	local cached = fontSupportCache[path]
	if cached ~= nil then return cached end
	if type(CreateFont) ~= "function" then return false end
	if not probeFont then
		probeFont = _G.AtlasDeChasseFontProbe or CreateFont("AtlasDeChasseFontProbe")
	end
	if not probeFont then return false end
	local ok, loaded = pcall(probeFont.SetFont, probeFont, path, 12, "")
	local valid = false
	if ok then
		if loaded == true then
			valid = true
		elseif loaded ~= false then
			local current = probeFont:GetFont()
			valid = type(current) == "string" and NormalizePath(current) == NormalizePath(path)
		end
	end
	fontSupportCache[path] = valid
	return valid
end

local function GameFontFaces()
	local regular = GameFontPath()
	local semibold = regular
	if ns.locale == "koKR" and NormalizePath(regular):find("2002%.ttf$") and CanLoadFont("Fonts\\2002B.TTF") then
		semibold = "Fonts\\2002B.TTF"
	end
	return { regular = regular, semibold = semibold, isInter = false }
end

local function AutoFontFaces()
	if CJK_LOCALES[ns.locale] then return GameFontFaces() end
	return { regular = INTER_FACES.regular, semibold = INTER_FACES.semibold, isInter = true }
end

local function NativeList()
	return NATIVE_BY_LOCALE[ns.locale] or NATIVE_WESTERN
end

local function SharedMedia()
	local stub = rawget(_G, "LibStub")
	if type(stub) ~= "table" and type(stub) ~= "function" then return nil end
	local ok, lsm = pcall(stub, "LibSharedMedia-3.0", true)
	if ok and type(lsm) == "table" and type(lsm.List) == "function" and type(lsm.Fetch) == "function" then
		return lsm
	end
	return nil
end

local function ResolveFont(key)
	if type(key) ~= "string" or key == "" or key == "auto" then
		return AutoFontFaces()
	end
	if key == "inter" then
		return { regular = INTER_FACES.regular, semibold = INTER_FACES.semibold, isInter = true }
	end
	if key == "game" then
		return GameFontFaces()
	end
	for _, entry in ipairs(NativeList()) do
		if entry.key == key then
			if CanLoadFont(entry.path) then
				return { regular = entry.path, semibold = entry.path, isInter = false }
			end
			return AutoFontFaces()
		end
	end
	local lsmName = key:match("^lsm:(.+)$")
	if lsmName then
		local lsm = SharedMedia()
		if lsm then
			local ok, path = pcall(lsm.Fetch, lsm, "font", lsmName, true)
			if ok and type(path) == "string" and path ~= "" then
				return { regular = path, semibold = path, isInter = false }
			end
		end
	end
	return AutoFontFaces()
end

-- All font choices available right now: built-in (Auto, Inter, Game font,
-- native client fonts) plus any fonts LibSharedMedia-3.0 exposes.
function ns.FontChoices()
	local choices = {}
	local autoFaces = AutoFontFaces()
	local autoTarget = autoFaces.isInter and "Inter" or L["Game font"]
	local gameFaces = GameFontFaces()
	local gameNorm = NormalizePath(gameFaces.regular)
	local interNorm = NormalizePath(INTER_FACES.regular)
	local hasCreate = type(CreateFont) == "function"

	choices[#choices + 1] = {
		key = "auto",
		name = L["Auto (%s)"]:format(autoTarget),
		shortName = L["Auto"],
		source = "builtin",
		regular = autoFaces.regular,
		semibold = autoFaces.semibold,
		isInter = autoFaces.isInter,
	}
	if not hasCreate or CanLoadFont(INTER_FACES.regular) then
		choices[#choices + 1] = {
			key = "inter",
			name = "Inter",
			source = "builtin",
			regular = INTER_FACES.regular,
			semibold = INTER_FACES.semibold,
			isInter = true,
		}
	end
	choices[#choices + 1] = {
		key = "game",
		name = L["Game font"],
		source = "builtin",
		regular = gameFaces.regular,
		semibold = gameFaces.semibold,
		isInter = false,
	}

	for _, entry in ipairs(NativeList()) do
		if NormalizePath(entry.path) ~= gameNorm and (not hasCreate or CanLoadFont(entry.path)) then
			choices[#choices + 1] = {
				key = entry.key,
				name = entry.name,
				source = "builtin",
				regular = entry.path,
				semibold = entry.path,
				isInter = false,
			}
		end
	end

	local sharedCount = 0
	local lsm = SharedMedia()
	if lsm then
		local okList, list = pcall(lsm.List, lsm, "font")
		if okList and type(list) == "table" then
			for _, name in ipairs(list) do
				if type(name) == "string" and name ~= "" then
					local okPath, path = pcall(lsm.Fetch, lsm, "font", name, true)
					if okPath and type(path) == "string" and path ~= "" and NormalizePath(path) ~= interNorm then
						sharedCount = sharedCount + 1
						choices[#choices + 1] = {
							key = "lsm:" .. name,
							name = name,
							source = "lsm",
							regular = path,
							semibold = path,
							isInter = false,
						}
					end
				end
			end
		end
	end

	return choices, sharedCount
end

-- Looks up a font by key, display name, native alias or bare SharedMedia name.
function ns.FindFont(query)
	if type(query) ~= "string" then return nil end
	local wanted = Fold(query:gsub("^%s+", ""):gsub("%s+$", ""))
	if wanted == "" then return nil end
	local choices = ns.FontChoices()
	for _, choice in ipairs(choices) do
		if Fold(choice.key) == wanted or Fold(choice.name) == wanted then
			return choice
		end
		if choice.shortName and Fold(choice.shortName) == wanted then
			return choice
		end
	end
	-- Native aliases that matched STANDARD_TEXT_FONT (e.g. "/atlas font 2002" on koKR)
	local gameNorm = NormalizePath(GameFontPath())
	for _, entry in ipairs(NativeList()) do
		if (Fold(entry.key) == wanted or Fold(entry.name) == wanted) and NormalizePath(entry.path) == gameNorm then
			for _, choice in ipairs(choices) do
				if choice.key == "game" then return choice end
			end
		end
	end
	return nil
end

function ns.FontDisplayName(key)
	local target = (type(key) == "string" and key ~= "") and key or "auto"
	for _, choice in ipairs(ns.FontChoices()) do
		if choice.key == target then return choice.name end
	end
	local lsmName = target:match("^lsm:(.+)$")
	return lsmName or target
end

-- The font template of a role ("body", "label", ...).
function ns.Font(role)
	local spec = FONT_SPECS[role] or FONT_SPECS.body
	return spec[1]
end

-- Applies a font key to every Font object at once: open frames redraw live.
-- ns.fontReady is true only when Inter actually loaded for every role (Inter
-- draws "→" and "−", which other fonts may lack).
function ns.ApplyFont(key)
	local target = (type(key) == "string" and key ~= "") and key or (ns.db and ns.db.font) or "auto"
	ns.fontKey = target
	if type(CreateFont) ~= "function" then
		ns.fontReady = false
		return false
	end
	local resolved = ResolveFont(target)
	local fallback = GameFontPath()
	local allPrimary = true
	for _, spec in pairs(FONT_SPECS) do
		local name, face, size = spec[1], spec[2], spec[3]
		local font = _G[name] or CreateFont(name)
		local path = resolved[face] or resolved.regular or fallback
		local ok, loaded = pcall(font.SetFont, font, path, size, "")
		if not (ok and loaded ~= false and font:GetFont()) then
			allPrimary = false
			pcall(font.SetFont, font, fallback, size, "")
		end
	end
	ns.fontReady = resolved.isInter == true and allPrimary
	return ns.fontReady
end

-- Re-applies a saved SharedMedia font if another addon registers it late.
function ns.WatchSharedMedia()
	if lsmWatched then return end
	local lsm = SharedMedia()
	if not (lsm and type(lsm.RegisterCallback) == "function") then return end
	local ok = pcall(lsm.RegisterCallback, lsmHandle, "LibSharedMedia_Registered", function(_, mediaType, key)
		if mediaType ~= "font" then return end
		if ns.db and ns.db.font == ("lsm:" .. tostring(key)) then
			ns.ApplyFont(ns.db.font)
			if ns.ui and ns.ui.frame and ns.ui.frame:IsShown() then
				if ns.ui.Render then pcall(ns.ui.Render) end
				if ns.ui.Paint then pcall(ns.ui.Paint) end
			end
		end
	end)
	if ok then lsmWatched = true end
end

-- Create the font objects at load with the locale default; Core.lua re-applies
-- the player's saved choice at ADDON_LOADED and PLAYER_LOGIN.
ns.ApplyFont("auto")
