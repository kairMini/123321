local TURING = require("TURING")
local colors = require("util.colors")
local KF = require("util.KF")
local util = require("util.util")
local ui = require("util.uiset")
local cfg = require("util.config")
local sever = require("states.flow.select_sever")
require("权郎卡密验证")
local M = {}
local boot_states = {
	init = true ,
	open_game = true ,
	enter_game = true ,
	select_sever = true ,
	assign_task = true ,
	back = true ,
	test = true ,
	游戏维护 = true ,
}

function M.init(sm , ctx)
	print("进入初始化")
	
	cfg.path.task_save = getSdPath().."/cache_game"..cfg.update.id..sm.params.ver..".txt"
	cfg.path.reset_flag = getSdPath() .. "/need_reset_flag.txt"
	local flag = KF.read_file(cfg.path.reset_flag)
	if flag and flag ~= "" then
		print("【启动时删除存档】")
		
		KF.delete_file(cfg.path.task_save)
		KF.delete_file(cfg.path.reset_flag)
		
		sleep(500)
	end
	if ctx.resetNeeded then
		--修改这里,替换为你的code
		
		ctx.resetNeeded = false -- 标记已重置
	end

	--检查分辨率
	KF.check_size_dpi()
	--热更新
	if KF.ID_show == nil then
		KF.ID_show = createHUD()
	end
	--KF.write_file(cfg.path.ver,sm.params.ver)
	local ret = KF.read_file(cfg.path.ver)
	if ret and tonumber(ret) == sm.params.ver then
		print("同样的版本,不需要删除存档")
	else
		print("需要删除存档")
		KF.delete_file(cfg.path.cache)
		KF.write_file(cfg.path.ver , sm.params.ver)
		
	end
	KF.show公告("当前版本: "..sm.params.ver)
	--设置回调函数
	KF.set_mq_callback()
	mq.init(cfg.mq_code , cfg.user_code)--mq插件初始化
	
	KF.ocr_init(cfg.ocr_code)--ocr初始化
	
	KF.初始化(ui)
	
	local r = checkIsDebug()
	if r then
		print("当前正在调试状态")
	else
		--KF.获取code()
		
		--权郎_卡密登录(cfg.code)
	end
	
	--设置定时重启
	while cfg.task == nil do
		print("等待任务")
		KF.mq获取任务配置()
		sleep(1000)
	end
	print("任务重置时间: " .. cfg.task.重置时间)
	KF.set_restart_timer(cfg.task.重置时间)--设置定时重启
	
	setStopCallBack(function(error , exitcode)
		if cfg.save == false then
			
			sm:saveToFile(cfg.path.task_save)
			sleep(2000)
		else
			print("定时重启,标记删除存档")
			--KF.delete_file(cfg.path.task_save)
			KF.write_file(cfg.path.reset_flag , "1")
			print("写入重置标记:", cfg.path.reset_flag)
			sleep(2000)
		end
		
		print("脚本停止了" )
	end)
	
	if cfg.task.选择区服 == "true" then
		cfg.data.区服 = cfg.task.大区 .. cfg.task.小区
		print("当前服务器为: " .. cfg.data.区服)
		
	end
	setDict(0 , "dict.txt")
	setDict(1 , "title.txt")
	setDict(2 , "ocr_cq.txt")
	setDict(3 , "task_title.txt")
	
	return sm.params.next_state
end

function M.open_game(sm , ctx)
	if ctx.resetNeeded then
		ctx.open_pvn = false
		ctx.stop_app = false
		ctx.resetNeeded = false -- 标记已重置
	end
	local ret = KF.文件是否存在(cfg.path.cache)
	print("游戏文件是否设置: " , ret)
	sm.params.rest_task = true--初始化重置任务变量
	
	if ctx.open_pvn == false then
		sm.params.task = "检查vpn"
		if sever.open_vpn() then
			ctx.open_pvn = true
		end
	else
		print("vpn已经打开 ,开始执行打开游戏")
		sm.params.task = "打开游戏"
		
		if appIsFront(sm.params.pkg_game) then
			setControlBarPosNew(0.9 , 0.6)
			return "enter_game"
		else
			
			runApp(sm.params.pkg_game)
			sleep(5000)
			setControlBarPosNew(0.9 , 0.6)
			return "enter_game"
		end
		
	end
	
	return "open_game"
