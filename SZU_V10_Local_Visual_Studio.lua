-- SZU V10 | Aether & Azam
-- Local-only cosmetic preview for your own Roblox character.
-- Install as a LocalScript in StarterPlayer > StarterPlayerScripts.
-- This does not grant catalog items or change other players' avatars.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("SZU_V10")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SZU_V10"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(310, 438)
frame.Position = UDim2.new(0.5, -155, 0.5, -219)
frame.BackgroundColor3 = Color3.fromRGB(15, 21, 35)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 17)

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(50, 145, 255)
outline.Thickness = 1.6
outline.Parent = frame

local function label(parent, text, size, pos, color, textSize)
    local obj = Instance.new("TextLabel")
    obj.BackgroundTransparency = 1
    obj.Size = size
    obj.Position = pos
    obj.Font = Enum.Font.GothamBold
    obj.Text = text
    obj.TextColor3 = color
    obj.TextSize = textSize
    obj.Parent = parent
    return obj
end

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundTransparency = 1
header.Parent = frame

label(header, "❄ SZU", UDim2.fromOffset(115, 34), UDim2.fromOffset(16, 5),
    Color3.fromRGB(235, 245, 255), 23)

local badge = Instance.new("Frame")
badge.Size = UDim2.fromOffset(20, 20)
badge.Position = UDim2.fromOffset(119, 12)
badge.BackgroundColor3 = Color3.fromRGB(32, 145, 255)
badge.BorderSizePixel = 0
badge.Parent = header
Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
label(badge, "✓", UDim2.fromScale(1, 1), UDim2.fromOffset(0, -1),
    Color3.new(1, 1, 1), 14)

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 30)
minimize.Position = UDim2.new(1, -40, 0, 8)
minimize.BackgroundColor3 = Color3.fromRGB(42, 61, 88)
minimize.Text = "—"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.Font = Enum.Font.GothamBold
minimize.TextSize = 18
minimize.Parent = header
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 8)

label(frame, "LOCAL AVATAR VISUAL HUB • V10",
    UDim2.new(1, -20, 0, 20), UDim2.fromOffset(10, 47),
    Color3.fromRGB(170, 195, 225), 11)

local status = label(frame, "Ready • previews visible only to you",
    UDim2.new(1, -24, 0, 32), UDim2.fromOffset(12, 70),
    Color3.fromRGB(135, 220, 170), 10)
status.TextWrapped = true

local active = {
    Headless = false, Korblox = false, Dominus = false,
    Valkyrie = false, Money = false, Lightning = false, Tag = true
}
local originalParts, originalDecals = {}, {}
local effectFolder
local animationConnection
local effectObjects = {}

local function characterNow()
    return player.Character
end

local function clearNamed(character, name)
    local found = character and character:FindFirstChild(name)
    if found then found:Destroy() end
end

local function rememberPart(part)
    if part and part:IsA("BasePart") and originalParts[part] == nil then
        originalParts[part] = part.LocalTransparencyModifier
    end
end

local function setHidden(part, hidden)
    if not (part and part:IsA("BasePart")) then return end
    rememberPart(part)
    part.LocalTransparencyModifier = hidden and 1 or originalParts[part]
end

local function setFaceHidden(head, hidden)
    if not head then return end
    for _, child in ipairs(head:GetChildren()) do
        if child:IsA("Decal") or child:IsA("Texture") then
            if originalDecals[child] == nil then
                originalDecals[child] = child.Transparency
            end
            child.Transparency = hidden and 1 or originalDecals[child]
        end
    end
end

