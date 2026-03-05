--[[
    MonkBar - Windwalker Module
    6 Chi segments with gradient, configurable borders, and texture overlays.
]]

MonkBar_Windwalker = {}
local WW = MonkBar_Windwalker
local MB = MonkBar

local MAX_CHI        = 6
local segments       = {}
local barFrame       = nil   -- global: MonkBarWW_Bar
local textFrame      = nil   -- global: MonkBarWW_Text
local chiLabel       = nil
local built          = false
local INACTIVE_ALPHA = 0.18

-- ============================================================
-- Gradient color per segment
-- ============================================================
local function SegmentColor(i, db)
    local pct = MAX_CHI > 1 and ((i-1)/(MAX_CHI-1)) or 0
    return MB:GetGradientColor(pct,
        db.ww.colorStartR, db.ww.colorStartG, db.ww.colorStartB,
        db.ww.colorEndR,   db.ww.colorEndG,   db.ww.colorEndB)
end

-- ============================================================
-- Set segment active/inactive
-- ============================================================
local function SetSegmentActive(seg, active, r, g, b)
    if active then
        seg.fill:SetColorTexture(r, g, b, 1.0)
        seg.shine:Show()
        if seg.darkOverlay then seg.darkOverlay:Hide() end
    else
        seg.fill:SetColorTexture(r, g, b, 1.0)  -- keep full color under overlay
        seg.shine:Hide()
        if seg.darkOverlay then seg.darkOverlay:Show() end
    end
end

-- ============================================================
-- Apply texture to a segment fill
-- ============================================================
local function ApplyTexture(seg, db)
    local entry = MB.TEXTURES[db.ww.textureIndex or 1]
    if not entry then return end
    if entry.path then
        seg.fill:SetTexture(entry.path)
        seg.fill:SetTexCoord(0, 1, 0, 1)
        seg.fill:SetAlpha(1)
        -- Shine looks good with textures
        seg.shine:SetColorTexture(1, 1, 1, 0.08)
    else
        -- Flat — pure solid color, no texture, no shine line
        seg.fill:SetTexture(nil)
        seg.fill:SetAlpha(1)
        -- Hide shine completely on flat mode (it caused the mid-bar line)
        seg.shine:SetColorTexture(0, 0, 0, 0)
    end
end

-- ============================================================
-- Apply border thickness/color to a segment
-- ============================================================
local function ApplySegmentBorder(seg, thickness, r, g, b, a)
    if not seg.borders then return end
    if thickness <= 0 then
        for _, bt in pairs(seg.borders) do bt:Hide() end
        return
    end
    for _, bt in pairs(seg.borders) do bt:Show() end

    seg.borders.T:SetHeight(thickness)
    seg.borders.B:SetHeight(thickness)
    seg.borders.L:SetWidth(thickness)
    seg.borders.R:SetWidth(thickness)

    for _, bt in pairs(seg.borders) do
        bt:SetColorTexture(r, g, b, a)
    end
end

-- ============================================================
-- Build
-- ============================================================
function WW:Build()
    if built then return end
    built = true

    local db = MB.db

    barFrame = CreateFrame("Frame","MonkBarWW_Bar", UIParent)
    barFrame:SetFrameStrata("MEDIUM")
    barFrame:SetClampedToScreen(true)
    barFrame.locked = db.barLocked
    MB:MakeDraggable(barFrame, function(f)
        local _,_,_,x,y = f:GetPoint()
        db.barX, db.barY = x, y
    end)

    textFrame = CreateFrame("Frame","MonkBarWW_Text", UIParent)
    textFrame:SetFrameStrata("HIGH")
    textFrame:SetClampedToScreen(true)
    textFrame.locked = db.textLocked
    MB:MakeDraggable(textFrame, function(f)
        local _,_,_,x,y = f:GetPoint()
        db.textX, db.textY = x, y
    end)

    chiLabel = textFrame:CreateFontString(nil,"OVERLAY","GameFontNormalLarge")
    chiLabel:SetPoint("CENTER", textFrame, "CENTER", 0, 0)
    chiLabel:SetJustifyH("CENTER")
    chiLabel:SetJustifyV("MIDDLE")
    -- No SetAllPoints — label sizes to its text content freely

    self:Resize()
    self:UpdateText()

    barFrame:Hide()
    textFrame:Hide()

    local ev = CreateFrame("Frame")
    ev:RegisterUnitEvent("UNIT_POWER_FREQUENT","player")
    ev:RegisterUnitEvent("UNIT_MAXPOWER","player")
    ev:SetScript("OnEvent", function() WW:UpdateChi() end)
