-- KF.lua（去除 Mapper 相关；不再依赖 util.mapper / 设计分辨率 D 系封装）
-- 依赖:util.config,框架自带图色/触控/HTTP/MQTT/OCR API
local cfg = require("util.config")
import('java.io.File')
import('java.lang.*')
import('java.util.Arrays')
import('android.content.Context')
import('android.hardware.Sensor')
import('android.hardware.SensorEvent')
import('android.hardware.SensorEventListener')
import('android.hardware.SensorManager')
import('com.nx.assist.lua.LuaEngine')
import('com.nx.assist.lua.PaddleOcr')
----------------------------------------------------------------------
-- 【已移除】mapper 初始化与缓存逻辑
-- 说明:本版本不再提供 _G.MAP,也没有任何设计坐标（D 系）相关函数。
----------------------------------------------------------------------

----------------------------------------------------------------------
-- KF 全局
----------------------------------------------------------------------
local KF = {}
KF.c_x = 0
KF.c_y = 0
KF.last_data = {}
math.randomseed(os.time() + os.clock() * 1000000)

----------------------------------------------------------------------
-- 工具
----------------------------------------------------------------------
local function getChangedFields(currentData , lastData)
	local changedFields = {}
	for key , value in pairs(currentData) do
		if lastData[key] ~= value then
			changedFields[key] = value
		end
	end
	return changedFields
end

--// 初始化 UI 配置,处理本地/云端配置同步,设置 MQTT 连接参数
function KF.初始化(UI)
	--ui初始化
	local isshow = KF.read_file(getSdPath() .. "/uishow.txt")
	
	if isshow and isshow~= "" then
		print("有文件存在")
		isshow = jsonLib.decode(isshow)
		
		if isshow.ui关闭显示 == "true" then
			print("中控端关闭ui显示,读取本地ui文件")
			local ret = KF.read_file(getSdPath() .. "/lazy-qn.txt")
			if ret then
				print("本地配置存在,开始读取")
				ret = jsonLib.decode(ret)
				print(ret)
				if ret.密钥 ~= "" and ret.设备名 ~= "" then
					cfg.云控配置.user = ret.密钥 .. cfg.update.id
					cfg.云控配置.device = ret.设备名
				else
					print("本地配置未填写,显示ui填写")
					local ret = UI.set()
					
					if ret.密钥 and ret.设备名 then
						cfg.云控配置.user = ret.密钥 .. cfg.update.id
						cfg.云控配置.device = ret.设备名
					end
				end
				
			else
				print("本地ui不存在, 显示ui")
				local ret = UI.set()
				
				if ret.密钥 and ret.设备名 then
					cfg.云控配置.user = ret.密钥 .. cfg.update.id
					cfg.云控配置.device = ret.设备名
				end
			end
		else
			print("中控端没有关闭ui显示, 正常显示")
			local ret = UI.set()
			
			if ret.密钥 and ret.设备名 then
				cfg.云控配置.user = ret.密钥 .. cfg.update.id
				cfg.云控配置.device = ret.设备名
			end
			
		end
		
	else
		print("没有写入")
		
		print("本地ui不存在, 显示ui")
		local ret = UI.set()
		
		if ret.密钥 and ret.设备名 then
			cfg.云控配置.user = ret.密钥 .. cfg.update.id
			cfg.云控配置.device = ret.设备名
		end
		
	end
	--对比ui
	KF.对比ui文件(cfg.云控配置)
	
	if mq.getMqStatus() == "MQTT 未连接" then
		--插件端mqtt连接状态下, 如果要改变配置,比如说要修改设备名,也需要重新调用这个设置参数命令,
		mq.SetMqConfig(cfg.云控配置.url , cfg.云控配置.user , cfg.云控配置.pas , cfg.云控配置.device , cfg.云控配置.upurl , cfg.云控配置.允许连接)
		sleep(2000)--调用发送配置命令最好延迟2秒
	end
	if mq.getMqStatus() == "" then
		
		local r = checkIsDebug()
		if r then
			print("插件未加载, 当前正在调试状态,请手动加载插件")
			toast("插件未加载,当前正在调试状态,请手动加载插件" , 0 , 0 , 12)
			
		else
			
			print("插件加载失败,当前非调试状态, 请在打包选项勾选默认加载插件")
			toast("插件加载失败,当前非调试状态, 请在打包选项勾选默认加载插件" , 0 , 0 , 12)
			
		end
		
		sleep(5000)
		
		exitScript()
	end
	
end

--// 上传 cfg.data 中变化的字段到 MQTT（增量上传）
function KF.mq上传数据()
	
	-- 检查参数4和参数a是否与上次发送的一致
	local function deepCopy(orig)
		local copy = {}
		for k , v in pairs(orig) do
			
			if type(v) == "table" then
				copy[k] = deepCopy(v) -- 递归拷贝子表
			else
				copy[k] = v
			end
		end
		return copy
	end
	local changedFields = getChangedFields(cfg.data , KF.last_data)
	if next(changedFields) == nil then
		--print("没有变化的字段,不上传")
		
	else
		
		mq.sendMsgtoMq(cfg.云控配置.device , 1 , 5 , jsonLib.encode(cfg.data))
		KF.last_data = deepCopy(cfg.data) -- 更新记录为最新数据
		--print(cfg.data)
		print("上传成功")
	end
	
end

--// 对比当前配置与上次记录,若有变化则重新连接 MQTT 并保存加密配置文件
function KF.对比ui文件(ui文件)
	--读取文件,对比是否有变化
	local key = "kfaaccbbdd921288" -- 16字节 AES-128
	local iv = "aaccdd8899aa2255" -- 16字节 IV
	-- AES-CBC 解密示例
	
	local path = getSdPath() .. "/mqui.txt"
	local uitxt = KF.read_file(path)
	
	if uitxt then
		
		local uitxt = cryptLib.aes_crypt(uitxt , key , "decrypt" , "cbc" , iv , true)
		--print("读入完成, 解密完成"..uitxt )
		
		local changedFields = getChangedFields(jsonLib.decode(uitxt) , ui文件)
		if next(changedFields) == nil then
			print("没有变化的字段,不需要重新连接")
			
		else
			print("有变化的,重新写入, 并且重新发送连接")
			--断开之前的连接
			mq.sendCloseMq()
			
			local encrypted = cryptLib.aes_crypt(jsonLib.encode(ui文件) , key , "encrypt" , "cbc" , iv , true)
			print("加密结果:" , encrypted)
			
			KF.write_file(path , encrypted)
			
			mq.SetMqConfig(ui文件.url , ui文件.user , ui文件.pas , ui文件.device , ui文件.upurl , ui文件.允许连接)
			
		end
		
	else
		print("ui文件不存在")
		print("第一次连接,需要发送")
		local encrypted = cryptLib.aes_crypt(jsonLib.encode(ui文件) , key , "encrypt" , "cbc" , iv , true)
		
		print("加密完成,开始写入")
		KF.write_file(path , encrypted)
		print("写入完成")
		mq.SetMqConfig(ui文件.url , ui文件.user , ui文件.pas , ui文件.device , ui文件.upurl , ui文件.允许连接)
		sleep(2000)
	end
	
end

function mq_回调函数()
	local path = getSdPath() .. "/code01.txt"
	
	local function 回调函数(e , arg)
		if e == 1 then
			print("收到code: " .. arg)
			cfg.code = arg
		elseif e == 11 then
			
		elseif e == 66 then
			print("收到任务配置更新了")
			KF.mq获取任务配置()
		elseif e == 101 then
			print("需要到桌面了")
			keyPress("home")
			
		elseif e == 369 then
			print("需要删除存档了")
			KF.delete_file(cfg.path.task_save)
			
		elseif e == 309 then
			print("收到更新脚本事件了")
			
			toast("脚本更新了,重启脚本" , 0 , 0 , 12)
			sleep(3000)
			restartScript()
			--sleep(3000)
			
		end
	end
	setPluginEventCallBack(回调函数)
