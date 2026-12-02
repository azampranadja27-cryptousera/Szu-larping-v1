-- SZU V11 | PREMIUM LOCAL VISUAL EDITION
-- For your own Roblox Studio experience: place this LocalScript in
-- StarterPlayer > StarterPlayerScripts. Cosmetic previews are client-side only.

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local old = playerGui:FindFirstChild("SZU_V11")
if old then old:Destroy() end

local gui = Instance.new("ScreenGui")
gui.Name = "SZU_V11"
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
stroke.Color = Color3.fromRGB(55, 145, 255)
stroke.Thickness = 1.8

local function makeLabel(parent, text, size, pos, color, textSize)
    local x = Instance.new("TextLabel")
    x.BackgroundTransparency = 1
    x.Size = size
    x.Position = pos
    x.Font = Enum.Font.GothamBold
    x.Text = text
    x.TextColor3 = color
    x.TextSize = textSize
    x.Parent = parent
    return x
end

local header = Instance.new("Frame")
header.Size = UDim2.new(1, 0, 0, 48)
header.BackgroundTransparency = 1
header.Parent = panel
makeLabel(header, "❄ SZU", UDim2.fromOffset(115, 36), UDim2.fromOffset(15, 5), Color3.fromRGB(240,248,255), 23)
local topBadge = Instance.new("Frame")
topBadge.Size = UDim2.fromOffset(21, 21)
topBadge.Position = UDim2.fromOffset(119, 12)
topBadge.BackgroundColor3 = Color3.fromRGB(32, 145, 255)
topBadge.BorderSizePixel = 0
topBadge.Parent = header
Instance.new("UICorner", topBadge).CornerRadius = UDim.new(1, 0)
makeLabel(topBadge, "✓", UDim2.fromScale(1,1), UDim2.fromOffset(0,-1), Color3.new(1,1,1), 14)
local mini = Instance.new("TextButton")
mini.Size = UDim2.fromOffset(32, 30)
mini.Position = UDim2.new(1,-43,0,8)
mini.BackgroundColor3 = Color3.fromRGB(39,59,88)
mini.Text = "—"
mini.TextColor3 = Color3.new(1,1,1)
mini.Font = Enum.Font.GothamBold
mini.TextSize = 18
mini.Parent = header
Instance.new("UICorner", mini).CornerRadius = UDim.new(0,9)
makeLabel(panel, "PREMIUM LOCAL VISUAL HUB • V11", UDim2.new(1,-20,0,20), UDim2.fromOffset(10,48), Color3.fromRGB(160,190,225), 10)
local status = makeLabel(panel, "Ready • private cosmetic preview", UDim2.new(1,-24,0,28), UDim2.fromOffset(12,72), Color3.fromRGB(130,225,175), 10)
status.TextWrapped = true

local active = {Headless=false, Korblox=false, Dominus=false, Valkyrie=false, Money=false, Lightning=false, Tag=true}
local savedParts, savedDecals = {}, {}
local auraConnection
local auraFolder
local auraItems = {}

local function character() return player.Character end
local function clearChild(parent, name)
    local obj = parent and parent:FindFirstChild(name)
    if obj then obj:Destroy() end
end
local function rememberPart(p)
    if p and p:IsA("BasePart") and savedParts[p] == nil then savedParts[p] = p.LocalTransparencyModifier end
end
local function hidePart(p, yes)
    if not (p and p:IsA("BasePart")) then return end
    rememberPart(p)
    p.LocalTransparencyModifier = yes and 1 or savedParts[p]
end
local function hideFace(head, yes)
    if not head then return end
    for _,d in ipairs(head:GetChildren()) do
        if d:IsA("Decal") or d:IsA("Texture") then
            if savedDecals[d] == nil then savedDecals[d] = d.Transparency end
            d.Transparency = yes and 1 or savedDecals[d]
        end
    end
end

