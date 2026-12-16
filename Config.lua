local addonName, ZBUI = ...
_G.ZygorBlizzardUI = ZBUI

-- Each feature puts its SkinData flags (read by BlizzardUI.lua) and the skin values that
-- go with them on Zygor's "blizzard" style ("Quest Tracker (Blizzard)"). Its glass variant
-- inherits them. Other Zygor skins are never touched.
-- Features are applied once, when this addon loads, so a change needs a /reload.

local ZGV = ZygorGuidesViewer
if not ZGV then return end

local SKINSDIR = ZGV.SKINSDIR
local NONE      = {0,0,0,0}
local GOLD      = {1.00,0.82,0.00,1}
local INVISIBLE = {bgFile=SKINSDIR.."blank",edgeFile=SKINSDIR.."blank",tile=true,edgeSize=1,tileSize=16,insets={left=0,right=0,top=0,bottom=0}}

ZBUI.STYLE_ID = "blizzard"

ZBUI.Features = {
	{
		key = "forceSkin",
		label = "Use the Quest Tracker (Blizzard) skin on every character",
		desc = "Zygor stores its skin per character. With this on, every character logs in with the Quest Tracker (Blizzard) skin (or its glass variant if Enable Transparency is on).",
		apply = function() end,
		afterLoad = function(style)
			local p = ZGV.db and ZGV.db.profile
			if not p or not ZGV.SetSkin then return end
			if p.skin == "default" and p.skinstyle == ZBUI.STYLE_ID then return end
			ZGV:SetSkin("default",ZBUI.STYLE_ID)   -- same call as picking it under Viewer skin; keeps the glass toggle
		end,
	},
	{
		key = "options",
		label = "Open Zygor's options in Blizzard's Settings",
		desc = "Every Zygor options button opens Esc > Options > AddOns > Zygor Guides Viewer instead of Zygor's own window.",
		apply = function(S)
			S.OptionsInBlizzardSettings = true
		end,
	},
	{
		key = "settingsWidgets",
		label = "Blizzard-style controls on Zygor's option pages",
		desc = "Checkboxes, sliders, headings and the scrollbar look like Blizzard's own settings.",
		apply = function(S)
			S.BlizzardSettingsWidgets = true
		end,
	},
	{
		key = "guideMenu",
		label = "Guide menu in a Blizzard window",
		desc = "Blizzard window border, title bar, inset and search box around Zygor's guide menu.",
		apply = function(S)
			S.BlizzardWindow = true

			local DARK = {0,0,0,0.25}          -- subtle shading for the side columns, on top of Blizzard's inset
			S.GuideMenuBackdrop = INVISIBLE
			S.GuideMenuBackdropColor = NONE
			S.GuideMenuBackdropBorderColor = NONE
			S.GuideMenuHeaderFooterBackground = NONE
			S.GuideMenuHeaderFooterBorder = NONE
			S.GuideMenuSectionBorder = NONE
			S.GuideMenuContentBackground = NONE
			S.GuideMenuContentBackdrop = INVISIBLE
			S.GuideMenuContentBackdropColor = NONE
			S.GuideMenuContentBackdropBorderColor = NONE
			S.GuideMenuMenuBackground = INVISIBLE
			S.GuideMenuMenuBackgroundColor = NONE
			S.GuideMenuMenuBackdropBorderColor = NONE
			S.GuideMenuDetailsBackdrop = {bgFile=SKINSDIR.."white",edgeFile=SKINSDIR.."blank",tile=true,edgeSize=1,tileSize=16,insets={left=0,right=0,top=0,bottom=0}}
			S.GuideMenuDetailsBackground = DARK
			S.GuideMenuDetailsBackdropColor = DARK
			S.GuideMenuDetailsBackdropBorderColor = NONE
			S.GuideMenuExpandedBackdropColor = DARK
			S.GuideMenuExpandedBackdropBorderColor = NONE
			S.GuideMenuGuideButtonDecorColor = GOLD
			S.GuideMenuTinyMargin = 0

			-- search box: Blizzard's search border is drawn by BlizzardUI.lua, Zygor's white box goes away
			S.SearchBackdrop = INVISIBLE
			S.SearchEditBackdropColor = NONE
			S.SearchEditBorderColor = NONE
			S.SearchEditTextColor = {0.5,0.5,0.5,1}        -- "Search" placeholder, like Blizzard's instructions text
			S.SearchEditTextColorActive = {1,1,1,1}

			-- home page widgets (guide history, level/gold tracker): no black boxes
			S.WidgetsBackdropColor = {0,0,0,0.3}
			S.WidgetsBackdropBorderColor = {1,1,1,0.08}
		end,
	},
	{
		key = "fonts",
		label = "Blizzard font and scrollbars in Zygor's windows",
		desc = "Friz Quadrata with a shadow instead of Zygor's font, and Blizzard's thin scrollbars.",
		apply = function(S)
			S.BlizzardFonts = true
			S.BlizzardScrollBars = true
		end,
	},
	{
		key = "branding",
		label = "Hide the Zygor logo and mascot",
		desc = "Hides the mascot and logo placeholders in the guide menu. Guide images stay.",
		apply = function(S)
			S.HideZygorBranding = true
		end,
	},
	{
		key = "popups",
		label = "Popups and small menus in Blizzard style",
		desc = "Zygor's popups look like Blizzard dialogs; small menus get Blizzard's tooltip border.",
		apply = function(S)
			S.BlizzardNotifications = true
			S.NotificationPopupShowHeader = false     -- no Zygor logo bar on top of popups
			S.NotificationPopupHeaderBackdrop = INVISIBLE
			S.NotificationPopupHeaderBackdropColor = NONE
			S.NotificationPopupHeaderBackdropBorderColor = NONE
			S.NotificationPopupContentBackdrop = INVISIBLE   -- the dialog border is drawn by BlizzardUI.lua
			S.NotificationPopupContentBackdropColor = NONE
			S.NotificationPopupContentBackdropBorderColor = NONE

			-- toasts, notification list and Zygor's small menus: Blizzard's tooltip border and background
			local TOOLTIP = {bgFile="Interface\\Tooltips\\UI-Tooltip-Background",edgeFile="Interface\\Tooltips\\UI-Tooltip-Border",tile=true,tileSize=16,edgeSize=16,insets={left=4,right=4,top=4,bottom=4}}
			local TOOLTIP_BG = {0.06,0.06,0.06,0.92}
			local TOOLTIP_BORDER = {1,1,1,1}
			S.FloatMenuBackdrop = TOOLTIP
			S.FloatMenuBackdropColor = TOOLTIP_BG
			S.FloatMenuBackdropBorderColor = TOOLTIP_BORDER
			S.FloatMenuSmallBackdrop = TOOLTIP
			S.FloatMenuSmallBackdropColor = TOOLTIP_BG
			S.FloatMenuSmallBackdropBorderColor = TOOLTIP_BORDER
			S.FloatMenuSeparatorolor = {1,1,1,0.15}   -- sic: Zygor's own property name
			S.NotificationBackdrop = TOOLTIP
			S.NotificationBackdropColor = TOOLTIP_BG
			S.NotificationBackdropBorderColor = TOOLTIP_BORDER
			S.NotificationDecorColor = {1,1,1,0.15}
			S.NotificationTextColor = {0.8,0.8,0.8,1}
			S.NotificationTextColorOver = {1,1,1,1}
		end,
	},
	{
		key = "balloon",
		default = false,   -- Blizzard's help balloon is shared with the action bars: in combat it can make them vanish
		label = "Notifications as a balloon next to the Social button",
		desc = "New Zygor notifications appear in Blizzard's help balloon next to the Social (O) button. Click it to act, X to dismiss. Off by default: it can make the action bars disappear in combat.",
		apply = function(S)
			S.NotificationsAtSocialButton = true
		end,
	},
	{
		key = "list",
		label = "Notification list as a Blizzard menu",
		desc = "Clicking Zygor's minimap icon opens the notification list as a Blizzard menu.",
		apply = function(S)
			S.BlizzardNotificationList = true
		end,
	},
}

