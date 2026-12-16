local ZGV = ZygorGuidesViewer
if not ZGV then return end

-- Blizzard-style UI for Zygor's "Quest Tracker (Blizzard)" skin.
-- Everything here only kicks in when the current skin style has the matching
-- SkinData flag. Config.lua puts those flags (and the skin values that go with them)
-- on the "blizzard" style for each feature that is switched on, so other skins are untouched:
--   OptionsInBlizzardSettings : Zygor's options open in Blizzard's own Settings window (Esc > Options > AddOns)
--   BlizzardSettingsWidgets   : option widgets drawn like Blizzard's own settings (minimal checkboxes, sliders, scrollbar)
-- Atlases are used at (or below) their native size, so nothing gets blurry or pixelated.

local BUI = {}
ZGV.BlizzardUI = BUI

local function On(flag)
	local ok,val = pcall(function() return ZGV.CurrentSkinStyle and ZGV.UI.SkinData(flag) end)
	return ok and val
end
BUI.On = On

-- In gamepad UI mode Blizzard runs every gamepad button press through its own Lua
-- (RunBinding, DescendStop, SetPreferredGamepadInteractTarget, ...). Blizzard systems
-- that this add-on fills with its own content (HelpTip balloons, the shared Menu
-- manager) are part of that path, and once they carry our taint every button press
-- is forbidden. So in gamepad mode those features step aside and Zygor's own
-- (separate) frames are used instead.
local function GamepadUI()
	return InputUtil and InputUtil.IsGamepadUIEnabled and InputUtil.IsGamepadUIEnabled() and true or false
end
BUI.GamepadUI = GamepadUI

local BLANK = ZGV.SKINSDIR.."blank"
local INVISIBLE_BACKDROP = {bgFile=BLANK,edgeFile=BLANK,tile=true,edgeSize=1,tileSize=16,insets={left=0,right=0,top=0,bottom=0}}

-------------------------------------------------------------------------------------------------------------------
-- Options in Blizzard's Settings window
-------------------------------------------------------------------------------------------------------------------

local DEFAULT_OPTIONS = "ZygorGuidesViewer-Display"

local function FindOptionPanel(v)
	if not ZGV.optionpanels or not ZGV.optiontables_ordered then return end
	v = v or DEFAULT_OPTIONS
	for _,o in ipairs(ZGV.optiontables_ordered) do
		if o.blizname==v or o.name==v then
			local panel = ZGV.optionpanels[o.name=='main' and '' or o.name]
			if panel then return panel end
		end
	end
end

function BUI:OpenSettings(v)
	if not (Settings and Settings.OpenToCategory) or GamepadUI() then return false end
	local panel = FindOptionPanel(v) or FindOptionPanel(DEFAULT_OPTIONS)
	if not panel or not panel.name then return false end
	if ZGV.GuideMenu and ZGV.GuideMenu.MainFrame and ZGV.GuideMenu.MainFrame:IsShown() then ZGV.GuideMenu:Hide() end
	Settings.OpenToCategory(panel.name)
	return true
end

local orig_OpenOptions = ZGV.OpenOptions
function ZGV:OpenOptions(v,...)
	if On("OptionsInBlizzardSettings") and BUI:OpenSettings(v) then return end
	return orig_OpenOptions(self,v,...)
end

if ZGV.GuideMenu and ZGV.GuideMenu.Open then
	local orig_GuideMenuOpen = ZGV.GuideMenu.Open
	ZGV.GuideMenu.Open = function(self,path,iscurrent,...)
		if path=="Options" and On("OptionsInBlizzardSettings") and BUI:OpenSettings((...)) then return end
		return orig_GuideMenuOpen(self,path,iscurrent,...)
	end
end

-------------------------------------------------------------------------------------------------------------------
-- AceGUI widgets in Blizzard settings style
-------------------------------------------------------------------------------------------------------------------

local function SetAtlasSafe(tex,atlas,usesize)
	if tex and C_Texture.GetAtlasInfo(atlas) then tex:SetAtlas(atlas,usesize) return true end
end

-- Checkbox: Blizzard's "minimal" checkbox and checkmark (native 30x29, drawn a bit smaller).
local CHECK_W,CHECK_H = 24,23

local function Check_Style(self)
	if not On("BlizzardSettingsWidgets") then return end
	local checkbg,check,highlight = self.checkbg,self.check,self.highlight
	if self.plusminus then return end
	if self.zgvRadio then
		-- radio buttons keep Blizzard's classic radio texture, just without the dark disc
		return
	end
	SetAtlasSafe(checkbg,"checkbox-minimal")
	checkbg:SetSize(CHECK_W,CHECK_H)
	SetAtlasSafe(check,self.disabled and "checkmark-minimal-disabled" or "checkmark-minimal")
	check:SetBlendMode("BLEND")
	SetAtlasSafe(highlight,"checkbox-minimal")
	highlight:SetBlendMode("ADD")
	highlight:SetAlpha(0.25)
	self.zgvBlizzStyled = true
end

local function Check_SetType(self,type)
	self.zgvRadio = (type=="radio")
	Check_Style(self)
end

local function Check_SetValue(self)
	if not self.zgvBlizzStyled or not On("BlizzardSettingsWidgets") then return end
	-- Blizzard draws the box behind the checkmark, Zygor hides it when checked
	self.checkbg:Show()
end

local function Check_SetDisabled(self,disabled)
	if not self.zgvBlizzStyled or not On("BlizzardSettingsWidgets") then return end
	SetAtlasSafe(self.check,disabled and "checkmark-minimal-disabled" or "checkmark-minimal")
	self.checkbg:SetAlpha(disabled and 0.5 or 1)
	if not disabled then self.text:SetTextColor(1,1,1) end
end

-- Sliders: Blizzard's minimal slider bar and button.
local function Slider_Style(self)
	if not On("BlizzardSettingsWidgets") then return end
	local slider = self.slider
	if not slider then return end
	if slider.SetBackdrop then slider:SetBackdrop(INVISIBLE_BACKDROP) end

	if not slider.zgvBar then
		local L = slider:CreateTexture(nil,"BACKGROUND")
		local R = slider:CreateTexture(nil,"BACKGROUND")
		local M = slider:CreateTexture(nil,"BACKGROUND")
		SetAtlasSafe(L,"Minimal_SliderBar_Left",true)
		SetAtlasSafe(R,"Minimal_SliderBar_Right",true)
		local _ = SetAtlasSafe(M,"_Minimal_SliderBar_Middle") or SetAtlasSafe(M,"Minimal_SliderBar_Middle")
		L:SetPoint("LEFT",slider,"LEFT",0,0)
		R:SetPoint("RIGHT",slider,"RIGHT",0,0)
		M:SetPoint("TOPLEFT",L,"TOPRIGHT")
		M:SetPoint("BOTTOMRIGHT",R,"BOTTOMLEFT")
		slider.zgvBar = {L,M,R}

		local thumb = slider:CreateTexture(nil,"ARTWORK")
		SetAtlasSafe(thumb,"Minimal_SliderBar_Button",true)
		slider.zgvThumb = thumb
	end
	for _,t in ipairs(slider.zgvBar) do t:Show() end
	slider:SetThumbTexture(slider.zgvThumb)
