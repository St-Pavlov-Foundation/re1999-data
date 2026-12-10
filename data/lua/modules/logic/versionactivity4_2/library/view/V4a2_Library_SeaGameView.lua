-- chunkname: @modules/logic/versionactivity4_2/library/view/V4a2_Library_SeaGameView.lua

module("modules.logic.versionactivity4_2.library.view.V4a2_Library_SeaGameView", package.seeall)

local V4a2_Library_SeaGameView = class("V4a2_Library_SeaGameView", BaseView)

function V4a2_Library_SeaGameView:onInitView()
	self._goscene = gohelper.findChild(self.viewGO, "root/#go_scene")
	self._goevent1 = gohelper.findChild(self.viewGO, "root/#go_scene/#go_event1")
	self._goevent2 = gohelper.findChild(self.viewGO, "root/#go_scene/#go_event2")
	self._goredmask = gohelper.findChild(self.viewGO, "root/#go_redmask")
	self._gobar = gohelper.findChild(self.viewGO, "root/#go_bar")
	self._goarrow = gohelper.findChild(self.viewGO, "root/#go_bar/#go_arrow")
	self._gotip = gohelper.findChild(self.viewGO, "root/#go_tip")
	self._txttip = gohelper.findChildText(self.viewGO, "root/#go_tip/txt")
	self._txtlevelname = gohelper.findChildText(self.viewGO, "root/iconbg/#txt_levelname")
	self._gotime = gohelper.findChild(self.viewGO, "root/#go_time")
	self._imagetime = gohelper.findChildImage(self.viewGO, "root/#go_time/#image_time")
	self._txttime = gohelper.findChildText(self.viewGO, "root/#go_time/#txt_time")
	self._gocountdown = gohelper.findChild(self.viewGO, "root/#go_countdown")
	self._gouimask = gohelper.findChild(self.viewGO, "uiblurmask")
	self._golefttop = gohelper.findChild(self.viewGO, "root/#go_lefttop")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_Library_SeaGameView:addEvents()
	return
end

function V4a2_Library_SeaGameView:removeEvents()
	return
end

local OperationDir = {
	Right = 2,
	Left = 1,
	None = 0
}
local BtnAni = {
	close2 = "close2",
	open2 = "open2",
	close1 = "close1",
	open1 = "open1"
}
local GuideId = 42501
local NotPauseGuideStep = {
	7,
	8,
	10
}

function V4a2_Library_SeaGameView:_clickDownCallback(type)
	local param = self._dirParams[type]

	if not param then
		return
	end

	self._curOperationDir = param.dir

	if self:_isGuideStep(9) and self._curOperationDir == 1 then
		GuideController.instance:finishStep(GuideId, 9)
	end
end

function V4a2_Library_SeaGameView:_isGuideStep(step)
	if GuideModel.instance:isGuideRunning(GuideId) then
		local guideMO = GuideModel.instance:getById(GuideId)

		if guideMO and guideMO.currStepId == step then
			return true
		end
	end
end

function V4a2_Library_SeaGameView:_clickUpCallback(type)
	local param = self._dirParams[type]

	if not param then
		return
	end

	if self._curOperationDir == param.dir then
		self._curOperationDir = nil
	end
end

function V4a2_Library_SeaGameView:_editableAddEvents()
	self:addEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnQuitGame, self._onQuitGame, self)
	self:addEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnResetGame, self._onResetGame, self)
	self:addEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnContinue, self._onContinue, self)
	self:addEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.onEnterGame, self._onEnterGame, self)
	self:addEventCb(ViewMgr.instance, ViewEvent.OnOpenViewFinish, self._onOpenViewFinish, self)
	self:addEventCb(ActivityController.instance, ActivityEvent.RefreshActivityState, self._onRefreshActivity, self)
end

function V4a2_Library_SeaGameView:_editableRemoveEvents()
	self:removeEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnQuitGame, self._onQuitGame, self)
	self:removeEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnResetGame, self._onResetGame, self)
	self:removeEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.OnContinue, self._onContinue, self)
	self:removeEventCb(ViewMgr.instance, ViewEvent.OnOpenViewFinish, self._onOpenViewFinish, self)
	self:removeEventCb(V4a2_LibraryController.instance, V4a2_LibraryEvent.onEnterGame, self._onEnterGame, self)
	self:removeEventCb(ActivityController.instance, ActivityEvent.RefreshActivityState, self._onRefreshActivity, self)
