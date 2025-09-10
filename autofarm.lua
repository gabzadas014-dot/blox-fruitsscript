--// Interface do menu
local ScreenGui = Instance.new("ScreenGui", game.CoreGui)
local Frame = Instance.new("Frame", ScreenGui)
local TweenService = game:GetService("TweenService")

Frame.Size = UDim2.new(0, 300, 0, 200)
Frame.Position = UDim2.new(0.5, -150, 0.5, -100)
Frame.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
Frame.BorderSizePixel = 0
Frame.BackgroundTransparency = 0.1

-- Animação da interface
local TweenInfo = TweenInfo.new(1, Enum.EasingStyle.Elastic, Enum.EasingDirection.Out)
TweenService:Create(Frame, TweenInfo, {Size = UDim2.new(0, 400, 0, 250)}):Play()

--// Serviços e Player
local Players = game:GetService("Players")
local LocalPlayer = Players.LocalPlayer
local Character = LocalPlayer.Character or LocalPlayer.CharacterAdded:Wait()

-- Detectar estilo de luta
local function detectFightingStyle()
    local style = LocalPlayer:FindFirstChild("FightingStyle")
    if style then
        print("[AUTO FARM] Estilo detectado: "..style.Value)
        return style.Value
    else
        print("[AUTO FARM] Nenhum estilo de luta encontrado.")
        return "Desconhecido"
    end
end

-- Função para atacar NPC
local function attackNPC(npc)
    -- Dependendo do executor, pode ser diferente (click, remote, etc.)
    if npc:FindFirstChild("Humanoid") then
        for i = 1, 5 do
            pcall(function()
                npc.Humanoid:TakeDamage(10) -- Simula dano
            end)
            wait(0.1)
        end
    end
end

-- Puxar NPCs em volta do player
local function pullNPCs(npcs)
    for _, npc in pairs(npcs) do
        if npc:FindFirstChild("HumanoidRootPart") then
            local bp = Instance.new("BodyPosition", npc.HumanoidRootPart)
            bp.MaxForce = Vector3.new(1e6, 1e6, 1e6)
            bp.Position = Character.HumanoidRootPart.Position + Vector3.new(0, -3, 0)
            game:GetService("Debris"):AddItem(bp, 1)
        end
    end
end

-- Auto Farm principal
local function autoFarm()
    while task.wait(1) do
        local npcs = workspace.NPCs:GetChildren()
        local highestLevel = 0
        local targets = {}

        for _, npc in pairs(npcs) do
            if npc:FindFirstChild("Level") and npc:FindFirstChild("HumanoidRootPart") then
                if npc.Level.Value >= highestLevel then
                    highestLevel = npc.Level.Value
                    table.insert(targets, npc)
                end
            end
        end

        if #targets > 0 then
            local targetNPC = targets[#targets]
            local hrp = Character:FindFirstChild("HumanoidRootPart")
            if hrp then
                -- Teleporte no ar
                hrp.CFrame = CFrame.new(targetNPC.HumanoidRootPart.Position + Vector3.new(0, 30, 0))
                
                -- Puxar todos os NPCs para perto
                pullNPCs(targets)

                -- Atacar eles
                for _, npc in pairs(targets) do
                    attackNPC(npc)
                end
            end
        end
    end
end

-- Executar
print("[AUTO FARM] Iniciando...")
detectFightingStyle()
autoFarm()