end

-- Headings: Blizzard settings section header (left aligned, no tooltip-border lines).
local function Heading_SetText(self,text)
	if not On("BlizzardSettingsWidgets") then return end
	local label,left,right = self.label,self.left,self.right
	if not self.zgvDivider then
		self.zgvDivider = self.frame:CreateTexture(nil,"BACKGROUND")
		SetAtlasSafe(self.zgvDivider,"Options_HorizontalDivider")
		self.zgvDivider:SetHeight(1)
	end
	left:Hide() right:Hide()
	label:ClearAllPoints()
	label:SetPoint("LEFT",self.frame,"LEFT",0,0)
	label:SetPoint("RIGHT",self.frame,"RIGHT",0,0)
	label:SetJustifyH("LEFT")
	label:SetFontObject(GameFontHighlightLarge)
	local d = self.zgvDivider
	d:ClearAllPoints()
	if text and text~="" then
		d:Hide()
	else
		d:SetPoint("LEFT",self.frame,"LEFT",0,0)
		d:SetPoint("RIGHT",self.frame,"RIGHT",-10,0)
		d:Show()
	end
end

-- Page title in the Settings window: big white title with Blizzard's divider under it.
local function BlizOptions_SetTitle(self,title)
	if not On("BlizzardSettingsWidgets") then return end
	local label,content = self.label,self.content
	label:SetFontObject(GameFontHighlightHuge)
	label:SetTextColor(1,1,1)
	label:ClearAllPoints()
	label:SetPoint("TOPLEFT",self.frame,"TOPLEFT",7,-22)
	label:SetPoint("RIGHT",self.frame,"RIGHT",-10,0)
	label:SetJustifyH("LEFT")
	if not self.zgvDivider then
		self.zgvDivider = self.frame:CreateTexture(nil,"ARTWORK")
		SetAtlasSafe(self.zgvDivider,"Options_HorizontalDivider",true)
		self.zgvDivider:SetPoint("TOP",self.frame,"TOP",0,-50)
	end
	local hastitle = title and title~=""
	self.zgvDivider:SetShown(hastitle)
	content:ClearAllPoints()
	content:SetPoint("TOPLEFT",self.frame,"TOPLEFT",10,hastitle and -60 or -10)
	content:SetPoint("BOTTOMRIGHT",self.frame,"BOTTOMRIGHT",-10,10)
end

-- Scrollbar of the options page: Blizzard's minimal scrollbar (thin track, thin thumb, small arrows).
local function ScrollFrame_Style(self)
	if not On("BlizzardSettingsWidgets") then return end
	local bar = self.scrollbar
	if not bar or bar.zgvBlizzStyled then return end
	bar.zgvBlizzStyled = true

	for _,r in ipairs({bar:GetRegions()}) do
		if r:GetObjectType()=="Texture" and r~=bar:GetThumbTexture() then r:SetAlpha(0) end -- dark background
	end

	local name = bar:GetName()
	local up = bar.ScrollUpButton or (name and _G[name.."ScrollUpButton"])
	local down = bar.ScrollDownButton or (name and _G[name.."ScrollDownButton"])
	local function arrow(btn,atlas)
		if not btn then return end
		btn:SetSize(17,11)
		for _,get in ipairs({"GetNormalTexture","GetPushedTexture","GetDisabledTexture","GetHighlightTexture"}) do
			local t = btn[get] and btn[get](btn)
			if t then
				t:SetTexCoord(0,1,0,1)
				SetAtlasSafe(t,atlas)
				t:ClearAllPoints() t:SetAllPoints(btn)
			end
		end
		local pt = btn:GetPushedTexture() if pt then pt:SetVertexColor(0.8,0.8,0.8) end
		local dt = btn:GetDisabledTexture() if dt then dt:SetDesaturated(true) dt:SetAlpha(0.5) end
		local ht = btn:GetHighlightTexture() if ht then ht:SetBlendMode("ADD") ht:SetAlpha(0.3) end
	end
	arrow(up,"minimal-scrollbar-arrow-top")
	arrow(down,"minimal-scrollbar-arrow-bottom")

	-- track
	local top = bar:CreateTexture(nil,"BACKGROUND")
	SetAtlasSafe(top,"minimal-scrollbar-track-top",true)
	top:SetPoint("TOP",bar,"TOP",0,0)
	local bottom = bar:CreateTexture(nil,"BACKGROUND")
	SetAtlasSafe(bottom,"minimal-scrollbar-track-bottom",true)
	bottom:SetPoint("BOTTOM",bar,"BOTTOM",0,0)
	local mid = bar:CreateTexture(nil,"BACKGROUND")
	local _ = SetAtlasSafe(mid,"!minimal-scrollbar-track-middle") or SetAtlasSafe(mid,"minimal-scrollbar-track-middle")
	mid:SetPoint("TOPLEFT",top,"BOTTOMLEFT")
	mid:SetPoint("BOTTOMRIGHT",bottom,"TOPRIGHT")

	-- thumb: middle piece is the slider thumb, caps hang above and below it
	local thumb = bar:GetThumbTexture()
	if thumb then
		SetAtlasSafe(thumb,"minimal-scrollbar-thumb-middle")
		thumb:SetSize(8,32)
		local ttop = bar:CreateTexture(nil,"ARTWORK")
		SetAtlasSafe(ttop,"minimal-scrollbar-thumb-top",true)
		ttop:SetPoint("BOTTOM",thumb,"TOP")
		local tbot = bar:CreateTexture(nil,"ARTWORK")
		SetAtlasSafe(tbot,"minimal-scrollbar-thumb-bottom",true)
		tbot:SetPoint("TOP",thumb,"BOTTOM")
	end
end

local WidgetStylers = {
	["CheckBox-Z"] = function(w)
		hooksecurefunc(w,"SetType",Check_SetType)
		hooksecurefunc(w,"SetValue",Check_SetValue)
		hooksecurefunc(w,"SetDisabled",Check_SetDisabled)
		Check_Style(w) Check_SetValue(w) Check_SetDisabled(w,w.disabled)
	end,
	["SliderLabeled-Z"] = function(w)
		hooksecurefunc(w,"ApplySkin",Slider_Style)
		Slider_Style(w)
	end,
	["Slider-Z"] = function(w)
		hooksecurefunc(w,"SetDisabled",Slider_Style)
		Slider_Style(w)
	end,
	["Heading-Z"] = function(w)
		hooksecurefunc(w,"SetText",Heading_SetText)
		Heading_SetText(w,w.label:GetText())
	end,
	["BlizOptionsGroup-Z"] = function(w)
		hooksecurefunc(w,"SetTitle",BlizOptions_SetTitle)
		-- Zygor's option tables pass their own title font; keep Blizzard's big settings title
		hooksecurefunc(w,"SetTitleFontObject",function(self)
			if not On("BlizzardSettingsWidgets") then return end
			self.label:SetFont(GameFontHighlightHuge:GetFont())
			self.label:SetTextColor(1,1,1)
		end)
		BlizOptions_SetTitle(w,w.label:GetText())
	end,
	["ScrollFrame-Z"] = function(w)
		ScrollFrame_Style(w)
	end,
}

