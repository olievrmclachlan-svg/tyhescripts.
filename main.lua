------------------------------------------------
-- SERVICES
------------------------------------------------
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera
local LocalPlayer = Players.LocalPlayer
local Mouse = LocalPlayer:GetMouse()

------------------------------------------------
-- SETTINGS & STATE
------------------------------------------------
_G.ESP = false; _G.Aimlock = false; _G.Tracers = false; 
_G.Names = false; _G.Boxes = false; _G.Fly = false; 
_G.Noclip = false; _G.SilentAim = false; _G.TriggerBot = false
_G.ShowFOV = false

local FLY_SPEED = 150 
local ASSIST_STRENGTH = 0.2
local ASSIST_FOV = 150
local BOX_SIZE_MULTIPLIER = 1.0

local HoldingRightClick = false
local highlights, tracers, nameTags, boxes = {}, {}, {}, {}
local flyBV, flyBG

-- FOV Circle
local FOVCircle = Drawing.new("Circle")
FOVCircle.Thickness = 1.5
FOVCircle.Color = Color3.fromRGB(80, 200, 255)
FOVCircle.Filled = false
FOVCircle.Visible = false

------------------------------------------------
-- HELPERS
------------------------------------------------
local function getClosestPlayer()
    local target = nil
    local dist = ASSIST_FOV
    local mousePos = UserInputService:GetMouseLocation()

    for _, v in pairs(Players:GetPlayers()) do
        if v ~= LocalPlayer and v.Character and v.Character:FindFirstChild("HumanoidRootPart") then
            local pos, onScreen = Camera:WorldToViewportPoint(v.Character.HumanoidRootPart.Position)
            if onScreen then
                local magnitude = (Vector2.new(pos.X, pos.Y) - mousePos).Magnitude
                if magnitude < dist then
                    target = v
                    dist = magnitude
                end
            end
        end
    end
    return target
end

local function toggleFly()
    if flyBV then flyBV:Destroy() flyBV = nil end
    if flyBG then flyBG:Destroy() flyBG = nil end
    if _G.Fly then
        local char = LocalPlayer.Character
        local hrp = char and char:FindFirstChild("HumanoidRootPart")
        if hrp then
            flyBV = Instance.new("BodyVelocity", hrp)
            flyBV.MaxForce = Vector3.new(1e7, 1e7, 1e7)
            flyBG = Instance.new("BodyGyro", hrp)
            flyBG.MaxTorque = Vector3.new(1e7, 1e7, 1e7)
        end
    end
end

------------------------------------------------
-- UI CONSTRUCTION
------------------------------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "TyheScript_Final"
ScreenGui.ResetOnSpawn = false
ScreenGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 580, 0, 450)
MainFrame.Position = UDim2.new(0.5, -290, 0.5, -225)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.BorderSizePixel = 0; MainFrame.Parent = ScreenGui
Instance.new("UICorner", MainFrame)

local ReopenPanel = Instance.new("TextButton")
ReopenPanel.Size = UDim2.new(0, 60, 0, 140); ReopenPanel.Position = UDim2.new(0, 0, 0.5, -70)
ReopenPanel.BackgroundColor3 = Color3.fromRGB(20, 20, 20); ReopenPanel.Text = "O\nP\nE\nN"
ReopenPanel.TextColor3 = Color3.fromRGB(80, 200, 255); ReopenPanel.Font = Enum.Font.GothamBold
ReopenPanel.TextSize = 22; ReopenPanel.Visible = false; ReopenPanel.Parent = ScreenGui
Instance.new("UICorner", ReopenPanel)

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 40, 0, 40); CloseBtn.Position = UDim2.new(1, -45, 0, 5)
CloseBtn.BackgroundTransparency = 1; CloseBtn.Text = "×"; CloseBtn.TextColor3 = Color3.fromRGB(150, 150, 150)
CloseBtn.Font = Enum.Font.Gotham; CloseBtn.TextSize = 45; CloseBtn.Parent = MainFrame
CloseBtn.MouseButton1Click:Connect(function() MainFrame.Visible = false ReopenPanel.Visible = true end)
ReopenPanel.MouseButton1Click:Connect(function() MainFrame.Visible = true ReopenPanel.Visible = false end)