local function makeNameTag(char, enabled)
    clearChild(char, "SZU_NameTag")
    if not enabled then return end
    local head = char and char:FindFirstChild("Head")
    if not head then return end
    local bb = Instance.new("BillboardGui")
    bb.Name = "SZU_NameTag"
    bb.Adornee = head
    bb.AlwaysOnTop = true
    bb.Size = UDim2.fromOffset(164, 42)
    bb.StudsOffset = Vector3.new(0, 2.65, 0)
    bb.MaxDistance = 120
    bb.Parent = char
    local row = Instance.new("Frame")
    row.Size = UDim2.fromScale(1,1)
    row.BackgroundTransparency = 1
    row.Parent = bb
    local txt = makeLabel(row, "SZU", UDim2.fromOffset(112,40), UDim2.fromOffset(0,0), Color3.fromRGB(65,170,255), 29)
    txt.TextXAlignment = Enum.TextXAlignment.Right
    txt.TextStrokeTransparency = 0.25
    local dot = Instance.new("Frame")
    dot.Size = UDim2.fromOffset(23,23)
    dot.Position = UDim2.fromOffset(119,8)
    dot.BackgroundColor3 = Color3.fromRGB(32,145,255)
    dot.BorderSizePixel = 0
    dot.Parent = row
    Instance.new("UICorner", dot).CornerRadius = UDim.new(1,0)
    makeLabel(dot, "✓", UDim2.fromScale(1,1), UDim2.fromOffset(0,-1), Color3.new(1,1,1), 16)
end

local function newPart(parent, name, size, color, material, cf, shape)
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
    local w = Instance.new("WeldConstraint")
    w.Part0 = parent.Parent:FindFirstChild("Head")
    w.Part1 = p
    w.Parent = p
    return p
end
local function attach(folder, head, name, size, color, material, offset, shape, rotation)
    local p = Instance.new("Part")
    p.Name, p.Size, p.Color, p.Material = name, size, color, material or Enum.Material.Metal
    p.CFrame = head.CFrame * offset * (rotation or CFrame.new())
    p.Anchored, p.CanCollide, p.CanTouch, p.CanQuery, p.Massless = false, false, false, false, true
    p.TopSurface, p.BottomSurface = Enum.SurfaceType.Smooth, Enum.SurfaceType.Smooth
    if shape then p.Shape = shape end
    p.Parent = folder
    local w = Instance.new("WeldConstraint")
    w.Part0, w.Part1, w.Parent = head, p, p
    return p
end

local function makeHeadwear(char, style, enabled)
    clearChild(char, "SZU_"..style)
    if not enabled then return end
    local head = char and char:FindFirstChild("Head")
    if not head then return end
    local folder = Instance.new("Folder")
    folder.Name = "SZU_"..style
    folder.Parent = char
    if style == "DominusPreview" then
        local dark = Color3.fromRGB(22,29,48)
        local metal = Color3.fromRGB(125,150,185)
        local cyan = Color3.fromRGB(65,190,255)
        attach(folder,head,"CrownShell",Vector3.new(1.45,0.34,1.12),dark,Enum.Material.Metal,CFrame.new(0,0.43,0))
        attach(folder,head,"FrontRim",Vector3.new(1.30,0.12,0.16),metal,Enum.Material.Metal,CFrame.new(0,0.24,-0.52))
        attach(folder,head,"VisorGlow",Vector3.new(1.05,0.07,0.08),cyan,Enum.Material.Neon,CFrame.new(0,0.13,-0.58))
        attach(folder,head,"CenterGem",Vector3.new(0.28,0.30,0.18),cyan,Enum.Material.Neon,CFrame.new(0,0.48,-0.58),Enum.PartType.Ball)
        for _,s in ipairs({-1,1}) do
            attach(folder,head,"SideGuard",Vector3.new(0.18,0.55,0.28),metal,Enum.Material.Metal,CFrame.new(s*0.66,0.03,-0.12),nil,CFrame.Angles(0,0,math.rad(s*18)))
            attach(folder,head,"DominusHorn",Vector3.new(0.20,0.88,0.20),dark,Enum.Material.Metal,CFrame.new(s*0.70,0.55,0.05),Enum.PartType.Cylinder,CFrame.Angles(0,0,math.rad(s*-32)))
            attach(folder,head,"HornTip",Vector3.new(0.15,0.18,0.15),cyan,Enum.Material.Neon,CFrame.new(s*0.94,0.94,0),Enum.PartType.Ball)
        end
    elseif style == "ValkyriePreview" then
        local gold = Color3.fromRGB(218,174,70)
        local light = Color3.fromRGB(255,226,145)
        attach(folder,head,"GoldenCirclet",Vector3.new(1.48,0.15,1.10),gold,Enum.Material.Metal,CFrame.new(0,0.43,0))
        attach(folder,head,"ForeheadPlate",Vector3.new(0.42,0.34,0.15),light,Enum.Material.Metal,CFrame.new(0,0.48,-0.54))
        attach(folder,head,"Gem",Vector3.new(0.19,0.22,0.12),Color3.fromRGB(70,170,255),Enum.Material.Neon,CFrame.new(0,0.53,-0.64),Enum.PartType.Ball)
        for _,s in ipairs({-1,1}) do
            attach(folder,head,"WingBase",Vector3.new(0.24,0.58,0.22),gold,Enum.Material.Metal,CFrame.new(s*0.67,0.60,0.02),nil,CFrame.Angles(0,0,math.rad(s*-28)))
            attach(folder,head,"WingFeatherA",Vector3.new(0.17,0.58,0.17),light,Enum.Material.Metal,CFrame.new(s*0.87,0.86,0.02),nil,CFrame.Angles(0,0,math.rad(s*-42)))
            attach(folder,head,"WingFeatherB",Vector3.new(0.14,0.42,0.14),gold,Enum.Material.Metal,CFrame.new(s*1.02,1.12,0.02),nil,CFrame.Angles(0,0,math.rad(s*-52)))
            attach(folder,head,"WingTip",Vector3.new(0.16,0.18,0.16),light,Enum.Material.Metal,CFrame.new(s*1.10,1.32,0.02),Enum.PartType.Ball)
        end
    end
