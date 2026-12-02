-- SZU V12 | PREMIUM LOCAL VISUAL
-- Roblox Studio LocalScript: StarterPlayer > StarterPlayerScripts
-- Client-side cosmetic preview only. Does not change other players or server-owned avatar data.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local oldGui = playerGui:FindFirstChild("SZU_V12")
if oldGui then oldGui:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SZU_V12"
gui.ResetOnSpawn = false
gui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
gui.Parent = playerGui

local panel = Instance.new("Frame")
panel.Name = "Main"
panel.Size = UDim2.fromOffset(310, 430)
panel.Position = UDim2.new(0.5, -155, 0.5, -215)
panel.BackgroundColor3 = Color3.fromRGB(13, 19, 33)
panel.BorderSizePixel = 0
panel.Parent = gui
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 18)

local stroke = Instance.new("UIStroke", panel)
stroke.Color = Color3.fromRGB(70, 175, 255)
stroke.Thickness = 1.8

local function label(parent, text, size, pos, color, textSize)
    local x = Instance.new("TextLabel")
    x.BackgroundTransparency = 1
    x.Size, x.Position = size, pos
    x.Font = Enum.Font.GothamBold
    x.Text, x.TextColor3, x.TextSize = text, color, textSize
    x.Parent = parent
    return x
end

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundTransparency = 1
header.Parent = panel
label(header, "❄ SZU", UDim2.fromOffset(115, 36), UDim2.fromOffset(15, 5), Color3.fromRGB(240,248,255), 23)

local badge = Instance.new("Frame")
badge.Size = UDim2.fromOffset(21, 21)
badge.Position = UDim2.fromOffset(119, 12)
badge.BackgroundColor3 = Color3.fromRGB(32, 145, 255)
badge.BorderSizePixel = 0
badge.Parent = header
Instance.new("UICorner", badge).CornerRadius = UDim.new(1, 0)
label(badge, "✓", UDim2.fromScale(1,1), UDim2.fromOffset(0,-1), Color3.new(1,1,1), 14)

local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(32, 30)
mini.Position = UDim2.new(1, -43, 0, 8)
mini.BackgroundColor3 = Color3.fromRGB(39,59,88)
mini.Text, mini.TextColor3 = "—", Color3.new(1,1,1)
mini.Font, mini.TextSize = Enum.Font.GothamBold, 18
mini.Parent = header
Instance.new("UICorner", mini).CornerRadius = UDim.new(0,9)

label(panel, "PREMIUM LOCAL VISUAL HUB • V12", UDim2.new(1,-20,0,20),
    UDim2.fromOffset(10,48), Color3.fromRGB(160,190,225), 10)
local status = label(panel, "Ready • visuals persist through respawn", UDim2.new(1,-24,0,28),
    UDim2.fromOffset(12,72), Color3.fromRGB(130,225,175), 10)
status.TextWrapped = true

-- Active settings are intentionally kept when the character respawns.
local active = {
    Headless = false, Korblox = false, Dominus = false,
    Valkyrie = false, Money = false, Lightning = false, Tag = true
}
local savedParts, savedDecals = {}, {}
local auraConnection, auraFolder, auraItems = nil, nil, {}

local function currentCharacter()
    return player.Character
end

local function clearChild(parent, name)
    local obj = parent and parent:FindFirstChild(name)
    if obj then obj:Destroy() end
end

local function rememberPart(part)
    if part and part:IsA("BasePart") and savedParts[part] == nil then
        savedParts[part] = part.LocalTransparencyModifier
    end
end

local function setHidden(part, yes)
    if not (part and part:IsA("BasePart")) then return end
    rememberPart(part)
    part.LocalTransparencyModifier = yes and 1 or savedParts[part]
end

local function setFaceHidden(head, yes)
    if not head then return end
    for _, obj in ipairs(head:GetChildren()) do
        if obj:IsA("Decal") or obj:IsA("Texture") then
            if savedDecals[obj] == nil then savedDecals[obj] = obj.Transparency end
            obj.Transparency = yes and 1 or savedDecals[obj]
        end
    end
