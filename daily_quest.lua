local M = {}
local TURING = require("TURING")
local colors = require("util.colors")
local KF = require("util.KF")
local util = require("util.util")
local cfg = require("util.config")
local main = require("states.tasks.util_main")

function M.daily_quest(sm , ctx)
	print("日常任务")
	sm.params.task = "日常任务"
	
	if ctx.resetNeeded then
		
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	sm.params.msgs = "日常任务分配"
	util.main_pop(ctx)
	if page == "main" then
		print("进入日常任务分配")
		--所以提升完跳转这里
		util.ocr_lv(sm , ctx)
		if cfg.task.挑战任务 == "true" and sm.params.cache.挑战任务 == nil then
			return "challenge_task1"
			
		end
		
		if cfg.task.副本挂机 == "true" and sm.params.cache.副本任务 == nil and sm.params.lv >= 25 then
			return "inst_rwd"
			
		end
		if cfg.task.成长殿堂 == "true" and sm.params.cache.成长殿堂 == nil and sm.params.lv >= 25 then
			return "赛季副本"
		end
		
		if cfg.task.迷宫挂机 == "true" and sm.params.lv >= 28 then
			return "迷宫挂机"
			
		end
		
		if cfg.task.采集 == "true" then
			return "collect_map"
			
		end
		
		return "afk_map"
		
	else
		
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	
	return "daily_quest"
end

function M.challenge_task(sm , ctx)
	print("挑战任务")
	sm.params.task = "挑战任务"
	
	if ctx.resetNeeded then
		ctx.lv = 0
		ctx.swipe_count = 0
		ctx.act = "放弃任务"--放弃任务
		ctx.item_type = "精锐"
		ctx.task_type = "一次"--一次
		ctx.tap_count = 0
		ctx.item_num = 0
		ctx.inde = 1
		ctx.not_auto_count = 0
		ctx.city_count = 0
		ctx.放弃_idx = 1
		ctx.run_count = 0
		ctx.not_fid = 0
		ctx.重复索引 = 0
		ctx.click_item = false
		ctx.完成 = false
		--sm.params.cache.task_type = "重复"
		--sm.params.cache.task_type = "重复"
		--sm.params.cache.task_type = "重复"
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	sm.params.msgs = ctx.act
	--挑战任务流程
	--1.放弃任务
	--2.接受一次性任务
	--3.死亡一次就去放弃一下任务--切换野外
	--4.野外死亡切换到重复任务(存为变量)
	--5.重复任务执行完毕就完成
	--6.
	
	--1.重复任务执行流程
	--2.精锐栏最下方先领取
	--3.死亡一次放弃任务,切换野外
	--4.野外死亡--索引减一,切换精锐
	
	--4.索引等于0,切换野外
	--5.继续接取任务
	--
	
	if cfg.task.挑战任务 == "false" then
		return "power_up"
	end
	util.main_pop(ctx)
	if sm.params.death_count >= 1 then
		print("死亡或打不过了")
		ctx.act = "放弃任务"
		if ctx.item_type == "野外" then
			print("需要执行重复任务了")
			ctx.item_type = "精锐"
			ctx.task_type = "重复"
			sm.params.cache.task_type = "重复"
		elseif ctx.item_type == "精锐" then
			print("需要切换到野外")
			ctx.item_type = "野外"
			
		end
		print("进入----------------------------------")
		if sm.params.cache.task_type == "重复" then
			ctx.重复索引 = ctx.重复索引 + 1
			ctx.click_item = false
			ctx.item_num = 0
		end
		
		print("当前任务类型: "..ctx.task_type.." 当前任务标题: "..ctx.item_type)
		sm.params.death_count = 0
		
	end
	
	if sm.params.cache.task_type == "重复" then
		print("需要执行重复任务了")
	end
	
	print("当前任务: "..ctx.act)
	if page == "main" then
		util.ocr_lv(sm , ctx)
		if sm.params.lv_up and sm.params.lv == 23 then
			--23级卡级人物
			sm.params.lv_up = false
			return "main"
		end
		if ctx.act == "放弃任务" or ctx.act == "接取任务" or ctx.act == "接取重复任务" then
			util.click_btn("menu")
			ctx.run_count = 0
		elseif ctx.act == "执行任务" then
			
			--监控自动战斗
			--监控完成任务
			--
			
			--监控血量
			
			if KF.set_timer(sm.params , "check_bagmax" , 60 , true) then
				if util.check_bag_max() then
					return "bag_save"
				end
				
			end
			
			if sm.params.lv >= 25 then
				if util.check_hp() then
					print("血量低了,需要回城")
					sm.params.death_count = sm.params.death_count + 1
					print("缺血回城?")
					
					sm.cache.no_hp = true
					util.back_city(sm)
					if util.check_yaoshui() == false then
						print("药水没有了")
						return "store_buy"
					end
					--return "assign_task"
				end
				
			end
			
			--血量正常, 检查自动战斗
			
			if KF.set_timer(sm.params , "is_auto" , 10 , true) then
				--背包
				print("进入自动战斗判断----------------------")
				if KF.MulfindcolorE(colors.states.challenge_task.任务标识) then
					if util.is_auto() == false then
						print("没有自动战斗")
						ctx.not_fid = ctx.not_fid + 1
						if ctx.not_fid >= 3 then
							ctx.not_fid = 0
							ctx.act = "接取任务"
						end
						
					else
						print("正在战斗?")
						ctx.not_fid = 0
						--判断是否在城内
						if util.check_is_city() then
							print("在城内")
							ctx.city_count = ctx.city_count + 1
							if ctx.city_count >= 3 then
								ctx.city_count = 0
								ctx.act = "放弃任务"
							end
							
						end
					end
				elseif KF.MulfindcolorE(colors.states.challenge_task.完成任务标识) then
					ctx.act = "接取任务"
					print("任务已经完成?")
				else
					print("什么都没有找到嗯")
					
					ctx.act = "放弃任务"
				end
				
			end
			util.定时检测觉醒技能(sm)
			if KF.set_timer(sm.params , "上架" , 60 * 60 , true) then
				util.up_交易(sm)
			end
			
			if KF.set_timer(sm.params , "战力识别" , 60 * 60 , true) then
				util.ocr_金币_战力_钻石()
			end
			
			if KF.set_timer(sm.params , "分解装备" , 30 * 60 , true) then
				util.分解装备()
			end
			
			print("监控执行任务")
		elseif ctx.act == "完成" then
			--exitScript()
			sm.params.cache.挑战任务 = true
			return "power_up"
		end
	elseif page == "menu" then
		
		if ctx.act == "执行任务" then
			util.bacK()
		else
			util.click_btn("挑战")
		end
		
	elseif util.cor_title() == "挑战" then
		print("挑战界面")
		main.flow_daily(ctx , sm)
	elseif util.state_scene_get(sm.current) == "自动挑战" then
		print("开始进行自动挑战了: "..ctx.run_count)
		if ctx.act == "执行任务" then
			if KF.MulfindcolorE(colors.states.challenge_task.立即前往 , true ) then
			elseif KF.MulfindcolorE(colors.states.challenge_task.开始 , true ) then
				
			end
			ctx.run_count = ctx.run_count + 1
			if ctx.run_count >= 5 then
				ctx.run_count = 0
				print("执行任务超时")
				ctx.act = "放弃任务"
			end
		else
			util.bacK()
		end
	elseif page == "death" then
		print("进入死亡处理")
		sm.params.death_count = sm.params.death_count + 1
		sm.params.msgs = "死亡计次: "..sm.params.death_count
		KF.RandrangTap(590 , 633 , 695 , 659 , "点击复活")
	else
		
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	
	return "challenge_task"
