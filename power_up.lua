local M = {}
local TURING = require("TURING")
local colors = require("util.colors")
local KF = require("util.KF")
local util = require("util.util")
local pow = require("states.tasks.util_power")
local cfg = require("util.config")
function M.power_up(sm , ctx)
	print("提升实力")
	sm.params.task = "提升实力"
	if ctx.resetNeeded then
		
		ctx.resetNeeded = false -- 标记已重置
	end
	--领取奖励> 背包整理>人物皮肤>宠物皮肤
	--背包整理
	--先把基本功能完成--之后再进行优化(识别等等)
	
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.ocr_lv(sm , ctx)
		
		if KF.set_timer(sm.params , "bag_save" , 15 * 60 , true) then
			--背包
			if sm.params.lv >= 25 and cfg.task.储存材料 == "false" then
				print("没有勾选储存材料,不进行储存")
				return
			end
			
			sm.params.msgs = "背包存取"
			return "bag_save"
		end
		
		if KF.set_timer(sm.params , "sign_claim" , 10 * 60 , true) then
			
			sm.params.msgs = "签到"
			return "sign_claim"
		end
		
		if KF.set_timer(sm.params , "email_claim" , 30 * 60 , true) then
			if sm.params.lv >= 25 and cfg.task.邮件领取 == "false" then
				
				return 
			end
			
			sm.params.msgs = "领取邮件"
			return "email_claim"
		end
		if KF.set_timer(sm.params , "achv_claim" , 10 * 60 , true) then
			--成就领取
			if sm.params.lv >= 25 and cfg.task.成就领取 == "false" then
				
				return
			end
			
			sm.params.msgs = "成就领取"
			return "achv_claim"
		end
		
		if KF.set_timer(sm.params , "task_claim" , 15 * 60 , true) then
			--主线奖励
			if sm.params.lv >= 25 and cfg.task.主线奖励 == "false" then
				
				return
			end
			
			sm.params.msgs = "主线奖励"
			return "task_claim"
		end
		if KF.set_timer(sm.params , "paid_store_buy" , 15 * 60 , true) then
			if sm.params.cache.paid_store_buy == nil and cfg.task.商城购买 == "true" and sm.params.lv >= 25 then
				return "paid_store_buy"
			end
			
		end
		
		if KF.set_timer(sm.params , "bag_sort" , 15 * 60 , true) then
			--背包
			
			if sm.params.lv >= 25 and cfg.task.背包整理 == "false" then
				
				return
			end
			
			sm.params.msgs = "背包整理"
			return "bag_sort"
		end
		
		if KF.set_timer(sm.params , "瓦尔基里" , 30 * 60 , true) then
			--图鉴
			
			if sm.params.lv >= 25 then
				
				return "瓦尔基里"
			end
		end
		
		if KF.set_timer(sm.params , "诺恩宝物" , 30 * 60 , true) then
			--图鉴
			
			if sm.params.lv >= 21 then
				
				return "诺恩宝物"
			end
		end
		
		if KF.set_timer(sm.params , "illub_set" , 15 * 60 , true) then
			--图鉴
			
			if sm.params.lv >= 25 and cfg.task.图鉴收藏 == "false" then
				
				return
			end
			
			sm.params.msgs = "收藏"
			return "illub_set"
		end
		
		if KF.set_timer(sm.params , "pet_set" , 15 * 60 , true) then
			--宠物
			if sm.params.lv >= 25 and cfg.task.宠物检查 == "false" then
				
				return
			end
			
			sm.params.msgs = "宠物设置"
			return "pet_set"
		end
		
		if KF.set_timer(sm.params , "skill_set" , 15 * 60 , true) then
			--皮肤检测
			if sm.params.lv >= 25 and cfg.task.皮肤检查 == "false" then
				
				return
			end
			
			sm.params.msgs = "皮肤设置"
			return "skin_set"
		end
		
		if KF.set_timer(sm.params , "mount_set1" , 15 * 60 , true) then
			--坐骑检查
			if sm.params.lv >= 25 and cfg.task.坐骑检查 == "false" then
				
				return
			end
			sm.params.msgs = "坐骑检查"
			return "mount_set"
		end
		
		if KF.set_timer(sm.params , "store_buy" , 10 * 60 , true) then
			
			sm.params.msgs = "商店购买"
			return "store_buy"
		end
		
		if KF.set_timer(sm.params , "skill_study" , 15 * 60 , true) then
			
			if sm.params.lv >= 25 and cfg.task.技能学习 == "false" then
				
				return
			end
			sm.params.msgs = "技能学习"
			return "skill_study"
		end
		
		if KF.set_timer(sm.params , "瓦尔基里" , 15 * 60 , true) then
			
			if sm.params.lv >= 20 then
				
				return "瓦尔基里"
			end
			
		end
		
		if KF.set_timer(sm.params , "gear_up" , 30 * 60 , true) then
			--坐骑检查
			if sm.params.lv >= 25 and cfg.task.装备强化 == "false" then
				
				return
			end
			
			sm.params.msgs = "装备强化"
			return "gear_up"
		end
		
		if KF.set_timer(sm.params , "神器检查" , 30 * 60 , true) then
			--坐骑检查
			if sm.params.lv >= 30 then
				sm.params.msgs = "神器检查"
				return "神器检查"
			end
			
		end
		
		if KF.set_timer(sm.params , "工会领取" , 30 * 60 , true) then
			--坐骑检查
			if sm.params.lv >= 25 then
				sm.params.msgs = "工会领取"
				return "工会领取"
			end
			
		end
		
		if KF.set_timer(sm.params , "set_auto" , 15 * 60 , true) then
			
			sm.params.msgs = "设置自动用药"
			
			if sm.cache.set_auto then
				print("自动用药已经完成, 跳过")
			else
				return "set_auto"
			end
			
		end
		
		if KF.set_timer(sm.params , "check_交易" , 15 * 60 , true) then--这里问题是上架提示死亡找回-签到领
			--检查是否开通交易
			if sm.params.lv >= 20 and sm.params.cache.检查交易 == nil and sm.params.now_state == "daily_quest" then
				sm.params.msgs = "检查交易"
				if cfg.task.开通交易行 == "true" then
					return "check_交易"
				end
				
			end
			
		end
		if KF.set_timer(sm.params , "check_觉醒" , 15 * 60 , true) then
			--检查是否开通觉醒
			if sm.params.lv >= 20 and sm.params.cache.检查觉醒 == nil and sm.params.now_state == "daily_quest" then
				sm.params.msgs = "检查觉醒"
				if cfg.task.觉醒技能 == "true" then
					return "check_觉醒"
				end
				
			end
			
		end
		if KF.set_timer(sm.params , "check_蓝鸟" , 15 * 60 , true) then
			
			if sm.params.lv >= 25 and sm.params.now_state == "daily_quest" then
				print("开始蓝鸟检查")
				if cfg.全_坐骑.飞行 == "绿" or cfg.全_坐骑.飞行 == "白" or cfg.全_坐骑.飞行 == "" then
					return "获取蓝鸟"
					
				end
				
			end
			
		end
		
		if KF.set_timer(sm.params , "check_死亡" , 10 * 60 , true) then
			
			if sm.params.lv >= 25 and cfg.task.死亡恢复 == "true" then
				return "check_death"
			end
			
		end
		
		if KF.set_timer(sm.params , "上架" , 60 * 60 , true) then
			util.up_交易(sm)
		end
		
		if KF.set_timer(sm.params , "战力识别" , 30 * 60 , true) then
			if sm.params.lv >= 20 then
				util.ocr_金币_战力_钻石()
			end
			
		end
		
		if KF.set_timer(sm.params , "通行证_claim" , 60 * 60 , true) then
			if sm.params.lv >= 15 then
				return "通行证_claim"
			end
			
		end
		
		if KF.set_timer(sm.params , "每日课题" , 30 * 60 , true) then
			if sm.params.lv >= 20 then
				return "每日课题"
			end
			
		end
		
		if KF.set_timer(sm.params , "金币_检查" , 30 * 60 , true) then
			
			print("金币低于?: "..cfg.task.金币低于)
			if cfg.task.金币低于 == "true" and sm.params.lv >= 25 then
				print("查看金币?,"..cfg.data.金币)
				
				local num = tonumber(cfg.data.金币) or 0
				local num1 = tonumber(cfg.task.设定金币) or 0
				
				print("当前金币: "..num)
				print("设定金币: "..num1 * 10000)
				if num < num1 * 10000 then
					print("低于设定金币了,需要去金币副本")
					
					return "金币挂机"
				end
				
			else
				print("没有找到?")
			end
		end
		
		--sm.params.death_count = 0
		return sm.params.now_state
	else
		
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	return "power_up"
	
end

--背包整理
function M.bag_sort(sm , ctx)
	print("背包整理")
	sm.params.msgs = "背包整理"
	-- 第一次或重置后:重置定位 & 标记需要刷新缺口
	if ctx.resetNeeded then
		ctx.not_find_count = 0
		ctx.装备穿戴 = false
		
		ctx.pics = {
			"皮肤卡" ,
			"皮肤卡1" ,
			"绿鸟" ,
			"食物包" ,
			"绿号角" ,
			"银币箱子" ,
			"银币箱1" ,
			"宠物升级" ,
			"宠物卡" ,
			"宠物卡多" ,
			"离线箱子" ,
			"中级卷轴" ,
			"宠物成长材料箱" ,
			"蓝鸟" ,
			--"绿鸟" ,
			"宠物材料1" ,
			"补给品" ,
			"强化石箱" ,
			"飞行1" ,
			"皮肤1" ,
			"每日领取" ,
			"沙漏" ,
			"光耀箱子" ,
			"殿堂箱" ,
			"装备补给箱" ,
			"蓝箱" ,
			"蓝箱1" ,
			"琥珀袋" ,
			"奖励白箱" ,
			"蓝箱2" ,
			"蓝箱3" ,
			"材料箱绿" ,
			"成长支援箱" ,
			"皮肤成长箱" ,
			--"成长箱子_1" ,
			"装备箱新" ,
			"高级食物箱" ,
			
		}
		
		ctx.找到成长箱 = false
		
		ctx.resetNeeded = false
	end
	if ctx.qb_dirty == nil then
		ctx.qb_dirty = true
	end
	
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		
		util.click_btn("menu")
		
	elseif page == "menu" then
		
		util.click_btn("bag1")
	elseif util.state_scene_get(sm.current) == "page" then
		print("背包界面")
		showControlBar(false)
		if ctx.装备穿戴 == false then
			
			if KF.MulfindcolorE(colors.states.bag_sort.装备可穿戴红点 , true) then
				sleep(1000)
				KF.RandrangTap(700 , 582 , 777 , 609 , "装配")
				sleep(1000)
			else
				print("啥都没找到,穿戴结束")
				ctx.装备穿戴 = true
			end
			
		else
			if KF.MulfindcolorE(colors.states.bag_sort.消耗品栏) then
				print("消耗品栏下")
				
				if pow.check_box1(ctx. pics , 974 , 117 , 1269 , 649) == - 1 then
					ctx.not_find_count = ctx.not_find_count + 1
					print("开始查找物品")
					KF.gn_精准滑动(1021 , 301 , 1016 , 161)
					if ctx.找到成长箱 == false then
						KF.ScreenCapture()
						sleep(100)
						if KF.findImageSafe(974 , 117 , 1269 , 649 , "成长箱子_1.png") > - 1 then
							print("找到成长箱子" , KF.c_x , KF.c_y)
							tap(KF.c_x , KF.c_y)
							sleep(100)
							tap(KF.c_x , KF.c_y)
							
							ctx.找到成长箱 = true
						end
					end
					
				else
					ctx.not_find_count = 0
				end
				
				print("没有找到物品计次: "..ctx.not_find_count)
				if ctx.not_find_count >= 3 then
					util.close()
					showControlBar(true)
					return "power_up"
				end
			else
				KF.RandrangTap(1220 , 74 , 1256 , 105)
			end
		end
		
	elseif util.state_scene_get(sm.current) == "使用界面" then
		print("使用界面")
		KF.RandrangTap(808 , 374 , 840 , 397 , "上限")
		KF.RandrangTap(697 , 448 , 806 , 466 , "使用")
	elseif KF.MulfindcolorE(colors.states.bag_sort.按钮_装配1 , true) then
	elseif KF.findImageSafe(1079 , 634 , 1155 , 668 , "未选中.png" , 0.9) > - 1 then
		print("需要选中")
		KF.RandrangTap(1093 , 646 , 1105 , 652 , "选中")
	elseif util.state_pop(sm.current) then
		print("处理背包弹窗")
		--1042,611,1225,687
		
	else
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	
	return "bag_sort"
