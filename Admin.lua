--[[
    ZOMBIE TROLL PANEL ULTIMATE v1.0
    Fitur: Bring Player (Tarik Target Ke Kamu) + Zombie Drop (Teleport & Jatuh)
]]
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local LocalPlayer = Players.LocalPlayer
local RunService = game:GetService("RunService")
local TweenService = game:GetService("TweenService")
local UIS = game:GetService("UserInputService")
local Camera = workspace.CurrentCamera

-- Variabel Global
local SelectedPlayer = nil
_G.Flying = false
_G.Noclip = false

---------------------------- GUI ----------------------------
local ScreenGui = Instance.new("ScreenGui")
ScreenGui.Name = "AmbatukamTrollPanel"
ScreenGui.ResetOnSpawn = false
ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
ScreenGui.Parent = LocalPlayer.PlayerGui

local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 450, 0, 550)
MainFrame.Position = UDim2.new(0.5, -225, 0.5, -275)
MainFrame.BackgroundColor3 = Color3.fromRGB(20, 20, 30)
MainFrame.BackgroundTransparency = 0
MainFrame.BorderSizePixel = 4
MainFrame.BorderColor3 = Color3.fromRGB(255, 50, 50)
MainFrame.Active = true
MainFrame.Draggable = true
MainFrame.Parent = ScreenGui

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 0, 50)
Title.Position = UDim2.new(0, 0, 0, 0)
Title.Text = "🔥 AMBATUKAM TROLL PANEL 🔥"
Title.TextColor3 = Color3.fromRGB(255, 50, 50)
Title.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
Title.Font = Enum.Font.GothamBold
Title.TextSize = 22
Title.Parent = MainFrame

local CloseBtn = Instance.new("TextButton")
CloseBtn.Size = UDim2.new(0, 40, 0, 40)
CloseBtn.Position = UDim2.new(1, -45, 0, 5)
CloseBtn.Text = "X"
CloseBtn.TextColor3 = Color3.fromRGB(255,255,255)
CloseBtn.BackgroundColor3 = Color3.fromRGB(200,0,0)
CloseBtn.Font = Enum.Font.Bold
CloseBtn.TextSize = 20
CloseBtn.Parent = MainFrame
CloseBtn.MouseButton1Click:Connect(function()
    ScreenGui:Destroy()
    if _G.Flying then _G.Flying = false end
    if _G.Noclip then _G.Noclip = false end
end)

-- Player List
local PlayerFrame = Instance.new("ScrollingFrame")
PlayerFrame.Size = UDim2.new(0.9, 0, 0, 220)
PlayerFrame.Position = UDim2.new(0.05, 0, 0, 60)
PlayerFrame.BackgroundColor3 = Color3.fromRGB(30,30,40)
PlayerFrame.BackgroundTransparency = 0
PlayerFrame.BorderSizePixel = 2
PlayerFrame.BorderColor3 = Color3.fromRGB(150,0,0)
PlayerFrame.Parent = MainFrame

local PlayerListLayout = Instance.new("UIListLayout")
PlayerListLayout.Parent = PlayerFrame
PlayerListLayout.Padding = UDim.new(0, 6)

local StatusLabel = Instance.new("TextLabel")
StatusLabel.Size = UDim2.new(0.9, 0, 0, 40)
StatusLabel.Position = UDim2.new(0.05, 0, 0, 295)
StatusLabel.Text = "Pilih Target Player Di Bawah"
StatusLabel.TextColor3 = Color3.fromRGB(255,200,100)
StatusLabel.BackgroundColor3 = Color3.fromRGB(0,0,0)
StatusLabel.Font = Enum.Font.SourceSansBold
StatusLabel.TextSize = 14
StatusLabel.Parent = MainFrame

