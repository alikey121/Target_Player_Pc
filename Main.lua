-- ==============================================================================
-- JsLike Hub - Da Hood Edition (V. Beta Fixes Aplicados 3.5)
-- Correcciones: Cámara anclada, ESP nativo, distancias a 5.
-- Ajustes de tiempo: Ataque 1.0s, TP total 1.1s
-- ==============================================================================

local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")
local HttpService = game:GetService("HttpService")
local VirtualInputManager = game:GetService("VirtualInputManager")
local CoreGui = game:GetService("CoreGui")

local LocalPlayer = Players.LocalPlayer
local Camera = workspace.CurrentCamera

-- ==============================================================================
-- [ SISTEMA DE GUARDADO DE KEYBINDS ]
-- ==============================================================================
local SAVE_FILE_NAME = "JsLike_Binds_DaHood.json"
local BindsData = {
    ["Spy"] = nil,
    ["Line"] = nil,
    ["Loop TP"] = nil,
    ["TP"] = nil,
    ["TP Kill"] = nil,
    ["Target"] = nil,
    ["ToggleUI"] = Enum.KeyCode.RightControl
}

local function SaveKeybinds()
    if writefile then
        local success, encodedData = pcall(function() return HttpService:JSONEncode(BindsData) end)
        if success then writefile(SAVE_FILE_NAME, encodedData) end
    end
end

local function LoadKeybinds()
    if isfile and isfile(SAVE_FILE_NAME) then
        if readfile then
            local success, decodedData = pcall(function() return HttpService:JSONDecode(readfile(SAVE_FILE_NAME)) end)
            if success and type(decodedData) == "table" then
                for bindName, keyCodeValue in pairs(decodedData) do
                    BindsData[bindName] = keyCodeValue
                end
            end
        end
    end
end
LoadKeybinds()

-- ==============================================================================
-- [ VARIABLES GLOBALES DE ESTADO ]
-- ==============================================================================
local TargetPlayer = nil
local IsBinding = false
local CurrentBindTarget = nil
local UI_Visible = true

local ActiveStates = {
    Spy = false,
    ESP = false,
    LoopTP = false
}

-- ==============================================================================
-- [ CREACIÓN DE LA INTERFAZ DE USUARIO (GUI PRINCIPAL Y ESP) ]
-- ==============================================================================
local JsLikeGui = Instance.new("ScreenGui")
JsLikeGui.Name = "JsLike_DaHood_Premium"
JsLikeGui.ResetOnSpawn = false
JsLikeGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling

local ESPGui = Instance.new("ScreenGui")
ESPGui.Name = "JsLike_ESP_Layer"
ESPGui.ResetOnSpawn = false
ESPGui.IgnoreGuiInset = true

if syn and syn.protect_gui then
    syn.protect_gui(JsLikeGui)
    syn.protect_gui(ESPGui)
    JsLikeGui.Parent = CoreGui
    ESPGui.Parent = CoreGui
elseif gethui then
    JsLikeGui.Parent = gethui()
    ESPGui.Parent = gethui()
else
    JsLikeGui.Parent = CoreGui
    ESPGui.Parent = CoreGui
end

-- ESP NATIVO
local ESPLineFrame = Instance.new("Frame")
ESPLineFrame.Parent = ESPGui
ESPLineFrame.AnchorPoint = Vector2.new(0.5, 0.5)
ESPLineFrame.BackgroundColor3 = Color3.fromRGB(255, 10, 10)
ESPLineFrame.BorderSizePixel = 0
ESPLineFrame.Visible = false

local ESPBoxFrame = Instance.new("Frame")
ESPBoxFrame.Parent = ESPGui
ESPBoxFrame.BackgroundTransparency = 1
ESPBoxFrame.Visible = false
local ESPBoxStroke = Instance.new("UIStroke")
ESPBoxStroke.Parent = ESPBoxFrame
ESPBoxStroke.Color = Color3.fromRGB(255, 10, 10)
ESPBoxStroke.Thickness = 2
ESPBoxStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- [ DISEÑO DEL MENÚ ]
local MainFrame = Instance.new("Frame")
MainFrame.Name = "MainFrame"
MainFrame.Parent = JsLikeGui
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 15, 15)
MainFrame.Position = UDim2.new(0.5, -180, 0.5, -235)
MainFrame.Size = UDim2.new(0, 360, 0, 470)
MainFrame.BorderSizePixel = 0
Instance.new("UICorner", MainFrame).CornerRadius = UDim.new(0, 8)

