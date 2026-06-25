if game:GetService("CoreGui"):FindFirstChild("TsumCleanGui") then
    game:GetService("CoreGui").TsumCleanGui:Destroy()
end

local Gui = Instance.new("ScreenGui")
Gui.Name = "TsumCleanGui"
Gui.Parent = game:GetService("CoreGui")
Gui.ResetOnSpawn = false

local Frame = Instance.new("Frame")
Frame.Size = UDim2.new(0, 230, 0, 35)
Frame.Position = UDim2.new(0.1, 0, 0.3, 0)
Frame.BackgroundColor3 = Color3.fromRGB(12, 12, 18)
Frame.BackgroundTransparency = 0.25
Frame.BorderSizePixel = 0
Frame.Active = true
Frame.Draggable = true 
Frame.Parent = Gui

local Corner = Instance.new("UICorner", Frame)
Corner.CornerRadius = UDim.new(0, 12)

local Stroke = Instance.new("UIStroke", Frame)
Stroke.Color = Color3.fromRGB(70, 60, 105)
Stroke.Thickness = 1.5
Stroke.Transparency = 0.4

local Title = Instance.new("TextLabel", Frame)
Title.Size = UDim2.new(1, 0, 0, 35)
Title.BackgroundTransparency = 1
Title.Text = "   PHANTOM ESP // INFINITE DIST"
Title.TextColor3 = Color3.fromRGB(190, 180, 230)
Title.Font = Enum.Font.Code
Title.TextSize = 13
Title.TextXAlignment = Enum.TextXAlignment.Left

local ESP_Cache = {}
local Config = { Master = false, Legendary = false, Epic = false, Rare = false, Common = false, Outlines = false }

local function getRarity(obj)
    local content = string.lower(obj.Name)
    for _, child in pairs(obj:GetDescendants()) do
        if child:IsA("TextLabel") or child:IsA("StringValue") then 
            content = content .. " " .. string.lower(child.Value or child.Text) 
        end
    end
    if string.find(content, "legend") or string.find(content, "легенд") then return "Legendary", Color3.fromRGB(255, 200, 0), "[LEGENDARY]" end
    if string.find(content, "epic") or string.find(content, "эпик") then return "Epic", Color3.fromRGB(180, 70, 255), "[EPIC]" end
    if string.find(content, "rare") or string.find(content, "редк") then return "Rare", Color3.fromRGB(0, 160, 255), "[RARE]" end
    if string.find(content, "common") or string.find(content, "обыч") then return "Common", Color3.fromRGB(220, 220, 220), "[COMMON]" end
    return nil
end

local function getCleanName(obj)
    local rawName = obj.Name
    if rawName == "Part" or rawName == "Model" or rawName == "MeshPart" then
        local parent = obj.Parent
        if parent and parent.Name ~= "Workspace" then rawName = parent.Name end
    end
    for _, child in pairs(obj:GetDescendants()) do
        if child:IsA("TextLabel") and child.Text ~= "" and not string.find(string.lower(child.Text), "buy") then
            return child.Text
        end
    end
    return rawName
end

local function applyESP(obj)
    if ESP_Cache[obj] then return end
    local rarity, color, prefix = getRarity(obj)
    if not rarity then return end
    
    local target = obj:IsA("BasePart") and obj or obj:FindFirstChildWhichIsA("BasePart")
    if not target then return end

    local displayName = getCleanName(obj)

    local bGui = Instance.new("BillboardGui")
    bGui.AlwaysOnTop = true
    bGui.Size = UDim2.new(0, 250, 0, 60)
    bGui.StudsOffset = Vector3.new(0, 4, 0)
    bGui.MaxDistance = math.huge -- Отключает ограничение по дистанции
    bGui.Adornee = target
    bGui.Enabled = (Config.Master and Config[rarity])
    
    local txt = Instance.new("TextLabel", bGui)
    txt.Size = UDim2.new(1, 0, 1, 0)
    txt.BackgroundTransparency = 1
    txt.Text = prefix .. "\n" .. displayName
    txt.TextColor3 = color
    txt.TextStrokeTransparency = 0.3
    txt.TextStrokeColor3 = Color3.fromRGB(0, 0, 0)
    txt.Font = Enum.Font.Code
    txt.TextSize = 14
    txt.TextScaled = false -- Фиксирует размер, чтобы текст не уменьшался в пиксель издалека
    
    bGui.Parent = target

    local hl = Instance.new("Highlight")
    hl.FillColor = color
    hl.FillTransparency = 0.7
    hl.OutlineColor = color
    hl.OutlineTransparency = 0.1
    hl.Adornee = obj
    hl.Enabled = (Config.Master and Config[rarity] and Config.Outlines)
    hl.Parent = target
    
    ESP_Cache[obj] = {Gui = bGui, Highlight = hl, Rarity = rarity}
end