end

--// 从 MQTT 获取任务配置,并写入本地 uishow.txt 控制 UI 显示逻辑
function KF.mq获取任务配置()
	
	local 任务配置 = mq.getStateConfig()
	print("中控任务" .. 任务配置)
	if 任务配置 ~= "任务配置未下发,请下发之后再尝试获取" and 任务配置 ~= "" then
		print()
		任务配置 = jsonLib.decode(任务配置)
		
		print(任务配置.ui关闭显示)
		
		local ui是否显示 = {
			ui关闭显示 = 任务配置.ui关闭显示
		}
		
		print("检查" , 任务配置.vpn检查)
		
		print("开始写入")
		KF.write_file(getSdPath() .. "/uishow.txt" , jsonLib.encode(ui是否显示))
		--return 任务配置
		cfg.task = 任务配置
	else
		print("请在中控端下发任务")
		toast("请在中控端下发任务" , 0 , 0 , 12)
		KF.show公告("请在中控端下发任务")
	end
	
end

--// 尝试从本地或中控获取授权码（code）,并写入文件
function KF.获取code()
	
	if cfg.code == "" then
		print("尝试,本地读取")
		
		for i = 1 , 3 do
			print("本地不存在, 从中控获取")
			if cfg.code == "" then
				print("从中控端获取code")
				mq.getMqmsg(cfg.云控配置.device , cfg.云控配置.device , 0 , 12)
			else
				KF.write_file(cfg.path.code , cfg.code)
				code = getSdPath().."/code"..M.update.id..".txt" --卡密
				print("写入成功")
				break
			end
			sleep(1000)
		end
		if cfg.code == "" then
			local txt = KF.read_file(cfg.path.code)
			if txt and txt ~= "" then
				cfg.code = txt
				print("获取的code: "..cfg.code )
			else
				
			end
		end
		
	end
	
end

--// 随机延时（单位毫秒）,用于模拟人工操作
function KF.Sleep(minTime , maxTime)
	minTime = minTime or 500
	maxTime = maxTime or 1000
	local 延时时间 = math.random(math.floor(minTime) , math.ceil(maxTime))
	print("延时时间: " .. 延时时间)
	sleep(延时时间)
end

--// 调用 PaddleOCR 识别指定区域文字（原始结果）
function KF.Paddocr(x1 , y1 , x2 , y2)
	local t1 = tickCount()
	local bitmap = LuaEngine.snapShot(x1 , y1 , x2 , y2)
	local str = PaddleOcr.detect(bitmap)
	
	if str then
		str = jsonLib.decode(str)
		print(str)
		if #str > 0 then
			return str[1].label
		else
			return false
		end
	end
	print("耗时:" .. tickCount() - t1)
	LuaEngine.releaseBmp(bitmap)
	return nil
end

local function removeSubstring(str , substring)
	local pattern = string.gsub(substring , "([%p])" , "%%%1")
	return string.gsub(str , pattern , "")
end

local function removeSpaces(str)
	return string.gsub(str , "%s" , "")
end

local function removeAll(str , substrings)
	for _ , substring in ipairs(substrings) do
		str = removeSubstring(str , substring)
	end
	return removeSpaces(str)
end

--// 多次 OCR 识别数字,去除常见符号（.,,）,返回一致结果
function KF.PD数字识别(x1 , y1 , x2 , y2)
	local 去除的字符串 = { "." , "," , "," }
	
	local results = {}
	for i = 1 , 3 do
		local str = KF.Paddocr(x1 , y1 , x2 , y2)
		str = removeAll(str , 去除的字符串)
		table.insert(results , str)
	end
	
	local firstResult = results[1]
	local allSame = true
	for i = 2 , #results do
		if results[i] ~= firstResult then
			allSame = false
			break
		end
	end
	
	if allSame then
		print("识别结果相同:" , firstResult)
		return firstResult
	else
		return nil
	end
end

--// 执行找色并点击（封装 findAndClick + 日志）
function KF.executeFindAndClick(point , clickParam)
	local found , position = KF.findAndClick(point , { shouldClick = clickParam ~= nil , clickParam = clickParam })
	if found then
		print("色点找到: " , position)
		print("色点名称: " , position.name)
	else
		print("未找到色点")
	end
end

--// 启动指定包名的应用
function KF.runApp(package_name)
	runApp(package_name)
end
--// 检查指定包名是否在前台运行
function KF.appIsRun(package_name)
	return appIsFront(package_name)
end

-- 生成范围内随机坐标（设备坐标）
local function generateRandomPoint(x1 , y1 , x2 , y2)
	if x1 > x2 or y1 > y2 then
		error("起始坐标必须小于结束坐标")
	end
	local x_s = (x2 - x1) // 2
	local y_s = (y2 - y1) // 2
	local x_r = (x1 + x_s) + math.random(x_s * - 1 , x_s)
	local y_r = (y1 + y_s) + math.random(y_s * - 1 , y_s)
	x_r = math.max(x1 , math.min(x_r , x2))
	y_r = math.max(y1 , math.min(y_r , y2))
	return x_r , y_r
end

-- 智能点击分发器（支持真坐标、范围、偏移）
local function click(x , y , clickParam , point)
	if type(clickParam) == "table" then
		if #clickParam == 2 then
			Tap(clickParam[1] , clickParam[2])
		elseif #clickParam == 0 then
			local x_r , y_r = generateRandomPoint(point[2] , point[3] , point[4] , point[5])
			Tap(x_r , y_r)
		end
	elseif type(clickParam) == "string" then
		local offsetX , offsetY = clickParam:match("([+-]?%d+),([+-]?%d+)")
		offsetX , offsetY = tonumber(offsetX) , tonumber(offsetY)
		Tap(x + offsetX , y + offsetY)
	elseif clickParam == true then
		local x_r , y_r = generateRandomPoint(point[2] , point[3] , point[4] , point[5])
		Tap(x_r , y_r)
	elseif clickParam == nil then
		return
	else
		print("未知的点击参数")
	end
end

--// 查找多点颜色,若找到可选点击（支持偏移、随机范围等点击方式）
function KF.findAndClick(point , options)
	options = options or {}
	
	print("正在查找色点:" , point[1])
	local x , y = findMultiColorT({
		point[2] , point[3] , point[4] , point[5] ,
		point[6] ,
		point[7] ,
		point[8] ,
		point[9]
	} , options.tolerance)
	if x ~= - 1 and y ~= - 1 then
		if options.shouldClick and options.clickParam ~= nil then
			click(x , y , options.clickParam , point)
		end
		return true , { x , y , name = point[1] }
	end
	
	return false , nil
end

print("初始化框架")

---------------------------------图色/HUD----------------------------------------------
KF.ID_show = nil
KF.del_id = false

--// 创建或更新悬浮窗 HUD 显示消息（如任务状态）
function KF.showMsg(msg)
	if not KF.ID_show or KF.del_id then
		KF.ID_show = createHUD()
		
	end
	if not msg or KF.del_id then
		return
	end
	showHUD(KF.ID_show , msg , 7 , "#FF00FF80" , "#FF000000" , 3 , 500 , 500 , 350 , 35 , 3 , 3 , 3 , 4)
end

--// 隐藏当前 HUD
function KF.del_hid()
	if KF.ID_show then
		hideHUD(KF.ID_show)
	end
	
end

--// 在屏幕底部居中显示 HUD（常用于提示）
function showBottomCenterHUD(text , size , bottomMargin , width , height)
	local id = KF.ID_show
	local color = "0xFFFFFFFF"
	local bg = "0x00000000"
	local pos = 8
	local x = 0
	local y = bottomMargin or 0
	showHUD(id , text , size , color , bg , pos , x , y , width , height)
	return id