local MainUIStroke = Instance.new("UIStroke")
MainUIStroke.Parent = MainFrame
MainUIStroke.Color = Color3.fromRGB(40, 10, 10)
MainUIStroke.Thickness = 1
MainUIStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

-- --- BARRA SUPERIOR (TOP BAR) ---
local TopBar = Instance.new("Frame")
TopBar.Name = "TopBar"
TopBar.Parent = MainFrame
TopBar.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
TopBar.Size = UDim2.new(1, 0, 0, 35)
TopBar.BorderSizePixel = 0
Instance.new("UICorner", TopBar).CornerRadius = UDim.new(0, 8)

local TitleLabel = Instance.new("TextLabel")
TitleLabel.Name = "TitleLabel"
TitleLabel.Parent = TopBar
TitleLabel.BackgroundTransparency = 1
TitleLabel.Position = UDim2.new(0, 15, 0, 0)
TitleLabel.Size = UDim2.new(0.5, 0, 1, 0)
TitleLabel.Font = Enum.Font.GothamBold
TitleLabel.Text = "JsLike beta"
TitleLabel.TextColor3 = Color3.fromRGB(220, 20, 20)
TitleLabel.TextSize = 13
TitleLabel.TextXAlignment = Enum.TextXAlignment.Left

local MinimizeButton = Instance.new("TextButton")
MinimizeButton.Name = "MinimizeButton"
MinimizeButton.Parent = TopBar
MinimizeButton.BackgroundColor3 = Color3.fromRGB(180, 20, 20)
MinimizeButton.Position = UDim2.new(1, -35, 0.5, -12)
MinimizeButton.Size = UDim2.new(0, 24, 0, 24)
MinimizeButton.Font = Enum.Font.GothamBold
MinimizeButton.Text = "-"
MinimizeButton.TextColor3 = Color3.fromRGB(255, 255, 255)
MinimizeButton.TextSize = 16
Instance.new("UICorner", MinimizeButton).CornerRadius = UDim.new(0, 4)

local ToggleKeybindButton = Instance.new("TextButton")
ToggleKeybindButton.Name = "ToggleKeybindButton"
ToggleKeybindButton.Parent = TopBar
ToggleKeybindButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
ToggleKeybindButton.Position = UDim2.new(1, -70, 0.5, -12)
ToggleKeybindButton.Size = UDim2.new(0, 30, 0, 24)
ToggleKeybindButton.Font = Enum.Font.GothamBold
ToggleKeybindButton.Text = "..."
ToggleKeybindButton.TextColor3 = Color3.fromRGB(200, 200, 200)
ToggleKeybindButton.TextSize = 12
Instance.new("UICorner", ToggleKeybindButton).CornerRadius = UDim.new(0, 4)

-- --- SECCIÓN DEL BUSCADOR ---
local SearchContainer = Instance.new("Frame")
SearchContainer.Name = "SearchContainer"
SearchContainer.Parent = MainFrame
SearchContainer.BackgroundColor3 = Color3.fromRGB(20, 20, 20)
SearchContainer.Position = UDim2.new(0, 15, 0, 50)
SearchContainer.Size = UDim2.new(1, -30, 0, 210)
Instance.new("UICorner", SearchContainer).CornerRadius = UDim.new(0, 6)

local PlayerAvatar = Instance.new("ImageLabel")
PlayerAvatar.Name = "PlayerAvatar"
PlayerAvatar.Parent = SearchContainer
PlayerAvatar.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
PlayerAvatar.Position = UDim2.new(0.5, -45, 0, 15)
PlayerAvatar.Size = UDim2.new(0, 90, 0, 90)
PlayerAvatar.Image = ""
PlayerAvatar.BorderSizePixel = 0
Instance.new("UICorner", PlayerAvatar).CornerRadius = UDim.new(1, 0)