local AceGUI = LibStub("AceGUI-3.0-Z",true)
if AceGUI then
	local orig_Create = AceGUI.Create
	AceGUI.Create = function(self,widgetType,...)
		local w = orig_Create(self,widgetType,...)
		if w and On("BlizzardSettingsWidgets") then
			local styler = WidgetStylers[widgetType]
			if styler and not w.zgvBlizzHooked then
				w.zgvBlizzHooked = true
				local ok,err = pcall(styler,w)
				if not ok and ZGV.DEV then print("BlizzardUI:",widgetType,err) end
			end
		end
		return w
	end
end

-- Panels registered in Blizzard's Settings window are created at startup, possibly before the skin
-- is known. Style them (again) whenever the skin is applied.
function BUI:StyleSettingsPanels()
	if not On("BlizzardSettingsWidgets") then return end
	local ACD = LibStub("AceConfigDialog-3.0-Z",true)
	if not ACD or not ACD.BlizOptions then return end
	for _,groups in pairs(ACD.BlizOptions) do
		for _,group in pairs(groups) do
			if not group.zgvBlizzHooked then
				group.zgvBlizzHooked = true
				pcall(WidgetStylers["BlizOptionsGroup-Z"],group)
			end
		end
	end
end

local ev = CreateFrame("Frame")
ev:RegisterEvent("PLAYER_ENTERING_WORLD")
ev:SetScript("OnEvent",function(self)
	self:UnregisterAllEvents()
	BUI:StyleSettingsPanels()
	if ZGV.AddMessageHandler then ZGV:AddMessageHandler("SKIN_UPDATED",function() BUI:StyleSettingsPanels() end) end
end)

-------------------------------------------------------------------------------------------------------------------
-- Fonts: Zygor's OpenSans -> Blizzard's Friz Quadrata with the usual 1,-1 shadow   (flag: BlizzardFonts)
-------------------------------------------------------------------------------------------------------------------

local FRIZ = "Fonts\\FRIZQT__.TTF"
local FONT_SCALE = 0.9   -- Friz runs wider than OpenSans; keeps Zygor's fixed-width labels from overflowing

local function IsZygorFont(path)
	return path and path:lower():find("opensans") ~= nil
end

function BUI:SwapFont(obj)
	local f,s,fl = obj:GetFont()
	if not IsZygorFont(f) then return end
	obj:SetFont(FRIZ, math.max(8, math.floor((s or 12)*FONT_SCALE+0.5)), fl or "")
	if obj.SetShadowOffset then obj:SetShadowOffset(1,-1) obj:SetShadowColor(0,0,0,1) end
end

function BUI:SwapFonts(frame,depth)
	if not frame or not On("BlizzardFonts") then return end
	depth = depth or 0
	if depth > 15 then return end
	local otype = frame.GetObjectType and frame:GetObjectType()
	if otype=="EditBox" or otype=="SimpleHTML" then pcall(BUI.SwapFont,BUI,frame) end
	if frame.GetRegions then
		for _,r in ipairs({frame:GetRegions()}) do
			if r:GetObjectType()=="FontString" then BUI:SwapFont(r) end
		end
	end
	if frame.GetChildren then
		for _,c in ipairs({frame:GetChildren()}) do BUI:SwapFonts(c,depth+1) end
	end
end

-------------------------------------------------------------------------------------------------------------------
-- Guide menu in a Blizzard window   (flags: BlizzardWindow, HideZygorBranding)
-------------------------------------------------------------------------------------------------------------------

local GOLD = {1,0.82,0,1}
local GREY = {0.8,0.8,0.8,1}

local function MakeChrome(MF,GM)
	local C = CreateFrame("Frame", nil, MF, "ButtonFrameTemplate")
	C:SetPoint("TOPLEFT",MF,"TOPLEFT",-6,24)
	C:SetPoint("BOTTOMRIGHT",MF,"BOTTOMRIGHT",6,-6)
	-- window behind the inset, inset behind Zygor's columns (columns are MF level + 1)
	C:SetFrameLevel(math.max(MF:GetFrameLevel()-1,0))
	pcall(ButtonFrameTemplate_HidePortrait,C)
	pcall(ButtonFrameTemplate_HideButtonBar,C)
	if C.SetTitle then C:SetTitle(ZGV.L and ZGV.L["name_plain"] or "Zygor Guides")
	elseif C.TitleText then C.TitleText:SetText("Zygor Guides") end
	if C.CloseButton then
		C.CloseButton:SetScript("OnClick",function() GM:Hide() end)
		C.CloseButton:SetFrameLevel(MF:GetFrameLevel()+10)
	end
	-- the title bar sits outside Zygor's frame: let it drag the menu like the rest of the window
	C:EnableMouse(true)
	C:RegisterForDrag("LeftButton")
	C:SetScript("OnDragStart",function() local f=MF:GetScript("OnDragStart") if f then f(MF) end end)
	C:SetScript("OnDragStop",function() local f=MF:GetScript("OnDragStop") if f then f(MF) end end)
	-- dark inset behind the guide lists, like Blizzard's own panels
	if C.Inset then
		C.Inset:ClearAllPoints()
		C.Inset:SetPoint("TOPLEFT",MF.Header,"BOTTOMLEFT",0,0)
		C.Inset:SetPoint("BOTTOMRIGHT",MF,"BOTTOMRIGHT",0,0)
		C.Inset:SetFrameLevel(MF:GetFrameLevel())
	end
	return C
end

local function StyleSearch(MF)
	local edit = MF.MenuGuides and MF.MenuGuides.SearchEdit
	if not edit then return end
	local back = edit.back
	if not edit.zgvBorder then
		local holder = back or edit
		local L = holder:CreateTexture(nil,"ARTWORK") SetAtlasSafe(L,"common-search-border-left")
		local R = holder:CreateTexture(nil,"ARTWORK") SetAtlasSafe(R,"common-search-border-right")
		local M = holder:CreateTexture(nil,"ARTWORK") SetAtlasSafe(M,"common-search-border-middle")
		-- native 16x40 caps, drawn at half size (20 high) like Blizzard's own search boxes
		L:SetSize(8,20) R:SetSize(8,20)
		L:SetPoint("LEFT",holder,"LEFT",0,0)
		R:SetPoint("RIGHT",holder,"RIGHT",0,0)
		M:SetPoint("TOPLEFT",L,"TOPRIGHT") M:SetPoint("BOTTOMRIGHT",R,"BOTTOMLEFT")
		edit.zgvBorder = {L,M,R}
	end
	local on = On("BlizzardWindow")
	for _,t in ipairs(edit.zgvBorder) do t:SetShown(on) end
	if on and edit.SearchGlass then
		SetAtlasSafe(edit.SearchGlass,"common-search-magnifyingglass")
		edit.SearchGlass:SetSize(12,12)
		edit.SearchGlass:SetVertexColor(0.7,0.7,0.7,1)
	end
end

