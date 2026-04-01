local M = {}
local KF = require("util.KF")
local Cor = require("util.colors")
local util = require("util.util")
local cfg = require("util.config")
local mapArr = {
	{ ID = "2-26" , x = 712 , y = 639 } , --第一个点
	{ ID = "4-6" , x = 574 - 3 , y = 415 - 3 } , --第一个点
	{ ID = "4-34" , x = 809 , y = 137 } , --第一个点
	{ ID = "5-36" , x = 481 , y = 286 } , --第一个点
	{ ID = "8-15" , x = 735 + 4 , y = 469 } , --第一个点
	{ ID = "8-37" , x = 717 + 3 , y = 362 + 1 } , --第一个点
	{ ID = "10-31" , x = 767 , y = 362 } , --第一个点
	{ ID = "10-35" , x = 863 , y = 407 } , --第一个点
	{ ID = "14-4" , x = 795 , y = 529 } , --第一个点
	{ ID = "14-18" , x = 691 , y = 379 } , --第一个点
	--809,135  695,378
	
}

function M.click_main(sm , ctx)
	if KF.MulfindcolorE(Cor.main.主线标识) then
		--KF.RandrangTap()
		local x1 , y1 , x2 , y2 = KF.get_offset(1025 , 108 , 1131 , 126 , 1166 , 95)--主线点击范围
		local a , b , c , d = KF.get_offset(1129 , 104 , 1136 , 136 , 1166 , 95)--主线接取范围
		local a1 , b1 , c1 , d1 = KF.get_offset(932 , 68 , 1146 , 97 , 1166 , 95)--主线任务识别范围
		local e , f , g , h = KF.get_offset(1052 , 187 , 1131 , 220 , 1166 , 177)--主线任务识别范围
		local task , need_tap = nil , true
		print("主线坐标" , a , b , c , d)
		local is_claim = M.is_claim_task(a , b , c , d)
		
		if sm.params.lv == 22 then
			local str = M.task_卡级_ocr(e , f , g , h)
			
			if str and str == "达到23级" then
				print("卡级了")
				sm.params.lv_up = true
				return
			end
		end
		if sm.params.lv == 28 then
			local str = M.task_卡级_ocr(e , f , g , h)
			
			if str and str == "达到23级" or str == "达到30级" then
				print("卡级了")
				sm.params.lv_up = true
				return
			end
			
		end
		
		--判断是否需要执行特别任务
		
		if ctx.lv == 6 then
			task = M.task_ocr(a1 , b1 , c1 , d1)
			if task and task == "2_26" then
				print("需要执行特别任务了")
				KF.RandrangTap(x1 , y1 , x2 , y2 , "主线")
				sleep(5000)
				need_tap = false
			end
		elseif ctx.lv < 15 then
			task = M.task_ocr(a1 , b1 , c1 , d1)
			if task == "3_26" then
				print("需要执行委托任务")
				if KF.MulfindcolorE(Cor.main.委托任务标识) or KF.MulfindcolorE(Cor.main.委托完成标识) then
					
					local x , y , z , g = KF.get_offset(998 , 186 , 1131 , 212 , KF.c_x , KF.c_y)
					
					KF.RandrangTap(x , y , z , g)
					sleep(8000)
					
				elseif KF.MulfindcolorE(Cor.main.委托面板标识 , true) then
					print("没有找到委托任务")
				else
					print("什么都没找到")
					
				end
				
				return
			elseif task then
				print("需要执行特别任务"..task)
				KF.RandrangTap(x1 , y1 , x2 , y2 , "主线")
				sleep(8000)
				need_tap = false
			end
		else
			print("范围: " , a1 , b1 , c1 , d1)
			task = M.task_ocr(a1 , b1 , c1 , d1)
			print("开始获取任务 ")
			if task then
				print("当前任务")
				
				if task == "10_35" then
					local x , y = KF.Aocr_fid_str_retry(a1 , b1 , c1 , d1 , "10-35")
					if x > - 1 then
						print("需要执行特别任务了: "..task)
						print(task)
						KF.RandrangTap(x1 , y1 , x2 , y2 , "主线")
						sleep(8000)
						need_tap = false
						
					end
					
				elseif task == "10_31" then
					local x , y = KF.Aocr_fid_str_retry(a1 , b1 , c1 , d1 , "10-31")
					print("识别到了10-31")
					if x > - 1 then
						print("需要执行特别任务了: "..task)
						print(task)
						KF.RandrangTap(x1 , y1 , x2 , y2 , "主线")
						sleep(8000)
						need_tap = false
						
					end
				elseif task == "14_14卡级" then
					sm.params.lv_up = true
					return
				else
					print("需要执行特别任务了: "..task)
					print(task)
					KF.RandrangTap(x1 , y1 , x2 , y2 , "主线")
					sleep(8000)
					need_tap = false
				end
			else
				print("没有识别到特殊任务")
			end
			
		end
		
		if need_tap and is_claim then
			print("已经接取任务")
			ctx.task_count = ctx.task_count + 1
			
			if util.is_auto() then
				
				sm.params.msgs = "战斗中: "..ctx.task_count
			else
				sm.params.msgs = "任务寻路: "..ctx.task_count
			end
			
		else
			print("可以点击主线")
			ctx.task_count = 0
			
			if need_tap then
				KF.RandrangTap(x1 , y1 , x2 , y2 , "主线")
			else
				print("不点击主线,需要执行特别任务")
				
				M.other_task(task)
				
				return
			end
			
		end
		if ctx.task_count >= 10 then
			KF.gn_精准滑动(434 , 415 , 984 , 360)
			ctx.task_count = 0
		end
		print("主线任务次数: " .. ctx.task_count)
		--KF.RandrangTap(x1,y1,x2,y2,"主线")
		
	else
		print("没有找到主线任务")
		if KF.MulfindcolorE(Cor.main.内心房间 , true) then
			print("退出副本")
		elseif KF.MulfindcolorE(Cor.main.拒绝组队 , true) then
		else
			local ret = KF.findImageSafe(1186 , 65 , 1256 , 257 , "主线_选中.png|主线_未选中.png")
			if ret == 0 then
				KF.gn_精准滑动(1079 , 71 , 1067 , 215)
			elseif ret == 1 then
				print("主线未选中, 点击选中")
				KF.TapE()
			end
			
		end
		
	end
	
end

function M.click_main1(sm , ctx)
	if KF.MulfindcolorE(Cor.main.主线标识) then
		--KF.RandrangTap()
		local x1 , y1 , x2 , y2 = KF.get_offset(1025 , 108 , 1131 , 126 , 1166 , 95)--主线点击范围
		local a , b , c , d = KF.get_offset(1129 , 104 , 1136 , 136 , 1166 , 95)--主线接取范围
		local a1 , b1 , c1 , d1 = KF.get_offset(932 , 68 , 1146 , 97 , 1166 , 95)--主线任务识别范围
		local e , f , g , h = KF.get_offset(1052 , 187 , 1131 , 220 , 1166 , 177)--主线任务识别范围
		local task , need_tap = nil , true
		print("主线坐标" , a , b , c , d)
		local is_claim = M.is_claim_task(a , b , c , d)
		
		if sm.params.lv == 22 then
			local str = M.task_卡级_ocr(e , f , g , h)
			
			if str and str == "达到23级" then
				print("卡级了")
				sm.params.lv_up = true
				return
			end
		end
		if sm.params.lv == 28 then
			local str = M.task_卡级_ocr(e , f , g , h)
			
			if str and str == "达到23级" or str == "达到30级" then
				print("卡级了")
				sm.params.lv_up = true
				return
			end
			
		end
		local str = M.task_卡级_ocr(e , f , g , h)
		if str then
			local x , y = KF.Aocr_fid_str_retry(e , f , g , h , str)
			print("当前卡级; "..str)
			if x > - 1 then
				print("卡级了?")
				sm.params.lv_up = true
				return
				
			end
		end
		
		--判断是否需要执行特别任务
		task = M.task_ocr(a1 , b1 , c1 , d1)
		print("开始获取任务 ")
		if task then
			print("当前任务")
			print("发现特殊任务"..task)
			local x , y = KF.Aocr_fid_str_retry(a1 , b1 , c1 , d1 , task)
			if x > - 1 then
				--判断是否是其他特殊任务
				if task == "3-26" then
					if KF.MulfindcolorE(Cor.main.委托任务标识) or KF.MulfindcolorE(Cor.main.委托完成标识) then
						
						local x , y , z , g = KF.get_offset(998 , 186 , 1131 , 212 , KF.c_x , KF.c_y)
						
						KF.RandrangTap(x , y , z , g)
						sleep(8000)
						
					elseif KF.MulfindcolorE(Cor.main.委托面板标识 , true) then
						print("没有找到委托任务")
					else
						print("什么都没找到")
						
					end
					
					return
				elseif task == "14-6" then
				elseif task == "14-8" and is_claim == false then
					print("需要传送")
					
					KF.TapE()
					sleep(3000)
					
				elseif task == "14-14" then
					sm.params.lv_up = true
					return
					
				else
					print("不是其他特殊任务")
					KF.RandrangTap(x1 , y1 , x2 , y2 , "主线")
					sleep(5000)
					need_tap = false
				end
			else
				print("二次确认"..task)
			end
		else
			print("没有发现特殊任务")
		end
		
		if need_tap and is_claim then
			print("已经接取任务")
			ctx.task_count = ctx.task_count + 1
			
			if util.is_auto() then
				
				sm.params.msgs = "战斗中: "..ctx.task_count
			else
				sm.params.msgs = "任务寻路: "..ctx.task_count
			end
			
		else
			print("可以点击主线")
			ctx.task_count = 0
			
			if need_tap then
				KF.RandrangTap(x1 , y1 , x2 , y2 , "主线")
			else
				print("不点击主线,需要执行特别任务")
				
				M.other_task(task)
				
				return
			end
			
		end
		if ctx.task_count >= 10 then
			KF.gn_精准滑动(434 , 415 , 984 , 360)
			ctx.task_count = 0
		end
		print("主线任务次数: " .. ctx.task_count)
		--KF.RandrangTap(x1,y1,x2,y2,"主线")
		
	else
		print("没有找到主线任务")
		if KF.MulfindcolorE(Cor.main.内心房间 , true) then
			print("退出副本")
		elseif KF.MulfindcolorE(Cor.main.拒绝组队 , true) then
		else
			local ret = KF.findImageSafe(1186 , 65 , 1256 , 257 , "主线_选中.png|主线_未选中.png")
			if ret == 0 then
				KF.gn_精准滑动(1079 , 71 , 1067 , 215)
			elseif ret == 1 then
				print("主线未选中, 点击选中")
				KF.TapE()
			end
			
		end
		
	end
	
end