end

function M.email_claim(sm , ctx)
	print("邮件领取")
	sm.params.msgs = "邮件领取"
	if ctx.resetNeeded then
		ctx.act = "账号"
		ctx.count = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		util.click_btn("email")
	else
		
		page = util.state_scene_get(sm.current)
		if page == "page" then
			print("进入邮件领取??")
			if ctx.act == "账号" then
				KF.RandrangTap(24 , 113 , 105 , 129 , "账号")
				sleep(1000)
				if KF.MulfindcolorE(colors.states.email_claim.全部阅读并领取 , true) then
					print("全部领取")
					
				elseif KF.MulfindcolorE(colors.states.email_claim.邮件领取完成 , true) then
				else
					
				end
				ctx.count = ctx.count + 1
				if ctx.count >= 2 then
					ctx.count = 0
					ctx.act = "系统"
				end
			elseif ctx.act == "系统" then
				KF.RandrangTap(19 , 187 , 83 , 205 , "系统")
				sleep(1000)
				if KF.MulfindcolorE(colors.states.email_claim.全部阅读并领取 , true) then
					print("全部领取")
					
				elseif KF.MulfindcolorE(colors.states.email_claim.邮件领取完成 , true) then
				else
					
				end
				ctx.count = ctx.count + 1
				if ctx.count >= 2 then
					util.close()
					return "power_up"
				end
				
			end
			
		else
			print("未知界面?")
			if util.all_close(sm) == "open_game" then
				return "open_game"
			end
			
		end
	end
	print("当前界面: " .. page)
	
	return "email_claim"
end

function M.sign_claim(sm , ctx)
	print("签到领取")
	sm.params.msgs = "签到领取"
	if ctx.resetNeeded then
		ctx.swipe_count = 0
		ctx.count = 0
		ctx.点击左列计次 = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	--print("当前界面1: " .. sm.current)
	util.main_pop(ctx)
	if page == "main" then
		
		if util.state_scene_get(sm.current) == "page" then
			print("活动界面下")
			if util.is_read_签到("签到右列" , true) then
				print("点击了签到右列: "..ctx.count )
				ctx.count = ctx.count + 1
				if ctx.count >= 25 then
					ctx.count = 0
					util.bacK()
					return "power_up"
				end
				ctx.点击左列计次 = 0
			elseif util.is_read("签到左列" , true) then
				ctx.点击左列计次 = ctx.点击左列计次 + 1
				if ctx.点击左列计次 >= 6 then
					KF.gn_精准滑动(777 , 572 , 771 , 434)
					ctx.点击左列计次 = 0
				end
			elseif KF.MulfindcolorE(colors.states.sign_claim.签到红点 ) then
				print("没有找到红点咯,但是签到还有红点, 需要拖动")
				KF.gn_精准滑动(355 , 454 , 356 , 205)
				ctx.swipe_count = ctx.swipe_count + 1
				if ctx.swipe_count >= 6 then
					util.bacK()
					return "power_up"
				end
			else
				print("没有了,开始退出")
				util.bacK()
			end
			
		elseif KF.MulfindcolorE(colors.states.sign_claim.签到红点 , true) then
		else
			print("签到没有红点,退出")
			return "power_up"
		end
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "sign_claim"
end

function M.achv_claim(sm , ctx)
	print("成就领取")
	sm.params.msgs = "成就领取"
	if ctx.resetNeeded then
		ctx.count = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	util.main_pop(ctx)
	print("当前界面: " .. page)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		if util.is_read("成就" , true) then
		else
			util.bacK()
			return "power_up"
		end
	elseif util.state_scene_get(sm.current) == "page" then
		print("成就界面")
		if KF.MulfindcolorE(colors.states.achv_claim.全部领取 , true) then
			ctx.count = ctx.count + 1
			if ctx.count >= 3 then
				util.close()
				return "power_up"
			end
		else
			util.close()
			return "power_up"
		end
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "achv_claim"
end

function M.task_claim(sm , ctx)
	print("任务奖励")
	sm.params.msgs = "任务奖励"
	if ctx.resetNeeded then
		
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		if util.is_read("主线" , true) then
		else
			util.bacK()
			return "power_up"
		end
	elseif util.state_scene_get(sm.current) == "page" then
		print("主线界面")
		
		if KF.MulfindcolorE(colors.states.task_claim.领取奖励 , true) then
		elseif util.is_read("主线任务列" , true) then
		else
			print("什么都没有找到呢")
			util.bacK()
			return "power_up"
			
		end
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "task_claim"
end

function M.神器检查(sm , ctx)
	print("神器检查")
	sm.params.msgs = "神器检查"
	if ctx.resetNeeded then
		
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		if util.is_read("神器" , true) then
		else
			util.bacK()
			return "power_up"
		end
	elseif util.state_scene_get(sm.current) == "page" then
		print("神器界面")
		
		if KF.MulfindcolorE(colors.states.神器检查.成长 , true) then
		elseif KF.MulfindcolorE(colors.states.神器检查.成长1 , true) then
		elseif KF.MulfindcolorE(colors.states.神器检查.可升级红点 , true) then
		elseif KF.MulfindcolorE(colors.states.神器检查.可升级红点1 , true) then
		elseif KF.MulfindcolorE(colors.states.神器检查.可交易确定 , true) then
		else
			util.bacK()
		end
	elseif KF.MulfindcolorE(colors.states.神器检查.可交易确定 , true) then
	elseif KF.MulfindcolorE(colors.states.神器检查.成长 , true) then
	elseif KF.MulfindcolorE(colors.states.神器检查.无成长界面 ) then
		print("没有成长界面")
		util.bacK()
		--elseif KF.MulfindcolorE(colors.states.神器检查.可交易确定 , true) then
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "神器检查"
end

function M.升级神器(sm , ctx)
	print("升级神器")
	sm.params.msgs = "升级神器"
	if ctx.resetNeeded then
		ctx.act = "检查神器"--采集
		ctx.当前制作 = "神器"--采集
		ctx.采集物选中 = false
		ctx.神器选中 = false
		ctx.没有红点 = 0
		ctx.找不到制作计次 = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	--是否可以成长或复原
	--是否是采集任务
	--是否是挂机任务
	--是否是
	sm.params.lv_up = true
	if sm.prev == "collect_map" then
		print("采集完成了,前往制造")
		if ctx.act == "采集" then
			ctx.act = "制造"
		end
		
	end
	
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		
		if ctx.act == "检查神器" then
			util.click_btn("menu")
		elseif ctx.act == "采集" then
			print("前往采集了")
			
			return "collect_map"
			
		elseif ctx.act == "制造" then
			print("前往制造了")
			util.click_btn("menu")
		else
			print("检查完成了")
			sm.params.lv_up = false
			return "main"
		end
		
	elseif page == "menu" then
		
		if ctx.act == "制造" then
			print("前往制造了")
			util.click_btn("制作")
		elseif ctx.act == "检查神器" then
			util.click_btn("神器")
		else
			util.bacK()
		end
		
	elseif util.state_scene_get(sm.current) == "制作" and ctx.act == "制造" then
		print("制作界面")
		
		if ctx.当前制作 == "采集物" then
			if ctx.采集物选中 == false then
				if KF.MulfindcolorE(colors.states.升级神器.采集物 , true) then
					ctx.采集物选中 = true
				elseif KF.MulfindcolorE(colors.states.升级神器.材料 , true) then
				else
					print("没有找到")
					KF.gn_精准滑动(70 , 634 , 124 , 138)
					
				end
				
			else
				print("采集物选中了, 点击制作了")
				if KF.MulfindcolorE(colors.states.升级神器.制作 ) then
					KF.RandrangTap(1071 , 579 , 1098 , 597 , "上限")
					sleep(1000)
					KF.TapE()
					sleep(3000)
				elseif KF.MulfindcolorE(colors.states.升级神器.中级亚麻 , true) then
				elseif KF.MulfindcolorE(colors.states.升级神器.中级宝石 , true) then
				elseif KF.MulfindcolorE(colors.states.升级神器.中级零件 , true) then
				else
					print("都没有找到呢")
					ctx.找不到制作计次 = ctx.找不到制作计次 + 1
					if ctx.找不到制作计次 >= 5 then
						--util.bacK()
						print("制作完成了, 返回")
						ctx.找不到制作计次 = 0
						
						util.bacK()
						ctx.act = "检查神器"
					end
				end
				
			end
		elseif ctx.当前制作 == "神器" then
			print("开始制作神器")
			if ctx.神器选中 == false then
				
				if KF.MulfindcolorE(colors.states.升级神器.神器选中 , true) then
					ctx.神器选中 = true
					
				elseif KF.MulfindcolorE(colors.states.升级神器.神器未选中 , true) then
					
				else
					print("没有找到")
					KF.gn_精准滑动(70 , 634 , 124 , 138)
					
				end
				
			else
				print("神器选中了,开始查找制作")
				if KF.MulfindcolorE(colors.states.升级神器.制作 ) then
					
					KF.TapE()
					sleep(3000)
				elseif KF.MulfindcolorE(colors.states.升级神器.神器选中制作 , true) then
					
				else
					print("没有找到可制作的神器")
					ctx.找不到制作计次 = ctx.找不到制作计次 + 1
					if ctx.找不到制作计次 >= 5 then
						--util.bacK()
						print("制作完成了, 返回")
						ctx.找不到制作计次 = 0
						ctx.当前制作 = "采集物"
						
					end
				end
				
			end
			
		else
			util.bacK()
			
		end
		
	elseif util.state_scene_get(sm.current) == "page" then
		print("神器界面")
		
		if ctx.act == "检查神器" then
			
			if KF.MulfindcolorE(colors.states.神器检查.成长 , true) then
				ctx.没有红点 = 0
			elseif KF.MulfindcolorE(colors.states.神器检查.成长1 , true) then
				ctx.没有红点 = 0
			elseif KF.MulfindcolorE(colors.states.神器检查.可升级红点 , true) then
				ctx.没有红点 = 0
			elseif KF.MulfindcolorE(colors.states.神器检查.可交易确定 , true) then
			elseif KF.MulfindcolorE(colors.states.神器检查.可升级红点1 , true) then
				ctx.没有红点 = 0
			else
				ctx.没有红点 = ctx.没有红点 + 1
			end
			
			if ctx.没有红点 >= 10 then
				ctx.没有红点 = 0
				ctx.act = "检查完成"
				util.bacK()
			end
		elseif ctx.act == "检查完成" then
			print("检查升级")
			util.bacK()
		end
		
	elseif KF.MulfindcolorE(colors.states.升级神器.制作结果 , true ) then
	elseif KF.MulfindcolorE(colors.main.神器升级界面 ) then
		
		if KF.MulfindcolorE(colors.states.神器检查.成长 , true) then
			
		else
			print("没有复原的")
			util.bacK()
		end
		
		if ctx.act == "检查红点" then
			
		elseif ctx.act == "检查升级" then
			print("检查神器精华升级")
			
		end
	elseif KF.MulfindcolorE(colors.states.神器检查.可交易确定 , true) then
	elseif KF.MulfindcolorE(colors.states.神器检查.成长 , true) then
	elseif KF.MulfindcolorE(colors.states.神器检查.成长1 , true) then
	elseif KF.MulfindcolorE(colors.states.神器检查.可交易确定 , true) then
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "升级神器"
end