end
function M.enter_game(sm , ctx)
	print("进入游戏")
	if ctx.resetNeeded then
		ctx.click_enter = false
		ctx.num = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	
	sm.params.task = "进入游戏"
	print("进入游戏界面,开始")
	local page = "未知"
	page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "游戏入口" then--待会确认是不是选角色界面还是进入游戏的主界面
		if cfg.cache == false then
			print("开始游戏设置")
			
			KF.RandrangTap(1234 , 21 , 1255 , 40 , "点击设置")
		else
			print("游戏设置完成, 点击开始")
			KF.RandrangTap(457 , 438 , 795 , 494 , "点击开始")
		end
		
	elseif page == "defeat" then
		print("任务失败")
		
		KF.RandrangTap(522 , 611 , 724 , 672)
	elseif page == "death" then
		print("进入死亡处理")
		
		KF.RandrangTap(590 , 633 , 695 , 659 , "点击复活")
		
	elseif page == "main" then
		print("已经进入游戏了,进入任务分配")
		return "assign_task"
		
	elseif page == "select_rose" then
		KF.RandrangTap(1214 , 649 , 1234 , 677 , "进入游戏")
		sleep(3000)
	elseif sever.ocr_paidu() == "取消队列" then
		print("排队中")
		local msg = "排队中 "
		util.ocr_排队信息(sm , ctx)
		if ctx.num > 0 then
			msg = ("排队中: "..ctx.num)
		end
		sm.params.task = msg
		
		sleep(3000)
		
	elseif page == "weihu" then
		print("游戏维护,退出游戏")
		sm.params.task = "游戏维护"
		
		return "游戏维护"
		
	elseif KF.MulfindcolorE(colors.main.入口游戏设置) then
		print("设置界面")
		sm.params.task = "游戏设置"
		if sever.other_page() == "设置" then
			KF.RandrangTap(1224 , 12 , 1243 , 34 , "返回")
			cfg.cache = true
			KF.write_file(cfg.path.cache , "true")
		else
			KF.RandrangTap(391 , 54 , 449 , 87 , "1")
			sleep(1000)
			KF.RandrangTap(14 , 138 , 62 , 168 , "2")
			sleep(1000)
			KF.RandrangTap(623 , 186 , 666 , 212 , "画质90")
			sleep(1000)
			KF.RandrangTap(770 , 254 , 861 , 265 , "分辨率")
			sleep(1000)
			KF.RandrangTap(765 , 321 , 807 , 340 , "中")
			sleep(1000)
			
			KF.RandrangTap(18 , 215 , 60 , 242 , "画质")
			sleep(1000)
			KF.RandrangTap(535 , 261 , 572 , 289 , "低")
			sleep(1000)
			KF.RandrangTap(21 , 369 , 92 , 395 , "语言")
			sleep(1000)
			KF.RandrangTap(711 , 191 , 776 , 207 , "中文简体")
			sleep(1000)
			KF.RandrangTap(706 , 660 , 785 , 678 , "应用")
			sleep(1000)
			KF.RandrangTap(686 , 431 , 776 , 449 , "确定应用")
		end
		
	else
		print("未知界面,开始查找弹窗")
		
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "enter_game"
end

