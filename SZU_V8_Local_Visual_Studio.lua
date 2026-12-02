-- SZU V8 | Aether & Azam
-- Roblox Studio LocalScript | LOCAL-ONLY cosmetic preview
-- Place in StarterPlayer > StarterPlayerScripts.
-- These are visual approximations on this client, not real avatar items
-- and they do not change what other players see.

local Players = game:GetService("Players")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("SZU_V8")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SZU_V8"
gui.ResetOnSpawn = false
gui.Parent = playerGui

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(290, 330)
frame.Position = UDim2.new(0.5, -145, 0.5, -165)
frame.BackgroundColor3 = Color3.fromRGB(18, 23, 36)
frame.BorderSizePixel = 0
frame.Parent = gui
Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 16)

local outline = Instance.new("UIStroke")
outline.Color = Color3.fromRGB(45, 145, 255)
outline.Thickness = 1.5
outline.Parent = frame

local function makeLabel(parent, text, size, pos, color, textSize)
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

makeLabel(frame, "❄ SZU", UDim2.fromOffset(125, 34),
    UDim2.fromOffset(18, 7), Color3.fromRGB(225, 240, 255), 23)

-- TikTok-inspired verification-style badge (fan-made, not an official verification).
local badge = Instance.new("Frame")
badge.Size = UDim2.fromOffset(19, 19)
badge.Position = UDim2.fromOffset(143, 14)
badge.BackgroundColor3 = Color3.fromRGB(32, 145, 255)
badge.BorderSizePixel = 0
badge.Parent = frame
Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
local badgeCheck = makeLabel(badge, "✓", UDim2.fromScale(1, 1),
    UDim2.fromOffset(0, -1), Color3.new(1, 1, 1), 14)

makeLabel(frame, "LOCAL AVATAR VISUAL HUB", UDim2.new(1, -20, 0, 20),
    UDim2.fromOffset(10, 43), Color3.fromRGB(170, 195, 225), 11)

local status = makeLabel(frame, "Ready • local preview only",
    UDim2.new(1, -24, 0, 34), UDim2.fromOffset(12, 68),
    Color3.fromRGB(135, 220, 170), 11)
status.TextWrapped = true

local original = {}
local active = {Headless = false, Korblox = false, Dominus = false}
local currentCharacter

local function remember(part)
    if part and part:IsA("BasePart") and original[part] == nil then
        original[part] = part.LocalTransparencyModifier
    end
end

local function restoreAll()
    for part, value in pairs(original) do
        if part and part.Parent then
            part.LocalTransparencyModifier = value
        end
    end
    table.clear(original)
    for key in pairs(active) do active[key] = false end
end

local function getCharacter()
    local character = player.Character
    if not character then
        status.Text = "Character belum siap."
        return nil
    end
    return character
end

local function setLocalHidden(part, hidden)
    if not part or not part:IsA("BasePart") then return end
    remember(part)
    part.LocalTransparencyModifier = hidden and 1 or (original[part] or 0)
end

local function clearDecor(name)
    local character = player.Character
    local oldDecor = character and character:FindFirstChild(name)
    if oldDecor then oldDecor:Destroy() end
end

local function makeDominusPreview(character, enabled)
    clearDecor("SZU_DominusPreview")
    if not enabled then return end

    local head = character:FindFirstChild("Head")
    if not head then return end

    local crown = Instance.new("Part")
    crown.Name = "SZU_DominusPreview"
    crown.Shape = Enum.PartType.Ball
    crown.Size = Vector3.new(0.8, 0.8, 0.8)
    crown.Material = Enum.Material.Neon
    crown.Color = Color3.fromRGB(55, 150, 255)
    crown.Transparency = 0.12
    crown.CanCollide = false
    crown.CanTouch = false
    crown.CanQuery = false
    crown.Massless = true
    crown.CFrame = head.CFrame * CFrame.new(0, 0.85, 0)
    crown.Parent = character

    local weld = Instance.new("WeldConstraint")
    weld.Part0 = head
    weld.Part1 = crown
    weld.Parent = crown
end

local function toggleHeadless()
    local character = getCharacter()
    if not character then return end
    active.Headless = not active.Headless
    setLocalHidden(character:FindFirstChild("Head"), active.Headless)
    status.Text = active.Headless and "Headless-style preview ON (local)." or "Headless-style preview OFF."
end

local function toggleKorblox()
    local character = getCharacter()
    if not character then return end
    active.Korblox = not active.Korblox
    local leg = character:FindFirstChild("LeftLowerLeg") or character:FindFirstChild("Left Leg")
    local foot = character:FindFirstChild("LeftFoot")
    setLocalHidden(leg, active.Korblox)
    setLocalHidden(foot, active.Korblox)
    status.Text = active.Korblox and "Korblox-style leg preview ON (local)." or "Korblox-style leg preview OFF."
end

local function toggleDominus()
    local character = getCharacter()
    if not character then return end
    active.Dominus = not active.Dominus
    makeDominusPreview(character, active.Dominus)
    status.Text = active.Dominus and "Dominus-inspired blue orb preview ON." or "Dominus preview OFF."
end

local function button(text, y, callback)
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
    b.MouseButton1Click:Connect(callback)
    return b
end

button("HEADLESS STYLE  •  TOGGLE", 111, toggleHeadless)
button("KORBLOX STYLE  •  TOGGLE", 157, toggleKorblox)
button("DOMINUS PREVIEW  •  TOGGLE", 203, toggleDominus)
button("RESET ALL VISUALS", 249, function()
    restoreAll()
    clearDecor("SZU_DominusPreview")
    status.Text = "All local visuals reset."
end)

makeLabel(frame, "Developed by Aether & Azam",
    UDim2.new(1, -10, 0, 20), UDim2.fromOffset(5, 299),
    Color3.fromRGB(150, 170, 200), 10)

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 30)
minimize.Position = UDim2.new(1, -39, 0, 8)
minimize.BackgroundColor3 = Color3.fromRGB(42, 61, 88)
minimize.Text = "—"
minimize.TextColor3 = Color3.new(1, 1, 1)
minimize.Font = Enum.Font.GothamBold
minimize.TextSize = 18
minimize.Parent = frame
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 8)

local minimized = false
minimize.MouseButton1Click:Connect(function()
    minimized = not minimized
    for _, child in ipairs(frame:GetChildren()) do
        if child ~= minimize and child:IsA("GuiObject") then
            child.Visible = not minimized
        end
    end
    frame.Size = minimized and UDim2.fromOffset(290, 46) or UDim2.fromOffset(290, 330)
    minimize.Text = minimized and "+" or "—"
end)

-- Touch + mouse dragging.
local dragging, dragInput, dragStart, startPosition
frame.InputBegan:Connect(function(input)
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

frame.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        frame.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

local function onCharacter(character)
    restoreAll()
    currentCharacter = character
    clearDecor("SZU_DominusPreview")
end

player.CharacterAdded:Connect(onCharacter)
if player.Character then onCharacter(player.Character) end

gui.Destroying:Connect(function()
    restoreAll()
end)