function BUI:StyleGuideMenu()
	local GM = ZGV.GuideMenu
	local MF = GM and GM.MainFrame
	if not MF then return end
	local on = On("BlizzardWindow")

	if on and not MF.zgvChrome then MF.zgvChrome = MakeChrome(MF,GM) end
	if MF.zgvChrome then MF.zgvChrome:SetShown(on) end
	if MF.Header and MF.Header.CloseButton then MF.Header.CloseButton:SetShown(not on) end
	StyleSearch(MF)

	local hide = On("HideZygorBranding")
	if MF.RightColumn and MF.RightColumn.GuideMascot then MF.RightColumn.GuideMascot:SetAlpha(hide and 0 or 1) end

	BUI:SwapFonts(MF)
end

-- Header tabs (Home / Featured / Current / Options): gold for the open one, grey otherwise
local function StyleHeaderTabs(path,iscurrent)
	if not On("BlizzardWindow") then return end
	local MF = ZGV.GuideMenu.MainFrame
	if not MF or not MF.Header or not MF.Header.Tabs then return end
	for key,tab in pairs(MF.Header.Tabs) do
		local active = (path==key) or (iscurrent and key=="Current")
		tab:SetFont(FRIZ,14,"")
		local fs = tab.GetFontString and tab:GetFontString()
		if fs then fs:SetShadowOffset(1,-1) fs:SetShadowColor(0,0,0,1) end
		if tab.SetNormalTextColor then tab:SetNormalTextColor(unpack(active and GOLD or GREY)) end
		tab:SetTextColor(unpack(active and GOLD or GREY))
		if tab.LeftDecor then
			tab.LeftDecor:SetColorTexture(unpack(GOLD))
			tab.LeftDecor:SetAlpha(0.6)
			tab.LeftDecor:SetHeight(1)
		end
	end
end

if ZGV.GuideMenu then
	local GM = ZGV.GuideMenu
	hooksecurefunc(GM,"ApplySkin",function() BUI:StyleGuideMenu() end)
	local wrappedOpen = GM.Open
	GM.Open = function(self,path,iscurrent,...)
		local r = wrappedOpen(self,path,iscurrent,...)
		if self.MainFrame and On("BlizzardWindow") then
			StyleHeaderTabs(path,iscurrent)
			BUI:SwapFonts(self.MainFrame)
		end
		return r
	end
	hooksecurefunc(GM,"Update",function(self)
		if self.MainFrame and On("BlizzardFonts") then BUI:SwapFonts(self.MainFrame) end
	end)
end

-------------------------------------------------------------------------------------------------------------------
-- Zygor's own scrollbars (guide lists etc.) as Blizzard's minimal scrollbar   (flag: BlizzardScrollBars)
-------------------------------------------------------------------------------------------------------------------

local function MinimalTrack(holder)
	local top = holder:CreateTexture(nil,"BACKGROUND")
	SetAtlasSafe(top,"minimal-scrollbar-track-top",true)
	top:SetPoint("TOP",holder,"TOP",0,0)
	local bottom = holder:CreateTexture(nil,"BACKGROUND")
	SetAtlasSafe(bottom,"minimal-scrollbar-track-bottom",true)
	bottom:SetPoint("BOTTOM",holder,"BOTTOM",0,0)
	local mid = holder:CreateTexture(nil,"BACKGROUND")
	local _ = SetAtlasSafe(mid,"!minimal-scrollbar-track-middle") or SetAtlasSafe(mid,"minimal-scrollbar-track-middle")
	mid:SetPoint("TOPLEFT",top,"BOTTOMLEFT")
	mid:SetPoint("BOTTOMRIGHT",bottom,"TOPRIGHT")
	return {top,mid,bottom}
end

local function MinimalArrow(btn,atlas)
	if not btn then return end
	if btn.SetBackdrop then btn:SetBackdrop(INVISIBLE_BACKDROP) end
	for _,get in ipairs({"GetNormalTexture","GetPushedTexture","GetDisabledTexture","GetHighlightTexture"}) do
		local t = btn[get] and btn[get](btn)
		if t then
			t:SetTexCoord(0,1,0,1)
			SetAtlasSafe(t,atlas)
			t:SetVertexColor(1,1,1,1)
			t:ClearAllPoints()
			t:SetSize(17,11)
			t:SetPoint("CENTER",btn,"CENTER",0,0)
		end
	end
	local ht = btn:GetHighlightTexture() if ht then ht:SetBlendMode("ADD") ht:SetAlpha(0.3) end
	local pt = btn:GetPushedTexture() if pt then pt:SetVertexColor(0.8,0.8,0.8,1) end
end

function BUI:StyleZygorScrollBar(sb)
	if not sb or sb.zgvBlizzStyled or not On("BlizzardScrollBars") then return end
	sb.zgvBlizzStyled = true
	if sb.bar and sb.bar.back then sb.bar.back:SetAlpha(0) end
	if sb.bar then MinimalTrack(sb.bar) end
	local sc = sb.scroller
	if sc then
		SetAtlasSafe(sc.top,"minimal-scrollbar-thumb-top",true)
		SetAtlasSafe(sc.bottom,"minimal-scrollbar-thumb-bottom",true)
		SetAtlasSafe(sc.mid,"minimal-scrollbar-thumb-middle")
		for _,t in ipairs({sc.top,sc.mid,sc.bottom}) do t:SetVertexColor(1,1,1,1) end
		sc.top:ClearAllPoints() sc.top:SetPoint("TOP",sc,"TOP",0,0)
		sc.bottom:ClearAllPoints() sc.bottom:SetPoint("BOTTOM",sc,"BOTTOM",0,0)
	end
	MinimalArrow(sb.upbut,"minimal-scrollbar-arrow-top")
	MinimalArrow(sb.downbut,"minimal-scrollbar-arrow-bottom")
end

if ZGV.UI and ZGV.UI.Create then
	local orig_UICreate = ZGV.UI.Create
	ZGV.UI.Create = function(self,uiType,...)
		local w = orig_UICreate(self,uiType,...)
		if w and type(uiType)=="string" and uiType:upper()=="SCROLLBAR" and On("BlizzardScrollBars") then
			pcall(BUI.StyleZygorScrollBar,BUI,w)
		end
		return w
	end
end

-- "no guide selected" / "no image" placeholders carry the big ZYGOR logo
if ZGV.GuideMenu then
	hooksecurefunc(ZGV.GuideMenu,"CreateFrames",function(GM)
		local img = GM.MainFrame and GM.MainFrame.RightColumn and GM.MainFrame.RightColumn.GuideImage
		if not img then return end
		hooksecurefunc(img,"SetTexture",function(tex,path)
			local placeholder = type(path)=="string" and (path:find("menu_noguide") or path:find("menu_noimage"))
			tex:SetAlpha((placeholder and On("HideZygorBranding")) and 0 or 1)
		end)
		local t = img:GetTexture()
		img:SetAlpha(On("HideZygorBranding") and 0 or 1)
	end)
end