function M.other_page()
	
	--[===[useDict(1)
	local str = ocr(58 , 3 , 220 , 43 , "998a6d-202020|756a53-202020" , 0.9)
	if str~= nil then
	return str
	else
	local str1 = ocr(583 , 86 , 685 , 132 , "998a6d-202020|756a53-202020" , 0.9)
	if str1~= nil then
	return str1
	end
	end]===]
	
	local str = KF.Aocr_str_cht(58 , 3 , 220 , 43)
	print(str)
	if str~= nil then
		return str
	else
		local str1 = KF.Aocr_str_cht(583 , 86 , 685 , 132)
		print(str1)
		if str1~= nil then
			return str1
		end
	end
	
	return ""
end
function M.other_page_proc(sm , ctx)
	--其他界面处理
	local other_page = M.other_page()
	print("other_page"..other_page)
	
	if other_page == "宠物" then
		print("宠物界面处理")
		KF.RandrangTap(979 , 162 , 1015 , 205)
		KF.RandrangTap(1168 , 670 , 1237 , 694)
		KF.Sleep(3000 , 5000)
		util.close()
	elseif other_page == "制作" then
		print("制作界面处理")
		KF.RandrangTap(912 , 668 , 995 , 693)
		KF.Sleep(3000 , 5000)
		util.close()
	elseif other_page == "皮肤" and sm.params.lv == 6 then
		print("皮肤处理")
		KF.RandrangTap(1080 , 204 , 1124 , 257)
		KF.RandrangTap(1107 , 668 , 1182 , 692)
		KF.Sleep(3000 , 5000)
		util.close()
	elseif other_page == "强化" then
		print("装备强化")
		KF.RandrangTap(970 , 159 , 999 , 196)
		KF.RandrangTap(585 , 664 , 679 , 691)
		sleep(5000)
		KF.RandrangTap(585 , 664 , 679 , 691)
		KF.Sleep(3000 , 5000)
		util.close()
	elseif other_page == "坐骑" then
		print("坐骑界面处理")
		KF.RandrangTap(977 , 146 , 1035 , 201)
		KF.RandrangTap(1070 , 667 , 1206 , 695)
		KF.Sleep(3000 , 5000)
		util.close()
	elseif other_page == "委托" then
		print("委托界面处理,需要重新写")
		
		if KF.MulfindcolorE(Cor.states.weituo.接受按钮 , true) then
		else
			util.close()
		end
	elseif other_page == "试验任务" or other_page == "希格露恩试炼" then
		print("委托界面处理,需要重新写")
		
		if KF.MulfindcolorE(Cor.states.weituo.试验任务_入场 , true) then
		else
			util.close()
		end
	elseif other_page == "技能" then
		print("需要执行技能强化")
		if KF.MulfindcolorE(Cor.states.skill_study.学习按钮_中A , true) then
		elseif KF.MulfindcolorE(Cor.states.skill_study.学习按钮 , true) then
		elseif util.is_read("技能左" , true) then
			--ctx.click_左边 = true
		elseif util.is_read("技能右" , true) then--
			print("技能右边点击额")
			--ctx.click_右边 = true
		elseif util.is_read("技能上" , true) then
			--ctx.click_右边 = false
		else
			
			print("没有需要学习的技能")
			util.close()
			
		end
	elseif other_page == "神器" then
		if KF.MulfindcolorE(Cor.states.神器检查.可升级红点 , true) then
		elseif KF.MulfindcolorE(Cor.states.神器检查.可升级红点1 , true) then
		else
			print("没有升级红点,返回")
			util.close()
		end
		
	elseif other_page == "神器精华" then
		if KF.MulfindcolorE(Cor.states.神器检查.成长_暗 , true) then
			print("卡级了: ??")
			sm.params.lv_up = true
			
			if sm.prev == "升级神器" then
				print("已经升级过神器了")
				return "power_up"
			else
				ctx.神器升级 = true
			end
			util.close()
			
		elseif KF.MulfindcolorE(Cor.states.神器检查.成长1 , true) then
			
		else
			print("卡级了: ??")
			sm.params.lv_up = true
			util.close()
		end
		
	else
		util.close()
	end
	
end
function M.is_claim_task(x1 , y1 , x2 , y2)
	local j = 0
	for i = 1 , 5 do
		KF.ScreenCapture()
		local num = getColorNum(x1 , y1 , x2 , y2 , "363330-202020|080809" , 0.95)
		--print("颜色数量: ".. num)
		if num < 180 then
			j = j + 1
		end
		if j > 2 then
			return true
		end
		sleep(100)
	end
	return false
end

function M.task_ocr(x1 , y1 , x2 , y2)
	useDict(0)
	local str = ocr(x1 , y1 , x2 , y2 , "f5ead5-151515|c0b7a6-151515" , 0.8)
	return str
end

function M.task_卡级_ocr(x1 , y1 , x2 , y2)
	useDict(0)
	local str = ocr(x1 , y1 , x2 , y2 , "ababa8-202020|ddddda-202020" , 0.9)
	return str
end

function M.other_task(task)
	local click_map = false
	local map_click_count , find_ico_count = 0 , 0
	for i = 1 , 35 do
		KF.ScreenCapture()
		local page = util.page_get()
		print("当前界面: " .. page)
		if page == "main" then
			if click_map == false then
				util.click_minmap()
			else
				print("开始查找小手图标")
				if KF.findImageSafe(11 , 567 , 69 , 621 , "视角.png" , 0.9) > - 1 then
					print("视角切换成功")
					
				else
					KF.RandrangTap(32 , 585 , 50 , 604 , "切换视角")
				end
				
				if util.find_ico() > - 1 then
					print("找到小手图标")
					KF.Tap(KF.c_x , KF.c_y)
					sleep(3000)
					break
				else
					find_ico_count = find_ico_count + 1
					print("没有找到小手图标" .. find_ico_count)
					if find_ico_count >= 10 then
						print("查找小手图标超时,重新点击小地图")
						click_map = false
						find_ico_count = 0
						
					end
					KF.gn_精准滑动(346 , 411 , 500 , 431)
					sleep(500)
				end
				
			end
		elseif page == "map" then
			click_map = true
			local map = util.mapdate(mapArr , task)
			print(map)
			if map then
				KF.Tap(map.x , map.y)
				sleep(1000)
				KF.Tap(map.x - 2 , map.y - 42)
				map_click_count = map_click_count + 1
				if map_click_count >= 2 then
					print("已经在目标区域?,关闭地图")
					util.bacK()
				end
			else
				
				break
			end
		else
			util.close()
		end
		
		sleep(1000)
	end
	
end

function M.find_gather(x1 , x2 , y1 , y2)
	--查找是否包含采集任务
	
	useDict(1)
	local ret , x , y = - 1 , - 1 , - 1
	ret , x , y = findStr(x1 , x2 , y1 , y2 , "钢铁|亚麻|宝石|宝物箱子|采矿" , "b9bfbb-202020|919692-202020" , 0.8)
	if x~= - 1 and y ~= - 1 then
		return true
	end
	return false
end

local function getTaskXY(index1)
	
	local baseX , baseY = 25 , 115-- 起点坐标
	local height = 73 -- 每栏高度
	local width = 80
	local x = baseX
	local y = baseY + (index1 - 1) * height
	local x1 = x + width
	local y1 = y
	return x , y , x1 , y1
end

function M.daily_领取(ctx , sm )
	print("当前任务: "..ctx.item_type)
	if util.swiche_item_(ctx.item_type) then
		if ctx.item_num == 0 then
			print("开始获取数量??")
			sleep(1000)
			KF.ScreenCapture()
			sleep(100)
			ctx.item_num = util.获取日常任务列表框()
		end
		
		--查找一次或重复任务
		print("开始接取任务了: "..sm.params.cache.task_type)
		
		if M.fidn_task(1078 , 501 , 1171 , 645 , sm.params.cache.task_type) then
			
			ctx.swipe_count = 0
			print("当前点击计次: "..ctx.tap_count)
			if ctx.tap_count >= 10 then
				print("任务接取完成")
				ctx.tap_count = 0
				return true
			end
			ctx.tap_count = ctx.tap_count + 1
			
			KF.TapE()
		else
			print("没有找到接受按钮: "..ctx.swipe_count)
			ctx.swipe_count = ctx.swipe_count + 1
			
			if sm.params.cache.task_type == "重复" then
				if KF.MulfindcolorE(Cor.states.challenge_task.重复任务完成) then
					ctx.act = "完成"
					--exitScript()
					util.bacK()
					return
				end
			end
			
			if ctx.swipe_count >= 3 then
				print("需要换一个栏进行接取")
				ctx.swipe_count = 0
				print("当前有任务列表:  "..ctx.item_num)
				
				if ctx.inde <= ctx.item_num then
					print("当前列表栏索引:"..ctx.inde)
					ctx.inde = ctx.inde + 1
					local x , y , x1 , y1 = getTaskXY(ctx.inde)
					print(x , y , x1 , y1)
					--KF.RandrangTap(x , y , x1 , y1)
					KF.Tap(x + 100 , y + 20)
					
					print("开始切换索引???----"..ctx.inde)
				else
					print("该栏目需要切换了")
					if ctx.item_type == "精锐" then
						print("开始切换")
						ctx.item_type = "野外"
						ctx.item_num = 0
						ctx.inde = 1
					elseif ctx.item_type == "野外" then
						print("完成?")
						ctx.item_num = 0
						ctx.inde = 1
						ctx.item_type = "精锐"
						return true
					end
				end
			else
				KF.gn_精准滑动( 637 , 583 , 645 , 398 )
			end
			
		end
	else
		print("没有选中??")
	end
	return false
end