end

function V4a2_Library_SeaGameView:onPause()
	self:_stopAudio()

	self._showDangerTime = 0
end

function V4a2_Library_SeaGameView:_onRefreshActivity()
	local actId = V4a2_LibrarySeaModel.instance:getActId()

	if not ActivityHelper.isOpen(actId) then
		MessageBoxController.instance:showSystemMsgBox(MessageBoxIdDefine.EndActivity, MsgBoxEnum.BoxType.Yes, ActivityLiveMgr.yesCallback)
	end
end

function V4a2_Library_SeaGameView:_onContinue()
	gohelper.setActive(self._gocountdown, true)
	recthelper.setSize(self._gouimask.transform, 2592, 1080)

	self._isReady = true
	self._readyRemainTime = self._readyTime
	self._showDangerTime = 0
end

function V4a2_Library_SeaGameView:_onQuitGame()
	self._isQuit = true
end

function V4a2_Library_SeaGameView:_onOpenViewFinish(viewName)
	if viewName == ViewName.V4a1_Library_MainView then
		self:closeThis()
		V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.OnQuitGameFinish)
	end
end

function V4a2_Library_SeaGameView:_onResetGame()
	self._levelMo:onResetLevel()

	self._showDangerTime = 0

	self:_onKillTweenEventSpeedId()
	self:_onKillTweenAddLengthId()
	TaskDispatcher.cancelTask(self._onDangerFinish, self)

	self._curNormalEventMo = nil

	gohelper.setActive(self._gotip, false)
	self:_onReadyGame()

	local initPosition = V4a2_LibraryConfig.instance:getConstValue(V4a2_LibraryEnum.Const.InitialPosition, true)
	local anchorX = (initPosition - 0.5) * self._totalRangeWidth

	recthelper.setAnchorX(self._goarrow.transform, anchorX)
	transformhelper.setEulerAngles(self._goscenecabin.transform, 0, 0, 0)
	self.viewContainer:setSceneRotate(0, false)

	self._arrowSpeed = 0
	self._arrowDir = 0
	self._arrowX = 0
	self._touchSpeed = 0
	self._specialAddLength = 0
	self._targetAddLength = 0
	self._beInRange = nil
	self._curAngle = 0

	gohelper.setActive(self._gotip, false)
	gohelper.setActive(self._goredmask, true)
	self._redAnimator:Play("close", 0, 1)

	self._isShowRedDanger = false

	for _, param in pairs(self._rangeParams) do
		param.inTime = 0
		param.inTimes = 0
	end

	for type, param in pairs(self._dirParams) do
		param.playBtnAniName = BtnAni.close1

		param.btnTipAnim:Play(param.playBtnAniName, 0, 1)
		gohelper.setActive(param.goEventEffect, false)
	end

	self._curOperationDir = OperationDir.None

	self.viewContainer:onPause()
end