end

--// 显示倒计时 HUD（用于等待类操作）
function KF.show倒计时(计时)
	for i = 1 , 计时 , 1 do
		showHUD(KF.ID_show , "关闭窗口倒计时:" .. 计时 .. "秒" , 13 , "#FF00FF80" , "#FF000000" , 0 , 0 , 0 , 260 , 100)
		计时 = 计时 - 1
		sleep(1000)
	end
end

--// 循环显示任务状态 HUD（旧版,含死循环）
function KF.show(sm)
	print("开始执行??")
	while true do
		local msg = "[LV] : " .. ( - 1 or "无")
		msg = msg .. "  [当前任务] : " .. (sm.params.task or "无")
		msg = msg .. " --> " .. (sm.params.msgs or "无")
		KF.showMsg(msg)
		sleep(1000)
	end
end

--// 单次显示任务状态 HUD（推荐使用）
function KF.show1(sm)
	local msg = "  【LV】: " .. (sm.params.lv or "无")
	msg = msg .. " 【当前任务】: " .. (sm.params.task or sm.current)..""
	msg = msg .. "  ➜  " .. (sm.params.msgs or "无")..""
	if sm.current ~= "open_game" then
		KF.showMsg(msg)
	end
	
end

--// 弹出公告式 HUD（居中大字体）
function KF.show公告(msg)
	if not KF.ID_show or KF.del_id then
		KF.ID_show = createHUD()
		
	end
	
	showHUD(KF.ID_show , msg , 20 , "#FF00FF80" , "#FF000000" , 1 , 0 , 0 , 0 , 0)
end

--// 开启屏幕截图缓存（用于后续图像识别）
function KF.ScreenCapture()
	releaseCapture();
	keepCapture()
end

--// 显示任务开始前的倒计时（非调试模式下生效）
function KF.倒计时(time)
	local socket = require("socket")
	local Rnd = math.random(1 , time)
	local r = checkIsDebug()
	if r then
		print("当前正在调试状态")
	else
		print("当前不是调试状态")
		print("开始倒计时: " .. Rnd)
		for i = Rnd , 0 , - 1 do
			showHUD(KF.ID_show , "任务开始倒计时:" .. i , 10 , "#FF00FF80" , "#FF000000" , 1 , 0 , 0 , 0 , 0)
			KF.Sleep(800 , 1800)
		end
	end
end

--// 精准滑动（底层 touchDown/Move/Up 实现）【已移除】KF.gn_精准滑动（设计坐标版）
function KF.gn_精准滑动(x1 , y1 , x2 , y2)
	touchDown(1 , x1 , y1);
	sleep(100)
	touchMoveEx(1 , x2 , y2 , 200);
	sleep(100)
	touchMoveEx(1 , x2 , y2 , 200);
	sleep(100)
	touchUp(1);
	sleep(100)
end

--// 模拟点击（带随机按压时长
function KF.Tap(x , y)
	local rd = rnd(100 , 300)
	touchDown(1 , x , y)
	sleep(rd)
	touchUp(1)
end
--// 点击上一次记录的坐标 (KF.c_x, KF.c_y)
function KF.TapE()
	local rd = rnd(100 , 300)
	touchDown(1 , KF.c_x , KF.c_y)
	sleep(rd)
	touchUp(1)
	KF.Sleep()
end
--// 长按上一次记录的坐标 (KF.c_x, KF.c_y)
function KF.TapEX()
	local rd = rnd(100 , 300)
	touchDown(1 , KF.c_x , KF.c_y)
	sleep(1000)
	touchUp(1)
	--KF.Sleep()
end

--// 单点比色（cmpColorExT）,若匹配成功可选点击
function KF.CmpColor(v , click , delay)
	local ret = cmpColorExT(v[2])
	if ret == 1 then
		local 坐标 = splitStr(v[2][1] , "|")
		local h = h or 10
		local x_r = math.tointeger(坐标[1]) + math.random(h * - 1 , h)
		local y_r = math.tointeger(坐标[2]) + math.random(h * - 1 , h)
		if click then
			local delay = delay or 800
			
			KF.Tap(x_r , y_r)
			
			sleep(delay)
		end
		KF.c_x , KF.c_y = x_r , y_r
		return ret
	end
	return nil
end

--// 单色找色（findColorT）,若找到可选点击
function KF.Mulfindcolor(par , click , delay)
	local ret , x , y = findColorT(par[2])
	if x > - 1 and y > - 1 then
		c_x = x;
		c_y = y
		if click then
			delay = delay or 1000
			local h = h or 10
			local x_r = x + math.random(h * - 1 , h)
			local y_r = y + math.random(h * - 1 , h)
			toast("◤" , x_r , y_r , 6)
			KF.Tap(x_r , y_r)
			sleep(delay)
			print("多点找色-->" .. par[1] , "点击坐标-->" .. x , y)
		else
			print("多点找色-->" .. par[1] , "坐标-->" .. x , y)
		end
		return true
	end
	return false
end
--// 多点找色（findMultiColorT）,支持随机范围点击
function KF.MulfindcolorE(par , click , delay)
	if par[3] then
		local x , y = findMultiColorT(par[3])
		if x > - 1 and y > - 1 then
			KF.c_x = x;
			KF.c_y = y
			if click then
				local delay = delay or 1000
				if #par[2] > 0 then
					local str = "随机范围点击" .. par[1]
					KF.RandrangTap(par[2][1] , par[2][2] , par[2][3] , par[2][4] , str)
				else
					local h = h or 10
					local x_r = x + math.random(h * - 1 , h)
					local y_r = y + math.random(h * - 1 , h)
					KF.Tap(x_r , y_r)
					print("找到色点->" .. par[1] .. "->" .. x .. "," .. y , "点击:" .. x_r .. "," .. y_r)
				end
				sleep(delay)
			else
				print("找到色点->" .. par[1] .. "->" .. x , y)
			end
			return true
		end
	else
		print(par .. "不存在")
	end
	return false
end

--// 图像匹配找图（findImage）,返回状态码 opcv匹配找图（设备坐标）
function KF.findImageSafe(x1 , y1 , x2 , y2 , pic_name , sim)
	local ret , x , y = - 1 , - 1 , - 1
	local sm = sim or 0.85
	ret , x , y = findImage(x1 , y1 , x2 , y2 , pic_name , sm)
	if x > - 1 and y > - 1 then
		--print("找到: "..pic_name)
		KF.c_x = x
		KF.c_y = y
		return ret
	else
		print("没有找到?")
		return - 1
	end
end

--// 判断当前屏幕是否为竖屏（rotate == 0）
function KF.屏幕是否为竖屏()
	local rotate = getDisplayRotate()
	if rotate == 0 then
		return true
	end
	return false
end

--// 多点找色（增强版,同 MulfindcolorE）
function KF.MulfindcolorEX(par , click , delay)
	if par[3] then
		local x , y = findMultiColorT(par[3])
		if x > - 1 and y > - 1 then
			KF.c_x = x;
			KF.c_y = y
			if click then
				local delay = delay or 1000
				if #par[2] > 0 then
					print("随机范围点击了")
					KF.RandrangTap(par[2][1] , par[2][2] , par[2][3] , par[2][4] , par[1])
				else
					local h = h or 10
					local x_r = x + math.random(h * - 1 , h)
					local y_r = y + math.random(h * - 1 , h)
					KF.Tap(x_r , y_r)
				end
				sleep(delay)
				print("找到色点->" .. par[1] .. "->" .. x .. "," .. y , "点击:" .. x_r .. "," .. y_r)
			else
				print("找到色点->" .. par[1] .. "->" .. x , y)
			end
			return true
		end
	else
		print(par .. "不存在")
	end
	return false