end

local function makeNameTag(char, enabled)
    clearChild(char, "SZU_NameTag")
    if not enabled then return end
    local head = char and char:FindFirstChild("Head")
    if not head then return end

    local bb = Instance.new("BillboardGui")
    bb.Name, bb.Adornee, bb.AlwaysOnTop = "SZU_NameTag", head, true
    bb.Size, bb.StudsOffset, bb.MaxDistance = UDim2.fromOffset(164,42), Vector3.new(0,2.65,0), 120
    bb.Parent = char

    local txt = label(bb, "SZU", UDim2.fromOffset(112,40), UDim2.fromOffset(0,0),
        Color3.fromRGB(65,170,255), 29)
    txt.TextXAlignment = Enum.TextXAlignment.Right
    txt.TextStrokeTransparency = 0.25

    local dot = Instance.new("Frame")
    dot.Size, dot.Position = UDim2.fromOffset(23,23), UDim2.fromOffset(119,8)
    dot.BackgroundColor3, dot.BorderSizePixel = Color3.fromRGB(32,145,255), 0
    dot.Parent = bb
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1,0)
    label(dot, "✓", UDim2.fromScale(1,1), UDim2.fromOffset(0,-1), Color3.new(1,1,1), 16)
end

local function attach(folder, head, name, size, color, material, offset, shape, rotation)
    local part = Instance.new("Part")
    part.Name, part.Size, part.Color = name, size, color
    part.Material = material or Enum.Material.Metal
    part.CFrame = head.CFrame * offset * (rotation or CFrame.new())
    part.Anchored = false
    part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
    part.Massless = true
    part.TopSurface, part.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    if shape then part.Shape = shape end
    part.Parent = folder

    local weld = Instance.new("WeldConstraint")
    weld.Part0, weld.Part1, weld.Parent = head, part, part
    return part
end