function V4a2_Library_SeaGameView:_editableInitView()
	self._updateHandle = UpdateBeat:CreateListener(self._onFrame, self)

	UpdateBeat:AddListener(self._updateHandle)

	self._dirParams = {}

	local leftParam = self:getUserDataTb_()
	local rightParam = self:getUserDataTb_()

	self._dirParams[OperationDir.Left] = leftParam
	self._dirParams[OperationDir.Right] = rightParam
	leftParam.dir = -1
	rightParam.dir = 1
	leftParam.gobtn = gohelper.findChild(self.viewGO, "root/#go_left")
	rightParam.gobtn = gohelper.findChild(self.viewGO, "root/#go_right")
	leftParam.goEventEffect = gohelper.findChild(self._goscene, "uieff_oceancurrent/uieff_oceancurrent_left")
	rightParam.goEventEffect = gohelper.findChild(self._goscene, "uieff_oceancurrent/uieff_oceancurrent_right")

	for type, param in pairs(self._dirParams) do
		local btn = gohelper.findChild(param.gobtn, "click")

		param.clickBtn = SLFramework.UGUI.UIClickListener.Get(btn)

		param.clickBtn:AddClickDownListener(self._clickDownCallback, self, type)
		param.clickBtn:AddClickUpListener(self._clickUpCallback, self, type)

		local btnTipEffect = gohelper.findChild(param.gobtn, "uieff_hookring_loop")

		gohelper.setActive(btnTipEffect, true)

		param.btnTipAnim = btnTipEffect:GetComponent(typeof(UnityEngine.Animator))
		param.playBtnAniName = BtnAni.close1

		param.btnTipAnim:Play(param.playBtnAniName, 0, 1)

		param.eventAnimPlayer = SLFramework.AnimatorPlayer.Get(param.goEventEffect)

		gohelper.setActive(param.goEventEffect, false)

		param.eventParticles = param.goEventEffect:GetComponentsInChildren(typeof(UnityEngine.ParticleSystem), true)
	end

	self._gobarMask2 = gohelper.findChild(self.viewGO, "root/#go_bar/bar1/mask2")
	self._gobar2 = gohelper.findChild(self.viewGO, "root/#go_bar/bar1/mask2/bar2")
	self._gobarMask3 = gohelper.findChild(self.viewGO, "root/#go_bar/bar1/mask3")
	self._gobar3 = gohelper.findChild(self.viewGO, "root/#go_bar/bar1/mask3/bar3")
	self._inputSpeed = V4a2_LibraryConfig.instance:getConstValue(V4a2_LibraryEnum.Const.InputSpeed, true)
	self._inputRiseTime = V4a2_LibraryConfig.instance:getConstValue(V4a2_LibraryEnum.Const.InputRiseTime, true)
	self._eventTime = V4a2_LibraryConfig.instance:getConstValue(V4a2_LibraryEnum.Const.EventTime, true)
	self._dirSwitchTime = V4a2_LibraryConfig.instance:getConstValue(V4a2_LibraryEnum.Const.DirSwitchTime, true)
	self._dangerLimitTime = V4a2_LibraryConfig.instance:getConstValue(V4a2_LibraryEnum.Const.DangerLimit, true)
	self._goscenebg = gohelper.findChild(self.viewGO, "root/#go_scene/scene")
	self._goscenecabin = gohelper.findChild(self.viewGO, "root/#go_scene/fullbg_cabinview")

	gohelper.setActive(self._goscenebg, false)

	self._redAnimator = self._goredmask:GetComponent(typeof(UnityEngine.Animator))
	self._countdownNums = self:getUserDataTb_()

	for i = 1, 3 do
		self._countdownNums[i] = gohelper.findChild(self._gocountdown, "#image_num" .. i)

		gohelper.setActive(self._countdownNums[i], false)
	end

	self:_initBar()
	self:_editableAddEvents()
end

local function splitFloatGroups(str)
	local result = {}

	if not string.nilorempty(str) then
		for group in string.gmatch(str, "%[([^%]]*)%]") do
			local nums = {}

			for v in string.gmatch(group, "%-?%d+%.?%d*") do
				table.insert(nums, tonumber(v))
			end

			table.insert(result, nums)
		end
	end

	return result
end

