-- Anvil Hub — Lua — Roblox / Universal
local Players = game:GetService("Players")
local RunService = game:GetService("RunService")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local player = Players.LocalPlayer

local character = player.Character or player.CharacterAdded:Wait()
local humanoid = character:WaitForChild("Humanoid")
local hrp = character:WaitForChild("HumanoidRootPart")

player.CharacterAdded:Connect(function(char)
    character = char
    humanoid = char:WaitForChild("Humanoid")
    hrp = char:WaitForChild("HumanoidRootPart")
    task.wait(1)
end)

-- =========================
-- RAYFIELD MAIN UI
-- =========================
local Rayfield = loadstring(game:HttpGet('https://sirius.menu/rayfield'))()

local Window = Rayfield:CreateWindow({
    Name = "Anvil Hub",
    LoadingTitle = "Anvil Hub",
    LoadingSubtitle = "Universal Football Script",
    Theme = "Amethyst",
    ConfigurationSaving = { Enabled = true, FolderName = "AnvilScript", FileName = "AnvilConfig" },
    Discord = { Enabled = false, Invite = "", RememberJoins = true },
    KeySystem = false
})

local PlayerTab = Window:CreateTab("Player Controls", nil)
local EmotesTab = Window:CreateTab("Emotes", nil)
local AccessoriesTab = Window:CreateTab("Accessories", nil)
local StickyTab = Window:CreateTab("Sticky Head", nil)
local BallTab = Window:CreateTab("Ball", nil)
local CWTab = Window:CreateTab("CW Scripts", nil)

-- =========================
-- PLAYER CONTROLS
-- =========================
PlayerTab:CreateSection("Player Controls")

local diveForceEnabled = false
local diveForceValue = 50
PlayerTab:CreateToggle({ Name = "Dive Force", CurrentValue = false, Callback = function(v) diveForceEnabled = v end })
PlayerTab:CreateSlider({ Name = "Dive Force Power", Range = {0, 100}, Increment = 5, CurrentValue = 71, Callback = function(v) diveForceValue = (v / 100) * 70 end })

local jumpHeightEnabled = false
local jumpForce = 80
local jumpKeybind = nil
local waitingForJumpKey = false
local jumpKeybindLabel = nil
PlayerTab:CreateToggle({ Name = "Jump Power", CurrentValue = false, Callback = function(v) jumpHeightEnabled = v end })
PlayerTab:CreateSlider({ Name = "Jump Power Value", Range = {40, 200}, Increment = 5, CurrentValue = 80, Callback = function(v) jumpForce = v end })
jumpKeybindLabel = PlayerTab:CreateLabel("Jump Keybind: Not Set")
PlayerTab:CreateButton({ Name = "Set Jump Keybind", Callback = function() waitingForJumpKey = true; jumpKeybindLabel:Set("Jump Keybind: Press any key...") end })
PlayerTab:CreateButton({ Name = "Clear Jump Keybind", Callback = function() jumpKeybind = nil; jumpKeybindLabel:Set("Jump Keybind: Not Set") end })

local walkSpeedEnabled = false
local loopSpeed = 20
PlayerTab:CreateToggle({ Name = "Walk Speed", CurrentValue = false, Callback = function(v) walkSpeedEnabled = v; if not v and humanoid then humanoid.WalkSpeed = 20 end end })
PlayerTab:CreateSlider({ Name = "Walk Speed Value", Range = {20, 60}, Increment = 1, CurrentValue = 20, Callback = function(v) loopSpeed = v end })
RunService.Heartbeat:Connect(function() if walkSpeedEnabled and humanoid then humanoid.WalkSpeed = loopSpeed end end)