function ZBUI:GetStyle()
	local skin = ZGV.Skins and ZGV.Skins.GetSkin and ZGV.Skins:GetSkin("default")
	return skin and skin.styles and skin.styles[ZBUI.STYLE_ID]
end

local defaults = {}
for _,f in ipairs(ZBUI.Features) do defaults[f.key] = f.default ~= false end   -- on unless a feature says otherwise

function ZBUI:IsOn(key)
	if not ZygorBlizzardUIDB then return false end
	local v = ZygorBlizzardUIDB[key]
	if v == nil then return defaults[key] ~= false end
	return v
end

local loader = CreateFrame("Frame")
loader:RegisterEvent("ADDON_LOADED")
loader:SetScript("OnEvent",function(self,_,name)
	if name ~= addonName then return end
	self:UnregisterAllEvents()
	ZygorBlizzardUIDB = ZygorBlizzardUIDB or {}

	local style = ZBUI:GetStyle()
	if not style then
		ZBUI.missingStyle = true
		print("|cffffd100Zygor Blizzard UI:|r Zygor's \"Quest Tracker (Blizzard)\" skin was not found, nothing is changed.")
		return
	end
	for _,f in ipairs(ZBUI.Features) do
		if ZBUI:IsOn(f.key) then f.apply(style) end
	end
	for _,f in ipairs(ZBUI.Features) do
		if f.afterLoad and ZBUI:IsOn(f.key) then f.afterLoad(style) end
	end
	ZBUI.applied = true
end)
