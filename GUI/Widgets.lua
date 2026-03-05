--[[
    MonkBar GUI — Widget Library
    Pure CreateFrame(). Zero WoW UI templates anywhere.
]]

MonkBar_Widgets = {}
local W = MonkBar_Widgets

-- ============================================================
-- Theme
-- ============================================================
W.theme = {
    bg          = { 0.08, 0.08, 0.10, 0.97 },
    bgPanel     = { 0.11, 0.11, 0.14, 1.00 },
    bgInput     = { 0.06, 0.06, 0.08, 1.00 },
    accent      = { 0.55, 0.45, 0.85, 1.00 },
    accentDim   = { 0.30, 0.24, 0.50, 1.00 },
    border      = { 0.20, 0.20, 0.25, 1.00 },
    borderLight = { 0.35, 0.30, 0.55, 1.00 },
    text        = { 0.90, 0.90, 0.95, 1.00 },
    textDim     = { 0.55, 0.55, 0.60, 1.00 },
    textAccent  = { 0.75, 0.65, 1.00, 1.00 },
    tabInactive = { 0.15, 0.15, 0.18, 1.00 },
    sliderFill  = { 0.55, 0.45, 0.85, 1.00 },
    sliderBg    = { 0.15, 0.15, 0.20, 1.00 },
    scrollBar   = { 0.08, 0.07, 0.12, 1.00 },
    scrollThumb = { 0.38, 0.30, 0.58, 1.00 },
    red         = { 0.85, 0.25, 0.25, 1.00 },
}
local T = W.theme

-- ============================================================
-- ApplyBorder — 4 texture lines around a frame
-- ============================================================
function W:ApplyBorder(frame, r, g, b, a, size)
    r, g, b, a = r or T.border[1], g or T.border[2], b or T.border[3], a or 1
    size = size or 1
    if not frame.borderTextures then
        frame.borderTextures = {}
        for _, s in ipairs({"TOP","BOTTOM","LEFT","RIGHT"}) do
            frame.borderTextures[s] = frame:CreateTexture(nil, "OVERLAY")
        end
    end
    local bt = frame.borderTextures
    bt.TOP:SetPoint("TOPLEFT",       frame,"TOPLEFT",      0, 0)
    bt.TOP:SetPoint("TOPRIGHT",      frame,"TOPRIGHT",     0, 0)
    bt.TOP:SetHeight(size)    ; bt.TOP:SetColorTexture(r,g,b,a)

    bt.BOTTOM:SetPoint("BOTTOMLEFT", frame,"BOTTOMLEFT",   0, 0)
    bt.BOTTOM:SetPoint("BOTTOMRIGHT",frame,"BOTTOMRIGHT",  0, 0)
    bt.BOTTOM:SetHeight(size) ; bt.BOTTOM:SetColorTexture(r,g,b,a)

    bt.LEFT:SetPoint("TOPLEFT",      frame,"TOPLEFT",      0, 0)
    bt.LEFT:SetPoint("BOTTOMLEFT",   frame,"BOTTOMLEFT",   0, 0)
    bt.LEFT:SetWidth(size)    ; bt.LEFT:SetColorTexture(r,g,b,a)

    bt.RIGHT:SetPoint("TOPRIGHT",    frame,"TOPRIGHT",     0, 0)
    bt.RIGHT:SetPoint("BOTTOMRIGHT", frame,"BOTTOMRIGHT",  0, 0)
    bt.RIGHT:SetWidth(size)   ; bt.RIGHT:SetColorTexture(r,g,b,a)
end

-- ============================================================
-- Section header with accent line
-- ============================================================
function W:SectionHeader(parent, text, x, y)
    local fs = parent:CreateFontString(nil,"OVERLAY","GameFontNormal")
    fs:SetPoint("TOPLEFT", parent,"TOPLEFT", x, y)
    fs:SetText(text)
    fs:SetTextColor(T.textAccent[1], T.textAccent[2], T.textAccent[3], 1)
    local line = parent:CreateTexture(nil,"ARTWORK")
    line:SetPoint("LEFT",  fs,     "RIGHT",  6,   0)
    line:SetPoint("RIGHT", parent, "RIGHT", -10,  0)
    line:SetHeight(1)
    line:SetColorTexture(T.accentDim[1], T.accentDim[2], T.accentDim[3], 0.5)
    return fs