-- Jumlah Zombie Input
local JumlahBox = Instance.new("TextBox")
JumlahBox.Size = UDim2.new(0.4, 0, 0, 45)
JumlahBox.Position = UDim2.new(0.05, 0, 0, 350)
JumlahBox.Text = "5"
JumlahBox.PlaceholderText = "Jumlah Zombie"
JumlahBox.BackgroundColor3 = Color3.fromRGB(60,60,80)
JumlahBox.TextColor3 = Color3.fromRGB(255,255,255)
JumlahBox.Font = Enum.Font.SourceSansBold
JumlahBox.TextSize = 18
JumlahBox.Parent = MainFrame

local JumlahLabel = Instance.new("TextLabel")
JumlahLabel.Size = UDim2.new(0.4, 0, 0, 45)
JumlahLabel.Position = UDim2.new(0.55, 0, 0, 350)
JumlahLabel.Text = "Jumlah: 5"
JumlahLabel.TextColor3 = Color3.fromRGB(100,255,100)
JumlahLabel.BackgroundTransparency = 1
JumlahLabel.Font = Enum.Font.SourceSansBold
JumlahLabel.TextSize = 18
JumlahLabel.Parent = MainFrame

JumlahBox:GetPropertyChangedSignal("Text"):Connect(function()
    local n = tonumber(JumlahBox.Text) or 5
    if n < 1 then n = 1 end
    if n > 20 then n = 20 end
    JumlahLabel.Text = "Jumlah: " .. n
end)

-- BUTTON BRING
local BringBtn = Instance.new("TextButton")
BringBtn.Size = UDim2.new(0.8, 0, 0, 45)
BringBtn.Position = UDim2.new(0.1, 0, 0, 415)
BringBtn.Text = "📍 BRING TARGET TO YOU"
BringBtn.TextColor3 = Color3.fromRGB(255,255,255)
BringBtn.BackgroundColor3 = Color3.fromRGB(0, 100, 200)
BringBtn.Font = Enum.Font.GothamBold
BringBtn.TextSize = 18
BringBtn.Parent = MainFrame

-- BUTTON ZOMBIE DROP
local ZombieBtn = Instance.new("TextButton")
ZombieBtn.Size = UDim2.new(0.8, 0, 0, 55)
ZombieBtn.Position = UDim2.new(0.1, 0, 0, 475)
ZombieBtn.Text = "🧟 ZOMBIE DROP ASSAULT 🧟"
ZombieBtn.TextColor3 = Color3.fromRGB(255,255,255)
ZombieBtn.BackgroundColor3 = Color3.fromRGB(200,0,0)
ZombieBtn.Font = Enum.Font.GothamBold
ZombieBtn.TextSize = 20
ZombieBtn.Parent = MainFrame

---------------------------- FUNGSI KILL ----------------------------
local function ForceKill(targetChar)
    if not targetChar then return end
    local hum = targetChar:FindFirstChildOfClass("Humanoid")
    if hum then
        hum.Health = 0
        hum:BreakJoints()
    end
    for _, part in pairs(targetChar:GetDescendants()) do
        if part:IsA("BasePart") then
            part:Destroy()
        end
    end
end

---------------------------- BRING LOGIC ----------------------------
local function BringPlayerToMe(target)
    if not target or not target.Character then
        StatusLabel.Text = "❌ Target tidak valid!"
        return
    end
    local targetRoot = target.Character:FindFirstChild("HumanoidRootPart")
    local myRoot = LocalPlayer.Character and LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if targetRoot and myRoot then
        targetRoot.CFrame = myRoot.CFrame * CFrame.new(0, 0, -5)
        StatusLabel.Text = "✅ " .. target.Name .. " berhasil ditarik!"
        LocalPlayer:Chat("📍 " .. target.Name .. " dibawa ke lokasi saya!", "All")
    end
end