local TargetDisplayNameLabel = Instance.new("TextLabel")
TargetDisplayNameLabel.Name = "TargetDisplayNameLabel"
TargetDisplayNameLabel.Parent = SearchContainer
TargetDisplayNameLabel.BackgroundTransparency = 1
TargetDisplayNameLabel.Position = UDim2.new(0, 10, 0, 115)
TargetDisplayNameLabel.Size = UDim2.new(1, -20, 0, 20)
TargetDisplayNameLabel.Font = Enum.Font.GothamBold
TargetDisplayNameLabel.Text = "Apodo: Ninguno"
TargetDisplayNameLabel.TextColor3 = Color3.fromRGB(255, 255, 255)
TargetDisplayNameLabel.TextSize = 14
TargetDisplayNameLabel.TextYAlignment = Enum.TextYAlignment.Top

local TargetNameLabel = Instance.new("TextLabel")
TargetNameLabel.Name = "TargetNameLabel"
TargetNameLabel.Parent = SearchContainer
TargetNameLabel.BackgroundTransparency = 1
TargetNameLabel.Position = UDim2.new(0, 10, 0, 135)
TargetNameLabel.Size = UDim2.new(1, -20, 0, 15)
TargetNameLabel.Font = Enum.Font.Gotham
TargetNameLabel.Text = "@Usuario"
TargetNameLabel.TextColor3 = Color3.fromRGB(150, 150, 150)
TargetNameLabel.TextSize = 12
TargetNameLabel.TextYAlignment = Enum.TextYAlignment.Top

local SearchTextBox = Instance.new("TextBox")
SearchTextBox.Name = "SearchTextBox"
SearchTextBox.Parent = SearchContainer
SearchTextBox.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
SearchTextBox.Position = UDim2.new(0, 10, 0, 160)
SearchTextBox.Size = UDim2.new(1, -20, 0, 35)
SearchTextBox.Font = Enum.Font.Gotham
SearchTextBox.PlaceholderText = "Buscar jugador (Nombre o Apodo)..."
SearchTextBox.PlaceholderColor3 = Color3.fromRGB(100, 100, 100)
SearchTextBox.Text = ""
SearchTextBox.TextColor3 = Color3.fromRGB(255, 255, 255)
SearchTextBox.TextSize = 13
Instance.new("UICorner", SearchTextBox).CornerRadius = UDim.new(0, 4)

-- --- SECCIÓN DE BOTONES ---
local ButtonsContainer = Instance.new("Frame")
ButtonsContainer.Name = "ButtonsContainer"
ButtonsContainer.Parent = MainFrame
ButtonsContainer.BackgroundTransparency = 1
ButtonsContainer.Position = UDim2.new(0, 15, 0, 275)
ButtonsContainer.Size = UDim2.new(1, -30, 1, -290)

local ButtonsGrid = Instance.new("UIGridLayout")
ButtonsGrid.Parent = ButtonsContainer
ButtonsGrid.CellPadding = UDim2.new(0, 10, 0, 10)
ButtonsGrid.CellSize = UDim2.new(0.5, -5, 0, 50)
ButtonsGrid.SortOrder = Enum.SortOrder.LayoutOrder

local FunctionButtons = {}

