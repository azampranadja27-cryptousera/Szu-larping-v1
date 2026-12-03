--[[
    SZU V22 | BLUE DIVINE REFORGED
    BY AETHER & AXAM
    Client-side cosmetic preview only.
    Does not grant Roblox Limited items or modify server inventory.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local GUI_NAME = "SZU_V22_BLUE_DIVINE"

local C = {
    navy = Color3.fromRGB(5, 13, 31),
    inner = Color3.fromRGB(10, 27, 53),
    row = Color3.fromRGB(17, 43, 78),
    blue = Color3.fromRGB(35, 130, 255),
    ice = Color3.fromRGB(170, 225, 255),
    white = Color3.fromRGB(242, 248, 255),
    muted = Color3.fromRGB(145, 174, 207),
    green = Color3.fromRGB(115, 255, 170),
    gold = Color3.fromRGB(255, 218, 115),
}

local enabled = {
    Korblox = false, Headless = false, Dominus = false, Valkyrie = false,
    Money = false, Lightning = false, BlueEyes = false, Sparkles = false, Tag = false,
}
local masterEnabled = true
local character, statusLabel
local checkboxes = {}
local runtime = {}
local originalParts, originalDecals = {}, {}
local rng = Random.new()

local oldGui = playerGui:FindFirstChild(GUI_NAME)
if oldGui then oldGui:Destroy() end

local function setStatus(message, bad)
    if statusLabel then
        statusLabel.Text = message
        statusLabel.TextColor3 = bad and Color3.fromRGB(255, 130, 140) or C.ice
    end
end

local function stopRuntime(key)
    local item = runtime[key]
    if item then
        if typeof(item) == "RBXScriptConnection" then
            item:Disconnect()
        elseif type(item) == "thread" then
            pcall(task.cancel, item)
        end
        runtime[key] = nil
    end
end

local function removeFolder(char, name)
    if not char then return end
    local obj = char:FindFirstChild(name)
    if obj then obj:Destroy() end
end

local function makeFolder(char, name)
    removeFolder(char, name)
    local folder = Instance.new("Folder")
    folder.Name = name
    folder.Parent = char
    return folder
end

local function makeNeonPart(parent, name, size, color, cf, shape)
    local part = Instance.new("Part")
    part.Name = name
    part.Size = size
    part.Color = color
    part.Material = Enum.Material.Neon
    part.Anchored = true
    part.CanCollide = false
    part.CanTouch = false
    part.CanQuery = false
    part.CastShadow = false
    part.CFrame = cf
    if shape then part.Shape = shape end
    part.Parent = parent
    return part
end

local function setPartHidden(part, hide)
    if not part or not part:IsA("BasePart") then return end
    if originalParts[part] == nil then
        originalParts[part] = part.LocalTransparencyModifier
    end
    part.LocalTransparencyModifier = hide and 1 or originalParts[part]
end

local function setFaceHidden(head, hide)
    if not head then return end
    for _, item in ipairs(head:GetChildren()) do
        if item:IsA("Decal") or item:IsA("Texture") then
            if originalDecals[item] == nil then
                originalDecals[item] = item.Transparency
            end
            item.Transparency = hide and 1 or originalDecals[item]
        end
    end
end

local function applyBody(char)
    local head = char:FindFirstChild("Head")
    if enabled.Headless then
        setPartHidden(head, true)
        setFaceHidden(head, true)
    end
    if enabled.Korblox then
        setPartHidden(char:FindFirstChild("LeftLowerLeg") or char:FindFirstChild("Left Leg"), true)
        setPartHidden(char:FindFirstChild("LeftFoot"), true)
    end
end

local function makeTag(char)
    removeFolder(char, "SZU_V22_Tag")
    if not enabled.Tag then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    local gui = Instance.new("BillboardGui")
    gui.Name = "SZU_V22_Tag"
    gui.Adornee = head
    gui.Size = UDim2.fromOffset(150, 36)
    gui.StudsOffset = Vector3.new(0, 2.8, 0)
    gui.AlwaysOnTop = true
    gui.Parent = char
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBlack
    label.Text = "SZU  ✓"
    label.TextColor3 = C.ice
    label.TextStrokeTransparency = 0.2
    label.TextScaled = true
    label.Parent = gui
end

local function makeBlueEyes(char)
    removeFolder(char, "SZU_V22_BlueEyes")
    local head = char:FindFirstChild("Head")
    if head then
        for _, child in ipairs(head:GetChildren()) do
            if child:IsA("Attachment") and child.Name == "SZU_BlueFlameEye" then
                child:Destroy()
            end
        end
    end
    if not enabled.BlueEyes or not head then return end
    for _, side in ipairs({-1, 1}) do
        local attachment = Instance.new("Attachment")
        attachment.Name = "SZU_BlueFlameEye"
        attachment.Position = Vector3.new(side * 0.19, -0.055, -0.505)
        attachment.Parent = head
        local light = Instance.new("PointLight")
        light.Color = C.blue
        light.Brightness = 3.2
        light.Range = 8
        light.Parent = attachment
        local emitter = Instance.new("ParticleEmitter")
        emitter.Texture = "rbxasset://textures/particles/fire_main.dds"
        emitter.Color = ColorSequence.new(C.ice, C.blue)
        emitter.LightEmission = 1
        emitter.Rate = 24
        emitter.Lifetime = NumberRange.new(0.2, 0.4)
        emitter.Speed = NumberRange.new(0.2, 0.6)
        emitter.SpreadAngle = Vector2.new(16, 16)
        emitter.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.22),
            NumberSequenceKeypoint.new(1, 0),
        })
        emitter.Parent = attachment
    end
