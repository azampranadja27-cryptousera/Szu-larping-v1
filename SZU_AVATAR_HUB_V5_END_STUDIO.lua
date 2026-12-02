--[[
    SZU AVATAR HUB V5 END - PURE VISUAL EDITION
    Developer: Aether & Azam

    Install as a LocalScript in:
    StarterPlayer > StarterPlayerScripts

    Designed for your OWN Roblox experience in Roblox Studio.
    This is a UI demo. Avatar buttons only demonstrate toggle states;
    they do not unlock paid avatar items or modify other players' games.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("SZUAvatarHubV5End")
if oldGui then
    oldGui:Destroy()
end

local COLORS = {
    background = Color3.fromRGB(20, 23, 29),
    panel = Color3.fromRGB(31, 36, 44),
    panel2 = Color3.fromRGB(45, 52, 62),
    red = Color3.fromRGB(183, 45, 53),
    redDark = Color3.fromRGB(145, 35, 43),
    green = Color3.fromRGB(35, 125, 82),
    gold = Color3.fromRGB(232, 190, 104),
    white = Color3.fromRGB(248, 248, 245),
    muted = Color3.fromRGB(172, 181, 191),
    blue = Color3.fromRGB(55, 145, 255),
}

local function corner(parent, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius)
    c.Parent = parent
    return c
end

local function stroke(parent, color, thickness, transparency)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Transparency = transparency or 0
    s.Parent = parent
    return s
end

local function label(parent, text, size, color, font)
    local t = Instance.new("TextLabel")
    t.BackgroundTransparency = 1
    t.Text = text
    t.TextSize = size
    t.TextColor3 = color
    t.Font = font or Enum.Font.Gotham
    t.TextXAlignment = Enum.TextXAlignment.Left
    t.Parent = parent
    return t
end

local gui = Instance.new("ScreenGui")
gui.Name = "SZUAvatarHubV5End"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = false
gui.DisplayOrder = 50
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local main = Instance.new("Frame")
main.Name = "Main"
main.AnchorPoint = Vector2.new(0.5, 0.5)
main.Position = UDim2.fromScale(0.5, 0.5)
main.Size = UDim2.new(0.84, 0, 0.72, 0)
main.BackgroundColor3 = COLORS.background
main.BorderSizePixel = 0
main.ClipsDescendants = true
main.Parent = gui
corner(main, 18)
stroke(main, COLORS.gold, 1.5, 0.08)

local sizeLimit = Instance.new("UISizeConstraint")
sizeLimit.MinSize = Vector2.new(270, 300)
sizeLimit.MaxSize = Vector2.new(390, 520)
sizeLimit.Parent = main

-- Decorative snow is behind the interface and never intercepts input.
local snowLayer = Instance.new("Frame")
snowLayer.Name = "SnowLayer"
snowLayer.BackgroundTransparency = 1
snowLayer.Size = UDim2.fromScale(1, 1)
snowLayer.ClipsDescendants = true
snowLayer.Active = false
snowLayer.ZIndex = 2
snowLayer.Parent = main

local header = Instance.new("Frame")
header.Name = "Header"
header.Size = UDim2.new(1, 0, 0, 76)
header.BackgroundColor3 = COLORS.red
header.BorderSizePixel = 0
header.ZIndex = 5
header.Parent = main
corner(header, 18)

local headerMask = Instance.new("Frame")
headerMask.Position = UDim2.new(0, 0, 1, -18)
headerMask.Size = UDim2.new(1, 0, 0, 18)
headerMask.BackgroundColor3 = COLORS.red
headerMask.BorderSizePixel = 0
headerMask.ZIndex = 5
headerMask.Parent = header

local title = label(header, "SZU", 25, COLORS.white, Enum.Font.GothamBlack)
title.Position = UDim2.fromOffset(16, 8)
title.Size = UDim2.fromOffset(58, 32)
title.ZIndex = 7

local badge = Instance.new("TextLabel")
badge.Name = "VerifiedBadge"
badge.Position = UDim2.fromOffset(75, 15)
badge.Size = UDim2.fromOffset(20, 20)
badge.BackgroundColor3 = COLORS.blue
badge.Text = "✓"
badge.TextColor3 = COLORS.white
badge.TextSize = 15
badge.Font = Enum.Font.GothamBold
badge.ZIndex = 7
badge.Parent = header
corner(badge, 10)

local subtitle = label(header, "AVATAR HUB  •  CHRISTMAS", 10,
    Color3.fromRGB(255, 229, 210), Enum.Font.GothamBold)
subtitle.Position = UDim2.fromOffset(17, 43)
subtitle.Size = UDim2.fromOffset(220, 16)
subtitle.ZIndex = 7

local function headerButton(name, text, x)
    local b = Instance.new("TextButton")
    b.Name = name
    b.Size = UDim2.fromOffset(30, 30)
    b.Position = UDim2.new(1, x, 0, 13)
    b.BackgroundColor3 = COLORS.redDark
    b.Text = text
    b.TextColor3 = COLORS.white
    b.TextSize = 20
    b.Font = Enum.Font.GothamBold
    b.AutoButtonColor = true
    b.ZIndex = 8
    b.Parent = header
    corner(b, 8)
    return b
end

local minimizeButton = headerButton("MinimizeButton", "–", -75)
local closeButton = headerButton("CloseButton", "×", -39)

-- ScrollingFrame replaces the old fixed Frame, so content can scroll on phones.
local content = Instance.new("ScrollingFrame")
content.Name = "Content"
content.Position = UDim2.fromOffset(13, 88)
content.Size = UDim2.new(1, -26, 1, -145)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 5
content.ScrollBarImageColor3 = COLORS.gold
content.ScrollingDirection = Enum.ScrollingDirection.Y
content.AutomaticCanvasSize = Enum.AutomaticSize.Y
content.CanvasSize = UDim2.new(0, 0, 0, 0)
content.Active = true
content.ZIndex = 5
content.Parent = main

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 2)
padding.PaddingBottom = UDim.new(0, 8)
padding.PaddingLeft = UDim.new(0, 1)
padding.PaddingRight = UDim.new(0, 5)
padding.Parent = content

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 9)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = content

