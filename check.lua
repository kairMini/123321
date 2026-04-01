local M = {}
local TURING = require("TURING")
local colors = require("util.colors")
local KF = require("util.KF")
local util = require("util.util")
local cfg = require("util.config")
local pow = require("states.tasks.util_power")
function M.check_交易(sm , ctx)
	print("检查交易所")
	sm.params.task = "检查交易所"
	if ctx.resetNeeded then
		
		ctx.resetNeeded = false -- 标记已重置
	end
	
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		
		util.click_btn("menu")
	elseif page == "menu" then
		local ret = KF.findImageSafe(1045 , 211 , 1117 , 298 , "交易所图标.png|未开通.png|未开通1.png" , 0.9)
		print(ret )
		if ret == 0 then
			print("已经开通了交易")
			util.bacK()
			sm.params.cache.检查交易 = true
			return "power_up"
			
		else
			print("未开通")
			return "开通交易"
		end
		
	else
		
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	return "check_交易"
	
end

function M.check_觉醒(sm , ctx)
	print("检查觉醒")
	sm.params.task = "检查觉醒"
	if ctx.resetNeeded then
		
		ctx.resetNeeded = false -- 标记已重置
	end
	
	local page = util.page_get()
	print("当前界面: " .. page)
	util.main_pop(ctx)
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		
		util.click_btn("传奇")
	elseif util.state_scene_get(sm.current) == "page" then
		print("传奇界面")
		if KF.MulfindcolorE(colors.states.觉醒技能.觉醒任务界面 ) then
			--识别任务
			
			if pow.check_觉醒任务() then
				sm.params.cache.检查觉醒 = true
				return "power_up"
			else
				return "觉醒技能"
			end
			
		else
			KF.RandrangTap(23 , 145 , 79 , 161)
			sleep(1000)
			KF.RandrangTap(366 , 333 , 437 , 391)
			
		end
		
	else
		
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	return "check_觉醒"
	
end

function M.check_death(sm , ctx)
	print("检查死亡找回")
	sm.params.task = "检查死亡找回"
	if ctx.resetNeeded then
		ctx.count = 0
		ctx.resetNeeded = false -- 标记已重置
	end
	util.main_pop(ctx)
	local page = util.page_get()
	print("当前界面: " .. page)
	
	if page == "main" then
		if util.check_death() then
			KF.TapE()
		else
			print("没有死亡找回")
			return "power_up"
		end
		
	elseif util.state_scene_get(sm.current) == "page" then
		print("死亡找回界面")
		
		if util.check_death() then
			--KF.RandrangTap(150 , 574 , 291 , 597 , "恢复经验")
			if KF.MulfindcolorE(colors.states.check_death.免费恢复 , true) then
			elseif KF.MulfindcolorE(colors.states.check_death.金币恢复 ) and cfg.task.银币恢复 == "true" then
				KF.RandrangTap(150 , 574 , 291 , 597 , "恢复经验")
			else
				print("没有找到任何恢复")
			end
			ctx.count = ctx.count + 1
			print("正在恢复: "..ctx.count)
			if ctx.count >= 5 then
				KF.RandrangTap(38 , 20 , 54 , 40 , "关闭死亡找回")
				return "power_up"
			end
			
		else
			print("没有找到死亡找回了")
			KF.RandrangTap(38 , 20 , 54 , 40 , "关闭死亡找回")
			return "power_up"
		end
		
	else
		
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	return "check_death"
	
end

function M.up_交易(sm , ctx)
	print("交易上架")
	sm.params.task = "交易所上架"
	if ctx.resetNeeded then
		
		ctx.resetNeeded = false -- 标记已重置
	end
	util.main_pop(ctx)
	local page = util.page_get()
	print("当前界面: " .. page)
	
	if page == "main" then
		util.click_btn("menu")
	elseif page == "menu" then
		local ret = KF.findImageSafe(1045 , 211 , 1117 , 298 , "交易所图标.png|未开通.png|未开通1.png" , 0.9)
		print(ret )
		if ret == 0 then
			print("已经开通了交易")
			util.bacK()
			sm.params.cache.检查交易 = true
			return "power_up"
			
		else
			print("未开通")
			return "开通交易"
		end
		
	else
		
		if util.all_close(sm) == "open_game" then
			return "open_game"
		end
		
	end
	return "check_交易"
	
end

return M