---------------------------- ZOMBIE DROP LOGIC ---------------------
local function createDropZombie(targetChar, targetPos, jumlah)
    for i = 1, jumlah do
        local z = Instance.new("Model")
        z.Name = "TrollZombie"
        local torso = Instance.new("Part")
        torso.Size = Vector3.new(2, 2.5, 1.5)
        torso.BrickColor = BrickColor.new("Dark green")
        torso.Material = Enum.Material.SmoothPlastic
        torso.CanCollide = true
        torso.Parent = z
        local head = Instance.new("Part")
        head.Size = Vector3.new(1.2, 1.2, 1.2)
        head.BrickColor = BrickColor.new("Dark green")
        head.Parent = z
        local weld = Instance.new("Weld")
        weld.Part0 = torso; weld.Part1 = head; weld.C0 = CFrame.new(0, 1.2, 0)
        weld.Parent = head
        local root = Instance.new("Part")
        root.Name = "HumanoidRootPart"
        root.Size = Vector3.new(1,1,1)
        root.Transparency = 1
        root.CanCollide = false
        root.Parent = z
        local rw = Instance.new("Weld")
        rw.Part0 = root; rw.Part1 = torso; rw.Parent = root
        local hum = Instance.new("Humanoid")
        hum.MaxHealth = 80
        hum.Health = 80
        hum.WalkSpeed = 0
        hum.Parent = z
        z.Parent = Workspace
        
        local dropPos = targetPos + Vector3.new(math.random(-4,4), 15, math.random(-4,4))
        torso.CFrame = CFrame.new(dropPos)
        root.CFrame = torso.CFrame
        root.Velocity = Vector3.new(0, -50, 0)
        
        -- Serang target
        local last = 0
        local conn = RunService.Heartbeat:Connect(function()
            if not z.Parent or not targetChar or not targetChar.Parent then
                conn:Disconnect()
                if z then z:Destroy() end
                return
            end
            local tr = targetChar:FindFirstChild("HumanoidRootPart")
            if not tr then return end
            if root.Position.Y > targetPos.Y + 2 then
                root.CFrame = CFrame.new(root.Position.X, targetPos.Y + 0.5, root.Position.Z)
                root.Velocity = Vector3.new(0, -30, 0)
            end
            local dir = (tr.Position - root.Position).Unit
            local newPos = root.Position + dir * 15
            root.CFrame = CFrame.new(newPos, tr.Position)
            torso.CFrame = root.CFrame
            if (root.Position - tr.Position).Magnitude < 4 and tick()-last > 0.35 then
                last = tick()
                local th = targetChar:FindFirstChildOfClass("Humanoid")
                if th then
                    th.Health = th.Health - 40
                    if th.Health <= 0 then
                        LocalPlayer:Chat("⚠️ " .. targetChar.Parent.Name .. " was killed by Zombie Drop!", "All")
                        ForceKill(targetChar)
                        conn:Disconnect()
                        z:Destroy()
                    end
                end
            end
        end)
        task.wait(0.1)
    end
end

local function SpawnZombiesToTarget(target, jumlah)
    if not target or not target.Character then
        StatusLabel.Text = "❌ Target tidak valid!"
        return
    end
    local targetPos = target.Character.HumanoidRootPart.Position
    createDropZombie(target.Character, targetPos, jumlah)
    StatusLabel.Text = "🧟 " .. jumlah .. " zombie dikirim ke " .. target.Name
    LocalPlayer:Chat("🧟 " .. jumlah .. " zombie jatuh dari langit ke " .. target.Name, "All")
end

---------------------------- REFRESH PLAYER LIST --------------------
local function refreshPlayerList()
    for _, child in pairs(PlayerFrame:GetChildren()) do
        if child:IsA("TextButton") then child:Destroy() end
    end
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= LocalPlayer then
            local btn = Instance.new("TextButton")
            btn.Size = UDim2.new(1, -10, 0, 40)
            btn.Text = "👤 " .. p.Name
            if SelectedPlayer == p then
                btn.BackgroundColor3 = Color3.fromRGB(180,0,0)
            else
                btn.BackgroundColor3 = Color3.fromRGB(50,50,80)
            end
            btn.BackgroundTransparency = 0
            btn.TextColor3 = Color3.fromRGB(255,255,255)
            btn.Font = Enum.Font.SourceSansBold
            btn.TextSize = 16
            btn.Parent = PlayerFrame
            btn.MouseButton1Click:Connect(function()
                SelectedPlayer = p
                StatusLabel.Text = "🎯 Target: " .. p.Name
                refreshPlayerList()
            end)
        end
    end
    local canvasY = PlayerListLayout.AbsoluteContentSize.Y
    PlayerFrame.CanvasSize = UDim2.new(0,0,0, canvasY + 10)