function M.daily_领取_重复(ctx , sm )
	print("当前任务: "..ctx.item_type)
	if util.swiche_item_(ctx.item_type) then
		if ctx.item_num == 0 then
			print("开始获取数量??")
			sleep(1000)
			KF.ScreenCapture()
			sleep(100)
			ctx.item_num = util.获取日常任务列表框()
			print("当前栏: "..ctx.item_num)
		end
		local num = KF.Aocr_num_retry(339 , 673 , 359 , 694)
		if num >= 10 then
			print("当前任务已经完成: ")
			ctx.act = "完成"
		end
		
		--查找一次或重复任务
		print("开始接取任务了: "..sm.params.cache.task_type)
		
		if ctx.click_item == false then
			local idx = 8 - ctx.重复索引
			
			if idx == 0 then
				print("没有栏了, 需要切换了")
				if ctx.item_type == "精锐" then
					ctx.item_type = "野外"
				elseif ctx.item_type == "野外" then
					ctx.item_type = "精锐"
				end
				ctx.重复索引 = 0
				return
			end
			print("当前索引: "..idx)
			local x , y , x1 , y1 = getTaskXY(idx)
			print(x , y , x1 , y1)
			--KF.RandrangTap(x , y , x1 , y1)
			print(x , y)
			KF.Tap(x + 100 , y + 20)
			print("开始点击?索引")
			ctx.click_item = true
		else
			print("sm.params.cache.task_type: " , sm.params.cache.task_type)
			if M.fidn_task(1078 , 501 , 1171 , 645 , sm.params.cache.task_type) then
				
				ctx.swipe_count = 0
				print("当前点击计次: "..ctx.tap_count)
				if ctx.tap_count >= 10 then
					print("任务接取完成")
					ctx.tap_count = 0
					return true
				end
				ctx.tap_count = ctx.tap_count + 1
				
				KF.TapE()
			else
				print("没有找到接受按钮: "..ctx.swipe_count)
				KF.gn_精准滑动( 637 , 583 , 645 , 398 )
				ctx.swipe_count = ctx.swipe_count + 1
				if ctx.swipe_count >= 5 then
					--重置索引
					ctx.click_item = false
					ctx.swipe_count = 0
					ctx.重复索引 = ctx.重复索引 + 1
				end
			end
		end
	end
	return false
end

local function getTaskXY(index1)
	
	local baseX , baseY = 51 , 151-- 起点坐标
	local height = 73 -- 每栏高度
	local width = 80
	local x = baseX
	local y = baseY + (index1 - 1) * height
	local x1 = x + width
	local y1 = y
	return x , y , x1 , y1
end

function M.fidn_task(x , y , x1 , y1 , str)
	
	useDict(3)
	local ret , x , y = findStr(x , y , x1 , y1 , str , "ddcba3-202020|b6a581-202020" , 0.9)
	if x > - 1 then
		print(str)
		KF.c_x , KF.c_y = x , y
		return true
	end
	return false
end

function M.fidn_并选中(ctx)
	
	if KF.findImageSafe(63 , 49 , 752 , 89 , "标题括号.png" , 0.85) > - 1 then
		print("已经找到了," , KF.c_x , KF.c_y)
		local x1 , y1 , x2 , y2 = KF.get_offset(67 , 66 , 85 , 86 , 73 , 61)
		local num = getColorNum(x1 , y1 , x2 , y2 , "8d723b-151515" , 0.9)
		print("获取选中颜色数量: "..num )
		if num > 20 then
			
		else
			print("没有选中, 需要点击")
			KF.TapE()
			ctx.item_num = 0
			ctx.放弃_idx = 1
		end
		
		return true
	end
	return false
end

function M.接取一次任务(ctx)
	print("开始接取一次性任务,当前标题: "..ctx.当前标题)
	
	local num = KF.Aocr_num_retry(363 , 671 , 388 , 694)
	if num >= 10 then
		print("当前任务已经完成: ")
		ctx.act = "完成"
		return
	end
	
	if util.swiche_item_(ctx.当前标题) then
		
		if ctx.左侧栏数量 == 0 then
			ctx.左侧栏数量 = util.获取日常任务列表框()
		end
		
		print("当前标题数量: "..ctx.左侧栏数量)
		
		local x , y , x1 , y1 = getTaskXY(ctx.一次性标题栏 )
		print(x , y , x1 , y1)
		
		local num = getColorNum(x , y , x1 , y1 + 30 , "dfcca5-202020" , 0.9)
		print("获取选中颜色数量: "..num )
		
		if ctx.选中左侧 then
			print("已经选中了,开始查找")
			print("当前接取计次: "..ctx.接取计次..ctx.当前任务)
			if M.fidn_task(1099 , 502 , 1169 , 633 , ctx.当前任务) then
				print("当前接取计次: "..ctx.接取计次..ctx.当前任务)
				
				ctx.接取计次 = ctx.接取计次 + 1
				ctx.滑动计次 = 0
				if ctx.接取计次 >= 6 then
					ctx.act = "执行任务"
					ctx.接取计次 = 0
					ctx.选中左侧 = false
				end
				KF.TapE()
			else
				KF.gn_精准滑动( 637 , 583 , 645 , 398 )
				print("没有找到一次性接取,滑动: "..ctx.滑动计次)
				ctx.滑动计次 = ctx.滑动计次 + 1
				if ctx.滑动计次 >= 5 then
					print("滑动超时了,切换下一栏")
					ctx.滑动计次 = 0
					ctx.选中左侧 = false
					if ctx.一次性标题栏 >= ctx.左侧栏数量 then
						ctx.一次性标题栏 = 1
						ctx.左侧栏数量 = 0
						if ctx.当前标题 == "精锐" then
							ctx.当前标题 = "野外"
						else
							print("普通任务执行完毕了,开始接取重复任务了")
							ctx.当前标题 = "精锐"
							ctx.当前任务 = "重复"
							ctx.左侧栏数量 = 0
						end
						
					else
						
						ctx.一次性标题栏 = ctx.一次性标题栏 + 1
					end
					
				end
			end
			
		else
			print("没有选中, 需要点击")
			KF.Tap(x + 100 , y + 20)
			ctx.选中左侧 = true
		end
		
	end
end

function M.接取重复任务(ctx)
	print("开始接取重复任务,当前标题: "..ctx.当前标题)
	
	local num = KF.Aocr_num_retry(363 , 671 , 388 , 694)
	if num >= 10 then
		print("当前任务已经完成: ")
		ctx.act = "完成"
		return
	end
	
	if util.swiche_item_(ctx.当前标题) then
		KF.ScreenCapture()
		sleep(100)
		if ctx.左侧栏数量 == 0 then
			ctx.左侧栏数量 = util.获取日常任务列表框()
		end
		
		print("当前标题数量: "..ctx.左侧栏数量)
		
		local x , y , x1 , y1 = getTaskXY(ctx.左侧栏数量 )
		print(x , y , x1 , y1)
		
		local num = getColorNum(x , y , x1 , y1 + 30 , "dfcca5-202020" , 0.9)
		print("获取选中颜色数量: "..num )
		if ctx.选中左侧 then
			print("已经选中了,开始查找")
			print("当前任务: "..ctx.当前任务)
			if M.fidn_task(1077 , 495 , 1127 , 624 , "一次") then
				ctx.接取计次 = ctx.接取计次 + 1
				ctx.滑动计次 = 0
				if ctx.接取计次 >= 5 then
					ctx.act = "执行任务"
					ctx.接取计次 = 0
					ctx.选中左侧 = false
				end
				KF.TapE()
			else
				KF.gn_精准滑动( 637 , 583 , 645 , 398 )
				print("没有找到一次性接取,滑动: "..ctx.滑动计次)
				ctx.滑动计次 = ctx.滑动计次 + 1
				if ctx.滑动计次 >= 8 then
					print("滑动超时了,切换下一栏")
					ctx.滑动计次 = 0
					ctx.左侧栏数量 = ctx.左侧栏数量 - 1
					ctx.选中左侧 = false
				end
			end
			
		else
			print("没有选中, 需要点击")
			KF.Tap(x + 100 , y + 20)
			ctx.选中左侧 = true
		end
		
	end
end

function M.fidn_并选中1()
	
	if KF.findImageSafe(63 , 49 , 752 , 89 , "标题括号.png" , 0.85) > - 1 then
		print("已经找到了," , KF.c_x , KF.c_y)
		local x1 , y1 , x2 , y2 = KF.get_offset(67 , 66 , 85 , 86 , 73 , 61)
		local num = getColorNum(x1 , y1 , x2 , y2 , "8d723b-151515" , 0.9)
		print("获取选中颜色数量: "..num )
		if num > 20 then
			print("已经选中了,开始查找")
		else
			print("没有选中, 需要点击")
			KF.TapE()
			
		end
		
		return true
	end
	return false
end

function M.daily_放弃(ctx)
	
	print("当前栏目: "..ctx.item_type.." 当前栏目列数: ".. ctx.item_num.." 当前栏目索引: "..ctx.inde )
	
	if M.fidn_并选中(ctx) then
		print("顶部栏已经选中")
		if ctx.item_num == 0 then
			print("开始获取数量??")
			sleep(1000)
			KF.ScreenCapture()
			sleep(100)
			ctx.item_num = util.获取日常任务列表框()
			print("获取到的任务栏有: "..ctx.item_num)
			ctx.item_num = 8
		end
		
		if KF.MulfindcolorE(Cor.states.challenge_task.放弃按钮 , true )then
		else
			print("没有找到放弃任务, 需要切换了任务栏了 ")
			
			if ctx.放弃_idx <= ctx.item_num then
				local x , y , x1 , y1 = getTaskXY(ctx.放弃_idx)
				print(x , y , x1 , y1)
				--KF.RandrangTap(x , y , x1 , y1)
				KF.Tap(x + 100 , y + 20)
				ctx.放弃_idx = ctx.放弃_idx + 1
			else
				print("还在这栏?")
				KF.gn_精准滑动(149 , 679 , 160 , 240)
				sleep(1000)
				print("滑动结束?")
				KF.ScreenCapture()
				ctx.放弃_idx = 1
				ctx.item_num = 0
			end
			
		end
		
	else
		print("没有标题栏了, 不需要放弃任务")
		ctx.放弃_idx = 1
		ctx.item_num = 0
		ctx.inde = 1
		
		return true
	end
	
	return false
end

function M.放弃任务(ctx)
	
	if M.fidn_并选中1() then
		
		if KF.findImageSafe(7 , 113 , 185 , 706 , "放弃括号.png" , 0.85) > - 1 then
			print("已经找到了," , KF.c_x , KF.c_y)
			ctx.滑动计次 = 0
			local x1 , y1 , x2 , y2 = KF.get_offset(69 , 138 , 134 , 168 , 98 , 143)
			local num = getColorNum(x1 , y1 , x2 , y2 , "decca4-202020" , 0.9)
			print("获取选中颜色数量: "..num )
			print(x1 , y1 , x2 , y2)
			if num > 20 then
				print("已经选中了,开始查找")
				
				if KF.MulfindcolorE(Cor.states.challenge_task.放弃按钮 , true )then
				else
					print("没有找到放弃按钮需要切换")
					KF.gn_精准滑动(618 , 200 , 626 , 575)
					
				end
				
			else
				print("没有选中, 需要点击")
				KF.TapE()
				
			end
		else
			print("没有找到放弃括号,需要滑动")
			ctx.滑动计次 = ctx.滑动计次 + 1
			
			if ctx.滑动计次 >= 2 then
				print("向下滑动")
				KF.gn_精准滑动(149 , 679 , 160 , 240)
				if ctx.滑动计次 >= 5 then
					ctx.滑动计次 = 0
				end
				
			else
				KF.gn_精准滑动( 160 , 240 , 149 , 679 )
				print("向上滑动")
			end
			
			sleep(1000)
		end
		
	else
		print("没有需要放弃的任务了")
		if ctx.检查指南 == false then
			ctx.act = "检查指南"
		else
			ctx.act = "接取任务"
		end
		
		ctx.滑动计次 = 0
	end
	