function V4a2_Library_SeaGameView:_initBar()
	local gorange = gohelper.findChild(self.viewGO, "root/#go_bar/range")

	self._totalRangeWidth = recthelper.getWidth(gorange.transform)
	self._rangeParams = {}

	for type, param in pairs(V4a2_LibraryEnum.RangeParam) do
		local info = {}
		local rangeValue = V4a2_LibraryConfig.instance:getConstValue(param.RangeConst)

		info.range = splitFloatGroups(rangeValue)

		local angleValue = V4a2_LibraryConfig.instance:getConstValue(param.AngleConst)

		info.angle = splitFloatGroups(angleValue)

		for _, list in ipairs(info.angle) do
			for i, v in ipairs(list) do
				list[i] = -v
			end
		end

		local goMask = gohelper.findChild(gorange, "mask" .. type)

		if goMask then
			local gobar = gohelper.findChild(goMask, "bar" .. type)

			if info.range and #info.range > 0 then
				local max = info.range[#info.range][2]
				local min = info.range[1][1]
				local width = self._totalRangeWidth * (max - min)
				local anchorX = self._totalRangeWidth * min
				local imageWidth = param.ImageWidth

				recthelper.setWidth(gobar.transform, math.max(width, imageWidth))
				recthelper.setWidth(goMask.transform, width)
				recthelper.setAnchorX(goMask.transform, anchorX)
			end
		end

		self._rangeParams[type] = info
	end
end

function V4a2_Library_SeaGameView:onUpdateParam()
	return
end

function V4a2_Library_SeaGameView:_onGameOver(isWin)
	local info = {}

	info.leaveGreenTimes = 0

	local progress = 1 - self._remainGameTime / self._totalGameTime

	info.progress = progress

	local leaveGreenTime = 0

	for type, param in pairs(self._rangeParams) do
		if type ~= V4a2_LibraryEnum.RangeType.Green then
			info.leaveGreenTimes = info.leaveGreenTimes + param.inTimes
			leaveGreenTime = leaveGreenTime + param.inTime
		end
	end

	info.inGreenTime = GameUtil.saturate((self._totalGameTime - leaveGreenTime) / self._totalGameTime)

	self._levelMo:refreshGameInfo(info)
	V4a2_LibraryController.instance:openSeaResultView(isWin, self.viewParam.level)

	self._isGameOver = true

	self:_stopAudio()
	self.viewContainer:onPause()
end

function V4a2_Library_SeaGameView:_isGuidePauseGame()
	if GuideModel.instance:isGuideRunning(GuideId) then
		local guideMO = GuideModel.instance:getById(GuideId)

		if guideMO then
			for _, stepId in pairs(NotPauseGuideStep) do
				if guideMO.currStepId == stepId then
					return false
				end
			end

			return true
		end
	end
end

function V4a2_Library_SeaGameView:_onEnterGame()
	self._isEnterGame = true
end

function V4a2_Library_SeaGameView:onOpenFinish()
	TaskDispatcher.runDelay(self._openFinish, self, 0.1)
end

function V4a2_Library_SeaGameView:_openFinish()
	self._isOpenFinish = true
end

function V4a2_Library_SeaGameView:_refreshCountDownTime()
	local showReadyTime = math.ceil(self._readyRemainTime)

	for i, go in pairs(self._countdownNums) do
		gohelper.setActive(go, i == showReadyTime)
	end
end

function V4a2_Library_SeaGameView:_onFrame()
	if not self._isEnterGame or not self._isOpenFinish then
		return
	end

	if self:_isGuidePauseGame() then
		self.viewContainer:onPause()

		if self:_isGuideStep(9) then
			self:_setOperationKey()
		end

		return
	end

	self.viewContainer:onContinue()

	if not self._levelMo then
		return
	end

	if ViewMgr.instance:isOpen(ViewName.V4a2_Library_SeaPauseView) then
		return
	end

	if ViewMgr.instance:isOpen(ViewName.V4a2_Library_SeaResultView) or self._isGameOver or self._isQuit then
		return
	end

	if self._readyRemainTime > 0 then
		if self._readyRemainTime == self._readyTime then
			local audioId = V4a2_LibraryEnum.Audio.play_ui_diqiu_count_down

			self._countDownAudioId = AudioMgr.instance:trigger(audioId)
		end

		self:_refreshCountDownTime()

		self._readyRemainTime = self._readyRemainTime - Time.deltaTime
		self._isReady = true

		return
	end

	if self._isReady then
		gohelper.setActive(self._gocountdown, false)
		recthelper.setSize(self._gouimask.transform, 0, 0)

		if self._totalGameTime > self._remainGameTime then
			V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.OnContinueGame)
		else
			V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.onStartGame)
		end

		self.viewContainer:onContinue()

		local audioId = V4a2_LibraryEnum.Audio.play_ui_xianjing_deepsea_water

		self._normalAudioId = AudioMgr.instance:trigger(audioId)
		self._isReady = false
	end

	self:_onMoveArrow(Time.deltaTime)

	if self._remainGameTime < 0 then
		self:_onGameOver(true)

		return
	end

	self._remainGameTime = self._remainGameTime - Time.deltaTime

	self:_onRefreshGameTime()

	local gameTime = self._totalGameTime - self._remainGameTime

	if self._curNormalEventMo then
		local config = self._curNormalEventMo:getConfig()

		if gameTime > config.finish then
			self:_onFinishNormalEvent()
		end
	end

	local triggerNormalEventMo = self._levelMo:getTriggerEvent(gameTime, V4a2_LibraryEnum.EventType.Normal)

	if triggerNormalEventMo then
		self:_onTriggerNormalEvent(triggerNormalEventMo)
	end

	local triggerSpecialEventMo = self._levelMo:getTriggerEvent(gameTime, V4a2_LibraryEnum.EventType.Special)

	if triggerSpecialEventMo then
		self:_onTriggerSpecialEvent(triggerSpecialEventMo)
	end

	self:_setOperationKey()
	self:_onChangeTouchSpeed(self._curOperationDir, Time.deltaTime)
	self.viewContainer:onFrame(Time.deltaTime, self._remainGameTime)