end

-- ============================================================
-- Divider
-- ============================================================
function W:Divider(parent, x, y, width)
    local line = parent:CreateTexture(nil,"ARTWORK")
    line:SetPoint("TOPLEFT", parent,"TOPLEFT", x, y)
    line:SetSize(width, 1)
    line:SetColorTexture(T.border[1], T.border[2], T.border[3], 0.8)
    return line
end

-- ============================================================
-- SLIDER  (draggable thumb + dark numeric input)
-- ============================================================
function W:Slider(parent, label, x, y, width, minVal, maxVal, step, getValue, setValue)
    local TRACK_H = 8
    local THUMB_W = 14
    local THUMB_H = 22
    local INPUT_W = 48
    local INPUT_H = 20
    local TRACK_W = width - INPUT_W - 10

    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(width, 46)
    container:SetPoint("TOPLEFT", parent,"TOPLEFT", x, y)

    -- Label
    local lbl = container:CreateFontString(nil,"OVERLAY","GameFontNormal")
    lbl:SetPoint("TOPLEFT", container,"TOPLEFT", 0, 0)
    lbl:SetTextColor(T.textDim[1], T.textDim[2], T.textDim[3], 1)
    lbl:SetText(label)

    -- Track background
    local trackBg = container:CreateTexture(nil,"BACKGROUND")
    trackBg:SetSize(TRACK_W, TRACK_H)
    trackBg:SetPoint("BOTTOMLEFT", container,"BOTTOMLEFT", 0, (THUMB_H-TRACK_H)/2)
    trackBg:SetColorTexture(T.sliderBg[1], T.sliderBg[2], T.sliderBg[3], 1)

    -- Track fill
    local trackFill = container:CreateTexture(nil,"ARTWORK")
    trackFill:SetPoint("LEFT", trackBg,"LEFT", 0, 0)
    trackFill:SetHeight(TRACK_H)
    trackFill:SetColorTexture(T.sliderFill[1], T.sliderFill[2], T.sliderFill[3], 1)
    trackFill:SetWidth(1)

    -- Thumb (plain Frame-based button — NOT a WoW Slider widget)
    local thumb = CreateFrame("Button", nil, container)
    thumb:SetSize(THUMB_W, THUMB_H)
    thumb:SetFrameLevel(container:GetFrameLevel() + 3)
    thumb:EnableMouse(true)
    local thumbBg = thumb:CreateTexture(nil,"ARTWORK")
    thumbBg:SetAllPoints()
    thumbBg:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 1)
    local thumbShine = thumb:CreateTexture(nil,"OVERLAY")
    thumbShine:SetPoint("TOPLEFT",  thumb,"TOPLEFT",   1, -1)
    thumbShine:SetPoint("TOPRIGHT", thumb,"TOPRIGHT",  -1, -1)
    thumbShine:SetHeight(THUMB_H * 0.4)
    thumbShine:SetColorTexture(1, 1, 1, 0.12)
    thumb:SetScript("OnEnter", function() thumbBg:SetColorTexture(0.72, 0.62, 1.0, 1) end)
    thumb:SetScript("OnLeave", function() thumbBg:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 1) end)

    -- Input box (pure CreateFrame, no InputBoxTemplate)
    local inputBox = CreateFrame("EditBox", nil, container)
    inputBox:SetSize(INPUT_W, INPUT_H)
    inputBox:SetPoint("BOTTOMRIGHT", container,"BOTTOMRIGHT", 0, 0)
    inputBox:SetAutoFocus(false)
    inputBox:SetMaxLetters(8)
    inputBox:SetFontObject("GameFontNormal")
    inputBox:SetTextColor(1.0, 0.698, 0.420, 1)
    inputBox:SetTextInsets(4, 4, 2, 2)
    inputBox:SetJustifyH("CENTER")
    local ibBg = inputBox:CreateTexture(nil,"BACKGROUND")
    ibBg:SetAllPoints()
    ibBg:SetColorTexture(T.bgInput[1], T.bgInput[2], T.bgInput[3], 1)
    W:ApplyBorder(inputBox, T.border[1], T.border[2], T.border[3], 1, 1)
    inputBox:SetScript("OnEditFocusGained", function()
        if inputBox.borderTextures then
            for _, bt in pairs(inputBox.borderTextures) do
                bt:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 1)
            end
        end
    end)
    inputBox:SetScript("OnEditFocusLost", function()
        if inputBox.borderTextures then
            for _, bt in pairs(inputBox.borderTextures) do
                bt:SetColorTexture(T.border[1], T.border[2], T.border[3], 1)
            end
        end
        inputBox:SetTextColor(1.0, 0.698, 0.420, 1)
    end)

    -- Value logic
    local currentVal = getValue()
    local isDragging = false

    local function Clamp(v)
        v = math.max(minVal, math.min(maxVal, v))
        if step > 0 then v = math.floor(v / step + 0.5) * step end
        return v
    end
    local function FormatVal(v)
        return step < 1 and string.format("%.2f", v) or tostring(math.floor(v + 0.5))
    end
    local function ApplyValue(v, skipInput)
        v = Clamp(v) ; currentVal = v ; setValue(v)
        local pct = (maxVal == minVal) and 0 or ((v - minVal) / (maxVal - minVal))
        trackFill:SetWidth(math.max(1, pct * TRACK_W))
        thumb:ClearAllPoints()
        thumb:SetPoint("BOTTOMLEFT", trackBg,"BOTTOMLEFT",
            pct * TRACK_W - THUMB_W / 2, -(THUMB_H - TRACK_H) / 2)
        if not skipInput then inputBox:SetText(FormatVal(v)) end
    end

    -- Drag
    thumb:SetScript("OnMouseDown", function(_, btn) if btn == "LeftButton" then isDragging = true  end end)
    thumb:SetScript("OnMouseUp",   function(_, btn) if btn == "LeftButton" then isDragging = false end end)

    -- Click on track
    local trackHit = CreateFrame("Button", nil, container)
    trackHit:SetPoint("TOPLEFT",     trackBg,"TOPLEFT",      -4,  4)
    trackHit:SetPoint("BOTTOMRIGHT", trackBg,"BOTTOMRIGHT",   4, -4)
    trackHit:SetFrameLevel(container:GetFrameLevel() + 1)
    trackHit:SetScript("OnClick", function()
        local mx = GetCursorPosition() / UIParent:GetEffectiveScale()
        local tl = trackBg:GetLeft() ; if not tl then return end
        ApplyValue(minVal + math.max(0, math.min(1, (mx - tl) / TRACK_W)) * (maxVal - minVal))
    end)

    -- OnUpdate handles drag
    container:SetScript("OnUpdate", function()
        if not isDragging then return end
        local mx = GetCursorPosition() / UIParent:GetEffectiveScale()
        local tl = trackBg:GetLeft() ; if not tl then return end
        ApplyValue(minVal + math.max(0, math.min(1, (mx - tl) / TRACK_W)) * (maxVal - minVal))
    end)

    -- Input commit
    inputBox:SetScript("OnEnterPressed", function(self)
        local v = tonumber(self:GetText())
        if v then ApplyValue(v, true) end
        inputBox:SetText(FormatVal(currentVal))
        self:ClearFocus()
    end)
    inputBox:SetScript("OnEscapePressed", function(self)
        inputBox:SetText(FormatVal(currentVal))
        self:ClearFocus()
    end)

    ApplyValue(currentVal)
    container.SetValue = function(_, v) ApplyValue(v) end
    container.GetValue = function()     return currentVal end
    return container
