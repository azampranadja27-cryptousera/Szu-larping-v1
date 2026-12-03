--[[
    SZU V16 | BLUE DIVINE
    Roblox Studio LocalScript
    Place in: StarterPlayer > StarterPlayerScripts

    Local cosmetic preview only. This does not grant Roblox Limited items,
    change server-owned avatar data, or affect other players.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "SZU_V16_BLUE_DIVINE"
local ITEM_NAME = "SZU_V16_VALKYRIE"
local AURA_NAME = "SZU_V16_BLUE_AURA"

local C = {
    navy = Color3.fromRGB(7, 17, 38),
    panel = Color3.fromRGB(10, 27, 55),
    panel2 = Color3.fromRGB(14, 42, 82),
    blue = Color3.fromRGB(25, 120, 255),
    blueLight = Color3.fromRGB(105, 195, 255),
    ice = Color3.fromRGB(225, 243, 255),
    gold = Color3.fromRGB(255, 202, 91),
    goldLight = Color3.fromRGB(255, 232, 165),
    red = Color3.fromRGB(210, 48, 65),
    white = Color3.fromRGB(255, 255, 255),
    muted = Color3.fromRGB(151, 184, 220),
}

local character
local valkyrieOn = false
local auraOn = false
local statusLabel

local function makePart(parent, name, size, cf, color, material, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.CFrame = cf
    p.Color = color
    p.Material = material or Enum.Material.SmoothPlastic
    p.Shape = shape or Enum.PartType.Block
    p.Anchored = false
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.Massless = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    p.Parent = parent
    local head = parent.Parent and parent.Parent:FindFirstChild("Head")
    if head and head:IsA("BasePart") then
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = head
        weld.Part1 = p
        weld.Parent = p
    end
    return p
end

local function localCF(head, x, y, z, rx, ry, rz)
    return head.CFrame * CFrame.new(x, y, z)
        * CFrame.Angles(math.rad(rx or 0), math.rad(ry or 0), math.rad(rz or 0))
end

local function buildValkyrie(char)
    local head = char and char:FindFirstChild("Head")
    if not head then return end
    local old = char:FindFirstChild(ITEM_NAME)
    if old then old:Destroy() end

    local model = Instance.new("Model")
    model.Name = ITEM_NAME
    model.Parent = char

    -- Curved-looking crown band and raised central crest.
    makePart(model, "Crown_Base", Vector3.new(1.55, 0.20, 0.42),
        localCF(head, 0, 0.48, -0.28), C.blue, Enum.Material.Metal)
    makePart(model, "Front_Gold_Rim", Vector3.new(1.62, 0.075, 0.45),
        localCF(head, 0, 0.36, -0.34), C.gold, Enum.Material.Metal)
    makePart(model, "Center_Crest", Vector3.new(0.24, 0.48, 0.16),
        localCF(head, 0, 0.69, -0.34, 0, 0, 0), C.goldLight, Enum.Material.Metal)
    makePart(model, "Crest_Gem_Setting", Vector3.new(0.32, 0.32, 0.12),
        localCF(head, 0, 0.50, -0.54), C.gold, Enum.Material.Metal, Enum.PartType.Ball)
    makePart(model, "Blue_Center_Gem", Vector3.new(0.20, 0.23, 0.13),
        localCF(head, 0, 0.50, -0.62), C.blueLight, Enum.Material.Neon, Enum.PartType.Ball)

    -- Side medallions and swept feather blades, mirrored for symmetry.
    for _, side in ipairs({-1, 1}) do
        local x = side * 0.77
        makePart(model, "Temple_Gold_Disc", Vector3.new(0.38, 0.38, 0.15),
            localCF(head, x, 0.25, -0.25, 0, 0, 90), C.gold, Enum.Material.Metal, Enum.PartType.Cylinder)
        makePart(model, "Temple_Red_Gem", Vector3.new(0.17, 0.17, 0.12),
            localCF(head, x, 0.25, -0.36), C.red, Enum.Material.Neon, Enum.PartType.Ball)

        local feathers = {
            {0.78, 0.67, 0.22, 18, 0.80},
            {0.96, 0.88, 0.19, 31, 0.95},
            {1.12, 1.08, 0.16, 44, 1.05},
            {1.24, 1.25, 0.14, 56, 1.10},
        }
        for i, d in ipairs(feathers) do
            local px = side * d[1]
            local tilt = side * -d[4]
            local feather = makePart(model, "Wing_Feather_" .. i,
                Vector3.new(d[3], d[5], 0.13),
                localCF(head, px, d[2], -0.20, 0, 0, tilt),
                (i % 2 == 0) and C.white or C.ice, Enum.Material.Metal)
            feather.Shape = Enum.PartType.Wedge
            makePart(model, "Feather_Gold_Inlay_" .. i,
                Vector3.new(0.035, d[5] * 0.68, 0.025),
                localCF(head, px - side * 0.025, d[2], -0.275, 0, 0, tilt),
                C.goldLight, Enum.Material.Metal)
        end
    end

    for i = -2, 2 do
        makePart(model, "Brow_Stud_" .. i, Vector3.new(0.07, 0.07, 0.07),
            localCF(head, i * 0.25, 0.36, -0.58),
            C.goldLight, Enum.Material.Neon, Enum.PartType.Ball)
    end
end

local function removeValkyrie(char)
    char = char or character
    local item = char and char:FindFirstChild(ITEM_NAME)
    if item then item:Destroy() end
end

local function addAura(char)
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local old = root:FindFirstChild(AURA_NAME)
    if old then old:Destroy() end

    local attachment = Instance.new("Attachment")
    attachment.Name = AURA_NAME
    attachment.Parent = root

    local emitter = Instance.new("ParticleEmitter")
    emitter.Name = "Blue_Divine_Sparks"
    emitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    emitter.Color = ColorSequence.new(C.blueLight, C.blue)
    emitter.LightEmission = 0.9
    emitter.Rate = 16
    emitter.Lifetime = NumberRange.new(0.65, 1.2)
    emitter.Speed = NumberRange.new(0.25, 0.8)
    emitter.SpreadAngle = Vector2.new(180, 180)
    emitter.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.14),
        NumberSequenceKeypoint.new(0.5, 0.09),
        NumberSequenceKeypoint.new(1, 0),
    })
    emitter.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.12),
        NumberSequenceKeypoint.new(1, 1),
    })
    emitter.Parent = attachment

    local light = Instance.new("PointLight")
    light.Name = "Blue_Divine_Light"
    light.Color = C.blueLight
    light.Brightness = 0.8
    light.Range = 9
    light.Parent = attachment
