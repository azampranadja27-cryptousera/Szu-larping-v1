--[[
    SZU V21 | BLUE DIVINE ULTIMATE
    Local cosmetic preview only. Place in StarterPlayer > StarterPlayerScripts.
    Effects are client-side and do not grant Roblox Limited items or modify inventory.
]]

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local TweenService = game:GetService("TweenService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")
local GUI_NAME = "SZU_V21_BLUE_DIVINE"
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
    green = Color3.fromRGB(115, 255, 170),
}
local active = {
    Money = false, Lightning = false, BlueEyes = false, Sparkles = false,
    Headless = false, Korblox = false, Dominus = false, Valkyrie = false, Tag = true,
}
local char, statusText
local checkboxes = {}
local connections = {}
local originalParts, originalDecals = {}, {}
local minimized, dragging = false, false
local dragStart, panelStart

local old = playerGui:FindFirstChild(GUI_NAME)
if old then old:Destroy() end

local function status(msg, bad)
    if statusText then
        statusText.Text = msg
        statusText.TextColor3 = bad and Color3.fromRGB(255, 125, 135) or C.ice
    end
end

local function disconnect(name)
    local item = connections[name]
    if item then
        if typeof(item) == "RBXScriptConnection" then
            item:Disconnect()
        elseif type(item) == "thread" then
            pcall(task.cancel, item)
        end
        connections[name] = nil
    end
end

local function folderFor(character, name)
    if not character then return end
    local f = character:FindFirstChild(name)
    if f then f:Destroy() end
    if name == "SZU_V21_BlueEyes" then
        local head = character:FindFirstChild("Head")
        if head then
            for _, child in ipairs(head:GetChildren()) do
                if child:IsA("Attachment") and child.Name == "BlueFlameEye" then
                    child:Destroy()
                end
            end
        end
    end
end

local function newFolder(character, name)
    folderFor(character, name)
    local f = Instance.new("Folder")
    f.Name = name
    f.Parent = character
    return f
end

local function makePart(parent, name, size, color, material, cf, shape)
    local p = Instance.new("Part")
    p.Name = name
    p.Size = size
    p.Color = color
    p.Material = material or Enum.Material.Neon
    p.Anchored = true
    p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
    p.CastShadow = false
    p.CFrame = cf
    if shape then p.Shape = shape end
    p.Parent = parent
    return p
end

local function makeBillboardTag(character)
    folderFor(character, "SZU_V21_Tag")
    if not active.Tag then return end
    local head = character:FindFirstChild("Head")
    if not head then return end
    local gui = Instance.new("BillboardGui")
    gui.Name = "SZU_V21_Tag"
    gui.Adornee = head
    gui.Size = UDim2.fromOffset(130, 34)
    gui.StudsOffset = Vector3.new(0, 2.6, 0)
    gui.AlwaysOnTop = true
    gui.Parent = character
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Size = UDim2.fromScale(1, 1)
    label.Font = Enum.Font.GothamBlack
    label.Text = "SZU  ✓"
    label.TextColor3 = C.ice
    label.TextStrokeTransparency = 0.25
    label.TextScaled = true
    label.Parent = gui
end

local function setHidden(part, hide)
    if not part or not part:IsA("BasePart") then return end
    if originalParts[part] == nil then
        originalParts[part] = part.LocalTransparencyModifier
    end
    part.LocalTransparencyModifier = hide and 1 or originalParts[part]
end

local function setFaceHidden(head, hide)
    if not head then return end
    for _, d in ipairs(head:GetChildren()) do
        if d:IsA("Decal") or d:IsA("Texture") then
            if originalDecals[d] == nil then originalDecals[d] = d.Transparency end
            d.Transparency = hide and 1 or originalDecals[d]
        end
    end
end