end

function M.flow_daily(ctx , sm)
	if KF.MulfindcolorE(Cor.states.challenge_task.全部领取 , true ) then
		return
	end
	print("当前任务: "..ctx.act)
	if ctx.act == "放弃任务" then
		M.放弃任务(ctx)
		
	elseif ctx.act == "接取任务" then
		print("开始接取任务了")
		
		if ctx.当前任务 == "一次" then
			M.接取一次任务(ctx)
		else
			print("接取重复任务")
			M.接取重复任务(ctx)
		end
		
		--[===[if M.daily_领取(ctx , sm) then
		ctx.act = "执行任务"
		end]===]
	elseif ctx.act == "接取重复任务" then
		--M.daily_领取_重复(ctx , sm )
		--获取列表框
		if M.daily_领取_重复(ctx , sm ) then
			ctx.act = "执行任务"
		end
		print("执行重复任务接取流程???")
		
	elseif ctx.act == "执行任务" then
		print("开始执行了 ")
		if KF.MulfindcolorE(Cor.states.challenge_task.自动进行 , true ) then
			
		end
		
	elseif ctx.act == "完成" then
		print("完成了")
		util.close()
	else
		util.close()
	end
	
end

local 坐标范围 = {
	["5-5"] = {传送点 = {994 , 221} , 二级地图范围 = {368 , 513 , 421 , 542} , 子地图 = {} , 挂机点 = "689,446-711,504-736,581"} ,
	["6-13"] = {传送点 = {997 , 222} , 二级地图范围 = {497 , 529 , 577 , 566} , 子地图 = {} , 挂机点 = "460,330-443,408-465,457-464,488"} ,
	["15-18"] = {传送点 = {994 , 278} , 二级地图范围 = {575 , 327 , 660 , 356} , 子地图 = {338 , 60 , 439 , 84} , 挂机点 = "608,285-609,338"} ,
	["20-27"] = {传送点 = {991 , 221} , 二级地图范围 = {812 , 277 , 876 , 306} , 子地图 = {} , 挂机点 = "678,435-646,498"} ,
	["25-26-1"] = {传送点 = {998 , 280} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {22 , 62 , 144 , 75} , 挂机点 = "816,401-776,541"} ,
	["25-26-2"] = {传送点 = {998 , 280} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {213 , 66 , 318 , 75} , 挂机点 = "489,452-674,353"} ,
	["21-26-1"] = {传送点 = {999 , 283} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {27 , 64 , 141 , 80} , 挂机点 = "692,488-768,357"} ,
	["21-26-2"] = {传送点 = {999 , 283} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {198 , 63 , 301 , 76} , 挂机点 = "501,467-563,411"} ,
	["30-37"] = {传送点 = {995 , 222} , 二级地图范围 = {296 , 360 , 374 , 393} , 子地图 = {} , 挂机点 = "698,340-647,228"} ,
	["31-56-1"] = {传送点 = {993 , 281} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {44 , 64 , 144 , 81} , 挂机点 = "666,418-559,442"} ,
	["31-56-2"] = {传送点 = {992 , 224} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {240 , 62 , 359 , 74} , 挂机点 = "843,445-836,314"} ,
	["31-56-3"] = {传送点 = {990 , 224} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {447 , 62 , 571 , 74} , 挂机点 = "744,463-564,428"} ,
	["35-55-1"] = {传送点 = {991 , 279} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {25 , 61 , 140 , 81} , 挂机点 = "599,454-507,463"} ,
	["35-55-2"] = {传送点 = {995 , 282} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {218 , 63 , 337 , 78} , 挂机点 = "612,290-637,385"} ,
	["35-55-3"] = {传送点 = {995 , 280} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {412 , 60 , 526 , 74} , 挂机点 = ""} ,
	["35-55-4"] = {传送点 = {994 , 226} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {604 , 62 , 728 , 74} , 挂机点 = ""} ,
	["35-55-5"] = {传送点 = {994 , 226} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {808 , 65 , 907 , 76} , 挂机点 = ""} ,
	["40-57"] = {传送点 = {998 , 222} , 二级地图范围 = {618 , 474 , 693 , 509} , 子地图 = {} , 挂机点 = "759,439-706,437"} ,
	["45-60"] = {传送点 = {992 , 223} , 二级地图范围 = {725 , 181 , 809 , 221} , 子地图 = {} , 挂机点 = ""} ,
	["精英15-18"] = {传送点 = {995 , 280} , 二级地图范围 = {575 , 327 , 660 , 356} , 子地图 = {} , 挂机点 = "610,370-609,325"} ,
	["精英21-26-1"] = {传送点 = {994 , 226} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {51 , 66 , 166 , 81} , 挂机点 = "687,381-763,399"} ,
	["精英21-26-2"] = {传送点 = {994 , 280} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {263 , 67 , 415 , 79} , 挂机点 = ""} ,
	["精英25-26-1"] = {传送点 = {995 , 225} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {44 , 60 , 180 , 77} , 挂机点 = ""} ,
	["精英25-26-2"] = {传送点 = {989 , 281} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {313 , 65 , 435 , 77} , 挂机点 = ""} ,
	["精英31-56-1"] = {传送点 = {995 , 227} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {50 , 63 , 196 , 84} , 挂机点 = ""} ,
	["精英31-56-2"] = {传送点 = {987 , 222} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {313 , 61 , 461 , 77} , 挂机点 = ""} ,
	["精英31-56-3"] = {传送点 = {997 , 225} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {585 , 65 , 724 , 76} , 挂机点 = ""} ,
}

function M.click_map(类别 , map_id)
	
	if map_id == "25-26" or map_id == "21-26" or map_id == "精英31-56" or map_id == "31-56" or map_id == "35-55" or map_id == "精英21-26" or map_id == "精英25-26" then
		if 类别 == "挂机" then
			
			if cfg.task.普通挂机子地图 == "地图1" then
				map_id = map_id.."-1"
			elseif cfg.task.普通挂机子地图 == "地图2" then
				map_id = map_id.."-2"
			elseif cfg.task.普通挂机子地图 == "地图3" then
				map_id = map_id.."-3"
			elseif cfg.task.普通挂机子地图 == "地图4" then
				map_id = map_id.."-4"
			elseif cfg.task.普通挂机子地图 == "地图5" then
				map_id = map_id.."-5"
			end
		else
			if cfg.task.普通采集子地图 == "地图1" then
				map_id = map_id.."-1"
			elseif cfg.task.普通采集子地图 == "地图2" then
				map_id = map_id.."-2"
			elseif cfg.task.普通采集子地图 == "地图3" then
				map_id = map_id.."-3"
			elseif cfg.task.普通采集子地图 == "地图4" then
				map_id = map_id.."-4"
			elseif cfg.task.普通采集子地图 == "地图5" then
				map_id = map_id.."-5"
			end
		end
		
	end
	print("map_id: "..map_id)
	return 坐标范围[map_id]
	
end

function M.解析并返回坐标(str )
	
	local points = {}
	for pair in string.gmatch(str , "[^%-]+") do
		local x , y = string.match(pair , "(%d+),(%d+)")
		if x and y then
			table.insert(points , {x = tonumber(x) , y = tonumber(y)})
		end
	end
	
	return points
	
end

function M.get_point()
	--获取挂机坐标
	
end
local function is_empty_table(t)
	return next(t) == nil
end
function M.afk_map(ctx , sm)
	--地图挂机操作
	print("小地图操作")
	local cx , cy = - 1 , - 1
	local map_page = util.map_page()
	print("当前地图界面: "..map_page.."当前动作: "..ctx.act)
	if map_page == "一级地图" then
		--点击大地图
		if ctx.act == "选择大地图" then
			--选择地图
			ctx.maparr = M.click_map("挂机" , cfg.task.挂机地图)
			print(ctx.maparr)
			if ctx.maparr then
				KF.RandrangTap(table.unpack(ctx.maparr.二级地图范围))
				ctx.act = "选择小地图"
			end
		else
			print("其他操作,返回")
			util.bacK()
		end
		
	elseif map_page == "二级地图" then
		--选择传送点
		--寻路判断是否到达
		if ctx.act == "选择小地图" then
			
			if ctx.maparr then
				if string.find(cfg.task.挂机地图 , "精英") then
					print("精英地图,点击精英")
					KF.RandrangTap(1081 , 118 , 1131 , 134 , "精英")
				else
					if not is_empty_table(ctx.maparr.子地图) then
						print("子地图不是空表,点击子地图")
						KF.RandrangTap(table.unpack(ctx.maparr.子地图))
						--sleep(500)
					end
				end
				
				tap(ctx.maparr.传送点[1] , ctx.maparr.传送点[2])
				
				ctx.act = "点击传送"
				
			else
				
				ctx.act = "选择大地图"
				util.bacK()
			end
		elseif ctx.act == "点击寻路" then
			print("点击寻路")
			if cfg.task.普通挂机点 == "默认" or cfg.task.普通挂机点 == "定点" and cfg.task.普通挂机坐标 == "" then
				print("执行默认挂机点")
				ctx.point_arr = M.解析并返回坐标(ctx.maparr.挂机点 )
			else
				print("需要执行自定义挂机点了")
				print("cfg.task.普通挂机点"..cfg.task.普通挂机坐标)
				ctx.point_arr = M.解析并返回坐标(cfg.task.普通挂机坐标 )
			end
			if ctx.idx > #ctx.point_arr then
				--重置
				ctx.idx = 1
			end
			
			cx , cy = ctx.point_arr[ctx.idx].x , ctx.point_arr[ctx.idx].y
			
			tap(cx , cy)
			sleep(1000)
			tap(cx , cy - 45)
			sleep(1000)
			ctx.act = "寻路中"
			
		elseif ctx.act == "寻路中" then
			print("开始寻路了")
			
			if util.map_find_way(ctx.point_arr[ctx.idx].x , ctx.point_arr[ctx.idx].y) then
				print("已经到了目的地")
				util.bacK()
				ctx.fid_way_count = 0
				ctx.act = "开始挂机"
			end
			ctx.fid_way_count = ctx.fid_way_count + 1
			print("寻路计次: "..ctx.fid_way_count)
			if ctx.fid_way_count >= 30 then
				ctx.fid_way_count = 0
				ctx.act = "选择大地图"
			end
			sm.params.msgs = ctx.act..(30 - ctx.fid_way_count)
		elseif ctx.act == "选择大地图" then
			KF.RandrangTap(202 , 16 , 272 , 28 , "点击返回大地图")
		else
			if ctx.act == "点击传送" then
				ctx.点击传送计次 = ctx.点击传送计次 + 1
				if ctx.点击传送计次 >= 3 then
					ctx.点击传送计次 = 0
					ctx.act = "选择大地图"
				end
				
			end
			
			util.bacK()
		end
		
	elseif map_page == "二级选中" then
		--点击传送
		
		if ctx.act == "点击传送" then
			print("开始点击传送???")
			KF.RandrangTap(1004 , 665 , 1121 , 690 , "点击传送")
			sleep(1000)
			ctx.点击传送计次 = 0
			ctx.act = "点击寻路"
		else
			util.bacK()
		end
	else
		
		if ctx.act == "点击传送" then
			ctx.点击传送计次 = ctx.点击传送计次 + 1
			if ctx.点击传送计次 >= 3 then
				ctx.点击传送计次 = 0
				ctx.act = "选择大地图"
			end
			
		end
		util.bacK()
	end
	