end

local function removeAura(char)
    local root = char and char:FindFirstChild("HumanoidRootPart")
    local aura = root and root:FindFirstChild(AURA_NAME)
    if aura then aura:Destroy() end
end

local function updateStatus()
    if statusLabel then
        statusLabel.Text = "VALKYRIE  " .. (valkyrieOn and "ON" or "OFF")
            .. "     •     AURA  " .. (auraOn and "ON" or "OFF")
    end
end

local function createButton(parent, label, order, callback)
    local b = Instance.new("TextButton")
    b.Name = "Action_" .. order
    b.LayoutOrder = order
    b.Size = UDim2.new(1, -8, 0, 42)
    b.BackgroundColor3 = C.panel2
    b.BorderSizePixel = 0
    b.AutoButtonColor = false
    b.Font = Enum.Font.GothamSemibold
    b.Text = label
    b.TextColor3 = C.ice
    b.TextSize = 13
    b.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 9)
    corner.Parent = b

    local stroke = Instance.new("UIStroke")
    stroke.Color = C.blue
    stroke.Transparency = 0.35
    stroke.Thickness = 1
    stroke.Parent = b

    b.MouseEnter:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = Color3.fromRGB(20, 61, 112)}):Play()
    end)
    b.MouseLeave:Connect(function()
        TweenService:Create(b, TweenInfo.new(0.12), {BackgroundColor3 = C.panel2}):Play()
    end)
    b.Activated:Connect(callback)
    return b
end

