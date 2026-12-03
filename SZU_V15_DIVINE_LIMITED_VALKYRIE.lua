--[[
    SZU V15 | DIVINE LIMITED VALKYRIE
    Roblox Studio LocalScript
    Place in: StarterPlayer > StarterPlayerScripts

    Local-only cosmetic preview. This does NOT grant or modify Roblox Limited items,
    server-owned avatar data, or other players' characters.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local GUI_NAME = "SZU_V15_GUI"
local ACCESSORY_NAME = "SZU_V15_VALKYRIE"
local AURA_NAME = "SZU_V15_AURA"

local COLORS = {
    blue = Color3.fromRGB(35, 92, 190),
    blueLight = Color3.fromRGB(93, 170, 255),
    gold = Color3.fromRGB(255, 196, 65),
    goldLight = Color3.fromRGB(255, 229, 145),
    red = Color3.fromRGB(195, 35, 58),
    white = Color3.fromRGB(245, 249, 255),
    purple = Color3.fromRGB(151, 74, 255),
    purpleLight = Color3.fromRGB(205, 145, 255),
    dark = Color3.fromRGB(19, 15, 34),
}

local currentCharacter
local valkyrieEnabled = false
local auraEnabled = false
local gui
local statusLabel

local function makePart(parent, name, size, cframe, color, material, shape)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.CFrame = cframe
    part.Color = color
    part.Material = material or Enum.Material.SmoothPlastic
    part.Shape = shape or Enum.PartType.Block
    part.Anchored = false
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.Massless = true
    part.TopSurface = Enum.SurfaceType.Smooth
    part.BottomSurface = Enum.SurfaceType.Smooth
    part.Parent = parent
    return part
end

local function weldToHead(part, head)
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = head
    weld.Part1 = part
    weld.Parent = part
end

local function addFeather(model, head, name, localPosition, length, width, angle, color)
    -- Tapered feather silhouette built from a wedge plus a slim highlight.
    local base = head.CFrame
        * CFrame.new(localPosition)
        * CFrame.Angles(0, 0, math.rad(angle))

    local feather = makePart(
        model,
        name,
        Vector3.new(width, length, 0.16),
        base * CFrame.new(0, length * 0.42, 0),
        color,
        Enum.Material.SmoothPlastic
    )
    feather.Shape = Enum.PartType.Wedge
    weldToHead(feather, head)

    local highlight = makePart(
        model,
        name .. "_Highlight",
        Vector3.new(math.max(0.035, width * 0.12), length * 0.68, 0.025),
        base * CFrame.new(-width * 0.16, length * 0.42, -0.09),
        Color3.fromRGB(255, 255, 255),
        Enum.Material.SmoothPlastic
    )
    weldToHead(highlight, head)
end

local function buildValkyrie(character)
    local head = character:FindFirstChild("Head")
    if not head then return false end

    local old = character:FindFirstChild(ACCESSORY_NAME)
    if old then old:Destroy() end

    local model = Instance.new("Model")
    model.Name = ACCESSORY_NAME
    model.Parent = character

    -- Crown band: sits above the forehead and wraps across the head.
    local band = makePart(
        model, "Blue_Crown_Band",
        Vector3.new(1.62, 0.24, 0.34),
        head.CFrame * CFrame.new(0, 0.43, -0.34),
        COLORS.blue, Enum.Material.Metal
    )
    weldToHead(band, head)

    local frontRim = makePart(
        model, "Gold_Front_Rim",
        Vector3.new(1.68, 0.075, 0.39),
        head.CFrame * CFrame.new(0, 0.30, -0.35),
        COLORS.gold, Enum.Material.Metal
    )
    weldToHead(frontRim, head)

    local topRidge = makePart(
        model, "Gold_Top_Ridge",
        Vector3.new(1.35, 0.07, 0.24),
        head.CFrame * CFrame.new(0, 0.56, -0.34),
        COLORS.goldLight, Enum.Material.Metal
    )
    weldToHead(topRidge, head)

    -- Center jewel and its small gold setting.
    local setting = makePart(
        model, "Center_Jewel_Setting",
        Vector3.new(0.34, 0.34, 0.12),
        head.CFrame * CFrame.new(0, 0.48, -0.57),
        COLORS.gold, Enum.Material.Metal, Enum.PartType.Ball
    )
    weldToHead(setting, head)

    local jewel = makePart(
        model, "Blue_Center_Gem",
        Vector3.new(0.21, 0.25, 0.12),
        head.CFrame * CFrame.new(0, 0.49, -0.65),
        COLORS.blueLight, Enum.Material.Neon, Enum.PartType.Ball
    )
    weldToHead(jewel, head)

    -- Symmetrical temple medallions with red center gems.
    for _, side in ipairs({-1, 1}) do
        local x = side * 0.78
        local disc = makePart(
            model, side < 0 and "Left_Gold_Temple_Disc" or "Right_Gold_Temple_Disc",
            Vector3.new(0.43, 0.43, 0.16),
            head.CFrame * CFrame.new(x, 0.22, -0.20),
            COLORS.gold, Enum.Material.Metal, Enum.PartType.Cylinder
        )
        disc.CFrame = disc.CFrame * CFrame.Angles(0, 0, math.rad(90))
        weldToHead(disc, head)

        local gem = makePart(
            model, side < 0 and "Left_Red_Gem" or "Right_Red_Gem",
            Vector3.new(0.22, 0.22, 0.13),
            head.CFrame * CFrame.new(x, 0.22, -0.30),
            COLORS.red, Enum.Material.Neon, Enum.PartType.Ball
        )
        weldToHead(gem, head)

        -- Four swept feather blades on each side, fanning upward/outward.
        local featherData = {
            {0.84, 0.70, 0.20, 18},
            {1.00, 0.94, 0.18, 31},
            {1.13, 1.14, 0.16, 43},
            {1.23, 1.30, 0.14, 54},
        }
        for index, data in ipairs(featherData) do
            local outward = side * data[1]
            local tilt = side * -data[4]
            addFeather(
                model, head,
                (side < 0 and "Left_Feather_" or "Right_Feather_") .. index,
                Vector3.new(outward, data[2], -0.08),
                data[2] * 1.25,
                data[3],
                tilt,
                index % 2 == 0 and COLORS.white or Color3.fromRGB(224, 235, 255)
            )
        end
    end

    -- Small gold details across the brow.
    for index = -2, 2 do
        local stud = makePart(
            model, "Brow_Gold_Stud",
            Vector3.new(0.075, 0.075, 0.075),
            head.CFrame * CFrame.new(index * 0.25, 0.33, -0.57),
            COLORS.goldLight, Enum.Material.Neon, Enum.PartType.Ball
        )
        weldToHead(stud, head)
    end

    return true
end

local function removeValkyrie(character)
    local target = character or currentCharacter
    if not target then return end
    local item = target:FindFirstChild(ACCESSORY_NAME)
    if item then item:Destroy() end
end

local function addAura(character)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end

    local old = root:FindFirstChild(AURA_NAME)
    if old then old:Destroy() end

    local attachment = Instance.new("Attachment")
    attachment.Name = AURA_NAME
    attachment.Parent = root

    local particles = Instance.new("ParticleEmitter")
    particles.Name = "SZU_Purple_Sparkles"
    particles.Texture = "rbxasset://textures/particles/sparkles_main.dds"
    particles.Color = ColorSequence.new(COLORS.purpleLight, COLORS.purple)
    particles.LightEmission = 0.8
    particles.Rate = 18
    particles.Lifetime = NumberRange.new(0.7, 1.35)
    particles.Speed = NumberRange.new(0.35, 1.1)
    particles.SpreadAngle = Vector2.new(180, 180)
    particles.Size = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.16),
        NumberSequenceKeypoint.new(0.5, 0.10),
        NumberSequenceKeypoint.new(1, 0)
    })
    particles.Transparency = NumberSequence.new({
        NumberSequenceKeypoint.new(0, 0.12),
        NumberSequenceKeypoint.new(1, 1)
    })
    particles.Parent = attachment

    local light = Instance.new("PointLight")
    light.Name = "SZU_Aura_Light"
    light.Color = COLORS.purple
    light.Brightness = 0.7
    light.Range = 8
    light.Parent = attachment
