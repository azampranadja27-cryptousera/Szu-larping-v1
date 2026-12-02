--[[
    SZU AVATAR HUB V2 - CHRISTMAS EDITION
    LocalScript for YOUR OWN Roblox experience.
    Place in StarterPlayer > StarterPlayerScripts.

    Includes:
    - Christmas red/green interface and falling snow
    - SZU blue verified-style badge (branding only)
    - Draggable mobile-friendly window
    - Minimize, restore, and close/reopen controls
    - Working UI toggle states for avatar feature buttons

    IMPORTANT:
    The Korblox / Headless / Dominus buttons are UI toggles only.
    They do not grant paid avatar items or change Roblox account inventory.
    Connect them to server-validated features/assets in your own experience
    if you want those cosmetic effects to actually appear in-game.
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("SZUAvatarHubV2")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SZUAvatarHubV2"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local RED = Color3.fromRGB(174, 35, 45)
local GREEN = Color3.fromRGB(18, 91, 62)
local DARK = Color3.fromRGB(18, 22, 25)
local PANEL = Color3.fromRGB(27, 33, 35)
local WHITE = Color3.fromRGB(245, 247, 245)
local GOLD = Color3.fromRGB(255, 211, 105)
local BLUE = Color3.fromRGB(35, 145, 255)

local function corner(obj, radius)
    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, radius or 10)
    c.Parent = obj
end

local function stroke(obj, color, thickness)
    local s = Instance.new("UIStroke")
    s.Color = color
    s.Thickness = thickness or 1
    s.Parent = obj
end

local function makeLabel(parent, text, size, position, font, color)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Text = text
    label.Size = size
    label.Position = position
    label.Font = font or Enum.Font.Gotham
    label.TextColor3 = color or WHITE
    label.TextSize = 14
    label.Parent = parent
    return label
end

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.fromOffset(310, 360)
main.Position = UDim2.new(0.5, -155, 0.5, -180)
main.BackgroundColor3 = DARK
main.BorderSizePixel = 0
main.Parent = gui
corner(main, 14)
stroke(main, GOLD, 1.5)

local top = Instance.new("Frame")
top.Size = UDim2.new(1, 0, 0, 58)
top.BackgroundColor3 = RED
top.BorderSizePixel = 0
top.Parent = main
corner(top, 14)

local title = makeLabel(top, "SZU", UDim2.fromOffset(78, 32), UDim2.fromOffset(14, 7),
    Enum.Font.GothamBlack, WHITE)
title.TextSize = 24
title.TextXAlignment = Enum.TextXAlignment.Left

local badge = Instance.new("TextLabel")
badge.Size = UDim2.fromOffset(22, 22)
badge.Position = UDim2.fromOffset(67, 12)
badge.BackgroundColor3 = BLUE
badge.Text = "✓"
badge.TextColor3 = WHITE
badge.TextSize = 15
badge.Font = Enum.Font.GothamBold
badge.Parent = top
corner(badge, 11)

local subtitle = makeLabel(top, "AVATAR HUB  •  CHRISTMAS", UDim2.fromOffset(205, 18),
    UDim2.fromOffset(14, 36), Enum.Font.GothamMedium, GOLD)
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(30, 28)
minimize.Position = UDim2.new(1, -70, 0, 14)
minimize.BackgroundColor3 = GREEN
minimize.Text = "—"
minimize.TextColor3 = WHITE
minimize.TextSize = 19
minimize.Font = Enum.Font.GothamBold
minimize.Parent = top
corner(minimize, 8)

local close = Instance.new("TextButton")
close.Size = UDim2.fromOffset(30, 28)
close.Position = UDim2.new(1, -36, 0, 14)
close.BackgroundColor3 = Color3.fromRGB(115, 35, 40)
close.Text = "×"
close.TextColor3 = WHITE
close.TextSize = 20
close.Font = Enum.Font.GothamBold
close.Parent = top
corner(close, 8)

local status = makeLabel(main, "❄  READY FOR CHRISTMAS  ❄",
    UDim2.new(1, -24, 0, 24), UDim2.fromOffset(12, 68),
    Enum.Font.GothamBold, GOLD)
status.TextSize = 11

local buttonArea = Instance.new("Frame")
buttonArea.BackgroundTransparency = 1
buttonArea.Position = UDim2.fromOffset(12, 100)
buttonArea.Size = UDim2.new(1, -24, 0, 198)
buttonArea.Parent = main

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 8)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = buttonArea