local function createGui()
    local old = playerGui:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end

    local gui = Instance.new("ScreenGui")
    gui.Name = GUI_NAME
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = playerGui

    local panel = Instance.new("Frame")
    panel.Name = "BlueDivinePanel"
    panel.Size = UDim2.fromOffset(286, 270)
    panel.Position = UDim2.new(0, 22, 0.40, 0)
    panel.BackgroundColor3 = C.navy
    panel.BorderSizePixel = 0
    panel.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 14)
    corner.Parent = panel

    local panelStroke = Instance.new("UIStroke")
    panelStroke.Color = C.blue
    panelStroke.Thickness = 1.6
    panelStroke.Transparency = 0.08
    panelStroke.Parent = panel

    local gradient = Instance.new("UIGradient")
    gradient.Color = ColorSequence.new({
        ColorSequenceKeypoint.new(0, Color3.fromRGB(13, 39, 79)),
        ColorSequenceKeypoint.new(1, C.navy),
    })
    gradient.Rotation = 90
    gradient.Parent = panel

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.fromOffset(92, 34)
    title.Position = UDim2.fromOffset(14, 9)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBlack
    title.Text = "SZU"
    title.TextColor3 = C.ice
    title.TextSize = 21
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = panel

    -- Roblox-inspired square verification badge (not a circular check).
    local badge = Instance.new("Frame")
    badge.Name = "VerifiedSquare"
    badge.Size = UDim2.fromOffset(18, 18)
    badge.Position = UDim2.fromOffset(57, 17)
    badge.BackgroundColor3 = C.blue
    badge.BorderSizePixel = 0
    badge.Parent = panel
    local badgeCorner = Instance.new("UICorner")
    badgeCorner.CornerRadius = UDim.new(0, 4)
    badgeCorner.Parent = badge
    local badgeStroke = Instance.new("UIStroke")
    badgeStroke.Color = C.blueLight
    badgeStroke.Thickness = 1
    badgeStroke.Transparency = 0.1
    badgeStroke.Parent = badge
    local check = Instance.new("TextLabel")
    check.Size = UDim2.fromScale(1, 1)
    check.BackgroundTransparency = 1
    check.Font = Enum.Font.GothamBlack
    check.Text = "✓"
    check.TextColor3 = C.white
    check.TextSize = 14
    check.Parent = badge

    local sub = Instance.new("TextLabel")
    sub.Size = UDim2.new(1, -24, 0, 18)
    sub.Position = UDim2.fromOffset(14, 42)
    sub.BackgroundTransparency = 1
    sub.Font = Enum.Font.GothamMedium
    sub.Text = "BLUE DIVINE  •  V16"
    sub.TextColor3 = C.blueLight
    sub.TextSize = 10
    sub.TextXAlignment = Enum.TextXAlignment.Left
    sub.Parent = panel

    statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Size = UDim2.new(1, -24, 0, 24)
    statusLabel.Position = UDim2.fromOffset(14, 64)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.GothamSemibold
    statusLabel.TextColor3 = C.muted
    statusLabel.TextSize = 10
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Parent = panel

    local list = Instance.new("ScrollingFrame")
    list.Name = "Menu"
    list.Size = UDim2.new(1, -20, 0, 136)
    list.Position = UDim2.fromOffset(10, 94)
    list.BackgroundTransparency = 1
    list.BorderSizePixel = 0
    list.ScrollBarThickness = 3
    list.ScrollBarImageColor3 = C.blue
    list.CanvasSize = UDim2.new(0, 0, 0, 154)
    list.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list

    createButton(list, "VALKYRIE  •  ON / OFF", 1, function()
        valkyrieOn = not valkyrieOn
        if valkyrieOn then
            if character then buildValkyrie(character) end
        else
            removeValkyrie()
        end
        updateStatus()
    end)

    createButton(list, "BLUE AURA  •  ON / OFF", 2, function()
        auraOn = not auraOn
        if auraOn then
            if character then addAura(character) end
        else
            removeAura(character)
        end
        updateStatus()
    end)

    createButton(list, "RESET ALL VISUALS", 3, function()
        valkyrieOn = false
        auraOn = false
        removeValkyrie()
        removeAura(character)
        updateStatus()
    end)

    local footer = Instance.new("TextLabel")
    footer.Size = UDim2.new(1, -20, 0, 18)
    footer.Position = UDim2.new(0, 10, 1, -22)
    footer.BackgroundTransparency = 1
    footer.Font = Enum.Font.Gotham
    footer.Text = "LOCAL COSMETIC PREVIEW"
    footer.TextColor3 = C.muted
    footer.TextSize = 9
    footer.Parent = panel

    -- Drag the panel using its title area on touch or mouse.
    local dragging = false
    local dragInput, dragStart, startPos
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPos = panel.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)
    title.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch then
            dragInput = input
        end
    end)
    UserInputService.InputChanged:Connect(function(input)
        if dragging and (input == dragInput or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X,
                startPos.Y.Scale, startPos.Y.Offset + delta.Y)
        end
    end)

    updateStatus()
end

local function onCharacterAdded(char)
    character = char
    char:WaitForChild("Head", 10)
    char:WaitForChild("HumanoidRootPart", 10)
    task.wait(0.25)
    if valkyrieOn then buildValkyrie(char) end
    if auraOn then addAura(char) end
end

createGui()
player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then
    onCharacterAdded(player.Character)
end