end

function V4a2_Library_SeaGameView:_setOperationKey()
	if UnityEngine.Input.GetKey(UnityEngine.KeyCode.D) or UnityEngine.Input.GetKey(UnityEngine.KeyCode.RightArrow) then
		self:_clickDownCallback(OperationDir.Right)
	end

	if UnityEngine.Input.GetKey(UnityEngine.KeyCode.A) or UnityEngine.Input.GetKey(UnityEngine.KeyCode.LeftArrow) then
		self:_clickDownCallback(OperationDir.Left)
	end

	if UnityEngine.Input.GetKeyUp(UnityEngine.KeyCode.D) or UnityEngine.Input.GetKeyUp(UnityEngine.KeyCode.RightArrow) then
		self:_clickUpCallback(OperationDir.Right)
	end

	if UnityEngine.Input.GetKeyUp(UnityEngine.KeyCode.A) or UnityEngine.Input.GetKeyUp(UnityEngine.KeyCode.LeftArrow) then
		self:_clickUpCallback(OperationDir.Left)
	end
end

function V4a2_Library_SeaGameView:_onFinishNormalEvent()
	self:_onKillTweenEventSpeedId()

	if self._curNormalEventMo then
		local co = self._curNormalEventMo:getConfig()
		local param = self._dirParams[co.direction]

		if param and param.goEventEffect.activeSelf then
			param.eventAnimPlayer:Play("close", function()
				gohelper.setActive(param.goEventEffect, false)
			end, self)
		end
	end

	self._curNormalEventMo = nil
	self._targerEventSpeed = 0

	self:_onKillTweenEventSpeedId()

	self._tweenEventSpeedId = ZProj.TweenHelper.DOTweenFloat(self._arrowSpeed, self._targerEventSpeed, self._dirSwitchTime, self._tweenEventFrame, nil, self, nil, EaseType.Linear)

	gohelper.setActive(self._goevent2, false)
end

local EventAudio = {
	"slow",
	"medium",
	"fast"
}

function V4a2_Library_SeaGameView:_onTriggerNormalEvent(eventMo)
	self._curNormalEventMo = eventMo

	local co = eventMo:getConfig()
	local eventCo = eventMo:getEventConfig()
	local speed = eventCo.speed
	local direction = co.direction

	self._arrowDir = direction and direction == 1 and 1 or -1
	self._targerEventSpeed = (speed or 0) * self._arrowDir

	self:_onKillTweenEventSpeedId()

	self._tweenEventSpeedId = ZProj.TweenHelper.DOTweenFloat(self._arrowSpeed, self._targerEventSpeed, self._dirSwitchTime, self._tweenEventFrame, nil, self, nil, EaseType.Linear)

	eventMo:onTrigger()

	local param = self._dirParams[co.direction]

	if param then
		gohelper.setActive(param.goEventEffect, true)
		param.eventAnimPlayer:Play("open", nil, self)
	end

	local audioSwitch = EventAudio[eventCo.id]

	if not string.nilorempty(audioSwitch) then
		local groupId = AudioMgr.instance:getIdFromString("ui_xianjing_deepsea_water")
		local stateId = AudioMgr.instance:getIdFromString(audioSwitch)

		AudioMgr.instance:setSwitch(groupId, stateId)
	end