end

--副本地图挂机
function M.副本选择挂机(ctx , sm)
	--地图挂机操作
	
	--寻路判断是否到达
	
	if ctx.act == "定点寻路" then
		print("点击寻路")
		
		if ctx.now_act == "混沌神殿" then
			if cfg.task.混沌神殿挂机点 == "默认" or cfg.task.混沌神殿挂机点 == "定点" and cfg.task.混沌神殿坐标 == "" then
				print("执行默认挂机点")
				local srt = "841,153-857,261-723,255-604,248-571,138-599,367-486,376"
				ctx.point_arr = M.解析并返回坐标(srt )
			else
				print("需要执行自定义挂机点了")
				print("cfg.task.混沌神殿坐标"..cfg.task.混沌神殿坐标)
				ctx.point_arr = M.解析并返回坐标(cfg.task.混沌神殿坐标 )
			end
		elseif ctx.now_act == "福尔克房" then
			if cfg.task.福尔克房挂机点 == "默认" or cfg.task.福尔克房挂机点 == "定点" and cfg.task.福尔克坐标 == "" then
				print("执行默认挂机点")
				
				if cfg.task.福尔克房模式 == "挂机" then
					print("开始挂机")
					local srt = "634,290-760,313-616,228-540,291-884,341-834,461"
				else
					print("采集坐标")
					local srt = "761,397-777,452-764,360-710,343-733,311-687,320-622,279-569,295-540,337-463,377-450,405-494,439-582,426-573,476-530,516"
					
				end
				local srt = "634,290-760,313-616,228-540,291-884,341-834,461"
				ctx.point_arr = M.解析并返回坐标(srt )
				
			else
				print("需要执行自定义挂机点了")
				print("cfg.task.福尔克坐标"..cfg.task.福尔克坐标)
				ctx.point_arr = M.解析并返回坐标(cfg.task.福尔克坐标 )
			end
		end
		
		if ctx.idx > #ctx.point_arr then
			--重置
			ctx.idx = 1
		end
		
		cx , cy = ctx.point_arr[ctx.idx].x , ctx.point_arr[ctx.idx].y
		
		tap(cx , cy)
		sleep(1000)
		tap(cx , cy - 45)
		sleep(1000)
		ctx.act = "寻路中"
		
	elseif ctx.act == "寻路中" then
		print("开始寻路了")
		
		if util.map_find_way(ctx.point_arr[ctx.idx].x , ctx.point_arr[ctx.idx].y) then
			print("已经到了目的地")
			util.bacK()
			ctx.fid_way_count = 0
			
			if ctx.now_act == "福尔克房" and cfg.task.福尔克房模式 == "采集" then
				ctx.act = "开始挂机"
			else
				ctx.act = "开始挂机"
			end
			
		end
		ctx.fid_way_count = ctx.fid_way_count + 1
		print("寻路计次: "..ctx.fid_way_count)
		if ctx.fid_way_count >= 30 then
			ctx.fid_way_count = 0
			ctx.act = "定点寻路"
		end
		sm.params.msgs = ctx.act..(30 - ctx.fid_way_count)
	else
		print("其他动作,返回")
		util.bacK()
		
	end
	
end

function M.ocr_inst_num()
	
	return KF.Aocr_num_retry(1097 , 145 , 1140 , 196)
end

function M.check_at_inst()
	if KF.findImageSafe(169 , 1 , 399 , 57 , "副本内图标.png" , 0.85) > - 1 then
		return true
	end
	
	return false
end

function M.is_inst_run()
	if KF.MulfindcolorE(Cor.states.inst_rwd.副本可以进入) then
		return true
	elseif KF.MulfindcolorE(Cor.states.inst_rwd.副本_不可进入) then
		return false
	end
	return nil
end

function M.ocr_巴尔基里的殿堂()
	local 当前模式 = ""
	
	if cfg.task.巴尔基里模式 == "经验" then
		当前模式 = "经验房间"
	elseif cfg.task.巴尔基里模式 == "黄金" then
		当前模式 = "黄金房间"
	elseif cfg.task.巴尔基里模式 == "采集" then
		当前模式 = "琥珀房间"
	elseif cfg.task.巴尔基里模式 == "boss" then
		当前模式 = "boss房间"
	end
	if cfg.task.巴尔基里等级 == "随机" or cfg.task.巴尔基里模式 == "采集" then
	else
		当前模式 = 当前模式..cfg.task.巴尔基里等级
	end
	
	local x , y = KF.Aocr_fid_str_retry(494 , 109 , 811 , 151 , 当前模式)
	print("开始识别当前模式: "..当前模式)
	return x , y
end

function M.ocr_成长副本()
	local 当前模式 = "成长房间"
	
	if cfg.task.成长殿堂等级 == "随机" or cfg.task.成长殿堂模式 == "采集" then
	else
		当前模式 = 当前模式..cfg.task.成长殿堂等级
	end
	
	local x , y = KF.Aocr_fid_str_retry(494 , 109 , 811 , 151 , 当前模式)
	print("开始识别当前模式: "..当前模式)
	return x , y
end

function M.set_巴尔基里的殿堂(ctx)
	local click_tp = false
	if ctx.ocr_map == false then
		
		if KF.MulfindcolorE(Cor.states.inst_rwd.可以识别) then
			ctx.ocr_count = 0
			
			local x , y = M.ocr_巴尔基里的殿堂()
			if x > - 1 then
				ctx.ocr_map = true
			else
				click_tp = true
			end
			
		end
		ctx.ocr_count = ctx.ocr_count + 1
		if ctx.ocr_count >= 5 then
			ctx.ocr_count = 0
			print("识别超时,点击传送")
			click_tp = true
		end
		if click_tp then
			KF.RandrangTap(1161 , 87 , 1175 , 111 , "点击传送")
		end
		
	else
		return true
		
	end
	return false
end

function M.set_赛季副本(ctx)
	local click_tp = false
	if ctx.ocr_map == false then
		
		if KF.MulfindcolorE(Cor.states.inst_rwd.可以识别) then
			ctx.ocr_count = 0
			
			local x , y = M.ocr_成长副本()
			if x > - 1 then
				ctx.ocr_map = true
			else
				click_tp = true
			end
			
		end
		ctx.ocr_count = ctx.ocr_count + 1
		if ctx.ocr_count >= 5 then
			ctx.ocr_count = 0
			print("识别超时,点击传送")
			click_tp = true
		end
		if click_tp then
			KF.RandrangTap(1161 , 87 , 1175 , 111 , "点击传送")
		end
		
	else
		return true
		
	end
	return false
end

function M.select_inst(ctx)
	--选择层数
	if ctx.act == "选择副本" then
		if cfg.task.巴尔基里的殿堂 == "true" then
			ctx.now_act = "巴尔基里的殿堂"
			if cfg.task.巴尔基里难度 == "普通" then
				KF.RandrangTap(40 , 58 , 112 , 92 , "点击一般")
			elseif cfg.task.巴尔基里难度 == "跨服" then
				KF.RandrangTap(174 , 57 , 238 , 83 , "点击精锐")
			end
			
			sleep(1000)
			KF.RandrangTap(65 , 177 , 193 , 206 , "点击瓦尔基里殿堂")
			ctx.act = "选择层级"
			
		elseif cfg.task.混沌神殿 == "true" then
			ctx.now_act = "混沌神殿"
			if cfg.task.混沌神殿 == "普通" then
				KF.RandrangTap(40 , 58 , 112 , 92 , "点击一般")
			elseif cfg.task.混沌神殿 == "跨服" then
				KF.RandrangTap(174 , 57 , 238 , 83 , "点击精锐")
			end
			
			sleep(1000)
			KF.RandrangTap(66 , 276 , 186 , 308 , "点击混沌神殿")
			ctx.act = "选择层级"
			
		elseif cfg.task.福尔克房 == "true" then
			ctx.now_act = "福尔克房"
			if cfg.task.福尔克房难度 == "普通" then
				KF.RandrangTap(40 , 58 , 112 , 92 , "点击一般")
			elseif cfg.task.福尔克房难度 == "跨服" then
				KF.RandrangTap(174 , 57 , 238 , 83 , "点击精锐")
			end
			
			sleep(1000)
			KF.RandrangTap(54 , 388 , 177 , 419 , "点击福尔克房")
			ctx.act = "选择层级"
			
		else
			print("没有选中")
			ctx.act = "完成副本"
		end
	elseif ctx.act == "选择层级" then
		local select_num
		local num = M.ocr_inst_num()
		if ctx.now_act == "巴尔基里的殿堂" then
			if cfg.task.巴尔基里地图 == "1层-25级" then
				select_num = 1
			elseif cfg.task.巴尔基里地图 == "2层-35级" then
				select_num = 2
			elseif cfg.task.巴尔基里地图 == "3层-45级" then
				select_num = 3
			end
		elseif ctx.now_act == "混沌神殿" then
			
			if cfg.task.混沌神殿地图 == "1层-35级" then
				select_num = 1
			elseif cfg.task.混沌神殿地图 == "2层-40级" then
				select_num = 2
			elseif cfg.task.混沌神殿地图 == "3层-45级" then
				select_num = 3
			elseif cfg.task.混沌神殿地图 == "4层-50级" then
				select_num = 4
			elseif cfg.task.混沌神殿地图 == "5层-55级" then
				select_num = 5
			end
		elseif ctx.now_act == "福尔克房" then
			if cfg.task.福尔克房地图 == "1层-35级" then
				select_num = 1
			elseif cfg.task.福尔克房地图 == "2层-40级" then
				select_num = 2
			elseif cfg.task.福尔克房地图 == "3层-45级" then
				select_num = 3
			elseif cfg.task.福尔克房地图 == "4层-50级" then
				select_num = 4
			elseif cfg.task.福尔克房地图 == "5层-55级" then
				select_num = 5
			end
			
		end
		if select_num == num then
			local ret = M.is_inst_run()
			if ret~= nil then
				if ret then
					KF.RandrangTap(1018 , 649 , 1166 , 681 , "可以进入,进入副本")
					ctx.act = "选择挂机"
				else
					print("副本无法进入")
					cfg.task[ctx.now_act] = "false"
					ctx.act = "选择副本"
				end
			else
				print("没有找到副本进入标识")
				
				ctx.act = "选择副本"
			end
		elseif num > select_num then
			KF.RandrangTap(999 , 158 , 1012 , 182 , "点击左边")
		else
			KF.RandrangTap(1225 , 157 , 1234 , 176 , "点击右边")
		end
	else
		util.bacK()
	end
	
