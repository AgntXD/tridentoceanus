local function log(msg)
    print("[TRIDENT] " .. msg)
end

local function getRoot()
    local char = Players.LocalPlayer.Character
    return char and char:FindFirstChild("HumanoidRootPart")
end

local function getPromptPosition(prompt)
    local parent = prompt.Parent
    if parent:IsA("BasePart") then
        return parent.Position
    elseif parent:IsA("Attachment") then
        return parent.WorldPosition
    elseif parent:IsA("Model") then
        -- Fallback to model primary part or center
        if parent.PrimaryPart then
            return parent.PrimaryPart.Position
        end
        return parent:GetModelCFrame().Position
    else
        return prompt.WorldCFrame.Position
    end
end

local function findNearestPrompt(rootPos, maxDist)
    local nearest = nil
    local minDist = maxDist
    
    for _, obj in pairs(Workspace:GetDescendants()) do
        if obj:IsA("ProximityPrompt") and obj.Enabled then
            local pos = getPromptPosition(obj)
            local dist = (rootPos - pos).Magnitude
            if dist < minDist then
                minDist = dist
                nearest = obj
            end
        end
    end
    return nearest, minDist
end

local function collectSingleTrinket()
    local trinketsFolder = Workspace:FindFirstChild("Trinkets")
    if not trinketsFolder then 
        log("Trinkets folder missing")
        return false 
    end

    for _, spawner in pairs(trinketsFolder:GetChildren()) do
        if not isCollecting then return false end
        
        local spawnedFlag = spawner:FindFirstChild("Spawned")
        if spawnedFlag then
            log("Active Spawner Found: " .. spawner.Name)
            
            local root = getRoot()
            if root then
                local targetPos = spawner.Position
                
                local cframeVal = spawner:FindFirstChild("CFrame")
                if cframeVal and cframeVal:IsA("CFrameValue") then
                    targetPos = cframeVal.Value.Position
                elseif spawner:IsA("BasePart") then
                     targetPos = spawner.CFrame.Position
                end

                log("Teleporting to spawner...")
                root.CFrame = CFrame.new(targetPos + Vector3.new(0, 2, 0))
                task.wait(0.5) 
                
                local prompt, dist = findNearestPrompt(root.Position, 15)
                
                if prompt then
                    local promptPos = getPromptPosition(prompt)
                    
                    -- Update debug line
                    debugLine.Size = Vector3.new(0.2, 0.2, dist)
                    debugLine.CFrame = CFrame.new(root.Position, promptPos) * CFrame.new(0, 0, -dist/2)
                    
                    log("Found NEAREST prompt: " .. prompt.Parent.Name .. " (Dist: " .. math.floor(dist) .. ")")
                    
                    pcall(function()
                        fireproximityprompt(prompt)
                    end)
                    
                    task.wait(1.5)
                    return true
                else
                    log("No nearby prompt found after teleport.")
                    debugLine.Size = Vector3.new(0,0,0)
                end
            else
                log("Root part missing")
            end
        end
    end
    return false
end

local function automationLoop()
    while isCollecting do
        local found = collectSingleTrinket()
        if not found then
            task.wait(1)
        end
    end
end
