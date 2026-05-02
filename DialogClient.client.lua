local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")
local ProximityPromptService = game:GetService("ProximityPromptService")

local DialogData = require(ReplicatedStorage:WaitForChild("DialogData") :: any)
local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local dialogUI = playerGui:WaitForChild("DialogUI")
local mainFrame = dialogUI:WaitForChild("MainFrame")
local dialogText = mainFrame:WaitForChild("DialogText")
local nameLabel = mainFrame:WaitForChild("NPCName")
local choicesFrame = mainFrame:WaitForChild("ChoicesFrame")

local currentNPC = nil
local currentDialogTree = nil
local typewriting = false
local typewriteRoutine = nil

local function clearChoices()
    for _, child in ipairs(choicesFrame:GetChildren()) do
        if child:IsA("TextButton") then
            child:Destroy()
        end
    end
end

local function endDialog()
    currentNPC = nil
    currentDialogTree = nil

    local tween = TweenService:Create(mainFrame, TweenInfo.new(0.3, Enum.EasingStyle.Back, Enum.EasingDirection.In), {Position = UDim2.new(0.15, 0, 1.2, 0)})
    tween:Play()
    tween.Completed:Wait()
    dialogUI.Enabled = false
end

local function typeText(text)
    typewriting = true
    dialogText.Text = ""
    for i = 1, #text do
        if not typewriting then break end
        dialogText.Text = string.sub(text, 1, i)
        task.wait(0.015)
    end
    dialogText.Text = text
    typewriting = false
end

local function displayNode(nodeId)
    if nodeId == "END" then
        endDialog()
        return
    end

    local node = currentDialogTree.Nodes[nodeId]
    if not node then
        warn("Node not found: " .. tostring(nodeId))
        endDialog()
        return
    end

    clearChoices()

    if typewriteRoutine then
        task.cancel(typewriteRoutine)
    end
    typewriteRoutine = task.spawn(function()
        typeText(node.Text)
    end)

    for i, choice in ipairs(node.Choices) do
        local btn = Instance.new("TextButton")

        btn.Size = UDim2.new(1 / #node.Choices, -10, 0, 50) 
        btn.BackgroundColor3 = Color3.fromRGB(40, 40, 50)
        btn.TextColor3 = Color3.fromRGB(255, 255, 255)
        btn.Text = choice.Text
        btn.Font = Enum.Font.GothamMedium
        btn.TextScaled = true 

        btn.TextWrapped = true
        btn.TextXAlignment = Enum.TextXAlignment.Center
        btn.LayoutOrder = i
        btn.AutoButtonColor = true

        local textPadding = Instance.new("UIPadding")
        textPadding.PaddingTop = UDim.new(0, 10)
        textPadding.PaddingBottom = UDim.new(0, 10)
        textPadding.PaddingLeft = UDim.new(0, 15)
        textPadding.PaddingRight = UDim.new(0, 15)
        textPadding.Parent = btn

        local btnCorner = Instance.new("UICorner")
        btnCorner.CornerRadius = UDim.new(1, 0) 

        btnCorner.Parent = btn

        local btnStroke = Instance.new("UIStroke")
        btnStroke.Color = Color3.fromRGB(80, 80, 100)
        btnStroke.Thickness = 1
        btnStroke.ApplyStrokeMode = Enum.ApplyStrokeMode.Border
        btnStroke.Parent = btn

        btn.Parent = choicesFrame

        btn.MouseButton1Click:Connect(function()
            if typewriting then
                typewriting = false
                dialogText.Text = node.Text
                return
            end
            if choice.Action then
                local remote = ReplicatedStorage:FindFirstChild("DialogEvents") and ReplicatedStorage.DialogEvents:FindFirstChild("DialogAction")
                if remote then
                    remote:FireServer(currentNPC, choice.Action)
                end
            end
            displayNode(choice.NextNode)
        end)
    end
end

local function startDialog(npcModel)
    local dialogId = npcModel:GetAttribute("DialogID")
    if not dialogId or not DialogData[dialogId] then
        warn("No valid dialog data for this NPC")
        return
    end

    currentNPC = npcModel
    currentDialogTree = DialogData[dialogId]
    nameLabel.Text = npcModel.Name
    dialogUI.Enabled = true

    mainFrame.Position = UDim2.new(0.15, 0, 1.2, 0)
    TweenService:Create(mainFrame, TweenInfo.new(0.4, Enum.EasingStyle.Back, Enum.EasingDirection.Out), {Position = UDim2.new(0.15, 0, 0.5, 0)}):Play()

    local startNodeId = type(currentDialogTree.startNode) == "function" and currentDialogTree.startNode(player) or currentDialogTree.startNode
    displayNode(startNodeId)
end

ProximityPromptService.PromptTriggered:Connect(function(prompt, playerWhoTriggered)
    if playerWhoTriggered == player then
        local npc = prompt:FindFirstAncestorWhichIsA("Model")
        if npc and npc:GetAttribute("DialogID") then
            startDialog(npc)
        end
    end
end)

local questTracker = playerGui:WaitForChild("QuestTracker")
local questFrame = questTracker:WaitForChild("QuestFrame")
local questProgress = questFrame:WaitForChild("Progress")
questTracker.Enabled = player:GetAttribute("Quest_Noob_Status") == "Active"

local balanceGui = playerGui:WaitForChild("BalanceUI")
local balanceFrame = balanceGui:WaitForChild("BalanceFrame")
local balanceLabel = balanceFrame:WaitForChild("BalanceLabel")

task.spawn(function()
    local leaderstats = player:WaitForChild("leaderstats", 10)
    if leaderstats then
        local coins = leaderstats:WaitForChild("Coins", 5)
        if coins then
            balanceLabel.Text = "COINS: " .. tostring(coins.Value)
            coins.Changed:Connect(function(val)
                balanceLabel.Text = "COINS: " .. tostring(val)

                local tween = TweenService:Create(balanceLabel, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {TextSize = 40})
                tween:Play()
                tween.Completed:Wait()
                TweenService:Create(balanceLabel, TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.In), {TextSize = 30}):Play()
            end)
        end
    end
end)

task.spawn(function()
    local dialogEvents = ReplicatedStorage:WaitForChild("DialogEvents", 10)
    if dialogEvents then
        local questRemote = dialogEvents:WaitForChild("QuestUpdate", 5)
        if questRemote then
            questRemote.OnClientEvent:Connect(function(action, data)
                if action == "Start" then
                    questTracker.Enabled = true
                    questProgress.Text = "0 / 5 Collected"
                    questProgress.TextColor3 = Color3.fromRGB(255, 255, 255)
                elseif action == "Update" then
                    questProgress.Text = tostring(data) .. " / 5 Collected"
                    if data >= 5 then
                        questProgress.Text = "Return to Noob!"
                        questProgress.TextColor3 = Color3.fromRGB(100, 255, 100)
                    end
                elseif action == "Complete" then
                    questTracker.Enabled = false
                end
            end)
        end
    end
end)

