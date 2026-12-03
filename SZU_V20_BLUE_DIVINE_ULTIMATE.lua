--[[
    SZU V20 | BLUE DIVINE ULTIMATE
    Roblox Studio LocalScript:
    StarterPlayer > StarterPlayerScripts

    Local cosmetic preview only. These visuals are client-side.
    No external assets, Asset IDs, Mesh IDs, or server inventory changes.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "SZU_V20_BLUE_DIVINE"
local VISUAL_FOLDER = "SZU_V20_Visuals"
local AURA_FOLDER = "SZU_V20_Aura"
local AURA_ATTACHMENT = "SZU_V20_AuraPoint"

local C = {
    navy = Color3.fromRGB(5, 13, 31),
    panel = Color3.fromRGB(10, 25, 51),
    inner = Color3.fromRGB(13, 34, 64),
    row = Color3.fromRGB(17, 43, 78),
    button = Color3.fromRGB(22, 66, 119),
    blue = Color3.fromRGB(35, 130, 255),
    ice = Color3.fromRGB(155, 220, 255),
    white = Color3.fromRGB(240, 248, 255),
    muted = Color3.fromRGB(145, 174, 207),
    silver = Color3.fromRGB(205, 222, 242),
    dark = Color3.fromRGB(17, 23, 42),
    red = Color3.fromRGB(255, 115, 125),
    green = Color3.fromRGB(105, 255, 170),
}

local active = {
    Headless = false,
    Korblox = false,
    Dominus = false,
    Valkyrie = false,
    Money = false,
    Lightning = false,
    Tag = true,
}

local oldGui = playerGui:FindFirstChild(GUI_NAME)
if oldGui then oldGui:Destroy() end

local character
local statusText
local checkboxes = {}
local savedParts = {}
local savedDecals = {}
local auraConnection
local dragging = false
local dragStart
local panelStart

local function setStatus(message, isError)
    if statusText then
        statusText.Text = message
        statusText.TextColor3 = isError and C.red or C.ice
    end
end

local function clearNamed(parent, name)
    if not parent then return end
    local obj = parent:FindFirstChild(name)
    if obj then obj:Destroy() end
end

local function rememberPart(part)
    if part and part:IsA("BasePart") and savedParts[part] == nil then
        savedParts[part] = part.LocalTransparencyModifier
    end
end

local function setPartHidden(part, hidden)
    if not (part and part:IsA("BasePart")) then return end
    rememberPart(part)
    if hidden then
        part.LocalTransparencyModifier = 1
    else
        part.LocalTransparencyModifier = savedParts[part] or 0
    end
end

local function setFaceHidden(head, hidden)
    if not head then return end
    for _, obj in ipairs(head:GetChildren()) do
        if obj:IsA("Decal") or obj:IsA("Texture") then
            if savedDecals[obj] == nil then
                savedDecals[obj] = obj.Transparency
            end
            obj.Transparency = hidden and 1 or savedDecals[obj]
        end
    end
end

local function restoreBody()
    for part, value in pairs(savedParts) do
        if part and part.Parent then
            part.LocalTransparencyModifier = value
        end
    end
    for decal, value in pairs(savedDecals) do
        if decal and decal.Parent then
            decal.Transparency = value
        end
    end
    table.clear(savedParts)
    table.clear(savedDecals)
end

local function getCharacter()
    return character or player.Character
end

local function makeLabel(parent, text, size, position, color, textSize)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = size
    label.Position = position
    label.Font = Enum.Font.GothamBold
    label.Text = text
    label.TextColor3 = color
    label.TextSize = textSize
    label.Parent = parent
    return label
end

local function makeNameTag(char, enabled)
    clearNamed(char, "SZU_V20_NameTag")
    if not enabled then return end
    local head = char and char:FindFirstChild("Head")
    if not head then return end

    local billboard = Instance.new("BillboardGui")
    billboard.Name = "SZU_V20_NameTag"
    billboard.Adornee = head
    billboard.AlwaysOnTop = true
    billboard.Size = UDim2.fromOffset(150, 38)
    billboard.StudsOffset = Vector3.new(0, 2.7, 0)
    billboard.MaxDistance = 120
    billboard.Parent = char

    local title = makeLabel(
        billboard, "SZU",
        UDim2.fromOffset(105, 36),
        UDim2.fromOffset(0, 0),
        C.ice, 27
    )
    title.TextXAlignment = Enum.TextXAlignment.Right
    title.TextStrokeTransparency = 0.2

    local badge = Instance.new("Frame")
    badge.Size = UDim2.fromOffset(21, 21)
    badge.Position = UDim2.fromOffset(112, 7)
    badge.BackgroundColor3 = C.blue
    badge.BorderSizePixel = 0
    badge.Parent = billboard
    Instance.new("UICorner", badge).CornerRadius = UDim.new(0, 4)
    makeLabel(badge, "✓", UDim2.fromScale(1, 1), UDim2.fromOffset(0, -1), C.white, 15)
end

local function newPart(folder, head, name, size, color, material, offset, shape, rotation, transparency)
    local part
    if shape == "Wedge" then
        part = Instance.new("WedgePart")
    else
        part = Instance.new("Part")
        if typeof(shape) == "EnumItem" then
            part.Shape = shape
        end
    end

    part.Name = name
    part.Size = size
    part.Color = color
    part.Material = material or Enum.Material.Metal
    part.Transparency = transparency or 0
    part.Anchored = false
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Massless = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.CFrame = head.CFrame * offset * (rotation or CFrame.new())
    part.Parent = folder

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = head
    weld.Part1 = part
    weld.Parent = part
    return part
end

local function makeFeather(folder, head, name, x, y, z, length, angle, color, width, depth)
    return newPart(
        folder, head, name,
        Vector3.new(width or 0.22, length, depth or 0.16),
        color, Enum.Material.Metal,
        CFrame.new(x, y, z),
        "Wedge",
        CFrame.Angles(0, 0, math.rad(angle)),
        0.02
    )
end

local function makeDominus(folder, head)
    -- Soft beanie/cap base, not a bare helmet.
    newPart(folder, head, "DominusBeanieDome",
        Vector3.new(1.34, 0.58, 1.18), C.dark,
        Enum.Material.SmoothPlastic, CFrame.new(0, 0.38, 0),
        Enum.PartType.Ball)
    newPart(folder, head, "BeanieCuff",
        Vector3.new(1.38, 0.16, 1.20), C.silver,
        Enum.Material.Fabric, CFrame.new(0, 0.18, -0.015))
    newPart(folder, head, "BeanieTopButton",
        Vector3.new(0.18, 0.12, 0.18), C.ice,
        Enum.Material.Neon, CFrame.new(0, 0.68, 0),
        Enum.PartType.Ball)
    newPart(folder, head, "DominusFrontPlate",
        Vector3.new(0.88, 0.20, 0.10), C.dark,
        Enum.Material.Metal, CFrame.new(0, 0.30, -0.56))
    newPart(folder, head, "DominusBlueVisor",
        Vector3.new(0.72, 0.045, 0.035), C.blue,
        Enum.Material.Neon, CFrame.new(0, 0.25, -0.615))
    newPart(folder, head, "DominusCenterGem",
        Vector3.new(0.20, 0.24, 0.16), C.ice,
        Enum.Material.Neon, CFrame.new(0, 0.43, -0.59),
        Enum.PartType.Ball)

    -- Two layered wings sit behind the beanie, extending out and upward.
    for _, side in ipairs({-1, 1}) do
        local s = side
        makeFeather(folder, head, "DominusWingInner_" .. s,
            s * 0.48, 0.45, 0.48, 0.86, s * -42, C.silver, 0.28, 0.18)
        makeFeather(folder, head, "DominusWingMid_" .. s,
            s * 0.73, 0.57, 0.55, 1.08, s * -55, C.ice, 0.27, 0.17)
        makeFeather(folder, head, "DominusWingOuter_" .. s,
            s * 0.94, 0.43, 0.58, 0.92, s * -72, C.silver, 0.24, 0.16)
        makeFeather(folder, head, "DominusWingTip_" .. s,
            s * 0.67, 0.83, 0.54, 0.72, s * -38, C.blue, 0.18, 0.14)
        newPart(folder, head, "DominusWingRivet_" .. s,
            Vector3.new(0.13, 0.13, 0.13), C.blue,
            Enum.Material.Neon, CFrame.new(s * 0.52, 0.42, 0.45),
            Enum.PartType.Ball)
    end
end

local function makeValkyrie(folder, head)
    -- A swept diadem and feather fans; deliberately no horn-shaped pieces.
    local silver = Color3.fromRGB(220, 232, 248)
    local pale = Color3.fromRGB(248, 250, 255)
    local shadow = Color3.fromRGB(24, 39, 68)

    newPart(folder, head, "ValkyrieCrownBase",
        Vector3.new(1.42, 0.25, 1.05), shadow,
        Enum.Material.Metal, CFrame.new(0, 0.39, 0))
    newPart(folder, head, "ValkyrieFrontBrow",
        Vector3.new(1.38, 0.12, 0.16), silver,
        Enum.Material.Metal, CFrame.new(0, 0.28, -0.51))
    newPart(folder, head, "ValkyrieCenterDiadem",
        Vector3.new(0.42, 0.22, 0.14), C.ice,
        Enum.Material.Metal, CFrame.new(0, 0.49, -0.54))
    newPart(folder, head, "ValkyrieGem",
        Vector3.new(0.22, 0.26, 0.16), C.blue,
        Enum.Material.Neon, CFrame.new(0, 0.56, -0.62),
        Enum.PartType.Ball)

    for _, side in ipairs({-1, 1}) do
        local s = side
        makeFeather(folder, head, "ValkyrieInnerFeather_" .. s,
            s * 0.43, 0.61, 0.03, 0.70, s * -30, pale, 0.24)
        makeFeather(folder, head, "ValkyrieMidFeather_" .. s,
            s * 0.65, 0.69, 0.06, 0.88, s * -48, silver, 0.24)
        makeFeather(folder, head, "ValkyrieOuterFeather_" .. s,
            s * 0.86, 0.61, 0.08, 0.82, s * -65, C.ice, 0.22)
        makeFeather(folder, head, "ValkyrieTopFeather_" .. s,
            s * 0.58, 0.91, 0.10, 0.62, s * -38, pale, 0.18)
        newPart(folder, head, "ValkyrieTempleGuard_" .. s,
            Vector3.new(0.16, 0.42, 0.18), shadow,
            Enum.Material.Metal, CFrame.new(s * 0.65, 0.02, -0.28),
            nil, CFrame.Angles(0, 0, math.rad(s * 12)))
        newPart(folder, head, "ValkyrieSideGem_" .. s,
            Vector3.new(0.14, 0.18, 0.12), C.blue,
            Enum.Material.Neon, CFrame.new(s * 0.65, 0.43, -0.45),
            Enum.PartType.Ball)
    end

    -- Small segmented rear halo, built entirely from ordinary Parts.
    for i = 1, 10 do
        local angle = (i / 10) * math.pi * 2
        local x = math.cos(angle) * 0.48
        local y = 0.55 + math.sin(angle) * 0.48
        newPart(folder, head, "ValkyrieHalo_" .. i,
            Vector3.new(0.095, 0.095, 0.095), C.blue,
            Enum.Material.Neon, CFrame.new(x, y, 0.42),
            Enum.PartType.Ball)
    end
end

local function toggleHeadwear(style, enabled, char)
    char = char or getCharacter()
    if not char then return false end
    local folderName = VISUAL_FOLDER .. "_" .. style
    clearNamed(char, folderName)
    if not enabled then return true end

    local head = char:FindFirstChild("Head")
    if not head then return false end

    local folder = Instance.new("Folder")
    folder.Name = folderName
    folder.Parent = char

    if style == "Dominus" then
        makeDominus(folder, head)
    elseif style == "Valkyrie" then
        makeValkyrie(folder, head)
    end
    return true
end

local function stopAura(char)
    if auraConnection then
        auraConnection:Disconnect()
        auraConnection = nil
    end
    char = char or getCharacter()
    clearNamed(char, AURA_FOLDER)
    local root = char and char:FindFirstChild("HumanoidRootPart")
    clearNamed(root, AURA_ATTACHMENT)
end

local function makeAura(kind, enabled, char)
    char = char or getCharacter()
    stopAura(char)
    active.Money = kind == "Money" and enabled
    active.Lightning = kind == "Lightning" and enabled
    if not enabled then return true end

    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return false end

    local folder = Instance.new("Folder")
    folder.Name = AURA_FOLDER
    folder.Parent = char

    if kind == "Money" then
        local highlight = Instance.new("Highlight")
        highlight.Name = "MoneyBodyGlow"
        highlight.Adornee = char
        highlight.FillColor = C.green
        highlight.OutlineColor = Color3.fromRGB(205, 255, 220)
        highlight.FillTransparency = 0.62
        highlight.OutlineTransparency = 0.15
        highlight.Parent = folder

        local attachment = Instance.new("Attachment")
        attachment.Name = AURA_ATTACHMENT
        attachment.Parent = root
        local light = Instance.new("PointLight")
        light.Name = "MoneyAuraLight"
        light.Color = C.green
        light.Brightness = 1.1
        light.Range = 10
        light.Shadows = false
        light.Parent = attachment

        auraConnection = RunService.RenderStepped:Connect(function()
            if not root.Parent or not attachment.Parent then
                stopAura(char)
                return
            end
            light.Brightness = 0.85 + (math.sin(os.clock() * 3) + 1) * 0.35
        end)
    else
        local highlight = Instance.new("Highlight")
        highlight.Name = "LightningBodyGlow"
        highlight.Adornee = char
        highlight.FillColor = C.blue
        highlight.OutlineColor = C.ice
        highlight.FillTransparency = 0.91
        highlight.OutlineTransparency = 0.22
        highlight.Parent = folder

        local segments = {}
        for i = 1, 16 do
            local part = Instance.new("Part")
            part.Name = "LightningSegment"
            part.Anchored = true
            part.CanCollide = false
            part.CanTouch = false
            part.CanQuery = false
            part.Material = Enum.Material.Neon
            part.Color = (i % 2 == 0) and C.ice or C.blue
            part.Transparency = 0.16
            part.Size = Vector3.new(0.045, 0.5, 0.045)
            part.Parent = folder
            segments[i] = part
        end

        local started = os.clock()
        auraConnection = RunService.RenderStepped:Connect(function()
            if not root.Parent or not folder.Parent then
                stopAura(char)
                return
            end
            local t = os.clock() - started
            for i, part in ipairs(segments) do
                local angle = t * 1.7 + (i / #segments) * math.pi * 2
                local nextAngle = angle + 0.22
                local radius = 0.95 + ((i % 2) * 0.12)
                local a = root.Position + Vector3.new(
                    math.cos(angle) * radius,
                    -0.7 + math.sin(t * 4 + i) * 0.12,
                    math.sin(angle) * radius
                )
                local b = root.Position + Vector3.new(
                    math.cos(nextAngle) * radius,
                    -0.35 + math.cos(t * 4 + i) * 0.12,
                    math.sin(nextAngle) * radius
                )
                local delta = b - a
                part.Size = Vector3.new(0.045, delta.Magnitude, 0.045)
                part.CFrame = CFrame.lookAt((a + b) / 2, b)
                    * CFrame.Angles(math.pi / 2, 0, 0)
                part.Transparency = 0.10 + math.abs(math.sin(t * 10 + i)) * 0.32
            end
        end)
    end
    return true
end

local function applyBodyStyles(char)
    local head = char:FindFirstChild("Head")
    if active.Headless then
        setPartHidden(head, true)
        setFaceHidden(head, true)
    end
    if active.Korblox then
        setPartHidden(char:FindFirstChild("LeftLowerLeg") or char:FindFirstChild("Left Leg"), true)
        setPartHidden(char:FindFirstChild("LeftFoot"), true)
    end
end

local function applyAll(char)
    if not char or char ~= player.Character then return end
    char:WaitForChild("Humanoid", 10)
    char:WaitForChild("Head", 10)
    char:WaitForChild("HumanoidRootPart", 10)
    if char ~= player.Character then return end

    -- New character parts need their own original transparency snapshot.
    table.clear(savedParts)
    table.clear(savedDecals)
    applyBodyStyles(char)
    toggleHeadwear("Dominus", active.Dominus, char)
    toggleHeadwear("Valkyrie", active.Valkyrie, char)
    makeNameTag(char, active.Tag)

    if active.Money then
        makeAura("Money", true, char)
    elseif active.Lightning then
        makeAura("Lightning", true, char)
    end
    setStatus("Visuals restored on character.", false)
end

local function resetAll()
    local char = getCharacter()
    stopAura(char)
    toggleHeadwear("Dominus", false, char)
    toggleHeadwear("Valkyrie", false, char)
    clearNamed(char, "SZU_V20_NameTag")
    restoreBody()
    for key in pairs(active) do active[key] = false end
    active.Tag = false
    refreshChecks()
    setStatus("All local visuals reset.", false)
end

local function refreshChecks()
    for key, box in pairs(checkboxes) do
        if box and box.Parent then
            box.Text = active[key] and "✓" or ""
            box.BackgroundColor3 = active[key] and C.blue or C.navy
        end
    end
end

local function toggleBody(style)
    local char = getCharacter()
    if not char then return end
    active[style] = not active[style]
    if style == "Headless" then
        local head = char:FindFirstChild("Head")
        setPartHidden(head, active.Headless)
        setFaceHidden(head, active.Headless)
    else
        setPartHidden(
            char:FindFirstChild("LeftLowerLeg") or char:FindFirstChild("Left Leg"),
            active.Korblox
        )
        setPartHidden(char:FindFirstChild("LeftFoot"), active.Korblox)
    end
    refreshChecks()
    setStatus(style .. (active[style] and " preview ON." or " preview OFF."), false)
end

local function toggleWear(style)
    local char = getCharacter()
    if not char then return end
    active[style] = not active[style]
    local ok = toggleHeadwear(style, active[style], char)
    if not ok then
        active[style] = false
        setStatus("Head not ready; try again.", true)
    else
        setStatus(style .. (active[style] and " preview ON." or " preview OFF."), false)
    end
    refreshChecks()
end

local function toggleAura(kind)
    local key = kind
    local nextState = not active[key]
    local ok = makeAura(kind, nextState, getCharacter())
    if not ok then
        active[key] = false
        setStatus("Character not ready; try again.", true)
    else
        setStatus(kind .. (nextState and " aura ON." or " aura OFF."), false)
    end
    refreshChecks()
end

local function toggleTag()
    active.Tag = not active.Tag
    makeNameTag(getCharacter(), active.Tag)
    refreshChecks()
    setStatus(active.Tag and "SZU verified tag ON." or "SZU tag OFF.", false)
end

-- GUI
local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(310, 440)
panel.Position = UDim2.new(0.5, -155, 0.5, -220)
panel.BackgroundColor3 = C.navy
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

local outline = Instance.new("UIStroke")
outline.Color = C.blue
outline.Thickness = 1.6
outline.Parent = panel

local header = Instance.new("TextButton")
header.Name = "DragHeader"
header.Size = UDim2.new(1, -58, 0, 39)
header.Position = UDim2.fromOffset(12, 7)
header.BackgroundTransparency = 1
header.AutoButtonColor = false
header.Font = Enum.Font.GothamBlack
header.Text = "SZU  ▣"
header.TextColor3 = C.white
header.TextSize = 23
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = panel

local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(34, 30)
mini.Position = UDim2.new(1, -45, 0, 10)
mini.BackgroundColor3 = C.row
mini.Text = "—"
mini.TextColor3 = C.white
mini.Font = Enum.Font.GothamBold
mini.TextSize = 18
mini.Parent = panel
Instance.new("UICorner", mini).CornerRadius = UDim.new(0, 7)

makeLabel(panel, "BLUE DIVINE • V20 ULTIMATE",
    UDim2.new(1, -24, 0, 18), UDim2.fromOffset(12, 46), C.ice, 10)

statusText = makeLabel(panel, "Ready • local cosmetic preview",
    UDim2.new(1, -24, 0, 25), UDim2.fromOffset(12, 68), C.muted, 10)
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.TextWrapped = true

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "FeatureScroll"
scroll.Position = UDim2.fromOffset(10, 98)
scroll.Size = UDim2.new(1, -20, 1, -132)
scroll.BackgroundColor3 = C.inner
scroll.BackgroundTransparency = 0.08
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = C.blue
scroll.CanvasSize = UDim2.fromOffset(0, 0)
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.Active = true
scroll.Parent = panel
Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 10)

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 8)
padding.PaddingBottom = UDim.new(0, 8)
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)
padding.Parent = scroll

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local function addToggle(order, key, title, callback)
    local row = Instance.new("TextButton")
    row.Name = "Toggle_" .. key
    row.LayoutOrder = order
    row.Size = UDim2.new(1, -2, 0, 39)
    row.BackgroundColor3 = C.row
    row.BorderSizePixel = 0
    row.Text = ""
    row.AutoButtonColor = true
    row.Parent = scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 7)

    local text = makeLabel(row, title,
        UDim2.new(1, -54, 1, 0), UDim2.fromOffset(11, 0), C.white, 11)
    text.TextXAlignment = Enum.TextXAlignment.Left

    local box = Instance.new("TextLabel")
    box.Name = "Checkbox"
    box.Size = UDim2.fromOffset(21, 21)
    box.Position = UDim2.new(1, -32, 0.5, -10)
    box.BackgroundColor3 = C.navy
    box.BorderSizePixel = 0
    box.Font = Enum.Font.GothamBlack
    box.TextColor3 = C.white
    box.TextSize = 15
    box.Parent = row
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 3)
    local stroke = Instance.new("UIStroke")
    stroke.Color = C.ice
    stroke.Thickness = 1
    stroke.Parent = box

    checkboxes[key] = box
    row.Activated:Connect(callback)
