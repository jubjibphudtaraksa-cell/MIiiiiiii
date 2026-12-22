local placeId = game.PlaceId

local World1 = false
local World2 = false
local World3 = false

if placeId == 2753915549 or placeId == 85211729168715 then
    World1 = true

elseif placeId == 4442272183 or placeId == 79091703265657 then
    World2 = true

elseif placeId == 7449423635 or placeId == 100117331123089 then
    World3 = true
end

-- โหลดเฉพาะเมื่อเป็นแมพที่กำหนด
if World1 or World2 or World3 then

    loadstring(game:HttpGet(
        "https://raw.githubusercontent.com/jubjibphudtaraksa-cell/MIiiiiiii/refs/heads/main/Chack.lua"
    ))()

    loadstring(game:HttpGet(
        "https://raw.githubusercontent.com/jubjibphudtaraksa-cell/MIiiiiiii/refs/heads/main/Quick_Hub_BF_lua_Icons_HydraLeader.txt"
    ))()

else
    warn("ไม่รองรับ PlaceId นี้: " .. tostring(placeId))
end