end

-- ============================================================
-- TEXTURE PICKER — ◄ preview name ►  carousel
-- ============================================================
function W:TexturePicker(parent, label, x, y, width, getIndex, setIndex, textures)
    local ROW_H   = 36
    local ARROW_W = 26
    local PREV_W  = 40
    local PREV_H  = 22

    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(width, ROW_H + 14)
    container:SetPoint("TOPLEFT", parent,"TOPLEFT", x, y)

    local lbl = container:CreateFontString(nil,"OVERLAY","GameFontNormal")
    lbl:SetPoint("TOPLEFT", container,"TOPLEFT", 0, 0)
    lbl:SetTextColor(T.textDim[1], T.textDim[2], T.textDim[3], 1)
    lbl:SetText(label)

    local row = CreateFrame("Frame", nil, container)
    row:SetSize(width, ROW_H)
    row:SetPoint("TOPLEFT", container,"TOPLEFT", 0, -16)
    local rowBg = row:CreateTexture(nil,"BACKGROUND")
    rowBg:SetAllPoints()
    rowBg:SetColorTexture(T.bgInput[1], T.bgInput[2], T.bgInput[3], 1)
    W:ApplyBorder(row, T.border[1], T.border[2], T.border[3], 1, 1)

    -- Arrow factory using reliable WoW directional arrow textures
    local function Arrow(side, texPath)
        local btn = CreateFrame("Button", nil, row)
        btn:SetSize(ARROW_W, ROW_H)
        btn:SetPoint(side, row, side, 0, 0)
        local bg = btn:CreateTexture(nil,"BACKGROUND") ; bg:SetAllPoints()
        bg:SetColorTexture(T.accentDim[1], T.accentDim[2], T.accentDim[3], 0.8)
        local arrow = btn:CreateTexture(nil,"ARTWORK")
        arrow:SetSize(12, 12)
        arrow:SetPoint("CENTER", btn, "CENTER", 0, 0)
        arrow:SetTexture(texPath)
        arrow:SetVertexColor(0.88, 0.80, 1.0, 1)
        btn.bg    = bg
        btn.arrow = arrow
        btn:SetScript("OnEnter", function()
            bg:SetColorTexture(T.accent[1],T.accent[2],T.accent[3],1)
            arrow:SetVertexColor(1,1,1,1)
        end)
        btn:SetScript("OnLeave", function()
            bg:SetColorTexture(T.accentDim[1],T.accentDim[2],T.accentDim[3],0.8)
            arrow:SetVertexColor(0.88,0.80,1.0,1)
        end)
        return btn
    end

    local btnPrev = Arrow("LEFT",  "Interface\Buttons\Arrow-Left-Up")
    local btnNext = Arrow("RIGHT", "Interface\Buttons\Arrow-Right-Up")

    -- Thin dividers beside arrows
    local dL = row:CreateTexture(nil,"OVERLAY") ; dL:SetWidth(1)
    dL:SetPoint("TOPLEFT",    btnPrev,"TOPRIGHT",    0, 0)
    dL:SetPoint("BOTTOMLEFT", btnPrev,"BOTTOMRIGHT", 0, 0)
    dL:SetColorTexture(T.border[1], T.border[2], T.border[3], 1)
    local dR = row:CreateTexture(nil,"OVERLAY") ; dR:SetWidth(1)
    dR:SetPoint("TOPRIGHT",    btnNext,"TOPLEFT",    0, 0)
    dR:SetPoint("BOTTOMRIGHT", btnNext,"BOTTOMLEFT", 0, 0)
    dR:SetColorTexture(T.border[1], T.border[2], T.border[3], 1)

    -- Preview box
    local pf = CreateFrame("Frame", nil, row)
    pf:SetSize(PREV_W, PREV_H) ; pf:SetPoint("LEFT", btnPrev,"RIGHT", 6, 0)
    local pfBg = pf:CreateTexture(nil,"BACKGROUND") ; pfBg:SetAllPoints()
    pfBg:SetColorTexture(0.14, 0.14, 0.18, 1)
    W:ApplyBorder(pf, T.border[1], T.border[2], T.border[3], 0.8, 1)
    local prevTex = pf:CreateTexture(nil,"ARTWORK") ; prevTex:SetAllPoints()

    local nameLbl = row:CreateFontString(nil,"OVERLAY","GameFontNormal")
    nameLbl:SetPoint("LEFT",  pf,     "RIGHT",  8,  0)
    nameLbl:SetPoint("RIGHT", btnNext,"LEFT",  -6,  0)
    nameLbl:SetJustifyH("CENTER")
    nameLbl:SetTextColor(T.text[1], T.text[2], T.text[3], 1)

    local function Refresh()
        local e = textures[getIndex()] ; if not e then return end
        nameLbl:SetText(e.label)
        if e.path then
            prevTex:SetTexture(e.path) ; prevTex:SetAlpha(1)
        else
            prevTex:SetTexture(nil)
            prevTex:SetColorTexture(0.55, 0.45, 0.85, 1)
        end
    end

    btnPrev:SetScript("OnClick", function()
        local i = getIndex() - 1 ; if i < 1 then i = #textures end
        setIndex(i) ; Refresh()
    end)
    btnNext:SetScript("OnClick", function()
        local i = getIndex() + 1 ; if i > #textures then i = 1 end
        setIndex(i) ; Refresh()
    end)

    Refresh()
    container.Refresh = Refresh
    return container