end

function M.challenge_task1(sm , ctx)
	print("挑战任务")
	sm.params.task = "挑战任务"
	
	if ctx.resetNeeded then
		ctx.act = "放弃任务"--放弃任务
		ctx.当前任务 = "一次"--一次
		ctx.当前标题 = "野外"--精锐
		ctx.指南查找计次 = 0
		ctx.接取计次 = 0
		ctx.滑动计次 = 0
		ctx.一次性标题栏 = 1
		ctx.左侧栏数量 = 0
		ctx.run_count = 0
		ctx.检查指南 = false
		ctx.什么都没找到 = 0
		ctx.选中左侧 = false
		ctx.city_count = 0
		ctx.死亡 = 0
		
		ctx.lv = 0
		ctx.swipe_count = 0
		--ctx.act = "放弃任务"--放弃任务
		ctx.item_type = "精锐"
		ctx.task_type = "一次"--一次
		ctx.tap_count = 0
		ctx.item_num = 0
		ctx.inde = 1
		ctx.not_auto_count = 0
		
		ctx.放弃_idx = 1
		ctx.run_count = 0
		ctx.not_fid = 0
		ctx.重复索引 = 0
		ctx.click_item = false
		ctx.完成 = false
		
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	sm.params.msgs = ctx.act
	
	if cfg.task.挑战任务 == "false" then
		return "power_up"
	end
	util.main_pop(ctx)
	if sm.params.death_count > 2 then
		print("死亡或打不过了")
		ctx.act = "放弃任务"
		if ctx.当前任务 == "一次" then
			if ctx.当前标题 == "野外" then
				print("需要执行重复任务了")
				ctx.当前标题 = "精锐"
				ctx.当前任务 = "重复"
				
			elseif ctx.当前标题 == "精锐" then
				print("需要切换到野外")
				ctx.当前标题 = "野外"
				
			end
			ctx.左侧栏数量 = 0
		else
			
			if ctx.左侧栏数量 == 1 then
				
				if ctx.当前标题 == "精锐" then
					ctx.当前标题 = "野外"
					ctx.左侧栏数量 = 0
				end
				
			else
				ctx.左侧栏数量 = ctx.左侧栏数量 - 1
			end
			
		end
		
		print("进入----------------------------------")
		if sm.params.cache.task_type == "重复" then
			--ctx.重复索引 = ctx.重复索引 + 1
			--ctx.click_item = false
			--ctx.item_num = 0
		end
		
		--print("当前任务类型: "..ctx.task_type.." 当前任务标题: "..ctx.item_type)
		sm.params.death_count = 0
		
	end
	
	if ctx.死亡 >= tonumber(cfg.task.挑战死亡限制) then
		sm.params.cache.挑战任务 = true
		return "daily_quest"
	end
	
	print("当前任务: "..ctx.act)
	if page == "main" then
		util.ocr_lv(sm , ctx)
		if sm.params.lv_up and sm.params.lv == 23 then
			--23级卡级人物
			sm.params.lv_up = false
			return "main"
		end
		if ctx.act == "检查指南" then
			
			local x , y = KF.Aocr_fid_str(893 , 64 , 1149 , 269 , "指南")
			print(x , y)
			
			if KF.MulfindcolorE(colors.main.主线可见标识) then
				local x , y = KF.Aocr_fid_str(893 , 64 , 1149 , 269 , "指南")
				--print(x , y)
				if x > - 1 then
					KF.Tap(x , y)
				else
					ctx.指南查找计次 = ctx.指南查找计次 + 1
					print("没有找到指南")
					if ctx.指南查找计次 >= 3 then
						ctx.指南查找计次 = 0
						ctx.检查指南 = true
						ctx.act = "接取任务"
					end
				end 
				
			else
				print("主线界面不可见")
				
				if KF.MulfindcolorE(colors.main.拒绝组队1 , true) then
				else
					KF.RandrangTap(1219 , 85 , 1227 , 102 , "可见")
				end
				
			end
			
		elseif ctx.act == "执行任务" then
			
			--[===[if KF.set_timer(sm.params , "check_bagmax" , 60 , true) then
			if util.check_bag_max() then
			return "bag_save"
			end
			end]===]
			
			if sm.params.lv >= 25 then
				if util.check_hp() then
					print("血量低了,需要回城")
					sm.params.death_count = sm.params.death_count + 1
					print("缺血回城?")
					
					sm.cache.no_hp = true
					util.back_city(sm)
					if util.check_yaoshui() == false then
						print("药水没有了")
						return "store_buy"
					end
					--return "assign_task"
				end
				
			end
			
			--血量正常, 检查自动战斗
			
			if KF.set_timer(sm.params , "is_auto" , 10 , true) then
				--背包
				print("进入自动战斗判断----------------------")
				if KF.MulfindcolorE(colors.states.challenge_task.任务标识) then
					ctx.什么都没找到 = 0
					
					if util.is_auto() == false then
						print("没有自动战斗")
						ctx.not_fid = ctx.not_fid + 1
						if ctx.not_fid >= 3 then
							ctx.not_fid = 0
							ctx.act = "接取任务"
						end
						
					else
						print("正在战斗?")
						ctx.not_fid = 0
						--判断是否在城内
						if util.check_is_city() then
							print("在城内")
							ctx.city_count = ctx.city_count + 1
							if ctx.city_count >= 3 then
								ctx.city_count = 0
								ctx.act = "放弃任务"
							end
							
						end
					end
				elseif KF.MulfindcolorE(colors.states.challenge_task.完成任务标识) then
					ctx.act = "接取任务"
					print("任务已经完成?")
					ctx.什么都没找到 = 0
				elseif KF.MulfindcolorE(colors.main.拒绝组队1 , true) then
					ctx.什么都没找到 = 0
				else
					print("什么都没有找到嗯")
					ctx.什么都没找到 = ctx.什么都没找到 + 1
					if ctx.什么都没找到 >= 3 then
						ctx.什么都没找到 = 0
						ctx.act = "放弃任务"
					end
					
				end
				
			end
			util.定时检测觉醒技能(sm)
			--[===[if KF.set_timer(sm.params , "上架" , 60 * 60 , true) then
			util.up_交易(sm)
			end
			
			if KF.set_timer(sm.params , "战力识别" , 60 * 60 , true) then
			util.ocr_金币_战力_钻石()
			end
			
			if KF.set_timer(sm.params , "分解装备" , 30 * 60 , true) then
			util.分解装备()
			end
			]===]
			print("监控执行任务")
		elseif ctx.act == "完成" then
			--exitScript()
			sm.params.cache.挑战任务 = true
			return "power_up"
		else
			util.click_btn("menu")
		end
	elseif page == "menu" then
		
		if ctx.act == "执行任务" then
			util.bacK()
		else
			util.click_btn("挑战")
		end
		
	elseif util.cor_title() == "挑战" then
		print("挑战界面")
		main.flow_daily(ctx , sm)
	elseif util.state_scene_get(sm.current) == "自动挑战" then
		print("开始进行自动挑战了: "..ctx.run_count)
		if ctx.act == "执行任务" then
			
			local x , y = KF.Aocr_fid_str(982 , 213 , 1127 , 250 , "无法自动")
			if x > - 1 then
				print("无法自动进行任务")
				ctx.act = "放弃任务"
				ctx.一次性标题栏 = ctx.一次性标题栏 + 1
				return
			end
			
			if KF.MulfindcolorE(colors.states.challenge_task.立即前往 , true ) then
			elseif KF.MulfindcolorE(colors.states.challenge_task.开始 , true , 3000) then
				
			end
			ctx.run_count = ctx.run_count + 1
			if ctx.run_count >= 5 then
				ctx.run_count = 0
				print("执行任务超时")
				ctx.act = "放弃任务"
				ctx.一次性标题栏 = ctx.一次性标题栏 + 1
			end
		else
			util.bacK()
		end
	elseif page == "death" then
		print("进入死亡处理")
		ctx.死亡 = ctx.死亡 + 1
		sm.params.death_count = sm.params.death_count + 1
		sm.params.msgs = "死亡计次: "..sm.params.death_count
		KF.RandrangTap(590 , 633 , 695 , 659 , "点击复活")
	else
		
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	
	return "challenge_task1"
