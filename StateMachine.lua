local socket = require("socket")  -- 导入 socket 库用于定时功能
local StateContext = require("Machine.StateContext")

-- 状态机类定义
local StateMachine = {}
StateMachine.__index = StateMachine

-- 创建新的状态机实例
function StateMachine:new(states, timeouts)
    local sm = setmetatable({
        states = {},  -- 存储各状态函数
        current = nil,  -- 当前状态
        cache = cache or {},  -- 当前状态
        params = {},  -- 全局参数
        timeouts = timeouts or {},  -- 超时时间
        startTime = os.time(),  -- 状态开始时间
        eventQueue = {},  -- 事件队列
        prev = nil,  -- 上一个状态
        enterCallbacks = {},  -- 状态进入回调
        exitCallbacks = {},  -- 状态退出回调
        timeoutResolved = false,  -- 超时任务是否解决
        targetTimestamp = math.huge,  -- 限时任务目标时间戳
        lastCheckTime = os.time(),  -- 上次检查时间
        contexts = {},  -- 状态上下文
    }, StateMachine)

    if states then
        for name, func in pairs(states) do
            sm:addState(name, func, sm.timeouts[name])
        end
    end

    return sm
end

-- 添加状态函数
function StateMachine:addState(name, func, timeout)
    self.states[name] = func  -- 添加状态函数
    if timeout then
        self.timeouts[name] = timeout  -- 添加超时时间
    end
    --self:registerCallbacks(name)  -- 注册回调函数
end

-- 注册回调函数

-- 设置初始状态
function StateMachine:setInitialState(name)
    -- 先重置上一个状态的上下文
    if self.current and self.contexts[self.current] then
        self.contexts[self.current]:reset()
    end
	
    self.current = name  -- 设置当前状态
    self.startTime = os.time()  -- 重置开始时间
    self.contexts[name] = self.contexts[name] or StateContext:new()  -- 初始化状态上下文
    --self:callEnterCallback(name)  -- 调用进入回调
end


-- 状态机处理函数
function StateMachine:process()
    if not self.current then return end  -- 如果没有当前状态,直接返回

    local stateFunc = self.states[self.current]
    if stateFunc then
        -- 执行状态函数,并获取下一个状态
        local nextState = stateFunc(self, self.contexts[self.current])
        if nextState and nextState ~= self.current then
            -- self:callExitCallback(self.current)  -- 调用退出回调
            self.prev = self.current  -- 记录上一个状态
            self:setInitialState(nextState)  -- 设置下一个状态
        end
    else
        print("未找到状态函数: " .. self.current)  -- 打印错误信息
    end

    local timeout = self.timeouts[self.current]
    if timeout and (os.time() - self.startTime > timeout) then
        print("状态超时: " .. self.current)  -- 打印超时信息
        --self:callExitCallback(self.current)  -- 调用退出回调
        self.prev = self.current  -- 记录上一个状态
        self:setInitialState("timeout_set")  -- 处理超时
    end
end

-- 处理事件队列
function StateMachine:handleEvents()
    while #self.eventQueue > 0 do
        local event = table.remove(self.eventQueue, 1)
        if event.type == "ResetState" and event.stateName then
            self:resetStateContext(event.stateName)  -- 处理重置状态事件
        end
        -- 其他事件类型处理逻辑...
    end
end

-- 添加事件到队列
function StateMachine:addEvent(eventType, stateName)
    table.insert(self.eventQueue, { type = eventType, stateName = stateName })  -- 插入事件队列
end

-- 重置指定状态的上下文
function StateMachine:resetStateContext(stateName)
    if self.contexts[stateName] then
        self.contexts[stateName]:reset()  -- 执行上下文的重置
    else
        self.contexts[stateName] = StateContext:new()  -- 创建新的上下文
    end
end

-- 检查是否有时间敏感任务
function StateMachine:checkTimeSensitiveTask()
    return self.globalParams.timeSensitiveTask  -- 返回全局参数
end

-- 检查是否有当前状态
function StateMachine:hasState()
    return self.current ~= nil  -- 返回当前状态是否存在
end

-- 设置超时时间
function StateMachine:setTimeouts(timeouts)
    self.timeouts = timeouts  -- 设置超时时间
end

-- 解决超时任务
function StateMachine:resolveTimeout()
    self.timeoutResolved = true  -- 设置超时任务解决标志
end

-- 设置限时任务的目标时间戳
function StateMachine:setTargetTimestamp(hour, minute, second)
    local targetTime = os.date("*t")
    targetTime.hour = hour
    targetTime.min = minute
    targetTime.sec = second
    self.targetTimestamp = os.time(targetTime)  -- 设置目标时间戳
end

-- 检测限时任务









-------------------------------------------------------
-- 保存当前状态机到文件
-- filename: string 保存文件路径
-------------------------------------------------------
function StateMachine:saveToFile(filename)
    local data = {
        current = self.current,
        params = self.params,
        contexts = {},
    }

    -- 提取所有状态的 ctx
    for name, ctx in pairs(self.contexts) do
        local ctxCopy = {}
        for k, v in pairs(ctx) do
            ctxCopy[k] = v
        end
        data.contexts[name] = ctxCopy
    end

    local f, err = io.open(filename, "w")
    if not f then
        print("保存状态机失败: " .. tostring(err))
        return false
    end
    

    f:write(jsonLib.encode(data))
    f:close()
    print("状态机已保存到", filename)
    return true
end

-------------------------------------------------------
-- 从文件载入状态机
-- filename: string 保存文件路径
-- 成功载入返回 true,否则返回 false
-------------------------------------------------------
function StateMachine:loadFromFile(filename)
    local f = io.open(filename, "r")
    if not f then
        print("未找到状态保存文件: " .. filename)
        return false
    end
    local content = f:read("*a")
    f:close()

    local data = jsonLib.decode(content)
    if not data then
        print("状态文件解析失败")
        return false
    end

    -- 恢复状态机数据
    self.current = data.current                   -- 恢复当前状态名
    self.params = data.params or {}                -- 恢复全局参数
    self.contexts = {}                             -- 恢复所有状态的 ctx
    for name, ctxData in pairs(data.contexts or {}) do
        local ctxObj = StateContext:new()
        for k, v in pairs(ctxData) do
            ctxObj[k] = v
        end
        self.contexts[name] = ctxObj
    end

    -- 更新时间,避免一载入就超时
    self.startTime = os.time()

    print("状态机已从", filename, "恢复,当前状态:", self.current)
    return true
end



function StateMachine:checkTimeoutTask()
    local currentTime = os.time()
    if currentTime - self.lastCheckTime >= 60 then  -- 每分钟检查一次
        if currentTime >= self.targetTimestamp and not self.params.timeSensitiveTask then
            print("开始进入限时任务")  -- 打印信息
            self:addEvent("StartTimeSensitiveTask")  -- 添加事件
            self.targetTimestamp = math.huge  -- 重置目标时间戳
        end
        self.lastCheckTime = currentTime  -- 更新上次检查时间
    end
end


return StateMachine