local function makeHeadwear(char, style, enabled)
    clearChild(char, "SZU_" .. style)
    if not enabled then return end
    local head = char and char:FindFirstChild("Head")
    if not head then return end

    local folder = Instance.new("Folder")
    folder.Name, folder.Parent = "SZU_" .. style, char

    if style == "DominusPreview" then
        local dark = Color3.fromRGB(22,29,48)
        local metal = Color3.fromRGB(125,150,185)
        local cyan = Color3.fromRGB(65,190,255)
        attach(folder,head,"CrownShell",Vector3.new(1.45,.34,1.12),dark,Enum.Material.Metal,CFrame.new(0,.43,0))
        attach(folder,head,"FrontRim",Vector3.new(1.30,.12,.16),metal,Enum.Material.Metal,CFrame.new(0,.24,-.52))
        attach(folder,head,"VisorGlow",Vector3.new(1.05,.07,.08),cyan,Enum.Material.Neon,CFrame.new(0,.13,-.58))
        attach(folder,head,"CenterGem",Vector3.new(.28,.30,.18),cyan,Enum.Material.Neon,CFrame.new(0,.48,-.58),Enum.PartType.Ball)
        for _, side in ipairs({-1,1}) do
            attach(folder,head,"SideGuard",Vector3.new(.18,.55,.28),metal,Enum.Material.Metal,
                CFrame.new(side*.66,.03,-.12),nil,CFrame.Angles(0,0,math.rad(side*18)))
            attach(folder,head,"DominusHorn",Vector3.new(.20,.88,.20),dark,Enum.Material.Metal,
                CFrame.new(side*.70,.55,.05),Enum.PartType.Cylinder,CFrame.Angles(0,0,math.rad(side*-32)))
            attach(folder,head,"HornTip",Vector3.new(.15,.18,.15),cyan,Enum.Material.Neon,
                CFrame.new(side*.94,.94,0),Enum.PartType.Ball)
        end

    elseif style == "ValkyriePreview" then
        -- Ice Valkyrie-inspired fan crown: cyan band, purple side gem, icy white crystal feathers.
        local ice = Color3.fromRGB(190,245,255)
        local brightIce = Color3.fromRGB(235,252,255)
        local cyan = Color3.fromRGB(55,205,255)
        local purple = Color3.fromRGB(126,45,190)
        attach(folder,head,"IceCrownBand",Vector3.new(1.52,.24,1.12),cyan,Enum.Material.Neon,CFrame.new(0,.40,0))
        attach(folder,head,"FrontCrownPlate",Vector3.new(.72,.34,.16),Color3.fromRGB(80,190,235),
            Enum.Material.Glass,CFrame.new(0,.49,-.53))
        attach(folder,head,"PurpleSideGem",Vector3.new(.34,.42,.22),purple,Enum.Material.Neon,
            CFrame.new(.40,.48,-.58),Enum.PartType.Ball)
        attach(folder,head,"CenterIceGem",Vector3.new(.18,.22,.14),brightIce,Enum.Material.Neon,
            CFrame.new(-.12,.54,-.62),Enum.PartType.Ball)

        -- Seven tapered crystal-like spikes form the Valkyrie fan.
        for i = 1, 7 do
            local x = (i - 4) * .245
            local height = 1.00 + (1 - math.abs(i - 4) / 4) * .48
            local spike = Instance.new("WedgePart")
            spike.Name = "IceFeather_" .. i
            spike.Size = Vector3.new(.22, height, .18)
            spike.Color = (i % 2 == 0) and ice or brightIce
            spike.Material = Enum.Material.Neon
            spike.Anchored = false
            spike.CanCollide, spike.CanTouch, spike.CanQuery = false, false, false
            spike.Massless = true
            spike.CFrame = head.CFrame * CFrame.new(x, .73 + height*.28, .04)
                * CFrame.Angles(0, 0, math.rad(-x * 38))
            spike.Parent = folder
            local weld = Instance.new("WeldConstraint")
            weld.Part0, weld.Part1, weld.Parent = head, spike, spike
        end
        for _, side in ipairs({-1,1}) do
            attach(folder,head,"SideCrystal",Vector3.new(.20,.48,.18),ice,Enum.Material.Glass,
                CFrame.new(side*.73,.62,.02),nil,CFrame.Angles(0,0,math.rad(side*-35)))
        end
    end
end

local function stopAura()
    if auraConnection then auraConnection:Disconnect(); auraConnection = nil end
    if auraFolder then auraFolder:Destroy(); auraFolder = nil end
    table.clear(auraItems)
end