end

function M.afk_map(sm , ctx)
	print("地图挂机")
	sm.params.task = "地图挂机"
	if ctx.resetNeeded then
		ctx.maparr = nil
		ctx.afk_point = nil
		ctx.act = "选择大地图"
		ctx.idx = 1
		ctx.point_arr = {}
		ctx.count = 0
		ctx.fid_way_count = 0
		ctx.点击传送计次 = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	sm.params.msgs = ctx.act
	util.main_pop(ctx)
	if page == "main" then
		--主界面检测
		if ctx.act == "开始挂机" then
			
			--定时切换坐标
			--检查战斗
			--检查是否在城内
			util.ocr_lv(sm , ctx)
			if sm.params.lv >= 25 then
				if util.check_hp() then
					print("血量低了,需要回城")
					sm.cache.no_hp = true
					util.back_city(sm)
					
					for i = 20 , 1 , - 1 do
						print("回血中"..i)
						
						sleep(1000)
					end
					
					return "assign_task"
				end
			end
			
			if KF.set_timer(sm.params , "check_bagmax" , 60 * 60 , false) then
				--检查背包是否满了
				if util.check_bag_max() then
					return "bag_save"
				end
				
			end
			
			if KF.set_timer(sm.params , "checK_auto_" , 10 , true) then
				
				if util.is_auto() == false then
					KF.Tap(997 , 619)
				end
				
				if util.check_is_city() then
					print("在城内")
					ctx.act = "选择大地图"
				end
				
			end
			
			if KF.set_timer(sm.params , "checK_idx" , 60 * 60 , false) then
				print("默认一个小时切换一次")
				ctx.act = "点击寻路"
				ctx.idx = ctx.idx + 1
			end
			
			util.定时检测觉醒技能(sm)
			if KF.set_timer(sm.params , "上架" , 60 * 60 , true) then
				util.up_交易(sm)
			end
			
			if KF.set_timer(sm.params , "战力识别" , 60 * 60 , true) then
				util.ocr_金币_战力_钻石()
			end
			
			if KF.set_timer(sm.params , "分解装备" , 30 * 60 , true) then
				util.分解装备()
			end
			
			if KF.set_timer(sm.params , "定时回归主线" , 120 * 60 , false) then
				print("定时回归主线")
				if sm.params.lv <= 25 then
					
					sm.params.now_state = "main"
					return "assign_task"
				end
				
			end
			
		else
			
			util.click_minmap()
		end
		
	elseif page == "map" then
		main.afk_map(ctx , sm)
		
	else
		
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	
	return "afk_map"
