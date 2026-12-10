-- chunkname: @modules/logic/warmup/v4a2/V4a2_WarmUpLeftView.lua

module("modules.logic.warmup.v4a2.V4a2_WarmUpLeftView", package.seeall)

local V4a2_WarmUpLeftView = class("V4a2_WarmUpLeftView", BaseView)

function V4a2_WarmUpLeftView:onInitView()
	self._goDay1 = gohelper.findChild(self.viewGO, "Middle/#go_Day1")
	self._goDay2 = gohelper.findChild(self.viewGO, "Middle/#go_Day2")
	self._goDay3 = gohelper.findChild(self.viewGO, "Middle/#go_Day3")
	self._goDay4 = gohelper.findChild(self.viewGO, "Middle/#go_Day4")
	self._goDay5 = gohelper.findChild(self.viewGO, "Middle/#go_Day5")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_WarmUpLeftView:addEvents()
	self._click:AddClickListener(self._onClick, self)
end

function V4a2_WarmUpLeftView:removeEvents()
	self._click:RemoveClickListener()
end

local csAnimatorPlayer = SLFramework.AnimatorPlayer

function V4a2_WarmUpLeftView:ctor()
	self._isCardsVisible = false
end

function V4a2_WarmUpLeftView:_editableInitView()
	self._middleGo = gohelper.findChild(self.viewGO, "Middle")
	self._goClick = gohelper.findChild(self._middleGo, "Click")

	gohelper.addUIClickAudio(self._goClick, AudioEnum.Talent.play_ui_resonate_close)

	self._middleAnimPlayer = csAnimatorPlayer.Get(self._middleGo)

	gohelper.setActive(self._middleGo, false)

	self._dayItemList = self:getUserDataTb_()

	local episodeCount = self.viewContainer:getEpisodeCount()
	local defaultIndex = WarmUpModel.instance:getLatestOpenEpisodeId()

	for i = 1, episodeCount do
		local go = self["_goDay" .. i]

		if not go then
			logError("missing day card node _goDay" .. i .. ", actId: " .. self.viewContainer:actId())

			break
		end

		self._dayItemList[i] = go

		gohelper.setActive(go, i == defaultIndex)
	end

	self._click = gohelper.getClick(self._goClick)
end

function V4a2_WarmUpLeftView:setCardsVisible(isVisible, cb, cbObj)
	if self._isCardsVisible == isVisible then
		if cb then
			cb(cbObj)
		end

		return
	end

	self._isCardsVisible = isVisible

	if isVisible then
		gohelper.setActive(self._middleGo, true)
		self:_playAnim(UIAnimationName.Open, cb, cbObj)
	else
		self:_playAnim(UIAnimationName.Close, function()
			gohelper.setActive(self._middleGo, false)

			if cb then
				cb(cbObj)
			end
		end, self)
	end
end

function V4a2_WarmUpLeftView:_onClick()
	if WarmUpModel.instance:checkIsDone() then
		return
	end

	self.viewContainer:showQuestionPage()
end

function V4a2_WarmUpLeftView:onDataUpdate()
	self:_refresh()
end

function V4a2_WarmUpLeftView:onSwitchEpisode()
	self:_refresh()
end

function V4a2_WarmUpLeftView:_setActive_click(isActive)
	gohelper.setActive(self._goClick, isActive)
end

function V4a2_WarmUpLeftView:_refresh()
	local isDone = WarmUpModel.instance:checkIsDone()
	local index = WarmUpModel.instance:getCurSelectedEpisode()

	if isDone then
		self:_setActive_click(false)
		self:_setActive_dayGo(index)
	else
		local state = WarmUpModel.instance:getEpisodeState(index)

		if WarmUpEnum.EpisodeState.None == state then
			self:_setActive_click(true)
			self:_setActive_dayGo(nil)
		elseif WarmUpEnum.EpisodeState.SwipeDone == state then
			self:_setActive_click(false)
			self:_playAnimAfterSwiped()
		else
			logError("[V4a2_WarmUpLeftView] invalid state: " .. tostring(state))
			self:_setActive_dayGo(nil)
		end
	end
end

function V4a2_WarmUpLeftView:_setActive_dayGo(index)
	for i = 1, #self._dayItemList do
		local isUnlockAnimPlaying = self.viewContainer:isUnlockAnimPlaying(i)
		local isShow = index == i and WarmUpModel.instance:isEpisodeUnLock(i) and not isUnlockAnimPlaying

		gohelper.setActive(self._dayItemList[i], isShow)
	end
end

function V4a2_WarmUpLeftView:_playAnim(name, cb, cbObj)
	if not self._middleGo.activeInHierarchy then
		if cb then
			cb(cbObj)
		end

		return
	end

	self._middleAnimPlayer:Play(name, cb or function()
		return
	end, cbObj)
end

function V4a2_WarmUpLeftView:playReveal()
	self:_playAnimAfterSwipe()
end

function V4a2_WarmUpLeftView:_playAnimAfterSwipe()
	if WarmUpModel.instance:checkIsDone() then
		return
	end

	self:_setActive_click(false)

	local episodeId = WarmUpModel.instance:getCurSelectedEpisode()

	WarmUpModel.instance:saveEpisodeState(episodeId, WarmUpEnum.EpisodeState.SwipeDone)
	self:_playAnimAfterSwiped()
	self.viewContainer:setLocalIsPlayCurByUser()
end

local kBlock_Click = "V4a2_WarmUpLeftView:kBlock_Click"
local kTimeout = 9.99

function V4a2_WarmUpLeftView:_playAnimAfterSwiped()
	local index = WarmUpModel.instance:getCurSelectedEpisode()

	self:_setActive_dayGo(index)
	UIBlockMgrExtend.setNeedCircleMv(false)
	UIBlockHelper.instance:startBlock(kBlock_Click, kTimeout, self.viewName)
	self.viewContainer:addNeedWaitCount()
	AudioMgr.instance:trigger(AudioEnum4_2.WarmUp.play_ui_molu_sky_open)
	self:setCardsVisible(true, function()
		UIBlockHelper.instance:endBlock(kBlock_Click)
		UIBlockMgrExtend.setNeedCircleMv(true)
		self.viewContainer:saveStateDone(WarmUpModel.instance:getCurSelectedEpisode(), true)
	end, self)
	self.viewContainer:openDesc()
end

return V4a2_WarmUpLeftView