local Sidebar = Instance.new("Frame")
Sidebar.Size = UDim2.new(0, 170, 1, 0); Sidebar.BackgroundColor3 = Color3.fromRGB(20, 20, 20); Sidebar.Parent = MainFrame
Instance.new("UICorner", Sidebar)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Text = "tyhescripts"; TitleLabel.Size = UDim2.new(1, 0, 0, 70); TitleLabel.Position = UDim2.new(0, 15, 0, 0)
TitleLabel.TextColor3 = Color3.fromRGB(80, 200, 255); TitleLabel.Font = Enum.Font.GothamBold; TitleLabel.TextSize = 26
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left; TitleLabel.BackgroundTransparency = 1; TitleLabel.Parent = Sidebar

local ButtonList = Instance.new("ScrollingFrame")
ButtonList.Size = UDim2.new(1, -20, 1, -90); ButtonList.Position = UDim2.new(0, 10, 0, 80)
ButtonList.BackgroundTransparency = 1; ButtonList.ScrollBarThickness = 0; ButtonList.Parent = Sidebar
local SidebarList = Instance.new("UIListLayout", ButtonList); SidebarList.Padding = UDim.new(0, 8)

local ContentFrame = Instance.new("ScrollingFrame")
ContentFrame.Size = UDim2.new(0, 380, 1, -30); ContentFrame.Position = UDim2.new(0, 185, 0, 20)
ContentFrame.BackgroundTransparency = 1; ContentFrame.ScrollBarThickness = 0; ContentFrame.Parent = MainFrame
local ContentList = Instance.new("UIListLayout", ContentFrame); ContentList.Padding = UDim.new(0, 15)

------------------------------------------------
-- COMPONENTS
------------------------------------------------
local function makeSlider(labelTxt, min, max, default, callback)
    local container = Instance.new("Frame")
    container.Size = UDim2.new(1, 0, 0, 60); container.BackgroundTransparency = 1; container.Parent = ContentFrame
    
    local lab = Instance.new("TextLabel")
    lab.Size = UDim2.new(1, 0, 0, 25); lab.Text = labelTxt .. ": " .. default; lab.TextColor3 = Color3.fromRGB(200,200,200); lab.Font = Enum.Font.GothamBold; lab.TextSize = 20; lab.TextXAlignment = Enum.TextXAlignment.Left; lab.BackgroundTransparency = 1; lab.Parent = container
    
    local back = Instance.new("Frame")
    back.Size = UDim2.new(0, 280, 0, 8); back.Position = UDim2.new(0, 0, 0, 35); back.BackgroundColor3 = Color3.fromRGB(40,40,40); back.Parent = container
    
    local fill = Instance.new("Frame")
    fill.Size = UDim2.new((default-min)/(max-min), 0, 1, 0); fill.BackgroundColor3 = Color3.fromRGB(80,200,255); fill.Parent = back
    
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 20, 0, 20); btn.Position = UDim2.new((default-min)/(max-min), -10, 0.5, -10); btn.Text = ""; btn.Parent = back
    Instance.new("UICorner", btn).CornerRadius = UDim.new(1,0)
    
    local sliding = false
    btn.MouseButton1Down:Connect(function() sliding = true end)
    UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then sliding = false end end)
    UserInputService.InputChanged:Connect(function(input)
        if sliding and input.UserInputType == Enum.UserInputType.MouseMovement then
            local p = math.clamp((UserInputService:GetMouseLocation().X - back.AbsolutePosition.X) / back.AbsoluteSize.X, 0, 1)
            fill.Size = UDim2.new(p, 0, 1, 0); btn.Position = UDim2.new(p, -10, 0.5, -10)
            local val = math.floor(min + (p * (max - min)))
            lab.Text = labelTxt .. ": " .. val; callback(val)
        end
    end)
