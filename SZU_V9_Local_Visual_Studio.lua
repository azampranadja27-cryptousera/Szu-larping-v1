-- SZU V9 | Aether & Azam
-- SAFE LOCAL VISUAL PREVIEW for Roblox Studio.
-- Place this LocalScript in StarterPlayer > StarterPlayerScripts.
-- Cosmetic previews are client-only and do not grant real avatar items.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("SZU_V9")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SZU_V9"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(300, 350)
frame.Position = UDim2.new(0.5, -150, 0.5, -175)
frame.BackgroundColor3 = Color3.fromRGB(17, 23, 37)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 17)

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(45, 145, 255)
stroke.Thickness = 1.5
stroke.Parent = frame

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

-- Header / drag handle
local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundTransparency = 1
header.Parent = frame

label(header, "❄ SZU", UDim2.fromOffset(115, 34),
    UDim2.fromOffset(16, 5), Color3.fromRGB(235, 245, 255), 23)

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

label(frame, "LOCAL AVATAR VISUAL HUB", UDim2.new(1, -20, 0, 20),
    UDim2.fromOffset(10, 47), Color3.fromRGB(170, 195, 225), 11)

local status = label(frame, "Ready • local preview only",
    UDim2.new(1, -24, 0, 34), UDim2.fromOffset(12, 72),
    Color3.fromRGB(135, 220, 170), 11)
status.TextWrapped = true

local originalParts = {}
local originalDecals = {}
local active = {Headless = false, Korblox = false, Dominus = false, Tag = true}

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

local function setHeadFaceHidden(head, hidden)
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

local function clearChild(character, name)
    local item = character and character:FindFirstChild(name)
    if item then item:Destroy() end
end

local function getCharacter()
    local character = player.Character
    if not character then
        status.Text = "Character belum siap."
        return nil
    end
    return character
end

local function makeTag(character, enabled)
    clearChild(character, "SZU_NameTag")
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
    text.TextStrokeTransparency = 0.25
    text.Font = Enum.Font.GothamBold
    text.TextScaled = true
    text.Parent = billboard
end

local function makeDominusPreview(character, enabled)
    clearChild(character, "SZU_DominusPreview")
    if not enabled then return end

    local head = character:FindFirstChild("Head")
    if not head then return end

    local crown = Instance.new("Part")
    crown.Name = "SZU_DominusPreview"
    crown.Shape = Enum.PartType.Ball
    crown.Size = Vector3.new(0.75, 0.75, 0.75)
    crown.Material = Enum.Material.Neon
    crown.Color = Color3.fromRGB(55, 150, 255)
    crown.Transparency = 0.12
    crown.CanCollide = false
    crown.CanTouch = false
    crown.CanQuery = false
    crown.Massless = true
    crown.CFrame = head.CFrame * CFrame.new(0, 0.9, 0)
    crown.Parent = character

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = head
    weld.Part1 = crown
    weld.Parent = crown
end

local function restoreAll()
    for part, value in pairs(originalParts) do
        if part and part.Parent then
            part.LocalTransparencyModifier = value
        end
    end
    for decal, value in pairs(originalDecals) do
        if decal and decal.Parent then
            decal.Transparency = value
        end
    end
    table.clear(originalParts)
    table.clear(originalDecals)

    local character = player.Character
    clearChild(character, "SZU_DominusPreview")
    clearChild(character, "SZU_NameTag")
    active.Headless = false
    active.Korblox = false
    active.Dominus = false
    active.Tag = false
end

local function toggleHeadless()
    local character = getCharacter()
    if not character then return end
    active.Headless = not active.Headless
    local head = character:FindFirstChild("Head")
    setHidden(head, active.Headless)
    setHeadFaceHidden(head, active.Headless)
    status.Text = active.Headless and "Headless-style preview ON • local." or "Headless-style preview OFF."
end

local function toggleKorblox()
    local character = getCharacter()
    if not character then return end
    active.Korblox = not active.Korblox
    local lower = character:FindFirstChild("LeftLowerLeg") or character:FindFirstChild("Left Leg")
    local foot = character:FindFirstChild("LeftFoot")
    setHidden(lower, active.Korblox)
    setHidden(foot, active.Korblox)
    status.Text = active.Korblox and "Korblox-style preview ON • local." or "Korblox-style preview OFF."
end

local function toggleDominus()
    local character = getCharacter()
    if not character then return end
    active.Dominus = not active.Dominus
    makeDominusPreview(character, active.Dominus)
    status.Text = active.Dominus and "Dominus-inspired preview ON." or "Dominus preview OFF."
end

local function toggleTag()
    local character = getCharacter()
    if not character then return end
    active.Tag = not active.Tag
    makeTag(character, active.Tag)
    status.Text = active.Tag and "SZU ✓ name tag ON • local." or "SZU name tag OFF."
end

local function makeButton(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size = UDim2.new(1, -28, 0, 39)
    b.Position = UDim2.fromOffset(14, y)
    b.BackgroundColor3 = Color3.fromRGB(36, 53, 78)
    b.TextColor3 = Color3.fromRGB(245, 248, 255)
    b.Text = text
    b.TextSize = 13
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true
    b.Parent = frame
    Instance.new("UICorner", b).CornerRadius = UDim.new(0, 10)
    b.Activated:Connect(callback)
    return b
end

makeButton("HEADLESS STYLE  •  TOGGLE", 116, toggleHeadless)
makeButton("KORBLOX STYLE  •  TOGGLE", 162, toggleKorblox)
makeButton("DOMINUS PREVIEW  •  TOGGLE", 208, toggleDominus)
makeButton("SZU ✓ NAME TAG  •  TOGGLE", 254, toggleTag)
makeButton("RESET ALL VISUALS", 300, function()
    restoreAll()
    status.Text = "All local visuals reset."
end)

label(frame, "Developed by Aether & Azam",
    UDim2.new(1, -10, 0, 18), UDim2.fromOffset(5, 329),
    Color3.fromRGB(150, 170, 200), 10)

-- Minimize hides content while keeping the header available.
local minimized = false
minimize.Activated:Connect(function()
    minimized = not minimized
    for _, child in ipairs(frame:GetChildren()) do
        if child ~= header and child:IsA("GuiObject") then
            child.Visible = not minimized
        end
    end
    frame.Size = minimized and UDim2.fromOffset(300, 48) or UDim2.fromOffset(300, 350)
    minimize.Text = minimized and "+" or "—"
end)

-- Drag from the header only, so buttons remain easy to tap.
local dragging = false
local dragStart
local startPosition
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = frame.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if not dragging then return end
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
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