local function applyBody(character)
    local head = character:FindFirstChild("Head")
    if active.Headless then
        setHidden(head, true)
        setFaceHidden(head, true)
    end
    if active.Korblox then
        setHidden(character:FindFirstChild("LeftLowerLeg") or character:FindFirstChild("Left Leg"), true)
        setHidden(character:FindFirstChild("LeftFoot"), true)
    end
end

local function addEyeFlames(character)
    disconnect("BlueEyes")
    folderFor(character, "SZU_V21_BlueEyes")
    if not active.BlueEyes then return end
    local head = character:FindFirstChild("Head")
    if not head then return end
    local folder = Instance.new("Folder")
    folder.Name = "SZU_V21_BlueEyes"
    folder.Parent = character
    for _, side in ipairs({-1, 1}) do
        local a = Instance.new("Attachment")
        a.Name = "BlueFlameEye"
        a.Position = Vector3.new(side * 0.19, -0.055, -0.505)
        a.Parent = head
        local light = Instance.new("PointLight")
        light.Color = C.blue
        light.Brightness = 1.8
        light.Range = 5
        light.Parent = a
        local flame = Instance.new("ParticleEmitter")
        flame.Name = "EyeFlame"
        flame.Texture = "rbxasset://textures/particles/fire_main.dds"
        flame.Color = ColorSequence.new(C.ice, C.blue)
        flame.LightEmission = 1
        flame.Rate = 16
        flame.Lifetime = NumberRange.new(0.18, 0.32)
        flame.Speed = NumberRange.new(0.15, 0.45)
        flame.SpreadAngle = Vector2.new(12, 12)
        flame.Size = NumberSequence.new({
            NumberSequenceKeypoint.new(0, 0.12),
            NumberSequenceKeypoint.new(1, 0)
        })
        flame.Parent = a
    end
end

local function makeMoney(character)
    disconnect("Money")
    folderFor(character, "SZU_V21_Money")
    if not active.Money then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local folder = Instance.new("Folder")
    folder.Name = "SZU_V21_Money"
    folder.Parent = character
    local highlight = Instance.new("Highlight")
    highlight.Adornee = character
    highlight.FillColor = C.green
    highlight.OutlineColor = Color3.fromRGB(210, 255, 225)
    highlight.FillTransparency = 0.82
    highlight.OutlineTransparency = 0.25
    highlight.Parent = folder

    local rng = Random.new()
    local elapsed, nextBurst = 0, 0
    connections.Money = RunService.Heartbeat:Connect(function(dt)
        if not root.Parent or not folder.Parent then disconnect("Money") return end
        elapsed += dt
        if elapsed < nextBurst then return end
        nextBurst = elapsed + 0.16
        -- Erupting money: short-lived green/gold bill-like cards burst upward.
        for i = 1, 4 do
            local p = Instance.new("Part")
            p.Name = "MoneyBill"
            p.Size = Vector3.new(0.22, 0.015, 0.12)
            p.Material = Enum.Material.Neon
            p.Color = (i % 2 == 0) and C.green or Color3.fromRGB(255, 220, 105)
            p.Anchored = true
            p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
            p.CFrame = root.CFrame * CFrame.new(
                rng:NextNumber(-0.55, 0.55),
                rng:NextNumber(-0.1, 0.65),
                rng:NextNumber(-0.55, 0.55)
            )
            p.Parent = folder
            local rise = rng:NextNumber(2.0, 4.2)
            local side = Vector3.new(rng:NextNumber(-1.6, 1.6), rise, rng:NextNumber(-1.6, 1.6))
            local goal = {CFrame = p.CFrame * CFrame.new(side) * CFrame.Angles(0, 0, math.rad(rng:NextInteger(-240, 240))), Transparency = 1}
            local tw = TweenService:Create(p, TweenInfo.new(rng:NextNumber(0.75, 1.15), Enum.EasingStyle.Quad, Enum.EasingDirection.Out), goal)
            tw:Play()
            tw.Completed:Connect(function() if p.Parent then p:Destroy() end end)
        end
    end)
end

