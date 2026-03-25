print("VoidWar Mobile Loaded")

local plr = game.Players.LocalPlayer
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

repeat task.wait() until plr and plr.Character

local settings = {
    bring = false,
    autotag = true,
    bringRange = 50,
    autoFlowers = false,
    autoGold = false,
    autoFill = false,
}

local gui = Instance.new("ScreenGui")
gui.Name = "VoidWarMobile"
gui.Parent = plr:WaitForChild("PlayerGui")
gui.ResetOnSpawn = false

local main = Instance.new("Frame")
main.Size = UDim2.new(0, 350, 0, 400)
main.Position = UDim2.new(0.5, -175, 0.5, -200)
main.BackgroundColor3 = Color3.fromRGB(20, 20, 25)
main.BackgroundTransparency = 0.1
main.BorderSizePixel = 0
main.Parent = gui

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 40)
title.BackgroundColor3 = Color3.fromRGB(35, 35, 45)
title.Text = "VOIDWAR MOBILE"
title.TextColor3 = Color3.fromRGB(255, 80, 120)
title.TextSize = 18
title.Font = Enum.Font.GothamBold
title.Parent = main

local function createBigBtn(text, y, callback)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0.9, 0, 0, 55)
    btn.Position = UDim2.new(0.05, 0, 0, y)
    btn.BackgroundColor3 = Color3.fromRGB(45, 45, 60)
    btn.Text = text
    btn.TextColor3 = Color3.new(1,1,1)
    btn.TextSize = 18
    btn.Parent = main
    btn.MouseButton1Click:Connect(callback)
    return btn
end

createBigBtn("BRING: OFF", 50, function()
    settings.bring = not settings.bring
    refreshButtons()
end)

createBigBtn("AUTO TAG: ON", 115, function()
    settings.autotag = not settings.autotag
    refreshButtons()
end)

createBigBtn("FLOWERS: OFF", 180, function()
    settings.autoFlowers = not settings.autoFlowers
    refreshButtons()
end)

createBigBtn("GOLD: OFF", 245, function()
    settings.autoGold = not settings.autoGold
    refreshButtons()
end)

createBigBtn("FILL CAMPFIRE: OFF", 310, function()
    settings.autoFill = not settings.autoFill
    refreshButtons()
end)

local rangeBtn = createBigBtn("RANGE: 50", 375, function()
    local vals = {25, 50, 75, 100, 150, 200}
    local idx = 1
    for i, v in ipairs(vals) do if v == settings.bringRange then idx = i; break end end
    idx = idx % #vals + 1
    settings.bringRange = vals[idx]
    refreshButtons()
end)

local function refreshButtons()
    local btns = main:GetChildren()
    for _, btn in ipairs(btns) do
        if btn:IsA("TextButton") then
            if btn.Text:find("BRING") then
                btn.Text = settings.bring and "BRING: ON" or "BRING: OFF"
                btn.BackgroundColor3 = settings.bring and Color3.fromRGB(80, 50, 70) or Color3.fromRGB(45, 45, 60)
            elseif btn.Text:find("AUTO TAG") then
                btn.Text = settings.autotag and "AUTO TAG: ON" or "AUTO TAG: OFF"
            elseif btn.Text:find("FLOWERS") then
                btn.Text = settings.autoFlowers and "FLOWERS: ON" or "FLOWERS: OFF"
            elseif btn.Text:find("GOLD") then
                btn.Text = settings.autoGold and "GOLD: ON" or "GOLD: OFF"
            elseif btn.Text:find("FILL CAMPFIRE") then
                btn.Text = settings.autoFill and "FILL CAMPFIRE: ON" or "FILL CAMPFIRE: OFF"
            elseif btn.Text:find("RANGE") then
                btn.Text = "RANGE: " .. settings.bringRange
            end
        end
    end
end

local dragging = false
local dragStart = nil
local startPos = nil

title.InputBegan:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = true
        dragStart = input.Position
        startPos = main.Position
    end
end)

UserInputService.InputChanged:Connect(function(input)
    if dragging and input.UserInputType == Enum.UserInputType.Touch then
        local delta = input.Position - dragStart
        main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
    end
end)

UserInputService.InputEnded:Connect(function(input)
    if input.UserInputType == Enum.UserInputType.Touch then
        dragging = false
    end
end)

local function isResource(obj)
    local name = string.lower(obj.Name)
    local kw = {"flower","gold","coin","gem","crystal","ore","metal","wood","stone","herb","potion","food","meat","berry","mushroom","log","gear","coal","fuel"}
    for _, k in pairs(kw) do if name:find(k) then return true end end
    return false
end

local function autoTag()
    if not settings.autotag then return end
    for _, v in pairs(workspace:GetDescendants()) do
        if (v:IsA("BasePart") or v:IsA("MeshPart")) and isResource(v) and not v:FindFirstChild("ResourceTag") then
            Instance.new("BoolValue", v).Name = "ResourceTag"
        end
    end
end

local function bringItems()
    if not settings.bring then return end
    local char = plr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    local pos = hrp.Position
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") and v:FindFirstChild("ResourceTag") then
            local dist = (v.Position - pos).Magnitude
            if dist <= settings.bringRange and dist > 2 then
                local dir = (pos - v.Position).Unit
                v.Velocity = dir * math.min(50, 200 / dist)
                v.CanCollide = false
                task.wait(0.1)
                v.CanCollide = true
            end
        end
    end
end

local function autoCollect()
    local char = plr.Character
    if not char then return end
    local hrp = char:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    for _, v in pairs(workspace:GetDescendants()) do
        if v:IsA("BasePart") then
            local name = string.lower(v.Name)
            if settings.autoFlowers and name:find("flower") then
                if (v.Position - hrp.Position).Magnitude <= 10 then
                    firetouchinterest(hrp, v, 0); firetouchinterest(hrp, v, 1)
                end
            elseif settings.autoGold and (name:find("gold") or name:find("coin")) then
                if (v.Position - hrp.Position).Magnitude <= 10 then
                    firetouchinterest(hrp, v, 0); firetouchinterest(hrp, v, 1)
                end
            end
        end
    end
end

local lastTag = 0
local lastAction = 0

RunService.RenderStepped:Connect(function()
    local now = tick()
    if settings.autotag and now - lastTag >= 3 then
        autoTag()
        lastTag = now
    end
    if now - lastAction >= 0.25 then
        if settings.bring then bringItems() end
        if settings.autoFlowers or settings.autoGold then autoCollect() end
        lastAction = now
    end
end)

UserInputService.InputBegan:Connect(function(i, gp)
    if gp then return end
    if i.KeyCode == Enum.KeyCode.B then settings.bring = not settings.bring; refreshButtons()
    elseif i.KeyCode == Enum.KeyCode.T then settings.autotag = not settings.autotag; refreshButtons()
    elseif i.KeyCode == Enum.KeyCode.C then settings.autoFlowers = not settings.autoFlowers; refreshButtons()
    elseif i.KeyCode == Enum.KeyCode.G then settings.autoGold = not settings.autoGold; refreshButtons()
    elseif i.KeyCode == Enum.KeyCode.F then settings.autoFill = not settings.autoFill; refreshButtons()
    end
end)

refreshButtons()
print("VoidWar Mobile Ready")