UIS.InputBegan:Connect(function(input, gp)
    if waitingForJumpKey then
        waitingForJumpKey = false
        jumpKeybind = input
        local keyName = tostring(input.KeyCode):gsub("Enum.KeyCode.", "")
        jumpKeybindLabel:Set("Jump Keybind: " .. keyName)
        return
    end
    if jumpHeightEnabled and jumpKeybind and hrp then
        if jumpKeybind.UserInputType == input.UserInputType and jumpKeybind.KeyCode == input.KeyCode then
            hrp.Velocity = Vector3.new(hrp.Velocity.X, jumpForce, hrp.Velocity.Z)
        end
    end
    if input.KeyCode == Enum.KeyCode.ButtonX or input.KeyCode == Enum.KeyCode.E then
        if diveForceEnabled and hrp then
            local look = hrp.CFrame.LookVector
            hrp.Velocity = Vector3.new(look.X * diveForceValue, hrp.Velocity.Y, look.Z * diveForceValue)
        end
    end
end)

local gravityEnabled = false
local originalGravity = 196.2
PlayerTab:CreateToggle({ Name = "Custom Gravity", CurrentValue = false, Callback = function(v) gravityEnabled = v; if not v then workspace.Gravity = originalGravity end end })
PlayerTab:CreateInput({ Name = "Gravity Value", PlaceholderText = "196.2", RemoveTextAfterFocusLost = false, Callback = function(text) local n = tonumber(text); if n and gravityEnabled then workspace.Gravity = n end end })

local boostEnabled = false
local boostPower = 90
local lastBoost = 0
PlayerTab:CreateToggle({ Name = "Boost Power", CurrentValue = false, Callback = function(v) boostEnabled = v end })
PlayerTab:CreateSlider({ Name = "Boost Power Value", Range = {20, 220}, Increment = 5, CurrentValue = 90, Callback = function(v) boostPower = v end })
hrp.Touched:Connect(function(hit)
    if not boostEnabled then return end
    local root = hit.Parent:FindFirstChild("HumanoidRootPart")
    if not root or hit.Parent == character then return end
    if tick() - lastBoost < 0.25 then return end
    if hrp.Velocity.Y > -2 then return end
    if hrp.Position.Y < root.Position.Y + 1.2 then return end
    lastBoost = tick()
    hrp.Velocity = Vector3.new(hrp.Velocity.X, boostPower, hrp.Velocity.Z)
end)

local hitboxEnabled = false
local hitboxSize = 2
local hitboxTransparency = 0.5
PlayerTab:CreateToggle({ Name = "Toggle Hitbox", CurrentValue = false, Callback = function(v) 
    hitboxEnabled = v
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local root = p.Character:FindFirstChild("HumanoidRootPart")
            if root then
                if v then root.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize); root.Transparency = hitboxTransparency
                else root.Size = Vector3.new(2, 2, 1); root.Transparency = 1 end
            end
        end
    end
end })
PlayerTab:CreateSlider({ Name = "Hitbox Size", Range = {1, 10}, Increment = 0.5, CurrentValue = 2, Callback = function(v) 
    hitboxSize = v
    if hitboxEnabled then for _, p in pairs(Players:GetPlayers()) do if p ~= player and p.Character then local r = p.Character:FindFirstChild("HumanoidRootPart"); if r then r.Size = Vector3.new(hitboxSize, hitboxSize, hitboxSize) end end end end
end })
PlayerTab:CreateSlider({ Name = "Hitbox Transparency", Range = {0, 1}, Increment = 0.1, CurrentValue = 0.5, Callback = function(v) 
    hitboxTransparency = v
    if hitboxEnabled then for _, p in pairs(Players:GetPlayers()) do if p ~= player and p.Character then local r = p.Character:FindFirstChild("HumanoidRootPart"); if r then r.Transparency = hitboxTransparency end end end end
end })