end

-- ============================================================
-- Toggle checkbox
-- ============================================================
function W:Toggle(parent, label, x, y, getValue, setValue)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(260, 20) ; btn:SetPoint("TOPLEFT", parent,"TOPLEFT", x, y)
    local box = CreateFrame("Frame", nil, btn)
    box:SetSize(14, 14) ; box:SetPoint("LEFT", btn,"LEFT", 0, 0)
    local boxBg = box:CreateTexture(nil,"ARTWORK") ; boxBg:SetAllPoints()
    boxBg:SetColorTexture(T.bgInput[1], T.bgInput[2], T.bgInput[3], 1)
    W:ApplyBorder(box, T.border[1], T.border[2], T.border[3], 1, 1)
    local check = box:CreateTexture(nil,"OVERLAY")
    check:SetSize(10, 10) ; check:SetPoint("CENTER", box,"CENTER", 0, 0)
    check:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 1)
    local lbl = btn:CreateFontString(nil,"OVERLAY","GameFontNormal")
    lbl:SetPoint("LEFT", box,"RIGHT", 6, 0)
    lbl:SetTextColor(T.text[1], T.text[2], T.text[3], 1) ; lbl:SetText(label)
    local function Refresh()
        local v = getValue() ; check:SetShown(v)
        boxBg:SetColorTexture(
            v and T.accentDim[1] or T.bgInput[1],
            v and T.accentDim[2] or T.bgInput[2],
            v and T.accentDim[3] or T.bgInput[3], 1)
    end
    btn:SetScript("OnClick", function() setValue(not getValue()) ; Refresh() end)
    Refresh() ; btn.Refresh = Refresh
    return btn