end

local function removeAura(character)
    local root = character and character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local aura = root:FindFirstChild(AURA_NAME)
    if aura then aura:Destroy() end
end

local function updateStatus()
    if not statusLabel then return end
    statusLabel.Text = string.format(
        "VALKYRIE: %s    AURA: %s",
        valkyrieEnabled and "ON" or "OFF",
        auraEnabled and "ON" or "OFF"
    )
end

local function makeButton(parent, text, order, callback)
    local button = Instance.new("TextButton")
    button.Name = text:gsub("%W", "") .. "Button"
    button.LayoutOrder = order
    button.Size = UDim2.new(1, -16, 0, 42)
    button.BackgroundColor3 = Color3.fromRGB(45, 31, 72)
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamSemibold
    button.Text = text
    button.TextColor3 = Color3.fromRGB(250, 245, 255)
    button.TextSize = 14
    button.AutoButtonColor = true
    button.Parent = parent

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 10)
    corner.Parent = button

    local stroke = Instance.new("UIStroke")
    stroke.Color = COLORS.purple
    stroke.Transparency = 0.45
    stroke.Thickness = 1
    stroke.Parent = button

    button.Activated:Connect(callback)
    return button
end

local function createGui()
    local old = playerGui:FindFirstChild(GUI_NAME)
    if old then old:Destroy() end

    gui = Instance.new("ScreenGui")
    gui.Name = GUI_NAME
    gui.ResetOnSpawn = false
    gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
    gui.Parent = playerGui

    local panel = Instance.new("Frame")
    panel.Name = "MainPanel"
    panel.Size = UDim2.fromOffset(270, 260)
    panel.Position = UDim2.new(0, 24, 0.42, 0)
    panel.BackgroundColor3 = COLORS.dark
    panel.BorderSizePixel = 0
    panel.Parent = gui

    local corner = Instance.new("UICorner")
    corner.CornerRadius = UDim.new(0, 14)
    corner.Parent = panel

    local stroke = Instance.new("UIStroke")
    stroke.Color = COLORS.purple
    stroke.Thickness = 1.5
    stroke.Parent = panel

    local title = Instance.new("TextLabel")
    title.Name = "Title"
    title.Size = UDim2.new(1, -20, 0, 38)
    title.Position = UDim2.fromOffset(12, 5)
    title.BackgroundTransparency = 1
    title.Font = Enum.Font.GothamBlack
    title.Text = "SZU  √  DIVINE"
    title.TextColor3 = COLORS.purpleLight
    title.TextSize = 19
    title.TextXAlignment = Enum.TextXAlignment.Left
    title.Parent = panel

    statusLabel = Instance.new("TextLabel")
    statusLabel.Name = "Status"
    statusLabel.Size = UDim2.new(1, -24, 0, 28)
    statusLabel.Position = UDim2.fromOffset(12, 42)
    statusLabel.BackgroundTransparency = 1
    statusLabel.Font = Enum.Font.Gotham
    statusLabel.TextColor3 = Color3.fromRGB(218, 205, 238)
    statusLabel.TextSize = 11
    statusLabel.TextXAlignment = Enum.TextXAlignment.Left
    statusLabel.Parent = panel

    local list = Instance.new("Frame")
    list.Name = "Buttons"
    list.Size = UDim2.new(1, -16, 0, 170)
    list.Position = UDim2.fromOffset(8, 76)
    list.BackgroundTransparency = 1
    list.Parent = panel

    local layout = Instance.new("UIListLayout")
    layout.Padding = UDim.new(0, 8)
    layout.SortOrder = Enum.SortOrder.LayoutOrder
    layout.Parent = list

    makeButton(list, "VALKYRIE  •  ON / OFF", 1, function()
        valkyrieEnabled = not valkyrieEnabled
        if valkyrieEnabled then
            if currentCharacter then buildValkyrie(currentCharacter) end
        else
            removeValkyrie()
        end
        updateStatus()
    end)

    makeButton(list, "PURPLE AURA  •  ON / OFF", 2, function()
        auraEnabled = not auraEnabled
        if auraEnabled then
            if currentCharacter then addAura(currentCharacter) end
        else
            removeAura(currentCharacter)
        end
        updateStatus()
    end)

    makeButton(list, "RESET ALL VISUALS", 3, function()
        valkyrieEnabled = false
        auraEnabled = false
        removeValkyrie()
        removeAura(currentCharacter)
        updateStatus()
    end)

    local footer = Instance.new("TextLabel")
    footer.Size = UDim2.new(1, -20, 0, 18)
    footer.Position = UDim2.new(0, 10, 1, -21)
    footer.BackgroundTransparency = 1
    footer.Font = Enum.Font.Gotham
    footer.Text = "LOCAL COSMETIC PREVIEW"
    footer.TextColor3 = Color3.fromRGB(145, 128, 170)
    footer.TextSize = 9
    footer.Parent = panel

    -- Drag panel on desktop and mobile.
    local dragging = false
    local dragStart, startPosition
    title.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1
            or input.UserInputType == Enum.UserInputType.Touch then
            dragging = true
            dragStart = input.Position
            startPosition = panel.Position
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    dragging = false
                end
            end)
        end
    end)

    game:GetService("UserInputService").InputChanged:Connect(function(input)
        if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement
            or input.UserInputType == Enum.UserInputType.Touch) then
            local delta = input.Position - dragStart
            panel.Position = UDim2.new(
                startPosition.X.Scale,
                startPosition.X.Offset + delta.X,
                startPosition.Y.Scale,
                startPosition.Y.Offset + delta.Y
            )
        end
    end)

    updateStatus()
end

local function onCharacterAdded(character)
    currentCharacter = character
    character:WaitForChild("Head", 10)
    character:WaitForChild("HumanoidRootPart", 10)

    task.wait(0.35)
    if valkyrieEnabled then buildValkyrie(character) end
    if auraEnabled then addAura(character) end
end

createGui()

player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then
    onCharacterAdded(player.Character)
end