end

makeSlider("Fly Speed", 10, 500, FLY_SPEED, function(v) FLY_SPEED = v end)
makeSlider("FOV Size", 10, 800, ASSIST_FOV, function(v) ASSIST_FOV = v end)

local function createToggle(text, varName)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(0, 250, 0, 45); btn.BackgroundColor3 = Color3.fromRGB(25, 25, 25); btn.Text = text .. ": OFF"
    btn.TextColor3 = Color3.fromRGB(200, 200, 200); btn.Font = Enum.Font.GothamBold; btn.TextSize = 18; btn.Parent = ContentFrame
    Instance.new("UICorner", btn)
    btn.MouseButton1Click:Connect(function()
        _G[varName] = not _G[varName]
        btn.Text = text .. ": " .. (_G[varName] and "ON" or "OFF")
        btn.TextColor3 = _G[varName] and Color3.fromRGB(80, 200, 255) or Color3.fromRGB(200, 200, 200)
    end)
end

createToggle("Silent Aim", "SilentAim")
createToggle("Trigger Bot", "TriggerBot")
createToggle("Show FOV Circle", "ShowFOV")

local function createMenuButton(name, varName)
    local btn = Instance.new("TextButton")
    btn.Size = UDim2.new(1, 0, 0, 40); btn.BackgroundColor3 = Color3.fromRGB(25, 25, 25); btn.Text = "  " .. name
    btn.TextColor3 = Color3.fromRGB(200, 200, 200); btn.Font = Enum.Font.GothamBold; btn.TextSize = 18; btn.TextXAlignment = Enum.TextXAlignment.Left; btn.Parent = ButtonList
    local ind = Instance.new("Frame")
    ind.Size = UDim2.new(0, 4, 0.7, 0); ind.Position = UDim2.new(1, -4, 0.15, 0); ind.BackgroundColor3 = Color3.fromRGB(80,200,255); ind.Visible = false; ind.Parent = btn
    btn.MouseButton1Click:Connect(function()
        _G[varName] = not _G[varName]
        ind.Visible = _G[varName]
        btn.TextColor3 = _G[varName] and Color3.fromRGB(80, 200, 255) or Color3.fromRGB(200, 200, 200)
        if name == "Fly" then toggleFly() end
    end)
end

createMenuButton("ESP", "ESP"); createMenuButton("Aimlock", "Aimlock"); createMenuButton("Tracers", "Tracers")
createMenuButton("Names", "Names"); createMenuButton("Boxes", "Boxes"); createMenuButton("Fly", "Fly"); createMenuButton("Noclip", "Noclip")