-------------------------------------------------------------------------------------------------------------------
-- Popups and notifications   (flag: BlizzardNotifications)
--   Popups look like Blizzard's StaticPopup: translucent dialog border, Friz text, real UIPanelButtonTemplate
--   buttons and a real close button. The notification toasts/list use Blizzard's tooltip border (Style.lua).
-------------------------------------------------------------------------------------------------------------------

-- A real Blizzard button laid over one of Zygor's buttons; clicks and hovers are passed on to Zygor's button.
local function BlizzardButtonOver(zbtn,template,size)
	if not zbtn then return end
	if zbtn.zgvBlizzButton then return zbtn.zgvBlizzButton end
	local b = CreateFrame("Button",nil,zbtn,template or "UIPanelButtonTemplate")
	if size then b:SetSize(size,size) b:SetPoint("CENTER",zbtn,"CENTER",0,0) else b:SetAllPoints(zbtn) end
	b:SetFrameLevel(zbtn:GetFrameLevel()+2)
	b:SetScript("OnClick",function() zbtn:Click() end)
	b:SetScript("OnEnter",function() local f=zbtn:GetScript("OnEnter") if f then f(zbtn) end end)
	b:SetScript("OnLeave",function() local f=zbtn:GetScript("OnLeave") if f then f(zbtn) end end)
	zbtn.zgvBlizzButton = b
	return b
end

local function SyncButtonText(zbtn)
	local b = zbtn and zbtn.zgvBlizzButton
	if not b or not b.SetText then return end
	local fs = zbtn.GetFontString and zbtn:GetFontString()
	local text = (zbtn.GetText and zbtn:GetText()) or (fs and fs:GetText()) or ""
	b:SetText(text)
	if fs then fs:SetAlpha(0) end
	if zbtn.IsEnabled then b:SetEnabled(zbtn:IsEnabled()) end
end

function BUI:StylePopup(popup)
	if not popup or not On("BlizzardNotifications") then
		if popup and popup.zgvDialog then
			popup.zgvDialog:Hide()
			for _,k in ipairs({"acceptbutton","declinebutton","minimize"}) do
				local z = popup[k]
				if z and z.zgvBlizzButton then z.zgvBlizzButton:Hide() local fs=z.GetFontString and z:GetFontString() if fs then fs:SetAlpha(1) end end
			end
		end
		return
	end

	if not popup.zgvDialog then
		local ok,d = pcall(CreateFrame,"Frame",nil,popup,"DialogBorderTranslucentTemplate")
		if not ok or not d then d = CreateFrame("Frame",nil,popup,"DialogBorderTemplate") end
		d:SetAllPoints(popup)
		d:SetFrameLevel(math.max(popup:GetFrameLevel()-1,0))
		popup.zgvDialog = d
	end
	popup.zgvDialog:Show()

	for _,k in ipairs({"acceptbutton","declinebutton"}) do
		local z = popup[k]
		if z then
			if z.SetBackdrop then z:SetBackdrop(INVISIBLE_BACKDROP) end
			BlizzardButtonOver(z):Show()
			SyncButtonText(z)
		end
	end

	-- close ("send to notification center") button: Blizzard's red X
	local m = popup.minimize
	if m then
		local b = BlizzardButtonOver(m,"UIPanelCloseButton",24)
		b:Show()
		for _,get in ipairs({"GetNormalTexture","GetPushedTexture","GetHighlightTexture","GetDisabledTexture"}) do
			local t = m[get] and m[get](m) if t then t:SetAlpha(0) end
		end
	end

	BUI:SwapFonts(popup)
	if popup.text then popup.text:SetTextColor(1,0.82,0) end   -- StaticPopup text is gold (GameFontNormal)
end

if ZGV.PopupHandler and ZGV.PopupHandler.CreatePopup then
	local orig_CreatePopup = ZGV.PopupHandler.CreatePopup
	ZGV.PopupHandler.CreatePopup = function(self,...)
		local popup = orig_CreatePopup(self,...)
		if popup then
			popup:HookScript("OnShow",function(p) pcall(BUI.StylePopup,BUI,p) end)
			if popup.ApplySkin then hooksecurefunc(popup,"ApplySkin",function() pcall(BUI.StylePopup,BUI,popup) end) end
			pcall(BUI.StylePopup,BUI,popup)
		end
		return popup
	end
end

-- Notification toasts and list entries: gold title, grey text, Friz with shadow.
-- The floating toast (single/special) also gets even padding and Blizzard's small grey X.
local TOAST_PAD, TOAST_ICON, TOAST_GAP, TOAST_CLOSE = 10, 18, 8, 14
local TOAST_WIDTH, TOAST_ICON_GAP = 250, 4   -- wide enough for a one-line title; gap to Zygor's minimap icon
local CLOSE_ICON = "Interface\\FriendsFrame\\ClearBroadcastIcon"

local function IsToast(self) return self.single or self.special end

local function StyleToastClose(close)
	close:SetSize(TOAST_CLOSE,TOAST_CLOSE)
	close:ClearAllPoints()
	close:SetPoint("TOPRIGHT",close:GetParent(),"TOPRIGHT",-7,-7)
	close:SetNormalTexture(CLOSE_ICON)
	close:SetPushedTexture(CLOSE_ICON)
	close:SetHighlightTexture(CLOSE_ICON,"ADD")
	for _,tx in ipairs{close:GetNormalTexture(),close:GetPushedTexture(),close:GetHighlightTexture()} do
		tx:ClearAllPoints() tx:SetAllPoints(close) tx:SetVertexColor(1,1,1,1)
	end
	close:GetNormalTexture():SetAlpha(0.6)
	close:GetPushedTexture():SetAlpha(0.9)
	close:GetHighlightTexture():SetAlpha(0.4)
end

-- icon top-left, title and text next to it, room on the right for the X (shown on hover)
local function LayoutToast(self)
	if not (IsToast(self) and On("BlizzardNotifications")) then return end
	local compact = not self.text:IsShown()
	self.icon:SetSize(TOAST_ICON,TOAST_ICON)
	self.icon:ClearAllPoints()
	if compact then
		self.icon:SetPoint("LEFT",self,"LEFT",TOAST_PAD,0)
	else
		self.icon:SetPoint("TOPLEFT",self,"TOPLEFT",TOAST_PAD,-TOAST_PAD+2)   -- centred on the title's first line
	end
	self.title:ClearAllPoints()
	self.title:SetPoint("LEFT",self.icon,"RIGHT",TOAST_GAP,0)
	self.title:SetPoint("RIGHT",self,"RIGHT",-(TOAST_PAD+TOAST_CLOSE+4),0)
	if not compact then self.title:SetPoint("TOP",self,"TOP",0,-TOAST_PAD) end
	self.text:ClearAllPoints()
	self.text:SetPoint("TOPLEFT",self.title,"BOTTOMLEFT",0,-3)
	self.text:SetPoint("RIGHT",self.title,"RIGHT",0,0)
	self.title:SetSpacing(2)
	self.text:SetSpacing(2)
end