end

local function makeMoney(char)
    stopRuntime("Money")
    removeFolder(char, "SZU_V22_Money")
    if not enabled.Money then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local folder = Instance.new("Folder")
    folder.Name = "SZU_V22_Money"
    folder.Parent = char

    local glow = Instance.new("Highlight")
    glow.Adornee = char
    glow.FillColor = C.green
    glow.OutlineColor = C.gold
    glow.FillTransparency = 0.88
    glow.OutlineTransparency = 0.15
    glow.Parent = folder

    runtime.Money = RunService.Heartbeat:Connect(function()
        if not root.Parent or not folder.Parent then stopRuntime("Money") return end
        if rng:NextNumber() > 0.16 then return end
        local count = rng:NextInteger(2, 5)
        for _ = 1, count do
            local bodyParts = {}
            for _, p in ipairs(char:GetChildren()) do
                if p:IsA("BasePart") and p.Name ~= "HumanoidRootPart" then
                    table.insert(bodyParts, p)
                end
            end
            local originPart = #bodyParts > 0 and bodyParts[rng:NextInteger(1, #bodyParts)] or root
            local origin = originPart.Position
            local size = rng:NextNumber(0.34, 0.62)
            local bill = makeNeonPart(
                folder, "MoneyBill",
                Vector3.new(size, 0.035, size * 0.62),
                rng:NextInteger(1, 2) == 1 and C.green or C.gold,
                CFrame.new(origin + Vector3.new(rng:NextNumber(-0.35, 0.35), 0, rng:NextNumber(-0.35, 0.35)))
            )
            local destination = bill.Position + Vector3.new(
                rng:NextNumber(-2.4, 2.4), rng:NextNumber(1.5, 3.8), rng:NextNumber(-2.4, 2.4)
            )
            local tween = TweenService:Create(bill, TweenInfo.new(rng:NextNumber(0.7, 1.15), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                CFrame = CFrame.new(destination) * CFrame.Angles(0, 0, math.rad(rng:NextInteger(-180, 180))),
                Transparency = 1,
            })
            tween:Play()
            tween.Completed:Connect(function()
                if bill.Parent then bill:Destroy() end
            end)
        end
    end)
end