local function makeAura(kind, enabled)
    active.Money = (kind == "Money") and enabled
    active.Lightning = (kind == "Lightning") and enabled
    stopAura()
    if not enabled then
        status.Text = kind .. " aura OFF."
        return
    end

    local char = currentCharacter()
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then status.Text = "Character is loading."; return end

    auraFolder = Instance.new("Folder")
    auraFolder.Name, auraFolder.Parent = "SZU_Aura", char

    if kind == "Money" then
        local glow = Instance.new("Highlight")
        glow.Name, glow.Adornee = "MoneyGlow", char
        glow.FillColor, glow.OutlineColor = Color3.fromRGB(65,255,125), Color3.fromRGB(160,255,190)
        glow.FillTransparency, glow.OutlineTransparency = .55, .15
        glow.DepthMode, glow.Parent = Enum.HighlightDepthMode.AlwaysOnTop, auraFolder
        local light = Instance.new("PointLight")
        light.Name, light.Color = "MoneyLight", Color3.fromRGB(80,255,135)
        light.Brightness, light.Range, light.Parent = 1.5, 11, root
        table.insert(auraItems, {light=light, glow=glow})
    else
        -- Jagged multi-segment arcs flash around the torso instead of plain floating rods.
        for arc = 1, 4 do
            local segments = {}
            for seg = 1, 4 do
                local p = Instance.new("Part")
                p.Name = "SZU_LightningSegment"
                p.Anchored = true
                p.CanCollide, p.CanTouch, p.CanQuery = false, false, false
                p.Material = Enum.Material.Neon
                p.Color = (arc % 2 == 0) and Color3.fromRGB(170,245,255) or Color3.fromRGB(65,175,255)
                p.Transparency = .12
                p.Size = Vector3.new(.055,.5,.055)
                p.Parent = auraFolder
                table.insert(segments, p)
            end
            table.insert(auraItems, {segments=segments, arc=arc})
        end
        local glow = Instance.new("Highlight")
        glow.Name, glow.Adornee = "LightningGlow", char
        glow.FillColor, glow.OutlineColor = Color3.fromRGB(35,135,255), Color3.fromRGB(150,230,255)
        glow.FillTransparency, glow.OutlineTransparency = .91, .28
        glow.DepthMode, glow.Parent = Enum.HighlightDepthMode.AlwaysOnTop, auraFolder
    end

    local started = os.clock()
    auraConnection = RunService.RenderStepped:Connect(function()
        if not root.Parent or not auraFolder or not auraFolder.Parent then
            stopAura()
            return
        end
        local t = os.clock() - started
        for _, item in ipairs(auraItems) do
            if item.light and item.light.Parent then
                item.light.Brightness = 1.1 + (math.sin(t*3)+1)*.5
                item.glow.FillTransparency = .48 + (math.sin(t*3)+1)*.08
            elseif item.segments then
                local angle = t*1.7 + item.arc*math.pi/2
                local points = {}
                local baseAngle = angle
                for n = 1, 5 do
                    local a = baseAngle + (n-1)*.22
                    local radius = .95 + ((n % 2) * .18)
                    points[n] = root.Position + Vector3.new(
                        math.cos(a)*radius,
                        -0.65 + (n-1)*.38 + math.sin(t*5+item.arc+n)*.12,
                        math.sin(a)*radius
                    )
                end
                for n, part in ipairs(item.segments) do
                    local a, b = points[n], points[n+1]
                    local delta = b-a
                    part.Size = Vector3.new(.045, delta.Magnitude, .045)
                    part.CFrame = CFrame.lookAt((a+b)/2, b) * CFrame.Angles(math.pi/2,0,0)
                    part.Transparency = .08 + math.abs(math.sin(t*12+item.arc+n))*.42
                end
            end
        end
    end)
    status.Text = kind .. " aura ON • local preview."
end

local function applyBodyStyles(char)
    local head = char:FindFirstChild("Head")
    if active.Headless then
        setHidden(head, true)
        setFaceHidden(head, true)
    end
    if active.Korblox then
        setHidden(char:FindFirstChild("LeftLowerLeg") or char:FindFirstChild("Left Leg"), true)
        setHidden(char:FindFirstChild("LeftFoot"), true)
    end
end

local function applyAllToCharacter(char)
    if not char or char ~= currentCharacter() then return end
    char:WaitForChild("Humanoid", 10)
    char:WaitForChild("Head", 10)
    char:WaitForChild("HumanoidRootPart", 10)
    if char ~= currentCharacter() then return end

    applyBodyStyles(char)
    if active.Dominus then makeHeadwear(char, "DominusPreview", true) end
    if active.Valkyrie then makeHeadwear(char, "ValkyriePreview", true) end
    makeNameTag(char, active.Tag)

    if active.Money then
        makeAura("Money", true)
    elseif active.Lightning then
        makeAura("Lightning", true)
    end
    status.Text = "Visuals restored after respawn."
end

local function resetVisuals()
    stopAura()
    local char = currentCharacter()
    if char then
        for obj, value in pairs(savedParts) do
            if obj and obj.Parent then obj.LocalTransparencyModifier = value end
        end
        for obj, value in pairs(savedDecals) do
            if obj and obj.Parent then obj.Transparency = value end
        end
        for _, name in ipairs({"SZU_DominusPreview","SZU_ValkyriePreview","SZU_NameTag"}) do
            clearChild(char, name)
        end
    end
    table.clear(savedParts)
    table.clear(savedDecals)
    for key in pairs(active) do active[key] = false end
    status.Text = "All local visuals reset through SZU."
