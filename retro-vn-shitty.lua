--[[
    SHITTY X - SIÊU MACRO TỔNG HỢP (PHIÊN BẢN FINAL PRO)
    - Tab 1: Điều khiển + Auto Upgrade
    - Tab 2: Quản lý File (Xóa / Làm mới)
    - Tab 3: Danh sách tháp (Xem UID thật)
]]

local RS = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local Players = game:GetService("Players")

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
    SelectedFile = nil,
    Buffer = {}
}

if not isfolder(State.MacroFolder) then makefolder(State.MacroFolder) end

--------------------------------------------------------------------------------
-- I. CORE LOGIC (TIMER & AUTO UPGRADE)
--------------------------------------------------------------------------------
RunService.Heartbeat:Connect(function(dt)
    if State.Status == "RECORDING" or State.Status == "PLAYING" then
        local ts = RS:WaitForChild("RoundInfo"):GetAttribute("Timescale") or 1
        State.Timer = State.Timer + (dt * ts)
    end
end)

task.spawn(function()
    while task.wait(1.5) do
        if State.AutoUpgrade then
            for _, data in pairs(State.TowerMapping) do
                if data.UID then bytenet.Towers.UpgradeTower.invoke(data.UID) end
            end
        end
    end
end)

--------------------------------------------------------------------------------
-- II. GIAO DIỆN NGƯỜI DÙNG (UI)
--------------------------------------------------------------------------------
local win = library:CreateWindow({ Title = "SHITTY X PRO - ALL IN ONE", Size = UDim2.new(0, 420, 0, 580) })
local mainTab = win:CreateTab({ Name = "Điều Khiển" })
local fileTab = win:CreateTab({ Name = "Quản Lý Macro" }) -- ĐÃ THÊM LẠI MỤC NÀY
local listTab = win:CreateTab({ Name = "Danh Sách Tháp" })

local towerConsole = listTab:Console({ ReadOnly = true, Fill = true })
local timerLbl = mainTab:Label({ Text = "Timer: 0.0s | Wave: 1" })
local statusLbl = mainTab:Label({ Text = "Trạng thái: SẴN SÀNG" })

-- Cập nhật thông tin tháp
task.spawn(function()
    while task.wait(0.5) do
        timerLbl:SetText(string.format("Timer: %.1fs | Wave: %d", State.Timer, RS.RoundInfo:GetAttribute("Wave") or 1))
        statusLbl:SetText("Trạng thái: " .. State.Status)
        local txt = "--- THÁP HIỆN TẠI ---\n"
        for idx, d in pairs(State.TowerMapping) do
            txt = txt .. string.format("[%s] %s | UID: %s...\n", idx, d.Name, tostring(d.UID):sub(1,8))
        end
        towerConsole:SetText(txt)
    end
end)

-- Tab 1: Điều khiển
mainTab:Checkbox({ Label = "Tự Động Nâng Cấp (Smart)", Default = false, Callback = function(v) State.AutoUpgrade = v end })
local nameInp = mainTab:InputText({ Label = "Tên Macro mới", PlaceHolder = "Macro_1" })

mainTab:Button({
    Text = "BẮT ĐẦU GHI",
    Callback = function()
        State.Timer, State.CurrentTowerCount, State.TowerMapping = 0, 0, {}
        State.Buffer = { "-- Macro Pro", "local api = ...", "" }
        State.Status = "RECORDING"
    end
})

mainTab:Button({
    Text = "LƯU & DỪNG",
    Callback = function()
        if State.Status == "RECORDING" then
            writefile(State.MacroFolder.."/"..(nameInp.Value or "Macro")..".txt", table.concat(State.Buffer, "\n"))
            State.Status = "IDLE"
        end
    end
})

-- Tab 2: Quản Lý File (ĐÃ CẬP NHẬT MỤC XÓA)
local function Refresh()
    local f = {}
    for _, file in ipairs(listfiles(State.MacroFolder)) do table.insert(f, file) end
    return f
end

local combo = fileTab:Combo({
    Label = "Chọn file Macro",
    Items = Refresh(),
    Callback = function(self, val) State.SelectedFile = val end
})

fileTab:Button({
    Text = "LÀM MỚI DANH SÁCH",
    Callback = function() combo:SetItems(Refresh()) end
})

fileTab:Button({
    Text = "XÓA MACRO ĐÃ CHỌN", -- NÚT XÓA ĐÂY BẠN NHÉ
    Callback = function()
        if State.SelectedFile and isfile(State.SelectedFile) then
            delfile(State.SelectedFile)
            combo:SetItems(Refresh())
            State.SelectedFile = nil
        end
    end
})

--------------------------------------------------------------------------------
-- III. HOOKS (THEO DÕI ĐẶT THÁP)
--------------------------------------------------------------------------------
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

print("Đã tải Shitty X Full Version!")