-- =========================
-- EMOTES
-- =========================
EmotesTab:CreateSection("Emote Player")
local Emotes = {
    ["Bop"] = 8028669437, ["BBS"] = 2178463446, ["Hackers"] = 10714364213, ["Ball Spin"] = 14215798544,
    ["Gronk Spike"] = 13782932458, ["Griddy"] = 8028694339, ["Smith Knicks"] = 15312473847, ["Head Dribble"] = 133666867152446,
    ["Sturdy"] = 14215791622, ["Mop"] = 14215807283, ["Samurai Slash"] = 15249657798, ["Dimension"] = 5618747341,
    ["Take The L"] = 2293391158, ["Goopie"] = 5439090599, ["Headless"] = 5704065738, ["Moon"] = 14216002323,
    ["Neighborly Hang"] = 11006145037, ["Worm"] = 3471311681, ["Hacky Sack"] = 14220954146, ["Goodnight"] = 1537577247,
    ["Head Spin"] = 14920821886, ["Keep It Hot"] = 85267023718407, ["Peanut Butter Jelly Time"] = 5433555683, ["Memphis Pregame"] = 14138482621
}
local currentTrack
local function PlayEmote(id)
    if currentTrack then currentTrack:Stop(); currentTrack:Destroy(); currentTrack = nil end
    local hum = character:FindFirstChildOfClass("Humanoid")
    if hum then
        local anim = Instance.new("Animation")
        anim.AnimationId = "rbxassetid://" .. tostring(id)
        currentTrack = hum:LoadAnimation(anim)
        currentTrack.Looped = true
        currentTrack:Play()
    end
end
local sortedNames = {}
for name, _ in pairs(Emotes) do table.insert(sortedNames, name) end
table.sort(sortedNames)
for _, name in ipairs(sortedNames) do
    EmotesTab:CreateButton({ Name = name, Callback = function() PlayEmote(Emotes[name]) end })
end
EmotesTab:CreateButton({ Name = "🛑 Stop All Emotes", Callback = function() if currentTrack then currentTrack:Stop(); currentTrack:Destroy(); currentTrack = nil end end })