------------------------------------------------
-- MAIN LOOP (WITH FIXED TRACERS/NAMES)
------------------------------------------------
RunService.RenderStepped:Connect(function()
    local char = LocalPlayer.Character
    if not char or not char:FindFirstChild("HumanoidRootPart") then return end

    FOVCircle.Visible = _G.ShowFOV
    FOVCircle.Radius = ASSIST_FOV
    FOVCircle.Position = UserInputService:GetMouseLocation()

    -- Aimlock logic
    if _G.Aimlock and HoldingRightClick then
        local t = getClosestPlayer()
        if t and t.Character and t.Character:FindFirstChild("Head") then
            Camera.CFrame = Camera.CFrame:Lerp(CFrame.new(Camera.CFrame.Position, t.Character.Head.Position), ASSIST_STRENGTH)
        end
    end

    -- Noclip logic
    if _G.Noclip then
        for _, v in pairs(char:GetDescendants()) do if v:IsA("BasePart") then v.CanCollide = false end end
    end

    -- Fly logic
    if _G.Fly and flyBV then
        local move = Vector3.new(0,0,0)
        if UserInputService:IsKeyDown(Enum.KeyCode.W) then move += Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.S) then move -= Camera.CFrame.LookVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.A) then move -= Camera.CFrame.RightVector end
        if UserInputService:IsKeyDown(Enum.KeyCode.D) then move += Camera.CFrame.RightVector end
        flyBV.Velocity = move * FLY_SPEED; flyBG.CFrame = Camera.CFrame
    end

    -- Visuals (ESP, Tracers, Boxes, Names)
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer and p.Character then
            local pc = p.Character
            local hrp = pc:FindFirstChild("HumanoidRootPart")
            local head = pc:FindFirstChild("Head")
            
            if hrp and head then
                local pos, vis = Camera:WorldToViewportPoint(hrp.Position)
                
                -- TRACERS FIX
                if _G.Tracers and vis then
                    if not tracers[p] then
                        tracers[p] = Drawing.new("Line")
                        tracers[p].Thickness = 1.5
                        tracers[p].Color = Color3.fromRGB(80, 200, 255)
                    end
                    tracers[p].From = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y)
                    tracers[p].To = Vector2.new(pos.X, pos.Y)
                    tracers[p].Visible = true
                else
                    if tracers[p] then tracers[p].Visible = false end
                end

                -- NAMES FIX
                if _G.Names and vis then
                    if not nameTags[p] then
                        nameTags[p] = Drawing.new("Text")
                        nameTags[p].Size = 18
                        nameTags[p].Center = true
                        nameTags[p].Outline = true
                        nameTags[p].Color = Color3.fromRGB(255, 255, 255)
                    end
                    nameTags[p].Position = Vector2.new(pos.X, pos.Y - 40)
                    nameTags[p].Text = p.DisplayName or p.Name
                    nameTags[p].Visible = true
                else
                    if nameTags[p] then nameTags[p].Visible = false end
                end

                -- BOXES FIX
                if _G.Boxes and vis then
                    if not boxes[p] then
                        boxes[p] = Drawing.new("Square")
                        boxes[p].Thickness = 1.5
                        boxes[p].Color = Color3.fromRGB(80, 200, 255)
                    end
                    local dist = (Camera.CFrame.Position - hrp.Position).Magnitude
                    local w = (1/dist) * 2000 * BOX_SIZE_MULTIPLIER
                    boxes[p].Size = Vector2.new(w, w*1.5)
                    boxes[p].Position = Vector2.new(pos.X-w/2, pos.Y-(w*1.5)/2)
                    boxes[p].Visible = true
                else
                    if boxes[p] then boxes[p].Visible = false end
                end

                -- ESP Highlight
                if _G.ESP then
                    if not highlights[pc] then
                        highlights[pc] = Instance.new("Highlight", pc)
                        highlights[pc].OutlineColor = Color3.fromRGB(80, 200, 255)
                    end
                else
                    if highlights[pc] then highlights[pc]:Destroy(); highlights[pc] = nil end
                end
            end
        end
    end
end)

-- Cleanup when players leave
Players.PlayerRemoving:Connect(function(p)
    if tracers[p] then tracers[p]:Remove(); tracers[p] = nil end
    if nameTags[p] then nameTags[p]:Remove(); nameTags[p] = nil end
    if boxes[p] then boxes[p]:Remove(); boxes[p] = nil end
end)

-- Dragging & Input Logic
local drag, dStart, sPos
MainFrame.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = true; dStart = i.Position; sPos = MainFrame.Position end end)
UserInputService.InputChanged:Connect(function(i) if drag and i.UserInputType == Enum.UserInputType.MouseMovement then
    local delta = i.Position - dStart; MainFrame.Position = UDim2.new(sPos.X.Scale, sPos.X.Offset + delta.X, sPos.Y.Scale, sPos.Y.Offset + delta.Y)
end end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 then drag = false end end)
UserInputService.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton2 then HoldingRightClick = true end end)
UserInputService.InputEnded:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton2 then HoldingRightClick = false end end)