end

local function addAction(order, title, callback)
    local button = Instance.new("TextButton")
    button.LayoutOrder = order
    button.Size = UDim2.new(1, -2, 0, 38)
    button.BackgroundColor3 = C.button
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBold
    button.Text = title
    button.TextColor3 = C.white
    button.TextSize = 11
    button.Parent = scroll
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 7)
    local stroke = Instance.new("UIStroke")
    stroke.Color = C.blue
    stroke.Transparency = 0.25
    stroke.Parent = button
    button.Activated:Connect(callback)
end

addToggle(1, "Headless", "HEADLESS STYLE", function() toggleBody("Headless") end)
addToggle(2, "Korblox", "KORBLOX STYLE", function() toggleBody("Korblox") end)
addToggle(3, "Dominus", "DOMINUS • BEANIE + BACK WINGS", function() toggleWear("Dominus") end)
addToggle(4, "Valkyrie", "VALKYRIE • DIVINE WINGED DIADEM", function() toggleWear("Valkyrie") end)
addToggle(5, "Money", "MONEY BODY GLOW", function() toggleAura("Money") end)
addToggle(6, "Lightning", "BLUE DIVINE LIGHTNING", function() toggleAura("Lightning") end)
addToggle(7, "Tag", "SZU VERIFIED NAME TAG", toggleTag)
addAction(8, "RESET ALL VISUALS", resetAll)

