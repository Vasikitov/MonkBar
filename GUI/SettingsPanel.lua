--[[
    MonkBar GUI - Settings Panel
    DandersFrames-inspired dark UI. No Ace3. Custom scrollbar.
]]

MonkBar_SettingsPanel = {}
local SP = MonkBar_SettingsPanel
local W  = MonkBar_Widgets
local T  = MonkBar_Widgets.theme

local PANEL_W     = 440
local PANEL_H     = 560
local TITLE_H     = 34
local TAB_H       = 28
local CONTENT_PAD = 16
local CONTENT_TOP = TITLE_H + TAB_H + 4   -- where content starts

local panel       = nil
local activeTab   = "ww"
local tabButtons  = {}
local scrollPages = {}  -- clipFrames per tab

-- ============================================================
-- Build main window
-- ============================================================
function SP:Build()
    if panel then return end

    panel = CreateFrame("Frame","MonkBarSettingsPanel", UIParent)
    panel:SetSize(PANEL_W, PANEL_H)
    panel:SetPoint("CENTER", UIParent,"CENTER", 0, 60)
    panel:SetFrameStrata("DIALOG")
    panel:SetClampedToScreen(true)
    panel:SetMovable(true)
    panel:EnableMouse(true)
    panel:RegisterForDrag("LeftButton")
    panel:SetScript("OnDragStart", function(self) self:StartMoving() end)
    panel:SetScript("OnDragStop",  function(self) self:StopMovingOrSizing() end)
    panel:Hide()

    local bg = panel:CreateTexture(nil,"BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(T.bg[1], T.bg[2], T.bg[3], T.bg[4])

    W:ApplyBorder(panel, T.borderLight[1], T.borderLight[2], T.borderLight[3], 1, 1)

    -- Title bar background
    local titleBar = panel:CreateTexture(nil,"ARTWORK")
    titleBar:SetPoint("TOPLEFT",  panel,"TOPLEFT",  0, 0)
    titleBar:SetPoint("TOPRIGHT", panel,"TOPRIGHT", 0, 0)
    titleBar:SetHeight(TITLE_H)
    titleBar:SetColorTexture(0.10, 0.08, 0.16, 1)

    -- Purple left accent stripe
    local titleAccent = panel:CreateTexture(nil,"OVERLAY")
    titleAccent:SetPoint("TOPLEFT",    panel,"TOPLEFT",    0, 0)
    titleAccent:SetPoint("BOTTOMLEFT", panel,"TOPLEFT",    0, -TITLE_H)
    titleAccent:SetWidth(3)
    titleAccent:SetColorTexture(0.55, 0.45, 0.85, 1)

    -- "Wazo - MonkBar" title
    local title = panel:CreateFontString(nil,"OVERLAY","GameFontNormal")
    title:SetPoint("LEFT", panel,"TOPLEFT", 12, -TITLE_H/2)
    title:SetText("|cffaa99ddWazo|r |cff554466·|r |cffccbbffMonkBar|r")

    -- Version tag right side
    local ver = panel:CreateFontString(nil,"OVERLAY","GameFontNormal")
    ver:SetPoint("RIGHT", panel,"TOPRIGHT", -30, -TITLE_H/2)
    ver:SetText("|cff443355v"..MonkBar.VERSION.."|r")
    ver:SetTextColor(0.40, 0.35, 0.55, 1)

    W:CloseButton(panel, function() panel:Hide() end)
    W:Divider(panel, 0, -TITLE_H, PANEL_W)

    self:BuildTabs()
    self:BuildWindwalkerPage()
    self:BuildBrewmasterPage()
    self:BuildGeneralPage()
    self:ShowTab("ww")
end

-- ============================================================
-- Tabs
-- ============================================================
function SP:BuildTabs()
    local tabs = {
        {id="ww",      label="Windwalker"},
        {id="bm",      label="Brewmaster"},
        {id="general", label="General"},
    }
    local tabW = math.floor(PANEL_W / #tabs)
    for i, t in ipairs(tabs) do
        local btn = W:Tab(panel, t.label, (i-1)*tabW, -(TITLE_H+1), tabW, TAB_H, function()
            SP:ShowTab(t.id)
        end)
        tabButtons[t.id] = btn
    end
    W:Divider(panel, 0, -(TITLE_H+TAB_H+1), PANEL_W)
end

function SP:ShowTab(id)
    activeTab = id
    for tid, btn in pairs(tabButtons)  do btn:SetActive(tid==id) end
    for sid, sf  in pairs(scrollPages) do sf:SetShown(sid==id) end
end

-- ============================================================
-- Windwalker Page
-- ============================================================
function SP:BuildWindwalkerPage()
    local f  = W:MakeScrollPage(panel, "ww", CONTENT_TOP, scrollPages)
    local db = MonkBar.db
    local px, py = CONTENT_PAD, -CONTENT_PAD

    -- BAR SIZE
    W:SectionHeader(f, "Chi Bar", px, py) ; py = py - 22

    W:Slider(f,"Bar Width",  px, py, PANEL_W-56, 80, 500, 1,
        function() return db.barWidth end,
        function(v) db.barWidth=v ; MonkBar_Windwalker:Resize() end)
    py = py - 52

    W:Slider(f,"Bar Height", px, py, PANEL_W-56, 8, 60, 1,
        function() return db.barHeight end,
        function(v) db.barHeight=v ; MonkBar_Windwalker:Resize() end)
    py = py - 52

    W:Slider(f,"Segment Spacing", px, py, PANEL_W-56, 0, 20, 1,
        function() return db.ww.segmentSpacing end,
        function(v) db.ww.segmentSpacing=v ; MonkBar_Windwalker:Resize() end)
    py = py - 52

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    -- BORDER
    W:SectionHeader(f, "Segment Border", px, py) ; py = py - 22

    W:Slider(f,"Border Thickness", px, py, PANEL_W-56, 0, 6, 1,
        function() return db.ww.borderThickness end,
        function(v) db.ww.borderThickness=v ; MonkBar_Windwalker:UpdateBorders() end)
    py = py - 52

    W:ColorSwatch(f,"Border Color", px, py,
        function() return db.ww.borderR end,
        function() return db.ww.borderG end,
        function() return db.ww.borderB end,
        function() return db.ww.borderA end,
        function(r,g,b)
            db.ww.borderR, db.ww.borderG, db.ww.borderB = r,g,b
            MonkBar_Windwalker:UpdateBorders()
        end)
    py = py - 34

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    -- TEXTURE
    W:SectionHeader(f, "Segment Texture", px, py) ; py = py - 22

    W:TexturePicker(f, "Texture Style", px, py, PANEL_W-56,
        function() return db.ww.textureIndex end,
        function(i)
            db.ww.textureIndex = i
            MonkBar_Windwalker:UpdateTexture()
        end,
        MonkBar.TEXTURES)
    py = py - 58

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    -- COLORS
    W:SectionHeader(f, "Gradient Colors", px, py) ; py = py - 22

    W:ColorSwatch(f,"Start Color (Left)", px, py,
        function() return db.ww.colorStartR end,
        function() return db.ww.colorStartG end,
        function() return db.ww.colorStartB end,
        function() return 1 end,
        function(r,g,b) db.ww.colorStartR,db.ww.colorStartG,db.ww.colorStartB=r,g,b ; MonkBar_Windwalker:UpdateColors() end)
    py = py - 30

    W:ColorSwatch(f,"End Color (Right)", px, py,
        function() return db.ww.colorEndR end,
        function() return db.ww.colorEndG end,
        function() return db.ww.colorEndB end,
        function() return 1 end,
        function(r,g,b) db.ww.colorEndR,db.ww.colorEndG,db.ww.colorEndB=r,g,b ; MonkBar_Windwalker:UpdateColors() end)
    py = py - 36

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    -- CHI TEXT
    W:SectionHeader(f, "Chi Number Text", px, py) ; py = py - 22

    W:Slider(f,"Font Size", px, py, PANEL_W-56, 8, 32, 1,
        function() return db.textSize end,
        function(v) db.textSize=v ; MonkBar_Windwalker:UpdateText() end)
    py = py - 52

    W:Toggle(f,"Text Outline", px, py,
        function() return db.textOutline=="OUTLINE" end,
        function(v) db.textOutline=v and "OUTLINE" or "" ; MonkBar_Windwalker:UpdateText() end)
    py = py - 28

    W:ColorSwatch(f,"Text Color", px, py,
        function() return db.textColorR end,
        function() return db.textColorG end,
        function() return db.textColorB end,
        function() return db.textColorA end,
        function(r,g,b) db.textColorR,db.textColorG,db.textColorB=r,g,b ; MonkBar_Windwalker:UpdateText() end)
    py = py - 36

    W:Toggle(f,"Show as fraction  (e.g. 4/6)", px, py,
        function() return db.ww.chiFormat == "fraction" end,
        function(v) db.ww.chiFormat = v and "fraction" or "single" ; MonkBar_Windwalker:UpdateChi() end)
    py = py - 30

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    -- GLOW
    W:SectionHeader(f, "Segment Glow", px, py) ; py = py - 22

    W:Toggle(f,"Enable glow on active segments", px, py,
        function() return db.ww.glowEnabled end,
        function(v) db.ww.glowEnabled=v ; MonkBar_Windwalker:UpdateGlow() end)
    py = py - 28

    W:Slider(f,"Glow Intensity", px, py, PANEL_W-56, 0.05, 1.0, 0.05,
        function() return db.ww.glowAlpha end,
        function(v) db.ww.glowAlpha=v ; MonkBar_Windwalker:UpdateGlow() end)
    py = py - 52

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    -- TEXT POSITION
    W:SectionHeader(f, "Text Position", px, py) ; py = py - 22

    W:Slider(f,"Text Offset X", px, py, PANEL_W-56, -400, 400, 1,
        function() return db.textX end,
        function(v) db.textX=v ; MonkBar_Windwalker:MoveText() end)
    py = py - 52

    W:Slider(f,"Text Offset Y", px, py, PANEL_W-56, -400, 400, 1,
        function() return db.textY end,
        function(v) db.textY=v ; MonkBar_Windwalker:MoveText() end)
    py = py - 52

    W:Toggle(f,"Lock Text (disable drag)", px, py,
        function() return db.textLocked end,
        function(v) db.textLocked=v ; if MonkBarWW_Text then MonkBarWW_Text.locked=v end end)
    py = py - 30

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    -- BAR POSITION
    W:SectionHeader(f, "Bar Position", px, py) ; py = py - 22

    W:Toggle(f,"Lock Bar (disable drag)", px, py,
        function() return db.barLocked end,
        function(v) db.barLocked=v ; if MonkBarWW_Bar then MonkBarWW_Bar.locked=v end end)
    py = py - 30

    W:Button(f,"Reset All Positions", px, py, 150, 22, function()
        MonkBar_Windwalker:ResetPositions()
    end)
    py = py - 36

    -- give content enough height
    f:SetHeight(math.abs(py) + 20)
end

-- ============================================================
-- Brewmaster Page
-- ============================================================
function SP:BuildBrewmasterPage()
    local f  = W:MakeScrollPage(panel, "bm", CONTENT_TOP, scrollPages)
    local db = MonkBar.db
    local px, py = CONTENT_PAD, -CONTENT_PAD

    W:SectionHeader(f, "Stagger Bar", px, py) ; py = py - 22

    W:Slider(f,"Bar Width",  px, py, PANEL_W-56, 80, 500, 1,
        function() return db.barWidth end,
        function(v) db.barWidth=v ; MonkBar_Brewmaster:Resize() end)
    py = py - 52

    W:Slider(f,"Bar Height", px, py, PANEL_W-56, 8, 60, 1,
        function() return db.barHeight end,
        function(v) db.barHeight=v ; MonkBar_Brewmaster:Resize() end)
    py = py - 52

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    -- BORDER
    W:SectionHeader(f, "Bar Border", px, py) ; py = py - 22

    W:Slider(f,"Border Thickness", px, py, PANEL_W-56, 0, 6, 1,
        function() return db.bm.borderThickness end,
        function(v) db.bm.borderThickness=v ; MonkBar_Brewmaster:UpdateBorders() end)
    py = py - 52

    W:ColorSwatch(f,"Border Color", px, py,
        function() return db.bm.borderR end,
        function() return db.bm.borderG end,
        function() return db.bm.borderB end,
        function() return db.bm.borderA end,
        function(r,g,b)
            db.bm.borderR, db.bm.borderG, db.bm.borderB = r,g,b
            MonkBar_Brewmaster:UpdateBorders()
        end)
    py = py - 34

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    W:SectionHeader(f, "Gradient Colors", px, py) ; py = py - 22

    W:ColorSwatch(f,"Start Color (Low Stagger)", px, py,
        function() return db.bm.colorStartR end,
        function() return db.bm.colorStartG end,
        function() return db.bm.colorStartB end,
        function() return 1 end,
        function(r,g,b) db.bm.colorStartR,db.bm.colorStartG,db.bm.colorStartB=r,g,b end)
    py = py - 30

    W:ColorSwatch(f,"End Color (High Stagger)", px, py,
        function() return db.bm.colorEndR end,
        function() return db.bm.colorEndG end,
        function() return db.bm.colorEndB end,
        function() return 1 end,
        function(r,g,b) db.bm.colorEndR,db.bm.colorEndG,db.bm.colorEndB=r,g,b end)
    py = py - 36

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    W:SectionHeader(f, "Stagger % Text", px, py) ; py = py - 22

    W:Slider(f,"Font Size", px, py, PANEL_W-56, 8, 32, 1,
        function() return db.textSize end,
        function(v) db.textSize=v ; MonkBar_Brewmaster:UpdateText() end)
    py = py - 52

    W:Toggle(f,"Text Outline", px, py,
        function() return db.textOutline=="OUTLINE" end,
        function(v) db.textOutline=v and "OUTLINE" or "" ; MonkBar_Brewmaster:UpdateText() end)
    py = py - 28

    W:ColorSwatch(f,"Text Color", px, py,
        function() return db.textColorR end,
        function() return db.textColorG end,
        function() return db.textColorB end,
        function() return db.textColorA end,
        function(r,g,b) db.textColorR,db.textColorG,db.textColorB=r,g,b ; MonkBar_Brewmaster:UpdateText() end)
    py = py - 36

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    W:SectionHeader(f, "Text Position", px, py) ; py = py - 22

    W:Slider(f,"Text Offset X", px, py, PANEL_W-56, -400, 400, 1,
        function() return db.textX end,
        function(v) db.textX=v ; MonkBar_Brewmaster:MoveText() end)
    py = py - 52

    W:Slider(f,"Text Offset Y", px, py, PANEL_W-56, -400, 400, 1,
        function() return db.textY end,
        function(v) db.textY=v ; MonkBar_Brewmaster:MoveText() end)
    py = py - 52

    W:Toggle(f,"Lock Text (disable drag)", px, py,
        function() return db.textLocked end,
        function(v) db.textLocked=v ; if MonkBarBM_Text then MonkBarBM_Text.locked=v end end)
    py = py - 30

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    W:SectionHeader(f, "Bar Position", px, py) ; py = py - 22

    W:Toggle(f,"Lock Bar (disable drag)", px, py,
        function() return db.barLocked end,
        function(v) db.barLocked=v ; if MonkBarBM_Bar then MonkBarBM_Bar.locked=v end end)
    py = py - 30

    W:Button(f,"Reset All Positions", px, py, 150, 22, function()
        MonkBar_Brewmaster:ResetPositions()
    end)
    py = py - 36

    f:SetHeight(math.abs(py) + 20)
end

-- ============================================================
-- General Page
-- ============================================================
function SP:BuildGeneralPage()
    local f  = W:MakeScrollPage(panel, "general", CONTENT_TOP, scrollPages)
    local db = MonkBar.db
    local px, py = CONTENT_PAD, -CONTENT_PAD

    W:SectionHeader(f, "Opacity", px, py) ; py = py - 22

    W:Slider(f,"Bar Opacity", px, py, PANEL_W-56, 0.1, 1.0, 0.05,
        function() return db.barAlpha end,
        function(v) db.barAlpha=v
            if MonkBarWW_Bar then MonkBarWW_Bar:SetAlpha(v) end
            if MonkBarBM_Bar then MonkBarBM_Bar:SetAlpha(v) end
        end)
    py = py - 52

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    W:SectionHeader(f, "Combat Fading", px, py) ; py = py - 22

    W:Toggle(f,"Fade when out of combat", px, py,
        function() return db.fadeOutOfCombat end,
        function(v) db.fadeOutOfCombat=v ; MonkBar.UpdateCombatFade() end)
    py = py - 28

    W:Slider(f,"In-Combat Alpha", px, py, PANEL_W-56, 0.0, 1.0, 0.05,
        function() return db.combatAlpha end,
        function(v) db.combatAlpha=v ; MonkBar.UpdateCombatFade() end)
    py = py - 52

    W:Slider(f,"Out-of-Combat Alpha", px, py, PANEL_W-56, 0.0, 1.0, 0.05,
        function() return db.outOfCombatAlpha end,
        function(v) db.outOfCombatAlpha=v ; MonkBar.UpdateCombatFade() end)
    py = py - 52

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    -- ── PROFILES ─────────────────────────────────────────────
    W:SectionHeader(f, "Profiles", px, py) ; py = py - 22

    -- Row 1: Profile name input (full width)
    local piT = W.theme
    local profileInput = CreateFrame("EditBox", nil, f)
    profileInput:SetSize(PANEL_W-56, 24)
    profileInput:SetPoint("TOPLEFT", f,"TOPLEFT", px, py)
    profileInput:SetAutoFocus(false) ; profileInput:SetMaxLetters(32)
    profileInput:SetFontObject("GameFontNormal") ; profileInput:SetTextInsets(8,8,2,2)
    local piBg = profileInput:CreateTexture(nil,"BACKGROUND") ; piBg:SetAllPoints()
    piBg:SetColorTexture(piT.bgInput[1],piT.bgInput[2],piT.bgInput[3],1)
    W:ApplyBorder(profileInput, piT.border[1],piT.border[2],piT.border[3],1,1)
    -- Placeholder hint
    local piHint = profileInput:CreateFontString(nil,"OVERLAY","GameFontNormal")
    piHint:SetPoint("LEFT", profileInput,"LEFT", 8, 0)
    piHint:SetTextColor(piT.textDim[1],piT.textDim[2],piT.textDim[3],0.5)
    piHint:SetText("Profile name...")
    profileInput:SetScript("OnTextChanged", function(self)
        piHint:SetShown(self:GetText() == "")
    end)
    profileInput:SetScript("OnEditFocusGained", function(self)
        piHint:Hide()
        if self.borderTextures then
            for _,bt in pairs(self.borderTextures) do bt:SetColorTexture(piT.accent[1],piT.accent[2],piT.accent[3],1) end
        end
    end)
    profileInput:SetScript("OnEditFocusLost", function(self)
        piHint:SetShown(self:GetText() == "")
        if self.borderTextures then
            for _,bt in pairs(self.borderTextures) do bt:SetColorTexture(piT.border[1],piT.border[2],piT.border[3],1) end
        end
    end)
    profileInput:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    py = py - 30

    -- Row 2: Save + Load buttons side by side with gap
    W:Button(f,"Save", px, py, 90, 22, function()
        local name = profileInput:GetText()
        if name and name ~= "" then
            MonkBar:SaveProfile(name)
            SP:RefreshProfileList()
        end
    end)
    W:Button(f,"Load", px+98, py, 90, 22, function()
        local name = profileInput:GetText()
        if name and name ~= "" then MonkBar:LoadProfile(name) end
    end)
    py = py - 30

    -- Profile list (show saved profiles as clickable buttons)
    local profileListFrame = CreateFrame("Frame", nil, f)
    profileListFrame:SetPoint("TOPLEFT", f,"TOPLEFT", px, py)
    profileListFrame:SetSize(PANEL_W-56, 10)
    f.profileListFrame = profileListFrame
    f.profileInput     = profileInput

    function SP:RefreshProfileList()
        -- Clear old entries
        for _, child in pairs({profileListFrame:GetChildren()}) do child:Hide() end
        local names = MonkBar:ListProfiles()
        local oy = 0
        for _, name in ipairs(names) do
            local row = CreateFrame("Frame", nil, profileListFrame)
            row:SetSize(PANEL_W-56, 22) ; row:SetPoint("TOPLEFT", profileListFrame,"TOPLEFT", 0, oy)
            local rowBg = row:CreateTexture(nil,"BACKGROUND") ; rowBg:SetAllPoints()
            rowBg:SetColorTexture(piT.bgPanel[1],piT.bgPanel[2],piT.bgPanel[3],1)
            W:ApplyBorder(row, piT.border[1],piT.border[2],piT.border[3],0.5,1)
            local nameLbl = row:CreateFontString(nil,"OVERLAY","GameFontNormal")
            nameLbl:SetPoint("LEFT", row,"LEFT", 8, 0)
            nameLbl:SetTextColor(piT.text[1],piT.text[2],piT.text[3],1)
            nameLbl:SetText(name)
            -- Load on click
            local loadBtn = CreateFrame("Button", nil, row)
            loadBtn:SetSize(50, 18) ; loadBtn:SetPoint("RIGHT", row,"RIGHT", -36, 0)
            local lbBg = loadBtn:CreateTexture(nil,"BACKGROUND") ; lbBg:SetAllPoints()
            lbBg:SetColorTexture(piT.accentDim[1],piT.accentDim[2],piT.accentDim[3],1)
            local lbLbl = loadBtn:CreateFontString(nil,"OVERLAY","GameFontNormal")
            lbLbl:SetAllPoints() ; lbLbl:SetJustifyH("CENTER") ; lbLbl:SetText("Load")
            lbLbl:SetTextColor(piT.text[1],piT.text[2],piT.text[3],1)
            loadBtn:SetScript("OnClick", function() MonkBar:LoadProfile(name) end)
            loadBtn:SetScript("OnEnter", function() lbBg:SetColorTexture(piT.accent[1],piT.accent[2],piT.accent[3],1) end)
            loadBtn:SetScript("OnLeave", function() lbBg:SetColorTexture(piT.accentDim[1],piT.accentDim[2],piT.accentDim[3],1) end)
            -- Delete on click
            local delBtn = CreateFrame("Button", nil, row)
            delBtn:SetSize(28, 18) ; delBtn:SetPoint("RIGHT", row,"RIGHT", -4, 0)
            local dbBg = delBtn:CreateTexture(nil,"BACKGROUND") ; dbBg:SetAllPoints()
            dbBg:SetColorTexture(piT.red[1],piT.red[2],piT.red[3],0.7)
            local dbLbl = delBtn:CreateFontString(nil,"OVERLAY","GameFontNormal")
            dbLbl:SetAllPoints() ; dbLbl:SetJustifyH("CENTER") ; dbLbl:SetText("X")
            dbLbl:SetTextColor(1,1,1,1)
            delBtn:SetScript("OnClick", function() MonkBar:DeleteProfile(name) ; SP:RefreshProfileList() end)
            delBtn:SetScript("OnEnter", function() dbBg:SetColorTexture(1,0.3,0.3,1) end)
            delBtn:SetScript("OnLeave", function() dbBg:SetColorTexture(piT.red[1],piT.red[2],piT.red[3],0.7) end)
            oy = oy - 26
        end
        profileListFrame:SetHeight(math.max(10, -oy))
    end

    SP:RefreshProfileList()
    py = py - 10  -- will be filled by list dynamically

    -- ── IMPORT / EXPORT ──────────────────────────────────────
    W:Divider(f, px, py-100, PANEL_W-CONTENT_PAD*2) ; py = py - 120

    W:SectionHeader(f, "Import / Export", px, py) ; py = py - 22

    -- Shared multiline-ish EditBox for the string
    local ioBox = CreateFrame("EditBox", nil, f)
    ioBox:SetSize(PANEL_W-56, 44)
    ioBox:SetPoint("TOPLEFT", f,"TOPLEFT", px, py)
    ioBox:SetAutoFocus(false) ; ioBox:SetMultiLine(false) ; ioBox:SetMaxLetters(0)
    ioBox:SetFontObject("GameFontNormal") ; ioBox:SetTextInsets(6,6,4,4)
    local ioBg = ioBox:CreateTexture(nil,"BACKGROUND") ; ioBg:SetAllPoints()
    ioBg:SetColorTexture(piT.bgInput[1],piT.bgInput[2],piT.bgInput[3],1)
    W:ApplyBorder(ioBox, piT.border[1],piT.border[2],piT.border[3],1,1)
    ioBox:SetScript("OnEditFocusGained", function()
        if ioBox.borderTextures then
            for _,bt in pairs(ioBox.borderTextures) do bt:SetColorTexture(piT.accent[1],piT.accent[2],piT.accent[3],1) end
        end
    end)
    ioBox:SetScript("OnEditFocusLost", function()
        if ioBox.borderTextures then
            for _,bt in pairs(ioBox.borderTextures) do bt:SetColorTexture(piT.border[1],piT.border[2],piT.border[3],1) end
        end
    end)
    ioBox:SetScript("OnEnterPressed", function(self) self:ClearFocus() end)
    py = py - 52

    W:Button(f,"Export Current", px, py, 130, 22, function()
        ioBox:SetText(MonkBar:ExportProfile())
        ioBox:SetFocus()
        ioBox:HighlightText()
    end)

    W:Button(f,"Import from Box", px+138, py, 130, 22, function()
        local str = ioBox:GetText()
        if str and str ~= "" then
            MonkBar:ImportProfile(str)
            SP:RefreshProfileList()
        end
    end)
    py = py - 36

    W:Divider(f, px, py+8, PANEL_W-CONTENT_PAD*2) ; py = py - 18

    W:SectionHeader(f, "Reset", px, py) ; py = py - 22

    W:Button(f,"Restore All Defaults", px, py, 150, 22, function()
        wipe(MonkBarDB)
        for k,v in pairs(MonkBar.defaults) do
            if type(v)=="table" then MonkBarDB[k]=CopyTable(v) else MonkBarDB[k]=v end
        end
        MonkBar.db = MonkBarDB
        MonkBar_Windwalker:FullRebuild()
        MonkBar_Brewmaster:FullRebuild()
        print("|cff9b8dc4MonkBar|r settings restored to defaults.")
    end)
    py = py - 36
    f:SetHeight(math.abs(py) + 200)
end

-- ============================================================
-- Toggle panel
-- ============================================================
function SP:Toggle()
    if panel:IsShown() then
        panel:Hide()
    else
        if MonkBar.currentSpec == MonkBar.SPEC_WINDWALKER then self:ShowTab("ww")
        elseif MonkBar.currentSpec == MonkBar.SPEC_BREWMASTER then self:ShowTab("bm") end
        panel:Show()
    end
end