end

-- ============================================================
-- Color swatch
-- ============================================================
function W:ColorSwatch(parent, label, x, y, getR, getG, getB, getA, onChanged)
    local container = CreateFrame("Frame", nil, parent)
    container:SetSize(260, 22) ; container:SetPoint("TOPLEFT", parent,"TOPLEFT", x, y)
    local swatch = CreateFrame("Button", nil, container)
    swatch:SetSize(18, 18) ; swatch:SetPoint("LEFT", container,"LEFT", 0, 0)
    local swTex = swatch:CreateTexture(nil,"ARTWORK") ; swTex:SetAllPoints()
    swTex:SetColorTexture(getR(), getG(), getB(), 1)
    W:ApplyBorder(swatch, T.borderLight[1], T.borderLight[2], T.borderLight[3], 1, 1)
    local lbl = container:CreateFontString(nil,"OVERLAY","GameFontNormal")
    lbl:SetPoint("LEFT", swatch,"RIGHT", 6, 0)
    lbl:SetTextColor(T.text[1], T.text[2], T.text[3], 1) ; lbl:SetText(label)
    local function Ref() swTex:SetColorTexture(getR(), getG(), getB(), 1) end
    swatch:SetScript("OnEnter", function()
        swTex:SetColorTexture(math.min(1,getR()+0.2), math.min(1,getG()+0.2), math.min(1,getB()+0.2), 1)
    end)
    swatch:SetScript("OnLeave", Ref)
    swatch:SetScript("OnClick", function()
        local pR, pG, pB = getR(), getG(), getB()
        if ColorPickerFrame.SetupColorPickerAndShow then
            ColorPickerFrame:SetupColorPickerAndShow({
                r = pR, g = pG, b = pB, hasOpacity = false,
                swatchFunc  = function() local r,g,b = ColorPickerFrame:GetColorRGB() ; onChanged(r,g,b) ; Ref() end,
                cancelFunc  = function(prev) onChanged(prev.r, prev.g, prev.b) ; Ref() end,
                previousValues = {r=pR, g=pG, b=pB},
            })
        else
            ColorPickerFrame:SetColorRGB(pR, pG, pB)
            ColorPickerFrame.func       = function() local r,g,b=ColorPickerFrame:GetColorRGB(); onChanged(r,g,b); Ref() end
            ColorPickerFrame.cancelFunc = function() onChanged(pR,pG,pB); Ref() end
            ColorPickerFrame.opacityFunc = nil
            ColorPickerFrame:Hide() ; ColorPickerFrame:Show()
        end
    end)
    container.Refresh = Ref
    return container
