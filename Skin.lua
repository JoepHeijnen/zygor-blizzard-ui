local addonName, ZBUI = ...

-- The "Quest Tracker (Blizzard)" skin: makes the Zygor viewer look like Blizzard's own
-- objective/quest tracker. Zygor's own files are not changed: this file registers the
-- style with Zygor and adds what the style needs by wrapping Zygor's functions.
-- Everything below only acts when the current style carries the matching SkinData flag,
-- so Zygor's other skins look exactly as shipped.

local ZGV = ZygorGuidesViewer
if not ZGV or not ZGV.Skins or not ZGV.UI then return end

local SKIN = ZGV.Skins:GetSkin("default")
local STEALTH = SKIN and SKIN.styles and SKIN.styles.stealth
if not STEALTH then return end

local CHAIN = ZGV.ChainCall
local SkinData = ZGV.UI.SkinData
local STYLE_ID = "blizzard"

-- Calls after(...) after the original function, with the same arguments.
local function HookAfter(obj,key,after)
	local orig = obj and obj[key]
	if type(orig)~="function" then return end
	obj[key] = function(...)
		local r = {orig(...)}
		after(...)
		return unpack(r)
	end
end

---------------------------------------------------------------- Style

-- Everything not set here is inherited from the Stealth style.
local STYLE = SKIN:AddStyle(STYLE_ID,"Quest Tracker (Blizzard)","stealth")

-- The style uses Stealth's textures, so it reads them from Stealth's folder.
local function StealthDir() return STEALTH:GetDir() end
STYLE.GetDir = StealthDir

local SKINSDIR = ZGV.SKINSDIR

------------------- Colors
local NONE     = {0,0,0,0}
local GOLD     = {1.00,0.82,0.00,1}   -- NORMAL_FONT_COLOR, tracker headers/titles
local WHITE    = {1,1,1,1}
local HOVER    = {1,1,1,0.08}

-- A backdrop that draws nothing (blank.tga is fully transparent) but still
-- creates all backdrop pieces, so code that touches them keeps working.
local INVISIBLE = {bgFile=SKINSDIR.."blank",edgeFile=SKINSDIR.."blank",tile=true,edgeSize=1,tileSize=16,insets={left=0,right=0,top=0,bottom=0}}

STYLE.Transparent = NONE
STYLE.Accent = GOLD
STYLE.UseOpacity = false

------------------- Quest-tracker specific switches (read by the hooks below)
STYLE.Font = "Fonts\\FRIZQT__.TTF"
STYLE.FontBold = "Fonts\\FRIZQT__.TTF"
STYLE.TrackerHeader = "UI-QuestTracker-Primary-Objective-Header"
STYLE.TrackerSubHeader = "UI-QuestTracker-Secondary-Objective-Header"
STYLE.TrackerTitle = "Zygor Guide"
STYLE.NoGoalBackgrounds = true
STYLE.TextShadow = true
STYLE.CollapseButton = true  -- the X becomes the tracker's collapse/expand button
STYLE.HideMenuButton = true  -- no options icon in the title bar (use the minimap button or /zygor)
STYLE.TitleLogoTint = GOLD   -- tab +/>> buttons tinted gold

------------------- Main window: fully transparent
STYLE.WindowBackdrop = INVISIBLE
STYLE.WindowBackdropColor = NONE
STYLE.WindowBackdropBorderColor = NONE
STYLE.WindowBottomBackdropColor = NONE
STYLE.WindowBottomBackdropBorderColor = NONE

STYLE.SystemBarBackdropColor = NONE
STYLE.SystemBarBackdropBorderColor = NONE