local function CreateComplexButton(buttonName, layoutOrder, callback)
    local ButtonWrapper = Instance.new("Frame", ButtonsContainer)
    ButtonWrapper.Name = buttonName .. "Wrapper"
    ButtonWrapper.BackgroundColor3 = Color3.fromRGB(22, 22, 22)
    ButtonWrapper.BorderSizePixel = 0
    ButtonWrapper.LayoutOrder = layoutOrder
    Instance.new("UICorner", ButtonWrapper).CornerRadius = UDim.new(0, 6)
    
    local MainActionBtn = Instance.new("TextButton", ButtonWrapper)
    MainActionBtn.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
    MainActionBtn.Position = UDim2.new(0, 0, 0, 0)
    MainActionBtn.Size = UDim2.new(1, -30, 1, 0)
    MainActionBtn.Font = Enum.Font.GothamSemibold
    MainActionBtn.Text = buttonName
    MainActionBtn.TextColor3 = Color3.fromRGB(230, 230, 230)
    MainActionBtn.TextSize = 13
    Instance.new("UICorner", MainActionBtn).CornerRadius = UDim.new(0, 6)
    
    local BindBtn = Instance.new("TextButton", ButtonWrapper)
    BindBtn.BackgroundColor3 = Color3.fromRGB(150, 20, 20)
    BindBtn.Position = UDim2.new(1, -26, 0.5, -12)
    BindBtn.Size = UDim2.new(0, 22, 0, 24)
    BindBtn.Font = Enum.Font.GothamBold
    BindBtn.Text = "..."
    BindBtn.TextColor3 = Color3.fromRGB(255, 255, 255)
    BindBtn.TextSize = 10
    Instance.new("UICorner", BindBtn).CornerRadius = UDim.new(0, 4)
    
    MainActionBtn.MouseButton1Click:Connect(callback)
    BindBtn.MouseButton1Click:Connect(function()
        IsBinding = true
        CurrentBindTarget = buttonName
        BindBtn.Text = "?"
        BindBtn.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
    end)
    
    FunctionButtons[buttonName] = { Main = MainActionBtn, Bind = BindBtn }
    return ButtonWrapper
end

-- ==============================================================================
-- [ LÓGICA DEL AVATAR ]
-- ==============================================================================
local function UpdateViewportModel(player)
    if player then
        task.spawn(function()
            local success, content = pcall(function()
                return Players:GetUserThumbnailAsync(player.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size420x420)
            end)
            if success and content then
                PlayerAvatar.Image = content
            end
        end)
        
        TargetDisplayNameLabel.Text = "Apodo: " .. (player.DisplayName or "Ninguno")
        TargetNameLabel.Text = "@" .. player.Name
    else
        PlayerAvatar.Image = ""
        TargetDisplayNameLabel.Text = "Apodo: Ninguno"
        TargetNameLabel.Text = "@Ninguno"
    end
end

SearchTextBox:GetPropertyChangedSignal("Text"):Connect(function()
    local InputText = SearchTextBox.Text:lower()
    if InputText == "" or InputText == " " then
        TargetPlayer = nil
        UpdateViewportModel(nil)
        return
    end
    
    local foundMatch = false
    for _, ply in pairs(Players:GetPlayers()) do
        local lowerName = ply.Name:lower()
        local lowerDisplay = (ply.DisplayName or ""):lower()
        
        if lowerName:sub(1, #InputText) == InputText or lowerDisplay:sub(1, #InputText) == InputText then
            TargetPlayer = ply
            UpdateViewportModel(ply)
            foundMatch = true
            break
        end
    end
    
    if not foundMatch then
        TargetPlayer = nil
        PlayerAvatar.Image = ""
        TargetDisplayNameLabel.Text = "Jugador no encontrado"
        TargetNameLabel.Text = "..."
    end
end)

-- ==============================================================================
-- [ FUNCIONALIDADES DE LOS BOTONES ]
-- ==============================================================================
local function DoSpy()
    if TargetPlayer and TargetPlayer.Character and TargetPlayer.Character:FindFirstChild("Humanoid") then
        ActiveStates.Spy = not ActiveStates.Spy
        if ActiveStates.Spy then
            Camera.CameraSubject = TargetPlayer.Character.Humanoid
            FunctionButtons["Spy"].Main.TextColor3 = Color3.fromRGB(255, 50, 50)
        else
            if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("Humanoid") then
                Camera.CameraSubject = LocalPlayer.Character.Humanoid
            end
            FunctionButtons["Spy"].Main.TextColor3 = Color3.fromRGB(230, 230, 230)
        end
    end
end

local function DoLineESP()
    ActiveStates.ESP = not ActiveStates.ESP
    if ActiveStates.ESP then
        FunctionButtons["Line"].Main.TextColor3 = Color3.fromRGB(255, 50, 50)
    else
        FunctionButtons["Line"].Main.TextColor3 = Color3.fromRGB(230, 230, 230)
        ESPLineFrame.Visible = false
        ESPBoxFrame.Visible = false
    end
end

local function DoLoopTP()
    ActiveStates.LoopTP = not ActiveStates.LoopTP
    if ActiveStates.LoopTP then
        FunctionButtons["Loop TP"].Main.TextColor3 = Color3.fromRGB(255, 50, 50)
    else
        FunctionButtons["Loop TP"].Main.TextColor3 = Color3.fromRGB(230, 230, 230)
    end
end

local function DoTP()
    if TargetPlayer and TargetPlayer.Character and TargetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.CFrame = TargetPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 5, 0)
        end
    end