local function makeLightning(char)
    stopRuntime("Lightning")
    removeFolder(char, "SZU_V22_Lightning")
    if not enabled.Lightning then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local folder = Instance.new("Folder")
    folder.Name = "SZU_V22_Lightning"
    folder.Parent = char

    runtime.Lightning = task.spawn(function()
        while folder.Parent and root.Parent do
            task.wait(rng:NextNumber(0.35, 1.05))
            local burstCount = rng:NextInteger(1, 5)
            for _ = 1, burstCount do
                if not folder.Parent or not root.Parent then break end
                local base = root.Position + Vector3.new(
                    rng:NextNumber(-2.1, 2.1), rng:NextNumber(-0.6, 2.2), rng:NextNumber(-2.1, 2.1)
                )
                local point = base
                local segments = {}
                local segmentCount = rng:NextInteger(4, 7)
                for i = 1, segmentCount do
                    local nextPoint = point + Vector3.new(
                        rng:NextNumber(-0.7, 0.7), rng:NextNumber(0.35, 0.85), rng:NextNumber(-0.7, 0.7)
                    )
                    local delta = nextPoint - point
                    local thickness = rng:NextNumber(0.07, 0.16)
                    local segment = makeNeonPart(
                        folder, "LightningSegment",
                        Vector3.new(thickness, delta.Magnitude, thickness),
                        rng:NextInteger(1, 2) == 1 and C.ice or C.blue,
                        CFrame.lookAt((point + nextPoint) / 2, nextPoint) * CFrame.Angles(math.pi / 2, 0, 0)
                    )
                    table.insert(segments, segment)
                    point = nextPoint
                end
                task.delay(0.18, function()
                    for _, segment in ipairs(segments) do
                        if segment.Parent then segment:Destroy() end
                    end
                end)
                task.wait(0.035)
            end
        end
    end)
end

local function makeSparkles(char)
    stopRuntime("Sparkles")
    removeFolder(char, "SZU_V22_Sparkles")
    if not enabled.Sparkles then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local folder = Instance.new("Folder")
    folder.Name = "SZU_V22_Sparkles"
    folder.Parent = char

    runtime.Sparkles = task.spawn(function()
        while folder.Parent and root.Parent do
            task.wait(rng:NextNumber(0.28, 0.72))
            local count = rng:NextInteger(2, 5)
            for _ = 1, count do
                if not folder.Parent or not root.Parent then break end

                local size = rng:NextNumber(0.38, 0.72)
                local position = root.Position + Vector3.new(
                    rng:NextNumber(-2.4, 2.4),
                    rng:NextNumber(-0.5, 3.0),
                    rng:NextNumber(-2.4, 2.4)
                )
                local sparkle = Instance.new("Part")
                sparkle.Name = "DivineTwinkle"
                sparkle.Size = Vector3.new(size * 0.22, size * 1.8, size * 0.22)
                sparkle.Color = C.ice
                sparkle.Material = Enum.Material.Neon
                sparkle.Anchored = true
                sparkle.CanCollide = false
                sparkle.CanTouch = false
                sparkle.CanQuery = false
                sparkle.CastShadow = false
                sparkle.CFrame = CFrame.new(position) * CFrame.Angles(
                    math.rad(rng:NextInteger(-12, 12)),
                    math.rad(rng:NextInteger(0, 180)),
                    math.rad(45)
                )
                sparkle.Parent = folder

                local cross = Instance.new("Part")
                cross.Name = "TwinkleCross"
                cross.Size = Vector3.new(size * 1.15, size * 0.18, size * 0.18)
                cross.Color = C.blue
                cross.Material = Enum.Material.Neon
                cross.Anchored = true
                cross.CanCollide = false
                cross.CanTouch = false
                cross.CanQuery = false
                cross.CastShadow = false
                cross.CFrame = sparkle.CFrame
                cross.Parent = folder

                local light = Instance.new("PointLight")
                light.Color = C.ice
                light.Brightness = rng:NextNumber(2.5, 4.5)
                light.Range = rng:NextNumber(7, 11)
                light.Parent = sparkle

                local duration = rng:NextNumber(0.75, 1.15)
                local targetPosition = position + Vector3.new(
                    rng:NextNumber(-0.35, 0.35),
                    rng:NextNumber(0.45, 1.15),
                    rng:NextNumber(-0.35, 0.35)
                )
                local info = TweenInfo.new(duration, Enum.EasingStyle.Sine, Enum.EasingDirection.Out)
                TweenService:Create(sparkle, info, {
                    CFrame = CFrame.new(targetPosition) * CFrame.Angles(0, math.rad(90), math.rad(45)),
                    Transparency = 1,
                    Size = Vector3.new(0.015, size * 2.2, 0.015),
                }):Play()
                TweenService:Create(cross, info, {
                    CFrame = CFrame.new(targetPosition) * CFrame.Angles(0, math.rad(90), math.rad(-45)),
                    Transparency = 1,
                    Size = Vector3.new(size * 1.6, 0.015, 0.015),
                }):Play()
                task.delay(duration + 0.05, function()
                    if sparkle.Parent then sparkle:Destroy() end
                    if cross.Parent then cross:Destroy() end
                end)
            end
        end
    end)