end

function V4a2_Library_SeaGameView:_onTriggerSpecialEvent(eventMo)
	eventMo:onTrigger()

	local eventCo = eventMo:getEventConfig()
	local co = eventMo:getConfig()
	local dir = co.direction == 1 and 1 or -1
	local addLength = co.length * dir

	self._targetAddLength = addLength

	if addLength ~= 0 then
		self:_onKillTweenAddLengthId()

		self._tweenAddLengthPrev = 0
		self._tweenAddLengthId = ZProj.TweenHelper.DOTweenFloat(0, addLength, self._eventTime, self._tweenAddLengthFrame, self._tweenAddLengthFinish, self, nil, EaseType.Linear)
	end

	local audioId = V4a2_LibraryEnum.Audio.play_ui_xianjing_deepsea_impact

	self._specialAudioId = AudioMgr.instance:trigger(audioId)
end

local function getRateRangeIndex(rate, rangeParam)
	local ranges = rangeParam and rangeParam.range

	if not ranges then
		return
	end

	for i, range in ipairs(ranges) do
		local min = range[1]
		local max = range[#range]

		if max < min then
			min, max = max, min
		end

		if min <= rate and rate <= max then
			return i
		end
	end
end

function V4a2_Library_SeaGameView:_getCurBeInRange(rate)
	for type, param in pairs(self._rangeParams) do
		local index = getRateRangeIndex(rate, param)

		if index then
			return type, index
		end
	end
end

function V4a2_Library_SeaGameView:_showRedDanger(isShow)
	if self._isShowRedDanger == isShow then
		return
	end

	local aniName = isShow and "open" or "close"

	self._redAnimator:Play(aniName, 0, 0)

	self._isShowRedDanger = isShow

	local audioId = isShow and V4a2_LibraryEnum.Audio.play_ui_xianjing_deepsea_alarm or V4a2_LibraryEnum.Audio.stop_ui_xianjing_deepsea_alarm

	self._alarmAudioId = AudioMgr.instance:trigger(audioId)
end

function V4a2_Library_SeaGameView:_onMoveArrow(deltaTime)
	if self._isGameOver then
		return
	end

	if not self._goarrow then
		return
	end

	local speed = (self._touchSpeed and self._touchSpeed or 0) + (self._arrowSpeed and self._arrowSpeed or 0)

	if speed == 0 then
		return
	end

	local width = self._totalRangeWidth or 0
	local maxX = width * 0.5
	local minX = -width * 0.5
	local x = (self._arrowX or 0) + speed * width * deltaTime

	if x < minX then
		x = minX
	elseif maxX < x then
		x = maxX
	end

	self._arrowX = x

	recthelper.setAnchorX(self._goarrow.transform, x)

	local rate = x / self._totalRangeWidth + 0.5
	local beInRange, index = self:_getCurBeInRange(rate)

	if beInRange then
		local param = self._rangeParams[beInRange]

		if beInRange == V4a2_LibraryEnum.RangeType.Red then
			self._showDangerTime = self._showDangerTime + deltaTime

			if self._showDangerTime >= self._dangerLimitTime then
				self:_onDangerFinish()
			end
		end

		if not self._beInRange or self._beInRange ~= beInRange then
			self._beInRange = beInRange

			self:_showRedDanger(beInRange == V4a2_LibraryEnum.RangeType.Red)

			if beInRange ~= V4a2_LibraryEnum.RangeType.Red then
				self._showDangerTime = 0
			end

			local isShowTip = beInRange ~= V4a2_LibraryEnum.RangeType.Green

			if self._gotip.activeSelf ~= isShowTip then
				gohelper.setActive(self._gotip, isShowTip)
			end

			if isShowTip then
				local greenParam = self._rangeParams[V4a2_LibraryEnum.RangeType.Green]
				local range = greenParam.range[1]
				local txtTip

				if rate > range[2] then
					txtTip = "act255_danger_tip_1"
				elseif rate < range[1] then
					txtTip = "act255_danger_tip_2"
				end

				if txtTip then
					self._txttip.text = luaLang(txtTip)
				end
			end

			param.inTimes = (param.inTimes or 0) + 1
		elseif beInRange == V4a2_LibraryEnum.RangeType.Red and not self._alarmAudioId and not self._isGameOver then
			self._alarmAudioId = AudioMgr.instance:trigger(V4a2_LibraryEnum.Audio.play_ui_xianjing_deepsea_alarm)
		end

		self:_playBtnAni(rate, beInRange)

		local range = param.range[index]
		local angleRange = param.angle[index]
		local angel

		if angleRange and range then
			if self._arrowDir > 0 then
				local r1 = (rate - range[1]) / (range[2] - range[1])

				angel = angleRange[1] + (angleRange[2] - angleRange[1]) * r1
			elseif self._arrowDir < 0 then
				local r1 = (range[2] - rate) / (range[2] - range[1])

				angel = angleRange[2] - (angleRange[2] - angleRange[1]) * r1
			end

			if angel then
				self._curAngle = angel

				self.viewContainer:setSceneRotate(angel, true)

				local cabinAngle = GameUtil.clamp(angel, -2.5, 2.5)

				transformhelper.setRotationLerp(self._goscenecabin.transform, 0, 0, cabinAngle, deltaTime * 5)
			end
		end

		param.inTime = (param.inTime or 0) + deltaTime
	end
end

local function getBtnTipAniName(dir, type, beInRange, openAniIndex)
	if beInRange == V4a2_LibraryEnum.RangeType.Yellow and type == dir then
		return BtnAni.open1
	end

	if beInRange == V4a2_LibraryEnum.RangeType.Red and type == dir then
		return BtnAni.open2
	end

	if openAniIndex then
		return "close" .. openAniIndex
	end
end

function V4a2_Library_SeaGameView:_playBtnAni(rate, beInRange)
	local dir = rate < 0.5 and OperationDir.Right or OperationDir.Left

	for type, param in pairs(self._dirParams) do
		if self._isGameOver then
			param.playBtnAniName = BtnAni.close1

			param.btnTipAnim:Play(param.playBtnAniName, 0, 1)
		else
			local openAniIndex = string.match(param.playBtnAniName, "open(%d+)")
			local aniName = getBtnTipAniName(dir, type, beInRange, openAniIndex)

			if aniName and param.playBtnAniName ~= aniName then
				param.playBtnAniName = aniName

				param.btnTipAnim:Play(aniName, 0, 0)
			end
		end
	end
end

function V4a2_Library_SeaGameView:onOpen()
	self._isGaming = false

	local level = self.viewParam.level

	self._levelMo = V4a2_LibrarySeaModel.instance:getLevelMo(level)

	local levelCo = self._levelMo:getConfig()

	self._txtlevelname.text = levelCo.levelName

	self:_onResetGame()
	AudioMgr.instance:trigger(AudioEnum.UI.Pause_MainMusic)
end

function V4a2_Library_SeaGameView:_onReadyGame()
	gohelper.setActive(self._gocountdown, true)
	recthelper.setSize(self._gouimask.transform, 2592, 1080)

	self._readyTime = V4a2_LibraryConfig.instance:getConstValue(V4a2_LibraryEnum.Const.ReadyTime, true)
	self._readyRemainTime = self._readyTime

	local levelCo = self._levelMo:getConfig()

	self._totalGameTime = levelCo.duration
	self._remainGameTime = self._totalGameTime
	self._showGameTime = nil
	self._isGameOver = false

	self:_refreshCountDownTime()
	self:_onRefreshGameTime()
end

function V4a2_Library_SeaGameView:_onRefreshGameTime()
	if not self._imagetime then
		return
	end

	local time = self._remainGameTime > 0 and math.ceil(self._remainGameTime) or 0

	if self._showGameTime ~= time then
		self._txttime.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("act255_countdown"), time)
		self._showGameTime = time

		V4a2_LibraryController.instance:dispatchEvent(V4a2_LibraryEvent.OnRefreshGameTime, self._totalGameTime - time)
	end

	local fillAmount = self._remainGameTime / self._totalGameTime

	self._imagetime.fillAmount = fillAmount