end

function M.select_成长副本(ctx)
	--选择层数
	if ctx.act == "选择副本" then
		if cfg.task.成长殿堂 == "true" then
			
			KF.RandrangTap(290 , 67 , 366 , 81 , "成长殿堂")
			sleep(1000)
			ctx.act = "选择层级"
			
		else
			print("没有选中")
			ctx.act = "完成副本"
		end
	elseif ctx.act == "选择层级" then
		local select_num
		local num = M.ocr_inst_num()
		if cfg.task.成长殿堂地图 == "1层-25级" then
			select_num = 1
		elseif cfg.task.成长殿堂地图 == "2层-35级" then
			select_num = 2
		elseif cfg.task.成长殿堂地图 == "3层-45级" then
			select_num = 3
		elseif cfg.task.成长殿堂地图 == "4层-55级" then
			select_num = 4
		end
		if select_num == num then
			local ret = M.is_inst_run()
			if ret~= nil then
				if ret then
					KF.RandrangTap(1018 , 649 , 1166 , 681 , "可以进入,进入副本")
					ctx.act = "选择挂机"
				else
					print("副本无法进入")
					cfg.task.成长殿堂 = "false"
					ctx.act = "完成副本"
				end
			else
				print("没有找到副本进入标识")
				
				ctx.act = "选择副本"
			end
		elseif num > select_num then
			KF.RandrangTap(999 , 158 , 1012 , 182 , "点击左边")
		else
			KF.RandrangTap(1225 , 157 , 1234 , 176 , "点击右边")
		end
	else
		util.bacK()
	end
	
end

function M.select_迷宫(sm)
	if sm.params.lv >= 28 and cfg.task.斯巴法迷宫 == "true" then
		print("选择第一个迷宫")
		KF.RandrangTap(35 , 178 , 136 , 218 , "点击斯巴法迷宫")
		return true
	elseif sm.params.lv >= 35 and cfg.task.卡拉迷宫 == "true" then
		KF.RandrangTap(25 , 287 , 140 , 313 , "点击卡拉迷宫")
		return true
	else
		print("等级没有达到,不选择迷宫")
		
	end
	return false
end

function M.迷宫操作(ctx , sm)
	if ctx.act == "选择副本" then
		if M.select_迷宫(sm) then
			ctx.act = "选择层级"
		else
			ctx.act = "完成副本"
			
		end
	elseif ctx.act == "选择层级" then
		local num = M.ocr_inst_num()
		local select_num
		if cfg.task.斯巴法迷宫 == "true" then
			if cfg.task.斯巴法迷宫地图 == "1层-28级" then
				ctx.select_num = 1
				
			elseif cfg.task.斯巴法迷宫地图 == "2层-35级" then
				ctx.select_num = 2
			elseif cfg.task.斯巴法迷宫地图 == "3层-40级" then
				ctx.select_num = 3
			elseif cfg.task.斯巴法迷宫地图 == "4层-45级" then
				ctx.select_num = 4
			end
		elseif cfg.task.卡拉迷宫 == "true" then
			if cfg.task.卡拉迷宫地图 == "1层-35级" then
				ctx.select_num = 1
			elseif cfg.task.卡拉迷宫地图 == "2层-40级" then
				ctx.select_num = 2
			elseif cfg.task.卡拉迷宫地图 == "3层-45级" then
				ctx.select_num = 3
				
			end
		end
		if ctx.select_num == num then
			local ret = M.is_inst_run()
			if ret~= nil then
				if ret then
					KF.RandrangTap(1068 , 667 , 1169 , 684 , "可以进入,进入副本")
					ctx.act = "点击坐标"
				else
					print("副本无法进入")
					cfg.task[ctx.now_act] = "false"
					ctx.act = "完成副本"
				end
			else
				print("没有找到副本进入标识")
				
				ctx.act = "选择副本"
			end
		elseif num > ctx.select_num then
			KF.RandrangTap(999 , 158 , 1012 , 182 , "点击左边")
		else
			KF.RandrangTap(1225 , 157 , 1234 , 176 , "点击右边")
		end
	else
		util.close()
	end
	
end

function M.迷宫_get_point(ctx)
	--获取迷宫坐标
	local 斯巴法坐标组1_3 = "653,594-548,599-541,475-545,317-534,168-652,216-641,474-748,573-871,599-781,346"
	local 斯巴法坐标组4_5 = "634,142-774,149-891,162-882,266-637,268-381,268-508,388-631,392-629,524-776,639-874,635"
	local 卡拉迷宫1_3 = "842,262-735,273-616,257-575,146-599,359-465,371-601,480-448,573-684,582"
	
	print("点击寻路")
	
	if ctx.act == "点击坐标" then
		if cfg.task.斯巴法迷宫 == "true"then
			if cfg.task.斯巴法迷宫挂机点 == "默认" or cfg.task.斯巴法迷宫坐标 == "" then
				print("执行默认挂机点")
				if ctx.select_num <= 3 then
					ctx.point_arr = M.解析并返回坐标(斯巴法坐标组1_3)
				else
					ctx.point_arr = M.解析并返回坐标(斯巴法坐标组4_5)
				end
			else
				print("需要执行自定义挂机点了"..cfg.task.斯巴法迷宫坐标)
				ctx.point_arr = M.解析并返回坐标(cfg.task.斯巴法迷宫坐标 )
			end
		else
			if cfg.task.卡拉坐标 == "" or cfg.task.卡拉迷宫挂机点 == "默认" then
				print("执行默认挂机点")
				ctx.point_arr = M.解析并返回坐标(卡拉迷宫1_3 )
			else
				ctx.point_arr = gn.解析并返回坐标(cfg.task.卡拉坐标)
			end
		end
		print(ctx.point_arr)
		if ctx.idx > #ctx.point_arr then
			--重置
			ctx.idx = 1
		end
		
		cx , cy = ctx.point_arr[ctx.idx].x , ctx.point_arr[ctx.idx].y
		
		tap(cx , cy)
		sleep(500)
		tap(cx , cy - 45)
		sleep(1000)
		ctx.act = "寻路中"
	elseif ctx.act == "寻路中" then
		if util.map_find_way(ctx.point_arr[ctx.idx].x , ctx.point_arr[ctx.idx].y) then
			print("已经到了目的地")
			util.bacK()
			ctx.fid_way_count = 0
			ctx.act = "开始挂机"
		end
		print("开始寻路; "..ctx.fid_way_count)
		ctx.fid_way_count = ctx.fid_way_count + 1
		if ctx.fid_way_count >= 50 then
			ctx.act = "选择副本"
			ctx.fid_way_count = 0
		end
		
	else
		util.bacK()
	end
	
end

local 采集范围 = {
	["5-5"] = {传送点 = {994 , 221} , 二级地图范围 = {368 , 513 , 421 , 542} , 子地图 = {} , 挂机点 = "689,446-711,504-736,581"} ,
	["6-13"] = {传送点 = {997 , 222} , 二级地图范围 = {497 , 529 , 577 , 566} , 子地图 = {} , 挂机点 = "623,421-698,432-754,501-679,540-514,474-441,407-494,281-682,375-761,565-668,321"} ,
	["15-18"] = {传送点 = {994 , 278} , 二级地图范围 = {575 , 327 , 660 , 356} , 子地图 = {338 , 60 , 439 , 84} , 挂机点 = "608,285-609,338"} ,
	["20-27"] = {传送点 = {991 , 221} , 二级地图范围 = {812 , 277 , 876 , 306} , 子地图 = {} , 挂机点 = "736,437-679,471-646,509-671,559-670,386-556,451-514,453-480,403-528,366-535,325-437,391"} ,
	["25-26-1"] = {传送点 = {998 , 280} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {22 , 62 , 144 , 75} , 挂机点 = "816,401-776,541"} ,
	["25-26-2"] = {传送点 = {998 , 280} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {213 , 66 , 318 , 75} , 挂机点 = "489,452-674,353"} ,
	["21-26-1"] = {传送点 = {999 , 283} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {27 , 64 , 141 , 80} , 挂机点 = "692,488-768,357"} ,
	["21-26-2"] = {传送点 = {999 , 283} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {198 , 63 , 301 , 76} , 挂机点 = "501,467-563,411"} ,
	["30-37"] = {传送点 = {995 , 222} , 二级地图范围 = {296 , 360 , 374 , 393} , 子地图 = {} , 挂机点 = "698,340-647,228"} ,
	["31-56-1"] = {传送点 = {993 , 281} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {44 , 64 , 144 , 81} , 挂机点 = "666,418-559,442"} ,
	["31-56-2"] = {传送点 = {992 , 224} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {240 , 62 , 359 , 74} , 挂机点 = "843,445-836,314"} ,
	["31-56-3"] = {传送点 = {990 , 224} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {447 , 62 , 571 , 74} , 挂机点 = "744,463-564,428"} ,
	["35-55-1"] = {传送点 = {991 , 279} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {25 , 61 , 140 , 81} , 挂机点 = "581,402-600,453-505,464-520,534-493,573"} ,
	["35-55-2"] = {传送点 = {995 , 282} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {218 , 63 , 337 , 78} , 挂机点 = "612,290-637,385"} ,
	["35-55-3"] = {传送点 = {995 , 280} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {412 , 60 , 526 , 74} , 挂机点 = ""} ,
	["35-55-4"] = {传送点 = {994 , 226} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {604 , 62 , 728 , 74} , 挂机点 = ""} ,
	["35-55-5"] = {传送点 = {994 , 226} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {808 , 65 , 907 , 76} , 挂机点 = ""} ,
	["40-57"] = {传送点 = {998 , 222} , 二级地图范围 = {618 , 474 , 693 , 509} , 子地图 = {} , 挂机点 = "759,439-706,437"} ,
	["45-60"] = {传送点 = {992 , 223} , 二级地图范围 = {725 , 181 , 809 , 221} , 子地图 = {} , 挂机点 = ""} ,
	["精英15-18"] = {传送点 = {995 , 280} , 二级地图范围 = {575 , 327 , 660 , 356} , 子地图 = {} , 挂机点 = "610,370-609,325"} ,
	["精英21-26-1"] = {传送点 = {994 , 226} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {51 , 66 , 166 , 81} , 挂机点 = "687,381-763,399"} ,
	["精英21-26-2"] = {传送点 = {994 , 280} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {263 , 67 , 415 , 79} , 挂机点 = ""} ,
	["精英25-26-1"] = {传送点 = {995 , 225} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {44 , 60 , 180 , 77} , 挂机点 = ""} ,
	["精英25-26-2"] = {传送点 = {989 , 281} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {313 , 65 , 435 , 77} , 挂机点 = ""} ,
	["精英31-56-1"] = {传送点 = {995 , 227} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {50 , 63 , 196 , 84} , 挂机点 = ""} ,
	["精英31-56-2"] = {传送点 = {987 , 222} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {313 , 61 , 461 , 77} , 挂机点 = ""} ,
	["精英31-56-3"] = {传送点 = {997 , 225} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {585 , 65 , 724 , 76} , 挂机点 = ""} ,
}

