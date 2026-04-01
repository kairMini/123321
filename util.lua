local M = {}
local KF = require("util.KF")
local colors = require("util.colors")
local cfg = require("util.config")

local btn = {
	--["按钮_登录"] = {x = 100 , y = 100}
	["bag"] = { 1146 , 29 , 1169 , 49 } ,
	["bag1"] = { 298,239,323,258 } ,
	["menu"] = { 1212 , 17 , 1233 , 41 } ,
	["illub_btn"] = { 1129 , 125 , 1145 , 155 } , --图鉴
	["skin"] = { 321 , 339 , 347 , 366 } , --时装
	["pet"] = { 386 , 333 , 404 , 365} , --宠物
	["mount"] = { 454 , 331 , 468 , 360} , --宠物
	
	["email"] = { 1212 , 324 , 1235 , 346} , --邮件
	["minset"] = { 295 , 655 , 308 , 670} , --快捷设置
	["铁匠铺"] = { 872 , 251 , 895 , 279} , --快捷设置
	["传奇"] = { 562 , 332 , 586 , 364} , --快捷设置
	["挑战"] = { 627 , 231 , 653 , 257} , --快捷设置
	["副本"] = { 628 , 327 , 655 , 350} , --快捷设置
	["迷宫"] = { 703 , 326 , 724 , 352} , --快捷设置
	["远征"] = { 626 , 410 , 651 , 437} , --快捷设置
	["瓦尔基里"] = { 556 , 403 , 581 , 432} , --快捷设置
	["神器"] = { 946 , 244 , 983 , 264} , --快捷设置
	["诺恩宝物"] = { 814 , 328 , 840 , 357} , --快捷设置
	["指令"] = { 552 , 489 , 580 , 519} , --快捷设置
	["制作"] = { 814,238,832,258} , --快捷设置
	
	
	
}

local list = {
	["主线"] = {547 , 229 , 611 , 307 } ,
	["主线任务列"] = { 163 , 48 , 207 , 718 } ,
	["签到左列"] = { 370 , 179 , 402 , 597 } ,
	["签到右列1"] = { 410 , 336 , 1076 , 568 } ,
	["签到右列"] = { 413 , 342 , 1070 , 561 } ,
	
	["邮件_界面"] = { 68 , 66 , 989 , 94 } ,
	["成就"] = { 939 , 303 , 1010 , 385 } ,
	["技能"] = { 369 , 231 , 431 , 290 } ,
	["技能右"] = { 1201 , 89 , 1277 , 682 } ,
	["技能左"] = { 901 , 116 , 963 , 704 } ,
	["技能上"] = { 930 , 40 , 1217 , 83 } ,
	["图鉴"] = { 860 , 312 , 922 , 376 } ,
	["图鉴中"] = { 551 , 169 , 891 , 695 } ,
	["图鉴左"] = { 133 , 109 , 204 , 695 } ,
	["图鉴上"] = { 215 , 34 , 659 , 80} ,
	["通行左列"] = { 376,170,396,597} ,
	["每日课题"] = { 686 , 222 , 750 , 293} ,
	["每日课题"] = { 686 , 222 , 750 , 293} ,
	["神器"] = { 932 , 218 , 1011 , 297} ,
	["工会"] = { 1189 , 219 , 1263 , 296} ,
	["工会行动"] = { 982 , 394 , 1064 , 489} ,
	["行动报告"] = { 129 , 74 , 207 , 224} ,
	["瓦尔基里"] = { 535 , 392 , 605 , 475} ,
	["瓦尔基里1"] = { 31 , 105 , 1211 , 652} ,
	["诺恩宝物"] = {793 , 310 , 861 , 384} ,
	
}

function M.click_btn(btn_name)
	local pos = btn[btn_name]
	if pos then
		KF.RandrangTap(pos[1] , pos[2] , pos[3] , pos[4] , btn_name)
	else
		print("没有找到按钮: " .. btn_name)
	end
end
function M.is_read(name , click)
	local pos = list[name]
	click = click or false
	if pos then
		local ret = - 1
		local x = - 1
		local y = - 1
		ret , x , y = findColor(pos[1] , pos[2] , pos[3] , pos[4] , "b90605-202020|d61206-202020|a30101-202020|a3030b-202020" , 0 , 0.9)
		
		if x > - 1 then
			if click then
				print("点击了: " .. name , x , y)
				KF.Tap(x - 5 , y + 10)
				
			end
			
			return true
		end
		
	else
		print("没有找到该范围: " .. name)
	end
	return false
end

function M.is_read_瓦尔()
	
	if KF.MulfindcolorE(colors.states.瓦尔基里.红点 ) then
		KF.Tap(KF.c_x - 29 , KF.c_y + 40)
		return true
		
	end
	return false
end

function M.is_read_签到()
	
	if KF.MulfindcolorE(colors.states.瓦尔基里.签到红点1 ) then
		KF.Tap(KF.c_x - 5 , KF.c_y + 10)
		return true
		
	end
	return false
end

function M.page_get()
	local page
	page = KF.比色_界面识别(colors.界面特征)
	page = string.gsub(page , "%d+" , "")
	return page
end

function M.map_page()
	local page
	page = KF.比色_界面识别(colors.states.map)
	page = string.gsub(page , "%d+" , "")
	return page
end

function M.other_page()
	local page
	page = KF.比色_界面识别(colors.other_page)
	page = string.gsub(page , "%d+" , "")
	return page
end

function M.state_scene_get(state_name)
	local lib = colors.states[state_name].page
	if not lib then
		return nil
	end
	return KF.找色_界面识别(lib)
	
end

