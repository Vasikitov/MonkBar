--[[
    MonkBar - Brewmaster Module
    Stagger displayed as a smooth animated gradient bar with draggable % text.
    Color gradient goes from start (low stagger) to end (high stagger).
]]

MonkBar_Brewmaster = {}
local BM = MonkBar_Brewmaster
local MB = MonkBar

local barFrame  = nil   -- global: MonkBarBM_Bar
local textFrame = nil   -- global: MonkBarBM_Text
local fillBar   = nil
local staggerLabel = nil
local built     = false

-- Animation state
local currentFill = 0
local targetFill  = 0
local ticker      = nil
local LERP_SPEED  = 6  -- higher = snappier (units per second * dt)

-- ============================================================
-- Smooth lerp tick (~60fps via C_Timer)
-- ============================================================
local function OnTick(dt)
    if not fillBar then return end
    local db = MB.db

    local diff = targetFill - currentFill
    if math.abs(diff) < 0.0005 then
        currentFill = targetFill
    else
        currentFill = currentFill + diff * math.min(1, LERP_SPEED * (dt or 0.016))
    end

    local fillW = math.max(1, currentFill * db.barWidth)
    fillBar:SetWidth(fillW)

    -- Gradient color along fill
    local r, g, b = MB:GetGradientColor(currentFill,
        db.bm.colorStartR, db.bm.colorStartG, db.bm.colorStartB,
        db.bm.colorEndR,   db.bm.colorEndG,   db.bm.colorEndB)
    fillBar:SetColorTexture(r, g, b, 1.0)
end

-- ============================================================
-- Build
-- ============================================================
function BM:Build()
    if built then return end
    built = true

    local db = MB.db

    -- ---- Bar frame ----
    barFrame = CreateFrame("Frame", "MonkBarBM_Bar", UIParent)
    barFrame:SetFrameStrata("MEDIUM")
    barFrame:SetClampedToScreen(true)
    barFrame.locked = db.barLocked
    MB:MakeDraggable(barFrame, function(f)
        local _, _, _, x, y = f:GetPoint()
        db.barX, db.barY = x, y
    end)

    -- Background
    local bg = barFrame:CreateTexture(nil, "BACKGROUND")
    bg:SetAllPoints()
    bg:SetColorTexture(0.05, 0.05, 0.07, 0.9)
    barFrame.bg = bg

    -- Fill bar
    fillBar = barFrame:CreateTexture(nil, "ARTWORK")
    fillBar:SetPoint("LEFT", barFrame, "LEFT", 0, 0)
    fillBar:SetColorTexture(
        db.bm.colorStartR, db.bm.colorStartG, db.bm.colorStartB, 1.0)

    -- Shine highlight
    local shine = barFrame:CreateTexture(nil, "OVERLAY")
    shine:SetPoint("TOPLEFT",  barFrame, "TOPLEFT",  0, 0)
    shine:SetPoint("TOPRIGHT", barFrame, "TOPRIGHT", 0, 0)
    shine:SetColorTexture(1, 1, 1, 0.07)

    -- 4-sided border (thickness/color configurable)
    barFrame.borders = {}
    local borderSides = {
        T = {"TOPLEFT","TOPRIGHT","TOPLEFT","TOPRIGHT"},
        B = {"BOTTOMLEFT","BOTTOMRIGHT","BOTTOMLEFT","BOTTOMRIGHT"},
        L = {"TOPLEFT","BOTTOMLEFT","TOPLEFT","BOTTOMLEFT"},
        R = {"TOPRIGHT","BOTTOMRIGHT","TOPRIGHT","BOTTOMRIGHT"},
    }
    for side, pts in pairs(borderSides) do
        local t = barFrame:CreateTexture(nil, "OVERLAY")
        t:SetPoint(pts[1], barFrame, pts[3], 0, 0)
        t:SetPoint(pts[2], barFrame, pts[4], 0, 0)
        barFrame.borders[side] = t
    end
    self:UpdateBorders()

    -- ---- Text frame ----
    textFrame = CreateFrame("Frame", "MonkBarBM_Text", UIParent)
    textFrame:SetFrameStrata("HIGH")
    textFrame:SetClampedToScreen(true)
    textFrame.locked = db.textLocked
    MB:MakeDraggable(textFrame, function(f)
        local _, _, _, x, y = f:GetPoint()
        db.textX, db.textY = x, y
    end)

    staggerLabel = textFrame:CreateFontString(nil, "OVERLAY", "GameFontNormalLarge")
    staggerLabel:SetPoint("CENTER", textFrame, "CENTER", 0, 0)
    staggerLabel:SetJustifyH("CENTER")
    staggerLabel:SetJustifyV("MIDDLE")
    -- No SetAllPoints — let it size freely so "103.4%" never truncates

    self:Resize()
    self:UpdateText()

    -- Animation ticker
    local lastTime = 0
    ticker = C_Timer.NewTicker(0.016, function()
        local now = GetTime()
        local dt  = now - lastTime
        lastTime  = now
        OnTick(dt)
    end)

    barFrame:Hide()
    textFrame:Hide()

    -- Events
    local ev = CreateFrame("Frame")
    ev:RegisterUnitEvent("UNIT_AURA",   "player")
    ev:RegisterUnitEvent("UNIT_HEALTH", "player")
    ev:SetScript("OnEvent", function()
        BM:UpdateStagger()
    end)