end

function M.inst_rwd(sm , ctx)
	print("副本挂机1")
	--841,153-857,261-723,255-604,248-571,138-599,367-486,376
	sm.params.task = "副本挂机"
	if ctx.resetNeeded then
		ctx.act = "选择副本"--选择副本
		ctx.now_act = "巴尔基里的殿堂"--巴尔基里的殿堂
		ctx.ocr_map = false
		ctx.ocr_count = 0
		ctx.副本外计次 = 0
		ctx.count = 0
		ctx.idx = 1
		ctx.point_arr = {}
		ctx.fid_way_count = 0
		ctx.点击坐标 = false
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page.." 当前动作: "..ctx.act)
	sm.params.msgs = ctx.act
	if cfg.task.副本挂机 == "false" then
		return "power_up"
	end
	util.main_pop(ctx)
	print("地图外计次: "..ctx.ocr_count)
	if page == "main" then
		--主界面检测
		--副本挂机
		
		if ctx.act == "开始挂机" then
			print("开始喽")
			util.ocr_lv(sm , ctx)
			
			if KF.set_timer(sm.params , "checK_auto_inst" , 10 , true) then
				
				if util.check_is_city() then
					print("在城内")
					if util.check_yaoshui() == false then
						print("药水没有了")
						return "store_buy"
					else
						print("还有药水?")
					end
					
					ctx.ocr_map = false
					ctx.act = "选择副本"
					return
				end
				if main.check_at_inst() == false then
					print("在副本外")
					ctx.副本外计次 = ctx.副本外计次 + 1
				else
					ctx.副本外计次 = 0
				end
				
			end
			if ctx.副本外计次 >= 3 then
				ctx.副本外计次 = 0
				ctx.ocr_map = false
				ctx.act = "选择副本"
				return
			end
			
			if cfg.task.巴尔基里模式 == "采集" then
				print("进入采集")
				if KF.set_timer(sm.params , "checK_auto_cj" , 10 , true) then
					if util.check_采集() then
					else
						KF.RandrangTap(1025 , 653 , 1033 , 670)
					end
				end
			else
				
				if KF.set_timer(sm.params , "checK_auto_zd" , 10 , true) then
					
					if util.is_auto() == false then
						KF.RandrangTap(992 , 615 , 1003 , 627)
					end
					
				end
				if sm.params.lv >= 25 then
					if util.check_hp() then
						--print("血量低了,需要回城")
						KF.RandrangTap(1161 , 90 , 1171 , 109)
						--点击传送
						--util.back_city(sm)
						sleep(3000)
						for i = 20 , 1 , - 1 do
							print("回血中"..i)
							
							sleep(1000)
						end
						
						if util.check_yaoshui() == false then
							print("药水没有了")
							return "store_buy"
						end
						ctx.ocr_map = false
						ctx.act = "选择挂机"
						
					end
				end
			end
			util.定时检测觉醒技能(sm)
			--[===[if KF.set_timer(sm.params , "上架" , 60 * 60 , true) then
			util.up_交易(sm)
			end]===]
			
			if KF.set_timer(sm.params , "战力识别" , 60 * 60 , true) then
				util.ocr_金币_战力_钻石()
			end
			if KF.set_timer(sm.params , "分解装备" , 30 * 60 , true) then
				util.分解装备()
			end
		elseif ctx.act == "完成副本" then
			sm.params.cache.副本任务 = true
			
			return "assign_task"
			
		elseif ctx.act == "选择挂机" then
			
			if main.check_at_inst() == false then
				print("在副本外")
				--ctx.ocr_count = ctx.ocr_count + 1
				ctx.副本外计次 = ctx.副本外计次 + 1
			else
				ctx.副本外计次 = 0
			end
			
			if ctx.now_act == "混沌神殿" then
				ctx.act = "定点寻路"
				
				print("点击小地图,开始选择挂机")
				
			elseif ctx.now_act == "福尔克房" then
				print("开始滑动到目的地")
				ctx.act = "城内寻路"
				
			else
				
				if main.set_巴尔基里的殿堂(ctx) then
					ctx.act = "开始挂机"
				end
				print("测试用; "..ctx.副本外计次)
				if ctx.副本外计次 >= 2 then
					ctx.副本外计次 = 0
					ctx.ocr_map = false
					ctx.act = "选择副本"
					return
				end
			end
			
		elseif ctx.act == "城内寻路" then
			print("开始城内寻路")
			print("点击坐标")
			
			if ctx.点击坐标 == false then
				tap(672 , 392)
				sleep(300)
				tap(672 , 392 - 45)
				sleep(2000)
				ctx.点击坐标 = true
			else
				print("开始滑动")
				for i = 1 , 10 , 1 do
					KF.gn_精准滑动(193 , 542 , 193 , 472)
					sleep(1000)
				end
				ctx.act = "定点寻路"
				
			end
			
		elseif ctx.act == "定点寻路" or ctx.act == "寻路中" then
			
			util.click_minmap()
		else
			
			if main.check_at_inst() then
				print("点击离开副本")
				KF.TapE()
				
			else
				util.click_btn("menu")
			end
			
		end
		
	elseif page == "menu" then
		
		if ctx.act == "选择副本" then
			util.click_btn("副本")
		elseif ctx.act == "选择层级" then
			util.click_btn("副本")
		else
			util.bacK()
		end
	elseif page == "map" then
		print("开始定点寻路")
		main.副本选择挂机(ctx , sm)
		
	elseif main.other_page() == "英灵殿" then
		print("副本界面")
		main.select_inst(ctx)
		
	elseif page == "death" then
		print("进入死亡处理")
		KF.RandrangTap(590 , 633 , 695 , 659 , "点击复活")
		
	else
		
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	
	return "inst_rwd"
