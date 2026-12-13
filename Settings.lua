local addonName, ZBUI = ...
if not ZBUI.Features then return end   -- Zygor not loaded

-- Settings page: Esc > Options > AddOns > Zygor Blizzard UI   (/zbui opens it)
-- Built from Blizzard's own templates. Features apply on load, so changes ask for a /reload.

local panel = CreateFrame("Frame")
panel:Hide()

local title = panel:CreateFontString(nil,"ARTWORK","GameFontHighlightHuge")
title:SetPoint("TOPLEFT",7,-22)
title:SetText("Zygor Blizzard UI")

local divider = panel:CreateTexture(nil,"ARTWORK")
divider:SetAtlas("Options_HorizontalDivider",true)
divider:SetPoint("TOP",0,-50)

local intro = panel:CreateFontString(nil,"ARTWORK","GameFontNormal")
intro:SetPoint("TOPLEFT",18,-66)
intro:SetPoint("RIGHT",-18,0)
intro:SetJustifyH("LEFT")
intro:SetText("Blizzard-style windows, popups and notifications for Zygor's \"Quest Tracker (Blizzard)\" skin. Other Zygor skins are not changed.")

local reloadNote = panel:CreateFontString(nil,"ARTWORK","GameFontRed")
reloadNote:SetJustifyH("LEFT")
reloadNote:SetText("Reload the UI to apply your changes.")
reloadNote:Hide()

local reloadButton = CreateFrame("Button",nil,panel,"UIPanelButtonTemplate")
reloadButton:SetSize(120,22)
reloadButton:SetText(RELOADUI or "Reload UI")
reloadButton:SetScript("OnClick",function() ReloadUI() end)
reloadButton:Hide()

local checks = {}
local function UpdateReloadNote()
	local changed = false
	for _,cb in ipairs(checks) do
		if cb:GetChecked() ~= cb.loadedState then changed = true end
	end
	reloadNote:SetShown(changed)
	reloadButton:SetShown(changed)
end

local prev
for i,f in ipairs(ZBUI.Features) do
	local cb = CreateFrame("CheckButton",nil,panel,"UICheckButtonTemplate")
	cb:SetSize(26,26)
	if prev then
		cb:SetPoint("TOPLEFT",prev,"BOTTOMLEFT",0,-6)
	else
		cb:SetPoint("TOPLEFT",intro,"BOTTOMLEFT",-4,-14)
	end
	local label = cb.Text or cb:CreateFontString(nil,"ARTWORK","GameFontHighlight")
	label:SetFontObject("GameFontHighlight")
	label:ClearAllPoints()
	label:SetPoint("LEFT",cb,"RIGHT",4,0)
	label:SetText(f.label)

	cb.key = f.key
	cb.label = label
	cb.loadedState = ZBUI:IsOn(f.key) and true or false
	cb:SetScript("OnShow",function(self) self:SetChecked(ZBUI:IsOn(self.key)) end)
	cb:SetScript("OnClick",function(self)
		ZygorBlizzardUIDB[self.key] = self:GetChecked() and true or false
		UpdateReloadNote()
	end)
	cb:SetScript("OnEnter",function(self)
		-- to the right of the longest label, like Blizzard's own settings, so it never covers the list
		local w = 0
		for _,c in ipairs(checks) do w = max(w,c.label:GetStringWidth()) end
		GameTooltip:SetOwner(self,"ANCHOR_RIGHT",w+24,-self:GetHeight())
		GameTooltip_SetTitle(GameTooltip,f.label)
		GameTooltip_AddNormalLine(GameTooltip,f.desc,true)
		GameTooltip:Show()
	end)
	cb:SetScript("OnLeave",GameTooltip_Hide)
	checks[i] = cb
	prev = cb
end

reloadNote:SetPoint("TOPLEFT",prev,"BOTTOMLEFT",4,-16)
reloadButton:SetPoint("TOPLEFT",reloadNote,"BOTTOMLEFT",0,-8)

panel:SetScript("OnShow",function()
	-- the loaded state can only be known once SavedVariables are in
	for _,cb in ipairs(checks) do
		if cb.loadedState == nil then cb.loadedState = ZBUI:IsOn(cb.key) end
	end
	UpdateReloadNote()
end)

local ev = CreateFrame("Frame")
ev:RegisterEvent("ADDON_LOADED")
ev:SetScript("OnEvent",function(self,_,name)
	if name ~= addonName then return end
	self:UnregisterAllEvents()
	for _,cb in ipairs(checks) do cb.loadedState = ZBUI:IsOn(cb.key) and true or false end

	if Settings and Settings.RegisterCanvasLayoutCategory then
		local category = Settings.RegisterCanvasLayoutCategory(panel,"Zygor Blizzard UI")
		Settings.RegisterAddOnCategory(category)
		ZBUI.settingsCategory = category
	end
end)

SLASH_ZYGORBLIZZARDUI1 = "/zbui"
SlashCmdList.ZYGORBLIZZARDUI = function()
	if ZBUI.settingsCategory and Settings.OpenToCategory then
		Settings.OpenToCategory(ZBUI.settingsCategory:GetID())
	end
end