function M.select_sever(sm , ctx)
	print("进入选择服务器")
	if ctx.resetNeeded then
		
		ctx.resetNeeded = false -- 标记已重置
	end
	KF.ScreenCapture()
	sm.params.task = "选择服务器"
	local page = util.page_get()
	print("当前页面: " .. page)
	if page == "main" then
		print("已经进入游戏了,进入任务分配")
		return "assign_task"
	elseif page == "select_sever" then
		print("选择服务器")
		local ocr_sever = KF.Aocr_str_cht(319 , 647 , 446 , 677)
		print("识别到服务器: " .. ocr_sever)
		if ocr_sever ~= "" then
			if cfg.task.选择区服 == "true" then
				print("需要选择区服")
				if ocr_sever == cfg.data.区服 then
					print("当前就是所选区服")
					KF.RandrangTapD(552 , 533 , 729 , 566 , "点击进入游戏")
				else
					print("当前不是所选区服,需要选择")
					KF.RandrangTapD(328 , 653 , 434 , 668 , "点击选择区服")
					
				end
			else
				print("不需要选择区服,直接进入,并识别当前区服")
				KF.RandrangTapD(552 , 533 , 729 , 566 , "点击进入游戏")
			end
			
		else
			print("未识别到服务器,重新识别")
			
		end
		
	elseif page == "select_sifu" then
		print("在服务器选择界面")
		sever.select_sever()
	elseif sever.pop_close() then
	else
		util.close_page()
		
	end
	
	return "select_sever"
end

function M.select_rose(sm , ctx)
	print("进入选择角色")
	print("读取存档,进入上次中止")
	if not sm:loadFromFile(cfg.path.task_save) then
		print("读取存档失败,进入任务分配")
		return "assign_task"
	end
	
	if sm.current ~= "init" and sm.current ~= "open_game" and sm.current ~= "task_select_server" then
		
		return sm.current
	else
		return "assign_task"
	end
	return "select_rose"
end

function M.assign_task(sm , ctx)
	print("任务分配")
	if ctx.resetNeeded then
		ctx.next_state = "main"
		ctx.resetNeeded = false -- 标记已重置
	end
	
	sm.params.task = "任务分配"
	
	local page = util.page_get()
	print("当前界面: " .. page)
	if page == "main" then
		
		if sm.params.rest_task then
			local ok = sm:loadFromFile(cfg.path.task_save)
			print("读取存档,进入上次中止")
			if ok and sm.current and not boot_states[sm.current] then
				print(("恢复成功 → %s,直接续跑"):format(tostring(sm.current)))
				print(sm.params.lv)
				print("输出存档")
				
				sm.params.pop_count = 0
				sm.params.rest_task = false
				sm.params.set_buy = false--设置购买处初始化
				sm.params.role = ""--角色初始化
				
				return sm.current
			else
				print("没有恢复存档,执行任务分配")
				sm.params.pop_count = 0
			end
			--重新恢复任务
			sm.params.rest_task = false
		else
			print("不进行存档读取")
		end
		
		--在这里进行任务分配
		util.ocr_lv(sm , ctx)
		print(sm.params.lv)
		if sm.params.lv >= 20 then
			print("大于20级???")
			if sm.params.now_state == "main" then
				if sm.params.death_count >= tonumber(cfg.task.主线死亡限制) then
					print("死亡次数超过"..tonumber(cfg.task.主线死亡限制).."次, 退出主线")
					sm.params.death_count = 0
					sm.params.now_state = "daily_quest"
					return "power_up"
				end
			else
				print("其他任务进入的")
			end
			
			if cfg.task.主线任务 == "false" then
				
				sm.params.now_state = "daily_quest"
			end
			print("下一步任务执行: "..sm.params.now_state)
			if KF.set_timer(sm.params , "power_up" , 10 * 60 , true) then
				--重复进入
				return "power_up"
			end
			
			return sm.params.now_state
		else
			print("小于20级,继续提升")
			return "main"
		end
		
	else
		print("进入所有弹窗处理")
		
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	
	return "assign_task"
end

function M.游戏维护(sm , ctx)
	print("游戏维护")
	if ctx.resetNeeded then
		ctx.count = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	
	if ctx.count >= 5 then
		exitScript()
	end
	ctx.count = ctx.count + 1
	
	return "游戏维护"
end

function M.timeout_set(sm , ctx)--超时处理函数
	print("超时处理")
	if ctx.resetNeeded then
		
		ctx.resetNeeded = false -- 标记已重置
	end
	
	sm.params.task = "超时处理"
	
	return "power_up"
end

return M