end

local function stopAura()
    if auraConnection then auraConnection:Disconnect(); auraConnection=nil end
    for _,item in ipairs(auraItems) do
        if item.light and item.light.Parent then item.light:Destroy() end
    end
    clearChild(character(), "SZU_Aura")
    auraFolder=nil
    table.clear(auraItems)
end
local function makeAura(kind, enabled)
    active.Money = (kind == "Money") and enabled
    active.Lightning = (kind == "Lightning") and enabled
    stopAura()
    if not enabled then status.Text = kind.." aura OFF."; return end
    local char = character()
    local root = char and char:FindFirstChild("HumanoidRootPart")
    if not root then status.Text = "Character belum siap."; return end
    auraFolder = Instance.new("Folder")
    auraFolder.Name = "SZU_Aura"
    auraFolder.Parent = char
    if kind == "Money" then
        -- A body-centred glow: no orbiting dollar signs.
        local glow = Instance.new("Highlight")
        glow.Name = "MoneyGlow"
        glow.Adornee = char
        glow.FillColor = Color3.fromRGB(65,255,125)
        glow.OutlineColor = Color3.fromRGB(160,255,190)
        glow.FillTransparency = 0.58
        glow.OutlineTransparency = 0.18
        glow.DepthMode = Enum.HighlightDepthMode.AlwaysOnTop
        glow.Parent = auraFolder
        local light = Instance.new("PointLight")
        light.Name = "MoneyLight"
        light.Color = Color3.fromRGB(80,255,135)
        light.Brightness = 1.4
        light.Range = 10
        light.Parent = root
        light:SetAttribute("SZUOwned", true)
        table.insert(auraItems, {light=light, glow=glow})
    else
        for i=1,6 do
            local bolt = Instance.new("Part")
            bolt.Name = "LightningArc"
            bolt.Size = Vector3.new(0.08,1.15,0.08)
            bolt.Material = Enum.Material.Neon
            bolt.Color = Color3.fromRGB(80,195,255)
            bolt.Anchored = true
            bolt.CanCollide,bolt.CanTouch,bolt.CanQuery = false,false,false
            bolt.Parent = auraFolder
            table.insert(auraItems,{bolt=bolt,index=i})
        end
    end
    local start = os.clock()
    auraConnection = RunService.RenderStepped:Connect(function()
        if not root.Parent or not auraFolder or not auraFolder.Parent then stopAura(); return end
        local t = os.clock()-start
        for _,item in ipairs(auraItems) do
            if item.light then
                item.light.Brightness = 1.0 + (math.sin(t*3)+1)*0.45
                item.glow.FillTransparency = 0.48 + (math.sin(t*3)+1)*0.08
            elseif item.bolt then
                local angle = t*2.1 + item.index*math.pi/3
                local pos = root.Position + Vector3.new(math.cos(angle)*1.0,0.7+math.sin(t*4+item.index)*0.35,math.sin(angle)*0.8)
                item.bolt.CFrame = CFrame.new(pos)*CFrame.Angles(math.sin(t*5+item.index)*0.45,angle,math.cos(t*4+item.index)*0.3)
                item.bolt.Transparency = 0.12 + math.abs(math.sin(t*8+item.index))*0.38
            end
        end
    end)
    status.Text = kind.." aura ON • local preview."
