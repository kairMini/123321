local M = {}
local KF = require("util.KF")
local colors = require("util.colors")
local cfg = require("util.config")
local util = require("util.util")
TURING = require("TURING")

local mapArr = {
	{ ID = 1 , x = 644 , y = 645 , npc = "外城入口" } ,
	{ ID = 2 , x = 636 , y = 371 , npc = "风之码头"} ,
	{ ID = 3 , x = 480 , y = 454 , npc = ""} ,
	{ ID = 4 , x = 439 , y = 455 , npc = ""} ,
	{ ID = 5 , x = 576 , y = 556 , npc = "流浪者野营地"} ,
	{ ID = 6 , x = 712 , y = 378 , npc = "岔路水源地"} ,
	{ ID = 7 , x = 645 , y = 645 , npc = "外城入口"} ,
	
}

--673,651

for _ , v in ipairs(mapArr) do
	v.x1 = v.x - 32
	v.y1 = v.y - 26
	v.x2 = v.x + 22
	v.y2 = v.y + 28
end
function M.mapdate(mapArr , ID)
	
	for _ , map in ipairs(mapArr) do
		if map.ID == ID then
			return map
		end
	end
	
	return nil
end

function M.swich_bag_item(item)
	if item == "消耗品" then
		if KF.MulfindcolorD(colors.bag.消耗品栏_选中) then
			print("消耗品界面")
			return true
		else
			KF.RandrangTapD(1086 , 102 , 1099 , 117 , "消耗品栏")
		end
	elseif item == "装备" then
		if KF.MulfindcolorD(colors.bag.物品栏_选中) then
			print("装备界面")
			return true
		else
			
			KF.RandrangTapD(989 , 101 , 1003 , 117 , "装备栏")
		end
		
	end
	return false
end

function M.check_box(x1 , y1 , x2 , y2)
	print("进入查找箱子物品")
	local pics = {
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
		"绿鸟" ,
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
		
	}
	
	local pic = table.concat(pics , ".png|") .. ".png"
	--print(pic)
	local ret , x , y = - 1 , - 1 , - 1
	ret , x , y = findImage(x1 , y1 , x2 , y2 , pic , 0.85)
	if x ~= - 1 and y ~= - 1 then
		print(ret)
		tap(x , y)
		sleep(500)
		tap(x , y)
		return ret
		
	else
		print("什么都没找到")
	end
	return ret
end

local function build_pic_str(pics)
	return table.concat(pics , ".png|") .. ".png"
end