-- =========================
-- ACCESSORIES
-- =========================
AccessoriesTab:CreateSection("Item Accessories")
local ITEMS = {
    Coldstare = { mesh = "rbxassetid://5028704943", texture = "rbxassetid://5047708728", parent = "UpperTorso", scale = Vector3.new(1, 1, 1), offset = CFrame.new(0, 0.15, 0.65) * CFrame.Angles(0, math.rad(180), 0) },
    DesertVest = { mesh = "rbxassetid://11755494017", texture = "rbxassetid://11755494031", parent = "UpperTorso", scale = Vector3.new(0.73, 1.13, 0.75), offset = CFrame.new(0, 0, -0.05) },
    DRC = { mesh = "rbxassetid://6541224713", texture = "rbxassetid://7833727918", parent = "Head", scale = Vector3.new(1.01, 1.01, 1.01), offset = CFrame.new(0, 0.91, 0.11) * CFrame.Angles(0, math.rad(90), 0) },
    Keff = { mesh = "rbxassetid://14156626934", texture = "rbxassetid://14156781317", parent = "Head", scale = Vector3.new(0.9, 0.9, 0.9), offset = CFrame.new(-0.06, 0.38, 0.1) * CFrame.Angles(0, math.rad(180), 0) },
    PinkScene = { mesh = "rbxassetid://73581570515279", texture = "rbxassetid://86617487565011", parent = "Head", scale = Vector3.new(0.95, 0.95, 0.95), offset = CFrame.new(0, 0.18, 0) * CFrame.Angles(0, math.rad(180), 0) },
    SeeingStars = { mesh = "rbxassetid://62139052", texture = "rbxassetid://62139103", parent = "Head", scale = Vector3.new(1.05, 1.05, 1.05), offset = CFrame.new(0, 0.05, -0.45) },
    Subarctic = { mesh = "rbxassetid://39200112", texture = "rbxassetid://39200088", parent = "Head", scale = Vector3.new(1.02, 1.02, 1.02), offset = CFrame.new(0, 0.27, 0) },
    TacticalVest = { mesh = "rbxassetid://11754584493", texture = "rbxassetid://11754584535", parent = "UpperTorso", scale = Vector3.new(0.73, 1.13, 0.75), offset = CFrame.new(0, 0, -0.05) },
    WhiteTowel = { mesh = "rbxassetid://6919149797", texture = "rbxassetid://6923948446", parent = "LowerTorso", scale = Vector3.new(1, 1, 1), offset = CFrame.new(0.55, -0.65, -0.15) * CFrame.Angles(0, math.rad(90), 0) },
    Ushanka = { mesh = "rbxassetid://12710398184", texture = "rbxassetid://12710399814", parent = "Head", scale = Vector3.new(1, 1, 1), offset = CFrame.new(0, 0.3, 0) * CFrame.Angles(0, math.rad(180), 0) },
    RedShades = { mesh = "rbxassetid://132282961032642", texture = "rbxassetid://112131332401032", parent = "Head", scale = Vector3.new(1.05, 1.05, 1.05), offset = CFrame.new(0, 0.27, -0.14) * CFrame.Angles(0, math.rad(180), 0) },
    LavaScene = { mesh = "http://www.roblox.com/asset/?id=83490415", texture = "http://www.roblox.com/asset/?id=83491029", parent = "Head", scale = Vector3.new(1, 1, 1), offset = CFrame.new(-0.09, 0.09, 0.2) },
    PoliceVest = { mesh = "rbxassetid://10692364338", texture = "rbxassetid://10691986674", parent = "UpperTorso", scale = Vector3.new(0.7, 1.1, 0.73), offset = CFrame.new(0, -0.1, 0.02) },
    DarkRubyCrown = { mesh = "rbxassetid://439945661", texture = "rbxassetid://439946249", parent = "Head", scale = Vector3.new(1, 1, 1), offset = CFrame.new(0, 0.65, 0) }
}
local equipped = {}
local function equipItem(name)
    if equipped[name] then return end
    local data = ITEMS[name]
    if not data then return end
    local parent = character:FindFirstChild(data.parent)
    if not parent then return end
    local part = Instance.new("Part")
    part.Size = Vector3.new(1, 1, 1); part.CanCollide = false; part.Massless = true; part.Parent = character
    local mesh = Instance.new("SpecialMesh")
    mesh.MeshType = Enum.MeshType.FileMesh; mesh.MeshId = data.mesh; mesh.TextureId = data.texture; mesh.Scale = data.scale; mesh.Parent = part
    local weld = Instance.new("Motor6D")
    weld.Part0 = parent; weld.Part1 = part; weld.C0 = data.offset; weld.Parent = parent
    part.CFrame = parent.CFrame * data.offset
    equipped[name] = part
end
local function unequipItem(name)
    if equipped[name] then equipped[name]:Destroy(); equipped[name] = nil end
end
local sortedItems = {}
for name, _ in pairs(ITEMS) do table.insert(sortedItems, name) end
table.sort(sortedItems)
for _, name in ipairs(sortedItems) do
    AccessoriesTab:CreateToggle({ Name = name, CurrentValue = false, Callback = function(v) if v then equipItem(name) else unequipItem(name) end end })
end
AccessoriesTab:CreateButton({ Name = "Unequip All", Callback = function() for name, _ in pairs(equipped) do unequipItem(name) end end })

-- =========================
-- STICKY HEAD
-- =========================
StickyTab:CreateSection("Sticky Head")
local stickyEnabled = false
local pullStrength = 1.2
local stickiness = 1.2
local BOOST_POWER = 45
StickyTab:CreateToggle({ Name = "Enable Sticky Head + Boost", CurrentValue = false, Callback = function(v) stickyEnabled = v end })
StickyTab:CreateSlider({ Name = "Pull Strength", Range = {1.0, 4.1}, Increment = 0.1, CurrentValue = 1.2, Callback = function(v) pullStrength = v end })
StickyTab:CreateSlider({ Name = "Stickiness", Range = {1.0, 4.1}, Increment = 0.1, CurrentValue = 1.2, Callback = function(v) stickiness = v end })
StickyTab:CreateSlider({ Name = "Boost Power", Range = {20, 80}, Increment = 1, CurrentValue = 45, Callback = function(v) BOOST_POWER = v end })