end

--// 在给定色点表中查找任意一个匹配项,返回 key
function KF.找色_界面识别(色点)
	for k , v in pairs(色点) do
		--KF.ScreenCapture()
		if KF.MulfindcolorE(v) then
			return k
		end
	end
	return "未知"
end

--// 在给定色点表中查找并点击第一个匹配项
function KF.找色_界面识别点击(色点)
	KF.ScreenCapture()
	for k , v in pairs(色点) do
		if KF.MulfindcolorE(v , true) then
			return k
		end
	end
	return nil
end

--// 在给定比色表中查找匹配项,返回 key
function KF.比色_界面识别(色点)
	for k , v in pairs(色点) do
		if KF.CmpColor(v) then
			return k
		end
	end
	return "未知"
end

--// 随机返回 true 或 false（用于概率逻辑）
function KF.随机取逻辑值()
	local iRet , sRet = pcall(function()
		local tmpnum = math.random(2) - 1
		if tmpnum == 0 then
			return true
		else
			return false
		end
	end)
	if iRet == true then
		return sRet
	else
		print(sRet);
		return ""
	end
end

--// 在指定矩形区域内随机点击
function KF.RandrangTap(a1 , a2 , a3 , a4 , a5 , a6 , a7)
	local x1 , y1 , x2 , y2 , 输出文本
	if a6 ~= nil then
		local cx , cy , tx1 , ty1 , tx2 , ty2 = a1 , a2 , a3 , a4 , a5 , a6
		x1 = cx + (tx1 - cx)
		y1 = cy + (ty1 - cy)
		x2 = cx + (tx2 - cx)
		y2 = cy + (ty2 - cy)
		print("偏移点击: " , x1 , y1 , x2 , y2)
		输出文本 = a7
	else
		x1 , y1 , x2 , y2 = a1 , a2 , a3 , a4
		输出文本 = a5
	end
	local x , y = generateRandomPoint(x1 , y1 , x2 , y2)
	KF.Tap(x , y)
	if 输出文本 then
		print(string.format("点击: %s  范围:(%d,%d) - (%d,%d) 随机点:(%d,%d)" , 输出文本 , x1 , y1 , x2 , y2 , x , y))
	end
	KF.Sleep()
end

--// 双指捏合手势（常用于地图缩放）
function KF.捏合(x1 , y1 , x2 , y2 , x3 , y3)
	touchDown(1 , x1 , y1)
	touchDown(2 , x2 , y2)
	sleep(50)
	touchMoveEx(1 , x3 , y3 , 300)
	touchMoveEx(2 , x3 , y3 , 0)
	sleep(50)
	touchUp(1)
	touchUp(2)
end

--// 执行热更新（下载新脚本并安装）
function KF.hot_update(更新版本)
	print("进入热更新")
	local ret , code
	local 安装地址 = getWorkPath() .. "/scriup.lrj"
	
	local r = checkIsDebug()
	if r then
		print("当前正在调试状态,不进行热更新")
	else
		print("当前不是调试状态,开始热更新")
		
		local 更新版本号 = string.format("%.1f" , 更新版本)
		ret , code = httpGet(cfg.update.url , 60)
		ret = jsonLib.decode(ret)
		print("更新版本号:" , 更新版本号)
		print("服务器版本: " , ret.Version)
		
		if ret.Version ~= 更新版本号 then
			print("需要更新了")
			
			showHUD(KF.ID_show , "需要更新了,准备下载" , 20 , "#FF00FF80" , "#FF000000" , 1 , 0 , 0 , 0 , 0)
			
			sleep(1000)
			
			local function 下载进度(pos)
				showHUD(KF.ID_show , "下载中:" .. pos .. "%" , 20 , "#FF00FF80" , "#FF000000" , 1 , 0 , 0 , 0 , 0)
			end
			local 下载结果 = downloadFile(ret.downloadUrl , 安装地址 , 下载进度)
			if 下载结果 == 0 then
				installLrPkg(安装地址)
				sleep(1000)
				toast("更新完成,重启脚本!!!")
				
				sleep(1000)
				restartScript()
			else
				print("下载不成功")
				setTimer(exitScript() , 2000)
			end
		else
			print("最新版本,不需要更新")
			
		end
	end
end

--// 上传本地 UI 配置到云端 API
function KF.上传云配置(配置名)
	local url = "http://home.kaifeng.ink:1234/api.php"
	local 本地配置 = getUIConfig("login.config")
	
	print(jsonLib.decode(本地配置))
	
	local ret , code = httpPost(url , "username=" .. 配置名 .. "&config=" .. 本地配置)
	if ret ~= nil then
		ret = jsonLib.decode(ret)
		toast(ret.message , 0 , 0 , 15)
	else
		toast("配置上传失败" , 0 , 0 , 15)
	end
end

--// 从云端 API 获取配置并应用到本地 UI
function KF.获取云配置(配置名 , path , ui配置名)
	local url = "http://home.kaifeng.ink:1234/api.php?"
	local ret , code = httpGet(url .. "username=" .. 配置名)
	local 卡密 = KF.read_file(path)
	
	ret = jsonLib.decode(ret)
	ret = ret.config
	if ret ~= nil then
		local 配置 = jsonLib.decode(ret)
		print(配置.page1.输入框_卡密)
		配置.page1.输入框_卡密 = 卡密
		配置 = jsonLib.encode(配置)
		print("开始配置")
		setUIConfig(ui配置名 , 配置)
		print("配置获取成功")
		toast("配置获取成功,重新载入配置" , 0 , 0 , 15)
		sleep(1000)
		restartScript()
	else
		toast("云端没有配置,请先上传配置" , 0 , 0 , 12)
	end
	print("结束")
end

--// 生成范围内随机整数（rnd 的别名）
function KF.范围随机数(min , max)
	return rnd(min , max)
end
--// 检查文件是否存在
function KF.文件是否存在(path)
	return fileExist(path)
end

--// 删除指定文件
function KF.delete_file(dirPath)
	if fileExist(dirPath) == false then
		print("文件不存在")
		return false
	end
	local res = delfile(dirPath)
	if res == true then
		print("文件已删除")
		return true
	else
		print("文件未删除")
		return false
	end
end

--// 生成背包格子坐标集合（行列布局）
function KF.bag_iter(行数 , 列数 , 格子宽 , 格子高 , 横向间距 , 纵向间距 , 起始x , 起始y)
	--[===[local 背包格子 = KF.bag_iter(行数 , 列数 , 格子宽 , 格子高 , 横向间距 , 纵向间距 , 起始x , 起始y)
	for _ , 格子 in ipairs(背包格子) do
	print(string.format(
	"格子(%d, %d):x1=%d, y1=%d, x2=%d, y2=%d" ,
	格子.行 , 格子.列 , 格子.x1 , 格子.y1 , 格子.x2 , 格子.y2
	))
	end]===]
	
	local 格子集 = {}
	for 行 = 1 , 行数 do
		for 列 = 1 , 列数 do
			local x1 = 起始x + (列 - 1) * (格子宽 + 横向间距)
			local y1 = 起始y + (行 - 1) * (格子高 + 纵向间距)
			local x2 = x1 + 格子宽
			local y2 = y1 + 格子高
			table.insert(格子集 , { 行 = 行 , 列 = 列 , x1 = x1 , y1 = y1 , x2 = x2 , y2 = y2 })
		end
	end
	return 格子集
end

--// 写入字符串到文件
function KF.write_file(path , content)
	if path ~= "" and path ~= nil then
		local file = io.open(path , "w+")
		if file == nil then
			print("open file writetest.txt fail")
		else
			file:write(content)
			file:close()
		end
	else
		print("写入文件路径错误或没有写入内容")
	end