local function makeTag(character, enabled)
    clearNamed(character, "SZU_NameTag")
    if not enabled then return end
    local head = character:FindFirstChild("Head")
    if not head then return end
    local billboard = Instance.new("BillboardGui")
    billboard.Name = "SZU_NameTag"
    billboard.Adornee = head
    billboard.AlwaysOnTop = true
    billboard.Size = UDim2.fromOffset(150, 34)
    billboard.StudsOffset = Vector3.new(0, 2.5, 0)
    billboard.MaxDistance = 100
    billboard.Parent = character
    local text = Instance.new("TextLabel")
    text.Size = UDim2.fromScale(1, 1)
    text.BackgroundTransparency = 1
    text.Text = "SZU ✓"
    text.TextColor3 = Color3.fromRGB(65, 170, 255)
    text.TextStrokeTransparency = 0.2
    text.Font = Enum.Font.GothamBold
    text.TextScaled = true
    text.Parent = billboard
end

local function part(parent, name, size, color, material, cf, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Color = color
    p.Material = material or Enum.Material.Metal
    p.CFrame = cf
    p.Anchored = false
    p.CanCollide = false
    p.CanTouch = false
    p.CanQuery = false
    p.Massless = true
    p.TopSurface = Enum.SurfaceType.Smooth
    p.BottomSurface = Enum.SurfaceType.Smooth
    if shape then p.Shape = shape end
    p.Parent = parent
    return p
end

local function attach(parent, head, name, size, color, material, offset, shape)
    local p = part(parent, name, size, color, material, head.CFrame * offset, shape)
    local weld = Instance.new("WeldConstraint")
    weld.Part0 = head
    weld.Part1 = p
    weld.Parent = p
    return p
end

local function makeHeadwear(character, style, enabled)
    clearNamed(character, "SZU_" .. style)
    if not enabled then return end
    local head = character:FindFirstChild("Head")
    if not head then return end

    local folder = Instance.new("Folder")
    folder.Name = "SZU_" .. style
    folder.Parent = character

    if style == "DominusPreview" then
        local dark = Color3.fromRGB(25, 35, 58)
        local blue = Color3.fromRGB(65, 155, 255)
        local silver = Color3.fromRGB(180, 215, 255)
        attach(folder, head, "HoodTop", Vector3.new(1.45, 0.38, 1.15),
            dark, Enum.Material.Metal, CFrame.new(0, 0.43, 0))
        attach(folder, head, "FrontVisor", Vector3.new(1.18, 0.22, 0.18),
            blue, Enum.Material.Neon, CFrame.new(0, 0.19, -0.53))
        for _, side in ipairs({-1, 1}) do
            local horn = attach(folder, head, "DominusFlare",
                Vector3.new(0.22, 0.9, 0.22), silver, Enum.Material.Metal,
                CFrame.new(side * 0.66, 0.12, 0) * CFrame.Angles(0, 0, math.rad(side * -28)))
            horn.Shape = Enum.PartType.Cylinder
        end
        attach(folder, head, "CenterGem", Vector3.new(0.28, 0.28, 0.16),
            blue, Enum.Material.Neon, CFrame.new(0, 0.34, -0.63), Enum.PartType.Ball)
    elseif style == "ValkyriePreview" then
        local gold = Color3.fromRGB(218, 174, 70)
        local pale = Color3.fromRGB(255, 226, 145)
        attach(folder, head, "GoldCirclet", Vector3.new(1.42, 0.16, 1.08),
            gold, Enum.Material.Metal, CFrame.new(0, 0.42, 0))
        attach(folder, head, "FrontPlate", Vector3.new(0.48, 0.34, 0.16),
            pale, Enum.Material.Metal, CFrame.new(0, 0.48, -0.53))
        for _, side in ipairs({-1, 1}) do
            local horn = attach(folder, head, "ValkyrieWing",
                Vector3.new(0.2, 0.95, 0.2), gold, Enum.Material.Metal,
                CFrame.new(side * 0.64, 0.62, 0.02) *
                CFrame.Angles(0, 0, math.rad(side * -38)),
                Enum.PartType.Cylinder)
            horn.Shape = Enum.PartType.Cylinder
            attach(folder, head, "WingTip", Vector3.new(0.24, 0.24, 0.24),
                pale, Enum.Material.Metal,
                CFrame.new(side * 0.93, 1.0, 0.02), Enum.PartType.Ball)
        end
    end
end

local function stopAura()
    if animationConnection then
        animationConnection:Disconnect()
        animationConnection = nil
    end
    local character = characterNow()
    clearNamed(character, "SZU_Aura")
    effectFolder = nil
    table.clear(effectObjects)
end

local function makeAura(kind, enabled)
    local character = characterNow()
    if not character then return end
    if kind == "Money" then active.Money = enabled else active.Lightning = enabled end
    stopAura()
    if not enabled then
        status.Text = kind .. " aura OFF."
        return
    end

    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then status.Text = "Character belum siap."; return end

    effectFolder = Instance.new("Folder")
    effectFolder.Name = "SZU_Aura"
    effectFolder.Parent = character

    if kind == "Money" then
        for i = 1, 8 do
            local billboard = Instance.new("BillboardGui")
            billboard.Name = "MoneyBillboard"
            billboard.Size = UDim2.fromOffset(34, 34)
            billboard.AlwaysOnTop = true
            billboard.Parent = effectFolder
            local adornee = Instance.new("Part")
            adornee.Name = "MoneyAnchor"
            adornee.Size = Vector3.new(0.1, 0.1, 0.1)
            adornee.Transparency = 1
            adornee.Anchored = true
            adornee.CanCollide = false
            adornee.Parent = effectFolder
            billboard.Adornee = adornee
            local icon = Instance.new("TextLabel")
            icon.Size = UDim2.fromScale(1, 1)
            icon.BackgroundTransparency = 1
            icon.Text = (i % 2 == 0) and "$" or "💸"
            icon.TextColor3 = Color3.fromRGB(110, 255, 145)
            icon.TextStrokeTransparency = 0.25
            icon.TextScaled = true
            icon.Font = Enum.Font.GothamBlack
            icon.Parent = billboard
            table.insert(effectObjects, {anchor = adornee, index = i})
        end
    else
        local electric = Color3.fromRGB(65, 190, 255)
        for i = 1, 6 do
            local bolt = Instance.new("Part")
            bolt.Name = "LightningBolt"
            bolt.Size = Vector3.new(0.09, 1.25, 0.09)
            bolt.Material = Enum.Material.Neon
            bolt.Color = electric
            bolt.Transparency = 0.08
            bolt.Anchored = true
            bolt.CanCollide = false
            bolt.CanTouch = false
            bolt.CanQuery = false
            bolt.Parent = effectFolder
            table.insert(effectObjects, {bolt = bolt, index = i})
        end
    end

    local started = os.clock()
    animationConnection = RunService.RenderStepped:Connect(function()
        if not root.Parent or not effectFolder or not effectFolder.Parent then
            stopAura()
            return
        end
        local t = os.clock() - started
        for _, item in ipairs(effectObjects) do
            local angle = t * 1.7 + item.index * (math.pi * 2 / #effectObjects)
            local radius = kind == "Money" and 1.55 or 1.25
            local y = 0.8 + math.sin(t * 2 + item.index) * 0.45
            local pos = root.Position + Vector3.new(math.cos(angle) * radius, y, math.sin(angle) * radius)
            if item.anchor then
                item.anchor.CFrame = CFrame.new(pos)
            elseif item.bolt then
                item.bolt.CFrame = CFrame.new(pos) * CFrame.Angles(
                    math.sin(t * 5 + item.index) * 0.35, angle, math.cos(t * 4 + item.index) * 0.25)
                item.bolt.Transparency = 0.12 + math.abs(math.sin(t * 8 + item.index)) * 0.35
            end
        end
    end)
    status.Text = kind .. " aura ON • local preview."
end

local function restoreAll()
    stopAura()
    local character = characterNow()
    for obj, value in pairs(originalParts) do
        if obj and obj.Parent then obj.LocalTransparencyModifier = value end
    end
    for obj, value in pairs(originalDecals) do
        if obj and obj.Parent then obj.Transparency = value end
    end
    table.clear(originalParts)
    table.clear(originalDecals)
    for _, name in ipairs({"SZU_DominusPreview", "SZU_ValkyriePreview", "SZU_NameTag"}) do
        clearNamed(character, name)
    end
    active.Headless = false
    active.Korblox = false
    active.Dominus = false
    active.Valkyrie = false
    active.Money = false
    active.Lightning = false
    active.Tag = false
end

local function toggleBody(style)
    local character = characterNow()
    if not character then status.Text = "Character belum siap."; return end
    local head = character:FindFirstChild("Head")
    if style == "Headless" then
        active.Headless = not active.Headless
        setHidden(head, active.Headless)
        setFaceHidden(head, active.Headless)
    else
        active.Korblox = not active.Korblox
        local lower = character:FindFirstChild("LeftLowerLeg") or character:FindFirstChild("Left Leg")
        setHidden(lower, active.Korblox)
        setHidden(character:FindFirstChild("LeftFoot"), active.Korblox)
    end
    status.Text = style .. " style " .. (active[style] and "ON" or "OFF") .. " • local."
end

local function toggleHeadwear(style)
    local character = characterNow()
    if not character then status.Text = "Character belum siap."; return end
    active[style] = not active[style]
    makeHeadwear(character, style .. "Preview", active[style])
    status.Text = style .. " preview " .. (active[style] and "ON" or "OFF") .. "."
end

local function toggleTag()
    local character = characterNow()
    if not character then return end
    active.Tag = not active.Tag
    makeTag(character, active.Tag)
    status.Text = active.Tag and "SZU ✓ tag ON • local." or "SZU tag OFF."
end

local function makeButton(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -28, 0, 34)
    b.Position = UDim2.fromOffset(14, y)
    b.BackgroundColor3 = Color3.fromRGB(36, 53, 78)
    b.TextColor3 = Color3.fromRGB(245, 248, 255)
    b.Text = text
    b.TextSize = 12
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 9)
    b.Activated:Connect(callback)
    return b
end

makeButton("HEADLESS STYLE  •  TOGGLE", 108, function() toggleBody("Headless") end)
makeButton("KORBLOX STYLE  •  TOGGLE", 148, function() toggleBody("Korblox") end)
makeButton("DOMINUS HELM  •  TOGGLE", 188, function() toggleHeadwear("Dominus") end)
makeButton("VALKYRIE HELM  •  TOGGLE", 228, function() toggleHeadwear("Valkyrie") end)
makeButton("💸 MONEY AURA  •  TOGGLE", 268, function()
    makeAura("Money", not active.Money)
end)
makeButton("⚡ LIGHTNING AURA  •  TOGGLE", 308, function()
    makeAura("Lightning", not active.Lightning)
end)
makeButton("SZU ✓ NAME TAG  •  TOGGLE", 348, toggleTag)
makeButton("RESET ALL VISUALS", 388, function()
    restoreAll()
    status.Text = "All local visuals reset."
end)

label(frame, "Developed by Aether & Azam",
    UDim2.new(1, -10, 0, 16), UDim2.fromOffset(5, 420),
    Color3.fromRGB(150, 170, 200), 9)

local minimized = false
minimize.Activated:Connect(function()
    minimized = not minimized
    for _, child in ipairs(frame:GetChildren()) do
        if child ~= header and child:IsA("GuiObject") then
            child.Visible = not minimized
        end
    end
    frame.Size = minimized and UDim2.fromOffset(310, 48) or UDim2.fromOffset(310, 438)
    minimize.Text = minimized and "+" or "—"
end)

local dragging, dragStart, startPosition = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y)
    end
end)

local function onCharacterAdded(character)
    restoreAll()
    task.defer(function()
        if character == player.Character then
            makeTag(character, true)
            active.Tag = true
        end
    end)
end

player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then
    makeTag(player.Character, true)
    active.Tag = true
end

gui.Destroying:Connect(restoreAll)