function M.click_map1(类别 , map_id)
	
	if map_id == "25-26" or map_id == "21-26" or map_id == "精英31-56" or map_id == "31-56" or map_id == "35-55" or map_id == "精英21-26" or map_id == "精英25-26" then
		if 类别 == "挂机" then
			
			if cfg.task.普通挂机子地图 == "地图1" then
				map_id = map_id.."-1"
			elseif cfg.task.普通挂机子地图 == "地图2" then
				map_id = map_id.."-2"
			elseif cfg.task.普通挂机子地图 == "地图3" then
				map_id = map_id.."-3"
			elseif cfg.task.普通挂机子地图 == "地图4" then
				map_id = map_id.."-4"
			elseif cfg.task.普通挂机子地图 == "地图5" then
				map_id = map_id.."-5"
			end
		else
			if cfg.task.普通采集子地图 == "地图1" then
				map_id = map_id.."-1"
			elseif cfg.task.普通采集子地图 == "地图2" then
				map_id = map_id.."-2"
			elseif cfg.task.普通采集子地图 == "地图3" then
				map_id = map_id.."-3"
			elseif cfg.task.普通采集子地图 == "地图4" then
				map_id = map_id.."-4"
			elseif cfg.task.普通采集子地图 == "地图5" then
				map_id = map_id.."-5"
			end
		end
		
	end
	print("map_id: "..map_id)
	return 采集范围[map_id]
	
end

function M.afk_map1(ctx , sm)
	--地图挂机操作
	print("小地图操作")
	local cx , cy = - 1 , - 1
	local map_page = util.map_page()
	print("当前地图界面: "..map_page.."当前动作: "..ctx.act)
	if map_page == "一级地图" then
		--点击大地图
		if ctx.act == "选择大地图" then
			--选择地图
			if sm.params.lv_up then
				if ctx.选择地图 == false then
					local ret = rnd(0 , 1)
					print("开始选择地图,随机数为: " , ret)
					if ret > 0 then
						cfg.task.普通采集地图 = "6-13"
						print("当前选择地图为6-13")
					else
						cfg.task.普通采集地图 = "20-27"
						print("当前选择地图为20-27")
					end
					ctx.选择地图 = true
				end
				
			end
			
			ctx.maparr = M.click_map1("采集" , cfg.task.普通采集地图)
			print(ctx.maparr)
			if ctx.maparr then
				KF.RandrangTap(table.unpack(ctx.maparr.二级地图范围))
				ctx.act = "选择小地图"
			end
		else
			util.bacK()
		end
		
	elseif map_page == "二级地图" then
		--选择传送点
		--寻路判断是否到达
		if ctx.act == "选择小地图" then
			
			if ctx.maparr then
				if string.find(cfg.task.普通采集地图 , "精英") then
					print("精英地图,点击精英")
					KF.RandrangTap(1081 , 118 , 1131 , 134 , "精英")
				else
					if not is_empty_table(ctx.maparr.子地图) then
						print("子地图不是空表,点击子地图")
						KF.RandrangTap(table.unpack(ctx.maparr.子地图))
						--sleep(500)
					end
				end
				
				tap(ctx.maparr.传送点[1] , ctx.maparr.传送点[2])
				
				ctx.act = "点击传送"
				
			else
				
				ctx.act = "选择大地图"
				util.bacK()
			end
		elseif ctx.act == "点击寻路" then
			print("点击寻路")
			if sm.params.lv_up then
				cfg.task.普通采集点 = "默认"
			end
			
			if cfg.task.普通采集点 == "默认" or cfg.task.普通采集点 == "定点" and cfg.task.普通采集坐标 == "" then
				print("执行默认挂机点")
				ctx.point_arr = M.解析并返回坐标(ctx.maparr.挂机点 )
				print("当前坐标: " , ctx.point_arr)
			else
				print("需要执行自定义采集点了")
				print("cfg.task.普通采集坐标"..cfg.task.普通采集坐标)
				ctx.point_arr = M.解析并返回坐标(cfg.task.普通采集坐标 )
			end
			if ctx.idx > #ctx.point_arr then
				--重置
				ctx.idx = 1
			end
			
			cx , cy = ctx.point_arr[ctx.idx].x , ctx.point_arr[ctx.idx].y
			print("当前点击坐标点: " , cx , cy)
			tap(cx , cy)
			sleep(1000)
			tap(cx , cy - 45)
			sleep(1000)
			ctx.act = "寻路中"
			
		elseif ctx.act == "寻路中" then
			print("开始寻路了")
			
			if util.map_find_way(ctx.point_arr[ctx.idx].x , ctx.point_arr[ctx.idx].y) then
				print("已经到了目的地")
				util.bacK()
				ctx.fid_way_count = 0
				ctx.act = "采集"
			end
			ctx.fid_way_count = ctx.fid_way_count + 1
			print("寻路计次: "..ctx.fid_way_count)
			if ctx.fid_way_count >= 30 then
				ctx.fid_way_count = 0
				ctx.act = "选择大地图"
			end
			sm.params.msgs = ctx.act..(30 - ctx.fid_way_count)
			
		elseif ctx.act == "判断采集" then
			if util.map_find_way(ctx.point_arr[ctx.idx].x , ctx.point_arr[ctx.idx].y) then
				
				ctx.fid_way_count = ctx.fid_way_count + 1
				print("还在原地:"..ctx.fid_way_count)
				ctx.msg = "还在原地:"..ctx.fid_way_count
				if ctx.fid_way_count >= 15 then
					ctx.act = "点击寻路"
					ctx.idx = ctx.idx + 1
					ctx.fid_way_count = 0
				end
				
				--ctx.act = "采集"
			else
				print("没有在原地")
				ctx.act = "前往采集"
			end
		elseif ctx.act == "选择大地图" then
			KF.RandrangTap(202 , 16 , 272 , 28 , "点击返回大地图")
		else
			if ctx.act == "点击传送" then
				ctx.点击传送计次 = ctx.点击传送计次 + 1
				if ctx.点击传送计次 >= 3 then
					ctx.点击传送计次 = 0
					ctx.act = "选择大地图"
				end
				
			end
			util.bacK()
		end
		
	elseif map_page == "二级选中" then
		--点击传送
		
		if ctx.act == "点击传送" then
			print("开始点击传送???")
			KF.RandrangTap(1004 , 665 , 1121 , 690 , "点击传送")
			sleep(1000)
			ctx.点击传送计次 = 0
			ctx.act = "点击寻路"
		else
			util.bacK()
		end
	else
		if ctx.act == "点击传送" then
			ctx.点击传送计次 = ctx.点击传送计次 + 1
			if ctx.点击传送计次 >= 3 then
				ctx.点击传送计次 = 0
				ctx.act = "选择大地图"
			end
			
		end
		util.bacK()
	end
	
end

function M.是否采集中 ()
	return KF.MulfindcolorE(Cor.states.collect_map.采集扫描)
	
end

function M.采集操作(ctx)
	--点击采集
	if KF.findImageSafe(746 , 502 , 865 , 588 , "采集中.png" , 0.9) > - 1 then
		ctx.act = "前往采集"
	elseif M.是否采集中 () then
		ctx.act = "判断采集"
	else
		KF.RandrangTap(1021 , 651 , 1034 , 672 , "点击采集")
		sleep(2000)
	end
	
end

local 金币范围 = {
	["5-5"] = {传送点 = {994 , 221} , 二级地图范围 = {368 , 513 , 421 , 542} , 子地图 = {} , 挂机点 = "689,446-711,504-736,581"} ,
	["6-13"] = {传送点 = {997 , 222} , 二级地图范围 = {497 , 529 , 577 , 566} , 子地图 = {} , 挂机点 = "460,330-443,408-465,457-464,488"} ,
	["15-18"] = {传送点 = {994 , 278} , 二级地图范围 = {575 , 327 , 660 , 356} , 子地图 = {338 , 60 , 439 , 84} , 挂机点 = "608,285-609,338"} ,
	["20-27"] = {传送点 = {991 , 221} , 二级地图范围 = {812 , 277 , 876 , 306} , 子地图 = {} , 挂机点 = "678,435-646,498"} ,
	["25-26-1"] = {传送点 = {998 , 280} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {22 , 62 , 144 , 75} , 挂机点 = "816,401-776,541"} ,
	["25-26-2"] = {传送点 = {998 , 280} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {213 , 66 , 318 , 75} , 挂机点 = "489,452-674,353"} ,
	["21-26-1"] = {传送点 = {999 , 283} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {27 , 64 , 141 , 80} , 挂机点 = "692,488-768,357"} ,
	["21-26-2"] = {传送点 = {999 , 283} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {198 , 63 , 301 , 76} , 挂机点 = "501,467-563,411"} ,
	["30-37"] = {传送点 = {995 , 222} , 二级地图范围 = {296 , 360 , 374 , 393} , 子地图 = {} , 挂机点 = "698,340-647,228"} ,
	["31-56-1"] = {传送点 = {993 , 281} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {44 , 64 , 144 , 81} , 挂机点 = "666,418-559,442"} ,
	["31-56-2"] = {传送点 = {992 , 224} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {240 , 62 , 359 , 74} , 挂机点 = "843,445-836,314"} ,
	["31-56-3"] = {传送点 = {990 , 224} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {447 , 62 , 571 , 74} , 挂机点 = "744,463-564,428"} ,
	["35-55-1"] = {传送点 = {991 , 279} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {25 , 61 , 140 , 81} , 挂机点 = "581,402-600,453-505,464-520,534-493,573"} ,
	["35-55-2"] = {传送点 = {995 , 282} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {218 , 63 , 337 , 78} , 挂机点 = "612,290-637,385"} ,
	["35-55-3"] = {传送点 = {995 , 280} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {412 , 60 , 526 , 74} , 挂机点 = ""} ,
	["35-55-4"] = {传送点 = {994 , 226} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {604 , 62 , 728 , 74} , 挂机点 = ""} ,
	["35-55-5"] = {传送点 = {994 , 226} , 二级地图范围 = {940 , 383 , 1019 , 428} , 子地图 = {808 , 65 , 907 , 76} , 挂机点 = ""} ,
	["40-57"] = {传送点 = {998 , 222} , 二级地图范围 = {618 , 474 , 693 , 509} , 子地图 = {} , 挂机点 = "759,439-706,437"} ,
	["45-60"] = {传送点 = {992 , 223} , 二级地图范围 = {725 , 181 , 809 , 221} , 子地图 = {} , 挂机点 = ""} ,
	["精英15-18"] = {传送点 = {995 , 280} , 二级地图范围 = {575 , 327 , 660 , 356} , 子地图 = {} , 挂机点 = "610,370-609,325"} ,
	["精英21-26-1"] = {传送点 = {994 , 226} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {51 , 66 , 166 , 81} , 挂机点 = "687,381-763,399"} ,
	["精英21-26-2"] = {传送点 = {994 , 280} , 二级地图范围 = {931 , 131 , 1006 , 169} , 子地图 = {263 , 67 , 415 , 79} , 挂机点 = ""} ,
	["精英25-26-1"] = {传送点 = {995 , 225} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {44 , 60 , 180 , 77} , 挂机点 = ""} ,
	["精英25-26-2"] = {传送点 = {989 , 281} , 二级地图范围 = {933 , 459 , 990 , 499} , 子地图 = {313 , 65 , 435 , 77} , 挂机点 = ""} ,
	["精英31-56-1"] = {传送点 = {995 , 227} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {50 , 63 , 196 , 84} , 挂机点 = ""} ,
	["精英31-56-2"] = {传送点 = {987 , 222} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {313 , 61 , 461 , 77} , 挂机点 = ""} ,
	["精英31-56-3"] = {传送点 = {997 , 225} , 二级地图范围 = {235 , 243 , 317 , 285} , 子地图 = {585 , 65 , 724 , 76} , 挂机点 = ""} ,
}