end

function M.赛季副本(sm , ctx)
	print("赛季挂机")
	sm.params.task = "赛季副本"
	if ctx.resetNeeded then
		ctx.act = "选择副本"--选择副本
		ctx.选择指令 = "选择指令"
		ctx.ocr_map = false
		ctx.ocr_count = 0
		ctx.副本外计次 = 0
		ctx.count = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page.." 当前动作: "..ctx.act)
	sm.params.msgs = ctx.act
	if cfg.task.成长殿堂 == "false" then
		return "power_up"
	end
	util.main_pop(ctx)
	print("地图外计次: "..ctx.ocr_count)
	if page == "main" then
		--主界面检测
		--副本挂机
		
		if ctx.act == "开始挂机" then
			print("开始喽")
			util.ocr_lv(sm , ctx)
			
			if ctx.选择指令 == "选择指令" then
				print("进入选择指令")
				util.click_btn("menu")
				
				return
			elseif ctx.选择指令 == "监控指令" then
				if KF.set_timer(sm.params , "监控指令" , 10 , true) then
					if KF.MulfindcolorE(colors.states.赛季副本.完成任务 , true) then
						ctx.选择指令 = "选择指令"
					end
				end
			end
			
			if KF.set_timer(sm.params , "checK_auto_inst" , 10 , true) then
				
				if util.check_is_city() then
					print("在城内")
					if util.check_yaoshui() == false then
						print("药水没有了")
						return "store_buy"
					else
						print("还有药水?")
					end
					
					ctx.ocr_map = false
					ctx.act = "选择副本"
					return
				end
				if main.check_at_inst() == false then
					print("在副本外")
					ctx.副本外计次 = ctx.副本外计次 + 1
					
				end
				
			end
			if ctx.副本外计次 >= 3 then
				ctx.副本外计次 = 0
				ctx.ocr_map = false
				ctx.act = "选择副本"
				return
			end
			
			if KF.set_timer(sm.params , "checK_auto_zd" , 10 , true) then
				
				if util.is_auto() == false then
					KF.RandrangTap(992 , 615 , 1003 , 627)
				end
				
			end
			if util.check_hp() then
				--print("血量低了,需要回城")
				KF.RandrangTap(1161 , 90 , 1171 , 109)
				--点击传送
				--util.back_city(sm)
				sleep(3000)
				for i = 20 , 1 , - 1 do
					print("回血中"..i)
					
					sleep(1000)
				end
				
				if util.check_yaoshui() == false then
					print("药水没有了")
					return "store_buy"
				end
				ctx.ocr_map = false
				ctx.act = "选择挂机"
				
			end
			util.定时检测觉醒技能(sm)
			--[===[if KF.set_timer(sm.params , "上架" , 60 * 60 , true) then
			util.up_交易(sm)
			end]===]
			
			--[===[if KF.set_timer(sm.params , "战力识别" , 60 * 60 , true) then
			util.ocr_金币_战力_钻石()
			end
			if KF.set_timer(sm.params , "分解装备" , 30 * 60 , true) then
			util.分解装备()
			end]===]
		elseif ctx.act == "完成副本" then
			sm.params.cache.成长殿堂 = true
			
			return "assign_task"
			
		elseif ctx.act == "选择挂机" then
			
			if main.check_at_inst() == false then
				print("在副本外")
				--ctx.ocr_count = ctx.ocr_count + 1
				ctx.副本外计次 = ctx.副本外计次 + 1
			else
				ctx.副本外计次 = 0
			end
			
			if main.set_赛季副本(ctx) then
				ctx.act = "开始挂机"
			end
			print("测试用; "..ctx.副本外计次)
			if ctx.副本外计次 >= 2 then
				ctx.副本外计次 = 0
				ctx.ocr_map = false
				ctx.act = "选择副本"
				return
			end
			
		else
			
			if main.check_at_inst() then
				KF.TapE()
				
			else
				util.click_btn("menu")
			end
			
		end
		
	elseif page == "menu" then
		
		if ctx.act == "选择副本" then
			util.click_btn("副本")
		elseif ctx.选择指令 == "选择指令" then
			util.click_btn("指令")
		else
			util.bacK()
		end
		
	elseif KF.MulfindcolorE(colors.states.赛季副本.赛季指令) then
		if ctx.选择指令 == "选择指令" then
			print("开始查找耀眼的成长")
			
			if KF.MulfindcolorE(colors.states.赛季副本.领取奖励 , true) then
			elseif KF.MulfindcolorE(colors.states.赛季副本.接受任务 , true) then
			elseif KF.MulfindcolorE(colors.states.赛季副本.已经接受 ) then
				
				ctx.选择指令 = "监控指令"
				
			elseif KF.MulfindcolorE(colors.states.赛季副本.刷新指令 , true ) then
				
			else
				print("什么都没有找到, 没有指令书了")
				ctx.选择指令 = "完成指令"
			end
		else
			util.bacK()
		end
		
	elseif main.other_page() == "英灵殿" then
		print("副本界面")
		main.select_成长副本(ctx)
		
	elseif page == "death" then
		print("进入死亡处理")
		KF.RandrangTap(590 , 633 , 695 , 659 , "点击复活")
		
	else
		
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	
	return "赛季副本"
