local M = {}
local TURING = require("TURING")
local colors = require("util.colors")
local KF = require("util.KF")
local util = require("util.util")
local cfg = require("util.config")
local main = require("states.tasks.util_main")

function M.main(sm , ctx)
	print("进入主线任务")
	if ctx.resetNeeded then
		ctx.swipe_up = false
		ctx.task_count = 0
		ctx.lv = 0
		ctx.defeat_count = 0
		ctx.death_count = 0
		ctx.find_count = 0
		ctx.lv_up = false
		ctx.神器升级 = false
		ctx.resetNeeded = false -- 标记已重置
	end
	util.main_pop(ctx)
	sm.params.task = "主线任务"
	local page = util.page_get()
	print("当前界面: " .. page)
	if page == "main" then
		util.ocr_lv(sm , ctx)
		ctx.lv = sm.params.lv
		print("当前等级: " .. sm.params.lv)
		print("任务失败次数: "..sm.params.death_count)
		if sm.params.lv >= 25 then
			print("进入监控血量")
			if util.check_hp() then
				sm.params.death_count = sm.params.death_count + 1
				print("缺血回城?")
				sm.cache.no_hp = true
				
				if main.task_ocr(983 , 64 , 1144 , 137) == "12-23" then
					print("特殊剧情,不需要回城")
				else
					util.back_city(sm)
				end
				
			end
			
		end
		
		if sm.params.lv >= 20 then
			
			if cfg.task.主线任务 == "false" then
				print("主线任务取消,返回任务分配")
				return "assign_task"
			end
		end
		
		if sm.params.death_count >= 3 then
			
			if sm.params.lv >= 20 then
				print("任务失败, 开始进入任务分配")
				return "assign_task"
			else
				print("小于20级,进入提升")
				sm.params.death_count = 0
				return "power_up"
			end
		end
		
		if ctx.神器升级 then
			return "升级神器"
		end
		
		if sm.params.lv_up then
			print("需要升级了")
			sm.params.now_state = "daily_quest"
			return "power_up"
		end
		util.定时检测觉醒技能(sm)
		
		main.click_main1(sm , ctx)
		
	elseif page == "defeat" then
		print("任务失败")
		sm.params.death_count = sm.params.death_count + 1
		print("任务失败计次: "..ctx.defeat_count )
		sm.params.msgs = "失败计次: "..sm.params.death_count
		KF.RandrangTap(522 , 611 , 724 , 672)
	elseif page == "death" then
		print("进入死亡处理")
		sm.params.death_count = sm.params.death_count + 1
		sm.params.msgs = "死亡计次: "..sm.params.death_count
		KF.RandrangTap(590 , 633 , 695 , 659 , "点击复活")
		
	elseif page == "bag" then
		KF.RandrangTap(1225 , 78 , 1249 , 102)
		KF.ScreenCapture()
		sleep(1000)
		if KF.findImageSafe(980 , 114 , 1268 , 653 , "蘑菇汤.png") > - 1 then
			KF.Tap(KF.c_x , KF.c_y)
			sleep(500)
			KF.Tap(KF.c_x , KF.c_y)
			util.close()
		else
			--KF.gn_精准滑动(1021 , 301 , 1016 , 161)
			
		end
		ctx.find_count = ctx.find_count + 1
		
		if ctx.find_count >= 10 then
			print("蘑菇汤查找超时")
			ctx.find_count = 0
			util.close()
		end
	elseif KF.MulfindcolorE(colors.main.复原按钮 , true ) then
		--KF.RandrangTap(683,582,782,605)
		
	elseif KF.屏幕是否为竖屏() then
		print("检测到竖屏,疑似崩溃！重启游戏")
		stopApp(sm.params.pkg_game)
		sleep(2000)
		
		return "open_game"
		
	elseif KF.findImageSafe(570 , 303 , 716 , 427 , "点击.png|点击1.png") > - 1 then
		print("点击图片")
		KF.Tap(KF.c_x , KF.c_y)
		
	elseif KF.MulfindcolorE(colors.main.神器升级界面 ) then
		
		if KF.MulfindcolorE(colors.states.神器检查.成长_暗 , true) then
			print("卡级了: ??")
			sm.params.lv_up = true
			util.close()
			if sm.prev == "升级神器" then
				print("已经升级过神器了")
				return "power_up"
			else
				ctx.神器升级 = true
			end
			
		elseif KF.MulfindcolorE(colors.states.神器检查.成长1 , true) then
			
		else
			print("卡级了: ??")
			sm.params.lv_up = true
			util.close()
			ctx.神器升级 = true
			return "升级神器"
		end
	elseif main.other_page() ~= "" then
		print("其他界面处理")
		main.other_page_proc(sm , ctx)
		
	elseif KF.MulfindcolorE(colors.main.确定要入场 , true) then
	elseif KF.MulfindcolorE(colors.states.skill_study.强化按钮 , true) then
		
	else
		print("进入所有弹窗处理")
		
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "main"
end

function M.test(sm , ctx)
	print("进入test")
	if ctx.resetNeeded then
		ctx.count = 0
		ctx.autox = 0
		ctx.now_buy = "武器石"
		ctx.now_buy1 = ctx.now_buy.."数量"
		ctx.resetNeeded = false -- 标记已重置
	end
	--KF.gn_精准滑动(261,465,768,465)
	--util.back_city(sm)
	--util.all_close(sm)
	--util.main_pop(ctx)
	--keyPress("home")
	
	return "test"
end

return M
