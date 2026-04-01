-- 状态上下文类定义
local StateContext = {}
StateContext.__index = StateContext

-- 创建新的状态上下文实例
function StateContext:new()
    return setmetatable({ resetNeeded = true }, StateContext)  -- 初始设置需要重置
end

-- 重置状态上下文
function StateContext:reset()
    for k in pairs(self) do
        if k ~= "resetNeeded" then
            self[k] = nil  -- 清除除 resetNeeded 之外的所有字段
        end
    end
    self.resetNeeded = true  -- 始终重置后设置标志为 true
end

return StateContext