end

local function restoreAll()
    stopAura()
    local char = character()
    for obj,value in pairs(savedParts) do if obj and obj.Parent then obj.LocalTransparencyModifier=value end end
    for obj,value in pairs(savedDecals) do if obj and obj.Parent then obj.Transparency=value end end
    table.clear(savedParts); table.clear(savedDecals)
    for _,name in ipairs({"SZU_DominusPreview","SZU_ValkyriePreview","SZU_NameTag"}) do clearChild(char,name) end
    for key in pairs(active) do active[key]=false end
end
local function toggleBody(style)
    local char=character(); if not char then return end
    if style=="Headless" then
        active.Headless=not active.Headless
        local head=char:FindFirstChild("Head")
        hidePart(head,active.Headless); hideFace(head,active.Headless)
    else
        active.Korblox=not active.Korblox
        local leg=char:FindFirstChild("LeftLowerLeg") or char:FindFirstChild("Left Leg")
        hidePart(leg,active.Korblox)
        hidePart(char:FindFirstChild("LeftFoot"),active.Korblox)
    end
    status.Text=style..(active[style] and " preview ON." or " preview OFF.")
end
local function toggleWear(style)
    local char=character(); if not char then return end
    active[style]=not active[style]
    makeHeadwear(char,style.."Preview",active[style])
    status.Text=style..(active[style] and " preview ON." or " preview OFF.")
end
local function toggleTag()
    local char=character(); if not char then return end
    active.Tag=not active.Tag; makeNameTag(char,active.Tag)
    status.Text=active.Tag and "SZU verified tag ON." or "SZU tag OFF."
end
local function button(text,y,fn)
    local b=Instance.new("TextButton")
    b.Size=UDim2.new(1,-28,0,33); b.Position=UDim2.fromOffset(14,y)
    b.BackgroundColor3=Color3.fromRGB(36,53,78); b.TextColor3=Color3.fromRGB(245,248,255)
    b.Text=text; b.TextSize=11; b.Font=Enum.Font.GothamBold; b.AutoButtonColor=true; b.Parent=panel
    Instance.new("UICorner",b).CornerRadius=UDim.new(0,9)
    b.Activated:Connect(fn)
end
button("HEADLESS STYLE  •  TOGGLE",105,function() toggleBody("Headless") end)
button("KORBLOX STYLE  •  TOGGLE",143,function() toggleBody("Korblox") end)
button("DOMINUS PREMIUM PREVIEW",181,function() toggleWear("Dominus") end)
button("VALKYRIE PREMIUM PREVIEW",219,function() toggleWear("Valkyrie") end)
button("💸 MONEY BODY GLOW  •  TOGGLE",257,function() makeAura("Money",not active.Money) end)
button("⚡ LIGHTNING AURA  •  TOGGLE",295,function() makeAura("Lightning",not active.Lightning) end)
button("SZU VERIFIED NAME TAG  •  TOGGLE",333,toggleTag)
button("RESET ALL VISUALS",371,function() restoreAll(); status.Text="All local visuals reset." end)
makeLabel(panel,"Developed by Aether & Azam",UDim2.new(1,-10,0,16),UDim2.fromOffset(5,408),Color3.fromRGB(145,168,198),9)

local minimized=false
mini.Activated:Connect(function()
    minimized=not minimized
    for _,obj in ipairs(panel:GetChildren()) do
        if obj~=header and obj:IsA("GuiObject") then obj.Visible=not minimized end
    end
    panel.Size=minimized and UDim2.fromOffset(310,48) or UDim2.fromOffset(310,430)
    mini.Text=minimized and "+" or "—"
end)
local dragging,dragStart,startPos=false,nil,nil
header.InputBegan:Connect(function(input)
    if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
        dragging=true; dragStart=input.Position; startPos=panel.Position
        input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then dragging=false end end)
    end
end)
UserInputService.InputChanged:Connect(function(input)
    if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then
        local delta=input.Position-dragStart
        panel.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+delta.X,startPos.Y.Scale,startPos.Y.Offset+delta.Y)
    end
end)

local function onCharacterAdded(char)
    restoreAll()
    task.defer(function()
        if char==player.Character then active.Tag=true; makeNameTag(char,true) end
    end)
end
player.CharacterAdded:Connect(onCharacterAdded)
if player.Character then makeNameTag(player.Character,true) end
active.Tag=true
gui.Destroying:Connect(restoreAll)
