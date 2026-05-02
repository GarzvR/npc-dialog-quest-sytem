local DialogData = {}


DialogData.Blacksmith = {
    startNode = "Greeting",
    Nodes = {
        Greeting = {
            Text = "Ah, welcome! Need some weapons forged, or just looking around?",
            Choices = {
                { Text = "I need a sword.", NextNode = "WeaponChoice" },
                { Text = "Just looking.", NextNode = "Goodbye" },
                { Text = "Who are you?", NextNode = "AboutMe" }
            }
        },
        WeaponChoice = {
            Text = "I can make you an Iron Sword for 100 gold. Interested?",
            Choices = {
                { Text = "Yes, please. (Give 100 gold)", NextNode = "BuySword", Action = "GiveIronSword" },
                { Text = "Maybe later.", NextNode = "Greeting" }
            }
        },
        BuySword = {
            Text = "Here you go! Don't swing it around here.",
            Choices = {
                { Text = "Thanks!", NextNode = "END" }
            }
        },
        AboutMe = {
            Text = "I'm the finest blacksmith in this village. Though, I'm the ONLY blacksmith...",
            Choices = {
                { Text = "Make sense.", NextNode = "Greeting" }
            }
        },
        Goodbye = {
            Text = "Suit yourself. Come back when you have coin.",
            Choices = {
                { Text = "Bye.", NextNode = "END" }
            }
        }
    }
}

DialogData.Noob = {
    startNode = function(player)
        local status = player:GetAttribute("Quest_Noob_Status")
        if status == "Completed" then
            return "QuestDone"
        elseif status == "Active" then
            local coins = player:GetAttribute("Quest_Noob_Coins") or 0
            if coins >= 5 then
                return "QuestTurnIn"
            else
                return "QuestInProgress"
            end
        else
            return "Greeting"
        end
    end,
    Nodes = {
        Greeting = {
            Text = "Oof! Hello there, are you new here too?",
            Choices = {
                { Text = "Yes, I am.", NextNode = "Newbie" },
                { Text = "What is this place?", NextNode = "Info" }
            }
        },
        Newbie = {
            Text = "Awesome! We can be Noob buddies. Hey, I lost some of my studs around here. Can you help me find 5 of them?",
            Choices = {
                { Text = "Sure, I'll find them!", NextNode = "AcceptQuest", Action = "StartCoinQuest" },
                { Text = "Maybe later.", NextNode = "END" }
            }
        },
        Info = {
            Text = "I have no idea! I just spawned here 5 minutes ago and everything is made of plastic.",
            Choices = {
                { Text = "Makes sense. See ya.", NextNode = "END" }
            }
        },
        AcceptQuest = {
            Text = "Thank you! I think they scattered around me. Good luck!",
            Choices = {
                { Text = "On my way!", NextNode = "END" }
            }
        },
        QuestInProgress = {
            Text = "Have you found my 5 studs yet? I really need them!",
            Choices = {
                { Text = "Still looking.", NextNode = "END" }
            }
        },
        QuestTurnIn = {
            Text = "Wow, you found all 5 studs! You are the best Noob buddy ever!",
            Choices = {
                { Text = "No problem!", NextNode = "END", Action = "CompleteCoinQuest" }
            }
        },
        QuestDone = {
            Text = "Thanks again for finding my studs earlier. Stay safe out there!",
            Choices = {
                { Text = "You too!", NextNode = "END" }
            }
        }
    }
}

return DialogData