end

-- ============================================================
-- Resize / rebuild segments
-- ============================================================
function WW:Resize()
    local db     = MB.db
    local totalW = db.barWidth
    local h      = db.barHeight
    local sp     = db.ww.segmentSpacing
    local segW   = (totalW - sp*(MAX_CHI-1)) / MAX_CHI
    local bt     = db.ww.borderThickness

    barFrame:SetSize(totalW, h)
    barFrame:SetPoint("CENTER", UIParent,"CENTER", db.barX, db.barY)
    textFrame:SetSize(120, 36)
    textFrame:SetPoint("CENTER", UIParent,"CENTER", db.textX, db.textY)

    -- Destroy old segments
    for i = 1, #segments do segments[i]:Hide() end
    segments = {}

    for i = 1, MAX_CHI do
        local seg = CreateFrame("Frame", nil, barFrame)
        seg:SetSize(segW, h)
        seg:SetPoint("LEFT", barFrame,"LEFT", (i-1)*(segW+sp), 0)

        -- Background
        local bg = seg:CreateTexture(nil,"BACKGROUND")
        bg:SetAllPoints()
        bg:SetColorTexture(0.05, 0.05, 0.07, 0.9)

        -- Fill (color + optional texture)
        local fill = seg:CreateTexture(nil,"ARTWORK")
        fill:SetAllPoints()
        seg.fill = fill

        -- Shine highlight
        local shine = seg:CreateTexture(nil,"OVERLAY")
        shine:SetPoint("TOPLEFT",  seg,"TOPLEFT",  0, 0)
        shine:SetPoint("TOPRIGHT", seg,"TOPRIGHT", 0, 0)
        shine:SetHeight(math.max(2, h*0.3))
        shine:SetColorTexture(1, 1, 1, 0.08)
        shine:Hide()
        seg.shine = shine

        -- Dark overlay shown on INACTIVE segments (covers fill with near-black)
        local darkOverlay = seg:CreateTexture(nil,"OVERLAY")
        darkOverlay:SetAllPoints()
        darkOverlay:SetColorTexture(0, 0, 0, 0.72)
        darkOverlay:Hide()
        seg.darkOverlay = darkOverlay

        -- (glow handled via segment borders, no extra frames needed)

        -- Borders (4 separate textures so thickness works on all sides)
        seg.borders = {}

        seg.borders.T = seg:CreateTexture(nil,"OVERLAY")
        seg.borders.T:SetPoint("TOPLEFT",  seg,"TOPLEFT",  0, 0)
        seg.borders.T:SetPoint("TOPRIGHT", seg,"TOPRIGHT", 0, 0)

        seg.borders.B = seg:CreateTexture(nil,"OVERLAY")
        seg.borders.B:SetPoint("BOTTOMLEFT",  seg,"BOTTOMLEFT",  0, 0)
        seg.borders.B:SetPoint("BOTTOMRIGHT", seg,"BOTTOMRIGHT", 0, 0)

        seg.borders.L = seg:CreateTexture(nil,"OVERLAY")
        seg.borders.L:SetPoint("TOPLEFT",    seg,"TOPLEFT",    0, 0)
        seg.borders.L:SetPoint("BOTTOMLEFT", seg,"BOTTOMLEFT", 0, 0)

        seg.borders.R = seg:CreateTexture(nil,"OVERLAY")
        seg.borders.R:SetPoint("TOPRIGHT",    seg,"TOPRIGHT",    0, 0)
        seg.borders.R:SetPoint("BOTTOMRIGHT", seg,"BOTTOMRIGHT", 0, 0)

        segments[i] = seg

        -- Apply texture & border
        ApplyTexture(seg, db)
        ApplySegmentBorder(seg, bt, db.ww.borderR, db.ww.borderG, db.ww.borderB, db.ww.borderA)
    end

    self:UpdateChi()
