loadstring([[
-- ==============================================
-- 🟢 GS SCRIPTS | Grow a Garden 2
-- Botão GS para abrir/fechar
-- Funções: Só colher mutadas | Timers das Luas | Auto Comprar | Auto Vender
-- Compatível com Delta Executor
-- ==============================================

-- Configurações
getgenv().GS = {
    AutoBuy = false,
    AutoSell = false,
    OnlyMutations = true,
    BuyMaxSeeds = 999,
    HarvestRange = 35,
    HarvestDelay = 2,
    SellDelay = 4,
    BuyDelay = 10
}

-- Serviços do Roblox
local Players = game:GetService("Players")
local Workspace = game:GetService("Workspace")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local plr = Players.LocalPlayer
local char = plr.Character or plr.CharacterAdded:Wait()

-- 🎨 Interface Gráfica
local GUI = Instance.new("ScreenGui")
GUI.Name = "GS_SCRIPTS"
GUI.ResetOnSpawn = false
GUI.Parent = plr.PlayerGui

-- 🟢 Botão flutuante para abrir/fechar
local ToggleButton = Instance.new("TextButton")
ToggleButton.Size = UDim2.new(0, 50, 0, 50)
ToggleButton.Position = UDim2.new(0.02, 0, 0.02, 0)
ToggleButton.BackgroundColor3 = Color3.fromRGB(28, 145, 60)
ToggleButton.BorderSizePixel = 0
ToggleButton.Text = "GS"
ToggleButton.Font = Enum.Font.GothamBold
ToggleButton.TextColor3 = Color3.new(1, 1, 1)
ToggleButton.TextSize = 16
ToggleButton.ZIndex = 10
ToggleButton.Parent = GUI

-- 📑 Janela principal
local MainFrame = Instance.new("Frame")
MainFrame.Size = UDim2.new(0, 340, 0, 460)
MainFrame.Position = UDim2.new(0.08, 0, 0.08, 0)
MainFrame.BackgroundColor3 = Color3.fromRGB(15, 20, 26)
MainFrame.BorderSizePixel = 0
MainFrame.Visible = false
MainFrame.Parent = GUI

-- Cabeçalho
local Header = Instance.new("Frame")
Header.Size = UDim2.new(1, 0, 0, 45)
Header.BackgroundColor3 = Color3.fromRGB(28, 145, 60)
Header.BorderSizePixel = 0
Header.Parent = MainFrame

local Title = Instance.new("TextLabel")
Title.Size = UDim2.new(1, 0, 1, 0)
Title.BackgroundTransparency = 1
Title.Text = "🌿 GS SCRIPTS | Grow a Garden 2"
Title.Font = Enum.Font.GothamBold
Title.TextSize = 17
Title.TextColor3 = Color3.new(1, 1, 1)
Title.Parent = Header

-- ⏱️ Área dos timers das luas
local TimerBox = Instance.new("TextLabel")
TimerBox.Size = UDim2.new(1, -20, 0, 95)
TimerBox.Position = UDim2.new(0, 10, 0, 55)
TimerBox.BackgroundColor3 = Color3.fromRGB(30, 38, 46)
TimerBox.BackgroundTransparency = 0.3
TimerBox.TextColor3 = Color3.new(1, 1, 1)
TimerBox.Font = Enum.Font.GothamSemibold
TimerBox.TextSize = 14
TimerBox.TextWrapped = true
TimerBox.Text = "⏳ Carregando horários dos eventos..."
TimerBox.Parent = MainFrame

-- 🧬 Verifica se a planta tem mutação
local function IsPlantMutated(plant)
    if not plant:FindFirstChild("Growth") or not plant:FindFirstChild("Mutation") then return false end
    return plant.Growth.Value >= 100 and plant.Mutation.Value ~= "Normal" and plant.Mutation.Value ~= ""
end

-- 🟣 Marcação visual de plantas mutadas
local function AddESP(plant)
    if plant:FindFirstChild("GS_ESP") then return end
    local esp = Instance.new("BillboardGui")
    esp.Name = "GS_ESP"
    esp.Adornee = plant
    esp.Size = UDim2.new(0, 50, 0, 50)
    esp.AlwaysOnTop = true
    esp.Parent = GUI

    local marker = Instance.new("Frame")
    marker.Size = UDim2.new(1, 0, 1, 0)
    marker.BackgroundColor3 = Color3.fromRGB(255, 80, 200)
    marker.BackgroundTransparency = 0.5
    marker.BorderSizePixel = 0
    marker.Parent = esp

    plant.Destroying:Connect(function() esp:Destroy() end)
end

-- 🌱 Colher apenas plantas mutadas
local function HarvestMutations()
    if not GS.OnlyMutations then return end
    local root = char:FindFirstChild("HumanoidRootPart")
    if not root then return end

    for _, obj in ipairs(Workspace:GetDescendants()) do
        if obj:IsA("Model") and IsPlantMutated(obj) then
            AddESP(obj)
            local distance = (obj.Position - root.Position).Magnitude
            if distance < GS.HarvestRange then
                local prompt = obj:FindFirstChildOfClass("ProximityPrompt")
                if prompt then fireproximityprompt(prompt) end
            end
        end
    end
end

-- 🛒 Comprar sementes diretamente da base
local function BuySeeds()
    if not GS.AutoBuy then return end
    local buyEvent = ReplicatedStorage:FindFirstChild("BuySeed") or ReplicatedStorage:FindFirstChild("ShopEvent")
    if buyEvent then
        buyEvent:FireServer("Basic", GS.BuyMaxSeeds)
    end
end

-- 💰 Vender tudo diretamente da base
local function SellAllCrops()
    if not GS.AutoSell then return end
    local sellEvent = ReplicatedStorage:FindFirstChild("SellAll") or ReplicatedStorage:FindFirstChild("SellCrops")
    if sellEvent then
        sellEvent:FireServer()
    end
end

-- ⏱️ Atualizar contagem regressiva das luas
local function UpdateMoonTimers()
    local currentTime = os.time()
    local bloodMoon = 3600 - (currentTime % 3600)
    local rainbowMoon = 7200 - (currentTime % 7200)
    local goldMoon = 10800 - (currentTime % 10800)
    local megaMoon = 21600 - (currentTime % 21600)

    TimerBox.Text = string.format(
        "🌕 Blood Moon: %02d:%02d\n🌈 Rainbow Moon: %02d:%02d\n✨ Gold Moon: %02d:%02d\n💥 Mega Moon: %02d:%02d",
        math.floor(bloodMoon / 60), bloodMoon % 60,
        math.floor(rainbowMoon / 60), rainbowMoon % 60,
        math.floor(goldMoon / 60), goldMoon % 60,
        math.floor(megaMoon / 60), megaMoon % 60
    )
end

-- 🔘 Criar botões de ativação
local function CreateToggleButton(name, yPosition, configKey)
    local button = Instance.new("TextButton")
    button.Size = UDim2.new(1, -20, 0, 38)
    button.Position = UDim2.new(0, 10, 0, yPosition)
    button.BackgroundColor3 = Color3.fromRGB(40, 50, 60)
    button.BorderSizePixel = 0
    button.TextColor3 = Color3.new(1, 1, 1)
    button.Font = Enum.Font.GothamSemibold
    button.TextSize = 15
    button.Text = name .. " ❌"
    button.Parent = MainFrame

    button.MouseClick:Connect(function()
        GS[configKey] = not GS[configKey]
        button.Text = name .. (GS[configKey] and " ✅" or " ❌")
        button.BackgroundColor3 = GS[configKey] and Color3.fromRGB(30, 120, 50) or Color3.fromRGB(40, 50, 60)
    end)
end

-- Adicionar os botões
CreateToggleButton("🧬 Apenas Plantas Mutadas", 160, "OnlyMutations")
CreateToggleButton("🛒 Auto Comprar Sementes", 205, "AutoBuy")
CreateToggleButton("💰 Auto Vender Tudo", 250, "AutoSell")

-- 🎯 Ação do botão GS para abrir/fechar
ToggleButton.MouseClick:Connect(function()
    MainFrame.Visible = not MainFrame.Visible
    ToggleButton.Text = MainFrame.Visible and "✖" or "GS"
end)

-- 🔁 Iniciar loops de execução
task.spawn(function()
    while task.wait(0.8) do
        UpdateMoonTimers()
    end
end)

task.spawn(function()
    while task.wait(GS.HarvestDelay) do
        HarvestMutations()
    end
end)

task.spawn(function()
    while task.wait(GS.BuyDelay) do
        BuySeeds()
    end
end)

task.spawn(function()
    while task.wait(GS.SellDelay) do
        SellAllCrops()
    end
end)

print("✅ GS SCRIPTS CARREGADO COM SUCESSO!")
]])()