local function ToastHeight(self)
	if not (IsToast(self) and On("BlizzardNotifications")) then return end
	local wasShown = self:IsShown()
	self:Show()   -- string heights need a shown frame, like Zygor's own UpdateHeight
	-- the title's height is the height of its lines; the text block follows it 3px lower
	local h = self.title:GetStringHeight()
	if self.text:IsShown() then h = h + 3 + self.text:GetStringHeight() end
	if self.SpecialButton and self.SpecialButton:IsShown() then h = h + 8 + self.SpecialButton:GetHeight() end
	h = math.max(h, TOAST_ICON)
	self:SetHeight(math.floor(h + 2*TOAST_PAD + 0.5))
	if not wasShown then self:Hide() end
end

if ZGV_Notification_Entry_Template_Mixin then
	hooksecurefunc(ZGV_Notification_Entry_Template_Mixin,"ApplySkin",function(self)
		if not On("BlizzardNotifications") then return end
		local small = IsToast(self) and (ZGV.db.profile.nc_toast_fontsize or 10) or 10
		local function f(fs,size,r,g,b)
			if not fs then return end
			fs:SetFont(FRIZ,size,"")
			fs:SetShadowOffset(1,-1) fs:SetShadowColor(0,0,0,1)
			fs:SetTextColor(r,g,b,1)
		end
		f(self.title,small+1,1,0.82,0)
		f(self.text,small,0.8,0.8,0.8)
		f(self.time,math.max(8,small-2),0.5,0.5,0.5)

		if IsToast(self) then
			if not self.zbuiToastHooked then
				-- Zygor re-anchors and re-measures the toast for every new entry
				self.zbuiToastHooked = true
				hooksecurefunc(self,"UpdateMode",LayoutToast)
				hooksecurefunc(self,"UpdateHeight",ToastHeight)
			end
			if self.close then StyleToastClose(self.close) end
			self:SetWidth(TOAST_WIDTH)
			LayoutToast(self)
			ToastHeight(self)   -- the fonts above change the text height
		end
	end)
end

-- Zygor puts the toast flush against its minimap icon, 3px lower: top-align it and leave a small gap
if ZGV.NotificationCenter and ZGV.NotificationCenter.UpdatePosition then
	hooksecurefunc(ZGV.NotificationCenter,"UpdatePosition",function(NC)
		local toast = NC.SingleNotif
		if not (toast and On("BlizzardNotifications")) then return end
		local icon = ZygorGuidesViewerMapIcon
		if not icon or toast:GetNumPoints()~=1 then return end
		local point,rel,relPoint = toast:GetPoint(1)
		if rel~=icon then return end
		if point=="TOPRIGHT" and relPoint=="TOPLEFT" then
			toast:SetPoint(point,icon,relPoint,-TOAST_ICON_GAP,0)
		elseif point=="TOPLEFT" and relPoint=="TOPRIGHT" then
			toast:SetPoint(point,icon,relPoint,TOAST_ICON_GAP,0)
		end   -- a toast the player dragged somewhere else stays where it is
	end)
end

-- Popup layout: room for the dialog border, Blizzard-sized buttons, StaticPopup's spot on screen
local POPUP_PAD_W, POPUP_PAD_H = 24, 24

local function LayoutPopup(p)
	if not On("BlizzardNotifications") then return end
	if p.text and p.background then
		p.text:SetPoint("TOP",p.background,"TOP",0,-18)
		p.text:SetPoint("LEFT",p.background,"LEFT",16,0)
		p.text:SetPoint("RIGHT",p.background,"RIGHT",-16,0)
	end
	if p.morebutton then p.morebutton:SetPoint("BOTTOM",p,"BOTTOM",0,16) end
	if p.acceptbutton then p.acceptbutton:SetSize(110,22) end
	if p.declinebutton then p.declinebutton:SetSize(110,22) end
	if p.settings then p.settings:SetPoint("BOTTOMRIGHT",p,"BOTTOMRIGHT",-14,14) end
	if p.minimize then p.minimize:SetPoint("TOPRIGHT",p,"TOPRIGHT",-6,-6) end
end

if ZGV.PopupHandler and ZGV.PopupHandler.NewPopup then
	local orig_NewPopup = ZGV.PopupHandler.NewPopup
	ZGV.PopupHandler.NewPopup = function(self,...)
		local p = orig_NewPopup(self,...)
		if p and not p.zgvBlizzLayout then
			p.zgvBlizzLayout = true
			if On("BlizzardNotifications") then
				p:ClearAllPoints()
				p:SetPoint("TOP",UIParent,"TOP",0,-135)   -- where Blizzard's StaticPopup1 sits
			end
			local adjust = p.AdjustSize
			p.AdjustSize = function(self,...)
				LayoutPopup(self)
				local r = adjust(self,...)
				if On("BlizzardNotifications") then
					local w,h = self:GetSize()
					self:SetSize(w+POPUP_PAD_W,h+POPUP_PAD_H)
				end
				return r
			end
			LayoutPopup(p)
		end
		return p
	end
end

-- "Notifications" header of the notification list: gold Friz title like Blizzard's menus
if ZGV.NotificationCenter and ZGV.NotificationCenter.ApplySkin then
	hooksecurefunc(ZGV.NotificationCenter,"ApplySkin",function(NC)
		if not On("BlizzardNotifications") then return end
		local t = NC.EntrySettings and NC.EntrySettings.title
		if t then
			t:SetFont(FRIZ,13,"")
			t:SetTextColor(1,0.82,0,1)
			t:SetShadowOffset(1,-1) t:SetShadowColor(0,0,0,1)
		end
	end)
end

