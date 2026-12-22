local Players = game:GetService("Players")
local HttpService = game:GetService("HttpService")
local Player = Players.LocalPlayer

local Data = Player:WaitForChild("Data")
local send = request or http_request or (syn and syn.request)

local function sendData()
    -- ข้อมูลกระเป๋า
    local Items = {}
    for _, Tool in ipairs(Player:WaitForChild("Backpack"):GetChildren()) do
        if Tool:IsA("Tool") then
            table.insert(Items, Tool.Name)
        end
    end

    -- ส่งข้อมูลไปที่เว็บ (ชื่อเดิมจะอัปเดตบัญชีเดิม)
    send({
        Url = "https://id-roblox.lovable.app/api/public/ingest",
        Method = "POST",
        Headers = { ["Content-Type"] = "application/json" },
        Body = HttpService:JSONEncode({
            key = "253340",
            name = Player.Name,
            displayName = Player.DisplayName,
            level = Data.Level.Value,
            beli = Data.Beli.Value,
            fragments = Data.Fragments.Value,
            items = Items,
        }),
    })
end

-- อัปเดตทุก 30 วินาที
while true do
    local ok, err = pcall(sendData)
    if not ok then
        warn("ส่งข้อมูลไม่สำเร็จ:", err)
    end
    task.wait(30)
end