end

local function DoTPKill()
    if not TargetPlayer or not TargetPlayer.Character or not TargetPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    if not LocalPlayer.Character or not LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then return end
    
    local StartingPosition = LocalPlayer.Character.HumanoidRootPart.CFrame
    local StartTime = tick()
    local IsAttacking = true
    
    -- Anclaje perfecto de cámara (AimLock milimétrico)
    local aimLockConnection = RunService.RenderStepped:Connect(function()
        if IsAttacking and TargetPlayer.Character and TargetPlayer.Character:FindFirstChild("HumanoidRootPart") then
            Camera.CFrame = CFrame.lookAt(Camera.CFrame.Position, TargetPlayer.Character.HumanoidRootPart.Position)
        end
    end)
    
    local tpKillConnection = RunService.Heartbeat:Connect(function()
        -- [MODIFICADO] TIEMPO DE TP A 1.1 SEGUNDOS
        if tick() - StartTime <= 1.1 then
            if TargetPlayer.Character and LocalPlayer.Character and TargetPlayer.Character:FindFirstChild("HumanoidRootPart") and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
                LocalPlayer.Character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
                LocalPlayer.Character.HumanoidRootPart.CFrame = TargetPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 5)
            end
        else
            IsAttacking = false
            if aimLockConnection then aimLockConnection:Disconnect() end
            if tpKillConnection then tpKillConnection:Disconnect() end
        end
    end)
    
    task.spawn(function()
        task.wait(0.1)
        local CenterX = Camera.ViewportSize.X / 2
        local CenterY = Camera.ViewportSize.Y / 2
        
        -- [MODIFICADO] TIEMPO DE ATAQUE A 1.0 SEGUNDOS
        while tick() - StartTime < 1.0 do
            if not IsAttacking then break end
            VirtualInputManager:SendMouseButtonEvent(CenterX, CenterY, 0, true, game, 1)
            task.wait(0.02)
            VirtualInputManager:SendMouseButtonEvent(CenterX, CenterY, 0, false, game, 1)
            task.wait(0.15)
        end
    end)
    
    task.spawn(function()
        -- [MODIFICADO] ESPERA HASTA LOS 1.1s PARA DEVOLVER AL JUGADOR
        while tick() - StartTime < 1.1 do
            task.wait()
        end
        IsAttacking = false
        if aimLockConnection then aimLockConnection:Disconnect() end
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
            LocalPlayer.Character.HumanoidRootPart.CFrame = StartingPosition
            task.wait(0.05)
            LocalPlayer.Character.HumanoidRootPart.CFrame = StartingPosition
        end
    end)
end

local function DoTargetClosest()
    local closestPlayer = nil
    local shortestDistance = math.huge
    local screenCenter = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y / 2)
    
    for _, ply in pairs(Players:GetPlayers()) do
        if ply ~= LocalPlayer and ply.Character and ply.Character:FindFirstChild("HumanoidRootPart") then
            local vectorPos, onScreen = Camera:WorldToViewportPoint(ply.Character.HumanoidRootPart.Position)
            if onScreen then
                local magnitude = (Vector2.new(vectorPos.X, vectorPos.Y) - screenCenter).Magnitude
                if magnitude < shortestDistance then
                    shortestDistance = magnitude
                    closestPlayer = ply
                end
            end
        end
    end
    if closestPlayer then
        TargetPlayer = closestPlayer
        SearchTextBox.Text = closestPlayer.Name
        UpdateViewportModel(closestPlayer)
    end