end

local function makeHeadwear(char, style)
    local folderName = "SZU_V22_" .. style
    removeFolder(char, folderName)
    if not enabled[style] then return end
    local head = char:FindFirstChild("Head")
    if not head then return end
    local folder = Instance.new("Folder")
    folder.Name = folderName
    folder.Parent = char

    local function weldedPart(name, size, color, offset, shape)
        local part = Instance.new("Part")
        part.Name = name
        part.Size = size
        part.Color = color
        part.Material = Enum.Material.Metal
        part.CanCollide = false
        part.CanTouch = false
        part.CanQuery = false
        part.Massless = true
        part.Anchored = false
        if shape then part.Shape = shape end
        part.CFrame = head.CFrame * offset
        part.Parent = folder
        local weld = Instance.new("WeldConstraint")
        weld.Part0 = head
        weld.Part1 = part
        weld.Parent = part
    end

    if style == "Dominus" then
        weldedPart("BlueDominusCrown", Vector3.new(1.5, 0.52, 1.18), C.blue, CFrame.new(0, 0.4, 0), Enum.PartType.Ball)
        for _, side in ipairs({-1, 1}) do
            weldedPart("DominusWing", Vector3.new(0.25, 1.2, 0.2), C.ice,
                CFrame.new(side * 0.78, 0.62, 0.42) * CFrame.Angles(0, 0, math.rad(side * -48)))
        end
    else
        weldedPart("ValkyrieDiadem", Vector3.new(1.5, 0.22, 0.95), C.ice, CFrame.new(0, 0.43, 0))
        for _, side in ipairs({-1, 1}) do
            for n = 1, 3 do
                weldedPart("ValkyrieFeather", Vector3.new(0.24, 0.72 + n * 0.13, 0.16), C.ice,
                    CFrame.new(side * (0.43 + n * 0.22), 0.56, 0.16) * CFrame.Angles(0, 0, math.rad(side * (-25 - n * 9))))
            end
        end
    end
end

local function applyAll(char)
    if not char or char ~= player.Character then return end
    char:WaitForChild("Humanoid", 10)
    char:WaitForChild("Head", 10)
    char:WaitForChild("HumanoidRootPart", 10)
    if char ~= player.Character then return end
    character = char
    table.clear(originalParts)
    table.clear(originalDecals)

    if not masterEnabled then return end
    applyBody(char)
    makeHeadwear(char, "Dominus")
    makeHeadwear(char, "Valkyrie")
    makeTag(char)
    makeBlueEyes(char)
    makeMoney(char)
    makeLightning(char)
    makeSparkles(char)
    setStatus("V22 visuals restored • respawn-safe", false)
end

local function refreshCheckboxes()
    for key, box in pairs(checkboxes) do
        if box and box.Parent then
            box.BackgroundColor3 = enabled[key] and C.blue or C.navy
            local tick = box:FindFirstChild("Tick")
            if tick then tick.Visible = enabled[key] end
        end
    end
end