-- 找一次:找到就删掉对应图片,并返回 ret0
function M.check_box1(pics , x1 , y1 , x2 , y2)
	print("进入查找箱子物品,当前图数量: "..#pics)
	
	if #pics == 0 then
		print("pics 已空,没有可找的图")
		return - 1
	end
	
	local pic_str = build_pic_str(pics)
	print(pic_str)
	local ret0 , x , y = findImage(x1 , y1 , x2 , y2 , pic_str , 0.83)
	
	if ret0 ~= nil and ret0 ~= - 1 and x ~= - 1 and y ~= - 1 then
		local lua_index = ret0 + 1
		local hit_name = pics[lua_index]
		
		print(string.format("找到: ret0=%d, name=%s" , ret0 , tostring(hit_name)))
		
		tap(x , y)
		sleep(500)
		tap(x , y)
		
		-- 删除已找到的图片名
		table.remove(pics , lua_index)
		print("已从 pics 移除: " .. tostring(hit_name))
		
		return ret0
	else
		print("什么都没找到")
		return - 1
	end
end

function M.check_back(click)
	print("进入检查回城")
	if KF.findImageD(637 , 603 , 897 , 683 , "回城券.png") then
		if click then
			KF.Tap(KF.c_x , KF.c_y)
		end
		return true
	end
	return false
end

function M.pop_bag()
	return KF.找色_界面识别点击(colors.bag.pop)
end

function M.back()
	if KF.MulfindcolorE(colors.states.back.杂货商人图标 , true) then
		if KF.MulfindcolorE(colors.states.back.移动 , true) then
			return true
		end
	else
		print("找不到商人图标")
	end
	return false
end

function M.find_way(name)
	local pic = {
		["杂货"] = "杂货商人.png" ,
		["技能"] = "技能商人.png" ,
		["仓库"] = "存包.png" ,
	}
	if KF.findImageSafe(34 , 49 , 76 , 227 , pic[name]) > - 1then
		
		--[===[local x = - 1
		local y = - 1
		x , y = findMultiColor(67 , 51 , 174 , 200 , "60573e-202020" , "0|5|645a3f-202020|18|-3|5d533a-202020|19|8|63593f-202020|-60|-9|655b42-202020|-57|12|5d553d-202020|-75|-9|645a41-202020|-69|13|625940-202020" , 0 , 0.9)
		]===]
		print(KF.c_x , KF.c_y)
		
		local x1 , y1 , x2 , y2 = KF.get_offset(125 , 95 , 172 , 115 , 52 , 98)
		local num = getColorNum(x1 , y1 , x2 , y2 , "655a40-151515" , 0.9)
		print(num )
		
		if num > 300 then
			print("正在寻路中")
		else
			print("没有寻路,点击")
			KF.Tap(KF.c_x , KF.c_y)
			sleep(1000)
		end
		
		return true
		--[===[elseif KF.findImageSafe(240 , 4 , 280 , 49 , "城内_暗.png" , 0.9) then
		print("找到暗图标了")
		KF.Tap(KF.c_x , KF.c_y)]===]
	else
		print("没有找到?")
		if KF.MulfindcolorE(colors.main.城内_暗 , true) then
			KF.ScreenCapture()
		else
			KF.gn_精准滑动(52 , 61 , 68 , 213)
			sleep(1000)
		end
		
	end
	return false
end

local buy = {
	["药水"] = "初级_批量.png" ,
	["移动"] = "传送_批量.png" ,
	["回城"] = "回城_批量.png" ,
	
}
local buy1 = {
	["药水"] = "中血药.png" ,
	["移动"] = "传送_批量.png" ,
	["回城"] = "回城_批量.png" ,
	
}

function M.set_buy (ctx , sm)
	local pic_name = buy[ctx.now_buy]
	if ctx.now_buy == "药水" then
		if sm.params.lv >= 25 then
			pic_name = buy1[ctx.now_buy]
			print("开始清除初级?")
			M.clean_buy()
			
		end
	end
	
	if KF.findImageSafe(405 , 194 , 727 , 513 , pic_name) > - 1 then
		print(KF.c_x , KF.c_y)
		KF.Tap(KF.c_x , KF.c_y)
		
	end
end

function M.set_buy_num (ctx , sm)
	KF.RandrangTap(506 , 475 , 546 , 519 , "归零")
	local num = 5
	if ctx.now_buy == "药水" then
		print("当前购买: "..cfg.task.红药购买)
		if sm.params.lv >= 25 and cfg.task.红药购买 == "true" then
			num = tonumber(cfg.task.红药购买数量)
			num = num/100
		end
		print("当前购买次数: "..num)
		for i = 1 , num , 1 do
			KF.RandrangTap(733 , 325 , 764 , 358 , "100")
		end
	elseif ctx.now_buy == "移动" then
		if sm.params.lv >= 25 and cfg.task.传送券 == "true" then
			num = tonumber(cfg.task.传送购买数量)
			num = num/10
		end
		for i = 1 , num , 1 do
			KF.RandrangTap(731 , 243 , 773 , 270 , "10")
		end
	elseif ctx.now_buy == "回城" then
		if sm.params.lv >= 25 and cfg.task.回城券 == "true" then
			num = tonumber(cfg.task.回城购买数量)
			num = num/10
		end
		for i = 1 , num , 1 do
			KF.RandrangTap(731 , 243 , 773 , 270 , "10")
		end
		
	end
	KF.RandrangTap(676 , 574 , 767 , 601 , "输入完成")
	if ctx.now_buy == "药水" then
		ctx.now_buy = "移动"
	elseif ctx.now_buy == "移动" then
		ctx.now_buy = "回城"
	elseif ctx.now_buy == "回城" then
		ctx.now_buy = "完成"
	end
end

function M.clean_buy()
	
	if KF.findImageSafe(405 , 194 , 727 , 513 , "初级_批量.png") > - 1 then
		print("开始清除初级55555")
		print(KF.c_x , KF.c_y)
		local x1 , y1 , x2 , y2 = KF.get_offset(572 , 210 , 610 , 252 , 423 , 219)
		local num = getColorNum(x1 , y1 , x2 , y2 , "5f563d-151515" , 0.9)
		print("当前数字: "..num)
		if num > 50 then
			print("需要清空低级药水")
			KF.TapE()
			sleep(1000)
			KF.RandrangTap(506 , 475 , 546 , 519 , "归零")
			KF.RandrangTap(676 , 574 , 767 , 601 , "输入完成")
			print("清除成功")
			KF.ScreenCapture()
			sleep(100)
		end
	end
	
end

function M.ocr_已习得(x1 , y1 , x2 , y2)
	useDict(0)
	local str = ocr(x1 , y1 , x2 , y2 , "833737-202020|612c2b-202020" , 0.85 )
	if str~= nil and str == "已习得" then
		return true
	end
	return false
end

function M.ocr_zhanli_skin(x1 , y1 , x2 , y2)
	return KF.Aocr_num_retry(x1 , y1 , x2 , y2)
end

function M.ocr_强化标识(x1 , y1 , x2 , y2)
	useDict(1)
	local str = ocr(x1 , y1 , x2 , y2 , "b5bbb6-202020|6c726d-202020|949994-202020" , 0.8)
	if str~= nil and str == "强化加号" then
		return true
	end
	return false
	
end

function M.ocr_强化等级(x1 , y1 , x2 , y2)
	useDict(1)
	local str = ocr(x1 , y1 , x2 , y2 , "b5bbb6-202020|6c726d-202020|949994-202020" , 0.8)
	if str~= nil then
		
	end
	
	if str~= nil then
		print("当前强化等级: "..str)
		return str
	end
	return nil
	
end

function M.buy_skil(ctx)
	local count , find_已习得 , str = 0 , false , ""
	local x = - 1 y = - 1
	local arr = findPicAllPoint(147 , 67 , 177 , 688 , "银币_购买技能.png" , 0.85)
	if arr ~= nil and #arr > 0 then
		for n = 1 , #arr do
			print("pos:" , arr[n].x , arr[n].y)
			
			local x1 , y1 , x2 , y2 = arr[n].x + 96 , arr[n].y - 7 , arr[n].x + 171 , arr[n].y + 20
			local a , b , c , d = arr[n].x + 54 , arr[n].y - 44 , arr[n].x + 150 , arr[n].y - 11
			
			str = KF.Aocr_str_cht()
			--判断数组中是否存在该字符, 如果存在就跳过,如果不存在继续下面的识别
			
			local ret = M.ocr_已习得(x1 , y1 , x2 , y2)
			if ret == false then
				
				KF.Tap(arr[n].x , arr[n].y)
				--把str 加入数组
				
				sleep(1000)
			else
				print("找到已习得,跳出")
				find_已习得 = true
				break
				
			end
			
		end
		
	end
	
	if find_已习得 then
		if ctx.tap_public then
			print("已经点击了公共技能, 点击购买,退出")
			KF.RandrangTap(668 , 635 , 770 , 659 , "购买")
			ctx.now_way = "完成"
			util.bacK()
			
		else
			KF.RandrangTap(19 , 101 , 48 , 128 , "点击公工技能")
			ctx.tap_public = true
		end
	else
		print("没有找到技能,拖动")
		print("拖动")
		KF.gn_精准滑动(201 , 382 , 193 , 145)
	end
	
end

function M.buy_skil1(ctx)
	
	local count , find_已习得 = 0 , false
	local arr = findPicAllPoint(147 , 67 , 177 , 688 , "银币_购买技能.png" , 0.85)
	if arr ~= nil and #arr > 0 then
		for n = 1 , #arr do
			local px , py = arr[n].x , arr[n].y
			print("pos:" , px , py)
			
			-- “已习得”检测区域
			
			local x1 , y1 , x2 , y2 = px + 89 , py - 8 , px + 185 , py + 27
			-- 名称/标识识别区域（你原来预留的 a,b,c,d）
			local a , b , c , d = px + 54 , py - 44 , px + 150 , py - 11
			
			-- 取本条目的字符串标识:优先传区域（若你的 Aocr 支持）,否则调用原函数
			local str = KF.Aocr_str_cht(a , b , c , d)
			str = tostring(str or ""):gsub("^%s+" , ""):gsub("%s+$" , "") -- 去首尾空白
			print("技能书名字: "..str)
			-- 如果该字符串已处理过,则跳过这个条目
			if str ~= "" and ctx.seen_skills[str] then
				print("已处理过:" , str , "→ 跳过")
			else
				-- 没处理过,再检查是否“已习得”
				local a1 , b1 = KF.Aocr_fid_str(x1 , y1 , x2 , y2 , "习得")
				--local ret = M.ocr_已习得(x1 , y1 , x2 , y2)
				if a1 == - 1 then
					-- 未“已习得”,点击购买
					KF.Tap(px , py)
					count = count + 1
					-- 购买后把当前字符串加入集合,避免下次重复
					if str ~= "" then ctx.seen_skills[str] = true end
					sleep(1000)
				else
					print("找到已习得,跳出")
					find_已习得 = true
					break
				end
			end
		end
		
	end
	
	if ctx.tap_public then
		print("已经点击了公共技能, 点击购买,退出")
		KF.RandrangTap(668 , 635 , 770 , 659 , "购买")
		ctx.now_way = "完成"
		util.bacK()
		return
	end
	
	ctx.swipe_count = ctx.swipe_count + 1
	if ctx.swipe_count >= 3 then
		KF.RandrangTap(19 , 101 , 48 , 128 , "点击公工技能")
		ctx.tap_public = true
	else
		KF.gn_精准滑动(304 , 643 , 338 , 98)
		sleep(1000)
	end
	
end

function M.other_page()
	
	useDict(1)
	local str = ocr(58 , 3 , 220 , 43 , "998a6d-202020|756a53-202020" , 0.9)
	if str~= nil then
		return str
	end
	
	return ""
end

function M.slect_ups ()
	if KF.MulfindcolorE(colors.states.gear_up.多重强化选中 ) then
		return true
	else
		KF.RandrangTap(169 , 64 , 237 , 77 , "选中多重强化")
	end
	return false
end
function M.ocr_select_zhuangbei()
	KF.ScreenCapture()
	sleep(100)
	TURING.来源_获取屏幕像素(935 , 142 , 1271 , 539) -- 需要修改的地方！
	TURING.滤镜_彩色_二值化("0-36")
	TURING.切割_连通区域切割(true , "50-70" , "50-70") -- [VIP]
	-- [VIP]
	local 识别到的框 = TURING.切割_获取切割字符数据()
	--print("识别到的框-----" , 识别到的框)
	if 识别到的框 and #识别到的框 > 0 then
		print("找到框了?")
		return 识别到的框
	end
	return nil
end

-- 判断点(x,y) 是否在以(rx,ry)为左上角、宽rw高rh 的矩形内（含边界）
function M.inRect(x , y , x1 , y1 , x2 , y2)
	pad = pad or 5
	if x1 > x2 then x1 , x2 = x2 , x1 end
	if y1 > y2 then y1 , y2 = y2 , y1 end
	return x >= x1 - pad and x <= x2 + pad
	and y >= y1 - pad and y <= y2 + pad
end

-- 用法
-- if inRect(mx, my, 100, 200, 300, 150) then ... end
-- 按行优先排序:先比 y,行内比 x；允许 y 有 row_eps 的抖动
function M.sort_grid(points , row_eps)
	row_eps = row_eps or 12 -- 行容差,按你UI行距调（像素）,比如 10~20
	table.sort(points , function(a , b)
		if math.abs(a.y - b.y) > row_eps then
			return a.y < b.y -- 不同“行”按 y 排
		else
			return a.x < b.x -- 同一“行”按 x 排
		end
	end)
end

function M.check_rose()
	
	local index1 = - 1
	local x = - 1
	local y = - 1
	index1 , x , y = findColor(1210 , 101 , 1267 , 623 , "f0c470-202020" , 0 , 0.9)
	if x > - 1 and y > - 1 then
		print("当前选中坐标Y: "..y)
		if y < 200 then
			return "战士"
		elseif y > 200 and y < 300 then
			return "奶妈"
		elseif y > 300 and y < 400 then
			return "法师"
		elseif y > 400 and y < 500 then
			return "近战"
		elseif y > 500 then
			return "弓手"
		end
	end
	
	return nil
end

function M.click_role(sm)
	if sm.params.role == "战士" then
		KF.RandrangTap(1019 , 111 , 1038 , 130 , "战士")
	elseif sm.params.role == "奶妈" then
		KF.RandrangTap(1073 , 116 , 1093 , 133 , "奶妈")
		
	elseif sm.params.role == "法师" then
		KF.RandrangTap(1130 , 114 , 1141 , 130 , "法师")
	elseif sm.params.role == "近战" then
		KF.RandrangTap(1182 , 116 , 1196 , 131 , "近战")
	elseif sm.params.role == "弓手" then
		KF.RandrangTap(1231 , 113 , 1250 , 130 , "弓手")
	end
	sleep(1000)
end

function M.set_auto_pot(sm)
	local pic = "蘑菇汤_快捷.png|鲑鱼_快捷.png|烤全猪_快捷.png|牛排_快捷.png|酒_快捷.png|中红_快速.png"
	
	local 背包格子 = KF.bag_iter(4 , 5 , 54 , 53 , 25 , 25 , 867 , 272)
	for _ , 格子 in ipairs(背包格子) do
		print(string.format(
		"格子(%d, %d):x1=%d, y1=%d, x2=%d, y2=%d" ,
		格子.行 , 格子.列 , 格子.x1 , 格子.y1 , 格子.x2 , 格子.y2
		))
		if KF.findImageSafe(格子.x1 , 格子.y1 , 格子.x2 , 格子.y2 , pic , 0.9 ) > - 1 then
			KF.TapE()
			sleep(1000)
			KF.ScreenCapture()
			sleep(100)
			if KF.MulfindcolorE(colors.states.set_auto.auto , true) then
				print("找到自动")
				sleep(1000)
			end
		end
		KF.ScreenCapture()
		sleep(200)
	end
	
	return true
end

function M.set_not_auto()
	
	local 背包格子 = KF.bag_iter(4 , 5 , 54 , 53 , 25 , 25 , 867 , 272)
	for _ , 格子 in ipairs(背包格子) do
		print(string.format(
		"格子(%d, %d):x1=%d, y1=%d, x2=%d, y2=%d" ,
		格子.行 , 格子.列 , 格子.x1 , 格子.y1 , 格子.x2 , 格子.y2
		))
		KF.Tap(格子.x1 , 格子.y1)
		sleep(1000)
		KF.ScreenCapture()
		sleep(100)
		if KF.MulfindcolorE(colors.states.set_not_auto.auto) then
			if KF.MulfindcolorE(colors.states.set_not_auto.法力再生 ) then
				KF.RandrangTap(729 , 516 , 781 , 525 , "关闭自动")
				return true
			end
			
			print("关闭自动")
		end
		
		sleep(1000)
	end
	
	return true
end

function M.ocr_cq(ctx)
	
	--[===[useDict(2)
	local str = ocr(461 , 225 , 508 , 258 , "24211d-202020" , 0.9 )
	return str]===]
	if KF.findImageSafe(172 , 178 , 1248 , 228 , "cq_图标.png" , 0.9) > - 1 then
		local a , b , c , d = KF.get_offset(185 , 227 , 229 , 257 , 313 , 207)
		local num = KF.Aocr_num_retry(a , b , c , d )
		print("当前任务: "..num)
		if num and num > - 1 then
			ctx.num = num
			return true
		end
	end
	return false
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
	
	--识别当前任务
	--传送-点击小地图
	--寻路--点击npc
	--识别
	
end

function M.map_click(ctx)
	local map = util.mapdate(mapArr , ctx.num)
	print(map)
	if map ~= nil then
		
		if ctx.act == "传送" then
			if map.npc == "" then
				print("不需要传送,直接点击")
				ctx.act = "点击寻路"
				
			else
				
				if KF.MulfindcolorE(colors.states.开通交易.立即前往 ) then
					KF.RandrangTap(995 , 669 , 1081 , 684 , "立即前往")
					
					sleep(1000)
					
					ctx.find_立即传送 = 0
					ctx.act = "点击寻路"
				else
					ctx.find_立即传送 = ctx.find_立即传送 + 1
					if ctx.find_立即传送 >= 3 then
						print("查找立即传送超时")
						ctx.act = "查找传送"
						ctx.find_立即传送 = 0
					end
				end
			end
			
		elseif ctx.act == "点击寻路" or ctx.act == "查找npc" then
			KF.Tap(map.x , map.y)
			sleep(1000)
			KF.Tap(map.x - 2 , map.y - 42)
			ctx.map_click_count = ctx.map_click_count + 1
			if ctx.map_click_count >= 2 then
				print("已经在目标区域内,返回")
				util.close()
			end
			
			if ctx.num == 4 then
				sleep(5000)
			end
			ctx.act = "寻路中"
		elseif ctx.act == "查找传送" then
			if map.npc == "" then
				print("不需要传送,直接点击")
				ctx.act = "点击寻路"
				
			else
				
				local x , y = KF.Aocr_fid_str_retry(1018 , 58 , 1127 , 666 , map.npc )
				if x > - 1 then
					KF.Tap(x , y)
					ctx.find_TPnpc_count = 0
					ctx.act = "传送"
				else
					print("没有找到传送npc,拖动")
					KF.gn_精准滑动(1170 , 547 , 1196 , 302)
					ctx.find_TPnpc_count = ctx.find_TPnpc_count + 1
					if ctx.find_TPnpc_count >= 3 then
						print("查找传送npc超时")
						ctx.act = "识别任务"
						util.bacK()
						ctx.find_TPnpc_count = 0
					end
				end
			end
			
		elseif ctx.act == "寻路中" then
			local number = getColorNum(map.x1 , map.y1 , map.x2 , map.y2 , "ffffff-101010|acfffb-101010" , 0.8)
			print("number: "..number)
			if number > 80 then
				print("到达目的地")
				ctx.find_way_count = 0
				ctx.act = "查找npc"
				util.close()
			end
			print("寻路中: "..ctx.find_way_count )
			ctx.find_way_count = ctx.find_way_count + 1
			if ctx.find_way_count >= 30 then
				ctx.act = "点击寻路"
			end
		else
			util.bacK()
			print("返回")
		end
	else
		
		print("没有找到该地图")
	end
	
end

function M.swich_item(ctx)
	
	KF.RandrangTap(234,119,259,142 , "消耗品")
	if ctx.now_save == false then
		
		if KF.MulfindcolorE(colors.states.set_auto.立即保管) then
			ctx.now_save = true
		else
			KF.RandrangTap(1179 , 679 , 1208 , 690 , "立即保管")
		end
		
	end
	KF.ScreenCapture()
	return true
end

function M.find_miss(a , b , c , d)
	local x1 , y1 , x2 , y2 = util.ret_center (a , b , c , d)
	local number = getColorNum(x1 , y1 , x2 , y2 , "272622-151515" , 0.9)
	print(number)
	if number > 400 then
		print("空格")
		return true
	end
	return false
end
--992,336
local mapArr1 = {
	{ ID = 1 , x = 673 , y = 651 , npc = "渡鸦大厅" , cx = 992 , cy = 336 } ,
	{ ID = 2 , x = 527 , y = 579 , npc = "守护者之家" , cx = 992 , cy = 431} ,
	{ ID = 3 , x = 679 , y = 356 , npc = "埃吉尔瀑布" , cx = 992 , cy = 313} ,
	{ ID = 4 , x = 727 , y = 359 , npc = "埃吉尔瀑布" , cx = 992 , cy = 313} ,
	{ ID = 5 , x = 673 , y = 651 , npc = "渡鸦大厅" , cx = 992 , cy = 336} ,
	{ ID = 6 , x = 430 , y = 252 , npc = "阿萨" , cx = 998 , cy = 475} ,
	{ ID = 7 , x = 653 , y = 588 , npc = "伊登" , cx = 996 , cy = 334} , --998,336--996,334
	{ ID = 8 , x = 682 , y = 597 , npc = "比弗" , cx = 995 , cy = 267} ,
	{ ID = 9 , x = 682 , y = 597 , npc = "比弗" , cx = 995 , cy = 267} ,
	--x = 727 , y = 359   682,597
}
--737,368
for _ , v in ipairs(mapArr1) do
	v.x1 = v.x - 32
	v.y1 = v.y - 26
	v.x2 = v.x + 22
	v.y2 = v.y + 28
end

function M.map_click_觉醒(ctx)
	local map = util.mapdate(mapArr1 , ctx.num)
	print(map)
	if map ~= nil then
		
		if ctx.act == "传送" then
			print("开始查找?")
			if map.npc == "" then
				print("不需要传送,直接点击")
				ctx.act = "点击寻路"
				
			else
				
				if KF.MulfindcolorE(colors.states.觉醒技能.立即前往 ) then
					KF.RandrangTap(995 , 669 , 1081 , 684 , "立即前往")
					
					sleep(3000)
					
					ctx.find_立即传送 = 0
					ctx.act = "点击寻路"
				else
					ctx.find_立即传送 = ctx.find_立即传送 + 1
					if ctx.find_立即传送 >= 3 then
						print("查找立即传送超时")
						ctx.act = "查找传送"
						ctx.find_立即传送 = 0
					end
				end
			end
			
		elseif ctx.act == "点击寻路" or ctx.act == "查找npc" then
			KF.Tap(map.x , map.y)
			sleep(1000)
			KF.Tap(map.x - 2 , map.y - 42)
			ctx.map_click_count = ctx.map_click_count + 1
			if ctx.map_click_count >= 2 then
				print("已经在目标区域内,返回")
				util.close()
			end
			
			if ctx.num == 4 then
				sleep(5000)
			end
			
			sleep(3000)
			if ctx.num == 8 or ctx.num == 9 then
				ctx.act = "查找npc"
				return
			end
			ctx.act = "寻路中"
		elseif ctx.act == "查找传送" then
			if map.npc == "" then
				print("不需要传送,直接点击")
				ctx.act = "点击寻路"
				
			else
				print("开始传送/")
				print(map.cx , map.cy )
				KF.Tap(map.cx , map.cy)
				ctx.act = "传送"
			end
			
		elseif ctx.act == "寻路中" then
			
			local number = getColorNum(map.x1 , map.y1 , map.x2 , map.y2 , "ffffff-101010|acfffb-101010" , 0.8)
			print("范围: " , map.x1 , map.y1 , map.x2 , map.y2)
			print("number: "..number)
			if number > 80 then
				print("到达目的地")
				ctx.find_way_count = 0
				ctx.act = "查找npc"
				util.close()
			end
			print("寻路中: "..ctx.find_way_count )
			ctx.find_way_count = ctx.find_way_count + 1
			if ctx.find_way_count >= 70 then
				ctx.act = "点击寻路"
			end
		else
			util.bacK()
			print("返回")
		end
	else
		
		print("没有找到该地图")
		util.bacK()
	end
	
end

function M.check_交易所开通(x1 , y1 , x2 , y2)
	TURING.来源_获取屏幕像素(x1 , y1 , x2 , y2) -- 需要修改的地方！
	TURING.滤镜_彩色_二值化("0-165")
	TURING.切割_随机方位切割(0)
end
function M.check_觉醒任务()
	local x , y = KF.Aocr_fid_str_retry(1036 , 223 , 1122 , 267 , "完成" )
	if x > - 1 then
		return true
	end
	return false
end

function M.check_pot()
	if KF.findImageSafe(783 , 584 , 991 , 715 , "快捷_中红.png|中药空.png" , 0.9) > - 1 then
		return true
	end
	return false
end

local mapArr蓝鸟 = {
	{ID = 1 , mapid = 1 , x = 534 , y = 358 } , --第一个点
	{ID = 2 , mapid = 1 , x = 664 , y = 556 } ,
	{ID = 3 , mapid = 2 , x = 712 , y = 350 } ,
	{ID = 4 , mapid = 3 , x = 523 , y = 331 } ,
	{ID = 5 , mapid = 3 , x = 825 , y = 204 } ,
	{ID = 6 , mapid = 3 , x = 735 , y = 423 } ,
	{ID = 7 , mapid = 3 , x = 552 , y = 582 } ,
	{ID = 8 , mapid = 4 , x = 694 , y = 536 } ,
	{ID = 9 , mapid = 0 , x = 585 , y = 600 } , --585,600
	{ID = 10 , mapid = 4 , x = 695 , y = 634 } ,
	{ID = 11 , mapid = 4 , x = 641 , y = 352 } ,
	{ID = 12 , mapid = 0 , x = 445 , y = 327 } ,
	{ID = 13 , mapid = 5 , x = 457 , y = 390 } ,
	{ID = 14 , mapid = 5 , x = 638 , y = 476 } ,
	{ID = 15 , mapid = 5 , x = 582 , y = 287 } ,
	{ID = 16 , mapid = 6 , x = 397 , y = 314 } ,
	{ID = 17 , mapid = 6 , x = 476 , y = 466 } ,
	{ID = 18 , mapid = 6 , x = 534 , y = 566 } ,
	{ID = 19 , mapid = 6 , x = 611 , y = 446 } ,
	{ID = 20 , mapid = 6 , x = 715 , y = 348 } ,
	{ID = 21 , mapid = 7 , x = 460 , y = 416 } , --457,417460,416
	{ID = 22 , mapid = 7 , x = 501 , y = 344 } ,
	{ID = 23 , mapid = 7 , x = 830 , y = 314 } ,
	{ID = 24 , mapid = 7 , x = 850 , y = 489 } ,
	{ID = 25 , mapid = 7 , x = 502 , y = 345 } ,
	
}
local 蓝鸟maxmap = {
	{ID = 1 , x1 = 242 , y1 = 474 , x2 = 298 , y2 = 503 } ,
	{ID = 2 , x1 = 370 , y1 = 518 , x2 = 415 , y2 = 542 } ,
	{ID = 3 , x1 = 503 , y1 = 528 , x2 = 572 , y2 = 553 } ,
	{ID = 4 , x1 = 583 , y1 = 313 , x2 = 649 , y2 = 351} ,
	{ID = 5 , x1 = 583 , y1 = 313 , x2 = 649 , y2 = 351} ,
	{ID = 6 , x1 = 791 , y1 = 282 , x2 = 855 , y2 = 305} ,
	{ID = 7 , x1 = 919 , y1 = 137 , x2 = 1000 , y2 = 165} ,
	
}

local 蓝鸟tp = {
	{ID = 1 , x1 = 985 , y1 = 208 , x2 = 1059 , y2 = 237} ,
	{ID = 2 , x1 = 982 , y1 = 213 , x2 = 1048 , y2 = 236} ,
	{ID = 3 , x1 = 985 , y1 = 212 , x2 = 1043 , y2 = 235} ,
	{ID = 4 , x1 = 979 , y1 = 212 , x2 = 1038 , y2 = 234} ,
	{ID = 5 , x1 = 987 , y1 = 272 , x2 = 1093 , y2 = 291} ,
	{ID = 6 , x1 = 977 , y1 = 211 , x2 = 1082 , y2 = 237} ,
	{ID = 7 , x1 = 978 , y1 = 409 , x2 = 1044 , y2 = 434} ,
	
}

function M.map_set (ctx)
	local map_page = util.map_page()
	local mapid_arr = M.mapdate(mapArr蓝鸟 , ctx.idx )
	print("当前点: "..ctx.idx)
	if mapid_arr.mapid == 0 then
		ctx.idx = ctx.idx + 1
		ctx.act = "点击大地图"
		util.bacK()
		return
	end
	
	local max_map = M.mapdate(蓝鸟maxmap , mapid_arr.mapid)
	local tp = M.mapdate(蓝鸟tp , mapid_arr.mapid)
	if map_page == "一级地图" then
		if ctx.act == "点击大地图" then
			KF.RandrangTap(max_map.x1 , max_map.y1 , max_map.x2 , max_map.y2 , "点击大地图")
			
			if ctx.idx == 13 or ctx.idx == 14 or ctx.idx == 15 then
				KF.RandrangTap(345 , 63 , 415 , 73 , "传送点")
				sleep(1000)
			end
			
			ctx.act = "点击传送"
		else
			util.bacK()
		end
		
	elseif map_page == "二级地图" then
		if ctx.act == "点击传送" then
			
			local x1 , y1 , x2 , y2 = mapid_arr.x - 32 , mapid_arr.y - 26 , mapid_arr.x + 22 , mapid_arr.y + 28
			if KF.findImageSafe(x1 , y1 , x2 , y2 , "地图_夜鸦.png") > - 1 then
				print("在该点找到夜鸦了")
				ctx.idx = ctx.idx + 1
				ctx.act = "点击大地图"
				--KF.RandrangTap(201 , 13 , 272 , 27 , "返回一级地图")
				util.bacK()
				return
			else
				
				KF.RandrangTap(tp.x1 , tp.y1 , tp.x2 , tp.y2 , "传送点")
				sleep(1000)
				KF.RandrangTap(1003 , 667 , 1116 , 684 , "立即前往")
				ctx.act = "点击寻路"
			end
			
		elseif ctx.act == "点击寻路" then
			--判断地图该点是否存在夜鸦
			--[===[v.x1 = v.x - 32
			v.y1 = v.y - 26
			v.x2 = v.x + 22
			v.y2 = v.y + 28]===]
			local x1 , y1 , x2 , y2 = mapid_arr.x - 32 , mapid_arr.y - 26 , mapid_arr.x + 22 , mapid_arr.y + 28
			if KF.findImageSafe(x1 , y1 , x2 , y2 , "地图_夜鸦.png") > - 1 then
				print("在该点找到夜鸦了")
				ctx.idx = ctx.idx + 1
				ctx.act = "点击大地图"
				KF.RandrangTap(201 , 13 , 272 , 27 , "返回一级地图")
				return
			else
				print("没有找到夜鸦,点击寻路")
				KF.Tap(mapid_arr.x , mapid_arr.y )
				sleep(1000)
				KF.Tap(mapid_arr.x , mapid_arr.y - 45)
				ctx.act = "寻路"
			end
			
		elseif ctx.act == "寻路" then
			if util.map_find_way(mapid_arr.x , mapid_arr.y) then
				print("已经到了目的地")
				util.bacK()
				ctx.find_way_count = 0
				ctx.act = "开始查找"
			else
				
			end
			print("开始寻路: "..ctx.find_way_count)
			ctx.find_way_count = ctx.find_way_count + 1
			if ctx.find_way_count >= 70 then
				ctx.find_way_count = 0
				print("寻路超时")
				ctx.act = "点击大地图"
			end
		else
			KF.RandrangTap(201 , 13 , 272 , 27 , "返回一级地图")
		end
		
	end
	
end

function M.ocr_pet_cor (类别)
	local ret = KF.找色_界面识别(colors.宠物颜色)
	print(ret)
	if ret~= "未知" then
		
		if 类别 == "人物" then
			cfg.全_坐骑.人物 = ret
		elseif 类别 == "坐骑" then
			cfg.全_坐骑.坐骑 = ret
		elseif 类别 == "飞行" then
			cfg.全_坐骑.飞行 = ret
		elseif 类别 == "宠物" then
			cfg.全_坐骑.宠物 = ret
		end
		cfg.data.坐骑 = cfg.全_坐骑.坐骑.."/"..cfg.全_坐骑.飞行.."/"..cfg.全_坐骑.宠物.."/"..cfg.全_坐骑.人物
		
		print("当前识别坐骑: ".. cfg.data.坐骑 )
	end
	
end

function M.ocr_战力 ()
	local num = KF.Aocr_num_retry(83 , 678 , 181 , 708)
	if num > - 1 then
		cfg.data.战力 = num
	end
	
end
local function find_pic(name)
	local pic = name.."_商城.png"
	if KF.findImageSafe(234 , 180 , 1267 , 590 , pic , 0.9) > - 1 then
		KF.TapE()
		return true
	end
	
	return false
end

function M.swich_buy(ctx)
	
	if ctx.now_buy == "皮肤卡" then
		
		ctx.now_buy = "皮肤卡11抽"
	elseif ctx.now_buy == "皮肤卡11抽" then
		
		ctx.now_buy = "宠物卡"
		
	elseif ctx.now_buy == "宠物卡" then
		
		ctx.now_buy = "宠物卡11抽"
		
	elseif ctx.now_buy == "宠物卡11抽" then
		
		ctx.now_buy = "武器石"
	elseif ctx.now_buy == "武器石" then
		ctx.now_buy = "武器强化箱"
	elseif ctx.now_buy == "武器强化箱" then
		ctx.now_buy = "防具石"
	elseif ctx.now_buy == "防具石" then
		
		ctx.now_buy = "防具强化箱"
		
	elseif ctx.now_buy == "防具强化箱" then
		
		ctx.now_buy = "饰品石"
		
	elseif ctx.now_buy == "饰品石" then
		
		ctx.now_buy = "饰品强化箱"
		
	elseif ctx.now_buy == "饰品强化箱" then
		ctx.now_buy = "生活石"
	elseif ctx.now_buy == "生活石" then
		
		ctx.now_buy = "生活强化箱"
	elseif ctx.now_buy == "生活强化箱" then
		
		ctx.now_buy = "蓝药"
	elseif ctx.now_buy == "蓝药" then
		
		ctx.now_buy = "完成"
		
	end
	
end

function M.is_slect_侧栏(ctx)
	if ctx.now_buy == "皮肤卡" or ctx.now_buy == "皮肤卡11抽" or ctx.now_buy == "宠物卡" or ctx.now_buy == "宠物卡11抽" then
		if KF.MulfindcolorEX(colors.states.paid_store_buy.召唤券选中) then
			return true
		else
			KF.RandrangTap(16 , 133 , 76 , 156 , "选中召唤券")
		end
		
	else
		if KF.MulfindcolorEX(colors.states.paid_store_buy.消耗选中) then
			return true
		else
			KF.RandrangTap(19 , 209 , 60 , 231 , "选中召唤券")
		end
	end
	return false
end

function M.buy_ (ctx)
	
	if M.is_slect_侧栏(ctx) then
		
		if ctx.now_buy == "皮肤卡" then
			
			if cfg.task.皮肤卡 == "true" then
				print("需要购买皮肤卡")
				if find_pic(ctx.now_buy) then
					
				end
				
			end
			
		elseif ctx.now_buy == "皮肤卡11抽" then
			if cfg.task.皮肤卡11抽 == "true" then
				find_pic(ctx.now_buy)
			end
			
		elseif ctx.now_buy == "宠物卡" then
			if cfg.task.宠物卡 == "true" then
				find_pic(ctx.now_buy)
			end
			
		elseif ctx.now_buy == "宠物卡11抽" then
			if cfg.task.宠物卡11抽 == "true" then
				find_pic(ctx.now_buy)
			end
			
		elseif ctx.now_buy == "武器石" then
			if cfg.task.武器石 == "true" then
				find_pic(ctx.now_buy)
			end
			
		elseif ctx.now_buy == "武器强化箱" then
			if cfg.task.武器强化箱 == "true" then
				find_pic(ctx.now_buy)
			end
			
		elseif ctx.now_buy == "防具石" then
			if cfg.task.防具石 == "true" then
				find_pic(ctx.now_buy)
			end
			
		elseif ctx.now_buy == "防具强化箱" then
			if cfg.task.防具强化箱 == "true" then
				find_pic(ctx.now_buy)
			end
			
		elseif ctx.now_buy == "饰品石" then
			if cfg.task.饰品石 == "true" then
				find_pic(ctx.now_buy)
			end
			
		elseif ctx.now_buy == "饰品强化箱" then
			if cfg.task.饰品强化箱 == "true" then
				find_pic(ctx.now_buy)
				print("找到饰品强化箱")
			end
			
		elseif ctx.now_buy == "生活石" then
			if cfg.task.生活石 == "true" then
				find_pic(ctx.now_buy)
			end
			
		elseif ctx.now_buy == "生活强化箱" then
			if cfg.task.生活强化箱 == "true" then
				find_pic(ctx.now_buy)
			end
			
		elseif ctx.now_buy == "蓝药" then
			
			if cfg.task.蓝药 == "true" then
				print("需要购买蓝药,滑动")
				
				KF.gn_精准滑动(1219 , 377 , 256 , 375)
				sleep(1000)
				KF.ScreenCapture()
				sleep(100)
				
				find_pic(ctx.now_buy)
			end
			ctx.now_buy = "完成"
		else
			print("完成了")
		end
		sleep(1000)
		KF.ScreenCapture()
		sleep(100)
		M.buy_sure(ctx)
	else
		print("没有找到选中?")
	end
	
end

function M.buy_sure(ctx)
	--商城购买确定
	if KF.MulfindcolorE(colors.states.paid_store_buy.购买商品界面 ) then
		if ctx.now_buy == "皮肤卡" or ctx.now_buy == "皮肤卡11抽" or ctx.now_buy == "宠物卡" or ctx.now_buy == "宠物卡11抽" then
			--点击确定购买
			KF.RandrangTap(681 , 544 , 760 , 570 , "购买")
		else
			
			local num = tonumber(cfg.task[ctx.now_buy_num])
			print("当前购买: "..ctx.now_buy.."数量: "..num)
			
			for i = 1 , num - 1 , 1 do
				KF.RandrangTap(829 , 494 , 845 , 512 , "加号")
				
				sleep(300)
			end
			KF.RandrangTap(681 , 544 , 760 , 570 , "购买")
			
		end
	elseif KF.MulfindcolorE(colors.states.paid_store_buy.购买商品界面_暗 ) then
		util.bacK()
	end
	M.swich_buy(ctx)
	print("下一步购买: "..ctx.now_buy)
end

return M