end

-- ============================================================
-- SCROLL PAGE
--   Pure Frame + SetClipsChildren — zero WoW ScrollFrame widget
--   so there is absolutely no built-in scrollbar to fight with.
--   Scrolling is done by moving the content frame's Y offset.
-- ============================================================
function W:MakeScrollPage(parent, id, topOffset, scrollPages)
    local BAR_W = 14
    local BTN_H = 18
    local PAD_R = BAR_W + 6

    -- ── Wrapper: everything lives inside this one frame ───────
    -- Showing/hiding this hides ALL scroll elements together
    local wrapper = CreateFrame("Frame", nil, parent)
    wrapper:SetPoint("TOPLEFT",     parent, "TOPLEFT",     0, -topOffset)
    wrapper:SetPoint("BOTTOMRIGHT", parent, "BOTTOMRIGHT", 0,  8)

    -- ── Clip frame (viewport, masks overflow) ─────────────────
    local clip = CreateFrame("Frame", nil, wrapper)
    clip:SetPoint("TOPLEFT",     wrapper, "TOPLEFT",      0,      0)
    clip:SetPoint("BOTTOMRIGHT", wrapper, "BOTTOMRIGHT",  -PAD_R, 0)
    clip:SetClipsChildren(true)
    clip:EnableMouseWheel(true)

    -- ── Content frame (moves up/down to scroll) ───────────────
    local content = CreateFrame("Frame", nil, clip)
    content:SetPoint("TOPLEFT", clip, "TOPLEFT", 0, 0)
    content:SetHeight(1200)
    -- Width set after layout in C_Timer

    -- ── Scrollbar track ───────────────────────────────────────
    local track = CreateFrame("Frame", nil, wrapper)
    track:SetWidth(BAR_W)
    track:SetPoint("TOPRIGHT",    wrapper, "TOPRIGHT",    -2, -BTN_H)
    track:SetPoint("BOTTOMRIGHT", wrapper, "BOTTOMRIGHT", -2,  BTN_H)
    local trackBg = track:CreateTexture(nil, "BACKGROUND")
    trackBg:SetAllPoints()
    trackBg:SetColorTexture(T.scrollBar[1], T.scrollBar[2], T.scrollBar[3], 1)
    W:ApplyBorder(track, T.border[1], T.border[2], T.border[3], 0.5, 1)

    -- ── Arrow buttons — styled filled triangles ──────────────
    -- Uses WoW's solid-arrow scroll textures, tinted to match theme
    local function MakeArrowBtn(anchor, yOff, texCoords)
        local btn = CreateFrame("Button", nil, wrapper)
        btn:SetSize(BAR_W, BTN_H)
        btn:SetPoint(anchor, wrapper, anchor, -2, yOff)

        -- Background
        local bg = btn:CreateTexture(nil, "BACKGROUND") ; bg:SetAllPoints()
        bg:SetColorTexture(T.bgPanel[1], T.bgPanel[2], T.bgPanel[3], 1)

        -- Thin top/bottom border lines
        local bTop = btn:CreateTexture(nil, "OVERLAY")
        bTop:SetPoint("TOPLEFT",  btn, "TOPLEFT",  0, 0)
        bTop:SetPoint("TOPRIGHT", btn, "TOPRIGHT", 0, 0)
        bTop:SetHeight(1) ; bTop:SetColorTexture(T.border[1], T.border[2], T.border[3], 0.8)
        local bBot = btn:CreateTexture(nil, "OVERLAY")
        bBot:SetPoint("BOTTOMLEFT",  btn, "BOTTOMLEFT",  0, 0)
        bBot:SetPoint("BOTTOMRIGHT", btn, "BOTTOMRIGHT", 0, 0)
        bBot:SetHeight(1) ; bBot:SetColorTexture(T.border[1], T.border[2], T.border[3], 0.8)

        -- Filled triangle arrow (using the UI scroll texture, solid white version)
        local arrow = btn:CreateTexture(nil, "ARTWORK")
        arrow:SetSize(8, 5)
        arrow:SetPoint("CENTER", btn, "CENTER", 0, 0)
        arrow:SetTexture("Interface\Buttons\UI-ScrollBar-ScrollUpButton-Up")
        arrow:SetTexCoord(texCoords[1], texCoords[2], texCoords[3], texCoords[4])
        arrow:SetVertexColor(0.85, 0.78, 1.0, 1)  -- soft purple-white

        btn.bg    = bg
        btn.arrow = arrow
        btn:SetScript("OnEnter", function()
            bg:SetColorTexture(T.accentDim[1], T.accentDim[2], T.accentDim[3], 1)
            arrow:SetVertexColor(1, 1, 1, 1)
        end)
        btn:SetScript("OnLeave", function()
            bg:SetColorTexture(T.bgPanel[1], T.bgPanel[2], T.bgPanel[3], 1)
            arrow:SetVertexColor(0.85, 0.78, 1.0, 1)
        end)
        return btn
    end

    -- TexCoords for up/down arrows from the scrollbar button sheet
    local btnUp   = MakeArrowBtn("TOPRIGHT",    0, { 0, 1, 0, 1 })
    local btnDown = MakeArrowBtn("BOTTOMRIGHT", 0, { 1, 0, 1, 0 })  -- flipped vertically

    -- ── Thumb ─────────────────────────────────────────────────
    local thumb = CreateFrame("Button", nil, track)
    thumb:SetWidth(BAR_W - 2)
    local thumbBg = thumb:CreateTexture(nil, "ARTWORK") ; thumbBg:SetAllPoints()
    thumbBg:SetColorTexture(T.scrollThumb[1], T.scrollThumb[2], T.scrollThumb[3], 1)
    thumb:SetScript("OnEnter", function() thumbBg:SetColorTexture(T.accent[1], T.accent[2], T.accent[3], 1) end)
    thumb:SetScript("OnLeave", function() thumbBg:SetColorTexture(T.scrollThumb[1], T.scrollThumb[2], T.scrollThumb[3], 1) end)

    -- ── Scroll state & logic ──────────────────────────────────
    local STEP   = 40
    local offset = 0   -- current scroll offset in pixels

    local function ViewH()    return clip:GetHeight()    or 400  end
    local function ContentH() return content:GetHeight() or 1200 end
    local function TrackH()   return track:GetHeight()   or 100  end
    local function MaxOff()   return math.max(0, ContentH() - ViewH()) end

    local function UpdateThumb()
        local ms = MaxOff()
        if ms <= 0 then thumb:Hide() ; return end
        thumb:Show()
        local ratio  = ViewH() / ContentH()
        local th     = math.max(20, TrackH() * ratio)
        local ty     = (offset / ms) * (TrackH() - th)
        thumb:SetHeight(th)
        thumb:ClearAllPoints()
        thumb:SetPoint("TOP", track, "TOP", 0, -ty)
    end

    local function ScrollTo(v)
        offset = math.max(0, math.min(v, MaxOff()))
        -- Move content frame up by offset pixels
        content:ClearAllPoints()
        content:SetPoint("TOPLEFT", clip, "TOPLEFT", 0, offset)
        UpdateThumb()
    end

    btnUp:SetScript("OnClick",    function() ScrollTo(offset - STEP) end)
    btnDown:SetScript("OnClick",  function() ScrollTo(offset + STEP) end)
    clip:SetScript("OnMouseWheel", function(_, d) ScrollTo(offset - d * STEP) end)

    -- Thumb drag
    local dragging, dragY0, dragOff0 = false, 0, 0
    thumb:EnableMouse(true)
    thumb:SetScript("OnMouseDown", function(_, btn)
        if btn ~= "LeftButton" then return end
        dragging = true
        dragY0   = select(2, GetCursorPosition()) / UIParent:GetEffectiveScale()
        dragOff0 = offset
    end)
    thumb:SetScript("OnMouseUp", function() dragging = false end)
    thumb:SetScript("OnUpdate", function()
        if not dragging then return end
        local cy = select(2, GetCursorPosition()) / UIParent:GetEffectiveScale()
        local ms = MaxOff() ; if ms <= 0 then return end
        local th = math.max(20, TrackH() * (ViewH() / ContentH()))
        ScrollTo(dragOff0 + (dragY0 - cy) * (ms / (TrackH() - th)))
    end)

    -- Init after layout so GetHeight() returns real values
    C_Timer.After(0.1, function()
        local w = clip:GetWidth()
        if w and w > 1 then content:SetWidth(w) end
        ScrollTo(0)
    end)

    scrollPages[id] = wrapper   -- hide wrapper hides all scroll elements
    return content