function M.工会领取(sm , ctx)
	print("任务奖励")
	sm.params.msgs = "工会领取"
	if ctx.resetNeeded then
		ctx.count = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		if util.is_read("工会" , true) then
		else
			util.bacK()
			return "power_up"
		end
	elseif util.state_scene_get(sm.current) == "page" then
		print("工会界面")
		if util.is_read("工会行动" , true) then
		else
			util.bacK()
			return "power_up"
		end
		
	elseif KF.MulfindcolorE(colors.states.工会领取.行动界面 ) then
		
		if KF.MulfindcolorE(colors.states.工会领取.全部报告 , true) then
		elseif KF.MulfindcolorE(colors.states.工会领取.获得 , true) then
		elseif KF.MulfindcolorE(colors.states.工会领取.获得1 , true) then
		elseif KF.MulfindcolorE(colors.states.工会领取.全部获得 , true) then
			ctx.count = ctx.count + 1
			if ctx.count >= 3 then
				util.bacK()
			end
			KF.RandrangTap(351 , 651 , 422 , 675)
			
		elseif util.is_read("行动报告" , true) then
		else
			util.bacK()
		end
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "工会领取"
end

function M.瓦尔基里(sm , ctx)
	print("瓦尔基里")
	sm.params.msgs = "瓦尔基里"
	if ctx.resetNeeded then
		ctx.count = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		if util.is_read("瓦尔基里" , true) then
		else
			util.bacK()
			return "power_up"
		end
	elseif util.state_scene_get(sm.current) == "page" then
		print("瓦尔基里")
		if util.is_read_瓦尔() then
		else
			util.bacK()
			return "power_up"
		end
		
	elseif KF.MulfindcolorE(colors.states.瓦尔基里.登记符文 , true ) then
		
	elseif KF.MulfindcolorE(colors.states.瓦尔基里.确认登记 , true ) then
	elseif KF.MulfindcolorE(colors.states.瓦尔基里.信物登记界面 , true ) then
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "瓦尔基里"
end

function M.pet_set(sm , ctx)
	print("宠物设置")
	sm.params.msgs = "宠物设置"
	if ctx.resetNeeded then
		ctx.first_num = 0
		ctx.act = "同行"
		ctx.count = 0
		ctx.resetNeeded = false -- 标记已重置
		ctx.迪西点击计次 = 0
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		util.click_btn("pet")
	elseif util.state_scene_get(sm.current) == "page" then
		print("宠物界面,当前动作:  "..ctx.act)
		
		--开始识别宠物战力
		
		if ctx.act == "同行" then
			
			local areasC = {
				{name = "迪西儿一" , coords = {980 , 205 , 1015 , 253}} ,
				{name = "迪西儿二" , coords = {1086 , 202 , 1118 , 252}} ,
				{name = "迪西儿三" , coords = {1199 , 199 , 1225 , 242}} ,
				{name = "迪西儿四" , coords = {986 , 346 , 1010 , 390}} ,
				{name = "迪西儿五" , coords = {1088 , 345 , 1119 , 394}} ,
				{name = "迪西儿六" , coords = {1198 , 345 , 1225 , 392}}
			}
			
			local numbers = {} -- 存储数字
			
			for i , area in ipairs(areasC) do
				print("正在点击 " .. area.name .. ",坐标: " ..
				table.concat(area.coords , ","))
				KF.RandrangTap(area.coords[1] , area.coords[2] , area.coords[3] , area.coords[4] , areasC.name)
				sleep(500)
				ctx.迪西点击计次 = ctx.迪西点击计次 + 1
				KF.ScreenCapture()
				if ctx.迪西点击计次 >= 2then
					local index , intX , intY = findColor(1169,667,1236,697 , "a09070-151515" , 2 , 0.85)
					
					if intX > - 1 and intY > - 1 then
						print("========>拥有的卡片")
					else
						print("========>未拥有的卡片")
						ctx.迪西点击计次 = 0
						break
					end
					
				end
				sleep(500)
				local num = pow.ocr_zhanli_skin(35 , 225 , 121 , 249)
				numbers[i] = num
				
				-- 输出当前获取的数字
				print(">>> " .. area.name .. " 战力: " .. (num or "识别失败（nil）"))
				print("----------------------------------")
				
			end
			
			-- 2. 输出所有数字（汇总）
			print("\n===== 所有数字汇总 =====")
			for i , num in ipairs(numbers) do
				print(areasC[i].name .. ": " .. (num or "nil"))
			end
			
			-- 3. 找出最大值
			local max_num = - math.huge
			local max_index = 1
			for i , num in ipairs(numbers) do
				if num and num > max_num then
					max_num = num
					max_index = i
				end
			end
			
			-- 4. 输出并点击最大值
			print("\n===== 结果 =====")
			print("最大数字是 " .. max_num .. ",对应 " .. areasC[max_index].name)
			KF.RandrangTap(areasC[max_index].coords[1] , areasC[max_index].coords[2] ,
			areasC[max_index].coords[3] , areasC[max_index].coords[4] , areasC.name)
			print("已点击最大值区域")
			sleep(500)
			KF.RandrangTap(1178,668,1227,695 , "点击同行按钮")
			sleep(500)
			KF.ScreenCapture()
			sleep(500)
			pow.ocr_pet_cor("宠物")
			----------------------------------------------------------
			sleep(500)
			KF.RandrangTap(181 , 59 , 223 , 81 , "点击合成")
			sleep(1000)
			ctx.act = "合成"
			
		elseif ctx.act == "合成" then
			if KF.MulfindcolorE(colors.states.pet_set.合成_按钮 , true) then
			else
				KF.RandrangTap(328 , 658 , 392 , 667 , "自动登记")
				sleep(1000)
				ctx.count = ctx.count + 1
				if ctx.count >= 4 then
					ctx.count = 0
					ctx.act = "完成"
				end
			end
			
		else
			util.bacK()
			return "power_up"
			
		end
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	
	return "pet_set"
end

function M.skin_set(sm , ctx)
	print("人物皮肤")
	sm.params.msgs = "皮肤设置"
	if ctx.resetNeeded then
		ctx.first_num = 0
		ctx.act = "同行"
		ctx.count = 0
		ctx.resetNeeded = false -- 标记已重置
		ctx.人物点击计次 = 0
	end
	if sm.params.role == "" then
		print("当前角色为未识别,前去检查")
		return "check_role"
	end
	
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		util.click_btn("skin")
	elseif util.state_scene_get(sm.current) == "page" then
		print("人物皮肤")
		if ctx.act == "同行" then
			pow.click_role(sm)
			--开始识别宠物战力
			
			local areasB = {
				{name = "人物一" , coords = {980 , 205 , 1015 , 253}} ,
				{name = "人物二" , coords = {1086 , 202 , 1118 , 252}} ,
				{name = "人物三" , coords = {1199 , 199 , 1225 , 242}} ,
				{name = "人物四" , coords = {986 , 346 , 1010 , 390}} ,
				{name = "人物五" , coords = {1088 , 345 , 1119 , 394}} ,
				{name = "人物六" , coords = {1198 , 345 , 1225 , 392}}
			}
			
			local numbers = {} -- 存储数字
			
			for i , area in ipairs(areasB) do
				print("正在点击 " .. area.name .. ",坐标: " ..
				table.concat(area.coords , ","))
				KF.RandrangTap(area.coords[1] , area.coords[2] , area.coords[3] , area.coords[4] , areasB.name)
				sleep(500)
				ctx.人物点击计次 = ctx.人物点击计次 + 1
				KF.ScreenCapture()
				if ctx.人物点击计次 >= 2then
					local index , intX , intY = findColor(1121 , 666 , 1169 , 694 , "ab9b7a-151515" , 2 , 0.85)
					
					if intX > - 1 and intY > - 1 then
						print("========>拥有的卡片")
					else
						print("========>未拥有的卡片")
						ctx.人物点击计次 = 0
						break
					end
					
				end
				sleep(500)
				local num = pow.ocr_zhanli_skin(35 , 225 , 121 , 249)
				numbers[i] = num
				
				-- 输出当前获取的数字
				print(">>> " .. area.name .. " 战力: " .. (num or "识别失败（nil）"))
				print("----------------------------------")
				
			end
			
			-- 2. 输出所有数字（汇总）
			print("\n===== 所有数字汇总 =====")
			for i , num in ipairs(numbers) do
				print(areasB[i].name .. ": " .. (num or "nil"))
			end
			
			-- 3. 找出最大值
			local max_num = - math.huge
			local max_index = 1
			for i , num in ipairs(numbers) do
				if num and num > max_num then
					max_num = num
					max_index = i
				end
			end
			
			-- 4. 输出并点击最大值
			print("\n===== 结果 =====")
			print("最大数字是 " .. max_num .. ",对应 " .. areasB[max_index].name)
			KF.RandrangTap(areasB[max_index].coords[1] , areasB[max_index].coords[2] ,
			areasB[max_index].coords[3] , areasB[max_index].coords[4] , areasB.name)
			print("已点击最大值区域")
			sleep(500)
			KF.RandrangTap(1103 , 664 , 1187 , 692 , "点击应用按钮")
			sleep(500)
			KF.ScreenCapture()
			sleep(500)
			pow.ocr_pet_cor("人物")
			----------------------------------------------------------
			sleep(500)
			KF.RandrangTap(181 , 59 , 223 , 81 , "点击合成")
			sleep(1000)
			ctx.act = "合成"
			
		elseif ctx.act == "合成" then
			if KF.MulfindcolorE(colors.states.pet_set.合成_按钮 , true) then
			else
				KF.RandrangTap(328 , 658 , 392 , 667 , "自动登记")
				sleep(1000)
				ctx.count = ctx.count + 1
				if ctx.count >= 3 then
					ctx.count = 0
					ctx.act = "完成"
				end
			end
		else
			util.bacK()
			return "power_up"
		end
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	
	return "skin_set"