end

local function toggleBody(style)
    local char = currentCharacter()
    if not char then return end
    active[style] = not active[style]
    if style == "Headless" then
        local head = char:FindFirstChild("Head")
        setHidden(head, active.Headless)
        setFaceHidden(head, active.Headless)
    else
        setHidden(char:FindFirstChild("LeftLowerLeg") or char:FindFirstChild("Left Leg"), active.Korblox)
        setHidden(char:FindFirstChild("LeftFoot"), active.Korblox)
    end
    status.Text = style .. (active[style] and " preview ON." or " preview OFF.")
end

local function toggleWear(style)
    local char = currentCharacter()
    if not char then return end
    active[style] = not active[style]
    makeHeadwear(char, style .. "Preview", active[style])
    status.Text = style .. (active[style] and " preview ON." or " preview OFF.")
end

local function toggleTag()
    active.Tag = not active.Tag
    makeNameTag(currentCharacter(), active.Tag)
    status.Text = active.Tag and "SZU verified tag ON." or "SZU tag OFF."
end

local function addButton(text, y, callback)
    local b = Instance.new("TextButton")
    b.Size, b.Position = UDim2.new(1,-28,0,33), UDim2.fromOffset(14,y)
    b.BackgroundColor3, b.TextColor3 = Color3.fromRGB(36,53,78), Color3.fromRGB(245,248,255)
    b.Text, b.TextSize, b.Font = text, 11, Enum.Font.GothamBold
    b.AutoButtonColor, b.Parent = true, panel
    Instance.new("UICorner", b).CornerRadius = UDim.new(0,9)
    b.Activated:Connect(callback)
end

addButton("HEADLESS STYLE  •  TOGGLE",105,function() toggleBody("Headless") end)
addButton("KORBLOX STYLE  •  TOGGLE",143,function() toggleBody("Korblox") end)
addButton("DOMINUS PREMIUM PREVIEW",181,function() toggleWear("Dominus") end)
addButton("ICE VALKYRIE PREMIUM PREVIEW",219,function() toggleWear("Valkyrie") end)
addButton("💸 MONEY BODY GLOW  •  TOGGLE",257,function() makeAura("Money",not active.Money) end)
addButton("⚡ LIGHTNING AURA  •  TOGGLE",295,function() makeAura("Lightning",not active.Lightning) end)
addButton("SZU VERIFIED NAME TAG  •  TOGGLE",333,toggleTag)
addButton("RESET ALL VISUALS",371,resetVisuals)
label(panel,"Developed by Aether & Azam",UDim2.new(1,-10,0,16),
    UDim2.fromOffset(5,408),Color3.fromRGB(145,168,198),9)

local minimized = false
mini.Activated:Connect(function()
    minimized = not minimized
    for _, obj in ipairs(panel:GetChildren()) do
        if obj ~= header and obj:IsA("GuiObject") then obj.Visible = not minimized end
    end
    panel.Size = minimized and UDim2.fromOffset(310,48) or UDim2.fromOffset(310,430)
    mini.Text = minimized and "+" or "—"
end)

local dragging, dragStart, startPos = false, nil, nil
header.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
        dragging, dragStart, startPos = true, input.Position, panel.Position
        input.Changed:Connect(function()
            if input.UserInputState == Enum.UserInputState.End then dragging = false end
        end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch) then
        local delta = input.Position - dragStart
        panel.Position = UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,
            startPos.Y.Scale,startPos.Y.Offset+delta.Y)
    end
end)

player.CharacterAdded:Connect(function(char)
    -- Do NOT clear active settings here. Rebuild the selected cosmetics on the new character.
    stopAura()
    task.defer(function()
        applyAllToCharacter(char)
    end)
end)

if player.Character then
    task.defer(function() applyAllToCharacter(player.Character) end)
end

gui.Destroying:Connect(function()
    stopAura()
end)
