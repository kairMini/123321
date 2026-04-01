local UI = {}

function UI.set()
	local isUi = true
	local path = getSdPath().."/lazy-qn.txt"
	function onClick()
		ui.saveProfile(path)
		isUi = false
	end
	local w , h , 显示宽度
	w , h = getDisplaySize()
	显示宽度 = w - 40
	
	ui.newLayout("cloud" , 显示宽度)
	ui.setTitleText("cloud" , "云控")
	--ui.setTitleBackground("cloud" , "#ff0055ff")
	--ui.setTextColor("cloud" , "#ffffffff")
	ui.setTextSize("cloud" , 100)
	--ui.addLine("cloud","lineId1",-1,10)
	ui.addTextView("cloud" , "tvId" , " 云控密钥:" , 100)
	ui.setTextSize("tvId" , 15)
	ui.addEditText("cloud" , "密钥" , "" , 显示宽度)
	ui.newRow("cloud" , "row1")
	ui.addTextView("cloud" , "devt" , " 设 备 名:")
	ui.setTextSize("devt" , 15)
	ui.addEditText("cloud" , "设备名" , "" , 显示宽度)
	ui.newRow("cloud" , "row1")
	ui.addButton("cloud" , "btn2" , "保存" , - 1 , 60)
	ui.setOnClick("btn2" , "onClick()")
	
	ui.show("cloud" , false)
	ui.loadProfile(path)
	local i = 0
	local time = 120
	while isUi do
		
		i = i + 1
		if i >= time then
			break
		end
		sleep(1000)
		toast("UI倒计时"..time - i.."秒")
	end
	local ret = ui.getData()
	ui.dismiss("cloud")
	print(ret)
	print("开始喽")
	return ret
	
end

return UI