local function makeToggle(name, description, order, accent, callback)
    local button = Instance.new("TextButton")
    button.Name = name:gsub("%W", "") .. "Button"
    button.Size = UDim2.new(1, -3, 0, 52)
    button.BackgroundColor3 = COLORS.panel
    button.BorderSizePixel = 0
    button.Text = ""
    button.AutoButtonColor = false
    button.LayoutOrder = order
    button.ZIndex = 6
    button.Parent = content
    corner(button, 11)
    stroke(button, COLORS.panel2, 1, 0.12)

    local bar = Instance.new("Frame")
    bar.Size = UDim2.new(0, 4, 1, -14)
    bar.Position = UDim2.fromOffset(8, 7)
    bar.BackgroundColor3 = accent or COLORS.green
    bar.BorderSizePixel = 0
    bar.ZIndex = 7
    bar.Parent = button
    corner(bar, 4)

    local titleText = label(button, name, 12, COLORS.white, Enum.Font.GothamBold)
    titleText.Position = UDim2.fromOffset(21, 6)
    titleText.Size = UDim2.new(1, -91, 0, 17)
    titleText.ZIndex = 7

    local detail = label(button, description, 9, COLORS.muted)
    detail.Position = UDim2.fromOffset(21, 26)
    detail.Size = UDim2.new(1, -91, 0, 13)
    detail.ZIndex = 7

    local state = Instance.new("TextLabel")
    state.Name = "State"
    state.Size = UDim2.fromOffset(48, 24)
    state.Position = UDim2.new(1, -58, 0.5, -12)
    state.BackgroundColor3 = COLORS.panel2
    state.Text = "OFF"
    state.TextColor3 = COLORS.muted
    state.TextSize = 9
    state.Font = Enum.Font.GothamBold
    state.ZIndex = 8
    state.Parent = button
    corner(state, 7)

    local enabled = false
    local function setEnabled(value)
        enabled = value == true
        state.Text = enabled and "ON" or "OFF"
        state.TextColor3 = enabled and COLORS.white or COLORS.muted
        state.BackgroundColor3 = enabled and COLORS.green or COLORS.panel2

        TweenService:Create(button, TweenInfo.new(0.12), {
            BackgroundColor3 = enabled
                and Color3.fromRGB(35, 49, 44)
                or COLORS.panel
        }):Play()

        if callback then
            callback(enabled)
        end
    end

    button.Activated:Connect(function()
        setEnabled(not enabled)
    end)

    return {
        Button = button,
        SetEnabled = setEnabled,
        IsEnabled = function() return enabled end,
    }