------------------- Steps: no blocks behind them
STYLE.StepBackdrop = INVISIBLE
STYLE.StepBorderBackdrop = INVISIBLE
STYLE.StepBackdropColor = NONE
STYLE.StepBackdropBorderColor = NONE
STYLE.StepStickySeparatorColor = {GOLD[1],GOLD[2],GOLD[3],0.5}
STYLE.StepLineBackBackdropColor = NONE
-- Spacing measured from the Blizzard objective tracker (in the same UI scale):
--   header 32 high, text 7px in; "Quests" bar 26 high, 6px below the header;
--   quest title text 20px in with its icon left of it, 12pt; objectives 12pt right below.
STYLE.TitleBarHeight = 32
STYLE.TabsGap = 6
STYLE.TabsHeight = 23               -- tab container = TabsHeight+3 = 26
STYLE.ArrowsInTabBar = true         -- no step bar: < > arrows right after the guide name
STYLE.ArrowScale = 0.7
STYLE.HideStepIcons = true          -- no icons in front of the steps
STYLE.TrackerTextInset = 7          -- without icons: step text starts under the header text (7px, like "Quests")
STYLE.TrackerLines = true           -- step lines styled like tracker quests: gold titles, grey objectives, no inline colors
STYLE.TrackerFontSize = 12          -- Blizzard tracker block/objective font size
STYLE.TrackerLineSpacing = 2
STYLE.TrackerObjectiveIndent = 7    -- measured side by side: tracker objectives start a bit right of the quest title
STYLE.TrackerColorHeader = {1,0.82,0}            -- title gold, as bright as it looks in the tracker
STYLE.TrackerColorHeaderHighlight = {1,0.93,0.55}
STYLE.TrackerColorName = {1,0.93,0.55}       -- quest, NPC and item names light gold on the gold step text
STYLE.TrackerColorNormal = {1,1,1}           -- explanation lines ("Inside the building.") white
STYLE.TrackerColorNormalHighlight = {1,1,1}
STYLE.HideProgressBar = true        -- the Blizzard tracker has no progress bar
STYLE.ProgressBarSpaceHeight = 0
STYLE.TabsTopOffset = -9            -- step list starts 10px below the guide bar (like quests below "Quests")
STYLE.TopHeight = 60 - 9            -- must equal 60+TabsTopOffset, used for Zygor's auto-height
STYLE.ViewerMargin = 0              -- headers run edge to edge, like the tracker
STYLE.StepLinePaddingWidth = 0      -- icon against the left edge (tracker's quest icon even hangs outside)
STYLE.StepLinePaddingHeight = 2.5   -- a bit more air between lines than the tracker
STYLE.StepLineIconMarginRight = 12  -- measured side by side: step text lines up with the quest titles
STYLE.StepSpacing = 10              -- space between steps, like between quests

------------------- Tabs (guide name row): just gold text on the tracker sub-header
STYLE.TabsBackdropActive = NONE
STYLE.TabsBackdropInactive = NONE
STYLE.TabsContainerBackdropActive = NONE
STYLE.TabsContainerBackdropInactive = NONE
STYLE.TabsBorderColor = NONE
STYLE.TabsSeparatorColor = NONE
STYLE.TabsTextColor = GOLD
STYLE.TabsTextColorOver = WHITE
STYLE.TabBackdropColor = NONE
STYLE.AddButtonInTitle = true       -- "+" (add guide) right after the "Zygor Guide" title
STYLE.HideToolbarExtras = true      -- no share/report/"..." buttons next to the step number
STYLE.TabsTextFontSize = 14         -- guide name styled exactly like the "Quests" header
STYLE.TabsTextInset = 7
STYLE.TabsFirstOffset = 0
STYLE.TrackerActiveTabOnly = true   -- only the guide you follow in the bar, like the quest tracker

------------------- Small bits around the viewer
STYLE.ActionBarBackdropColor = NONE
STYLE.ActionBarBackdropBorderColor = NONE

STYLE.ProgressBarBackdropColor = {0,0,0,0.4}
STYLE.ProgressBarBackdropBorderColor = NONE

STYLE.ScrollBackColor = NONE
STYLE.ScrollBarColor = {GOLD[1],GOLD[2],GOLD[3],0.5}

STYLE.ButtonColor1 = {0,0,0,0.5}
STYLE.ButtonBorderColor1 = {GOLD[1],GOLD[2],GOLD[3],0.6}
STYLE.ButtonHighlightColor1 = HOVER
STYLE.ButtonTextColor1Over = WHITE
STYLE.ButtonTextColor1Out = GOLD

-- Variant used when the viewer's transparency toggle is on. The tracker style is
-- already transparent, so it only enables the opacity slider.
local GLASS = SKIN:AddStyle(STYLE_ID.."-glass","Quest Tracker (Glass)",STYLE_ID)
GLASS.GetDir = StealthDir
GLASS.GUIHidden = true
GLASS.UseOpacity = true

local function IsOurStyle(id)
	return id==STYLE_ID or id==STYLE_ID.."-glass"
end

---------------------------------------------------------------- Font and saved skin

-- Styles may bring their own font (this one uses Blizzard's Friz Quadrata).
local origSetSkin = ZGV.SetSkin
function ZGV:SetSkin(skin,style,...)
	local skindata = self.Skins:GetSkin(skin)
	local styledata = skindata and skindata:GetStyle(style=="glass" and "starlight" or style)
	if styledata and self.db and self.db.profile.opacitytoggle then
		styledata = skindata:GetStyle(styledata.id.."-glass") or styledata
	end
	self.Font = styledata and styledata.Font or self.L["MainFont"]
	self.FontBold = styledata and styledata.FontBold or self.L["MainFontBold"]
	return origSetSkin(self,skin,style,...)
end

-- Zygor loads the saved skin before this addon is loaded. If "blizzard" were saved, Zygor
-- would not find it and stop with an error. So at logout Zygor gets Stealth saved, and this
-- addon remembers the choice per character and switches back when it loads.
local events = CreateFrame("Frame")
events:RegisterEvent("ADDON_LOADED")
events:RegisterEvent("PLAYER_LOGOUT")
events:SetScript("OnEvent",function(self,event,name)
	if event=="ADDON_LOADED" then
		if name~=addonName then return end
		self:UnregisterEvent("ADDON_LOADED")
		ZygorBlizzardUICharDB = ZygorBlizzardUICharDB or {}
		local p = ZGV.db and ZGV.db.profile
		if p and ZygorBlizzardUICharDB.skinstyle==STYLE_ID and not IsOurStyle(p.skinstyle) then
			ZGV:SetSkin("default",STYLE_ID)
		end
	elseif event=="PLAYER_LOGOUT" then
		local p = ZGV.db and ZGV.db.profile
		if not p then return end
		ZygorBlizzardUICharDB = ZygorBlizzardUICharDB or {}
		if IsOurStyle(p.skinstyle) then
			ZygorBlizzardUICharDB.skinstyle = STYLE_ID
			p.skinstyle = "stealth"
		else
			ZygorBlizzardUICharDB.skinstyle = nil
		end
	end
end)

---------------------------------------------------------------- Viewer skin option

-- Zygor's skin list only knows its own styles; give this one a place in it.
local STYLE_ORDER = {starlight=1, stealth=2, [STYLE_ID]=3}
local STYLE_BY_ORDER = {"starlight","stealth",STYLE_ID}

local function FindOption(t,key,depth)
	if type(t)~="table" or depth>8 then return end
	if type(t.args)=="table" then
		local o = t.args[key]
		if type(o)=="table" and o.type=="select" then return o end
		for _,v in pairs(t.args) do
			local r = FindOption(v,key,depth+1)
			if r then return r end
		end
	end
end

local function PatchSkinOption()
	for _,group in pairs(ZGV.optiontables or {}) do
		local opt = FindOption(group,"skinstyle",0)
		if opt then
			opt.values = function()
				local t = {}
				if not ZGV.CurrentSkin then return t end
				local extra = #STYLE_BY_ORDER
				for id,style in pairs(ZGV.CurrentSkin.styles) do
					if not style.GUIHidden then
						if STYLE_ORDER[id] then
							t[STYLE_ORDER[id]] = style.name
						else
							extra = extra+1
							t[extra] = style.name
						end
					end
				end
				return t
			end
			opt.set = function(_,n)  -- called with both numeric and string style ids
				ZGV:SetSkin(ZGV.db.profile.skin,STYLE_BY_ORDER[n] or n)
				if ZGV.ScrollToCurrentStep then ZGV:ScrollToCurrentStep() end
			end
			opt.get = function()
				return STYLE_ORDER[(ZGV.db.profile.skinstyle:gsub("-glass",""))] or 99
			end
			return
		end
	end
end
PatchSkinOption()
HookAfter(ZGV,"Options_DefineOptionTables",PatchSkinOption)

---------------------------------------------------------------- Viewer frame

local function ApplyCollapse(self)
	if self.ZBUICollapsing then return end
	self.ZBUICollapsing = true
	local b = self.Border.TitleBar.ZGVCollapse
	local collapsed = SkinData("CollapseButton") and ZGV.db.profile.tracker_collapsed
	if b then
		b:SetNormalAtlas(collapsed and "UI-QuestTrackerButton-Expand-All" or "UI-QuestTrackerButton-Collapse-All")
		b:SetPushedAtlas(collapsed and "UI-QuestTrackerButton-Expand-All-Pressed" or "UI-QuestTrackerButton-Collapse-All-Pressed")
	end
	local sb = self.Border.TabContainer.ZGVCollapse
	local steps = SkinData("CollapseButton") and ZGV.db.profile.tracker_steps_collapsed
	if sb then
		sb:SetNormalAtlas(steps and "ui-questtrackerbutton-secondary-expand" or "ui-questtrackerbutton-secondary-collapse")
		sb:SetPushedAtlas(steps and "ui-questtrackerbutton-secondary-expand-pressed" or "ui-questtrackerbutton-secondary-collapse-pressed")
	end
	local parts = {self.Controls.Toolbar, self.Controls.Scroll, ZGV.ProgressBar}
	if collapsed or steps then
		-- collapsed = only the title bar, like the Blizzard tracker
		for _,p in ipairs(parts) do if p then p:Hide() end end
		if self.Controls.TabContainer then self.Controls.TabContainer:SetShown(not collapsed) end
		self.ZGVWasCollapsed = true
	elseif self.ZGVWasCollapsed then
		-- expanding: let Zygor decide again what to show
		self.ZGVWasCollapsed = nil
		if self.ShowSpecialState then self:ShowSpecialState() end
		if ZGV.db.profile.progress and ZGV.ProgressBar then ZGV.ProgressBar:Show() end
		ZGV:UpdateFrame(true)
	end
	self.ZBUICollapsing = nil
end

local function AfterApplySkin(frame)
	-- Blizzard objective-tracker header bars instead of the Zygor logo
	local tb = frame.Border.TitleBar
	local tc = frame.Border.TabContainer
	local header, subheader = SkinData("TrackerHeader"), SkinData("TrackerSubHeader")
	if header and not tb.ZGVTrackerBg then
		tb.ZGVTrackerBg = tb:CreateTexture(nil,"BACKGROUND")
		tb.ZGVTrackerText = tb:CreateFontString(nil,"ARTWORK")
		tc.ZGVTrackerBg = tc:CreateTexture(nil,"BACKGROUND")
	end
	if tb.ZGVTrackerBg then
		if header then
			-- like Blizzard: atlas at its own size (299x39), centered on the header; text 7px in, font 14
			CHAIN(tb.ZGVTrackerBg) :SetAtlas(header,true) :ClearAllPoints() :SetPoint("CENTER",tb,"CENTER",0,0) :Show()
			CHAIN(tb.ZGVTrackerText) :SetFont(SkinData("Font") or ZGV.Font,14,"") :SetTextColor(1,0.82,0,1) :SetShadowOffset(1,-1) :SetShadowColor(0,0,0,1)
				:ClearAllPoints() :SetPoint("LEFT",tb,"LEFT",SkinData("HideMenuButton") and 7 or 30,0) :SetText(SkinData("TrackerTitle") or "") :Show()
		else
			tb.ZGVTrackerBg:Hide()
			tb.ZGVTrackerText:Hide()
		end
		if subheader then
			-- like Blizzard's "Quests" header: atlas at its own size (299x30), centered
			CHAIN(tc.ZGVTrackerBg) :SetAtlas(subheader,true) :ClearAllPoints() :SetPoint("CENTER",tc,"CENTER",0,0) :Show()
		else
			tc.ZGVTrackerBg:Hide()
		end
	end
	frame.Controls.Logo:SetAlpha(header and 0 or 1)

	-- no options (burger) icon; settings stay reachable via minimap button / slash command.
	-- Alpha + mouse instead of Hide(), because the viewer re-Show()s this button in several places.
	local hidemenu = SkinData("HideMenuButton")
	frame.Controls.MenuSettingsButton:SetAlpha(hidemenu and 0 or 1)
	frame.Controls.MenuSettingsButton:EnableMouse(not hidemenu)

	-- no share (group), report (flag) or "..." buttons in the step bar
	local tbar = frame.Border.Toolbar
	local hidetools = SkinData("HideToolbarExtras")
	for _,k in ipairs({"GuideShareButton","ReportStep","MenuAdditionalButton"}) do
		local btn = tbar[k]
		if btn then btn:SetAlpha(hidetools and 0 or 1) btn:EnableMouse(not hidetools) end
	end

	-- the close (X) button becomes the tracker's collapse/expand button
	local collapse = SkinData("CollapseButton")
	frame.Controls.CloseButton:SetAlpha(collapse and 0 or 1)
	frame.Controls.CloseButton:EnableMouse(not collapse)
	if collapse and not tb.ZGVCollapse then
		local b = CreateFrame("Button",nil,tb)
		b:SetSize(18,19)
		b:SetPoint("RIGHT",tb,"RIGHT",-1,0)  -- same anchor as the tracker's minimize button
		b:SetFrameLevel(frame.Controls.CloseButton:GetFrameLevel()+1)
		b:SetNormalAtlas("UI-QuestTrackerButton-Collapse-All")
		b:SetPushedAtlas("UI-QuestTrackerButton-Collapse-All-Pressed")
		b:SetHighlightAtlas("UI-QuestTrackerButton-Red-Highlight","ADD")
		b:SetScript("OnClick",function()
			ZGV.db.profile.tracker_collapsed = not ZGV.db.profile.tracker_collapsed
			frame:ApplyCollapse()
		end)
		tb.ZGVCollapse = b
		-- Zygor re-shows its panels in several places; collapse again afterwards
		hooksecurefunc(frame,"ShowSpecialState",function() frame:ApplyCollapse() end)
		hooksecurefunc(ZGV,"UpdateFrame",function() frame:ApplyCollapse() end)
	end
	if tb.ZGVCollapse then tb.ZGVCollapse:SetShown(collapse and true or false) end

	-- the guide-name bar gets its own collapse button, like the "Quests" header (collapses only the steps)
	local tcon = frame.Border.TabContainer
	if collapse and not tcon.ZGVCollapse then
		local b = CreateFrame("Button",nil,tcon)
		local info = C_Texture.GetAtlasInfo("ui-questtrackerbutton-secondary-collapse")
		b:SetSize(info and info.width or 16, info and info.height or 16)
		b:SetPoint("RIGHT",tcon,"RIGHT",-1,0)
		b:SetFrameLevel(tcon:GetFrameLevel()+10)
		b:SetHighlightAtlas("UI-QuestTrackerButton-Red-Highlight","ADD")
		b:SetScript("OnClick",function()
			ZGV.db.profile.tracker_steps_collapsed = not ZGV.db.profile.tracker_steps_collapsed
			frame:ApplyCollapse()
		end)
		tcon.ZGVCollapse = b
	end
	if tcon.ZGVCollapse then tcon.ZGVCollapse:SetShown(collapse and true or false) end

	-- no step bar; small Blizzard arrows right after the guide name (placed by Tabs:ApplyTrackerTabStyle)
	local arrows = SkinData("ArrowsInTabBar")
	tbar:SetAlpha(arrows and 0 or 1)
	tbar:EnableMouse(not arrows)
	for _,k in ipairs({"PrevButton","NextButton","NextButtonSpecial","StepNum"}) do
		if tbar[k] then tbar[k]:EnableMouse(not arrows) end
	end
	if arrows and not tcon.ZGVPrev then
		local function mk(atlas,orig)
			local b = CreateFrame("Button",nil,tcon)
			b:SetSize(11,14)
			b:SetHitRectInsets(-2,-2,-6,-6)  -- small icon, easier to click
			b:SetFrameLevel(tcon:GetFrameLevel()+10)
			local info = C_Texture.GetAtlasInfo(atlas)
			local s = SkinData("ArrowScale") or 1
			local w,hh = (info and info.width or 8)*s, (info and info.height or 12)*s
			local t = b:CreateTexture(nil,"ARTWORK") t:SetAtlas(atlas,false) t:SetSize(w,hh) t:SetPoint("CENTER")
			local h = b:CreateTexture(nil,"HIGHLIGHT") h:SetAtlas(atlas,false) h:SetSize(w,hh) h:SetPoint("CENTER") h:SetBlendMode("ADD")
			b:RegisterForClicks("LeftButtonUp","RightButtonUp")
			b:SetScript("OnClick",function(self,button) local o=tbar[orig] o:GetScript("OnClick")(o,button) end)
			b:SetScript("OnEnter",function(self) local o=tbar[orig] local f=o:GetScript("OnEnter") if f then f(self) end end)
			b:SetScript("OnLeave",function() GameTooltip:Hide() end)
			return b
		end
		tcon.ZGVPrev = mk("common-dropdown-icon-back","PrevButton")
		tcon.ZGVNext = mk("common-dropdown-icon-next","NextButton")
		tcon.ZGVNext:SetPoint("LEFT",tcon.ZGVPrev,"RIGHT",0,0)
	end
	if tcon.ZGVPrev then tcon.ZGVPrev:SetShown(arrows and true or false) tcon.ZGVNext:SetShown(arrows and true or false) end
	if ZGV.Tabs and ZGV.Tabs.ApplyTrackerTabStyle and ZGV.Tabs.AddButton then ZGV.Tabs:ApplyTrackerTabStyle() end

	-- no progress bar (Zygor shows it from several places, so hide it whenever it shows)
	if ZGV.ProgressBar and not ZGV.ProgressBar.ZGVHideHooked then
		ZGV.ProgressBar:HookScript("OnShow",function(self) if SkinData("HideProgressBar") then self:Hide() end end)
		ZGV.ProgressBar.ZGVHideHooked = true
	end
	if ZGV.ProgressBar and SkinData("HideProgressBar") then ZGV.ProgressBar:Hide() end

	frame:ApplyCollapse()
end

local function AfterAlignFrame(frame)
	-- header bar as high as the tracker's, and a gap between it and the guide-name bar
	-- (30 is the bar's height in Zygor's own skins, so switching back restores it)
	frame.Border.TitleBar:SetHeight(SkinData("TitleBarHeight") or 30)
	local gap = SkinData("TabsGap")
	if gap then
		local upsideup = not ZGV.db.profile.resizeup
		local UP = upsideup and 1 or -1
		local margin = SkinData("ViewerMargin")
		CHAIN(frame.Border.TabContainer)
		:ClearAllPoints()
		:SetPoint(upsideup and "TOPLEFT" or "BOTTOMLEFT",frame.Border.TitleBar,upsideup and "BOTTOMLEFT" or "TOPLEFT",margin,-UP*gap)
		:SetPoint(upsideup and "TOPRIGHT" or "BOTTOMRIGHT",frame.Border.TitleBar,upsideup and "BOTTOMRIGHT" or "TOPRIGHT",-margin,-UP*gap)
	end
end

local function PatchFrame(frame)
	if not frame or frame.ZBUIPatched then return end
	frame.ZBUIPatched = true
	frame.ApplyCollapse = ApplyCollapse
	HookAfter(frame,"ApplySkin",AfterApplySkin)
	HookAfter(frame,"AlignFrame",AfterAlignFrame)
end

---------------------------------------------------------------- Step lines

-- Lines look like the Blizzard objective tracker: goals = quest titles (gold),
-- tips/info = objectives, plain text without inline colors, highlight on hover.
local M = ZGV_DefaultSkin_StepLine_Mixin
local LINE_METHODS = {}

if M then
	local TRACKER_FALLBACK = {Header={0.75,0.61,0},HeaderHighlight={1,0.82,0},Normal={0.8,0.8,0.8},NormalHighlight={1,1,1},Complete={0.6,0.6,0.6},CompleteHighlight={1,1,1}}
	local function TrackerColor(k)
		local own = SkinData("TrackerColor"..k)  -- the style may override, e.g. a brighter title gold
		if own then return unpack(own) end
		local c = OBJECTIVE_TRACKER_COLOR and OBJECTIVE_TRACKER_COLOR[k]
		if c then return c.r,c.g,c.b end
		return unpack(TRACKER_FALLBACK[k] or TRACKER_FALLBACK.Normal)
	end

	-- colour of a tracker-style line: its kind's own colour if the style gives one (lighter on hover), else the tracker colour
	function LINE_METHODS:TrackerLineColor(highlight)
		local c = self.trackerActionColor
		if c then
			if highlight then return c[1]+(1-c[1])*0.4, c[2]+(1-c[2])*0.4, c[3]+(1-c[3])*0.4 end
			return c[1],c[2],c[3]
		end
		return TrackerColor(self.trackerColorKey..(highlight and "Highlight" or ""))
	end

	function LINE_METHODS:ApplyTrackerLook(kind)
		if not SkinData("TrackerLines") then self.trackerColorKey=nil return end
		local key = "Normal"
		if kind=="title" then
			local status = self.goal and self.goal:GetStatus()
			key = (status=="complete") and "Complete" or "Header"
		end

		local txt = self.label:GetText() or ""
		-- Zygor colours names inline (quests pink, NPCs green). The style can give all of them
		-- one colour instead (TrackerColorName, e.g. light gold names on gold text); without it,
		-- or on finished lines, all inline colours go.
		local name = SkinData("TrackerColorName")
		if name and key=="Header" then   -- only step lines; explanation lines keep their own colour
			local hex = ("|cff%02x%02x%02x"):format(name[1]*255,name[2]*255,name[3]*255)
			txt = txt:gsub("|c%x%x%x%x%x%x%x%x(.-)|r", function(s) return "\001"..s.."\002" end)
			txt = txt:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
			txt = txt:gsub("\001",hex):gsub("\002","|r")
		else
			txt = txt:gsub("|c%x%x%x%x%x%x%x%x",""):gsub("|r","")
		end
		local plain = txt:gsub("^%s+","")

		-- one colour per kind of step for the whole line (TrackerActionColors in the style,
		-- e.g. turn in green, kill red); kinds not listed keep the gold title colour
		local actions = (key=="Header") and SkinData("TrackerActionColors")
		local act = actions and self.goal and self.goal.action
		self.trackerActionColor = act and actions[act] or nil
		self.label:SetFont(ZGV.Font,SkinData("TrackerFontSize") or 12)
		self.label:SetSpacing(SkinData("TrackerLineSpacing") or 2)
		self:SetText(plain)
		self.trackerColorKey = key
		self.label:SetTextColor(self:TrackerLineColor(false))

		-- objectives sit a bit further in than the title, like in the tracker
		local indent = (kind=="objective") and (SkinData("TrackerObjectiveIndent") or 0) or 0
		self.trackerIndent = indent
		self.label:ClearAllPoints()
		if SkinData("HideStepIcons") then
			-- no icons: no room reserved for them, text lines up with the header text
			self.label:SetPoint("TOPLEFT",self.content,"TOPLEFT",(SkinData("TrackerTextInset") or 0)+indent,0)
		else
			self.label:SetPoint("TOPLEFT",self.icon,"TOPRIGHT",SkinData("StepLineIconMarginRight")+indent,0)
		end
		self.label:SetPoint("TOPRIGHT",self.content,"TOPRIGHT",-(SkinData("TrackerTextRightInset") or 0),0)

		if not self.trackerHooked then
			self.trackerHooked = true
			self.clicker:HookScript("OnEnter",function() if self.trackerColorKey and SkinData("TrackerLines") then self.label:SetTextColor(self:TrackerLineColor(true)) end end)
			self.clicker:HookScript("OnLeave",function() if self.trackerColorKey and SkinData("TrackerLines") then self.label:SetTextColor(self:TrackerLineColor(false)) end end)
		end
	end

	-- drop shadow like the Blizzard tracker text
	local origApplySkin = M.ApplySkin
	function LINE_METHODS:ApplySkin(...)
		local r = {origApplySkin(self,...)}
		if SkinData("TextShadow") then
			self.label:SetShadowOffset(1,-1)
			self.label:SetShadowColor(0,0,0,1)
		else
			self.label:SetShadowOffset(0,0)
		end
		return unpack(r)
	end

	local origSetIcon = M.SetIcon
	function LINE_METHODS:SetIcon(n,desaturated,...)
		if n==false or SkinData("HideStepIcons") then self.icon:Hide() return end
		origSetIcon(self,n,desaturated,...)
		if SkinData("TrackerLines") then
			-- gold icons like the tracker's quest icons; grey when greyed out
			self.icon:SetDesaturated(true)
			if desaturated then self.icon:SetVertexColor(TrackerColor("Complete")) else self.icon:SetVertexColor(1,0.82,0,1) end
		else
			self.icon:SetVertexColor(1,1,1,1)
		end
	end

	local origSetIconTexture = M.SetIconTexture
	function LINE_METHODS:SetIconTexture(tex,...)
		if SkinData("HideStepIcons") then self.icon:Hide() return end
		origSetIconTexture(self,tex,...)
		self.icon:SetDesaturated(false)
		self.icon:SetVertexColor(1,1,1,1)
	end

	-- no colored bars behind goals
	local origShowGoalBackground = M.ShowGoalBackground
	function LINE_METHODS:ShowGoalBackground(...)
		if SkinData("NoGoalBackgrounds") and self.goal then
			local status = self.goal:GetStatus()
			self:HideBack()
			self:SetAlpha(status=="impossible" and 0.4 or 1.0)
			return
		end
		return origShowGoalBackground(self,...)
	end

	local function LookAfter(key,kind)
		local orig = M[key]
		if not orig then return end
		LINE_METHODS[key] = function(self,goal,...)
			local r = {orig(self,goal,...)}
			local k = kind
			if k==nil then k = (goal and goal.action=="info") and "objective" or "title" end
			self:ApplyTrackerLook(k)
			return unpack(r)
		end
	end
	LookAfter("ShowAsGrind","title")
	LookAfter("ShowAsGoal",nil)
	LookAfter("ShowAsLoadguide","title")
	LookAfter("ShowAsGoalTip","objective")
	LookAfter("ShowAsSecText","objective")

	-- text width: without icons the text uses the room the icon would take
	local origAdjustHeight = M.AdjustHeight
	function LINE_METHODS:AdjustHeight(...)
		local style = ZGV.CurrentSkinStyle
		if not (style and SkinData("TrackerLines") and SkinData("HideStepIcons")) then
			return origAdjustHeight(self,...)
		end
		-- Zygor takes off icon width + StepLineIconMarginRight; make that equal to the text's insets
		local saved = rawget(style,"StepLineIconMarginRight")
		rawset(style,"StepLineIconMarginRight",(SkinData("TrackerTextInset") or 0) + (self.trackerIndent or 0) + (SkinData("TrackerTextRightInset") or 0) - self.icon:GetWidth())
		local ok,a,b,c = pcall(origAdjustHeight,self,...)
		rawset(style,"StepLineIconMarginRight",saved)
		if not ok then error(a,0) end
		return a,b,c
	end

	for k,f in pairs(LINE_METHODS) do M[k] = f end
end

-- Lines made before this addon loaded got Zygor's functions copied in; give them ours.
local function PatchExistingLines(frame)
	if not (frame and frame.stepFramePools) then return end
	local function patchStep(step)
		if type(step)=="table" and step.lines then
			for _,line in ipairs(step.lines) do
				for k,f in pairs(LINE_METHODS) do line[k] = f end
			end
		end
	end
	for _,pool in pairs(frame.stepFramePools) do
		if type(pool)=="table" then
			for a,b in pairs(pool.activeObjects or {}) do patchStep(type(a)=="table" and a or b) end
			for a,b in pairs(pool.inactiveObjects or {}) do patchStep(type(b)=="table" and b or a) end
		end
	end
end

---------------------------------------------------------------- Guide tabs

local Tabs = ZGV.Tabs
if Tabs then
	-- guide name looks exactly like the tracker's "Quests" module header
	function Tabs:ApplyTrackerTabStyle()
		local size = SkinData("TabsTextFontSize")
		if not size or not Tabs.Pool then return end
		local inset = SkinData("TabsTextInset") or 7
		-- tabs are TabsHeight high and bottom-aligned in the container (TabsHeight+3): center on the container
		local offy = 1.5
		local tcon = ZGV.Frame and ZGV.Frame.Border.TabContainer
		-- like the quest tracker: only the guide you follow, other guides stay reachable from the guide menu.
		-- It gets the whole row, minus room for the step arrows and the collapse button.
		local active = Tabs.ActiveTab
		if SkinData("TrackerActiveTabOnly") and tcon and active and active.guide then
			for _,tab in pairs(Tabs.Pool) do
				if tab.guide and tab~=active then tab.Button:Hide() tab.Hidden = true end
			end
			local first = SkinData("TabsFirstOffset") or 0
			active.Hidden = false
			active.Button:SetParent(tcon)
			active.Button:ClearAllPoints()
			active.Button:SetPoint("BOTTOMLEFT",tcon,"BOTTOMLEFT",first,ZGV.db.profile.resizeup and 5 or 0)
			active.Button:SetWidth(max(60,tcon:GetWidth()-first-48))
			active.Button:Show()
			if Tabs.MoreButton then Tabs.MoreButton:Hide() end
		end
		-- step arrows right behind the (first visible) guide name
		local placed
		if tcon and tcon.ZGVPrev then
			for _,tab in pairs(Tabs.Pool) do
				if not placed and tab.guide and not tab.Hidden and tab.Text and tab.Button:IsShown() then
					local w = min(tab.Text:GetStringWidth(), tab.Button:GetWidth()-inset)
					tcon.ZGVPrev:ClearAllPoints()
					tcon.ZGVPrev:SetPoint("LEFT",tab.Button,"LEFT",inset+w+6,offy)
					placed = true
				end
			end
		end
		for _,tab in pairs(Tabs.Pool) do
			if tab.Close then tab.Close:SetAlpha(0) tab.Close:EnableMouse(false) end
			if tab.Text then
				if tab.Icon then tab.Icon:Hide() end
				tab.Text:SetFont(ZGV.Font,size,"")
				tab.Text:SetShadowOffset(1,-1)
				tab.Text:SetShadowColor(0,0,0,1)
				tab.Text:SetTextColor(unpack(SkinData("TabsTextColor")))
				tab.Text:SetJustifyH("LEFT")
				tab.Text:ClearAllPoints()
				tab.Text:SetPoint("LEFT",inset,offy)
				tab.Text:SetPoint("RIGHT",0,offy)
			end
		end
	end

	-- the "+" (add guide) button sits right after the "Zygor Guide" title
	function Tabs:PlaceAddButton()
		local tb = ZGV.Frame and ZGV.Frame.Border.TitleBar
		local title = tb and tb.ZGVTrackerText
		local b = Tabs.AddButton
		if not (b and SkinData("AddButtonInTitle") and title and title:IsShown()) then return false end
		b:SetParent(tb)
		b:SetFrameLevel(tb:GetFrameLevel()+10)
		b:ClearAllPoints()
		b:SetPoint("LEFT",title,"LEFT",title:GetStringWidth()+4,0)
		-- Blizzard's own bright gold "+" from the tracker, same color as the "-" buttons
		-- (own layer: Zygor re-assigns the button's normal/pushed textures later on)
		local atlas = "ui-questtrackerbutton-secondary-expand"
		if not b.ZGVTrackerPlus then
			local t = b:CreateTexture(nil,"OVERLAY")
			t:SetAtlas(atlas,true)
			t:SetPoint("CENTER")
			b.ZGVTrackerPlus = t
			b:HookScript("OnMouseDown",function() t:SetAtlas(atlas.."-pressed",true) end)
			b:HookScript("OnMouseUp",function() t:SetAtlas(atlas,true) end)
		end
		b.ZGVTrackerPlus:Show()
		for _,tex in ipairs({b:GetNormalTexture(),b:GetPushedTexture()}) do if tex then tex:SetAlpha(0) end end
		b:Show()
		return true
	end

	-- tint the (orange) add/more buttons
	function Tabs:ApplyButtonTint()
		if not (Tabs.AddButton and Tabs.MoreButton) then return end
		local tint = SkinData("TitleLogoTint")
		if Tabs.AddButton.ZGVTrackerPlus and not SkinData("AddButtonInTitle") then
			Tabs.AddButton.ZGVTrackerPlus:Hide()
		end
		Tabs.AddButton:SetAlpha(1)
		Tabs.AddButton:EnableMouse(true)
		local placed = Tabs:PlaceAddButton()
		for _,btn in ipairs(placed and {Tabs.MoreButton} or {Tabs.AddButton,Tabs.MoreButton}) do
			for _,tex in ipairs({btn:GetNormalTexture(),btn:GetPushedTexture()}) do
				if tex then
					tex:SetDesaturated(tint and true or false)
					if tint then tex:SetVertexColor(unpack(tint)) else tex:SetVertexColor(1,1,1,1) end
				end
			end
		end
	end

	-- Tabs.ApplySkin is also called as a SKIN_UPDATED message handler, so these must not rely on self.
	HookAfter(Tabs,"ApplySkin",function() Tabs:ApplyButtonTint() end)
	HookAfter(Tabs,"ReanchorTabs",function()
		Tabs:PlaceAddButton()
		Tabs:ApplyTrackerTabStyle()
	end)
end

---------------------------------------------------------------- Install

PatchFrame(ZGV.Frame)
PatchExistingLines(ZGV.Frame)
-- Zygor makes the viewer frame once; should it be made after this file loads, patch it then.
HookAfter(SKIN,"CreateFrame",function(skin)
	PatchFrame(skin.frame)
end)