end

-- ============================================================
-- Tab
-- ============================================================
function W:Tab(parent, label, x, y, w, h, onClick)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(w, h) ; btn:SetPoint("TOPLEFT", parent,"TOPLEFT", x, y)
    local bg = btn:CreateTexture(nil,"BACKGROUND") ; bg:SetAllPoints()
    bg:SetColorTexture(T.tabInactive[1],T.tabInactive[2],T.tabInactive[3],1) ; btn.bg = bg
    local lbl = btn:CreateFontString(nil,"OVERLAY","GameFontNormal")
    lbl:SetAllPoints() ; lbl:SetJustifyH("CENTER") ; lbl:SetText(label)
    lbl:SetTextColor(T.textDim[1],T.textDim[2],T.textDim[3],1) ; btn.lbl = lbl
    local accent = btn:CreateTexture(nil,"OVERLAY")
    accent:SetPoint("BOTTOMLEFT",  btn,"BOTTOMLEFT",  0,0)
    accent:SetPoint("BOTTOMRIGHT", btn,"BOTTOMRIGHT", 0,0)
    accent:SetHeight(2) ; accent:SetColorTexture(T.accent[1],T.accent[2],T.accent[3],1)
    accent:Hide() ; btn.accent = accent
    btn:SetScript("OnClick", onClick)
    function btn:SetActive(a)
        if a then
            bg:SetColorTexture(T.bgPanel[1],T.bgPanel[2],T.bgPanel[3],1)
            lbl:SetTextColor(T.text[1],T.text[2],T.text[3],1) ; accent:Show()
        else
            bg:SetColorTexture(T.tabInactive[1],T.tabInactive[2],T.tabInactive[3],1)
            lbl:SetTextColor(T.textDim[1],T.textDim[2],T.textDim[3],1) ; accent:Hide()
        end
    end
    return btn