local function disableFeature(key)
    enabled[key] = false
    local char = player.Character
    if char then
        if key == "Korblox" or key == "Headless" then
            -- Restore only the body parts changed by these local preview toggles.
            for part, value in pairs(originalParts) do
                if part and part.Parent then
                    part.LocalTransparencyModifier = value
                end
            end
            for decal, value in pairs(originalDecals) do
                if decal and decal.Parent then decal.Transparency = value end
            end
            table.clear(originalParts)
            table.clear(originalDecals)
            applyBody(char)
        elseif key == "Dominus" or key == "Valkyrie" then
            removeFolder(char, "SZU_V22_" .. key)
        elseif key == "Tag" then
            removeFolder(char, "SZU_V22_Tag")
        elseif key == "BlueEyes" then
            makeBlueEyes(char) -- removes the eye effect when disabled
        elseif key == "Money" then
            stopRuntime("Money")
            removeFolder(char, "SZU_V22_Money")
        elseif key == "Lightning" then
            stopRuntime("Lightning")
            removeFolder(char, "SZU_V22_Lightning")
        elseif key == "Sparkles" then
            stopRuntime("Sparkles")
            removeFolder(char, "SZU_V22_Sparkles")
        end
    end
    refreshCheckboxes()
    setStatus(key .. " OFF", false)
end

local function enableFeature(key)
    if not masterEnabled then
        setStatus("Tap MASTER ON first.", true)
        return
    end
    if enabled[key] then
        disableFeature(key)
        return
    end

    enabled[key] = true
    local char = player.Character
    if char then
        if key == "Korblox" or key == "Headless" then applyBody(char)
        elseif key == "Dominus" or key == "Valkyrie" then makeHeadwear(char, key)
        elseif key == "Tag" then makeTag(char)
        elseif key == "BlueEyes" then makeBlueEyes(char)
        elseif key == "Money" then makeMoney(char)
        elseif key == "Lightning" then makeLightning(char)
        elseif key == "Sparkles" then makeSparkles(char)
        end
    end
    refreshCheckboxes()
    setStatus(key .. " ON", false)
end

local function masterOff()
    masterEnabled = false
    for key in pairs(enabled) do enabled[key] = false end
    for key in pairs(runtime) do stopRuntime(key) end

    local char = player.Character
    if char then
        for _, name in ipairs({
            "SZU_V22_Money", "SZU_V22_Lightning", "SZU_V22_Sparkles",
            "SZU_V22_BlueEyes", "SZU_V22_Tag", "SZU_V22_Dominus", "SZU_V22_Valkyrie",
        }) do
            removeFolder(char, name)
        end
        local head = char:FindFirstChild("Head")
        if head then
            for _, child in ipairs(head:GetChildren()) do
                if child:IsA("Attachment") and child.Name == "SZU_BlueFlameEye" then
                    child:Destroy()
                end
            end
        end
        for part, value in pairs(originalParts) do
            if part and part.Parent then part.LocalTransparencyModifier = value end
        end
        for decal, value in pairs(originalDecals) do
            if decal and decal.Parent then decal.Transparency = value end
        end
    end
    table.clear(originalParts)
    table.clear(originalDecals)
    refreshCheckboxes()
    setStatus("MASTER OFF • all selected visuals cleared", false)
end

local function masterOn()
    masterEnabled = true
    setStatus("MASTER ON • choose any features below", false)
end

-- Interface
local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(320, 510)
panel.Position = UDim2.new(0.5, -160, 0.5, -255)
panel.BackgroundColor3 = C.navy
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 12)
local outline = Instance.new("UIStroke")
outline.Color = C.blue
outline.Thickness = 1.6
outline.Parent = panel

local header = Instance.new("TextButton")
header.Size = UDim2.new(1, -58, 0, 40)
header.Position = UDim2.fromOffset(12, 5)
header.BackgroundTransparency = 1
header.Text = "SZU  ▣  •  BY AETHER & AZAM"
header.TextColor3 = C.white
header.Font = Enum.Font.GothamBlack
header.TextSize = 23
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = panel