local function makeLightning(character)
    disconnect("Lightning")
    folderFor(character, "SZU_V21_Lightning")
    if not active.Lightning then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local folder = Instance.new("Folder")
    folder.Name = "SZU_V21_Lightning"
    folder.Parent = character
    local rng = Random.new()
    local running, strikeCount = false, 0
    local function strike()
        if not folder.Parent or not root.Parent then return end
        running = true
        strikeCount += 1
        local base = root.Position + Vector3.new(rng:NextNumber(-1.3, 1.3), rng:NextNumber(-0.8, 1.6), rng:NextNumber(-1.3, 1.3))
        local points = {base}
        for n = 1, 5 do
            local prev = points[#points]
            points[#points + 1] = prev + Vector3.new(rng:NextNumber(-0.42, 0.42), rng:NextNumber(0.25, 0.65), rng:NextNumber(-0.42, 0.42))
        end
        for n = 1, #points - 1 do
            local a, b = points[n], points[n + 1]
            local delta = b - a
            local seg = makePart(folder, "LightningStrike", Vector3.new(0.055, delta.Magnitude, 0.055),
                n % 2 == 0 and C.ice or C.blue, Enum.Material.Neon,
                CFrame.lookAt((a + b) / 2, b) * CFrame.Angles(math.pi / 2, 0, 0))
            seg.Transparency = 0.05
        end
        task.delay(1, function()
            for _, obj in ipairs(folder:GetChildren()) do
                if obj.Name == "LightningStrike" then obj:Destroy() end
            end
            running = false
        end)
    end
    connections.Lightning = task.spawn(function()
        while folder.Parent and root.Parent do
            task.wait(rng:NextNumber(0.35, 1.1))
            if not running and strikeCount < 11 then
                strike()
            elseif strikeCount >= 11 then
                task.wait(rng:NextNumber(1.5, 3))
                strikeCount = 0
            end
        end
    end)
end

local function makeSparkles(character)
    disconnect("Sparkles")
    folderFor(character, "SZU_V21_Sparkles")
    if not active.Sparkles then return end
    local root = character:FindFirstChild("HumanoidRootPart")
    if not root then return end
    local folder = Instance.new("Folder")
    folder.Name = "SZU_V21_Sparkles"
    folder.Parent = character
    local rng = Random.new()
    connections.Sparkles = task.spawn(function()
        while folder.Parent and root.Parent do
            task.wait(rng:NextNumber(0.45, 1.25))
            for i = 1, 2 do
                local offset = Vector3.new(rng:NextNumber(-1.4, 1.4), rng:NextNumber(-0.5, 2.2), rng:NextNumber(-1.4, 1.4))
                local pos = root.Position + offset
                local spark = makePart(folder, "DivineSparkle", Vector3.new(0.12, 0.12, 0.12), C.ice, Enum.Material.Neon,
                    CFrame.new(pos), Enum.PartType.Ball)
                local light = Instance.new("PointLight")
                light.Color = C.blue
                light.Brightness = 1.5
                light.Range = 4
                light.Parent = spark
                local tween = TweenService:Create(spark, TweenInfo.new(1), {
                    Transparency = 1, Size = Vector3.new(0.02, 0.02, 0.02)
                })
                tween:Play()
                tween.Completed:Connect(function() if spark.Parent then spark:Destroy() end end)
            end
        end
    end)
end

local function makeHeadwear(character, style)
    local head = character:FindFirstChild("Head")
    if not head then return end
    local folderName = "SZU_V21_" .. style
    folderFor(character, folderName)
    if not active[style] then return end
    local folder = Instance.new("Folder")
    folder.Name = folderName
    folder.Parent = character
    local function weldPart(name, size, color, offset, shape)
        local p = Instance.new("Part")
        p.Name, p.Size, p.Color = name, size, color
        p.Material = Enum.Material.Metal
        p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, true
        p.Anchored = false
        if shape then p.Shape = shape end
        p.CFrame = head.CFrame * offset
        p.Parent = folder
        local w = Instance.new("WeldConstraint")
        w.Part0, w.Part1, w.Parent = head, p, p
    end
    if style == "Dominus" then
        weldPart("BlueDominusCrown", Vector3.new(1.35, 0.48, 1.1), C.blue, CFrame.new(0, 0.4, 0), Enum.PartType.Ball)
        for _, s in ipairs({-1, 1}) do
            weldPart("DominusWing", Vector3.new(0.22, 1.05, 0.18), C.ice,
                CFrame.new(s * 0.72, 0.62, 0.45) * CFrame.Angles(0, 0, math.rad(s * -48)))
        end
    else
        weldPart("ValkyrieDiadem", Vector3.new(1.4, 0.2, 0.9), C.ice, CFrame.new(0, 0.43, 0))
        for _, s in ipairs({-1, 1}) do
            for n = 1, 3 do
                weldPart("ValkyrieFeather", Vector3.new(0.2, 0.7 + n * 0.1, 0.14), C.ice,
                    CFrame.new(s * (0.42 + n * 0.2), 0.55, 0.16) * CFrame.Angles(0, 0, math.rad(s * (-25 - n * 9))))
            end
        end
    end
end

local function clearCharacterEffects(character)
    for _, name in ipairs({
        "SZU_V21_Money", "SZU_V21_Lightning", "SZU_V21_Sparkles",
        "SZU_V21_BlueEyes", "SZU_V21_Tag", "SZU_V21_Dominus", "SZU_V21_Valkyrie"
    }) do folderFor(character, name) end
    for name in pairs(connections) do disconnect(name) end
end

local function applyAll(character)
    if not character or character ~= player.Character then return end
    character:WaitForChild("Humanoid", 10)
    character:WaitForChild("Head", 10)
    character:WaitForChild("HumanoidRootPart", 10)
    if character ~= player.Character then return end
    char = character
    table.clear(originalParts)
    table.clear(originalDecals)
    applyBody(character)
    makeHeadwear(character, "Dominus")
    makeHeadwear(character, "Valkyrie")
    makeNameTag(character)
    addEyeFlames(character)
    makeMoney(character)
    makeLightning(character)
    makeSparkles(character)
    status("V21 visuals restored after respawn.", false)
end

local function refreshChecks()
    for key, box in pairs(checkboxes) do
        if box and box.Parent then
            box.Text = active[key] and "✓" or ""
            box.BackgroundColor3 = active[key] and C.blue or C.navy
        end
    end
end

local function toggle(key)
    active[key] = not active[key]
    local character = player.Character
    if character then
        if key == "Money" then makeMoney(character)
        elseif key == "Lightning" then makeLightning(character)
        elseif key == "Sparkles" then makeSparkles(character)
        elseif key == "BlueEyes" then addEyeFlames(character)
        elseif key == "Dominus" or key == "Valkyrie" then makeHeadwear(character, key)
        elseif key == "Tag" then makeNameTag(character)
        elseif key == "Headless" then
            local h = character:FindFirstChild("Head")
            setHidden(h, active.Headless); setFaceHidden(h, active.Headless)
        elseif key == "Korblox" then
            setHidden(character:FindFirstChild("LeftLowerLeg") or character:FindFirstChild("Left Leg"), active.Korblox)
            setHidden(character:FindFirstChild("LeftFoot"), active.Korblox)
        end
    end
    refreshChecks()
    status(key .. (active[key] and " ON" or " OFF"), false)
end

local function stopAll()
    for k in pairs(active) do active[k] = false end
    local character = player.Character
    if character then
        clearCharacterEffects(character)
        for part, value in pairs(originalParts) do
            if part and part.Parent then part.LocalTransparencyModifier = value end
        end
        for decal, value in pairs(originalDecals) do
            if decal and decal.Parent then decal.Transparency = value end
        end
    end
    table.clear(originalParts); table.clear(originalDecals)
    refreshChecks()
    status("SZU STOP • all visuals OFF", false)
end

-- Interface
local gui = Instance.new("ScreenGui")
gui.Name = GUI_NAME
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(312, 500)
panel.Position = UDim2.new(0.5, -156, 0.5, -250)
panel.BackgroundColor3 = C.navy
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 13)
local outline = Instance.new("UIStroke")
outline.Color, outline.Thickness = C.blue, 1.6
outline.Parent = panel

local header = Instance.new("TextButton")
header.Size = UDim2.new(1, -58, 0, 39)
header.Position = UDim2.fromOffset(12, 6)
header.BackgroundTransparency = 1
header.Text = "SZU  ▣"
header.TextColor3 = C.white
header.Font = Enum.Font.GothamBlack
header.TextSize = 23
header.TextXAlignment = Enum.TextXAlignment.Left
header.Parent = panel

local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(34, 30)
mini.Position = UDim2.new(1, -45, 0, 9)
mini.BackgroundColor3 = C.row
mini.Text = "—"
mini.TextColor3 = C.white
mini.Font = Enum.Font.GothamBold
mini.TextSize = 18
mini.Parent = panel
Instance.new("UICorner", mini).CornerRadius = UDim.new(0, 6)

local subtitle = Instance.new("TextLabel")
subtitle.BackgroundTransparency = 1
subtitle.Position = UDim2.fromOffset(12, 44)
subtitle.Size = UDim2.new(1, -24, 0, 18)
subtitle.Font = Enum.Font.GothamBold
subtitle.Text = "BLUE DIVINE • V21 ULTIMATE"
subtitle.TextColor3 = C.ice
subtitle.TextSize = 10
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = panel

statusText = Instance.new("TextLabel")
statusText.BackgroundTransparency = 1
statusText.Position = UDim2.fromOffset(12, 65)
statusText.Size = UDim2.new(1, -24, 0, 24)
statusText.Font = Enum.Font.Gotham
statusText.Text = "Ready • local cosmetic preview"
statusText.TextColor3 = C.muted
statusText.TextSize = 10
statusText.TextWrapped = true
statusText.TextXAlignment = Enum.TextXAlignment.Left
statusText.Parent = panel

local scroll = Instance.new("ScrollingFrame")
scroll.Name = "FeatureScroll"
scroll.Position = UDim2.fromOffset(10, 94)
scroll.Size = UDim2.new(1, -20, 1, -128)
scroll.BackgroundColor3 = C.inner
scroll.BorderSizePixel = 0
scroll.ScrollBarThickness = 4
scroll.ScrollBarImageColor3 = C.blue
scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
scroll.CanvasSize = UDim2.fromOffset(0, 0)
scroll.ScrollingDirection = Enum.ScrollingDirection.Y
scroll.Active = true
scroll.Parent = panel
Instance.new("UICorner", scroll).CornerRadius = UDim.new(0, 9)
local pad = Instance.new("UIPadding")
pad.PaddingTop, pad.PaddingBottom = UDim.new(0, 8), UDim.new(0, 8)
pad.PaddingLeft, pad.PaddingRight = UDim.new(0, 8), UDim.new(0, 8)
pad.Parent = scroll
local layout = Instance.new("UIListLayout")
layout.Padding = UDim.new(0, 6)
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = scroll

local function addToggle(order, key, title)
    local row = Instance.new("TextButton")
    row.Name = "Toggle_" .. key
    row.LayoutOrder = order
    row.Size = UDim2.new(1, -2, 0, 39)
    row.BackgroundColor3 = C.row
    row.BorderSizePixel = 0
    row.Text = ""
    row.Parent = scroll
    Instance.new("UICorner", row).CornerRadius = UDim.new(0, 6)
    local label = Instance.new("TextLabel")
    label.BackgroundTransparency = 1
    label.Position = UDim2.fromOffset(10, 0)
    label.Size = UDim2.new(1, -54, 1, 0)
    label.Font = Enum.Font.GothamBold
    label.Text = title
    label.TextColor3 = C.white
    label.TextSize = 10
    label.TextXAlignment = Enum.TextXAlignment.Left
    label.Parent = row
    local box = Instance.new("TextLabel")
    box.Name = "Checkbox"
    box.Size = UDim2.fromOffset(21, 21)
    box.Position = UDim2.new(1, -32, 0.5, -10)
    box.BackgroundColor3 = C.navy
    box.BorderSizePixel = 0
    box.Font = Enum.Font.GothamBlack
    box.Text = ""
    box.TextColor3 = C.white
    box.TextSize = 15
    box.Parent = row
    Instance.new("UICorner", box).CornerRadius = UDim.new(0, 2)
    local stroke = Instance.new("UIStroke")
    stroke.Color, stroke.Thickness = C.ice, 1
    stroke.Parent = box
    checkboxes[key] = box
    row.Activated:Connect(function() toggle(key) end)
end

local function addAction(order, title, callback, color)
    local button = Instance.new("TextButton")
    button.LayoutOrder = order
    button.Size = UDim2.new(1, -2, 0, 38)
    button.BackgroundColor3 = color or C.button
    button.BorderSizePixel = 0
    button.Font = Enum.Font.GothamBlack
    button.Text = title
    button.TextColor3 = C.white
    button.TextSize = 11
    button.Parent = scroll
    Instance.new("UICorner", button).CornerRadius = UDim.new(0, 6)
    button.Activated:Connect(callback)
end

addToggle(1, "Headless", "HEADLESS STYLE")
addToggle(2, "Korblox", "KORBLOX STYLE")
addToggle(3, "Dominus", "DOMINUS • BLUE WINGED PREVIEW")
addToggle(4, "Valkyrie", "VALKYRIE • DIVINE DIADEM PREVIEW")
addToggle(5, "Money", "MONEY ERUPTION • BODY BURST")
addToggle(6, "Lightning", "RANDOM LIGHTNING • 11 STRIKES")
addToggle(7, "BlueEyes", "BLUE FLAME EYES")
addToggle(8, "Sparkles", "DIVINE SPARKLES • 2 RANDOM")
addToggle(9, "Tag", "SZU VERIFIED NAME TAG")
addAction(10, "SZU STOP • STOP ALL EFFECTS", stopAll, Color3.fromRGB(120, 35, 55))

local footer = Instance.new("TextLabel")
footer.BackgroundTransparency = 1
footer.Position = UDim2.new(0, 6, 1, -20)
footer.Size = UDim2.new(1, -12, 0, 14)
footer.Font = Enum.Font.Gotham
footer.Text = "LOCAL COSMETIC PREVIEW • CLIENT SIDE"
footer.TextColor3 = C.muted
footer.TextSize = 8
footer.Parent = panel

mini.Activated:Connect(function()
    minimized = not minimized
    scroll.Visible = not minimized
    statusText.Visible = not minimized
    subtitle.Visible = not minimized
    footer.Visible = not minimized
    panel.Size = minimized and UDim2.fromOffset(312, 52) or UDim2.fromOffset(312, 500)
    mini.Text = minimized and "+" or "—"
end)

header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart, panelStart = input.Position, panel.Position
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local d = input.Position - dragStart
        panel.Position = UDim2.new(panelStart.X.Scale, panelStart.X.Offset + d.X, panelStart.Y.Scale, panelStart.Y.Offset + d.Y)
    end
end)
UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

player.CharacterAdded:Connect(function(newChar)
    char = newChar
    -- Keep toggles alive; re-attach each enabled visual to the new character.
    task.defer(function() applyAll(newChar) end)
end)

gui.Destroying:Connect(function()
    for name in pairs(connections) do disconnect(name) end
end)

char = player.Character
if char then task.defer(function() applyAll(char) end) end
refreshChecks()