end

-- ============================================================
-- Close button
-- ============================================================
function W:CloseButton(parent, onClick)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(18,18) ; btn:SetPoint("TOPRIGHT", parent,"TOPRIGHT", -6, -5)
    local bg = btn:CreateTexture(nil,"BACKGROUND") ; bg:SetAllPoints()
    bg:SetColorTexture(T.red[1],T.red[2],T.red[3],0.8)
    local lbl = btn:CreateFontString(nil,"OVERLAY","GameFontNormal")
    lbl:SetAllPoints() ; lbl:SetJustifyH("CENTER") ; lbl:SetText("x")
    lbl:SetTextColor(1,1,1,1)
    btn:SetScript("OnEnter", function() bg:SetColorTexture(1,0.3,0.3,1) end)
    btn:SetScript("OnLeave", function() bg:SetColorTexture(T.red[1],T.red[2],T.red[3],0.8) end)
    btn:SetScript("OnClick", onClick)
    return btn
end

-- ============================================================
-- Button
-- ============================================================
function W:Button(parent, label, x, y, w, h, onClick)
    local btn = CreateFrame("Button", nil, parent)
    btn:SetSize(w or 130, h or 22) ; btn:SetPoint("TOPLEFT", parent,"TOPLEFT", x, y)
    local bg = btn:CreateTexture(nil,"BACKGROUND") ; bg:SetAllPoints()
    bg:SetColorTexture(T.accentDim[1],T.accentDim[2],T.accentDim[3],1) ; btn.bg = bg
    W:ApplyBorder(btn, T.borderLight[1],T.borderLight[2],T.borderLight[3],1,1)
    local lbl = btn:CreateFontString(nil,"OVERLAY","GameFontNormal")
    lbl:SetAllPoints() ; lbl:SetJustifyH("CENTER") ; lbl:SetText(label)
    lbl:SetTextColor(T.text[1],T.text[2],T.text[3],1)
    btn:SetScript("OnEnter", function() bg:SetColorTexture(T.accent[1],T.accent[2],T.accent[3],1) end)
    btn:SetScript("OnLeave", function() bg:SetColorTexture(T.accentDim[1],T.accentDim[2],T.accentDim[3],1) end)
    btn:SetScript("OnClick", onClick)
    return btn
end