local function refreshAll()
    for _, obj in pairs(workspace:GetDescendants()) do
        if obj:IsA("Model") or obj:IsA("Folder") or obj:IsA("BasePart") then 
            applyESP(obj) 
        end
    end
end

local ButtonContainer = Instance.new("Frame", Frame)
ButtonContainer.Size = UDim2.new(1, 0, 0, 250)
ButtonContainer.Position = UDim2.new(0, 0, 0, 35)
ButtonContainer.BackgroundTransparency = 1
ButtonContainer.Visible = false

local buttonY = 8
local function createToggle(name, configKey, activeGlowColor)
    local btn = Instance.new("TextButton", ButtonContainer)
    btn.Size = UDim2.new(0, 210, 0, 28)
    btn.Position = UDim2.new(0, 10, 0, buttonY)
    btn.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
    btn.BackgroundTransparency = 0.4
    btn.Text = name .. " [OFF]"
    btn.TextColor3 = Color3.fromRGB(140, 140, 160)
    btn.Font = Enum.Font.Code
    btn.TextSize = 12
    
    local corner = Instance.new("UICorner", btn)
    corner.CornerRadius = UDim.new(0, 6)
    local bStroke = Instance.new("UIStroke", btn)
    bStroke.Color = Color3.fromRGB(45, 45, 60)

    btn.MouseButton1Click:Connect(function()
        Config[configKey] = not Config[configKey]
        if Config[configKey] then
            btn.BackgroundColor3 = activeGlowColor
            btn.BackgroundTransparency = 0.6
            btn.Text = name .. " [ON]"
            btn.TextColor3 = Color3.fromRGB(255, 255, 255)
            bStroke.Color = activeGlowColor
        else
            btn.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
            btn.BackgroundTransparency = 0.4
            btn.Text = name .. " [OFF]"
            btn.TextColor3 = Color3.fromRGB(140, 140, 160)
            bStroke.Color = Color3.fromRGB(45, 45, 60)
        end
        for _, d in pairs(ESP_Cache) do
            local isVisible = (Config.Master and Config[d.Rarity])
            if d.Gui then d.Gui.Enabled = isVisible end
            if d.Highlight then d.Highlight.Enabled = (isVisible and Config.Outlines) end
        end
    end)
    buttonY = buttonY + 32
end

createToggle("MASTER MATRIX", "Master", Color3.fromRGB(0, 220, 140))
createToggle("LEGENDARY ITEMS", "Legendary", Color3.fromRGB(255, 180, 0))
createToggle("EPIC ITEMS", "Epic", Color3.fromRGB(160, 50, 255))
createToggle("RARE ITEMS", "Rare", Color3.fromRGB(0, 160, 255))
createToggle("COMMON ITEMS", "Common", Color3.fromRGB(180, 190, 200))
createToggle("SHOW OUTLINES", "Outlines", Color3.fromRGB(255, 70, 120))

local RefBtn = Instance.new("TextButton", ButtonContainer)
RefBtn.Size = UDim2.new(0, 210, 0, 28)
RefBtn.Position = UDim2.new(0, 10, 0, buttonY)
RefBtn.BackgroundColor3 = Color3.fromRGB(35, 30, 50)
RefBtn.Text = "REFRESH SCAN"
RefBtn.TextColor3 = Color3.fromRGB(200, 190, 240)
RefBtn.Font = Enum.Font.Code
RefBtn.TextSize = 12
local RefCorner = Instance.new("UICorner", RefBtn)
RefCorner.CornerRadius = UDim.new(0, 6)
RefBtn.MouseButton1Click:Connect(refreshAll)

local MinBtn = Instance.new("TextButton", Frame)
MinBtn.Size = UDim2.new(0, 30, 0, 30)
MinBtn.Position = UDim2.new(1, -35, 0, 2)
MinBtn.BackgroundTransparency = 1
MinBtn.Text = "v"
MinBtn.TextColor3 = Color3.fromRGB(140, 140, 160)
MinBtn.Font = Enum.Font.Code
MinBtn.TextSize = 16

local collapsed = true
MinBtn.MouseButton1Click:Connect(function()
    collapsed = not collapsed
    if collapsed then
        ButtonContainer.Visible = false 
        Frame:TweenSize(UDim2.new(0, 230, 0, 35), "Out", "Quad", 0.2, true)
        MinBtn.Text = "v"
    else
        Frame:TweenSize(UDim2.new(0, 230, 0, 270), "Out", "Quad", 0.2, true)
        task.wait(0.2)
        ButtonContainer.Visible = true 
        MinBtn.Text = "^"
    end
end)

workspace.DescendantAdded:Connect(function(obj)
    if obj:IsA("Model") or obj:IsA("Folder") or obj:IsA("BasePart") then
        task.wait(0.3)
        applyESP(obj)
    end
end)

task.spawn(refreshAll)