end
--// 读取文件全部内容
function KF.read_file(path)
	if fileExist(path) == true then
		local file = io.open(path , "r")
		if file == nil then
			print("open file readtest.txt fail")
			return false
		else
			local readall = file:read("*a")
			file:close()
			return readall
		end
	else
		print("文件不存在")
		return false
	end
end

--// 检查设备分辨率和 DPI 是否为 720x1280 / 320
function KF.check_size_dpi()
	local w , h , d = KF.get_size_dpi()
	local expected_w = 720
	local expected_h = 1280
	local expected_d = 320
	if w ~= expected_w or h ~= expected_h or d ~= expected_d then
		toast("屏幕分辨率或DPI不对,请修改屏幕分辨率为 720x1280 dpi 320" , 0 , 0 , 12)
		sleep(3000)
		exitScript()
	end
end

--// 获取当前屏幕宽高和 DPI
function KF.get_size_dpi()
	local w , h = getDisplaySize()
	local d = getDisplayDpi()
	local rotate
	
	print(w , h , d)
	return w , h , d
end

-- 随机名字
local surnames = {
	"김" , "이" , "박" , "최" , "정" , "강" , "조" , "윤" , "장" , "임" ,
	"오" , "한" , "신" , "서" , "권" , "황" , "안" , "송" , "류" , "홍" ,
	"전" , "고" , "문" , "손" , "배" , "백" , "허" , "유" , "남" , "심" ,
	"노" , "하" , "곽" , "성" , "차" , "주" , "우" , "구" , "민" , "진"
}
local male_syllables = {
	"민" , "준" , "우" , "현" , "석" , "재" , "훈" , "수" , "영" , "호" ,
	"진" , "태" , "성" , "범" , "혁" , "원" , "용" , "상" , "기" , "철" ,
	"동" , "건" , "胜" , "형" , "도" , "完" , "택" , "필" , "日" , "名" ,
	"병" , "찬" , "환" , "식" , "세"
}
local female_syllables = {
	"서" , "지" , "윤" , "수" , "민" , "아" , "은" , "혜" , "주" , "연" ,
	"슬" , "경" , "희" , "진" , "예" , "라" , "미" , "나" , "솔" , "채" ,
	"영" , "정" , "현" , "선" , "림" , "령" , "애"
}
local english_firstnames_male = {
	"James" , "John" , "Robert" , "Michael" , "William" , "David" , "Richard" , "Joseph" , "Thomas" , "Charles" ,
	"Daniel" , "Matthew" , "Anthony" , "Mark" , "Donald" , "Steven" , "Paul" , "Andrew" , "Joshua" , "Kevin" ,
	"Brian" , "George" , "Edward" , "Ronald" , "Timothy" , "Jason" , "Jeffrey" , "Ryan" , "Jacob" , "Gary"
}
local english_firstnames_female = {
	"Mary" , "Jennifer" , "Linda" , "Patricia" , "Elizabeth" , "Susan" , "Jessica" , "Sarah" , "Karen" , "Nancy" ,
	"Margaret" , "Lisa" , "Betty" , "Dorothy" , "Sandra" , "Ashley" , "Kimberly" , "Donna" , "Emily" , "Michelle" ,
	"Angela" , "Melissa" , "Deborah" , "Stephanie" , "Rebecca" , "Laura" , "Sharon" , "Cynthia" , "Amy" , "Anna"
}
local english_lastnames = {
	"Kim" , "Lee" , "Park" , "Choi" , "Jung" , "Kang" , "Cho" , "Yoon" , "Chang" , "Lim" ,
	"Han" , "Shin" , "Seo" , "Kwon" , "Hwang" , "Ahn" , "Song" , "Ryu" , "Hong" , "Jeon" ,
	"Go" , "Moon" , "Son" , "Bae" , "Baek" , "Heo" , "Yu" , "Nam" , "Sim" , "No" ,
	"Ha" , "Gwak" , "Sung" , "Cha" , "Ju" , "Woo" , "Koo" , "Min" , "Jin"
}