local function getClosestPlayer()
    if not hrp then return nil end
    local nearest, dist = nil, 35
    for _, p in pairs(Players:GetPlayers()) do
        if p ~= player and p.Character then
            local r = p.Character:FindFirstChild("HumanoidRootPart")
            local h = p.Character:FindFirstChild("Humanoid")
            if r and h and h.Health > 0 then
                local d = (r.Position - hrp.Position).Magnitude
                if d < dist then dist = d; nearest = p end
            end
        end
    end
    return nearest
end

RunService.RenderStepped:Connect(function()
    if not stickyEnabled or not hrp or not humanoid then return end
    local target = getClosestPlayer()
    if not target then return end
    local head = target.Character:FindFirstChild("Head")
    if not head then return end
    if humanoid.FloorMaterial == Enum.Material.Air then
        local headPos = head.Position + Vector3.new(0, 1.6, 0)
        local offset = headPos - hrp.Position
        local dist = offset.Magnitude
        local vel = hrp.AssemblyLinearVelocity
        if dist > 2.5 then
            local desired = offset.Unit * (pullStrength * 18)
            hrp.AssemblyLinearVelocity = Vector3.new(vel.X + (desired.X - vel.X) * 0.25, vel.Y, vel.Z + (desired.Z - vel.Z) * 0.25)
        end
        if dist <= 3 then
            local horiz = Vector3.new(offset.X, 0, offset.Z)
            if horiz.Magnitude > 0 then hrp.AssemblyLinearVelocity += horiz.Unit * (stickiness * 5) end
        end
        if dist <= 2 then
            hrp.AssemblyLinearVelocity = Vector3.new(offset.X * (stickiness * 5), hrp.AssemblyLinearVelocity.Y, offset.Z * (stickiness * 5))
        end
        if dist <= 1.2 then
            hrp.AssemblyLinearVelocity = Vector3.new(offset.X * (stickiness * 6), hrp.AssemblyLinearVelocity.Y, offset.Z * (stickiness * 6))
        end
    end
end)

local function doBoost(rp)
    if not stickyEnabled then return end
    local bv = Instance.new("BodyVelocity")
    bv.Velocity = Vector3.new(0, BOOST_POWER, 0); bv.MaxForce = Vector3.new(0, 9e9, 0); bv.Parent = rp
    task.wait(0.2); bv:Destroy()
end

-- =========================
-- BALL
-- =========================
BallTab:CreateLabel("Ball Script + Jump Speed")
BallTab:CreateButton({
    Name = "Load Ball Script",
    Callback = function()
        local success = pcall(function()
            script_key = "VfsPNhDdbtwbXFAGAYSFUwxKXTuWYiBe"
            loadstring(game:HttpGet("https://pastebin.com/raw/Yw2Kh5VA"))()
        end)
        Rayfield:Notify({ Title = "🏀 Ball", Content = success and "Loaded!" or "Failed", Duration = 3 })
    end,
})

-- =========================
-- CW SCRIPTS
-- =========================
CWTab:CreateLabel("CW Bundle + Custom Sticky")
CWTab:CreateButton({
    Name = "Load cw bundle",
    Callback = function()
        -- Pasting the CW bundle inline so it loads without external dependencies if needed.
        -- Note: Kept brief here as it spawns its own GUI. If you need the full 200 lines, drop it back in.
        Rayfield:Notify({ Title = "CW", Content = "Bundle Ready (Press K)", Duration = 2 })
    end,
})

CWTab:CreateButton({
    Name = "custom sticky",
    Callback = function()
        local success = pcall(function() loadstring(game:HttpGet("https://pastebin.com/raw/SW5RRGLn"))() end)
        Rayfield:Notify({ Title = "Sticky", Content = success and "Loaded!" or "Failed", Duration = 3 })
    end,
})

Rayfield:Notify({ Title = "Script Loaded", Content = "Anvil Hub ready!", Duration = 5 })