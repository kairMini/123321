local M = {}
local KF = require("util.KF")
local util = require("util.util")
local Cor = require("util.colors")
local cfg = require("util.config")

function M.fid_ready ()
	useDict(0)
	local ret , x , y = - 1 , - 1 , - 1
	ret , x , y = findStr(603 , 538 , 638 , 560 , "准备" , "ffffff-202020|eae9e8-202020" , 0.9)
	if x > 0 then
		print("找到准备,点击")
		tap(x , y)
		sleep(3000)
		return true
	end
	return false
end

function M.open_vpn()
	local pkg = ""
	
	if cfg.task.vpn检查 == "true" then
		print("需要检查vpn")
		print("vpn配置为: "..cfg.task.vpn配置)
		if KF.vpn_isrun() then
			print("vpn已经连接,返回")
			return true
		else
			print("vpn未连接,开始检查")
			
		end
		
		if cfg.task.vpn配置 == "kitsunebi" then
			pkg = "fun.kitsunebi.kitsunebi4android"
			
		elseif cfg.task.vpn配置 == "v2rayNg" then
			pkg = "com.v2ray.ang"
			
		elseif cfg.task.vpn配置 == "NekoBox" then
			pkg = "moe.nb4a"
			
		end
		if pkg == "" then
			KF.PrintScreen("中控未选择vpn配置")
			return true
		else
			if KF.屏幕是否为竖屏() == false then
				print("切换到竖屏")
				keyPress("home")
				sleep(3000)
				
			end
			
			if frontAppName() == pkg then
				print("vpn在前台,点击启动")
				if cfg.task.vpn配置 then
					
					if cfg.task.vpn配置 == "kitsunebi" then
						print("查找kist")
						
						local sel = packageName("fun.kitsunebi.kitsunebi4android"):id("fun.kitsunebi.kitsunebi4android:id/fab"):clickable(true)
						
						local node = sel:findOne(1000)
						if node~= nil then
							print("找到了启动按钮")
							node:click()
							sleep(1000)
						else
							print("没有找到?")
						end
						
						--[===[if KF.MulfindcolorE(Clocr.vpn界面.kis启动按钮 , true ) then
						else
						print("没有找到启动按钮")
						end]===]
						
					elseif cfg.task.vpn配置 == "v2rayNg" then
						print("查找v2rayNg")
						local sel = packageName("com.v2ray.ang"):id("com.v2ray.ang:id/fab")
						local node = sel:findOne(3000)
						if node~= nil then
							node:click()
							sleep(1000)
						end
						
						--[===[if KF.MulfindcolorE(Clocr.vpn界面.v2启动按钮 , true ) then
						else
						print("没有找到启动按钮")
						end]===]
					elseif cfg.task.vpn配置 == "NekoBox" then
						print("查找nek")
						local sel = className("android.widget.ImageButton"):id("moe.nb4a:id/fab")
						local node = sel:findOne(3000)
						if node~= nil then
							node:click()
							sleep(1000)
						end
					else
						print("没有发送?")
					end
				else
					print("vpn 没有选中")
				end
				
				sleep(1000)
			else
				print("未在前台,点击启动")
				
				local sel = index(0):text("网络连接请求"):visibleToUser(true)
				local node = sel:findOne(1000)
				if node~= nil then
					KF.RandrangTap(481 , 1068 , 531 , 1089 , "点击确定")
				else
					print("没有找到前台应用,启动app")
					--print(cfg.vpn配置)
					runApp(pkg)
					sleep(1000)
				end
				
			end
			
		end
	else
		print("不需要检查vpn")
		
		return true
	end
end

function M.ocr_sever()
	util.Aocr_num()
end

function M.select_sever()
	
	print("进入选择服务器")
	print("当前需要选择的大区是: "..cfg.task.大区)
	print("当前需要选择的小区是: "..cfg.task.小区)
	local strx , stry = KF.Aocr_fid_str(175 , 137 , 260 , 610 , cfg.task.大区)
	if strx > - 1 and stry > - 1 then
		print("大区匹配成功")
		print("大区匹配坐标: "..strx.." "..stry)
		-- strx,stry =214 184
		--小区1 362,183
		--小区2 529,182
		--小区3 701,183
		--小区4 861,184
		--小区5 1027,182
		-- 偏移表（相对于大区坐标）
		local xq_offset = {
			[1] = {148 , - 1} ,
			[2] = {315 , - 2} ,
			[3] = {487 , - 1} ,
			[4] = {647 , 0} ,
			[5] = {813 , - 2}
		}
		local id = tonumber(cfg.task.小区)
		local offset = xq_offset[id]
		if not offset then
			print("错误:小区编号无效 => " .. tostring(cfg.task.小区))
			return
		end
		-- 计算真实点击坐标
		local click_x = strx + offset[1]
		local click_y = stry + offset[2]
		KF.TapD(click_x , click_y)
		print(string.format("已选择小区%d,点击坐标: %d, %d" , id , click_x , click_y))
	else
		print("大区匹配失败,开始滑动")
		KF.gn_精准滑动(235 , 409 , 246 , 196)
	end
	
end
function M.pop_close()
	return KF.找色_界面识别点击(Cor.select_sever.pop)
end

function M.all_close()
	return KF.找色_界面识别点击(Cor.select_sever.pop_all)
end

function M.other_page()
	
	useDict(1)
	local str = ocr(58 , 3 , 220 , 43 , "998a6d-202020|756a53-202020" , 0.9)
	if str~= nil then
		return str
	end
	
	return ""
end

function M.ocr_paidu()
	
	useDict(1)
	local str = ocr(577 , 431 , 691 , 463 , "7d9594-202020|6a807f-202020" , 0.9 , 10 , 10)
	if str~= nil then
		return str
	end
	
	return ""
end

return M