makeLabel(panel, "LOCAL COSMETIC PREVIEW • NO EXTERNAL ASSETS",
    UDim2.new(1, -12, 0, 15), UDim2.new(0, 6, 1, -19), C.muted, 8)

local minimized = false
mini.Activated:Connect(function()
    minimized = not minimized
    scroll.Visible = not minimized
    statusText.Visible = not minimized
    panel.Size = minimized and UDim2.fromOffset(310, 52) or UDim2.fromOffset(310, 440)
    mini.Text = minimized and "+" or "—"
end)

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        panelStart = panel.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            panelStart.X.Scale, panelStart.X.Offset + delta.X,
            panelStart.Y.Scale, panelStart.Y.Offset + delta.Y
        )
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local characterAddedConnection = player.CharacterAdded:Connect(function(char)
    character = char
    stopAura(char)
    task.defer(function()
        applyAll(char)
    end)
end)

local characterRemovingConnection = player.CharacterRemoving:Connect(function(char)
    stopAura(char)
    clearNamed(char, VISUAL_FOLDER .. "_Dominus")
    clearNamed(char, VISUAL_FOLDER .. "_Valkyrie")
    clearNamed(char, "SZU_V20_NameTag")
    if character == char then character = nil end
end)

gui.Destroying:Connect(function()
    if auraConnection then
        auraConnection:Disconnect()
        auraConnection = nil
    end
    if characterAddedConnection then characterAddedConnection:Disconnect() end
    if characterRemovingConnection then characterRemovingConnection:Disconnect() end
end)

character = player.Character
if character then
    task.defer(function()
        applyAll(character)
    end)
end

refreshChecks()