end

-- Cosmetic-only local character effects. These do not unlock avatar items
-- and are visible only on this client in an experience you own/control.
local auraEnabled = false
local auraHighlight
local auraAttachment
local auraEmitter
local characterAddedConnection

local function removeAura()
    if auraHighlight then auraHighlight:Destroy(); auraHighlight = nil end
    if auraAttachment then auraAttachment:Destroy(); auraAttachment = nil end
    auraEmitter = nil
end

local function applyAura()
    removeAura()
    local character = player.Character
    if not character then return end

    auraHighlight = Instance.new("Highlight")
    auraHighlight.Name = "SZULocalAura"
    auraHighlight.FillColor = Color3.fromRGB(105, 190, 255)
    auraHighlight.OutlineColor = Color3.fromRGB(235, 245, 255)
    auraHighlight.FillTransparency = 0.78
    auraHighlight.OutlineTransparency = 0.12
    auraHighlight.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
    auraHighlight.Parent = character

    local root = character:FindFirstChild("HumanoidRootPart")
    if root then
        auraAttachment = Instance.new("Attachment")
        auraAttachment.Name = "SZUAuraAttachment"
        auraAttachment.Parent = root

        auraEmitter = Instance.new("ParticleEmitter")
        auraEmitter.Name = "SZUAuraParticles"
        auraEmitter.Texture = "rbxasset://textures/particles/sparkles_main.dds"
        auraEmitter.Rate = 10
        auraEmitter.Lifetime = NumberRange.new(0.7, 1.3)
        auraEmitter.Speed = NumberRange.new(0.4, 1.2)
        auraEmitter.SpreadAngle = Vector2.new(180, 180)
        auraEmitter.LightEmission = 0.8
        auraEmitter.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.18),
            NumberSequenceKeypoint.new(1, 0)
        })
        auraEmitter.Transparency = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.15),
            NumberSequenceKeypoint.new(1, 1)
        })
        auraEmitter.Color = ColorSequence.new(
            Color3.fromRGB(135, 205, 255),
            Color3.fromRGB(245, 250, 255)
        )
        auraEmitter.Parent = auraAttachment
    end
end

makeToggle("Aura Effect", "Local character glow + particles", 1, COLORS.blue, function(enabled)
    auraEnabled = enabled
    if enabled then
        applyAura()
    else
        removeAura()
    end
end)

makeToggle("Korblox Preview", "Visual label only - no item unlock", 2, COLORS.gold)
makeToggle("Headless Preview", "Visual label only - no item unlock", 3, COLORS.gold)
makeToggle("Dominus Preview", "Visual label only - no item unlock", 4, COLORS.gold)

characterAddedConnection = player.CharacterAdded:Connect(function()
    task.wait(0.8)
    if auraEnabled and gui.Parent then
        applyAura()
    end
end)

local snowEnabled = false
local snowToken = 0

local function clearSnow()
    for _, child in ipairs(snowLayer:GetChildren()) do
        child:Destroy()
    end
end