end

CreateComplexButton("Spy", 1, DoSpy)
CreateComplexButton("Line", 2, DoLineESP)
CreateComplexButton("Loop TP", 3, DoLoopTP)
CreateComplexButton("TP", 4, DoTP)
CreateComplexButton("TP Kill", 5, DoTPKill)
CreateComplexButton("Target", 6, DoTargetClosest)

-- ==============================================================================
-- [ BUCLE CONSTANTE DEL SERVIDOR ]
-- ==============================================================================
RunService.Heartbeat:Connect(function()
    if ActiveStates.LoopTP and TargetPlayer and TargetPlayer.Character and TargetPlayer.Character:FindFirstChild("HumanoidRootPart") then
        if LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart") then
            LocalPlayer.Character.HumanoidRootPart.Velocity = Vector3.new(0, 0, 0)
            LocalPlayer.Character.HumanoidRootPart.CFrame = TargetPlayer.Character.HumanoidRootPart.CFrame * CFrame.new(0, 0, 5)
        end
    end
end)

-- [LÓGICA DE ESP INFALIBLE]
RunService.RenderStepped:Connect(function()
    if ActiveStates.ESP and TargetPlayer and TargetPlayer.Character then
        local rootPart = TargetPlayer.Character:FindFirstChild("HumanoidRootPart")
        if rootPart then
            local RootPos, isVisible = Camera:WorldToViewportPoint(rootPart.Position)
            if isVisible then
                local startPoint = Vector2.new(Camera.ViewportSize.X / 2, Camera.ViewportSize.Y - 10)
                local endPoint = Vector2.new(RootPos.X, RootPos.Y)
                local distance = (startPoint - endPoint).Magnitude
                local center = (startPoint + endPoint) / 2
                local rotation = math.deg(math.atan2(endPoint.Y - startPoint.Y, endPoint.X - startPoint.X))
                
                ESPLineFrame.Size = UDim2.new(0, distance, 0, 2)
                ESPLineFrame.Position = UDim2.new(0, center.X, 0, center.Y)
                ESPLineFrame.Rotation = rotation
                ESPLineFrame.Visible = true
                
                local head3D = rootPart.Position + Vector3.new(0, 2.5, 0)
                local leg3D = rootPart.Position - Vector3.new(0, 3, 0)
                local HeadPos = Camera:WorldToViewportPoint(head3D)
                local LegPos = Camera:WorldToViewportPoint(leg3D)
                
                local boxHeight = math.abs(HeadPos.Y - LegPos.Y)
                local boxWidth = boxHeight / 1.8
                
                ESPBoxFrame.Size = UDim2.new(0, boxWidth, 0, boxHeight)
                ESPBoxFrame.Position = UDim2.new(0, RootPos.X - boxWidth / 2, 0, HeadPos.Y)
                ESPBoxFrame.Visible = true
            else
                ESPLineFrame.Visible = false
                ESPBoxFrame.Visible = false
            end
        else
            ESPLineFrame.Visible = false
            ESPBoxFrame.Visible = false
        end
    else
        ESPLineFrame.Visible = false
        ESPBoxFrame.Visible = false
    end
end)

-- ==============================================================================
-- [ SISTEMA DE DRAG Y MINIMIZACIÓN ]
-- ==============================================================================
local function MakeDraggable(DragPoint, MainGui)
    local Dragging, DragInput, DragStart, StartPosition
    
    DragPoint.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
            Dragging = true
            DragStart = input.Position
            StartPosition = MainGui.Position
            
            input.Changed:Connect(function()
                if input.UserInputState == Enum.UserInputState.End then
                    Dragging = false
                end
            end)
        end
    end)
    
    DragPoint.InputChanged:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseMovement or input.UserInputType == Enum.UserInputType.Touch then
            DragInput = input
        end
    end)
    
    UserInputService.InputChanged:Connect(function(input)
        if input == DragInput and Dragging then
            local delta = input.Position - DragStart
            MainGui.Position = UDim2.new(
                StartPosition.X.Scale, StartPosition.X.Offset + delta.X,
                StartPosition.Y.Scale, StartPosition.Y.Offset + delta.Y
            )
        end
    end)