local minimize = Instance.new("TextButton")
minimize.Size = UDim2.fromOffset(34, 30)
minimize.Position = UDim2.new(1, -45, 0, 9)
minimize.BackgroundColor3 = C.row
minimize.Text = "—"
minimize.TextColor3 = C.white
minimize.Font = Enum.Font.GothamBold
minimize.TextSize = 18
minimize.Parent = panel
Instance.new("UICorner", minimize).CornerRadius = UDim.new(0, 5)

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(12, 43)
subtitle.Size = UDim2.new(1, -24, 0, 18)
subtitle.Font = Enum.Font.GothamBold
subtitle.Text = "BLUE DIVINE • V22 REFORGED"
subtitle.TextColor3 = C.ice
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = panel

statusLabel = Instance.new("TextLabel")
statusLabel.BackgroundTransparency = 1
statusLabel.Position = UDim2.fromOffset(12, 64)
statusLabel.Size = UDim2.new(1, -24, 0, 25)
statusLabel.Font = Enum.Font.Gotham
statusLabel.Text = "Ready • local cosmetic preview"
statusLabel.TextColor3 = C.muted
statusLabel.TextSize = 10
statusLabel.TextWrapped = true
statusLabel.TextXAlignment = Enum.TextXAlignment.Left
statusLabel.Parent = panel

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "FeatureScroll"
scroll.Position = UDim2.fromOffset(10, 94)
scroll.Size = UDim2.new(1, -20, 1, -178)
scroll.BackgroundColor3 = C.inner
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 5
scroll.ScrollBarImageColor3 = C.blue
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.fromOffset(0, 0)
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.Active = true
scroll.ScrollingEnabled = true
scroll.ElasticBehavior = Enum.ElasticBehavior.WhenScrollable
scroll.Parent = panel
Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 8)

local padding = Instance.new("UIPadding")
padding.PaddingTop = UDim.new(0, 8)
padding.PaddingBottom = UDim.new(0, 10)
padding.PaddingLeft = UDim.new(0, 8)
padding.PaddingRight = UDim.new(0, 8)
padding.Parent = scroll

local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local function addToggle(order, key, title)
    local row = Instance.new("TextButton")
    row.Name = "Toggle_" .. key
    row.LayoutOrder = order
    row.Size = UDim2.new(1, -2, 0, 42)
    row.BackgroundColor3 = C.row
    row.BorderSizePixel = 0
    row.Text = ""
    row.AutoButtonColor = true
    row.Parent = scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 5)

    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(10, 0)
    label.Size = UDim2.new(1, -58, 1, 0)
    label.Font = Enum.Font.GothamBold
    label.Text = title
    label.TextColor3 = C.white
    label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row

    local box = Instance.new("Frame")
    box.Name = "Checkbox"
    box.Size = UDim2.fromOffset(20, 20)
    box.Position = UDim2.new(1, -33, 0.5, -10)
    box.BackgroundColor3 = C.navy
    box.BorderSizePixel = 0
    box.Parent = row
    -- Square Roblox-style checkbox: crisp corners, thin outline, blue fill when checked.
    local boxStroke = Instance.new("UIStroke")
    boxStroke.Color = C.ice
    boxStroke.Thickness = 1.4
    boxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
    boxStroke.Parent = box

    local tick = Instance.new("TextLabel")
    tick.Name = "Tick"
    tick.BackgroundTransparency = 1
    tick.Size = UDim2.fromScale(1, 1)
    tick.Position = UDim2.fromOffset(0, -1)
    tick.Font = Enum.Font.GothamBlack
    tick.Text = "✓"
    tick.TextColor3 = C.white
    tick.TextSize = 15
    tick.Visible = false
    tick.Parent = box
    checkboxes[key] = box
    row.Activated:Connect(function() enableFeature(key) end)
end

local function addAction(order, title, callback, color)
    local button = Instance.new("TextButton")
    button.LayoutOrder = order
    button.Size = UDim2.new(1, -2, 0, 42)
    button.BackgroundColor3 = color or C.blue
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBlack
    button.Text = title
    button.TextColor3 = C.white
    button.TextSize = 11
    button.Parent = scroll
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 5)
    button.Activated:Connect(callback)
