local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Workspace = game:GetService("Workspace")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

local activeCoins = {}
RunService.Heartbeat:Connect(function(dt)
    for i = #activeCoins, 1, -1 do
        local coin = activeCoins[i]
        if coin and coin.Parent then
            coin.CFrame = coin.CFrame * CFrame.Angles(0, math.rad(150 * dt), 0)
        else
            table.remove(activeCoins, i)
        end
    end
end)

Players.PlayerAdded:Connect(function(player)
    local leaderstats = Instance.new("Folder")
    leaderstats.Name = "leaderstats"
    leaderstats.Parent = player

    local coins = Instance.new("IntValue")
    coins.Name = "Coins"
    coins.Value = 0
    coins.Parent = leaderstats
end)

local dialogEvents = ReplicatedStorage:FindFirstChild("DialogEvents")
if not dialogEvents then
    dialogEvents = Instance.new("Folder")
    dialogEvents.Name = "DialogEvents"
    dialogEvents.Parent = ReplicatedStorage
end

local actionRemote = dialogEvents:FindFirstChild("DialogAction")
if not actionRemote then
    actionRemote = Instance.new("RemoteEvent")
    actionRemote.Name = "DialogAction"
    actionRemote.Parent = dialogEvents
end

local questRemote = dialogEvents:FindFirstChild("QuestUpdate")
if not questRemote then
    questRemote = Instance.new("RemoteEvent")
    questRemote.Name = "QuestUpdate"
    questRemote.Parent = dialogEvents
end

actionRemote.OnServerEvent:Connect(function(player, npc, action)

    if not npc or not npc.PrimaryPart then return end

    local char = player.Character
    if not char or not char.PrimaryPart then return end

    local dist = (char.PrimaryPart.Position - npc.PrimaryPart.Position).Magnitude
    if dist > 25 then
        warn(player.Name .. " is too far from NPC to trigger action")
        return
    end

    print(player.Name .. " triggered dialog action: " .. tostring(action) .. " with NPC " .. npc.Name)

    if action == "StartCoinQuest" then
        if player:GetAttribute("Quest_Noob_Status") then return end

        player:SetAttribute("Quest_Noob_Status", "Active")
        player:SetAttribute("Quest_Noob_Coins", 0)
        questRemote:FireClient(player, "Start")

        local spawnPos = npc.PrimaryPart.Position
        for i = 1, 5 do
            local coin = Instance.new("Part")
            coin.Name = "NoobCoin_" .. player.UserId
            coin.Shape = Enum.PartType.Cylinder
            coin.Size = Vector3.new(0.5, 2, 2) 

            coin.Color = Color3.fromRGB(255, 215, 0) 

            coin.Material = Enum.Material.SmoothPlastic 

            coin.Anchored = true
            coin.CanCollide = false
            coin.CanTouch = true

            local angle = math.pi * 2 * (i / 5)
            local radius = 6 + math.random() * 4 

            local offset = Vector3.new(math.cos(angle) * radius, 0, math.sin(angle) * radius)
            local finalPos = spawnPos + offset + Vector3.new(0, 2, 0)

            coin.CFrame = CFrame.new(finalPos)

            table.insert(activeCoins, coin)

            coin.Parent = Workspace

            local connection
            connection = coin.Touched:Connect(function(hit)
                local hitPlayer = Players:GetPlayerFromCharacter(hit.Parent)
                if hitPlayer == player then
                    connection:Disconnect()
                    coin:Destroy()

                    local currentCoins = player:GetAttribute("Quest_Noob_Coins") or 0
                    player:SetAttribute("Quest_Noob_Coins", currentCoins + 1)
                    questRemote:FireClient(player, "Update", currentCoins + 1)
                end
            end)
        end
    elseif action == "CompleteCoinQuest" then
        if player:GetAttribute("Quest_Noob_Status") ~= "Active" then return end
        local coins = player:GetAttribute("Quest_Noob_Coins") or 0
        if coins >= 5 then
            player:SetAttribute("Quest_Noob_Status", "Completed")
            questRemote:FireClient(player, "Complete")
            print(player.Name .. " completed the Coin Quest!")

            local stats = player:FindFirstChild("leaderstats")
            if stats and stats:FindFirstChild("Coins") then
                stats.Coins.Value = stats.Coins.Value + 2
                print("Rewarded 2 Coins to " .. player.Name)
            end
        end
    end
end)

local function setupNPC(npc)
    if npc:IsA("Model") and npc:GetAttribute("DialogID") then
        local prompt = npc:FindFirstChildOfClass("ProximityPrompt")
        if not prompt then
            prompt = Instance.new("ProximityPrompt")
            prompt.ActionText = "Talk"
            prompt.ObjectText = npc.Name
            prompt.RequiresLineOfSight = false
            prompt.MaxActivationDistance = 15
            prompt.Style = Enum.ProximityPromptStyle.Default 

            local attachPart = npc.PrimaryPart or npc:FindFirstChild("Head") or npc:FindFirstChild("HumanoidRootPart")
            if attachPart then
                prompt.Parent = attachPart
            else
                prompt.Parent = npc
            end
        end
    end
end

for _, obj in ipairs(Workspace:GetDescendants()) do
    setupNPC(obj)
end

Workspace.DescendantAdded:Connect(function(descendant)
    setupNPC(descendant)
end)