end

function M.mount_set(sm , ctx)
	print("坐骑设置")
	sm.params.msgs = "坐骑设置"
	if ctx.resetNeeded then
		ctx.first_num = 0
		ctx.now_set = "地面"
		ctx.count = 0
		ctx.resetNeeded = false -- 标记已重置
		ctx.点击计次 = 0
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		util.click_btn("mount")
	elseif util.state_scene_get(sm.current) == "page" then
		print("坐骑设置界面")
		if ctx.now_set == "地面" then
			KF.RandrangTap(41 , 63 , 99 , 87 , "点击第一个")
			
			local areas = {
				{name = "坐骑一" , coords = {975 , 137 , 1026 , 202}} ,
				{name = "坐骑二" , coords = {1084 , 137 , 1132 , 204}} ,
				{name = "坐骑三" , coords = {1184 , 129 , 1237 , 196}} ,
				{name = "坐骑四" , coords = {975 , 277 , 1020 , 347}} ,
				{name = "坐骑五" , coords = {1082 , 273 , 1123 , 345}} ,
				{name = "坐骑六" , coords = {1186 , 274 , 1231 , 334}}
			}
			
			local numbers = {} -- 存储数字
			
			for i , area in ipairs(areas) do
				print("正在点击 " .. area.name .. ",坐标: " ..
				table.concat(area.coords , ","))
				KF.RandrangTap(area.coords[1] , area.coords[2] , area.coords[3] , area.coords[4] , areas.name)
				sleep(500)
				ctx.点击计次 = ctx.点击计次 + 1
				KF.ScreenCapture()
				if ctx.点击计次 >= 2then
					local index , intX , intY = findColor(1115 , 663 , 1176 , 696 , "b6a582-151515" , 2 , 0.85)
					
					if intX > - 1 and intY > - 1 then
						print("========>拥有的卡片")
					else
						print("========>未拥有的卡片")
						ctx.点击计次 = 0
						break
					end
					
				end
				sleep(500)
				local num = pow.ocr_zhanli_skin(35 , 218 , 118 , 242)
				print("识别坐骑战力=-==============>"..num)
				numbers[i] = num
				
				print(">>> " .. area.name .. " 战力: " .. (num or "识别失败（nil）"))
				print("----------------------------------")
				
			end
			
			-- 2. 输出所有数字（汇总）
			print("\n===== 所有数字汇总 =====")
			for i , num in ipairs(numbers) do
				print(areas[i].name .. ": " .. (num or "nil"))
			end
			
			-- 3. 找出最大值
			local max_num = - math.huge
			local max_index = 1
			for i , num in ipairs(numbers) do
				if num and num > max_num then
					max_num = num
					max_index = i
				end
			end
			
			-- 4. 输出并点击最大值
			print("\n===== 结果 =====")
			print("最大数字是 " .. max_num .. ",对应 " .. areas[max_index].name)
			KF.RandrangTap(areas[max_index].coords[1] , areas[max_index].coords[2] ,
			areas[max_index].coords[3] , areas[max_index].coords[4] , areas.name)
			print("已点击最大值区域")
			sleep(500)
			KF.RandrangTap(1103 , 664 , 1187 , 692 , "点击同行按钮")
			sleep(500)
			KF.ScreenCapture()
			pow.ocr_pet_cor("坐骑")
			-----------------------------------
			ctx.点击计次 = 0
			KF.RandrangTap(177 , 61 , 218 , 82 , "点击空中")
			ctx.now_set = "空中"
		elseif ctx.now_set == "空中" then
			
			local areasA = {
				{name = "鹰一" , coords = {975 , 137 , 1026 , 202}} ,
				{name = "鹰二" , coords = {1084 , 137 , 1132 , 204}} ,
				{name = "鹰三" , coords = {1184 , 129 , 1237 , 196}} ,
				{name = "鹰四" , coords = {975 , 277 , 1020 , 347}} ,
				{name = "鹰五" , coords = {1082 , 273 , 1123 , 345}} ,
				{name = "鹰六" , coords = {1186 , 274 , 1231 , 334}}
			}
			
			local numbers = {} -- 存储数字
			
			for i , area in ipairs(areasA) do
				print("正在点击 " .. area.name .. ",坐标: " ..
				table.concat(area.coords , ","))
				KF.RandrangTap(area.coords[1] , area.coords[2] , area.coords[3] , area.coords[4] , areasA.name)
				sleep(500)
				ctx.点击计次 = ctx.点击计次 + 1
				KF.ScreenCapture()
				if ctx.点击计次 >= 2then
					local index , intX , intY = findColor(1115 , 663 , 1176 , 696 , "b6a582-151515" , 2 , 0.85)
					
					if intX > - 1 and intY > - 1 then
						print("========>拥有的卡片")
					else
						print("========>未拥有的卡片")
						ctx.点击计次 = 0
						break
					end
					
				end
				sleep(500)
				local num = pow.ocr_zhanli_skin(35 , 218 , 118 , 242)
				print("识别坐骑战力=-==============>"..num)
				numbers[i] = num
				
				-- 输出当前获取的数字
				print(">>> " .. area.name .. " 战力: " .. (num or "识别失败（nil）"))
				print("----------------------------------")
				
			end
			
			-- 2. 输出所有数字（汇总）
			print("\n===== 所有数字汇总 =====")
			for i , num in ipairs(numbers) do
				print(areasA[i].name .. ": " .. (num or "nil"))
			end
			
			-- 3. 找出最大值
			local max_num = - math.huge
			local max_index = 1
			for i , num in ipairs(numbers) do
				if num and num > max_num then
					max_num = num
					max_index = i
				end
			end
			
			-- 4. 输出并点击最大值
			print("\n===== 结果 =====")
			print("最大数字是 " .. max_num .. ",对应 " .. areasA[max_index].name)
			KF.RandrangTap(areasA[max_index].coords[1] , areasA[max_index].coords[2] ,
			areasA[max_index].coords[3] , areasA[max_index].coords[4] , areasA.name)
			print("已点击最大值区域")
			sleep(500)
			KF.RandrangTap(1103 , 664 , 1187 , 692 , "点击同行按钮")
			sleep(500)
			KF.ScreenCapture()
			pow.ocr_pet_cor("飞行")
			---------------------------------------------------------------------
			KF.RandrangTap(314 , 61 , 354 , 76 , "合成")
			sleep(1000)
			ctx.now_set = "合成"
			
		elseif ctx.now_set == "合成" then
			if KF.MulfindcolorE(colors.states.pet_set.合成_按钮 , true) then
			else
				KF.RandrangTap(328 , 658 , 392 , 667 , "自动登记")
				sleep(1000)
				ctx.count = ctx.count + 1
				if ctx.count >= 4 then
					ctx.count = 0
					ctx.now_set = "完成"
				end
			end
		else
			util.bacK()
			return "power_up"
		end
		--开始识别宠物战力
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	
	return "mount_set"
end

function M.back(sm , ctx)
	print("设置回城")
	sm.params.msgs = "设置回城"
	if ctx.resetNeeded then
		ctx.set_back = false
		ctx.click_count = 0
		ctx.back_count = 0
		ctx.auto_back = true
		ctx.click_back = false
		ctx.n = 20
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	if sm.params.lv < 0 then
		return "main"
	end
	util.main_pop(ctx)
	if page == "main" then
		local ret = KF.findImageSafe(240 , 4 , 280 , 49 , "城内_亮.png|城内_暗.png")
		if ret > - 1 then
			print("已经在城内")
			if ret == 1 then
				print("城内_暗,点击")
				KF.Tap(KF.c_x , KF.c_y)
				sleep(1000)
			end
			if sm.cache.no_hp then
				
				ctx.n = ctx.n - 1
				print("等待回血完成: "..ctx.n )
				sm.params.msgs = "等待回血完成: "..ctx.n
				if ctx.n == 0 then
					sm.cache.no_hp = nil
					
					return "assign_task"
				end
				
			else
				return "power_up"
			end
			
		elseif KF.findImageSafe(756 , 579 , 985 , 653 , "回城_快捷栏.png") > - 1 and ctx.auto_back then
			ctx.set_back = true
			print("找到回城券点击计次 :" ..ctx.click_count )
			
			if ctx.click_count >= 3 then
				print("回城券没有了, 回城失败,手动回城")
				ctx.auto_back = false
			else
				KF.Tap(KF.c_x , KF.c_y)
				sleep(2000)
			end
			ctx.click_count = ctx.click_count + 1
		elseif ctx.auto_back == false then
			print("手动回城")
			
			if ctx.click_back == false then
				KF.RandrangTap(57 , 22 , 118 , 30 , "小地图")
			else
				print("已经点击了手动回城: "..ctx.back_count)
				ctx.back_count = ctx.back_count + 1
				if ctx.back_count > 20 then
					print("手动回城超时,重新点击")
					ctx.click_back = false
					ctx.back_count = 0
				end
				
			end
			
		end
		
		if KF.findImageSafe(866 , 34 , 1135 , 85 , "战斗设置界面.png") > - 1 and ctx.set_back == false then
			print("快捷设置界面")
			--1023,50,1074,57
			if KF.findImageSafe(845 , 259 , 1241 , 543 , "回城_快设置.png") > - 1 then
				print("找到回城券,点击设置")
				KF.Tap(KF.c_x , KF.c_y)
				sleep(1000)
				
				KF.Tap(830 , 621)
				sleep(1000)
				util.bacK()
				
			else
				print("背包没有回城券")
				util.bacK()
				ctx.auto_back = false
			end
			ctx.set_back = true
			
		else
			if ctx.set_back == false then
				util.click_btn("minset")
				
			end
			print("需要设置城")
		end
	elseif page == "death" then
		
		KF.RandrangTap(590 , 633 , 695 , 659 , "点击复活")
	elseif page == "map" and ctx.auto_back == false then
		print("需要进行手动回城?")
		
		if pow.back() then
			ctx.click_back = true
		end
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "back"
end

