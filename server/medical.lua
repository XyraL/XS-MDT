MdtMedical = {}

local STAGES = { knockout = 'knockout', downed = 'downed', dead = 'dead' }

local function sourceOf(citizenid)
    local player = citizenid and Framework.GetPlayerByCitizenId(citizenid)
    local data = player and player.PlayerData
    return data and tonumber(data.source) or nil
end

function MdtMedical.Status(citizenid)
    if GetResourceState('nn_ambulancejob') ~= 'started' then return nil end
    local src = sourceOf(citizenid)
    if not src then return nil end
    local ok, stage = pcall(function() return exports.nn_ambulancejob:GetDownStage(src) end)
    if not ok then return nil end
    return STAGES[stage] or 'up'
end