--------------------------------------------------------------------------------
-- Skills popup ("You have new skills available"): Blizzard look   (flag: BlizzardNotifications)
-- Zygor puts it 50px below the top edge, right under the waypoint arrow text; it goes
-- where Blizzard's own popups sit instead. Headers gold with Blizzard's divider, names
-- white, costs with coin icons, Blizzard's own small icons for "don't report" and "known".
--------------------------------------------------------------------------------
do
	local Skills = ZGV.Skills
	local SETS = {"normal","optional","future"}

	local function StyleRow(but,future)
		if not but then return end
		but:SetWidth(285)   -- 10 narrower: the lists start 10px further in (see the header offset below)
		but.caption:SetFont(FRIZ,12,"") but.caption:SetShadowOffset(1,-1) but.caption:SetShadowColor(0,0,0,1)
		but.cost:SetFont(FRIZ,11,"") but.cost:SetShadowOffset(1,-1) but.cost:SetShadowColor(0,0,0,1)
		if future then
			but.caption:SetTextColor(0.6,0.6,0.6) but.cost:SetTextColor(0.5,0.5,0.5)
		else
			but.caption:SetTextColor(1,1,1) but.cost:SetTextColor(0.8,0.8,0.8)
		end
		if not but.zgvBlizzStyled then
			but.zgvBlizzStyled = true
			if but.remove then
				but.remove:SetNormalTexture("Interface\\FriendsFrame\\ClearBroadcastIcon")   -- Blizzard's small grey X
				but.remove:SetSize(16,16)
				but.remove:GetNormalTexture():SetAlpha(0.6)
				but.remove:HookScript("OnEnter",function(b) b:GetNormalTexture():SetAlpha(1) end)
				but.remove:HookScript("OnLeave",function(b) b:GetNormalTexture():SetAlpha(0.6) end)
			end
			if but.known then
				but.known:SetNormalTexture("Interface\\RaidFrame\\ReadyCheck-Ready")        -- Blizzard's check mark
				but.known:SetSize(14,14)
				but.known:GetNormalTexture():SetTexCoord(0,1,0,1)
			end
			if but.texture then but.texture:SetTexCoord(0.07,0.93,0.07,0.93) end   -- trim the icon border, like Blizzard's spell buttons
		end
	end

	-- costs as coins (Blizzard's trainer shows them like that); matched by spell id, so a
	-- different list order can never put a cost on the wrong row
	local ICON = "|TInterface\\MoneyFrame\\UI-%sIcon:0:0:2:0|t"
	local function Coins(copper)
		local f = GetCoinTextureString or (C_CurrencyInfo and C_CurrencyInfo.GetCoinTextureString)
		if f then return f(copper) end
		-- same look as Blizzard's: amount followed by its coin, zero parts left out
		local g,s,c = floor(copper/10000), floor(copper/100)%100, copper%100
		local t = {}
		if g>0 then t[#t+1] = g..ICON:format("Gold") end
		if s>0 then t[#t+1] = s..ICON:format("Silver") end
		if c>0 or #t==0 then t[#t+1] = c..ICON:format("Copper") end
		return table.concat(t," ")
	end

	local function CoinCosts(popup)
		local ok,display = pcall(Skills.GetLearnableSkills,Skills,nil,true)
		if not ok or not display then return end
		for si,set in ipairs({"normal","optional"}) do
			local bycost = {}
			for _,skill in ipairs(display[si] or {}) do bycost[skill[3]] = skill[5] end
			for _,but in ipairs(popup[set] or {}) do
				local c = but.spell and bycost[but.spell]
				if c then but.cost:SetText(c>0 and Coins(c) or "") end
			end
		end
	end

	local function StyleSkillsPopup(popup)
		if not popup or not On("BlizzardNotifications") then return end
		popup:ClearAllPoints()
		popup:SetPoint("TOP",UIParent,"TOP",0,-135)   -- where Blizzard's StaticPopup1 sits

		if popup.text2 then
			popup.text2:SetFont(FRIZ,13,"") popup.text2:SetTextColor(1,0.82,0)
			popup.text2:SetShadowOffset(1,-1) popup.text2:SetShadowColor(0,0,0,1)
		end
		for _,set in ipairs(SETS) do
			local h = popup[set.."header"]
			if h then
				h:SetFont(FRIZ,12,"") h:SetTextColor(1,0.82,0)
				h:SetShadowOffset(1,-1) h:SetShadowColor(0,0,0,1)
				-- the first header hangs off the intro text at x 0, right against the border: give it room
				-- (the lists and later headers hang off it, so they move along)
				local p,rel,rp,x,y = h:GetPoint(1)
				if rel==popup.text2 and x~=10 then h:SetPoint(p,rel,rp,10,y) end
			end
			local d = popup[set.."headerdecor"]
			if d then d:SetVertexColor(1,0.82,0,0.35) end   -- Blizzard's thin gold header line
			local more = popup[set.."more"]
			local fs = more and more.GetFontString and more:GetFontString()
			if fs then fs:SetFont(FRIZ,10,"") fs:SetTextColor(0.8,0.8,0.8) end
			for _,but in ipairs(popup[set] or {}) do StyleRow(but,set=="future") end
		end
		CoinCosts(popup)
	end

	if Skills and Skills.ShowSkillPopup then
		hooksecurefunc(Skills,"ShowSkillPopup",function() pcall(StyleSkillsPopup,Skills.SkillsPopup) end)
	end

	-- "New spell ranks learned": same look as the skills popup above, and a short button
	local function StyleUpgradePopup(popup)
		if not popup or not On("BlizzardNotifications") then return end
		popup:ClearAllPoints()
		popup:SetPoint("TOP",UIParent,"TOP",0,-135)

		popup.text:SetFont(FRIZ,13,"") popup.text:SetTextColor(1,0.82,0)
		popup.text:SetShadowOffset(1,-1) popup.text:SetShadowColor(0,0,0,1)
		if popup.text2 then popup.text2:SetFont(FRIZ,11,"") popup.text2:SetTextColor(0.8,0.8,0.8) end
		popup.acceptbutton:SetText(UPDATE or "Update")
		-- the Blizzard button on top shows the text; it may be made just after this, so also on the next frame
		local function sync() if popup.acceptbutton.zgvBlizzButton then SyncButtonText(popup.acceptbutton) end end
		sync() C_Timer.After(0,sync)

		for _,row in ipairs(popup.rows or {}) do
			row.label:SetFont(FRIZ,12,"") row.label:SetShadowOffset(1,-1) row.label:SetShadowColor(0,0,0,1)
			-- spell name white instead of green, rank stays grey
			row.label:SetText((row.label:GetText() or ""):gsub("|cff66ff66","|cffffffff"))
			if not row.zgvBlizzStyled then
				row.zgvBlizzStyled = true
				row.ban:SetNormalTexture("Interface\\FriendsFrame\\ClearBroadcastIcon")   -- Blizzard's small grey X
				row.ban:SetSize(16,16)
				row.ban:GetNormalTexture():SetAlpha(0.6)
				row.ban:HookScript("OnLeave",function(b) b:GetNormalTexture():SetAlpha(0.6) end)
			end
		end
		if popup.AdjustSize then popup:AdjustSize() end
	end

	if Skills and Skills.ShowUpgradePopup then
		hooksecurefunc(Skills,"ShowUpgradePopup",function() pcall(StyleUpgradePopup,Skills.UpgradePopup) end)
	end
end

--------------------------------------------------------------------------------
-- Notification toast next to Blizzard's Social button (flag: NotificationsAtSocialButton)
-- Shown as Blizzard's own HelpTip balloon (yellow glow box, arrow, X), pointing at
-- the middle of the Social (O) button. Click the balloon to act, X to dismiss.
--------------------------------------------------------------------------------
do
	local NC = ZGV.NotificationCenter
	local SYSTEM = "ZygorNotification"
	local current, timer, timedOut, clicker, arrowHidden

	local function SocialAnchor()
		local b = QuickJoinToastButton
		if b and b:IsVisible() then return b end
	end

	local function TipFrame()
		if not (HelpTip and HelpTip.framePool) then return end
		for f in HelpTip.framePool:EnumerateActive() do
			if f.info and f.info.system==SYSTEM then return f end
		end
	end

	local function HideTip(byTimer)
		if timer then timer:Cancel() timer=nil end
		timedOut = byTimer
		HelpTip:HideAllSystem(SYSTEM)   -- runs OnTipHidden
	end

	local function StartTimer()
		if timer then timer:Cancel() end
		local secs = (current and current.data.displaytime) or ZGV.db.profile.nc_duration or 5
		timer = C_Timer.NewTimer(secs,function() timer=nil HideTip(true) end)
	end

	local function OnTipHidden()
		if timer then timer:Cancel() timer=nil end
		if clicker then clicker:Hide() clicker:SetParent(UIParent) clicker:ClearAllPoints() end
		if arrowHidden then arrowHidden:Show() arrowHidden = nil end   -- pooled frame: give it back as Blizzard expects
		local entry = current
		current = nil
		if timedOut and entry and entry.data.transient then NC:RemoveEntry(entry.ident) end
		timedOut = nil
		NC:UpdateButton()
	end

	-- invisible button over the balloon (under its X) so a click runs the notification's action
	local function AttachClicker(tip)
		if not clicker then
			clicker = CreateFrame("Button",nil,UIParent)
			clicker:RegisterForClicks("LeftButtonUp")
			clicker:SetScript("OnEnter",function() if timer then timer:Cancel() timer=nil end end)
			clicker:SetScript("OnLeave",function() if current then StartTimer() end end)
			clicker:SetScript("OnClick",function()
				local e = current
				HideTip(false)
				if e and e.func then e.func() end
			end)
		end
		clicker:SetParent(tip)
		clicker:ClearAllPoints()
		clicker:SetAllPoints(tip)
		clicker:SetFrameLevel(tip:GetFrameLevel()+1)
		if tip.CloseButton then tip.CloseButton:SetFrameLevel(tip:GetFrameLevel()+5) end
		clicker:Show()
	end

	local orig_ShowOne = NC.ShowOne
	function NC:ShowOne(entry,...)
		local anchor = On("NotificationsAtSocialButton") and not GamepadUI() and HelpTip and HelpTip.Show and SocialAnchor()
		if not anchor then return orig_ShowOne(self,entry,...) end
		if current then HideTip(false) end
		entry.data.shown = true
		current = entry

		local text = entry.title
		if entry.text and entry.text~="" then text = text.."\n|cffb0b0b0"..entry.text.."|r" end
		HelpTip:Show(UIParent,{
			text = text,
			textJustifyH = "LEFT",
			buttonStyle = HelpTip.ButtonStyle.Close,
			targetPoint = HelpTip.Point.RightEdgeCenter,
			alignment = HelpTip.Alignment and HelpTip.Alignment.Center,
			offsetX = -12,   -- close the gap the hidden arrow leaves
			system = SYSTEM,
			onHideCallback = OnTipHidden,
		},anchor)

		local tip = TipFrame()
		if tip then
			AttachClicker(tip)
			-- no arrow: the balloon is not about the Social button, it only borrows its spot
			if tip.Arrow then tip.Arrow:Hide() arrowHidden = tip.Arrow end
		end
		StartTimer()
	end

	-- one balloon at a time: hold the queue while ours is up
	local orig_HandleQueue = NC.HandleQueue
	NC.HandleQueue = function(...)
		if current then return end
		return orig_HandleQueue(...)
	end

	BUI.HideSocialToast = function() if current then HideTip(false) end end
	hooksecurefunc(NC,"ShowAll",function() BUI.HideSocialToast() end)
end

--------------------------------------------------------------------------------
-- Notification list as a real Blizzard menu (flag: BlizzardNotificationList)
-- Built with MenuUtil, so it looks and behaves like any Blizzard right-click menu.
--------------------------------------------------------------------------------
do
	local NC = ZGV.NotificationCenter
	local L = ZGV.L
	local LIMIT = 5
	local openMenu,closedAt

	local function MenuAvailable()
		return MenuUtil and MenuUtil.CreateRootMenuDescription and MenuVariants and Menu and Menu.GetManager and CreateAnchor
	end

	local function Ago(entry)
		local ok,s = pcall(ZGV.F.GetTimeFromSeconds,time()-(entry.data.added or time()),"min")
		return ok and s and (s.." ago") or ""
	end

	local function Populate(root)
		root:CreateTitle(L["opt_group_notification"])
		local count = 0
		for _,entry in ipairs(NC.Entries) do
			if not entry.data.transient then
				entry.data.shown = true
				entry.data.reviewed = true
				local label = entry.title.."  |cff808080"..Ago(entry).."|r"
				local btn = root:CreateButton(label,function() entry.func() end)
				btn:SetTooltip(function(tooltip)
					GameTooltip_SetTitle(tooltip,entry.title)
					if entry.text and entry.text~="" then GameTooltip_AddHighlightLine(tooltip,entry.text,true) end
					if entry.data.tooltip then GameTooltip_AddNormalLine(tooltip,entry.data.tooltip,true) end
				end)
				count = count + 1
				if count==LIMIT then break end
			end
		end
		if count==0 then
			local none = root:CreateButton(L["notifcenter_no_entries"])
			none:SetEnabled(false)
		end
		root:CreateDivider()
		local clear = root:CreateButton(L["nc_reset"],function() NC:ClearNotifications() end)
		if count==0 then clear:SetEnabled(false) end
		root:CreateButton(SETTINGS or L["nc_settings"],function() ZGV:OpenOptions("notification") end)
	end

	local function OpenList()
		local icon = ZygorGuidesViewerMapIcon
		if openMenu and openMenu:IsShown() then
			openMenu:Close()
			openMenu = nil
			return true
		end
		-- a click on the icon first closes the menu (global mouse-down), then arrives here: treat it as a toggle
		if closedAt and GetTime()-closedAt < 0.3 then closedAt=nil return true end
		if BUI.HideSocialToast then BUI.HideSocialToast(false) end
		if NC.SingleNotif and NC.SingleNotif:IsVisible() then NC.SingleNotif:CancelFadeTimer() NC.SingleNotif:Hide() end

		local root = MenuUtil.CreateRootMenuDescription(MenuVariants.GetDefaultContextMenuMixin())
		Populate(root)
		local anchor
		if (icon:GetLeft() or 0) > 260 then
			anchor = CreateAnchor("TOPRIGHT",icon,"TOPLEFT",0,0)
		else
			anchor = CreateAnchor("TOPLEFT",icon,"TOPRIGHT",0,0)
		end
		openMenu = Menu.GetManager():OpenMenu(icon,root,anchor)
		if openMenu then openMenu:HookScript("OnHide",function(self) if self==openMenu then closedAt=GetTime() openMenu=nil end end) end
		NC:UpdateButton()
		return true
	end

	local orig_ShowAll = NC.ShowAll
	function NC:ShowAll(force,...)
		if On("BlizzardNotificationList") and not GamepadUI() and MenuAvailable() then
			if force and openMenu and openMenu:IsShown() then openMenu:Close() openMenu=nil closedAt=nil end
			local ok,err = pcall(OpenList)
			if ok then return end
			geterrorhandler()(err)
		end
		return orig_ShowAll(self,force,...)
	end

	-- a cleared list refreshes itself, like Zygor's own
	hooksecurefunc(NC,"ClearNotifications",function()
		if openMenu and openMenu:IsShown() and On("BlizzardNotificationList") then
			openMenu:Close() openMenu=nil closedAt=nil
			pcall(OpenList)
		end
	end)

	-- hold new toasts while the list is open
	local queue = NC.HandleQueue
	NC.HandleQueue = function(...)
		if openMenu and openMenu:IsShown() then return end
		return queue(...)
	end
end