function M.store_buy(sm , ctx)
	print("商店购买")
	sm.params.msgs = "商店购买"
	if ctx.resetNeeded then
		ctx.now_way = "杂货"--杂货
		ctx.now_buy = "药水"
		ctx.tap_public = false
		ctx.tap_count = 0
		ctx.is_back = false
		ctx.seen_skills = {}
		ctx.swipe_count = 0
		ctx.find_count = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		if ctx.is_back == false then
			print("查看是否在城内")
			local ret = KF.findImageSafe(240 , 4 , 280 , 49 , "城内_亮.png|城内_暗.png" , 0.9)
			if ret == - 1 then
				print("未在城内")
				
				util.back_city(sm)
			else
				print(ret)
				if ret == 1 then
					print("城内_暗,点击")
					KF.Tap(KF.c_x , KF.c_y)
					sleep(1000)
				end
				ctx.is_back = true
			end
		end
		
		if ctx.now_way == "完成" then
			
			print("购买完毕,退出")
			util.close()
			return "power_up"
		else
			
			if pow.find_way(ctx.now_way ) == false then
				print("进入查找暗")
				if KF.MulfindcolorE(colors.main.城内_暗 , true) then
					
				end
				print("没有找到?")
				if ctx.now_way == "技能" then
					ctx.find_count = ctx.find_count + 1
					if ctx.find_count >= 5 then
						ctx.find_count = 0
						ctx.now_way = "完成"
						
					end
				end
				
			end
			
		end
		
	elseif KF.findImageSafe(31 , 12 , 171 , 48 , "技能界面.png|杂货界面.png") == 1 then
		print("杂货商店界面")
		if ctx.now_way == "完成" then
			
			print("购买完毕,退出")
			util.close()
			return "power_up"
		end
		
		if sm.params.set_buy == true then
			if KF.MulfindcolorE(colors.states.store_buy.购买按钮 , true) then
				print("购买完成")
				ctx.now_way = "技能"
				util.bacK()
			else
				KF.RandrangTap(258 , 669 , 349 , 685 , "批量购买")
				ctx.tap_count = ctx.tap_count + 1
				if ctx.tap_count > 2 then
					ctx.tap_count = 0
					print("没有需要购买的物品,退出")
					ctx.now_way = "技能"
					util.bacK()
				end
			end
			
		elseif util.state_scene_get(sm.current) == "批量购买" then
			
			print("当前购买: "..ctx.now_buy)
			print("批量购买界面?")
			if ctx.now_buy == "完成" then
				KF.RandrangTap(710 , 587 , 807 , 605 , "设置保存")
				KF.RandrangTap(905 , 142 , 927 , 166 , "关闭")
				
				sm.params.set_buy = true
			else
				print("开始设置批量购买/")
				
				pow.set_buy(ctx , sm)
			end
		elseif util.state_scene_get(sm.current) == "输入数字" then
			pow.set_buy_num(ctx , sm)
		else
			print("设置批量购买")
			KF.RandrangTap(107 , 669 , 175 , 686 , "设置批量购买")
		end
	elseif KF.findImageSafe(31 , 12 , 171 , 48 , "技能界面.png|杂货界面.png") == 0 then
		print("技能商人界面喽")
		if ctx.now_way == "完成" then
			
			print("购买完毕,退出")
			util.close()
			return "power_up"
		end
		
		pow.buy_skil1(ctx)
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "store_buy"
end

function M.bag_save(sm , ctx)
	print("存包")
	sm.params.msgs = "仓库存包"
	if ctx.resetNeeded then
		
		ctx.find_count = 0
		ctx.find_way_count = 0
		ctx.now_save = false
		ctx.is_back = false
		ctx.swiche = false
		ctx.点击存仓 = false
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		if ctx.is_back == false then
			print("查看是否在城内")
			local ret = KF.findImageSafe(240 , 4 , 280 , 49 , "城内_亮.png|城内_暗.png" , 0.9)
			if ret == - 1 then
				print("未在城内")
				util.back_city(sm)
				
			else
				print(ret)
				if ret == 1 then
					print("城内_暗,点击")
					KF.Tap(KF.c_x , KF.c_y)
					sleep(1000)
				end
				ctx.is_back = true
			end
		end
		print("开始查找仓库: "..ctx.find_way_count )
		
		if pow.find_way("仓库" ) == false then
			ctx.find_way_count = ctx.find_way_count + 1
			if KF.MulfindcolorE(colors.main.城内_暗 , true) then
				
			end
			
			if ctx.find_way_count >= 3 then
				print("没有找到仓库,超时了 ")
				showControlBar(true)
				return "power_up"
			end
			KF.gn_精准滑动(152 , 66 , 158 , 177)
			
		end
	elseif KF.findImageSafe(28 , 11 , 161 , 49 , "仓库界面.png" , 0.9) > - 1 then
		print("仓库界面")
		showControlBar(false)
		if ctx.swiche == false then
			pow.swich_item(ctx)
			ctx.swiche = true
			
		end
		
		if ctx.点击存仓 == false and ctx.swiche then
			print("开始点击存仓")
			KF.RandrangTap(294 , 684 , 311 , 700)
			ctx.点击存仓 = true
			return
		end
		
		local 背包格子 = KF.bag_iter(7 , 4 , 57 , 57 , 16 , 16 , 951 , 163)
		for _ , 格子 in ipairs(背包格子) do
			print(string.format(
			"格子(%d, %d):x1=%d, y1=%d, x2=%d, y2=%d" ,
			格子.行 , 格子.列 , 格子.x1 , 格子.y1 , 格子.x2 , 格子.y2
			))
			
			if pow.find_miss(格子.x1 , 格子.y1 , 格子.x2 , 格子.y2) == false then
				if KF.findImageSafe( 格子.x1 , 格子.y1 , 格子.x2 , 格子.y2 , "可交易.png|钥匙.png|印章.png" , 0.8) > - 1 then
					print("可以交易")
				else
					tap(格子.x1 + 30 , 格子.y1 + 30)
					
					sleep(500)
					KF.ScreenCapture()
					sleep(300)
				end
			else
				print("空格")
				break
			end
			
		end
		ctx.find_count = ctx.find_count + 1
		KF.RandrangTap(959 , 677 , 978 , 694 , "整理")
		if ctx.find_count >= 5 then
			util.bacK()
			showControlBar(true)
			return "power_up"
		end
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "bag_save"
end

function M.skill_study(sm , ctx)
	print("技能学习")
	sm.params.msgs = "技能学习"
	if ctx.resetNeeded then
		ctx.click_右边 = false
		ctx.click_左边 = false
		ctx.count = 0
		ctx.swipe_count = 0
		ctx.滑动 = false
		ctx.向上滑动 = true
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		if util.is_read("技能" , true) then
		else
			util.bacK()
			return "power_up"
		end
	elseif util.state_scene_get(sm.current) == "page" then
		print("技能界面")
		
		if KF.MulfindcolorE(colors.states.skill_study.学习按钮 , true) then
		elseif util.is_read("技能左" , true) then
			ctx.click_左边 = true
		elseif util.is_read("技能右" , true) then--
			print("技能右边点击额")
			ctx.click_右边 = true
		elseif util.is_read("技能上" , true) then
			ctx.click_右边 = false
		else
			
			print("没有需要学习的技能")
			util.close()
			return "power_up"
		end
		
		if ctx.click_左边 == false and ctx.click_右边 == true then
			print("点击了右边但是找不到左边")
			
			ctx.count = ctx.count + 1
			if ctx.count >= 3 then
				ctx.count = 0
				
				ctx.滑动 = true
				
			end
			
		end
		if ctx.滑动 then
			if ctx.向上滑动 then
				print("开始向上滑动: "..ctx.swipe_count)
				KF.gn_精准滑动(1071 , 247 , 1138 , 458)
				ctx.swipe_count = ctx.swipe_count + 1
				if ctx.swipe_count >= 3 then
					ctx.swipe_count = 0
					ctx.向上滑动 = false
				end
			else
				print("开始向下滑动: "..ctx.swipe_count)
				KF.gn_精准滑动(1147 , 304 , 1154 , 219)
				ctx.swipe_count = ctx.swipe_count + 1
				if ctx.swipe_count >= 6 then
					ctx.swipe_count = 0
					ctx.向上滑动 = true
					print("向下滑动超时, 重新往上滑动")
				end
			end
			
		end
		
	elseif KF.MulfindcolorE(colors.states.skill_study.学习按钮_中 , true) then
	elseif KF.MulfindcolorE(colors.states.skill_study.强化按钮 , true) then
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "skill_study"
end

function M.check_role(sm , ctx)
	print("角色检查")
	sm.params.msgs = "角色检查"
	if ctx.resetNeeded then
		
		ctx.resetNeeded = false -- 标记已重置
	end
	
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		KF.RandrangTap(384 , 255 , 411 , 273 , "技能")
	elseif util.state_scene_get(sm.current) == "page" then
		showControlBar(false)
		local ret = pow.check_rose()
		if ret then
			print("当前角色: "..ret)
			sm.params.role = ret
			
			util.close()
			showControlBar(true)
			return "skin_set"
		else
			util.bacK()
		end
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "check_role"
end

