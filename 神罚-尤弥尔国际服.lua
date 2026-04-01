mq = require("mq插件")
local StateMachine = require("Machine.StateMachine")
local States = require("util.main_states")
local cfg = require("util.config")
local KF = require("util.KF")



local sm = StateMachine:new(States , {
	check_death = 60 ,
	sign_claim = 60 ,
	skill_study = 60
})

local tm = getNetWorkTime()
print(tm)

--exitScript()


--全局变量表
sm.params = {
	--restart_stop = false,
	pkg_game = "com.wemade.ymirglobal" ,
	cache = {} ,
	ver = 12.6 ,
	lv = - 1 ,
	msgs = "" ,
	task = "" ,
	role = "" , --角色
	rest_task = true , --记得改过来,trtue
	set_buy = false ,
	pop_count = 0 ,
	lv_up = false , --卡级标识
	death_count = 0 , --死亡计次
	now_state = "main" , --下一个任务
	next_state = "open_game" -- 初始状态--open_game main
	
}

sm:setInitialState("init") -- 设置初始状态
cfg.data.版本号 = sm.params.ver
-- 主循环,执行状态机
while sm:hasState() do
	KF.ScreenCapture()
	sm:process() -- 处理当前状态
	KF.show1(sm)
	cfg.data.运行状态 = sm.params.task
	cfg.data.等级 = sm.params.lv
	KF.mq上传数据()
	--KF.Sleep()
	--print("脚本到期时间: "..cfg.data.脚本到期时间)
	--local tm = getNetWorkTime()
	--print(tm)
	sleep(1500) -- 等待一秒钟
end

print("状态机已停止") -- 打印状态机停止信息