function M.click_map_金币(类别 , map_id)
	
	if map_id == "25-26" or map_id == "21-26" or map_id == "精英31-56" or map_id == "31-56" or map_id == "35-55" or map_id == "精英21-26" or map_id == "精英25-26" then
		if 类别 == "挂机" then
			
			if cfg.task.金币子地图 == "地图1" then
				map_id = map_id.."-1"
			elseif cfg.task.金币子地图 == "地图2" then
				map_id = map_id.."-2"
			elseif cfg.task.金币子地图 == "地图3" then
				map_id = map_id.."-3"
			elseif cfg.task.金币子地图 == "地图4" then
				map_id = map_id.."-4"
			elseif cfg.task.金币子地图 == "地图5" then
				map_id = map_id.."-5"
			end
		else
			if cfg.task.金币子地图 == "地图1" then
				map_id = map_id.."-1"
			elseif cfg.task.金币子地图 == "地图2" then
				map_id = map_id.."-2"
			elseif cfg.task.金币子地图 == "地图3" then
				map_id = map_id.."-3"
			elseif cfg.task.金币子地图 == "地图4" then
				map_id = map_id.."-4"
			elseif cfg.task.金币子地图 == "地图5" then
				map_id = map_id.."-5"
			end
		end
		
	end
	print("map_id: "..map_id)
	return 金币范围[map_id]
	
end

function M.afk_map_金币(ctx , sm)
	--地图挂机操作
	print("小地图操作")
	local cx , cy = - 1 , - 1
	local map_page = util.map_page()
	print("当前地图界面: "..map_page.."当前动作: "..ctx.act)
	if map_page == "一级地图" then
		--点击大地图
		if ctx.act == "选择大地图" then
			--选择地图
			ctx.maparr = M.click_map_金币("挂机" , cfg.task.金币地图)
			print(ctx.maparr)
			if ctx.maparr then
				KF.RandrangTap(table.unpack(ctx.maparr.二级地图范围))
				ctx.act = "选择小地图"
			end
		else
			print("其他操作,返回")
			util.bacK()
		end
		
	elseif map_page == "二级地图" then
		--选择传送点
		--寻路判断是否到达
		if ctx.act == "选择小地图" then
			
			if ctx.maparr then
				if string.find(cfg.task.金币地图 , "精英") then
					print("精英地图,点击精英")
					KF.RandrangTap(1081 , 118 , 1131 , 134 , "精英")
				else
					if not is_empty_table(ctx.maparr.子地图) then
						print("子地图不是空表,点击子地图")
						KF.RandrangTap(table.unpack(ctx.maparr.子地图))
						--sleep(500)
					end
				end
				
				tap(ctx.maparr.传送点[1] , ctx.maparr.传送点[2])
				
				ctx.act = "点击传送"
				
			else
				
				ctx.act = "选择大地图"
				util.bacK()
			end
		elseif ctx.act == "点击寻路" then
			print("点击寻路")
			if cfg.task.金币挂机点 == "默认" or cfg.task.金币挂机点 == "定点" and cfg.task.金币挂机定点 == "" then
				print("执行默认挂机点")
				ctx.point_arr = M.解析并返回坐标(ctx.maparr.挂机点 )
			else
				print("需要执行自定义挂机点了")
				print("cfg.task.普通挂机点"..cfg.task.金币挂机定点)
				ctx.point_arr = M.解析并返回坐标(cfg.task.金币挂机定点 )
			end
			if ctx.idx > #ctx.point_arr then
				--重置
				ctx.idx = 1
			end
			
			cx , cy = ctx.point_arr[ctx.idx].x , ctx.point_arr[ctx.idx].y
			
			tap(cx , cy)
			sleep(1000)
			tap(cx , cy - 45)
			sleep(1000)
			ctx.act = "寻路中"
			
		elseif ctx.act == "寻路中" then
			print("开始寻路了")
			
			if util.map_find_way(ctx.point_arr[ctx.idx].x , ctx.point_arr[ctx.idx].y) then
				print("已经到了目的地")
				util.bacK()
				ctx.fid_way_count = 0
				ctx.act = "开始挂机"
			end
			ctx.fid_way_count = ctx.fid_way_count + 1
			print("寻路计次: "..ctx.fid_way_count)
			if ctx.fid_way_count >= 30 then
				ctx.fid_way_count = 0
				ctx.act = "选择大地图"
			end
			sm.params.msgs = ctx.act..(30 - ctx.fid_way_count)
		elseif ctx.act == "选择大地图" then
			KF.RandrangTap(202 , 16 , 272 , 28 , "点击返回大地图")
		else
			if ctx.act == "点击传送" then
				ctx.点击传送计次 = ctx.点击传送计次 + 1
				if ctx.点击传送计次 >= 3 then
					ctx.点击传送计次 = 0
					ctx.act = "选择大地图"
				end
				
			end
			util.bacK()
		end
		
	elseif map_page == "二级选中" then
		--点击传送
		
		if ctx.act == "点击传送" then
			print("开始点击传送???")
			KF.RandrangTap(1004 , 665 , 1121 , 690 , "点击传送")
			sleep(1000)
			ctx.点击传送计次 = 0
			ctx.act = "点击寻路"
		else
			util.bacK()
		end
	else
		if ctx.act == "点击传送" then
			ctx.点击传送计次 = ctx.点击传送计次 + 1
			if ctx.点击传送计次 >= 3 then
				ctx.点击传送计次 = 0
				ctx.act = "选择大地图"
			end
			
		end
		
		util.bacK()
	end
	
end

local function 选中副本(副本)
	if 副本 == "boss" then
		if KF.MulfindcolorE(Cor.states.远征副本.boss选中) then
			return true
		else
			KF.RandrangTap(44 , 61 , 87 , 75)
		end
	elseif 副本 == "团队" then
		if KF.MulfindcolorE(Cor.states.远征副本.团队选中) then
			return true
		else
			KF.RandrangTap(175 , 65 , 219 , 74)
		end
	elseif 副本 == "赛季" then
		if KF.MulfindcolorE(Cor.states.远征副本.赛季选中) then
			return true
		else
			KF.RandrangTap(318 , 62 , 348 , 77)
		end
	end
	
	return false
end

local function 选择副本 (ctx)
	if ctx.当前副本 == "boss" then
		
		if cfg.task.boss_房间 == "boss1_28级" then
			KF.RandrangTap(40 , 211 , 87 , 278 , "boss1_28级")
			sleep(1000)
			KF.RandrangTap(1061 , 376 , 1083 , 401 , "boss1_28级")
		elseif cfg.task.boss_房间 == "boss1_45级" then
			KF.RandrangTap(48 , 217 , 84 , 287)
			sleep(1000)
			KF.RandrangTap(1109 , 372 , 1134 , 396)
			
		elseif cfg.task.boss_房间 == "boss2_35级" then
			KF.RandrangTap(142 , 228 , 186 , 287)
			sleep(1000)
			KF.RandrangTap(1061 , 376 , 1083 , 401)
		elseif cfg.task.boss_房间 == "boss2_50级" then
			KF.RandrangTap(142 , 228 , 186 , 287)
			sleep(1000)
			KF.RandrangTap(1109 , 372 , 1134 , 396)
			
		elseif cfg.task.boss_房间 == "boss3_40级" then
			KF.RandrangTap(232 , 215 , 282 , 275)
			sleep(1000)
			KF.RandrangTap(1061 , 376 , 1083 , 401)
		elseif cfg.task.boss_房间 == "boss3_55级" then
			KF.RandrangTap(232 , 215 , 282 , 275)
			sleep(1000)
			KF.RandrangTap(1109 , 372 , 1134 , 396)
		end
	end
	print("选择副本完成了")
	sleep(1000)
	KF.ScreenCapture()
	sleep(200)
end

local function 使用充能()
	if cfg.task.boss充能 == "true" then
		KF.RandrangTap(1126 , 304 , 1142 , 321 , "点击充能")
	end
end

function M.使用充能(ctx)
	if ctx.当前充能 == "boss" and cfg.task.boss充能 == "true" and 选中副本(ctx.当前充能) then
		
	elseif ctx.当前充能 == "团队" and cfg.task.boss充能 == "true" and 选中副本(ctx.当前充能) then
		
	elseif ctx.当前充能 == "赛季" and cfg.task.boss充能 == "true" and 选中副本(ctx.当前充能) then
		
	end
	
end

function M.选择远征副本(ctx)
	if ctx.act == "选择副本" then
		
		if 选中副本(ctx.当前副本) then
			print("副本已经选中了,开始选择副本")
			选择副本 (ctx)
			
		end
		
	else
		util.bacK()
	end
	
end

function M.领取赛季指令()
	
end

return M