function M.state_pop(state_name)
	local lib = colors.states[state_name].pop
	if not lib then
		return nil
	end
	return KF.找色_界面识别点击(lib)
	
end

function M.stop_app(pkg)
	stopApp(pkg)
	sleep(1000)
end

function M.bacK()
	print("返回")
	keyPress("back")
	sleep(1000)
end

function M.top_close_page()
	return KF.找色_界面识别点击(colors.top_pop)
end

function M.close_page()
	return KF.找色_界面识别点击(colors.弹窗处理)
end
function M.close()
	for i = 1 , 5 do
		KF.ScreenCapture()
		local page = M.page_get()
		print("当前界面: " .. page)
		if page == "main" then
			break
		end
		if KF.MulfindcolorE(colors.弹窗处理.购买弹窗 , true) then
		else
			M.bacK()
		end
		
		sleep(1000)
	end
end

local specs = {
	
	{rect = {1209 , 7 , 1250 , 51} ,
		pics = "弹窗_右上角.png" , tag = "弹窗_右上角.png" ,
		auto_tap = true ,
		click = {}
	} ,
	{rect = {484 , 330 , 768 , 504} ,
		pics = "选择服务器.png|立即登录.png" , tag = "选择服务器.png|立即登录.png" ,
		auto_tap = true ,
		click = {}
	} ,
	{rect = {546 , 287 , 725 , 335} ,
		pics = "内心房.png" , tag = "内心房.png" ,
		auto_tap = true ,
		click = {747 , 440}
	} ,
	{rect = {546 , 287 , 725 , 335} ,
		pics = "结束.png" , tag = "结束.png" ,
		auto_tap = true ,
		click = {569 , 437}
	} ,
	{rect = {519 , 288 , 736 , 342} ,
		pics = "终止挑战.png" , tag = "终止挑战.png" ,
		auto_tap = true ,
		click = {751 , 431}
	} ,
	
}

function M.all_close(sm)
	print("进入弹窗处理")
	local msg = "弹窗: "..sm.params.pop_count
	M.set_action(sm , msg)
	if KF.屏幕是否为竖屏() then
		print("检测到竖屏,疑似崩溃！重启游戏")
		M.stop_app(sm.params.pkg_game)
		sleep(2000)
		
		return "open_game"
	end
	
	if KF.fid_pic_pop(specs) then
		sm.params.pop_count = 0
		return ""
	end
	
	if KF.判断间隔(sm.params , "弹窗处理" , 5) then
		sm.cache.pop = sm.cache.pop + 1
		print("10秒内连续进入弹窗: "..sm.cache.pop)
		if sm.cache.pop >= 60 then
			M.stop_app(sm.params.pkg_game)
			print("疑似卡屏！重启游戏")
			sm.cache.pop = 0
			sleep(5000)
			
			return "open_game"
		end
		
	else
		print("没有连续进入弹窗")
		sm.cache.pop = 0
	end
	
	local ret = M.top_close_page()
	if ret then
		if ret == "省点模式" or ret == "省点模式1" then
			KF.gn_精准滑动(460 , 296 , 813 , 288)
		end
		
		if ret == "与服务器连接不通畅" then
			M.stop_app(sm.params.pkg_game)
			sleep(1000)
		end
		return ""
	end
	
	if M.close_page() then
		print("进入弹窗处理333")
		sm.params.pop_count = 0
		return ""
	else
		print("没有在弹窗库,或弹窗处理不了计次: " .. sm.params.pop_count)
		
		print("图片库弹窗无法处理")
		sm.params.pop_count = sm.params.pop_count + 1
		if sm.params.pop_count >= 20 then
			print("开始进入返回?")
			if KF.set_timer(sm.params , "back_main" , 5 , true) then
				sm.params.msgs = "弹窗: 返回"
				keyPress("back")
				
			end
			
			print("尝试返回?")
		end
	end
	
	return ""
	
end

function M.ocr_lv(sm , ctx)
	if KF.set_timer(ctx , "ocrlv" , 30 , true) then
		
		local lv = KF.Aocr_num_retry(11 , 632 , 67 , 693)
		
		print("当前等级: " .. lv)
		if lv > sm.params.lv and lv < 80 then
			sm.params.lv = lv
		end
		
	end
end

function M.ocr_排队信息(sm , ctx )
	if KF.set_timer(sm.params , "ocrpd" , 5 , true) then
		
		local num = KF.Aocr_num_retry(677 , 295 , 768 , 320)
		
		print("当前等级: " .. num)
		if num > - 1 then
			ctx.num = num
			return num
		end
		
	end
	
	return - 1
end

function M.is_auto()
	local a = 0
	for i = 1 , 5 do
		KF.ScreenCapture()
		if KF.MulfindcolorE(colors.main.自动战斗) then
			a = a + 1
			
		end
		if a > 2 then
			return true
		end
		sleep(100)
	end
	return false
end

--返回中心坐标
function M.ret_center (a , b , c , d)
	local centerX = math.floor((a + c) / 2)
	local centerY = math.floor((b + d) / 2)
	local range = {
		x1 = centerX - 10 ,
		y1 = centerY - 10 ,
		x2 = centerX + 10 ,
		y2 = centerY + 10
	}
	--print("中心坐标" , range.x1 , range.y1 , range.x2 , range.y2)
	return range.x1 , range.y1 , range.x2 , range.y2
end

function M.mapdate(mapArr , ID)
	
	for _ , map in ipairs(mapArr) do
		if map.ID == ID then
			return map
		end
	end
	
	return nil
end
function M.click_minmap()
	KF.RandrangTap(70 , 21 , 154 , 32 , "minmap")