function M.gear_up(sm , ctx)
	print("装备强化")
	sm.params.msgs = "装备强化"
	if ctx.resetNeeded then
		ctx.step = "first_ocr"--clean ---ocr--
		ctx.ocr_first = false--clean ---ocr--
		ctx.arr = {}
		
		ctx.resetNeeded = false -- 标记已重置
	end
	
	--[===[while true do
	local ret = pow.ocr_select_zhuangbei()
	if ret then
	print("当前数量: "..#ret)
	end
	
	
	print(pow.inRect(959,155 , 963, 155, 1026, 217))
	sleep(1000)
	end]===]
	
	--[===[
	第一步筛选 已经穿戴装备
	第二步筛选  绿色装备
	第三步 筛选 强化等级未达到6的
	第四步 点击之后筛选同类装备
	步骤
	1. 1-2-3步骤筛选在未加入装备的时候进行
	把需要强化的加入数组
	2. 点击数组内需要强化的装备
	同时筛选可同时强化的装备,加入坐标已点击的
	点击之后加入材料
	3.强化完成,清空装备
	重复执行第二步]===]
	util.set_action(sm , "强化穿戴装备")
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		util.click_btn("铁匠铺")
	elseif pow.other_page() == "强化" then
		print("铁匠铺")
		--切换多重强化
		if pow.slect_ups () then
			
			if ctx.step == "clean" then
				KF.RandrangTap(826 , 85 , 857 , 115 , "清空")
				sleep(1000)
				KF.RandrangTap(1016 , 113 , 1045 , 133 , "装备列表")
				ctx.step = "ocr"
				if ctx.ocr_first == false then
					ctx.step = "first_ocr"
				else
					ctx.step = "next_ocr"
				end
			elseif ctx.step == "first_ocr" then
				--筛选穿戴, 绿色, 强化等级未达到6的坐标
				print("开始识别")
				ctx.arr = findPicAllPoint(932 , 139 , 1277 , 457 , "已穿戴.png" , 0.9)
				print(ctx.arr)
				pow.sort_grid(ctx.arr)
				if ctx.arr ~= nil and #ctx.arr > 0 then
					print("穿戴装备数量:" ..#ctx.arr)
					
					for n = #ctx.arr , 1 , - 1 do
						print("已经穿戴的装备pos:" , n , ctx.arr[n].x , ctx.arr[n].y)
						local x1 , y1 , x2 , y2 = ctx.arr[n].x + 35 , ctx.arr[n].y + 42 - 3 , ctx.arr[n].x + 61 , ctx.arr[n].y + 67 - 3
						--local a , b , c , d = ctx.arr[n].x + 1 , ctx.arr[n].y + 48 , ctx.arr[n].x +15 , ctx.arr[n].y + 57
						local c_ret , c_x , c_y = - 1 , - 1 , - 1
						
						--958 307
						--959,355,973,364
						
						local number = getColorNum(x1 , y1 , x2 , y2 , "363637-151515" , 0.95)
						print("装备颜色值" , number)
						--998,198,1016,210
						--c_ret , c_x , c_y = findImage(a , b , c , d , "装备标识_绿.png" , 0.9)
						if number < 250 then
							local num = pow.ocr_强化等级(x1 , y1 , x2 , y2)
							if num then
								print("有强化标识,开始识别等级")
								--[===[local lv = KF.Aocr_num(x1 , y1 , x2 , y2)
								print("当前强化等级"..lv)]===]
								if tonumber(num) >= 6 then
									print("当前强化等级大于6.移除数组")
									table.remove(ctx.arr , n)
								end
								
							else
								print("该装备未强化")
							end
							
						else
							
							print("非绿色装备.移除数组")
							table.remove(ctx.arr , n)
						end
						
						--958,154
						--993,196,1019,211
						sleep(200)
					end
					print("完成喽-----")
					if #ctx.arr > 0 then
						ctx.step = "加入装备"
						print("需要强化装备数量:" ..#ctx.arr)
						print("开始加入装备进行强化了")
					else
						print("没有可以强化的装备了")
						util.close()
						return "power_up"
					end
				else
					print("没有已经穿戴的装备")
					util.close()
					return "power_up"
					
				end
			elseif ctx.step == "加入装备" then
				for j = #ctx.arr , 1 , - 1 do
					--print("有" , #ctx.arr , "件装备需要强化")
					print("已经穿戴的装备pos:" , j , ctx.arr[j].x , ctx.arr[j].y)
					
					local c_x , c_y = ctx.arr[j].x , ctx.arr[j].y
					KF.Tap(ctx.arr[j].x + 20 , ctx.arr[j].y + 20)
					--识别到的, 移除数据
					table.remove(ctx.arr , j)
					
					sleep(1000)
					--开始识别框
					
					local baseL , baseT = 943 , 146
					local ret = pow.ocr_select_zhuangbei()
					
					if ret then
						print("当前装备框: "..#ret)
						for inde3 , value3 in ipairs(ret) do
							local x1 = baseL + value3[1]
							local y1 = baseT + value3[2]
							local x2 = x1 + value3[3]
							local y2 = y1 + value3[4]
							print("当前可选装备数量: "..#ctx.arr)
							print("当前框坐标: " , x1 , y1 , x2 , y2)
							--这是可以点击的框
							for i = #ctx.arr , 1 , - 1 do
								--点击--然后筛选同类
								print("二次遍历坐标: "..ctx.arr[i].x , ctx.arr[i].y )
								
								if pow.inRect(ctx.arr[i].x , ctx.arr[i].y , x1 , y1 , x2 , y2) then
									print("该坐标,在范围内")
									KF.Tap(ctx.arr[i].x + 20 , ctx.arr[i].y + 20)
									print("点击加入了,移除")
									
									table.remove(ctx.arr , i)
								else
									print("当前坐标,不在该范围内")
								end
							end
							
						end
						
					end
					
					ctx.step = "加入强化材料"
					break
					sleep(1000)
				end
			elseif ctx.step == "加入强化材料" then
				print("同类型都加入了,开始强化")
				print("剩余装备: " , #ctx.arr)
				KF.RandrangTap(1171 , 103 , 1200 , 123)
				sleep(1000)
				KF.RandrangTap(970 , 165 , 999 , 188)
				sleep(1000)
				KF.RandrangTap(785 , 614 , 805 , 639)
				
				ctx.step = "开始强化"
			elseif ctx.step == "开始强化" then
				
				if KF.MulfindcolorE(colors.states.gear_up.强化完毕_暗) then
					if ctx.arr and #ctx.arr > 0 then
						ctx.step = "加入装备"
						KF.RandrangTap(1016 , 113 , 1045 , 133 , "装备列表")
						sleep(1000)
					else
						ctx.step = "强化完成"
					end
				else
					KF.RandrangTap(564 , 669 , 729 , 688)
					sleep(5000)
				end
			else
				print("强化完毕了 ")
				util.close()
				return "power_up"
				
			end
			
		end
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "gear_up"
end

function M.illub_set(sm , ctx)
	print("装备图鉴")
	sm.params.msgs = "装备图鉴"
	if ctx.resetNeeded then
		ctx.click = false
		ctx.resetNeeded = false -- 标记已重置
	end
	
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		if util.is_read("图鉴" , true) then
		else
			util.bacK()
			return "power_up"
		end
	elseif util.state_scene_get(sm.current) == "page" then
		print("图鉴界面")
		if ctx.click == false then
			KF.RandrangTap(181 , 51 , 210 , 82 , "点击玩法")
			ctx.click = true
		else
			if KF.MulfindcolorE(colors.states.illub_set.登记优先 , true) then
			elseif KF.MulfindcolorE(colors.states.illub_set.登记 , true) then
			elseif util.is_read("图鉴中" , true) then
			elseif util.is_read("图鉴左" , true) then
			elseif util.is_read("图鉴上" , true) then
			else
				util.close()
				return "power_up"
			end
		end
		
	elseif KF.MulfindcolorE(colors.states.illub_set.完成收集品 , true) then
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "illub_set"
end

function M.set_auto(sm , ctx)
	print("设置自动用药")
	sm.params.msgs = "设置自动用药"
	if ctx.resetNeeded then
		ctx.act = "查找快捷栏"
		ctx.set_传送 = true
		ctx.set_回城 = true
		
		ctx.set_pot = true
		ctx.resetNeeded = false -- 标记已重置
	end
	
	util.set_action(sm , "设置自动使用")
	util.ocr_lv(sm , ctx)
	local page = util.page_get()
	print("当前界面: " .. page.."当前动作: "..ctx.act)
	util.main_pop(ctx)
	if page == "main" then
		
		if ctx.act == "查找快捷栏" then
			if KF.findImageSafe(865 , 587 , 956 , 651 , "传送券.png" , 0.9) > - 1 then
				ctx.set_传送 = false
				print("传送券已经设置快捷")
			else
				print("没有找到传送券")
			end
			if KF.findImageSafe(801 , 597 , 850 , 649 , "回城券_快捷.png" , 0.9) > - 1 then
				ctx.set_回城 = false
				print("回城券已经设置快捷")
			else
				print("没有找到回城券")
			end
			if ctx.set_传送 then
				ctx.act = "set_传送"
			elseif ctx.set_回城 then
				ctx.act = "set_回城"
			else
				ctx.act = "usepot"
			end
			return
		end
		
		if util.state_scene_get(sm.current) == "page" then
			print("快捷设置界面")
			if sm.params.lv >= 25 and ctx.set_pot then
				print("需要设置中红药使用了")
				ctx.act = "set_pot"
				
			end
			KF.ScreenCapture()
			sleep(100)
			if ctx.act == "set_传送" then
				if KF.findImageSafe(851 , 260 , 1237 , 554 , "传送_设置.png" ) > - 1 then
					KF.TapE()
					sleep(1000)
					KF.Tap(905 , 623)
					sleep(1000)
					
					if ctx.set_回城 then
						ctx.act = "set_回城"
					else
						ctx.act = "usepot"
					end
				else
					print("没有找到传送券")
					return "store_buy"
				end
				
			elseif ctx.act == "set_回城" then
				if KF.findImageSafe(851 , 260 , 1237 , 554 , "回城_设置.png" ) > - 1 then
					KF.TapE()
					sleep(1000)
					KF.Tap(825 , 613)
					sleep(1000)
					
					ctx.act = "usepot"
					
				else
					print("没有找到回城券")
					return "store_buy"
				end
				
			elseif ctx.act == "usepot" then
				if sm.cache.use_pot then
					ctx.act = "setAuto"
				else
					KF.RandrangTap(886 , 94 , 925 , 109 , "消耗品")
					KF.gn_精准滑动(1032 , 178 , 1130 , 180)
					
					if sm.params.lv >= 25 then
						ctx.act = "del_minipot"
					else
						ctx.act = "setAuto"
					end
					
				end
				
			elseif ctx.act == "del_minipot" then
				print("需要删除小药水了")
				
				if KF.MulfindcolorE(colors.states.set_auto.低级药水界面 ) then
					KF.RandrangTap(725 , 560 , 743 , 583 , "删除")
				elseif KF.findImageSafe(845 , 255 , 1260 , 554 , "小药水.png" , 0.9) > - 1 then
					KF.TapE()
				else
					ctx.act = "setAuto"
				end
				
			elseif ctx.act == "set_pot" then
				print("设置中红到快捷栏")
				if KF.findImageSafe(845 , 255 , 1260 , 554 , "中红_快速.png" , 0.9) > - 1 then
					KF.TapE()
					sleep(1000)
					KF.Tap(865 , 659)
					
				end
				ctx.set_pot = false
				print("设置完成了")
				ctx.act = "usepot"
			elseif ctx.act == "setAuto" then
				pow.set_auto_pot(sm)
				KF.RandrangTap(1167 , 91 , 1197 , 111 , "消耗品")
				if sm.cache.set_auto then
					print("战斗范围已经设置过,完成")
					ctx.act = "finsh"
				else
					ctx.act = "set_range"
				end
				
			elseif ctx.act == "set_range" then
				print("设置战斗范围")
				KF.gn_精准滑动(1088 , 161 , 1184 , 160)
				sleep(1000)
				KF.gn_精准滑动(1074 , 228 , 1186 , 227)
				sleep(1000)
				sm.cache.set_auto = true
				ctx.act = "finsh"
			elseif ctx.act == "finsh" then
				util.bacK()
				return "power_up"
			end
			
		else
			if sm.params.lv >= 25 and pow.check_pot() and ctx.set_pot then
				ctx.set_pot = false
				print("找到中红药,不需要设置")
			else
				print("没有找到, 需要设置")
			end
			
			util.click_btn("minset")
			
		end
	elseif KF.MulfindcolorE(colors.states.set_auto.删除界面 ) then
		KF.RandrangTap(810 , 389 , 838 , 403)
		sleep(1000)
		KF.RandrangTap(703 , 461 , 769 , 471)
		
		ctx.act = "setAuto"
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "set_auto"
end

function M.开通交易(sm , ctx)
	print("开通交易")
	
	if ctx.resetNeeded then
		ctx.click = false
		ctx.num = - 1
		ctx.last_num = - 1
		ctx.act = "切换视角"
		ctx.find_立即传送 = 0
		ctx.find_TPnpc_count = 0
		ctx.find_npc_count = 0
		ctx.find_way_count = 0
		ctx.map_click_count = 0
		ctx.auto_count = 0
		ctx.find_ = 0
		ctx.swipe_ = false
		ctx.resetNeeded = false -- 标记已重置
	end
	sm.params.msgs = "开通交易: "..ctx.act
	local page = util.page_get()
	print("当前界面: " .. page.."当前任务: "..ctx.act)
	util.main_pop(ctx)
	if page == "main" then
		if ctx.act == "切换视角" then
			if KF.findImageSafe(11 , 567 , 69 , 621 , "视角.png" , 0.9) > - 1 then
				print("视角切换成功")
				ctx.act = "识别任务"
			else
				KF.RandrangTap(32 , 585 , 50 , 604 , "切换视角")
			end
		elseif ctx.act == "识别任务" then
			util.click_btn("menu")
			ctx.find_ = 0
			ctx.find_立即传送 = 0
			ctx.find_TPnpc_count = 0
			ctx.find_npc_count = 0
			ctx.find_way_count = 0
			ctx.map_click_count = 0
			ctx.auto_count = 0
			ctx.swipe_ = false
		elseif ctx.act == "查找npc" then
			if KF.findImageSafe(11 , 567 , 69 , 621 , "视角.png" , 0.9) > - 1 then
				print("视角切换成功")
				
			else
				KF.RandrangTap(32 , 585 , 50 , 604 , "切换视角")
			end
			
			if ctx.num == 4 then
				print("第四个任务了,开始自动战斗 "..ctx.auto_count)
				if util.is_auto() then
					ctx.auto_count = ctx.auto_count + 1
					if ctx.auto_count >= 15 then
						ctx.act = "识别任务"
					end
				else
					print("开启自动战斗")
					KF.RandrangTap(993 , 615 , 1001 , 625)
				end
				
			else
				if KF.findImageSafe(233 , 53 , 1028 , 634 , "紫色npc.png|ico.png" , 0.9) > - 1 then
					KF.TapE()
					sleep(8000)
					ctx.act = "识别任务"
				else
					print("没有找到npc")
					KF.gn_精准滑动(346 , 411 , 600 , 431)
					--KF.gn_精准滑动(434 , 415 , 800 , 360)
					--KF.gn_精准滑动(434 , 415 , 984 , 360)
				end
			end
			ctx.find_ = ctx.find_ + 1
			if ctx.find_ >= 15 then
				print("查找超时,")
				ctx.act = "识别任务"
				ctx.find_ = 0
			end
			sleep(1000)
		elseif ctx.act == "点击寻路" or ctx.act == "寻路中" then
			--点击小地图
			util.click_minmap()
		elseif ctx.act == "完成" then
			return "power_up"
		end
		
	elseif page == "menu" then
		util.click_btn("传奇")
	elseif util.state_scene_get(sm.current) == "page" then
		print("传奇界面")
		
		if KF.MulfindcolorE(colors.states.开通交易.丢失的物品 ) then
			--识别任务
			
			local x , y = KF.Aocr_fid_str_retry(1036 , 223 , 1122 , 267 , "完成" )
			if x > - 1 then
				print("任务完成")
				KF.RandrangTap(1091 , 659 , 1162 , 674)
				sleep(1000)
				KF.RandrangTap(1091 , 659 , 1162 , 674)
				util.close()
				ctx.act = "完成"
			else
				if pow.ocr_cq(ctx) then
					KF.TapE()
					
					ctx.act = "查找传送"
				end
			end
			
		else
			KF.RandrangTap(18 , 289 , 91 , 309)
			sleep(1000)
			KF.RandrangTap(996 , 288 , 1063 , 377)
			
		end
	elseif page == "map" then
		--传送或点击坐标寻路
		
		if ctx.num > - 1 then
			print("判断需要点击或传送")
			pow.map_click(ctx)
		else
			print("地图未识别,返回")
			util.bacK()
		end
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "开通交易"
end

function M.觉醒技能(sm , ctx)
	print("觉醒技能")
	
	if ctx.resetNeeded then
		ctx.click = false
		ctx.num = - 1
		ctx.act = "切换视角"
		ctx.find_立即传送 = 0
		ctx.find_TPnpc_count = 0
		ctx.find_npc_count = 0
		ctx.find_way_count = 0
		ctx.map_click_count = 0
		ctx.auto_count = 0
		ctx.swipe_ = false
		ctx.find_ = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	sm.params.task = "觉醒技能"
	sm.params.msgs = ctx.act
	local page = util.page_get()
	util.main_pop(ctx)
	print("当前界面: " .. page.."当前任务: "..ctx.act)
	if page == "main" then
		sm.params.pop_count = 0
		
		if ctx.act == "切换视角" then
			if KF.findImageSafe(11 , 567 , 69 , 621 , "视角.png" , 0.9) > - 1 then
				print("视角切换成功")
				ctx.act = "识别任务"
			else
				KF.RandrangTap(32 , 585 , 50 , 604 , "切换视角")
			end
		elseif ctx.act == "识别任务" then
			if KF.findImageSafe(1057 , 62 , 1149 , 225 , "觉醒_标识.png" , 0.9) > - 1 then
				print("开始点击?")
				KF.TapE()
				sleep(1000)
			else
				util.click_btn("menu")
			end
			ctx.find_ = 0
			ctx.find_立即传送 = 0
			ctx.find_TPnpc_count = 0
			ctx.find_npc_count = 0
			ctx.find_way_count = 0
			ctx.map_click_count = 0
			ctx.auto_count = 0
			ctx.swipe_ = false
		elseif ctx.act == "查找npc" then
			
			if KF.findImageSafe(11 , 567 , 69 , 621 , "视角.png" , 0.9) > - 1 then
				print("视角切换成功")
				
			else
				KF.RandrangTap(32 , 585 , 50 , 604 , "切换视角")
			end
			
			ctx.find_ = ctx.find_ + 1
			print("查找npc: "..ctx.find_)
			if ctx.find_ >= 15 and ctx.num ~= 8 and ctx.num ~= 9 then
				print("查找超时,")
				ctx.act = "识别任务"
				ctx.find_ = 0
			end
			
			if ctx.num == 4 and ctx.swipe_ == false then
				print("第四个任务了,开始自动战斗 "..ctx.auto_count)
				--tap(1225 , 372)--取消坐骑
				
				--[===[sleep(1000)
				print("开始滑动")
				swipe(179 , 552 , 179 , 552 - 20 , 900)
				sleep(2000)
				swipe(179 , 552 , 179 + 30 , 552 , 300)
				sleep(2000)]===]
				--大
				KF.Tap(1225 , 373)
				sleep(1000)
				KF.gn_精准滑动(195 , 510 , 195 + 10 , 510 - 30)
				sleep(1000)
				KF.Tap(1225 , 373)
				sleep(1000)
				ctx.swipe_ = true
				return
			end
			print("开始?")
			if ctx.num == 6 and ctx.swipe_ == false then
				print("需要滑动了")
				tap(1225 , 372)--取消坐骑
				sleep(1000)
				print("开始滑动")
				swipe(179 , 552 , 179 , 552 - 20 , 800)
				--KF.gn_精准滑动(179,552,179,552-5)\
				sleep(3000)
				swipe(179 , 552 , 179 + 30 , 552 , 1500)
				sleep(2000)
				print("开始查找手掌")
				ctx.swipe_ = true
				return
			end
			
			if ctx.num == 8 or ctx.num == 9 then
				print("准备自动战斗")
				local 非战斗计次 = 0
				for i = 1 , 1000 , 1 do
					KF.ScreenCapture()
					print("准备自动战斗")
					
					local page = util.page_get()
					print("当前界面: " .. page.."当前任务: "..ctx.act)
					if page == "main" then
						
						if util.is_auto() == false then
							print("战斗结束?")
							非战斗计次 = 非战斗计次 + 1
							if 非战斗计次 >= 10 then
								非战斗计次 = 0
								ctx.act = "识别任务"
								break
							end
						else
							非战斗计次 = 0
						end
						
					elseif page == "defeat" then
						
						KF.RandrangTap(522 , 611 , 724 , 672)
						ctx.act = "识别任务"
						break--点击5.png|点击1.png|点击3.png|点击4.png|点击6.png
						--[===[elseif KF.findImageSafe(140 , 32 , 1092 , 523 , "通用点击.png" , 0.85) > - 1 then
						print("点击图片: " , KF.c_x , KF.c_y)
						tap(KF.c_x , KF.c_y)]===]
						
					elseif KF.MulfindcolorE(colors.states.觉醒技能.特殊战斗按钮 , true) then
						
					else
						
						print("其他界面,什么都没有找到")
						
					end
					--util.ocr_点击框()
					
					sleep(300)
				end
				
			end
			
			if KF.findImageSafe(233 , 53 , 1028 , 634 , "紫色npc.png|ico.png|紫色感叹号.png|剑图标.png" , 0.9) > - 1 then
				KF.TapE()
				sleep(5000)
				ctx.act = "识别任务"
			else
				print("没有找到npc")
				KF.gn_精准滑动(346 , 411 , 500 , 431)
			end
			
			sleep(1000)
		elseif ctx.act == "点击寻路" or ctx.act == "寻路中" then
			--点击小地图
			ctx.find_ = 0
			util.click_minmap()
		elseif ctx.act == "完成" then
			return "power_up"
			
		end
		
	elseif KF.findImageSafe(140 , 32 , 1092 , 523 , "点击5.png|点击1.png|点击3.png|点击4.png|点击6.png" , 0.8) > - 1 then
		print("点击图片: " , KF.c_x , KF.c_y)
		tap(KF.c_x , KF.c_y)
		
	elseif page == "death" then
		KF.RandrangTap(590 , 633 , 695 , 659 , "点击复活")
		ctx.act = "识别任务"
	elseif page == "menu" then
		util.click_btn("传奇")
	elseif util.state_scene_get(sm.current) == "page" then
		print("传奇界面")
		
		if KF.MulfindcolorE(colors.states.觉醒技能.觉醒任务界面 ) then
			--识别任务
			
			if pow.check_觉醒任务() then
				print("任务完成")
				KF.RandrangTap(1091 , 659 , 1162 , 674)
				sleep(1000)
				KF.RandrangTap(1091 , 659 , 1162 , 674)
				util.close()
				ctx.act = "完成"
			else
				if pow.ocr_cq(ctx) then
					KF.TapE()
					
					ctx.act = "查找传送"
				end
			end
			
		else
			KF.RandrangTap(23 , 145 , 79 , 161)
			sleep(1000)
			KF.RandrangTap(366 , 333 , 437 , 391)
			
		end
	elseif page == "map" then
		--传送或点击坐标寻路
		pow.map_click_觉醒(ctx)
		
		local map_page = util.map_page()
		if map_page == "" then
			
		end
		
	elseif page == "defeat" then
		
		KF.RandrangTap(522 , 611 , 724 , 672)
		ctx.act = "识别任务"
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "觉醒技能"
end

function M.获取蓝鸟(sm , ctx)
	print("获取蓝鸟")
	sm.params.task = "切换视角"
	if ctx.resetNeeded then
		
		ctx.act = "切换视角"
		ctx.idx = 1
		ctx.find_count = 0
		ctx.find_way_count = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	sm.params.msgs = ctx.act
	local page = util.page_get()
	print("当前界面: " .. page.."当前任务: "..ctx.act)
	if ctx.idx > 25 then
		print("完成了 ")
		return "power_up"
	end
	util.main_pop(ctx)
	if page == "main" then
		
		if ctx.act == "点击寻路" or ctx.act == "寻路" or ctx.act == "点击大地图" then
			util.click_minmap()
		elseif ctx.act == "开始查找" then
			print("开始查找图标")
			if KF.findImageSafe(164 , 142 , 962 , 584 , "主界面_夜鸦.png") > - 1 then
				ctx.find_count = 0
				KF.TapE()
				ctx.idx = ctx.idx + 1
				ctx.act = "点击大地图"
			else
				print("没有找到夜鸦: "..ctx.find_count)
				KF.gn_精准滑动(346 , 411 , 500 , 431)
				ctx.find_count = ctx.find_count + 1
				if ctx.find_count >= 10 then
					ctx.find_count = 0
					ctx.act = "点击大地图"
					print("查找超时,返回寻路 ")
				end
			end
			if KF.findImageSafe(11 , 567 , 69 , 621 , "视角.png" , 0.9) > - 1 then
				print("视角切换成功")
				
			else
				KF.RandrangTap(32 , 585 , 50 , 604 , "切换视角")
			end
			
		elseif ctx.act == "切换视角" then
			if KF.findImageSafe(11 , 567 , 69 , 621 , "视角.png" , 0.9) > - 1 then
				print("视角切换成功")
				ctx.act = "点击大地图"
			else
				KF.RandrangTap(32 , 585 , 50 , 604 , "切换视角")
			end
		end
		
	elseif page == "map" then
		--传送或点击坐标寻路
		pow.map_set (ctx)
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "获取蓝鸟"
end

function M.paid_store_buy(sm , ctx)
	print("付费商城购买")
	sm.params.task = "商城购买"
	if ctx.resetNeeded then
		ctx.now_buy_title = "开服纪念"
		ctx.now_buy = "皮肤卡"
		ctx.now_buy_num = ctx.now_buy.."数量"
		ctx.count = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	local page_other = util.other_page()
	print("当前界面: " .. page)
	ctx.now_buy_num = ctx.now_buy.."数量"
	util.main_pop(ctx)
	if page == "main" then
		
		if KF.findImageSafe(1004 , 1 , 1199 , 62 , "商城标识.png" , 0.85) > - 1 then
			KF.TapE()
		else
			print("没有找到商城")
			
			ctx.count = ctx.count + 1
			if ctx.count >= 3 then
				return "power_up"
			end
		end
		
	elseif page_other == "付费商店" then
		print("付费商店中: "..ctx.now_buy_title)
		
		if ctx.now_buy_title == "开服纪念" then
			if util.is_slect(18 , 61 , 79 , 95) then
				print("开始购买开服礼物")
				if KF.MulfindcolorE(colors.states.paid_store_buy.开服礼物 , true) then
					
				else
					print("没有开服礼物了")
					ctx.now_buy_title = "消耗品"
				end
				
			else
				KF.RandrangTap(33 , 58 , 66 , 85)
			end
		elseif ctx.now_buy_title == "消耗品" then
			print("需要购买消耗品了")
			
			if ctx.now_buy == "完成" then
				print("完成了,返回")
				util.bacK()
				sm.params.cache.paid_store_buy = true
				return "power_up"
			else
				if util.is_slect(116 , 55 , 176 , 101) then
					print("开始购买消耗品")
					
					pow.buy_ (ctx)
					
				else
					KF.RandrangTap(116 , 55 , 176 , 101)
				end
			end
			
		elseif ctx.now_buy == "皮肤卡" then
		end
		
	elseif KF.MulfindcolorE(colors.states.paid_store_buy.购买商品界面 ) then
		--util.bacK()
		print("当前购买: "..ctx.now_buy_title)
		print("需要返回?")
		if ctx.now_buy_title == "开服纪念" then
			KF.RandrangTap(677 , 528 , 772 , 557 , "点击购买")
		else
			util.bacK()
		end
		
	elseif KF.MulfindcolorE(colors.states.paid_store_buy.购买商品界面_暗 ) then
		util.bacK()
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
	end
	print("当前界面: " .. page)
	sm.params.msgs = "购买 ".. ctx.now_buy
	
	return "paid_store_buy"
end

function M.通行证_claim(sm , ctx)
	print("通行证奖励")
	sm.params.msgs = "通行证奖励"
	if ctx.resetNeeded then
		ctx.count = 0
		ctx.count1 = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	local page_other = util.other_page()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		if page_other == "通行证" then
			print("正在进行通行证奖励领取")
			if KF.MulfindcolorE(colors.states.通行证_claim.全部领取 , true) then
			elseif util.is_read("通行左列" , true) then
			else
				print("什么都没有,退出")
				--util.bacK()
				KF.gn_精准滑动(281 , 494 , 277 , 262)
				ctx.count1 = ctx.count1 + 1
				if ctx.count1 >= 3 then
					util.bacK()
					sleep(1000)
					return "power_up"
				end
			end
			ctx.count = ctx.count + 1
			if ctx.count >= 8 then
				util.bacK()
				sleep(1000)
				return "power_up"
			end
			
		elseif KF.MulfindcolorE(colors.states.通行证_claim.红点 , true) then
		elseif KF.MulfindcolorE(colors.states.通行证_claim.红点1 , true) then
		else
			print("没有红点, 退出")
			return "power_up"
			
		end
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "通行证_claim"
end

function M.每日课题(sm , ctx)
	print("每日课题")
	sm.params.msgs = "每日课题"
	if ctx.resetNeeded then
		
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		if util.is_read("每日课题" , true) then
		else
			util.bacK()
			return "power_up"
		end
	elseif util.state_scene_get(sm.current) == "page" then
		print("每日课题界面")
		if KF.MulfindcolorE(colors.states.每日课题.全部领取 , true) then
		elseif KF.MulfindcolorE(colors.states.每日课题.可领取1 , true) then
		elseif KF.MulfindcolorE(colors.states.每日课题.可领取2 , true) then
			--elseif KF.MulfindcolorE(colors.states.每日课题.可领取3 , true) then
		else
			
			util.close()
			return "power_up"
		end
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "每日课题"
end

function M.诺恩宝物(sm , ctx)
	print("诺恩宝物")
	sm.params.msgs = "诺恩宝物"
	if ctx.resetNeeded then
		ctx.count = 0
		ctx.全部获得 = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		util.click_btn("诺恩宝物")
	elseif util.state_scene_get(sm.current) == "page" then
		print("诺恩宝物")
		if KF.MulfindcolorE(colors.states.诺恩宝物.全部获得 , true) then
			ctx.全部获得 = ctx.全部获得 + 1
			if ctx.全部获得 >= 3 then
				util.close()
				return "power_up"
			end
		elseif KF.MulfindcolorE(colors.states.诺恩宝物.选择道具立即开始解封 , true) then
		elseif KF.MulfindcolorE(colors.states.诺恩宝物.没有可以解封 ) then
			util.close()
			return "power_up"
		else
			KF.RandrangTap(986 , 147 , 1026 , 179 , "点击解封")
			print("开始点击解封: "..ctx.count)
			ctx.count = ctx.count + 1
			if ctx.count >= 5 then
				ctx.count = 0
				util.close()
				return "power_up"
			end
		end
	elseif KF.MulfindcolorE(colors.states.诺恩宝物.获得奖励 , true) then
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "诺恩宝物"
end

function M.set_not_auto(sm , ctx)
	print("关闭自动用药")
	sm.params.msgs = "关闭自动用药"
	if ctx.resetNeeded then
		ctx.act = "setAuto"
		ctx.set_传送 = true
		ctx.set_回城 = true
		
		ctx.set_pot = true
		ctx.resetNeeded = false -- 标记已重置
	end
	
	util.set_action(sm , "设置自动使用")
	
	local page = util.page_get()
	print("当前界面: " .. page.."当前动作: "..ctx.act)
	util.main_pop(ctx)
	if page == "main" then
		if util.state_scene_get(sm.current) == "page" then
			
			KF.ScreenCapture()
			sleep(100)
			
			if ctx.act == "setAuto" then
				print("设置关闭自动蓝药")
				if pow.set_not_auto() then
					ctx.act = "set_range"
				end
				
			elseif ctx.act == "set_range" then
				print("设置战斗范围")
				KF.gn_精准滑动(1133 , 178 , 1025 , 177)
				sleep(1000)
				
				ctx.act = "finsh"
			elseif ctx.act == "finsh" then
				util.bacK()
				return "power_up"
			end
			
		else
			
			util.click_btn("minset")
			
		end
		
	else
		print("未知界面?")
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	
	return "set_not_auto"
end

return M