end

function M.迷宫挂机(sm , ctx)
	print("迷宫挂机")
	sm.params.task = "迷宫挂机"
	if ctx.resetNeeded then
		ctx.act = "选择副本"--选择副本
		ctx.ocr_map = false
		ctx.ocr_count = 0
		ctx.point_arr = nil
		ctx.idx = 1
		ctx.select_num = 1
		ctx.ocr_count = 0
		ctx.count = 0
		ctx.fid_way_count = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page.." 当前动作: "..ctx.act)
	sm.params.msgs = ctx.act
	if cfg.task.迷宫挂机 == "false" then
		return "power_up"
	end
	util.main_pop(ctx)
	if page == "main" then
		--主界面检测
		--副本挂机
		
		if ctx.act == "开始挂机" then
			
			print("开始挂机了")
			
			util.ocr_lv(sm , ctx)
			
			if KF.set_timer(ctx , "checK_auto_inst" , 10 , true) then
				
				if util.check_is_city() then
					print("在城内")
					if util.check_yaoshui() == false then
						print("药水没有了")
						return "store_buy"
					else
						print("还有药水?")
					end
					
					ctx.act = "选择副本"
					return
				end
				if main.check_at_inst() == false then
					print("在副本外")
					ctx.ocr_count = ctx.ocr_count + 1
					
				else
					ctx.ocr_count = 0
				end
				
			end
			if ctx.ocr_count >= 3 then
				ctx.ocr_count = 0
				ctx.act = "选择副本"
				return
			end
			
			if KF.set_timer(ctx , "checK_auto_zd" , 10 , true) then
				--检查自动战斗
				if util.is_auto() == false then
					KF.RandrangTap(992 , 615 , 1003 , 627)
				end
				
			end
			if sm.params.lv >= 25 then
				if util.check_hp() then
					--print("血量低了,需要回城")
					--KF.RandrangTap(1161 , 90 , 1171 , 109)
					util.back_city(sm)
					--点击传送
					for i = 20 , 1 , - 1 do
						print("回血中"..i)
						
						sleep(1000)
					end
					if util.check_yaoshui() then
						print("药水没有了")
						return "store_buy"
					end
					ctx.act = "选择副本"
					return
				end
			end
			
			if KF.set_timer(ctx , "check_point" , 60 * 60 , false) then
				--检查自动战斗
				ctx.idx = ctx.idx + 1
				ctx.act = "点击坐标"
			end
			
			util.定时检测觉醒技能(sm)
			if KF.set_timer(sm.params , "上架" , 60 * 60 , true) then
				util.up_交易(sm)
			end
			
			if KF.set_timer(sm.params , "战力识别" , 60 * 60 , true) then
				util.ocr_金币_战力_钻石()
			end
			
			if KF.set_timer(sm.params , "分解装备" , 30 * 60 , true) then
				util.分解装备()
			end
			
			if KF.set_timer(sm.params , "check_bagmax" , 60 * 60 , false) then
				--检查背包是否满了
				if util.check_bag_max() then
					return "bag_save"
				end
				
			end
			
		elseif ctx.act == "点击坐标" or ctx.act == "寻路中" then
			util.click_minmap()
		elseif ctx.act == "完成副本" then
			cfg.task.迷宫挂机 = "false"
			return "assign_task"
		else
			
			if main.check_at_inst() then
				KF.TapE()
				
			else
				util.click_btn("menu")
			end
			
		end
		
	elseif page == "menu" then
		util.click_btn("迷宫")
		
	elseif main.other_page() == "迷宫" then
		print("迷宫界面")
		--main.select_inst(ctx)
		main.迷宫操作(ctx , sm)
	elseif page == "map" then
		main.迷宫_get_point(ctx)
	elseif page == "death" then
		print("进入死亡处理")
		KF.RandrangTap(590 , 633 , 695 , 659 , "点击复活")
		
	else
		
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	
	return "迷宫挂机"