end
function M.find_ico(btn_name)
	
	return KF.findImageSafe(188 , 75 , 988 , 620 , "ico.png")
end

function M.set_action(sm , msg)
	sm.params.msgs = msg
end

function M.ret_center (a , b , c , d)
	local centerX = math.floor((a + c) / 2)
	local centerY = math.floor((b + d) / 2)
	local range = {
		x1 = centerX - 10 ,
		y1 = centerY - 10 ,
		x2 = centerX + 10 ,
		y2 = centerY + 10
	}
	--print("中心坐标" , range.x1 , range.y1 , range.x2 , range.y2)
	return range.x1 , range.y1 , range.x2 , range.y2
end

function M.check_yaoshui1 ()
	if KF.findImageSafe(783 , 584 , 991 , 715 , "血量空.png|中药空.png" , 0.9) > - 1 then
		return true
	end
	return false
end

function M.check_yaoshui()
	local j = 0
	for i = 1 , 5 , 1 do
		KF.ScreenCapture()
		
		local num = getColorNum(853 , 643 , 882 , 683 , "b21a1b-151515|450908-151515" , 0.9)
		print("药水颜色: "..num)
		if num > 20 then
			j = j + 1
		end
		if j >= 3 then
			return true
		end
		
		sleep(1000)
	end
	return false
end

function M.cor_title()
	
	useDict(1)
	local str = ocr(58 , 3 , 220 , 43 , "998a6d-202020|756a53-202020" , 0.85)
	if str~= nil then
		print(str)
		return str
	end
	
	return ""
end

function M.获取日常任务列表框()
	
	TURING.来源_获取屏幕像素(	13 , 114 , 186 , 716)
	
	--[===[TURING.滤镜_彩色_二值化("0-51")
	TURING.切割_范围投影切割(3 , 4 , "50-200" , "10-30" , 1)]===]
	
	TURING.滤镜_彩色_二值化("0-58")
	TURING.切割_范围投影切割(15 , 20 , "60-200" , "10-50")
	
	local 识别到的框 = TURING.切割_获取切割字符数据()
	if 识别到的框 and #识别到的框 > 0 then
		return #识别到的框
	end
	return 0
end

function M.获取日常任务列表框1()
	
	TURING.来源_获取屏幕像素(	13 , 114 , 186 , 716)
	
	TURING.滤镜_彩色_二值化("0-56")
	TURING.切割_范围投影切割(10 , 20 , "60-160" , "10-70")
	local 识别到的框 = TURING.切割_获取切割字符数据()
	if 识别到的框 and #识别到的框 > 0 then
		return #识别到的框
	end
	return 0
end

function M.swiche_item_(item)
	--切换挑战任务标题
	if item == "精锐" then
		if KF.MulfindcolorE(colors.states.challenge_task.精锐栏 ) then
			return true
		else
			KF.RandrangTap(175 , 59 , 218 , 83 , "精锐")
			
		end
	elseif item == "野外" then
		if KF.MulfindcolorE(colors.states.challenge_task.野外栏 ) then
			
			return true
		else
			KF.RandrangTap(31 , 62 , 88 , 77 , "野外")
			
		end
	end
	
	return false
	
end

