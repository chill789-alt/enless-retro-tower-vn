--[[
    SHITTY X - PRO MACRO (GIST EDITION)
    Tính năng: Auto Upgrade, Danh sách tháp thời gian thực, Chống lệch UID
]]

local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")
local LP = Players.LocalPlayer

-- Khởi tạo UI và ByteNet
local library = loadstring(game:HttpGet('https://raw.githubusercontent.com/ovoch228/depthsoimgui/refs/heads/main/library'))()
local teamwork = RS:WaitForChild("Teawork")
local bytenet = require(teamwork.Shared.Services.ByteNetworking)

local State = {
    Status = "IDLE",
    Timer = 0,
    Wave = 1,
    TowerMapping = {}, 
    AutoUpgrade = false,
    CurrentTowerCount = 0,
    MacroFolder = "ShittyX_Macros",
    Buffer = {}
}

if not isfolder(State.MacroFolder) then makefolder(State.MacroFolder) end

-- Timer Heartbeat
RunService.Heartbeat:Connect(function(dt)
    if State.Status == "RECORDING" or State.Status == "PLAYING" then
        local ts = RS:WaitForChild("RoundInfo"):GetAttribute("Timescale") or 1
        State.Timer = State.Timer + (dt * ts)
    end
end)

-- Vòng lặp Tự động nâng cấp (1.5 giây/lần để tránh lag)
task.spawn(function()
    while task.wait(1.5) do
        if State.AutoUpgrade then
            for _, data in pairs(State.TowerMapping) do
                if data.UID then bytenet.Towers.UpgradeTower.invoke(data.UID) end
            end
        end
    end
end)

-- Giao diện UI
local win = library:CreateWindow({ Title = "SHITTY X PRO - GIST", Size = UDim2.new(0, 420, 0, 580) })
local mainTab = win:CreateTab({ Name = "Điều Khiển" })
local listTab = win:CreateTab({ Name = "Danh Sách Tháp" })

local towerConsole = listTab:Console({ ReadOnly = true, Fill = true })
local timerLbl = mainTab:Label({ Text = "Timer: 0.0s | Wave: 1" })
local statusLbl = mainTab:Label({ Text = "Trạng thái: SẴN SÀNG" })

task.spawn(function()
    while task.wait(0.5) do
        timerLbl:SetText(string.format("Timer: %.1fs | Wave: %d", State.Timer, RS.RoundInfo:GetAttribute("Wave") or 1))
        statusLbl:SetText("Trạng thái: " .. State.Status)
        local txt = "--- DANH SÁCH THÁP ---\n"
        for idx, d in pairs(State.TowerMapping) do
            txt = txt .. string.format("[%s] %s | UID: %s...\n", idx, d.Name, tostring(d.UID):sub(1,8))
        end
        towerConsole:SetText(txt)
    end
end)

mainTab:Checkbox({ Label = "Tự Động Nâng Cấp", Default = false, Callback = function(v) State.AutoUpgrade = v end })

mainTab:Button({
    Text = "BẮT ĐẦU GHI",
    Callback = function()
        State.Timer, State.CurrentTowerCount, State.TowerMapping = 0, 0, {}
        State.Buffer = { "-- Shitty X Pro Gist", "local api = ...", "" }
        State.Status = "RECORDING"
    end
})

mainTab:Button({
    Text = "LƯU MACRO",
    Callback = function()
        if State.Status == "RECORDING" then
            writefile(State.MacroFolder.."/Macro_Gist.txt", table.concat(State.Buffer, "\n"))
            State.Status = "IDLE"
        end
    end
})

-- Hook PlaceTower
local oldPlace = bytenet.Towers.PlaceTower.invoke
bytenet.Towers.PlaceTower.invoke = function(data)
    local res = oldPlace(data)
    if not checkcaller() and State.Status == "RECORDING" then
        State.CurrentTowerCount = State.CurrentTowerCount + 1
        State.TowerMapping[tostring(State.CurrentTowerCount)] = { UID = res, Name = data.TowerID }
        table.insert(State.Buffer, string.format("api:Place('%s', %s, %d, %.2f, %d)", data.TowerID, "Vector3.new("..tostring(data.Position)..")", State.CurrentTowerCount, State.Timer, RS.RoundInfo:GetAttribute("Wave") or 1))
    end
    return res
end

print("Đã tải Shitty X Pro từ Gist!")