end

function V4a2_Library_SeaGameView:_tweenTouchFrame(value)
	self._touchSpeed = GameUtil.clamp(value, -self._inputSpeed, self._inputSpeed)
end

function V4a2_Library_SeaGameView:_onChangeTouchSpeed(dir, deltaTime)
	local inputSpeed = self._inputSpeed or 0
	local targetSpeed = (dir or 0) * inputSpeed
	local curSpeed = self._touchSpeed or 0

	if curSpeed == targetSpeed then
		return
	end

	local riseTime = self._inputRiseTime or 0

	if riseTime <= 0 or inputSpeed <= 0 then
		self:_tweenTouchFrame(targetSpeed)

		return
	end

	local accel = inputSpeed / riseTime
	local delta = accel * deltaTime

	if curSpeed < targetSpeed then
		curSpeed = math.min(curSpeed + delta, targetSpeed)
	else
		curSpeed = math.max(curSpeed - delta, targetSpeed)
	end

	self:_tweenTouchFrame(curSpeed)
end

function V4a2_Library_SeaGameView:_tweenEventFrame(value)
	if self._targerEventSpeed > 0 then
		self._arrowSpeed = math.min(value, self._targerEventSpeed)
	else
		self._arrowSpeed = math.max(value, self._targerEventSpeed)
	end