function M.ocr_hp()
    KF.ScreenCapture()
    sleep(100)

    -- 1. 先定位设置按钮,确认血条区域的基准锚点
    local ret1, setBtnX, setBtnY = findImage(274, 644, 322, 686, "设置按钮.png", 0.8) -- 降低匹配阈值提高识别率
    if setBtnX == -1 or setBtnY == -1 then
        print("未找到设置按钮,无法定位血条区域")
        return nil
    end

    -- 2. 定义血条的完整区域（扩大边界,适配渲染偏移）
    local hpBarArea = {
        x1 = 78,   -- 左边界（原81,左扩3px）
        y1 = 650,  -- 上边界（原653,上扩3px）
        x2 = 255,  -- 右边界（原252,右扩3px）
        y2 = 660,  -- 下边界（原657,下扩7px）
       
        hpColors = {                -- 多组血条颜色,适配不同状态
            "7c001f-252525",        -- 主色（容差从30降为25）
            "6d0019-252525",        -- 深色变体
            "7e001f-252525"         -- 浅色变体
        }
    }

    -- 4. 多采样点找血条（避免单点偏差）
    local hpPoints = {}
    for _, color in ipairs(hpBarArea.hpColors) do
        local index, x, y = findColor(hpBarArea.x1, hpBarArea.y1, hpBarArea.x2, hpBarArea.y2, color, 2, 0.85)
        if x > -1 then
            table.insert(hpPoints, x) -- 收集所有有效血条像素的X坐标
        end
    end

    if #hpPoints == 0 then
        print("未找到血条像素点")
        return nil
    end

    -- 5. 计算采样点的中位数（过滤极端值）
    table.sort(hpPoints)
    local medianX
    local midIdx = math.floor(#hpPoints / 2)
    if #hpPoints % 2 == 1 then
        medianX = hpPoints[midIdx + 1] -- 奇数个取中间
    else
        medianX = (hpPoints[midIdx] + hpPoints[midIdx + 1]) / 2 -- 偶数个取平均
    end

    -- 6. 校准百分比计算（基于实际血条边界）
    local hpLeft = hpBarArea.x1
    local hpRight = hpBarArea.x2
    local percent = (medianX - hpLeft) / (hpRight - hpLeft)
    
    -- 7. 异常值过滤（百分比需在0~1之间）
    percent = math.max(0, math.min(1, percent))
    print("血量百分比(多采样校准): ", string.format("%.2f", percent))

    return percent
end

function M.check_hp()
    -- 多次采样取平均,避免单次误差
    local hpSamples = {}
    for i = 1, 3 do -- 采样3次
        local hp = M.ocr_hp()
        if hp then
            table.insert(hpSamples, hp)
        end
        sleep(200)
    end

    if #hpSamples == 0 then
        return false
    end

    -- 计算平均血量
    local total = 0
    for _, v in ipairs(hpSamples) do
        total = total + v
    end
    local avgHp = total / #hpSamples
    print("血量平均值: ", string.format("%.2f", avgHp))

    -- 阈值判断（0.5为临界值,可根据需求调整）
    return avgHp <= 0.5
end

function M.check_cd()
	--检查觉醒技能cd
	local ret = M.ocr_hp()
	
	return false
end

function M.check_采集()
	--检查觉醒技能cd
	if KF.MulfindcolorE(colors.states.inst_rwd.采集中 ) then
		return true
	end
	return false
end

function M.check_bag_max()
	--检查背包是否满了
	if KF.findImageSafe(457 , 444 , 827 , 568 , "bag_max.png" , 0.9) > - 1 then
		return true
	end
	return false
end

function M.check_death()
	--检查背包是否满了
	if KF.findImageSafe(423 , 468 , 857 , 535 , "死亡找回.png" , 0.9) > - 1 then
		return true
	end
	return false
end

function M.check_is_city()
	--检查是否在城内
	local ret = KF.findImageSafe(240 , 4 , 280 , 49 , "城内_亮.png|城内_暗.png")
	if ret > - 1 then
		return true
	end
	return false
end

local function fid_back()
	if KF.MulfindcolorE(colors.states.back.杂货商人图标 , true) then
		KF.RandrangTap(1192 , 662 , 1238 , 691 , "点击移动")
		sleep(3000)
		return true
	else
		print("找不到商人图标")
	end
	return false
end

function M.back_city(sm)
	--检查是否在城内
	local set_back = false
	local act = "快捷检查"
	local click_count = 0
	local main = require("states.tasks.util_main")
	sm.params.msgs = "回城"
	
	for i = 1 , 60 , 1 do
		KF.ScreenCapture()
		
		local page = M.page_get()
		print("当前界面: " .. page.."当前操作: "..act)
		
		if page == "main" then
			
			if act == "城内检查" then
				if main.check_at_inst() then
					KF.TapE()
				else
					local ret = KF.findImageSafe(240 , 4 , 280 , 49 , "城内_亮.png|城内_暗.png")
					if ret > - 1 then
						print("已经在城内")
						if ret == 1 then
							print("城内_暗,点击")
							KF.Tap(KF.c_x , KF.c_y)
							sleep(1000)
						end
						
						if sm.cache.no_hp then
							for n = 30 , 1 , - 1 do
								
								print("等待回血完成: "..n )
								sm.params.msgs = "等待回血完成: "..n
								sleep(1000)
							end
							sm.cache.no_hp = nil
						end
						
						return true
					else
						act = "快捷检查"
					end
				end
				
			elseif act == "快捷检查" then
				if main.check_at_inst() then
					KF.TapE()
				elseif KF.findImageSafe(756 , 579 , 985 , 653 , "回城_快捷栏.png") > - 1 then
					click_count = click_count + 1
					print("点击回城")
					print(KF.c_x , KF.c_y)
					KF.Tap(KF.c_x , KF.c_y)
					sleep(2000)
					act = "城内检查"
				else
					print("快捷栏没有回城券")
					
					act = "设置快捷"
				end
				if click_count >= 3 then
					act = "手动回城"
				end
			elseif act == "设置快捷" then
				if KF.findImageSafe(866 , 34 , 1135 , 85 , "战斗设置界面.png") > - 1 then
					if KF.findImageSafe(845 , 259 , 1241 , 543 , "回城_快设置.png") > - 1 then
						print("找到回城券,点击设置")
						KF.Tap(KF.c_x , KF.c_y)
						sleep(1000)
						
						KF.Tap(830 , 621)
						sleep(1000)
						M.bacK()
						act = "快捷检查"
					else
						M.bacK()
						print("背包没有回城券,手动回城")
						act = "手动回城"
						
					end
					
				else
					M.click_btn("minset")
				end
				
			elseif act == "手动回城" then
				M.click_minmap()
			elseif act == "回城寻路" then
				local ret = KF.findImageSafe(240 , 4 , 280 , 49 , "城内_亮.png|城内_暗.png")
				if ret > - 1 then
					print("已经在城内")
					if ret == 1 then
						print("城内_暗,点击")
						KF.Tap(KF.c_x , KF.c_y)
						sleep(1000)
					end
					return true
				end
				print("回城寻路中")
			end
			
		elseif page == "death" then
			KF.RandrangTap(590 , 633 , 695 , 659 , "点击复活")
		elseif page == "defeat" then
			print("任务失败")
			
			KF.RandrangTap(522 , 611 , 724 , 672)
			
		elseif page == "map" then
			print("需要进行手动回城?")
			if act == "手动回城" then
				
				if fid_back() then
					act = "回城寻路"
				else
					local map_page = M.map_page()
					print("开始点击")
					if map_page == "二级地图" then
						KF.RandrangTap(194 , 16 , 269 , 28 , "返回大地图")
					elseif map_page == "一级地图" then
						if sm.params.lv >= 15 then
							tap(613 , 335)
							sleep(1000)
						else
							tap(543 , 538)
							sleep(1000)
						end
					end
					
					print("回城失败,切换地图")
				end
				
			else
				M.bacK()
			end
			
		else
			print("未知界面?")
			if M.all_close(sm) == "open_game" then
				return "open_game"
			end
			
		end
		
		sleep(1000)
	end
	
	return false
end

function M.map_find_way(x1 , y1 )
	local a , b , c , d = x1 - 32 , y1 - 32 , x1 + 22 , y1 + 28
	local number = getColorNum( a , b , c , d , "ffffff-101010|acfffb-101010" , 0.8)
	print("范围: " , a , b , c , d)
	print("number: "..number)
	if number > 80 then
		print("到达目的地")
		return true
	end
	return false
end

function M.ocr_点击框()
	
	local function 文字识别库()
		local 识别库 = {}
		识别库[1] = "框|112,113|0000000000O000000000000000001y000000000000000007u00000000000000000UC00000000000000001mO00000000000000007W80000000000000000U0S0000000000000001u0O0000000000000007W0S000000000000000U00S000000000000001u00S000000000000003W00S00000000000000E000S00000000000000m000E000000000000070000U0000000000000y0000U0000000000003m0000U000000000000F00000U000000000001y00000U000000000003m00000U00000000000F000000C00000000000#000000C00000000003m000000E0000000000F0000000S0000000001#0000000C0000000003m0000000E000000000FW0000000S000000000y00000000E000000003m00000000E00000000FW00000000E00000000#000000000600000003u000000000C0000000FW000000000E0000000#0000000000E0000003y0000000000E000000FW0000000000E000000#00000000000F000003u00000000000F00000FW00000000000F00000#000000000000F00003u000000000000F0000F0000000000000F0000y0000000000000F0003u0000000000000E000F00000000000000E001y00000000000000E007m00001W00000000700V000002000000000701y00000C000000000707m000008000000000F0V0000000000000000E1y0200000000000000E7m0400000000000000E&000000000000000007y000040000000000007m00000000000000000Fm00000000000000000VW00000000000000000VW00000000000000002FW0000000000000000OFW00000O0000000000mFW00000m00000000070FW000030000000000U0FW000WC0000000000u0FW001&m040000000300FW000#00C0000000E00FW000000G0000001m00Fm00000000000007W007m0000000000000U0007W0000000000001u0007W0000000000007W0007m000000000000U00007m000000000001u00007m000000000007W00007m00000000000U000007m00000000001u000007m000000000070000007m0000000000y0000007m0000000001m0000007m000000000700000007m000000000S00000007m000000001m00000007m000000007000000007m00000000S000000007m00000001m000000007m0000000E0000000007W0000000S000000000Fm0000003m0000000007m000000E00000000007W000000S00000000007m000001W00000000007W00000700000000000FW00000y00000000000FW00003m000000000007W0000F0000000000007W0000y0000000000007W0003m0000000000003W000F00000000000001W000S00000000000001m003W00000000000001m006000000000000003m00u000000000000003m030000000000000003m0E0000000000000003m0m0000000000000003m3W0000000000000003m400000000000000003Wm00000000000000003nW00000000000000003y000000000000000003u000000000000000003000000000"
		识别库[2] = "框|114,111|000000000G00000000000000000FW00000000000000003y00000000000000000&m0000000000000000FV00000000000000003mS0000000000000000y1m000000000000000F070000000000000003m0y000000000000000u03m00000000000000F00E000000000000007W00y00000000000000u003W0000000000000U000700000000000007W000S0000000000001u0003W000000000000S00007000000000000FW0000y000000000003u00001m00000000000#000006000000000007W00000O00000000001u000003W0000000000#000000E0000000000FW000000u0000000003u0000001W000000000&0000000C000000000FW0000000W000000003y00000004000000000U000000000000000007m00000000000000001y000000000W0000000V000000000600000007m00000000000000001y00000000000000000V000000000000000007m00000000006000001y00000000000m00000U000000000007W00007W00000000000U00001u000000000001u0000U0000000000007W0007m000000000000U0001y0000000000001u000V00000000000007W007m0000000000000U001y00000000000001u00F000000000000007W03m00000000000000U00y000000000000003u07000000000000000FW3W000000000000000U0y0000000000000001mE000000000000000073W0000000000000000Sy00000000000000001t000000000000000007y00000000000000000#000000000000000007u00000000000000000&W0000000000000000ES00000000000000003Xm0000000000000000u7W000000000000000E0S0000000000000003m0u000000000000001y07W00000000000000V00U000000000000003m01u00000000000000y00FW0000000000000F000#00000000000003m003u0000000000000y000FW000000000000F0000#0000000000003m0003m000000000000y0000F000000000000F00000y000000000003m00003m00000000000y00000FW00000000006000000#00000000001m000003u00000000000000000FW00000000040000000#000000000200000003u000000000m0000000FW00000000E00000001#000000000000000003m00000000000000000VW0000000W000000001y000000040000000007u0000001W000000000V0000000C0000000001y000000100000000007m000001W0000000000F000000S00000000001y000003000000000007m00000u00000000000V00000E000000000001#00003W000000000007m0000u000000000000F0000S0000000000000y0003W0000000000003u000u00000000000007W00S00000000000000y007W00000000000001u01m00000000000000700U000000000000000U07W000000000000001u0u0000000000000007WF0000000000000000U3W0000000000000001xu00000000000000007#00000000000000000VW00000000000000001y000000000000000002000000000"
		return 识别库
	end
	
	------------------------->>> 精简方案! <<<-------------------------[VIP]
	local 识别结果 , 识别字库
	识别字库 = {六十四进制字库数组 = {文字识别库()}} -- 识别字库路径可自行更换！！！
	识别结果 = TURING.图灵识别({{屏幕范围 = {437 , 217 , 830 , 488}} , {{二值化 = {"0-165"}}} , {随机方位 = {0}} , 识别字库 , {85}})
	if 识别结果 ~= nil and 识别结果 ~= "" then -- 注意:空值判断
		print(识别结果)
		KF.Tap(641 , 351)
		
	end
	
end
function M.J觉醒技能框()
	
	TURING.来源_获取屏幕像素(1153 , 403 , 1271 , 509) -- 需要修改的地方！
	TURING.滤镜_彩色_二值化("0-168")
	TURING.切割_连通区域切割(true , "80-100" , "80-100") -- [VIP]
	local 识别到的框 = TURING.切割_获取切割字符数据()
	print("识别到的框-----" , 识别到的框)
	if 识别到的框 and #识别到的框 > 0 then
		return #识别到的框
	end
	return - 1
end

function M.怒气检测()
	--local a = 0
	
	local x_left = 81
	local x_right = 253
	
	local index1 = - 1
	local x = - 1
	local y = - 1
	
	index1 , x , y = findColor(81 , 684 , 253 , 686 , "bf8626-303030" , 2 , 0.9)
	print(index1 , x , y)
	
	if x > - 1 then
		local percent = (x - x_left) / (x_right - x_left)
		print("怒气百分比:" , percent)
		--print(x/(252 - 81))
		return percent
	else
		print("没有找到??")
	end
	
	return - 1
	
end

function M.定时检测觉醒技能(sm)
	if KF.set_timer(sm.params , "怒气检测" , 10 , true) then
		if sm.params.lv >= 20 then
			if M.怒气检测() >= 0.98 then
				print("开始检测觉醒技能框")
				local cd = M.J觉醒技能框()
				
				if cd and cd > 0 then
					print("可以释放技能")
					KF.RandrangTap(1192 , 438 , 1232 , 471 , "点击觉醒技能")
					
				end
			else
				--print("怒气不够,不需要检测")
			end
		end
		
	end
	
end

function M.is_slect(a , b , c , d)
	--判断是否选中
	local x , y = - 1 , - 1
	x , y = findMultiColor(a , b , c , d , "50462a-151515" , "5|1|51462b-151515|12|-1|4c4229-151515|2|7|9d8a44-151515|5|7|9d8a44-151515|0|7|9d8b44-151515|-2|7|9e8c44-151515|1|0|50472b-151515|0|-1|4f452a-151515" , 0 , 0.9)
	if x ~= - 1 and y ~= - 1 then
		return true
	end
	return false
end

local function swiche_item_交易(page)
	if page == "结算" then
		if KF.MulfindcolorE(colors.交易所.结算选中) then
			return true
		else
			KF.RandrangTap(295 , 55 , 343 , 87 , "结算")
		end
	else
		if KF.MulfindcolorE(colors.交易所.上架选中) then
			return true
		else
			KF.RandrangTap(163 , 67 , 205 , 80 , "上架选中")
		end
	end
	return false
end

function M.上架()
	local 当前动作 = "识别数量"
	local 当前价格 = 0
	local 多件 = false
	local 数量
	for i = 1 , 30 , 1 do
		print("开始上架")
		KF.ScreenCapture()
		if KF.MulfindcolorE(colors.交易所.上架信息 ) then
			--判断当前是否选择了最大数量
			if 当前动作 == "识别数量" then
				多件 = KF.MulfindcolorE(colors.交易所.有多件 )
				print("多件" , 多件)
				if 多件 then
					
					KF.RandrangTap(788 , 495 , 807 , 511 , "点击选择数量")
					
				else
					数量 = KF.Aocr_num(679 , 493 , 767 , 519)
					print("物品数量: "..数量)
					if 数量 == - 1 then
						
						数量 = 1
					end
					local 单价 = KF.Aocr_numEX(822 , 412 , 863 , 434)
					
					print(单价)
					
					if 单价 > - 1 and 数量 > - 1 then
						print("数量为: "..数量.."单价为: "..单价)
						local 均值 = 10 - (tonumber(数量) * tonumber(单价))
						print(均值)
						if 均值 >= 2 then
							print("不上架")
							M.bacK()
							break
						elseif 均值 < 2 and 均值 >= 0 then
							print("需要上架10")
							
							当前动作 = "上架"
						elseif 均值 < 0 then
							print("重新计算单价为: "..tonumber(数量) * tonumber(单价))
							当前价格 = math.floor((tonumber(数量) * tonumber(单价)) + 0.5)
							print("当前价格: "..当前价格)
							KF.RandrangTap(791 , 544 , 804 , 560 , "点击输入价格")
							当前动作 = "输入价格"
						end
						
					else
						print("没有识别到数量或单价??")
						M.bacK()
						break
					end
					
				end
				
			elseif 当前动作 == "上架" then
				print("价格输入完毕")
				KF.RandrangTap(670 , 601 , 766 , 628 , "点击确认")
				
			end
			
		elseif KF.MulfindcolorE(colors.交易所.输入界面 ) then
			if 当前动作 == "输入价格" then
				print("输入价格?")
				if cfg.task.上架价格加0 == "true" then
					M.click_number(当前价格)
				elseif cfg.task.上架价格加1 == "true" then
					当前价格 = 当前价格 + 1
					M.click_number(当前价格)
				elseif cfg.task.上架价格减1 == "true" then
					当前价格 = 当前价格 - 1
					M.click_number(当前价格)
				end
				
				KF.RandrangTap(686 , 574 , 759 , 601 , "点击确认价格")
				当前动作 = "上架"
			elseif 当前动作 == "识别数量" then
				KF.RandrangTap(725 , 473 , 780 , 518 , "点击max")
				sleep(500)
				KF.RandrangTap(683 , 573 , 759 , 602 , "点击确认")
				sleep(500)
			else
				print("开始返回")
				KF.RandrangTap(779 , 105 , 800 , 126 , "开始返回")
			end
			
		elseif KF.MulfindcolorE(colors.交易所.购买通行证 ) then
			return true
		elseif KF.MulfindcolorE(colors.交易所.确认上架 ) then
			KF.RandrangTap(696 , 582 , 775 , 619 , "点击确认价格")
			sleep(1000)
			break
		else
			print("其他界面,跳出循环")
			break
		end
		
		sleep(1000)
	end
	
end

local number_pos = {
	["1"] = {x = 524 , y = 254} ,
	["2"] = {x = 600 , y = 258} ,
	["3"] = {x = 676 , y = 253} ,
	["4"] = {x = 523 , y = 334} ,
	["5"] = {x = 601 , y = 332} ,
	["6"] = {x = 672 , y = 335} ,
	["7"] = {x = 526 , y = 413} ,
	["8"] = {x = 608 , y = 416} ,
	["9"] = {x = 673 , y = 413} ,
	["0"] = {x = 600 , y = 493} ,
}

-- 封装好的点击数字函数
function M.click_number(num)
	local num_str = tostring(num)
	for i = 1 , #num_str do
		local digit = num_str:sub(i , i)
		local pos = number_pos[digit]
		if pos then
			print("开始点击")
			--tap(pos.x, pos.y)
			KF.Tap(pos.x , pos.y)
			-- 如果需要可以加适当延时
			sleep(200)
		else
			print("不支持的字符: " .. digit)
			return false
		end
	end
	return true
end

function M.遍历物品()
	print("进入选择上架物品")
	KF.ScreenCapture()
	local 空格子计次 , cx , cy = 0 , 30 , 20
	
	local 背包格子 = KF.bag_iter(7 , 4 , 57 , 57 , 16 , 16 , 958 , 158)
	for _ , 格子 in ipairs(背包格子) do
		print(string.format(
		"格子(%d, %d):x1=%d, y1=%d, x2=%d, y2=%d" ,
		格子.行 , 格子.列 , 格子.x1 , 格子.y1 , 格子.x2 , 格子.y2
		))
		if 格子.行 == 5 and 格子.列 == 1 then
			print("查找到第三行,退出")
			return
		elseif 空格子计次 >= 3 then
			return
		end
		
		if KF.MulfindcolorE(colors.交易所.没有物品 ) then
			return
		end
		
		local index1 = - 1
		local x = - 1
		local y = - 1
		index1 , x , y = findImage(格子.x1 , 格子.y1 , 格子.x2 , 格子.y2 , "空格子.png" , 0.9)
		if x > - 1 and y > - 1 then
			print("空格子")
			空格子计次 = 空格子计次 + 1
		else
			KF.Tap(格子.x1 + cx , 格子.y1 + cy)
			sleep(1000)
			KF.ScreenCapture()
			if KF.MulfindcolorE(colors.交易所.上架信息 ) then
				
				M.上架()
				
				KF.ScreenCapture()
				
			elseif KF.MulfindcolorE(colors.交易所.购买通行证 ) then
				
				M.bacK()
				return true
			end
			
		end
		sleep(200)
	end
	return false
end

function M.选择上架物品()
	local 当前上架 = "消耗品"
	local 装备完成 , 材料完成 , 石头完成 , 消耗品完成 = false , false , false , false
	
	if cfg.task.优先上架装备 == "true" then
		当前上架 = "装备"
	elseif cfg.task.优先上架材料 == "true" then
		当前上架 = "材料"
	elseif cfg.task.优先上架消耗品 == "true" then
		当前上架 = "消耗品"
	end
	
	for i = 1 , 10 , 1 do
		
		if cfg.task.不上架装备 == "false" and 当前上架 == "装备" then
			
			if 装备完成 == false then
				
				KF.RandrangTap(1025 , 114 , 1050 , 132 , "点击装备栏")
				
				if M.遍历物品() then
					break
				end
				装备完成 = true
				当前上架 = ""
			end
			
		elseif cfg.task.不上架材料 == "false" and 当前上架 == "材料" then
			if 材料完成 == false then
				KF.RandrangTap(1149 , 111 , 1170 , 134 , "点击材料栏")
				if M.遍历物品() then
					break
				end
				材料完成 = true
				当前上架 = ""
			end
			
		elseif cfg.task.不上架消耗品 == "false" and 当前上架 == "消耗品" then
			
			if 消耗品完成 == false then
				KF.RandrangTap(1206 , 110 , 1223 , 138 , "点击消耗品")
				
				if M.遍历物品() then
					break
				end
				消耗品完成 = true
				当前上架 = ""
			end
			
		elseif 当前上架 == "" then
			
			if 装备完成 == false then
				
				KF.RandrangTap(1025 , 114 , 1050 , 132 , "点击装备栏")
				
				if M.遍历物品() then
					break
				end
				装备完成 = true
			elseif 材料完成 == false then
				KF.RandrangTap(1149 , 111 , 1170 , 134 , "点击材料栏")
				if M.遍历物品() then
					break
				end
				材料完成 = true
			elseif 消耗品完成 == false then
				KF.RandrangTap(1206 , 110 , 1223 , 138 , "点击消耗品")
				print("进入?")
				if M.遍历物品() then
					break
				end
				消耗品完成 = true
			elseif 石头完成 == false then
				KF.RandrangTap(1092 , 113 , 1109 , 134 , "点击石头")
				if M.遍历物品() then
					break
				end
				石头完成 = true
			else
				print("全部完成了")
				
				break
			end
			
		end
	end
	print("上架完毕了")
end

function M.up_交易(sm)
	print("交易上架")
	sm.params.msgs = "交易所上架"
	local act = "检查结算"
	
	for i = 1 , 100 , 1 do
		KF.ScreenCapture()
		
		local page = M.page_get()
		print("当前界面: " .. page.." 当前动作: "..act)
		
		if page == "main" then
			M.click_btn("menu")
		elseif page == "menu" then
			local ret = KF.findImageSafe(1045 , 211 , 1117 , 298 , "交易所图标.png|未开通.png|未开通1.png" , 0.9)
			print(ret )
			if ret == 0 then
				print("已经开通了交易")
				
				KF.TapE()
				
			else
				print("未开通")
				break
			end
			
		elseif KF.MulfindcolorE(colors.交易所.界面) then
			
			if KF.MulfindcolorE(colors.交易所.确定回收 , true) then
			else
				if act == "检查结算" and swiche_item_交易("结算") then
					print("开始进入")
					if KF.MulfindcolorE(colors.交易所.结算按钮 , true) then
						
					end
					act = "回收失败"
				elseif act == "回收失败" and swiche_item_交易() then
					
					if KF.MulfindcolorE(colors.交易所.出售回收 , true) then
					elseif KF.MulfindcolorE(colors.交易所.出售回收1 , true) then
					else
						act = "上架"
					end
					
				elseif act == "上架" and swiche_item_交易() then
					M.选择上架物品()
					
					break
				end
			end
			
		elseif KF.MulfindcolorE(colors.交易所.购买通行证) then
		elseif KF.MulfindcolorE(colors.交易所.上架信息) then
			print("上架信息")
			local num = KF.Aocr_numEX(822 , 412 , 863 , 434)
			print(num)
			local 物品数量 = KF.Aocr_num(474 , 202 , 512 , 215)
			print(物品数量)
			print("当前物品总价为: "..num * 物品数量)
		else
			M.all_close(sm)
			
		end
		
		sleep(1000)
	end
	
end

function M.ocr_金币_战力_钻石()
	local 当前识别 = "战力"
	for i = 1 , 15 , 1 do
		
		KF.ScreenCapture()
		print("开始战力识别")
		sleep(100)
		local page = M.page_get()
		print("当前界面: " .. page)
		local page_other = M.other_page()
		if page == "main" then
			
			if 当前识别 == "金币" then
				if KF.findImageSafe(1004 , 1 , 1199 , 62 , "商城标识.png" , 0.85) > - 1 then
					KF.TapE()
					
				end
				
			else
				print("点击背包")
				KF.RandrangTap(27 , 652 , 60 , 676 , "人物属性")
				
			end
			
		elseif KF.MulfindcolorE(colors.other_page1.人物属性 ) then
			
			local 战力 = KF.Aocr_num_retry(303 , 146 , 395 , 169)--战力
			
			if 战力 > - 1 then
				cfg.data.战力 = 战力
				
			end
			
			M.bacK()
			当前识别 = "金币"
			
		elseif page_other == "付费商店" then
			if KF.MulfindcolorE(colors.other_page1.物资界面 ) then
				local 钻石 = KF.Aocr_num_retry(1152 , 202 , 1225 , 230)
				local 金币 = KF.Aocr_num_retry(1084,304,1226,334)--硬币
				local 琥珀 = KF.Aocr_num_retry(1060,386,1225,414)
				if 钻石 > - 1 then
					cfg.data.钻石 = 钻石
				end
				if 金币 > - 1 then
					cfg.data.金币 = 金币
				end
				if 琥珀 > - 1 then
					cfg.data.琥珀 = 琥珀
				end
				M.bacK()
				break
			else
				KF.RandrangTap(878 , 18 , 944 , 27 , "点击银币")
			end
			
		else
			--钻石
			print("其他界面,返回")
			M.bacK()
			
		end
		
		sleep(1000)
	end
	
end

function M.分解装备()
	local 当前识别 = "战力"
	for i = 1 , 15 , 1 do
		
		KF.ScreenCapture()
		print("开始战力识别")
		sleep(100)
		local page = M.page_get()
		local page_other = M.other_page()
		print("当前界面: " .. page)
		print("其他界面: " .. page_other)
		if page == "main" then
			M.click_btn("bag")
			M.other_page()
		elseif M.other_page() == "bag" then
			print("背包界面")
			
			KF.RandrangTap(1067 , 679 , 1087 , 700 , "点击分解")
			sleep(1000)
			if cfg.task.分解白装 == "true" then
				KF.RandrangTap(607 , 272 , 621 , 283 , "点击白装")
				sleep(1000)
				
			end
			if cfg.task.分解绿装 == "true" then
				KF.RandrangTap(759 , 272 , 769 , 283 , "点击绿装")
				sleep(1000)
				
			end
			
			KF.RandrangTap(808 , 428 , 868 , 448 , "点击分解")
			sleep(1000)
			print("分解完成?,返回")
			M.bacK()
			break
			--钻石
		else
			print("其他界面,返回")
			M.bacK()
			
		end
		
		sleep(1000)
	end
	
end

function M.main_pop(ctx)
	ctx.pop = ctx.pop or {}
	ctx.pop.count = ctx.pop.count or 0
	local ret = KF.找色_界面识别(colors.main_pop)
	local pkg_game = "com.wemade.ymirglobal"
	if ret == "网络断开_正在重新连接" then
		print("网络断开_正在重新连接"..ctx.pop.count)
		ctx.pop.count = ctx.pop.count + 1
		if ctx.pop.count >= 20 then
			print("需要重启游戏了")
			M.stop_app(pkg_game)
			sleep(3000)
			keyPress("home")
		end
		
	end
	--print("开始计时; "..ctx.pop.count)
	
end

return M