end

addToggle(1, "Korblox", "KORBLOX STYLE • RESPAWN LOCK")
addToggle(2, "Headless", "HEADLESS STYLE • RESPAWN LOCK")
addToggle(3, "Dominus", "DOMINUS • BLUE WINGED PREVIEW")
addToggle(4, "Valkyrie", "VALKYRIE • DIVINE DIADEM")
addToggle(5, "Money", "MONEY ERUPTION • BODY BURST")
addToggle(6, "Lightning", "RANDOM LIGHTNING • 1–5 PER BURST")
addToggle(7, "BlueEyes", "BLUE FLAME EYES")
addToggle(8, "Sparkles", "DIVINE SPARKLES • RANDOM")
addToggle(9, "Tag", "SZU VERIFIED NAME TAG")
local masterOffButton = Instance.new("TextButton")
masterOffButton.Name = "MasterOff"
masterOffButton.Position = UDim2.new(0, 10, 1, -76)
masterOffButton.Size = UDim2.new(0.5, -14, 0, 34)
masterOffButton.BackgroundColor3 = Color3.fromRGB(125, 35, 55)
masterOffButton.BorderSizePixel = 0
masterOffButton.Font = Enum.Font.GothamBlack
masterOffButton.Text = "MASTER OFF"
masterOffButton.TextColor3 = C.white
masterOffButton.TextSize = 10
masterOffButton.Parent = panel
Instance.new("UICorner", masterOffButton).CornerRadius = UDim.new(0, 5)
masterOffButton.Activated:Connect(masterOff)

local masterOnButton = Instance.new("TextButton")
masterOnButton.Name = "MasterOn"
masterOnButton.Position = UDim2.new(0.5, 4, 1, -76)
masterOnButton.Size = UDim2.new(0.5, -14, 0, 34)
masterOnButton.BackgroundColor3 = Color3.fromRGB(22, 100, 72)
masterOnButton.BorderSizePixel = 0
masterOnButton.Font = Enum.Font.GothamBlack
masterOnButton.Text = "MASTER ON"
masterOnButton.TextColor3 = C.white
masterOnButton.TextSize = 10
masterOnButton.Parent = panel
Instance.new("UICorner", masterOnButton).CornerRadius = UDim.new(0, 5)
masterOnButton.Activated:Connect(masterOn)

local footer = Instance.new("TextLabel")
footer.BackgroundTransparency = 1
footer.Position = UDim2.new(0, 6, 1, -30)
footer.Size = UDim2.new(1, -12, 0, 14)
footer.Font = Enum.Font.Gotham
footer.Text = "BY AETHER & AZAM • CLIENT-SIDE PREVIEW"
footer.TextColor3 = C.muted
footer.TextSize = 8
footer.Parent = panel

local minimized = false
minimize.Activated:Connect(function()
    minimized = not minimized
    scroll.Visible = not minimized
    statusLabel.Visible = not minimized
    subtitle.Visible = not minimized
    footer.Visible = not minimized
    masterOffButton.Visible = not minimized
    masterOnButton.Visible = not minimized
    panel.Size = minimized and UDim2.fromOffset(320, 52) or UDim2.fromOffset(320, 510)
    minimize.Text = minimized and "+" or "—"
end)

-- Drag support for mouse and touch.
local dragging = false
local dragInput, dragStart, startPosition
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPosition = panel.Position
        dragInput = input
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(
            startPosition.X.Scale, startPosition.X.Offset + delta.X,
            startPosition.Y.Scale, startPosition.Y.Offset + delta.Y
        )
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input == dragInput or input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

player.CharacterAdded:Connect(function(newCharacter)
    character = newCharacter
    task.defer(function()
        applyAll(newCharacter)
    end)
end)

gui.Destroying:Connect(function()
    for key in pairs(runtime) do stopRuntime(key) end
end)

character = player.Character
if character then task.defer(function() applyAll(character) end) end
refreshCheckboxes()