end

function V4a2_Library_SeaGameView:_onKillTweenEventSpeedId()
	if self._tweenEventSpeedId then
		ZProj.TweenHelper.KillById(self._tweenEventSpeedId)

		self._tweenEventSpeedId = nil
	end
end

function V4a2_Library_SeaGameView:_tweenAddLengthFrame(value)
	local delta = value - (self._tweenAddLengthPrev or 0)

	self._tweenAddLengthPrev = value

	local width = self._totalRangeWidth or 0
	local maxX = width * 0.5
	local minX = -width * 0.5
	local x = (self._arrowX or 0) + delta * width

	if x < minX then
		x = minX
	elseif maxX < x then
		x = maxX
	end

	self._arrowX = x

	recthelper.setAnchorX(self._goarrow.transform, x)
end

function V4a2_Library_SeaGameView:_tweenAddLengthFinish()
	gohelper.setActive(self._goevent1, false)
end

function V4a2_Library_SeaGameView:_onDangerFinish()
	self:_onGameOver(false)
end

function V4a2_Library_SeaGameView:_onKillTweenAddLengthId()
	if self._tweenAddLengthId then
		ZProj.TweenHelper.KillById(self._tweenAddLengthId)

		self._tweenAddLengthId = nil
	end
end

function V4a2_Library_SeaGameView:onClose()
	if self._updateHandle then
		UpdateBeat:RemoveListener(self._updateHandle)
	end

	self:_stopAudio()
	AudioMgr.instance:trigger(AudioEnum.UI.Resume_MainMusic)
end

function V4a2_Library_SeaGameView:_stopAudio()
	AudioMgr.instance:trigger(V4a2_LibraryEnum.Audio.stop_ui_xianjing_deepsea_water)
	AudioMgr.instance:trigger(V4a2_LibraryEnum.Audio.stop_ui_xianjing_deepsea_alarm)

	if self._normalAudioId then
		AudioMgr.instance:stopPlayingID(self._normalAudioId)

		self._normalAudioId = nil
	end

	if self._specialAudioId then
		AudioMgr.instance:stopPlayingID(self._specialAudioId)

		self._specialAudioId = nil
	end

	if self._alarmAudioId then
		AudioMgr.instance:stopPlayingID(self._alarmAudioId)

		self._alarmAudioId = nil
	end

	if self._countDownAudioId then
		AudioMgr.instance:stopPlayingID(self._countDownAudioId)

		self._countDownAudioId = nil
	end
end

function V4a2_Library_SeaGameView:onDestroyView()
	self:_editableRemoveEvents()

	for type, param in pairs(self._dirParams) do
		param.clickBtn:RemoveClickDownListener()
		param.clickBtn:RemoveClickUpListener()
	end

	self:_onKillTweenEventSpeedId()
	self:_onKillTweenAddLengthId()
	TaskDispatcher.cancelTask(self._onDangerFinish, self)
	TaskDispatcher.cancelTask(self._openFinish, self)
end

return V4a2_Library_SeaGameView