end

MakeDraggable(TopBar, MainFrame)

local MinimizedBall = Instance.new("TextButton")
MinimizedBall.Name = "JsBall"
MinimizedBall.Parent = JsLikeGui
MinimizedBall.BackgroundColor3 = Color3.fromRGB(10, 10, 10)
MinimizedBall.Size = UDim2.new(0, 50, 0, 50)
MinimizedBall.Position = UDim2.new(0.5, -25, 0.1, 0)
MinimizedBall.Font = Enum.Font.GothamBold
MinimizedBall.Text = "Js"
MinimizedBall.TextColor3 = Color3.fromRGB(220, 20, 20)
MinimizedBall.TextSize = 22
MinimizedBall.BorderSizePixel = 0
MinimizedBall.Visible = false
Instance.new("UICorner", MinimizedBall).CornerRadius = UDim.new(1, 0)

local BallStroke = Instance.new("UIStroke")
BallStroke.Parent = MinimizedBall
BallStroke.Color = Color3.fromRGB(255, 10, 10)
BallStroke.Thickness = 2
BallStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border

MakeDraggable(MinimizedBall, MinimizedBall)

MinimizeButton.MouseButton1Click:Connect(function()
    MainFrame.Visible = false
    MinimizedBall.Visible = true
    UI_Visible = false
end)

MinimizedBall.MouseButton1Click:Connect(function()
    MinimizedBall.Visible = false
    MainFrame.Visible = true
    UI_Visible = true
end)

-- ==============================================================================
-- [ SISTEMA CENTRAL DE CAPTURA DE TECLAS ]
-- ==============================================================================
local FunctionMap = {
    ["Spy"] = DoSpy,
    ["Line"] = DoLineESP,
    ["Loop TP"] = DoLoopTP,
    ["TP"] = DoTP,
    ["TP Kill"] = DoTPKill,
    ["Target"] = DoTargetClosest
}

UserInputService.InputBegan:Connect(function(input, gameProcessedEvent)
    if gameProcessedEvent then return end
    
    if IsBinding and input.UserInputType == Enum.UserInputType.Keyboard then
        local KeyPressed = input.KeyCode
        if CurrentBindTarget == "ToggleUI" then
            BindsData["ToggleUI"] = KeyPressed
            ToggleKeybindButton.Text = "..."
            ToggleKeybindButton.BackgroundColor3 = Color3.fromRGB(30, 30, 30)
        else
            BindsData[CurrentBindTarget] = KeyPressed
            local BtnRefs = FunctionButtons[CurrentBindTarget]
            if BtnRefs and BtnRefs.Bind then
                BtnRefs.Bind.Text = "..."
                BtnRefs.Bind.BackgroundColor3 = Color3.fromRGB(150, 20, 20)
            end
        end
        SaveKeybinds()
        IsBinding = false
        CurrentBindTarget = nil
        return
    end
    
    if input.UserInputType == Enum.UserInputType.Keyboard then
        if input.KeyCode == BindsData["ToggleUI"] then
            if MainFrame.Visible then
                MainFrame.Visible = false
                MinimizedBall.Visible = true
                UI_Visible = false
            else
                MinimizedBall.Visible = false
                MainFrame.Visible = true
                UI_Visible = true
            end
        end
        for bindName, assignedKey in pairs(BindsData) do
            if assignedKey == input.KeyCode and FunctionMap[bindName] then
                FunctionMap[bindName]()
            end
        end
    end
end)

ToggleKeybindButton.MouseButton1Click:Connect(function()
    IsBinding = true
    CurrentBindTarget = "ToggleUI"
    ToggleKeybindButton.Text = "?"
    ToggleKeybindButton.BackgroundColor3 = Color3.fromRGB(255, 100, 100)
end)