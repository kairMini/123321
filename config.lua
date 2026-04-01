local M = {}
M.task = nil
M.save = false
M.cache = true
M.show = false
M.restarted_today = false

M.全_坐骑 = {
	坐骑 = "" ,
	飞行 = "" ,
	宠物 = "" ,
	人物 = ""
}
M.code = ""--脚本卡密
M.ocr_code = "KIL0OLGKIQZCTACP8FCI9JABPJQWTEYL|B6LJca1h0CBYDXYFa4QqgrMe"--ocr卡密
M.mq_code="ALNLY8SAM8"--插件卡密
M.user_code ="UD94THGWBW"--插件卡密

M.update = {
	id = "05"
}

M.path = {
	code = getSdPath().."/code"..M.update.id..".txt" ,--卡密
	task_save = getSdPath().."/task_save"..M.update.id..".txt" ,
	cache = getSdPath().."/cachegame"..M.update.id..".txt" ,--热启动配置
	ver = getSdPath().."/ver"..M.update.id..".txt" ,
	reset_flag = getSdPath() .. "/need_reset_flag.txt"
	
}

M.云控配置 = {
	--云控后台
	url = "tcp://47.93.41.12:1883" ,
	user = "" ,
	pas = "123" ,
	device = "" ,
	upurl = "" , --热更新链接
	允许连接 = true--是否允许插件连接mq
}
M.data = {
	运行状态 = "" ,
	等级 = 0 ,
	区服 = "test" ,
	钻石 = "" ,
	金币 = "" ,
	琥珀 = "" ,
	战力 = "" ,
	坐骑 = "" ,
	版本号 = "" ,
	脚本到期时间 = ""
}

return M