end

-- ============================================================
-- UpdateBorders — called from settings slider
-- ============================================================
function WW:UpdateBorders()
    local db = MB.db
    for i = 1, #segments do
        ApplySegmentBorder(segments[i], db.ww.borderThickness,
            db.ww.borderR, db.ww.borderG, db.ww.borderB, db.ww.borderA)
    end
end

-- ============================================================
-- UpdateGlow — white border on active segments, zero overhead
-- ============================================================
function WW:UpdateGlow()
    local db  = MB.db
    local chi = UnitPower("player", Enum.PowerType.Chi) or 0
    for i = 1, MAX_CHI do
        local seg = segments[i]
        if seg and seg.borders then
            if db.ww.glowEnabled ~= false and i <= chi then
                -- Active: white border, slightly thicker than normal
                local bt = math.max(db.ww.borderThickness, 2)
                for _, t in pairs(seg.borders) do t:Show() end
                seg.borders.T:SetHeight(bt) ; seg.borders.B:SetHeight(bt)
                seg.borders.L:SetWidth(bt)  ; seg.borders.R:SetWidth(bt)
                for _, t in pairs(seg.borders) do
                    t:SetColorTexture(1, 1, 1, db.ww.glowAlpha)
                end
            else
                -- Inactive: restore normal border color
                ApplySegmentBorder(seg, db.ww.borderThickness,
                    db.ww.borderR, db.ww.borderG, db.ww.borderB, db.ww.borderA)
            end
        end
    end
end

-- ============================================================
-- UpdateTexture — called from texture picker
-- ============================================================
function WW:UpdateTexture()
    local db = MB.db
    local chi = UnitPower("player", Enum.PowerType.Chi) or 0
    for i = 1, #segments do
        ApplyTexture(segments[i], db)
        local r, g, b = SegmentColor(i, db)
        local active = i <= chi
        if MB.TEXTURES[db.ww.textureIndex or 1].path then
            segments[i].fill:SetVertexColor(r, g, b, 1.0)
            segments[i].shine:SetShown(active)
            if segments[i].darkOverlay then segments[i].darkOverlay:SetShown(not active) end
        else
            SetSegmentActive(segments[i], active, r, g, b)
        end
    end
end

-- ============================================================
-- UpdateColors
-- ============================================================
function WW:UpdateColors()
    if not barFrame then return end
    local chi = UnitPower("player", Enum.PowerType.Chi) or 0
    local db  = MB.db
    for i = 1, #segments do
        local r, g, b = SegmentColor(i, db)
        local active = i <= chi
        if MB.TEXTURES[db.ww.textureIndex or 1].path then
            segments[i].fill:SetVertexColor(r, g, b, 1.0)
            segments[i].shine:SetShown(active)
            if segments[i].darkOverlay then segments[i].darkOverlay:SetShown(not active) end
        else
            SetSegmentActive(segments[i], active, r, g, b)
        end
    end
end

-- ============================================================
-- UpdateChi
-- ============================================================
function WW:UpdateChi()
    if not barFrame or not barFrame:IsShown() then return end
    local chi = UnitPower("player", Enum.PowerType.Chi) or 0
    local db  = MB.db
    local hasTexture = MB.TEXTURES[db.ww.textureIndex or 1].path ~= nil

    for i = 1, MAX_CHI do
        if segments[i] then
            local r, g, b = SegmentColor(i, db)
            if hasTexture then
                local active = i <= chi
                segments[i].fill:SetVertexColor(r, g, b, 1.0)
                if active then
                    segments[i].shine:Show()
                    if segments[i].darkOverlay then segments[i].darkOverlay:Hide() end
                else
                    segments[i].shine:Hide()
                    if segments[i].darkOverlay then segments[i].darkOverlay:Show() end
                end
            else
                SetSegmentActive(segments[i], i <= chi, r, g, b)
            end
        end
    end
    if db.ww.chiFormat == "fraction" then
        local maxChi = UnitPowerMax("player", Enum.PowerType.Chi) or MAX_CHI
        chiLabel:SetText(chi .. "/" .. maxChi)
    else
        chiLabel:SetText(tostring(chi))
    end
    -- Refresh glow whenever chi changes
    WW:UpdateGlow()