--// 生成随机韩/英文用户名（兼容多种格式）
function KF.rnd_name()
	local gender = math.random(2) == 1 and "male" or "female"
	local style = math.random(1 , 4)
	local name = ""
	if style == 1 then
		local surname = surnames[math.random(#surnames)]
		local syllables = gender == "male" and male_syllables or female_syllables
		local given = syllables[math.random(#syllables)]
		if math.random() < 0.7 then
			local name2
			repeat name2 = syllables[math.random(#syllables)] until name2 ~= given
			given = given .. name2
		end
		name = surname .. given
	elseif style == 2 then
		local firstnames = gender == "male" and english_firstnames_male or english_firstnames_female
		local firstname = firstnames[math.random(#firstnames)]
		local lastname = english_lastnames[math.random(#english_lastnames)]
		name = firstname .. lastname
	elseif style == 3 then
		local firstnames = gender == "male" and english_firstnames_male or english_firstnames_female
		local firstname = firstnames[math.random(#firstnames)]
		local lastname = english_lastnames[math.random(#english_lastnames)]
		local idstyle = math.random(1 , 4)
		if idstyle == 1 then
			name = firstname .. math.random(10 , 99)
		elseif idstyle == 2 then
			name = firstname .. lastname
		elseif idstyle == 3 then
			name = lastname .. firstname .. string.char(math.random(65 , 90))
		elseif idstyle == 4 then
			name = firstname
		end
	elseif style == 4 then
		local firstnames = gender == "male" and english_firstnames_male or english_firstnames_female
		local firstname = firstnames[math.random(#firstnames)]
		local lastname = english_lastnames[math.random(#english_lastnames)]
		name = firstname .. lastname
	end
	if #name > 12 then
		name = string.sub(name , 1 , 12)
	end
	return name
end

--// 检测系统是否正在使用 VPN（通过 dumpsys connectivity）
function KF.vpn_isrun()
	local result = exec("dumpsys connectivity")
	local in_current_network_agent = false
	local agent_lines = {}
	for line in string.gmatch(result , "[^\r\n]+") do
		if line:find("^%s*NetworkAgentInfo{") then
			agent_lines = { line }
			in_current_network_agent = true
		elseif in_current_network_agent then
			if line:match("^%s*$") or line:match("^%S") then
				local agent_block = table.concat(agent_lines , "\n")
				if agent_block:find("Transports: VPN") or
					agent_block:find("IS_VPN") or
					agent_block:find("InterfaceName: tun0") or
					agent_block:find("VPN CONNECTED")
					then
					return true
				end
				in_current_network_agent = false
			else
				table.insert(agent_lines , line)
			end
		end
	end
	if in_current_network_agent then
		local agent_block = table.concat(agent_lines , "\n")
		if agent_block:find("Transports: VPN") or
			agent_block:find("IS_VPN") or
			agent_block:find("InterfaceName: tun0") or
			agent_block:find("VPN CONNECTED")
			then
			return true
		end
	end
	return false
end

--// 设置定时重启脚本（指定小时 + 随机分钟）
function KF.set_restart_timer(定时时间)
	local function callback()
		print("定时执行")
		cfg.save = true
		sleep(1000)
		restartScript()
	end
	if tonumber(定时时间) and tonumber(定时时间) <= 24 then
		定时时间 = tonumber(定时时间)
	else
		定时时间 = 8
	end
	local time_rnd = rnd(0 , 5)
	print(time_rnd)
	setTimer(callback , KF.msUntil(定时时间 , time_rnd , 0))
end

--// 判断某操作是否在指定间隔内已执行过（防重复）
function KF.判断间隔(context , name , 间隔时间)
	context.characterId = context.characterId or {}
	local currentTime = os.time()
	local lastTime = context.characterId[name]
	if not lastTime then
		context.characterId[name] = currentTime
		return false
	end
	local interval = currentTime - lastTime
	context.characterId[name] = currentTime
	return (interval <= 间隔时间)
end

--// 清空输入框内容（模拟删除键 + 退格键）
function KF.delete_iput()
	for i = 1 , 30 do
		imeLib.deleteChar();
		sleep(10)
	end
	for i = 1 , 30 do
		keyPress(112);
		sleep(10)
	end
end

--计算离设定时间的秒数
--参数1 小时
--参数2 分钟
--参数3 秒数
--// 计算距离指定时间（时:分:秒）的毫秒数（用于 setTimer）
function KF.msUntil(targetHour , targetMin , targetSec)
	local socket = require "socket"
	targetSec = targetSec or 0
	local now = os.date("*t")
	local now_time = socket.gettime()
	local target = {
		year = now.year , month = now.month , day = now.day ,
		hour = targetHour , min = targetMin , sec = targetSec
	}
	local target_time = os.time(target)
	if target_time <= math.floor(now_time) then
		local tomorrow = os.date("*t" , os.time() + 86400)
		target.year = tomorrow.year;
		target.month = tomorrow.month;
		target.day = tomorrow.day
		target_time = os.time(target)
	end
	return math.floor((target_time - now_time) * 1000)
end

--// 基于上下文实现定时触发（类似 throttle）
function KF.set_timer(context , name , interval , immediate)----上下文对象, 计时器名称, 时间间隔,是否立即执行
	context._timers = context._timers or {}
	local now = os.time()
	local last = context._timers[name]
	if last == nil then
		context._timers[name] = now
		if immediate then
			return true
		else
			return false
		end
	end
	if now - last >= interval then
		context._timers[name] = now
		return true
	end
	return false
end

--// 设置 MQTT 插件回调函数（处理 code、任务更新、重启等指令）
function KF.set_mq_callback()
	local function 回调函数(e , arg)
		if e == 1 then
			print("收到code: " .. arg)
			cfg.code = arg
		elseif e == 66 then
			print("收到任务配置更新了")
			KF.mq获取任务配置()
		elseif e == 101 then
			print("需要到桌面了")
			keyPress("home")
		elseif e == 369 then
			print("需要删除了")
			local ret = KF.delete_file(cfg.path.task_save)
			print("删除结果" , ret)
			cfg.save = true
			
			print("路径" , cfg.path.task_save)
			local function 重启脚本()
				restartScript()
			end
			setTimer(重启脚本 , 1000)
			
		elseif e == 368 then
			print("需要重启脚本了 ")
			local function callback()
				print("定时执行");
				restartScript()
			end
			setTimer(callback , 1000)
		elseif e == 309 then
			print("收到更新脚本事件了")
			toast("脚本更新了,重启脚本" , 0 , 0 , 12)
			sleep(3000)
			restartScript()
		elseif e == 310 then
			print("需要关闭悬浮窗了")
			toast("收到中控关闭悬浮窗" , 0 , 0 , 20)
			sleep(2000)
			
			showControlBar(cfg.show)
			cfg.show = not cfg.show
			print("关闭" , cfg.show)
		end
	end
	setPluginEventCallBack(回调函数)
end

--// 判断文件是否超过 24 小时未修改
function KF.is_file_modified_over_a_day_ago(filepath)
	local attributes = lfs and lfs.attributes and lfs.attributes(filepath)
	if not attributes then
		return false , "无法获取文件属性或文件不存在。"
	end
	local modification_time = attributes.modification
	local current_time = os.time()
	local difference = os.difftime(current_time , modification_time)
	local one_day_in_seconds = 24 * 60 * 60
	if difference > one_day_in_seconds then
		return true , nil
	else
		return false , nil
	end
end

--// 下载并加载 AOCR 插件（需 license）
function KF.ocr_init(code)
	import('java.io.File')
	import('java.lang.*')
	import('java.util.Arrays')
	import('android.content.Context')
	import('android.hardware.Sensor')
	import('android.hardware.SensorEvent')
	import('android.hardware.SensorEventListener')
	import('android.hardware.SensorManager')
	import('com.nx.assist.lua.LuaEngine')
	
	local path = getSdPath() .. "/Aocr02.apk"
	local url = "https://10872.kstore.space/Aocr02.apk"--这里替换成你们的下载url
	local a = url
	local function 下载进度(pos)
		showHUD(KF.ID_show , "插件文件不存在(如果下载很慢,请关闭vpn后重试)-下载中:" .. pos .. "%" , 13 , "#FF00FF80" , "#FF000000" , 1 , 0 , 0 , 0 , 0)
	end
	
	while true do
		local ret = fileSize(path)
		print(ret)
		if ret == 38666980 then
			print("文件大小正确")
			break
		else
			print("文件大小不正确")
			if fileExist(path) then
				delfile(path)
			end
			if fileExist(path) == false then
				toast("没有文件,开始下载" , 360 , 640 , 15)
				print("开始下载ocr文件")
				local ret = downloadFile(a , path , 下载进度)
				print(ret)
				if ret == - 1 then
					print("切换下载链接")
					a = url
				end
				print('下载完毕')
			end
		end
		sleep(1000)
	end
	local function 停止脚本(msg)
		print(msg)
		toast(msg , 0 , 0 , 12)
		sleep(2000)
		exitScript()
	end
	
	local loader = LuaEngine.loadApk(path)
	if loader == nil then
		停止脚本("ocr插件加载失败,停止脚本")
	else
		print("加载成功")
	end
	
	local OCR = loader.loadClass("com.tomato.ocr.lr.OCRApi")
	ocr6 = OCR.init(LuaEngine.getContext())
	
	local remark = ""
	local flag = ocr6.setLicense(code , remark)
	ocr6.setDetBoxType("rect")
	ocr6.setDetUnclipRatio(1.9)
	ocr6.setRecScoreThreshold(0.3)
	ocr6.setRunMode("slow")
	print("插件加载成功")
end

--// 字符串分割（通用）
function KF.split(str , sep)
	local result = {}
	local n = 1
	local sep_len = #sep
	while true do
		local i , j = string.find(str , sep , n , true)
		if not i then
			table.insert(result , string.sub(str , n))
			break
		end
		table.insert(result , string.sub(str , n , i - 1))
		n = j + 1
	end
	return result
end

-- 简易 splitStr（给 KF.CmpColor 用）
function splitStr(str , sep)
	local t , n = {} , 1
	local sep_len = #sep
	while true do
		local i , j = string.find(str , sep , n , true)
		if not i then
			table.insert(t , string.sub(str , n));
			break
		end
		table.insert(t , string.sub(str , n , i - 1));
		n = j + 1
	end
	return t
end

-- ========== 识别前常用设置（不依赖 Mapper） ==========
local function _recycleBmp(bmp)
	if bmp ~= nil and (bmp.isRecycled == nil or not bmp.isRecycled()) then
		pcall(function()
			bmp.recycle()
		end)
	end
end

local function _snap(x1 , y1 , x2 , y2)
	-- 规范化坐标（确保左上 <= 右下）
	if x1 > x2 then x1 , x2 = x2 , x1 end
	if y1 > y2 then y1 , y2 = y2 , y1 end
	return LuaEngine.snapShot(x1 , y1 , x2 , y2) , x1 , y1
end

local function _sleep(ms)
	if ms and ms > 0 then sleep(ms) end
end

-- 票选:多数票；若无多数票,数字取中位数,字符串取最长（或首次）
local function _vote_numbers(arr)
	if #arr == 0 then return nil end
	local count = {}
	for _ , v in ipairs(arr) do count[v] = (count[v] or 0) + 1 end
	local best_v , best_c = nil , 0
	for v , c in pairs(count) do if c > best_c then best_v , best_c = v , c end end
	if best_c > (#arr / 2) then return best_v end
	table.sort(arr , function(a , b) return a < b end)
	local mid = math.floor((#arr + 1) / 2)
	return arr[mid]
end

local function _vote_strings(arr)
	if #arr == 0 then return "" end
	local count = {}
	for _ , s in ipairs(arr) do count[s] = (count[s] or 0) + 1 end
	local best_s , best_c = "" , 0
	for s , c in pairs(count) do if c > best_c then best_s , best_c = s , c end end
	if best_c > (#arr / 2) then return best_s end
	table.sort(arr , function(a , b) return #a > #b end)
	return arr[1] or ""
end

local function _set_common(recType , returnType)
	if recType then ocr6.setRecType(recType) end
	if returnType then ocr6.setReturnType(returnType) end
	ocr6.setRunMode("slow")
end

-- ========== OCR 原版（设备坐标） ==========
--// 数字区域 OCR 识别（AOCR,ch-3.0 模型）
function KF.Aocr_num(x1 , y1 , x2 , y2)
	_set_common("ch-3.0" , "num")
	local img; img , x1 , y1 = _snap(x1 , y1 , x2 , y2)
	local out = ocr6.ocrBitmap(img , 3)
	_recycleBmp(img)
	if out and out ~= "" then
		local n = tonumber(out)
		return n or - 1
	end
	return - 1
end
--// 数字区域 OCR 识别（AOCR,number 模型,自定义白名单）
function KF.Aocr_numEX(x1 , y1 , x2 , y2)
	_set_common("number" , ".￥1234567890")
	local img; img , x1 , y1 = _snap(x1 , y1 , x2 , y2)
	local out = ocr6.ocrBitmap(img , 3)
	_recycleBmp(img)
	if out and out ~= "" then
		local n = tonumber(out)
		return n or - 1
	end
	return - 1
end
--// 中文文本 OCR 识别（AOCR）
function KF.Aocr_str_cht(x1 , y1 , x2 , y2)
	_set_common("ch-3.0" , "text")
	local img; img , x1 , y1 = _snap(x1 , y1 , x2 , y2)
	local out = ocr6.ocrBitmap(img , 3)
	_recycleBmp(img)
	return out or ""
end
--// OCR 识别后查找指定文本的坐标（用于点击）
function KF.Aocr_fid_str(x1 , y1 , x2 , y2 , target_text)
	_set_common("ch-3.0" , "text")
	local img; img , x1 , y1 = _snap(x1 , y1 , x2 , y2)
	pcall(function() ocr6.ocrBitmap(img , 3) end)
	_recycleBmp(img)
	local pt_json = ocr6.findTapPoint(target_text or "")
	if pt_json and pt_json ~= "" then
		local p = jsonLib.decode(pt_json)
		if type(p) == "table" and p[1] and p[2] then
			return p[1] + x1 , p[2] + y1
		end
	end
	return - 1 , - 1
end

-- ========== 重试 / 投票（原版） ==========
function KF.Aocr_num_retry1(x1 , y1 , x2 , y2 , opts)
	opts = opts or {}
	local tries = tonumber(opts.tries or 3)
	local sleep_ms = tonumber(opts.sleep_ms or 50)
	local use_ex = opts.use_ex
	local wl = opts.whitelist or ".￥1234567890"
	if use_ex then _set_common("number" , wl) else _set_common("ch-3.0" , "num") end
	local results = {}
	local img; img , x1 , y1 = _snap(x1 , y1 , x2 , y2)
	for i = 1 , tries do
		local n
		local out = ocr6.ocrBitmap(img , 3)
		print("识别的数字为" .. (out or ""))
		if out and out ~= "" then n = tonumber(out) end
		if n ~= nil then table.insert(results , n) end
		_sleep(sleep_ms)
	end
	_recycleBmp(img)
	if #results == 0 then return - 1 end
	return _vote_numbers(results) or - 1
end

-- ========== 重试 / 投票（无清洗版,支持重拍与早停） ==========
--// 带重试、投票、早停、重拍的数字 OCR（推荐）
function KF.Aocr_num_retry(x1 , y1 , x2 , y2 , opts)
	opts = opts or {}
	local tries = tonumber(opts.tries) or 5
	local sleep_ms = tonumber(opts.sleep_ms) or 60
	local resnap = (opts.resnap ~= false) -- 默认每次重拍,传 false 关闭
	local stop_on_consensus = (opts.stop_on_consensus ~= false) -- 达到多数共识就早停
	local fail_value = (opts.fail_value ~= nil) and opts.fail_value or - 1
	local use_ex = opts.use_ex
	local allow_decimal = (opts.allow_decimal ~= false) -- 默认允许小数
	local wl = allow_decimal and "0123456789.-" or "0123456789-"
	
	-- 只设置一次识别配置
	if use_ex then _set_common("number" , wl) else _set_common("ch-3.0" , "num") end
	
	local results , counts = {} , {}
	
	-- 计票并判断是否已达多数
	local function vote_and_check(n)
		local k = tostring(n) -- key 用字符串,避免浮点 table 键坑
		counts[k] = (counts[k] or 0) + 1
		results[#results + 1] = n
		-- 简单多数:超过一半即可
		if counts[k] > tries / 2 then
			return n , true
		end
		return nil , false
	end
	
	local img = nil
	if not resnap then
		-- 只取第一返回值 img,不覆盖传入坐标
		img = _snap(x1 , y1 , x2 , y2)
	end
	
	for i = 1 , tries do
		if resnap then
			if img then _recycleBmp(img) end
			img = _snap(x1 , y1 , x2 , y2)
		end
		
		local out = ocr6.ocrBitmap(img , 3)
		print(("识别结果[%d]: %s"):format(i , tostring(out or "")))
		
		-- 模型保证“只返回数字”,这里直接 tonumber
		local n = out and tonumber(out) or nil
		if n ~= nil then
			local winner , done = vote_and_check(n)
			if done and stop_on_consensus then
				break
			end
		end
		
		if i < tries then _sleep(sleep_ms) end
	end
	
	if img then _recycleBmp(img) end
	
	if #results == 0 then return fail_value end
	return _vote_numbers(results) or fail_value
end
--// 带重试的 EX 版数字 OCR
function KF.Aocr_numEX_retry(x1 , y1 , x2 , y2 , opts)
	opts = opts or {}
	opts.use_ex = true
	return KF.Aocr_num_retry(x1 , y1 , x2 , y2 , opts)
end
--// 带重试的中文文本 OCR
function KF.Aocr_str_cht_retry(x1 , y1 , x2 , y2 , opts)
	opts = opts or {}
	local tries = tonumber(opts.tries or 3)
	local sleep_ms = tonumber(opts.sleep_ms or 120)
	local results = {}
	for i = 1 , tries do
		local s = KF.Aocr_str_cht(x1 , y1 , x2 , y2)
		if s and s ~= "" then table.insert(results , s) end
		_sleep(sleep_ms)
	end
	if #results == 0 then return "" end
	return _vote_strings(results)
end
--// 带重试的文本坐标查找（聚类投票）
function KF.Aocr_fid_str_retry1(x1 , y1 , x2 , y2 , target_text , opts)
	opts = opts or {}
	local tries = tonumber(opts.tries or 5)
	local sleep_ms = tonumber(opts.sleep_ms or 120)
	local tol = tonumber(opts.tol or 6)
	local pts = {}
	for i = 1 , tries do
		local px , py = KF.Aocr_fid_str(x1 , y1 , x2 , y2 , target_text)
		if px and py and px >= 0 and py >= 0 then table.insert(pts , { px , py }) end
		_sleep(sleep_ms)
	end
	if #pts == 0 then return - 1 , - 1 end
	-- 简单聚类投票
	local function _vote_points(points , tol)
		tol = tol or 6
		if #points == 0 then return - 1 , - 1 end
		local clusters = {}
		for _ , p in ipairs(points) do
			local px , py = p[1] , p[2]
			local found = false
			for _ , c in ipairs(clusters) do
				local cx , cy , cnt = c.x , c.y , c.n
				if (px - cx) ^ 2 + (py - cy) ^ 2 <= tol * tol then
					c.x = (cx * cnt + px) / (cnt + 1)
					c.y = (cy * cnt + py) / (cnt + 1)
					c.n = cnt + 1
					found = true
					break
				end
			end
			if not found then table.insert(clusters , { x = px , y = py , n = 1 }) end
		end
		table.sort(clusters , function(a , b) return a.n > b.n end)
		local best = clusters[1]
		if not best then return - 1 , - 1 end
		return math.floor(best.x + 0.5) , math.floor(best.y + 0.5)
	end
	return _vote_points(pts , tol)
end

-- ========== 纯无 tol 版（精确坐标投票 + 中位数兜底） ==========
--// 带重试的文本坐标查找（精确坐标投票 + 中位数兜底）
function KF.Aocr_fid_str_retry(x1 , y1 , x2 , y2 , target_text , opts)
	opts = opts or {}
	local tries = math.max(1 , tonumber(opts.tries) or 5)
	local sleep_ms = tonumber(opts.sleep_ms) or 70
	local min_votes = tonumber(opts.min_votes) or 2 -- 少于这个票数视为无共识
	local early_stop = (opts.stop_on_consensus ~= false)
	local median_fb = (opts.median_fallback ~= false) -- 没有多数时用中位数兜底
	
	local counts , points = {} , {}
	local xs , ys = {} , {}
	
	local function key(x , y) return x .. "," .. y end
	
	for i = 1 , tries do
		local px , py = KF.Aocr_fid_str(x1 , y1 , x2 , y2 , target_text)
		if px and py and px >= 0 and py >= 0 then
			local k = key(px , py)
			counts[k] = (counts[k] or 0) + 1
			if not points[k] then points[k] = { x = px , y = py } end
			xs[#xs + 1] , ys[#ys + 1] = px , py
			
			if early_stop and counts[k] > tries / 2 then
				return px , py
			end
		end
		if i < tries then _sleep(sleep_ms) end
	end
	
	-- 选票最多的精确坐标
	local best_k , best_n = nil , 0
	for k , n in pairs(counts) do
		if n > best_n then best_n , best_k = n , k end
	end
	if best_k and best_n >= min_votes then
		local p = points[best_k]
		return p.x , p.y
	end
	
	-- 没有多数:可选中位数兜底（不引入 tol）
	if median_fb and #xs > 0 then
		table.sort(xs); table.sort(ys)
		local mid = math.floor((#xs + 1) / 2)
		return xs[mid] , ys[mid]
	end
	
	return - 1 , - 1
end

--// 根据上一次点击坐标 (KF.c_x, KF.c_y) 计算相对偏移坐标-- 获取偏移（基于最近一次命中 KF.c_x/KF.c_y）
function KF.get_offset(...)
	local n = select('#' , ...)
	local rx = select(n - 1 , ...) or KF._ref_x or KF.c_x
	local ry = select(n , ...) or KF._ref_y or KF.c_y
	
	if n == 6 then
		-- 矩形:(x1,y1,x2,y2, [ref_cx,ref_cy])
		local x1 , y1 , x2 , y2 = select(1 , ...)
		local dx1 , dy1 = x1 - rx , y1 - ry
		local dx2 , dy2 = x2 - rx , y2 - ry
		if dx1 > dx2 then dx1 , dx2 = dx2 , dx1 end
		if dy1 > dy2 then dy1 , dy2 = dy2 , dy1 end
		return KF.c_x + dx1 , KF.c_y + dy1 , KF.c_x + dx2 , KF.c_y + dy2
	elseif n == 4 then
		-- 点:(x,y, [ref_cx,ref_cy])
		print("返回两个")
		local x , y = select(1 , ...)
		local dx , dy = x - rx , y - ry
		return KF.c_x + dx , KF.c_y + dy
	else
		error("get_offset: 参数应为 (x,y[,ref_cx,ref_cy]) 或 (x1,y1,x2,y2[,ref_cx,ref_cy])")
	end
end

-- 把 {"a.png","b.png"} 或 "a.png|b.png" 统一成管道串
local function _pipePics(pics)
	if type(pics) == "table" then return table.concat(pics , "|") end
	return tostring(pics or "")
end

-- 分割管道串,便于回填匹配到的文件名
local function _splitPipe(pipe)
	local arr = {}
	for seg in tostring(pipe):gmatch("[^|]+") do table.insert(arr , seg) end
	return arr
end
--// 批量图像查找（支持多图、多相似度、自动点击）-- 无映射 & 无兜底 & 直接 tap 版
function KF.findImageBatchD(specs , opts)
	opts = opts or {}
	local defaultSims = opts.sims or {0.88 , 0.85}
	local verbose = (opts.verbose ~= false)
	local DW , DH = 1280 , 720
	
	local function resolveClick(clickSpec , hx , hy)
		if type(clickSpec) == "table" and tonumber(clickSpec[1]) and tonumber(clickSpec[2]) then
			return math.floor(clickSpec[1] + 0.5) , math.floor(clickSpec[2] + 0.5)
		end
		return hx , hy -- 空表或无效 -> 回落到命中坐标
	end
	
	for i , sp in ipairs(specs or {}) do
		local rect = sp.rect or {0 , 0 , DW , DH}
		local x1d , y1d , x2d , y2d = rect[1] , rect[2] , rect[3] , rect[4]
		local pipe = _pipePics(sp.pics)
		local sims = sp.sims or defaultSims
		local pipeArr = _splitPipe(pipe)
		
		for _ , sim in ipairs(sims) do
			local ret , x , y = findImage(x1d , y1d , x2d , y2d , pipe , sim)
			if ret and ret > - 1 and x and y and x >= 0 and y >= 0 then
				KF.c_x , KF.c_y = x , y
				local picName = pipeArr[ret] or pipeArr[1] or ""
				local hit = {
					x = x , y = y , tag = sp.tag , sim = sim ,
					spec_i = i , which = ret , pic = picName , method = "设备坐标" ,
					tapped = false
				}
				
				if verbose then
					print(string.format(
					"[图像][命中] 标签=%s | 方法=%s | 相似度=%.2f | 索引=%d | 图片=%s | 设备矩形=(%d,%d,%d,%d) | 坐标=(%d,%d)" ,
					tostring(sp.tag or "-") , hit.method , sim , ret , picName , x1d , y1d , x2d , y2d , x , y
					))
				end
				
				local needTap = (sp.auto_tap == true) or (sp.auto_tap == nil and opts.auto_tap == true)
				if needTap then
					local tx , ty = resolveClick(sp.click or opts.click , hit.x , hit.y)
					tap(tx , ty) -- 直接调用懒人API的 tap()
					hit.tapped , hit.tap_x , hit.tap_y = true , tx , ty
					if verbose then
						print(string.format("[图像][点击] 点击坐标=(%d,%d)" , tx , ty))
					end
				end
				
				if type(opts.on_hit) == "function" then pcall(opts.on_hit , hit) end
				return hit
			end
		end
	end
	
	if opts.log_miss then
		print("[图像] 本轮批量查找:未命中")
	end
	return nil
end
--// findImageBatchD 的别名（用于 pop-up 场景）
function KF.fid_pic_pop(specs , opts)
	return KF.findImageBatchD(specs , opts)
end

return KF