end

function M.collect_map(sm , ctx)
	print("采集挂机")
	sm.params.task = "地图采集"
	if ctx.resetNeeded then
		ctx.maparr = nil
		ctx.afk_point = nil
		ctx.act = "选择大地图"
		ctx.idx = 1
		ctx.point_arr = {}
		ctx.count = 0
		ctx.msg = nil
		ctx.fid_way_count = 0
		ctx.没有采集 = 0
		ctx.点击传送计次 = 0
		ctx.选择地图 = false
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	sm.params.msgs = ctx.msg or ctx.act
	
	if cfg.task.采集 == "false" and sm.params.lv_up == false then
		return "power_up"
		
	end
	
	util.main_pop(ctx)
	if page == "main" then
		--主界面检测
		if KF.set_timer(sm.params , "check_bagmax" , 60 * 60 , true) then
			--检查背包是否满了
			if util.check_bag_max() then
				return "bag_save"
			end
			
		end
		
		if KF.set_timer(sm.params , "采集计时" , 30 * 60 , false) then
			--检查背包是否满了
			if sm.params.lv_up then
				print("采集完成了, 返回神器检查")
				
				return "升级神器"
			end
			
		end
		
		if KF.set_timer(sm.params , "检查成被" , 30 , true) then
			--检查背包是否满了
			
			if util.check_is_city() then
				print("在城内, 返回")
				ctx.act = "选择大地图"
			end
		end
		
		if ctx.act == "采集" then
			--点击采集扫描
			--间隔几秒,判断是否前去采集了
			print("开始采集了?")
			main.采集操作(ctx)
			ctx.没有采集 = 0
		elseif ctx.act == "前往采集" then
			if KF.findImageSafe(746 , 502 , 865 , 588 , "采集中.png" , 0.9) > - 1then
				ctx.没有采集 = 0
				ctx.msg = "采集中"
				if main.是否采集中() then
					KF.RandrangTap(1021 , 651 , 1034 , 672 , "点击取消扫描")
					
				end
			else
				print("没有采集图标,点击扫描")
				
				if main.是否采集中() == false then
					KF.RandrangTap(1021 , 651 , 1034 , 672 , "点击扫描")
				else
					
					ctx.没有采集 = ctx.没有采集 + 1
					print("正在扫描,没有采集图标: "..ctx.没有采集)
					if ctx.没有采集 >= 15 then
						ctx.act = "点击寻路"
						print("没有采集了, 点击下一个点")
						ctx.没有采集 = 0
					end
					ctx.msg = "没有采集: "..ctx.没有采集
				end
				
			end
		else
			
			util.click_minmap()
		end
		
	elseif page == "map" then
		main.afk_map1(ctx , sm)
		
	else
		
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	
	return "collect_map"
end