end

-- ============================================================
-- UpdateText
-- ============================================================
function WW:UpdateText()
    if not chiLabel then return end
    local db = MB.db
    chiLabel:SetFont("Fonts\\FRIZQT__.TTF", db.textSize, db.textOutline)
    chiLabel:SetTextColor(db.textColorR, db.textColorG, db.textColorB, db.textColorA)
end

-- ============================================================
-- MoveText
-- ============================================================
function WW:MoveText()
    if not textFrame then return end
    local db = MB.db
    textFrame:ClearAllPoints()
    textFrame:SetPoint("CENTER", UIParent,"CENTER", db.textX, db.textY)
end

-- ============================================================
-- ResetPositions
-- ============================================================
function WW:ResetPositions()
    local db = MB.db
    db.barX, db.barY   = 0, -220
    db.textX, db.textY = 0, -250
    barFrame:ClearAllPoints()
    barFrame:SetPoint("CENTER", UIParent,"CENTER", 0, -220)
    textFrame:ClearAllPoints()
    textFrame:SetPoint("CENTER", UIParent,"CENTER", 0, -250)
end

-- ============================================================
-- FullRebuild
-- ============================================================
function WW:FullRebuild()
    if barFrame then
        barFrame:Hide() ; barFrame:ClearAllPoints()
        textFrame:Hide() ; textFrame:ClearAllPoints()
            segments = {}
    end
    built = false
    self:Build()
    if MB.currentSpec == MB.SPEC_WINDWALKER then self:Activate() end
end

-- ============================================================
-- Activate / Deactivate
-- ============================================================
function WW:Activate()
    if not built then self:Build() end
    barFrame:Show() ; textFrame:Show()
    self:UpdateChi()
    self:UpdateGlow()
    MB.UpdateCombatFade()
end

function WW:Deactivate()
    if barFrame then barFrame:Hide() ; textFrame:Hide() end
end

-- ============================================================
-- Debug command: /mbglow
-- ============================================================
SLASH_MBGLOW1 = "/mbglow"
SlashCmdList["MBGLOW"] = function()
    local db = MonkBar.db
    print("=== MonkBar Glow Debug ===")
    print("glowEnabled:", db.ww.glowEnabled, "type:", type(db.ww.glowEnabled))
    print("glowAlpha:", db.ww.glowAlpha)
    print("glowContainer exists:", glowContainer ~= nil)
    if glowContainer then
        print("glowContainer shown:", glowContainer:IsShown())
        print("glowContainer strata:", glowContainer:GetFrameStrata())
        print("glowContainer level:", glowContainer:GetFrameLevel())
        local x, y = glowContainer:GetCenter()
        print("glowContainer center:", x, y)
    end
    local chi = UnitPower("player", Enum.PowerType.Chi) or 0
    print("current chi:", chi)
    for i = 1, 6 do
        local seg = segments[i]
        if seg then
            local gt = seg.glowTex
            print(string.format("  seg[%d] glowActive=%s glowTex=%s shown=%s cx,cy=%s,%s",
                i,
                tostring(seg.glowActive),
                tostring(gt ~= nil),
                gt and tostring(gt:IsShown()) or "n/a",
                gt and tostring(select(1, seg:GetCenter())) or "?",
                gt and tostring(select(2, seg:GetCenter())) or "?"
            ))
        end
    end
    print("glowTicker running:", glowTicker ~= nil)
end