local function runSnow(token)
    while snowEnabled and token == snowToken and gui.Parent do
        local flake = Instance.new("TextLabel")
        flake.BackgroundTransparency = 1
        flake.Text = ({"❄", "✦", "·"})[math.random(1, 3)]
        flake.TextColor3 = Color3.fromRGB(235, 245, 255)
        flake.TextTransparency = math.random(0, 20) / 100
        flake.TextSize = math.random(11, 18)
        flake.Font = Enum.Font.Gotham
        flake.Size = UDim2.fromOffset(20, 20)
        flake.Position = UDim2.new(math.random(5, 95) / 100, 0, -0.08, 0)
        flake.ZIndex = 2
        flake.Parent = snowLayer

        local duration = math.random(35, 55) / 10
        local drift = math.random(-24, 24)
        local tween = TweenService:Create(flake,
            TweenInfo.new(duration, Enum.EasingStyle.Linear), {
                Position = UDim2.new(flake.Position.X.Scale, drift, 1.08, 0),
                Rotation = math.random(-180, 180),
            })
        tween:Play()

        task.delay(duration + 0.15, function()
            if flake.Parent then
                flake:Destroy()
            end
        end)
        task.wait(0.2)
    end
end

makeToggle("Snow Effect", "Falling snow inside this panel", 5, COLORS.blue, function(enabled)
    snowEnabled = enabled
    snowToken += 1
    if enabled then
        task.spawn(runSnow, snowToken)
    else
        clearSnow()
    end
end)

local footer = Instance.new("Frame")
footer.Name = "Footer"
footer.Position = UDim2.new(0, 13, 1, -45)
footer.Size = UDim2.new(1, -26, 0, 31)
footer.BackgroundColor3 = COLORS.panel
footer.BorderSizePixel = 0
footer.ZIndex = 6
footer.Parent = main
corner(footer, 10)

local footerText = label(footer, "Developed by Aether & Azam", 10,
    COLORS.gold, Enum.Font.GothamBold)
footerText.TextXAlignment = Enum.TextXAlignment.Center
footerText.Size = UDim2.fromScale(1, 1)
footerText.ZIndex = 7

local restoreButton = Instance.new("TextButton")
restoreButton.Name = "RestoreButton"
restoreButton.AnchorPoint = Vector2.new(0, 0.5)
restoreButton.Size = UDim2.fromOffset(112, 38)
restoreButton.Position = UDim2.new(0, 14, 0.55, 0)
restoreButton.BackgroundColor3 = COLORS.red
restoreButton.Text = "SZU  ✓"
restoreButton.TextColor3 = COLORS.white
restoreButton.TextSize = 13
restoreButton.Font = Enum.Font.GothamBlack
restoreButton.Visible = false
restoreButton.ZIndex = 30
restoreButton.Parent = gui
corner(restoreButton, 12)
stroke(restoreButton, COLORS.gold, 1, 0.1)

local function setMinimized(value)
    main.Visible = not value
    restoreButton.Visible = value
end

minimizeButton.Activated:Connect(function()
    setMinimized(true)
end)

restoreButton.Activated:Connect(function()
    setMinimized(false)
end)

closeButton.Activated:Connect(function()
    snowEnabled = false
    snowToken += 1
    auraEnabled = false
    removeAura()
    if characterAddedConnection then
        characterAddedConnection:Disconnect()
        characterAddedConnection = nil
    end
    clearSnow()
    gui:Destroy()
end)

-- Dragging supports mouse and touch; header buttons remain independently clickable.
local dragging = false
local dragStart
local startPosition

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        local p = input.Position
        -- Do not begin dragging when the press is on either header button.
        local minPos = minimizeButton.AbsolutePosition
        local minSize = minimizeButton.AbsoluteSize
        local closePos = closeButton.AbsolutePosition
        local closeSize = closeButton.AbsoluteSize
        local inMin = p.X >= minPos.X and p.X <= minPos.X + minSize.X
            and p.Y >= minPos.Y and p.Y <= minPos.Y + minSize.Y
        local inClose = p.X >= closePos.X and p.X <= closePos.X + closeSize.X
            and p.Y >= closePos.Y and p.Y <= closePos.Y + closeSize.Y

        if not inMin and not inClose then
            dragging = true
            dragStart = p
            startPosition = main.Position
        end

        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and (
        input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch
    ) then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)

print("[SZU HUB V5 END] Pure Visual edition loaded in Roblox Studio.")