function M.金币挂机(sm , ctx)
	print("金币挂机")
	sm.params.task = "金币挂机"
	if ctx.resetNeeded then
		ctx.maparr = nil
		ctx.afk_point = nil
		ctx.act = "选择大地图"
		ctx.idx = 1
		ctx.point_arr = {}
		ctx.count = 0
		ctx.fid_way_count = 0
		ctx.点击传送计次 = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	sm.params.msgs = ctx.act
	util.main_pop(ctx)
	
	if cfg.task.金币低于 == "false" then
		return "power_up"
	end
	
	if page == "main" then
		--主界面检测
		if ctx.act == "开始挂机" then
			
			--定时切换坐标
			--检查战斗
			--检查是否在城内
			util.ocr_lv(sm , ctx)
			if sm.params.lv >= 25 then
				if util.check_hp() then
					print("血量低了,需要回城")
					sm.cache.no_hp = true
					util.back_city(sm)
					
					for i = 20 , 1 , - 1 do
						print("回血中"..i)
						
						sleep(1000)
					end
					
					return "assign_task"
				end
			end 
			
			if KF.set_timer(sm.params , "check_bagmax" , 60 * 60 , false) then
				--检查背包是否满了
				if util.check_bag_max() then
					return "bag_save"
				end
				
			end
			
			if KF.set_timer(sm.params , "checK_auto_" , 10 , true) then
				
				if util.is_auto() == false then
					KF.Tap(997 , 619)
				end
				
				if util.check_is_city() then
					print("在城内")
					ctx.act = "选择大地图"
				end
				
			end
			
			if KF.set_timer(sm.params , "checK_idx" , 60 * 60 , false) then
				print("默认一个小时切换一次")
				ctx.act = "点击寻路"
				ctx.idx = ctx.idx + 1
			end
			
			util.定时检测觉醒技能(sm)
			if KF.set_timer(sm.params , "上架" , 60 * 60 , true) then
				util.up_交易(sm)
			end
			
			if KF.set_timer(sm.params , "战力识别" , 60 * 60 , true) then
				util.ocr_金币_战力_钻石()
			end
			
			if KF.set_timer(sm.params , "分解装备" , 30 * 60 , true) then
				util.分解装备()
			end
			local time = tonumber(cfg.task.挂机时长) * 60
			print("挂机时长: "..time)
			if KF.set_timer(sm.params , "定时回归主线" , time * 60 , false) then
				print("返回了")
				return "power_up"
			end
			
		else
			
			util.click_minmap()
		end
		
	elseif page == "map" then
		main.afk_map_金币(ctx , sm)
		
	else
		
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	
	return "金币挂机"
end

function M.远征副本(sm , ctx)
	print("远征副本")
	sm.params.msgs = "远征副本"
	if ctx.resetNeeded then
		ctx.当前副本 = "boss"
		ctx.当前充能 = "boss"
		ctx.act = "使用充能"
		ctx.副本外计次 = 0
		ctx.点击远征计次 = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	--动作: 选择副本-->选择队伍(加入,组队)-->组队中-->进入副本-->打怪中
	sm.params.msgs = ctx.当前副本.."->"..ctx.act
	util.main_pop(ctx)
	if page == "main" then
		
		--是否在副本中, 退出副本
		if ctx.act == "组队中" then
			if main.check_at_inst() then
				print("在副本内?")
				ctx.act = "副本打怪"
			end
		elseif ctx.act == "选择副本" then
			
			if main.check_at_inst() == false then
				print("在副本外")
				util.click_btn("menu")
			else
				print("在副本内?")
				KF.TapE()
			end
		elseif ctx.act == "副本打怪" then
			if main.check_at_inst() then
				ctx.副本外计次 = 0
				print("开始正常打怪了")
				--检查是否死亡
				
			else
				ctx.副本外计次 = ctx.副本外计次 + 1
			end
			
			if ctx.副本外计次 >= 5 then
				print("副本外超时了")
				ctx.副本外计次 = 0
				ctx.act = "选择副本"
			end
			
		end
		
	elseif page == "menu" then
		util.click_btn("远征")
		ctx.点击远征计次 = ctx.点击远征计次 + 1
		if ctx.点击远征计次 >= 3 then
			util.bacK()
		end
	elseif page == "defeat" then
		KF.RandrangTap(522 , 611 , 724 , 672)
	elseif page == "death" then
		print("进入死亡处理")
		KF.RandrangTap(590 , 633 , 695 , 659 , "点击复活")
	elseif util.state_scene_get(sm.current) == "page" then
		ctx.点击远征计次 = 0
		print("远征界面,选择副本")
		main.选择远征副本(ctx)
		
	elseif util.state_scene_get(sm.current) == "充能界面" then
		print("充能界面")
		KF.RandrangTap(805 , 402 , 831 , 423 , "上限")
		sleep(1000)
		KF.RandrangTap(713 , 492 , 773 , 521 , "使用")
		sleep(1000)
		if KF.MulfindcolorE(colors.states.远征副本.使用_暗 , true) then
			
		end
		
	elseif util.state_scene_get(sm.current) == "招募界面" then
		if ctx.act == "选择队伍" then
			
		else
			util.bacK()
		end
		
	elseif util.state_scene_get(sm.current) == "创建远征" then
		if cfg.task.boss组队_创建 == "true" or cfg.task.团队组队_创建 == "true" or cfg.task.赛季组队_创建 == "true" then
			
		else
			util.bacK()
		end
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "远征副本"
end

return M 