local features = {
    {"👑  Korblox Visual", "Korblox"},
    {"💀  Headless Visual", "Headless"},
    {"✨  Dominus Visual", "Dominus"},
    {"🎅  Christmas Effect", "Christmas"},
}

local states = {}

local function makeFeatureButton(text, key, order)
    local button = Instance.new("TextButton")
    button.Name = key .. "Button"
    button.Size = UDim2.new(1, 0, 0, 42)
    button.BackgroundColor3 = PANEL
    button.Text = text .. "   [OFF]"
    button.TextColor3 = WHITE
    button.TextSize = 13
    button.Font = Enum.Font.GothamSemibold
    button.AutoButtonColor = true
    button.LayoutOrder = order
    button.Parent = buttonArea
    corner(button, 9)
    stroke(button, GREEN, 1)

    states[key] = false
    button.Activated:Connect(function()
        states[key] = not states[key]
        button.Text = text .. (states[key] and "   [ON]" or "   [OFF]")
        button.BackgroundColor3 = states[key] and GREEN or PANEL
        status.Text = key:upper() .. (states[key] and " ENABLED (UI)" or " DISABLED")
    end)
end

for i, item in ipairs(features) do
    makeFeatureButton(item[1], item[2], i)
end

local footer = makeLabel(main, "SZU COMMUNITY  •  V2.0", UDim2.new(1, -20, 0, 20),
    UDim2.new(0, 10, 1, -27), Enum.Font.GothamMedium, Color3.fromRGB(170, 185, 175))
footer.TextSize = 9

-- Small restore chip remains visible when the panel is minimized or closed.
local restore = Instance.new("TextButton")
restore.Name = "RestoreButton"
restore.Size = UDim2.fromOffset(92, 34)
restore.Position = UDim2.new(0, 18, 0.5, -17)
restore.BackgroundColor3 = GREEN
restore.Text = "🎄 SZU ✓"
restore.TextColor3 = WHITE
restore.TextSize = 13
restore.Font = Enum.Font.GothamBold
restore.Visible = false
restore.Parent = gui
corner(restore, 10)
stroke(restore, GOLD, 1)

local function showRestore()
    main.Visible = false
    restore.Visible = true
end

local function showMain()
    main.Visible = true
    restore.Visible = false
end

minimize.Activated:Connect(showRestore)
close.Activated:Connect(showRestore)
restore.Activated:Connect(showMain)

-- Drag window using the header; supports mouse and touch.
local dragging = false
local dragInput
local dragStart
local startPos

top.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1
        or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then
                dragging = false
            end
        end)
    end
end)

top.InputChanged:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseMovement
        or input.UserInputType == Enum.UserInputType.Touch then
        dragInput = input
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input == dragInput then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(
            startPos.X.Scale, startPos.X.Offset + delta.X,
            startPos.Y.Scale, startPos.Y.Offset + delta.Y
        )
    end
end)

-- Decorative falling snow.
local snowLayer = Instance.new("Frame")
snowLayer.Name = "SnowLayer"
snowLayer.BackgroundTransparency = 1
snowLayer.Size = UDim2.fromScale(1, 1)
snowLayer.ZIndex = 10
snowLayer.Parent = main

for i = 1, 18 do
    local flake = Instance.new("TextLabel")
    flake.BackgroundTransparency = 1
    flake.Text = (i % 3 == 0) and "❄" or "•"
    flake.TextColor3 = Color3.fromRGB(220, 240, 245)
    flake.TextTransparency = 0.18
    flake.TextSize = math.random(9, 15)
    flake.Font = Enum.Font.Gotham
    flake.Size = UDim2.fromOffset(18, 18)
    flake.Position = UDim2.new(math.random(), 0, math.random(), 0)
    flake.ZIndex = 11
    flake.Parent = snowLayer

    task.spawn(function()
        while gui.Parent do
            local x = math.random(5, 95) / 100
            local duration = math.random(5, 10)
            flake.Position = UDim2.new(x, 0, -0.08, 0)
            local tween = TweenService:Create(flake,
                TweenInfo.new(duration, Enum.EasingStyle.Linear),
                {Position = UDim2.new(x, math.random(-18, 18), 1.05, 0)}
            )
            tween:Play()
            tween.Completed:Wait()
        end
    end)
end

print("SZU AVATAR HUB V2 - CHRISTMAS EDITION loaded.")