end

---------------------------- BUTTON FUNCTIONS --------------------
BringBtn.MouseButton1Click:Connect(function()
    if SelectedPlayer then
        BringPlayerToMe(SelectedPlayer)
    else
        StatusLabel.Text = "⚠️ Pilih target dulu!"
    end
end)

ZombieBtn.MouseButton1Click:Connect(function()
    if not SelectedPlayer then
        StatusLabel.Text = "⚠️ Pilih target dulu!"
        return
    end
    local jml = tonumber(JumlahBox.Text) or 5
    if jml > 20 then jml = 20 end
    SpawnZombiesToTarget(SelectedPlayer, jml)
end)

---------------------------- FLY + NOCLIP --------------------
-- FLY
local flyBodyVel = nil
local flyConn = nil
local flyEnabled = false
local function startFly()
    if not LocalPlayer.Character then return end
    local hrp = LocalPlayer.Character:FindFirstChild("HumanoidRootPart")
    if not hrp then return end
    flyBodyVel = Instance.new("BodyVelocity")
    flyBodyVel.MaxForce = Vector3.new(1e5, 1e5, 1e5)
    flyBodyVel.Velocity = Vector3.new(0,0,0)
    flyBodyVel.Parent = hrp
    flyConn = RunService.RenderStepped:Connect(function()
        if not flyEnabled or not flyBodyVel or not flyBodyVel.Parent then
            if flyConn then flyConn:Disconnect() end
            return
        end
        local vel = Vector3.new()
        if UIS:IsKeyDown(Enum.KeyCode.W) then vel = vel + Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.S) then vel = vel - Camera.CFrame.LookVector end
        if UIS:IsKeyDown(Enum.KeyCode.D) then vel = vel + Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.A) then vel = vel - Camera.CFrame.RightVector end
        if UIS:IsKeyDown(Enum.KeyCode.Space) then vel = vel + Vector3.new(0, 1, 0) end
        if UIS:IsKeyDown(Enum.KeyCode.LeftControl) then vel = vel - Vector3.new(0, 1, 0) end
        flyBodyVel.Velocity = vel.Unit * 60
        hrp.CFrame = CFrame.new(hrp.Position, hrp.Position + Camera.CFrame.LookVector)
    end)
end
UIS.InputBegan:Connect(function(key, gpe)
    if gpe then return end
    if key.KeyCode == Enum.KeyCode.X then
        flyEnabled = not flyEnabled
        if flyEnabled then
            startFly()
        else
            if flyBodyVel then flyBodyVel:Destroy() end
            if flyConn then flyConn:Disconnect() end
        end
    end
end)

-- NOCLIP
local noclipConn = nil
UIS.InputBegan:Connect(function(key, gpe)
    if gpe then return end
    if key.KeyCode == Enum.KeyCode.Z then
        _G.Noclip = not _G.Noclip
        if _G.Noclip then
            noclipConn = RunService.Stepped:Connect(function()
                if LocalPlayer.Character then
                    for _, v in pairs(LocalPlayer.Character:GetDescendants()) do
                        if v:IsA("BasePart") then v.CanCollide = false end
                    end
                end
            end)
        else
            if noclipConn then noclipConn:Disconnect() end
        end
    end
end)

---------------------------- INIT --------------------
refreshPlayerList()
LocalPlayer:Chat("🔥 Troll Panel Aktif! Tekan X untuk Fly, Z untuk Noclip. Pilih target di GUI!", "All")
StatusLabel.Text = "✅ Ready! Pilih target di bawah."