end

-- ============================================================
-- Resize
-- ============================================================
function BM:Resize()
    local db = MB.db
    barFrame:SetSize(db.barWidth, db.barHeight)
    barFrame:SetPoint("CENTER", UIParent, "CENTER", db.barX, db.barY)
    fillBar:SetHeight(db.barHeight)
    fillBar:SetWidth(math.max(1, currentFill * db.barWidth))

    -- Give textFrame enough room for "103.4%" at any font size
    textFrame:SetSize(120, 32)
    textFrame:SetPoint("CENTER", UIParent, "CENTER", db.textX, db.textY)
end

-- ============================================================
-- Move text frame (called from slider)
-- ============================================================
function BM:MoveText()
    if not textFrame then return end
    local db = MB.db
    textFrame:ClearAllPoints()
    textFrame:SetPoint("CENTER", UIParent, "CENTER", db.textX, db.textY)
end

-- ============================================================
-- UpdateBorders — called from settings sliders
-- ============================================================
function BM:UpdateBorders()
    if not barFrame or not barFrame.borders then return end
    local db = MB.db
    local bt = db.bm.borderThickness
    local r, g, b, a = db.bm.borderR, db.bm.borderG, db.bm.borderB, db.bm.borderA
    local borders = barFrame.borders
    if bt <= 0 then
        for _, t in pairs(borders) do t:Hide() end
        return
    end
    for _, t in pairs(borders) do t:Show() ; t:SetColorTexture(r, g, b, a) end
    borders.T:SetHeight(bt) ; borders.B:SetHeight(bt)
    borders.L:SetWidth(bt)  ; borders.R:SetWidth(bt)
end

-- ============================================================
-- UpdateColors
-- ============================================================
function BM:UpdateColors()
    -- Will take effect on next tick automatically
end

-- ============================================================
-- Update stagger value
-- ============================================================
function BM:UpdateStagger()
    if not barFrame or not barFrame:IsShown() then return end
    local stagger = UnitStagger("player") or 0
    local maxHP   = UnitHealthMax("player") or 1
    local pct     = math.min(stagger / maxHP, 1.0)
    targetFill    = pct

    -- Format: actual stagger as % of max HP (user-requested format)
    staggerLabel:SetText(string.format("%.1f%%", (stagger / maxHP) * 100))

    -- Text color follows gradient
    local db = MB.db
    local r, g, b = MB:GetGradientColor(pct,
        db.bm.colorStartR, db.bm.colorStartG, db.bm.colorStartB,
        db.bm.colorEndR,   db.bm.colorEndG,   db.bm.colorEndB)
    staggerLabel:SetTextColor(r, g, b, db.textColorA)
end

-- ============================================================
-- Update text style
-- ============================================================
function BM:UpdateText()
    if not staggerLabel then return end
    local db = MB.db
    local font = LibStub and LibStub("LibSharedMedia-3.0", true) and
        LibStub("LibSharedMedia-3.0"):Fetch("font", "Friz Quadrata TT") or
        "Fonts\\FRIZQT__.TTF"
    staggerLabel:SetFont(font, db.textSize, db.textOutline)
    staggerLabel:SetTextColor(db.textColorR, db.textColorG, db.textColorB, db.textColorA)
end

-- ============================================================
-- Reset positions
-- ============================================================
function BM:ResetPositions()
    local db = MB.db
    db.barX, db.barY   = 0, -220
    db.textX, db.textY = 0, -250
    barFrame:ClearAllPoints()
    barFrame:SetPoint("CENTER", UIParent, "CENTER", db.barX, db.barY)
    textFrame:ClearAllPoints()
    textFrame:SetPoint("CENTER", UIParent, "CENTER", db.textX, db.textY)
end

-- ============================================================
-- Full rebuild
-- ============================================================
function BM:FullRebuild()
    if barFrame then
        barFrame:Hide()
        barFrame:ClearAllPoints()
        textFrame:Hide()
        textFrame:ClearAllPoints()
        if ticker then ticker:Cancel() end
        ticker = nil
    end
    built     = false
    currentFill = 0
    targetFill  = 0
    self:Build()
    if MB.currentSpec == MB.SPEC_BREWMASTER then
        self:Activate()
    end
end

-- ============================================================
-- Activate / Deactivate
-- ============================================================
function BM:Activate()
    if not built then self:Build() end
    barFrame:Show()
    textFrame:Show()
    self:UpdateStagger()
    MB.UpdateCombatFade()
end

function BM:Deactivate()
    if barFrame then
        barFrame:Hide()
        textFrame:Hide()
    end
end
