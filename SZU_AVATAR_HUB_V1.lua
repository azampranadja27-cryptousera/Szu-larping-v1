--[[
    SZU AVATAR HUB V1 - DELTA EDITION
    Client-side visual UI prototype.
    Buttons are placeholders; they do not grant paid avatar items.
]]

local Players = game:GetService("Players")
local CoreGui = game:GetService("CoreGui")

local player = Players.LocalPlayer

local old = CoreGui:FindFirstChild("SZUAvatarHub")
if old then
    old:Destroy()
end

local gui = Instance.new("ScreenGui")
gui.Name = "SZUAvatarHub"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local frame = Instance.new("Frame")
frame.Name = "Main"
frame.Size = UDim2.fromOffset(280, 320)
frame.Position = UDim2.new(0.5, -140, 0.5, -160)
frame.BackgroundColor3 = Color3.fromRGB(20, 15, 30)
frame.BorderSizePixel = 0
frame.Parent = gui

local corner = Instance.new("UICorner")
corner.CornerRadius = UDim.new(0, 14)
corner.Parent = frame

local stroke = Instance.new("UIStroke")
stroke.Color = Color3.fromRGB(145, 85, 220)
stroke.Thickness = 1.5
stroke.Parent = frame

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 45)
title.BackgroundTransparency = 1
title.Text = "SZU AVATAR HUB"
title.TextColor3 = Color3.fromRGB(190, 120, 255)
title.TextSize = 20
title.Font = Enum.Font.GothamBold
title.Parent = frame

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -20, 0, 18)
subtitle.Position = UDim2.fromOffset(10, 39)
subtitle.BackgroundTransparency = 1
subtitle.Text = "V1  •  DELTA EDITION"
subtitle.TextColor3 = Color3.fromRGB(160, 150, 175)
subtitle.TextSize = 10
subtitle.Font = Enum.Font.Gotham
subtitle.Parent = frame

local function createButton(label, y, callback)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -40, 0, 38)
    button.Position = UDim2.fromOffset(20, y)
    button.BackgroundColor3 = Color3.fromRGB(45, 30, 65)
    button.BorderSizePixel = 0
    button.Text = label
    button.TextColor3 = Color3.fromRGB(255, 255, 255)
    button.TextSize = 13
    button.Font = Enum.Font.GothamBold
    button.AutoButtonColor = true
    button.Parent = frame

    local c = Instance.new("UICorner")
    c.CornerRadius = UDim.new(0, 8)
    c.Parent = button

    button.Activated:Connect(callback)
end

local function notify(message)
    print("[SZU AVATAR HUB] " .. message)
end

createButton("KORBLOX VISUAL", 70, function()
    notify("Korblox visual selected (placeholder).")
end)

createButton("HEADLESS VISUAL", 116, function()
    notify("Headless visual selected (placeholder).")
end)

createButton("DOMINUS VISUAL", 162, function()
    notify("Dominus visual selected (placeholder).")
end)

createButton("SUPERHERO ANIMATION", 208, function()
    notify("Animation selected (placeholder).")
end)

createButton("RESET CHARACTER", 254, function()
    local character = player.Character
    if character then
        local humanoid = character:FindFirstChildOfClass("Humanoid")
        if humanoid then
            humanoid.Health = 0
        end
    end
end)

gui.Parent = CoreGui
