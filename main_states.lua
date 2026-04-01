local States = {}
local modules = {
    "states/flow/flow",
    "states/tasks/main_quest",
    "states/tasks/power_up",
    "states/tasks/check",
    "states/tasks/daily_quest",
}

for _, m in ipairs(modules) do
    local part = require(m)
    for k, v in pairs(part) do
        if States[k] then
            error("状态名冲突: " .. k)
        end
        States[k] = v
    end
end

return States
