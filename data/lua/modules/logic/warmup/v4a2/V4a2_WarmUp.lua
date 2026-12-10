-- chunkname: @modules/logic/warmup/v4a2/V4a2_WarmUp.lua

module("modules.logic.warmup.v4a2.V4a2_WarmUp", package.seeall)

local V4a2_WarmUp = class("V4a2_WarmUp", BaseView)

function V4a2_WarmUp:onInitView()
	self._txtLimitTime = gohelper.findChildText(self.viewGO, "Right/LimitTime/#txt_LimitTime")
	self._scrollTaskTabList = gohelper.findChildScrollRect(self.viewGO, "Right/TaskTab/#scroll_TaskTabList")
	self._goradiotaskitem = gohelper.findChild(self.viewGO, "Right/TaskTab/#scroll_TaskTabList/Viewport/Content/#go_radiotaskitem")
	self._txtTaskTitle = gohelper.findChildText(self.viewGO, "Right/TaskPanel/#go_Title/#txt_TaskTitle")
	self._scrollTaskDesc = gohelper.findChildScrollRect(self.viewGO, "Right/TaskPanel/#scroll_TaskDesc")
	self._txtTaskContent = gohelper.findChildText(self.viewGO, "Right/TaskPanel/#scroll_TaskDesc/Viewport/#txt_TaskContent")
	self._goWrongChannel = gohelper.findChild(self.viewGO, "Right/TaskPanel/#go_WrongChannel")
	self._gorewarditem = gohelper.findChild(self.viewGO, "Right/RawardPanel/#scroll_Reward/Viewport/Content/#go_rewarditem")
	self._btngetreward = gohelper.findChildButtonWithAudio(self.viewGO, "Right/RawardPanel/#btn_getreward")
	self._goQuestion = gohelper.findChild(self.viewGO, "Question")
	self._txtQuestion = gohelper.findChildText(self.viewGO, "Question/#txt_Question")
	self._goTips = gohelper.findChild(self.viewGO, "Question/#go_tips")
	self._gobtn1 = gohelper.findChild(self.viewGO, "Question/#go_OptionContent/go_btn1")
	self._gobtn2 = gohelper.findChild(self.viewGO, "Question/#go_OptionContent/go_btn2")
	self._gobtn3 = gohelper.findChild(self.viewGO, "Question/#go_OptionContent/go_btn3")
	self._btnswitch = gohelper.findChildButtonWithAudio(self.viewGO, "#btn_switch")
	self._goSwitch = gohelper.findChild(self.viewGO, "#btn_switch")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function V4a2_WarmUp:addEvents()
	self._btngetreward:AddClickListener(self._btngetrewardOnClick, self)
	self._btnswitch:AddClickListener(self._btnswitchOnClick, self)
end

function V4a2_WarmUp:removeEvents()
	self._btngetreward:RemoveClickListener()
	self._btnswitch:RemoveClickListener()
end

local Vector4 = _G.Vector4
local splitToNumber = string.splitToNumber
local split = string.split
local csAnimatorPlayer = SLFramework.AnimatorPlayer

function V4a2_WarmUp:_btngetrewardOnClick()
	local _, _, _, canGetReward = WarmUpModel.instance:getRLOCCur()

	if not canGetReward then
		return
	end

	UIBlockMgrExtend.setNeedCircleMv(true)
	self.viewContainer:sendFinishAct125EpisodeRequest()
end

function V4a2_WarmUp:_btnswitchOnClick()
	AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)
	self.viewContainer:setQuestionPage(not self._isQuestionPage)
end

function V4a2_WarmUp:_editableInitView()
	local scroll_TaskDescGo = self._scrollTaskDesc.gameObject
	local scroll_TaskDesc_ViewPort = gohelper.findChild(scroll_TaskDescGo, "Viewport")
	local scroll_TaskTabListGo = self._scrollTaskTabList.gameObject
	local scroll_TaskTabList_Content = gohelper.findChild(scroll_TaskTabListGo, "Viewport/Content")

	self._btngetrewardGo = self._btngetreward.gameObject
	self._txtTaskContentTran = self._txtTaskContent.transform
	self._scroll_TaskDescGo = scroll_TaskDescGo
	self._descScrollRect = scroll_TaskDescGo:GetComponent(gohelper.Type_ScrollRect)
	self._scrollCanvasGroup = gohelper.onceAddComponent(scroll_TaskDescGo, typeof(UnityEngine.CanvasGroup))
	self._taskDescViewportHeight = math.max(0, recthelper.getHeight(scroll_TaskDescGo.transform))
	self._taskDescMask = scroll_TaskDesc_ViewPort:GetComponent(gohelper.Type_RectMask2D)
	self._goTaskContentTran = scroll_TaskTabList_Content.transform
	self._taskScrollViewportWidth = recthelper.getWidth(scroll_TaskTabListGo.transform)
	self._animPlayer = csAnimatorPlayer.Get(self.viewGO)
	self._questionAnimPlayer = csAnimatorPlayer.Get(self._goQuestion)
	self._switchAnimPlayer = csAnimatorPlayer.Get(self._goSwitch)

	self:_resetTaskContentPos()
	self:_setActive_goWrongChannel(false)
	gohelper.setActive(self._goradiotaskitem, false)

	for _, itemGo in ipairs(self:_getOptionGoList()) do
		gohelper.setActive(itemGo, true)
	end

	self._txtLimitTime.text = ""
	self._txtQuestion.text = ""
	self._descHeight = 0
	self._rewardCount = 0
	self._itemTabList = {}
	self._rewardItemList = {}
	self._optionItemList = {}
	self._isQuestionPage = false

	gohelper.setActive(self._goQuestion, false)
	gohelper.setActive(self._goTips, false)
	gohelper.setActive(self._goSwitch, false)
end

function V4a2_WarmUp:onDataUpdateFirst()
	self:_refreshOnce()
end

function V4a2_WarmUp:onDataUpdate()
	self:_autoSelectTab()
	self:_refresh()
end

function V4a2_WarmUp:onSwitchEpisode()
	self._descScrollRect:StopMovement()
	self:_resetTweenDescPos()
	self:_refresh()
	self.viewContainer:tryTweenDesc()
end

function V4a2_WarmUp:onUpdateActivity()
	self._descScrollRect:StopMovement()
	self:_setTaskContentToEnd()
	self:_refresh()
end

function V4a2_WarmUp:onUpdateParam()
	self:_refreshOnce()
	self:_refresh()
end

function V4a2_WarmUp:onOpen()
	local parentGO = self.viewParam.parent

	gohelper.addChild(parentGO, self.viewGO)
	self:_playAnim(UIAnimationName.Open)
end

function V4a2_WarmUp:onClose()
	GameUtil.onDestroyViewMember_TweenId(self, "_movetweenId")
	GameUtil.onDestroyViewMember_TweenId(self, "_tweenId")
	TaskDispatcher.cancelTask(self._showLeftTime, self)
end

function V4a2_WarmUp:onDestroyView()
	GameUtil.onDestroyViewMemberList(self, "_itemTabList")
	GameUtil.onDestroyViewMemberList(self, "_optionItemList")
end

function V4a2_WarmUp:_refreshOnce()
	self:_showDeadline()
	self:_autoSelectTab()
	self:_refreshTabList()
end

function V4a2_WarmUp:_refresh()
	self:_refreshData()
	self:_refreshTabList()
	self:_refreshRewards()
	self:_refreshRightView()
	self:_refreshQuestion()
end

function V4a2_WarmUp:_refreshRightView()
	local isRecevied, localIsPlay, _, canGetReward = WarmUpModel.instance:getRLOCCur()

	gohelper.setActive(self._btngetrewardGo, canGetReward)

	local canShowSwitch = isRecevied or canGetReward

	if not canShowSwitch then
		gohelper.setActive(self._goSwitch, false)
	elseif not self._goSwitch.activeSelf then
		gohelper.setActive(self._goSwitch, true)
		self:_playSwitchAnim(self._isQuestionPage and UIAnimationName.Switch or UIAnimationName.Open)
	end

	local isDone = WarmUpModel.instance:checkIsDone()

	if isRecevied or localIsPlay then
		self:_setActive_goWrongChannel(false)
	elseif not isDone then
		self:_setActive_goWrongChannel(true)
	end

	for _, item in ipairs(self._rewardItemList) do
		item:refresh()
	end
end

function V4a2_WarmUp:_setActive_goWrongChannel(isBlockDesc)
	gohelper.setActive(self._goWrongChannel, isBlockDesc)
	gohelper.setActive(self._scroll_TaskDescGo, not isBlockDesc)

	if isBlockDesc then
		self:_setMaskPaddingBottom(self._taskDescViewportHeight)
		self:_resetTaskContentPos()
	else
		self:_setMaskPaddingBottom(0)
	end
end

function V4a2_WarmUp:_refreshData()
	local co = self.viewContainer:getEpisodeConfigCur()

	self.viewContainer:dispatchRedEvent()

	self._txtTaskTitle.text = co.name
	self._txtTaskContent.text = co.text
	self._descHeight = self._txtTaskContent.preferredHeight
end

function V4a2_WarmUp:_showDeadline()
	self:_showLeftTime()
	TaskDispatcher.cancelTask(self._showLeftTime, self)
	TaskDispatcher.runRepeat(self._showLeftTime, self, 60)
end

function V4a2_WarmUp:_showLeftTime()
	self._txtLimitTime.text = self.viewContainer:getActivityRemainTimeStr()
end

function V4a2_WarmUp:_refreshTabList()
	local curEpisodeId = WarmUpModel.instance:getCurSelectedEpisode()
	local maxEpisodeCount = self.viewContainer:getEpisodeCount()

	for i = 1, maxEpisodeCount do
		local item = self._itemTabList[i]

		if not item then
			item = self:_create_WarmUp_radiotaskitem(i)
			self._itemTabList[i] = item
		end

		item:onUpdateMO(i)
		item:setActive(true)
		item:setSelected(i == curEpisodeId)
	end

	for i = maxEpisodeCount + 1, #self._itemTabList do
		self._itemTabList[i]:setActive(false)
	end

	ZProj.UGUIHelper.RebuildLayout(self._goTaskContentTran)
	self:_setSelectIndex(self.viewContainer:episode2Index(curEpisodeId))
end

local kItemWidth_go_radiotaskitem = 166

function V4a2_WarmUp:_setSelectIndex(index)
	if not index then
		return
	end

	local viewportWidth = self._taskScrollViewportWidth
	local itemLeft = (index - 1) * kItemWidth_go_radiotaskitem
	local itemRight = index * kItemWidth_go_radiotaskitem
	local curPosX = -recthelper.getAnchorX(self._goTaskContentTran)

	if itemLeft >= curPosX - 1 and itemRight <= curPosX + viewportWidth + 1 then
		return
	end

	local posX = math.min(itemLeft, math.max(itemRight - viewportWidth, 0))

	recthelper.setAnchorX(self._goTaskContentTran, -posX)
end

function V4a2_WarmUp:onClickTab(mo)
	local curEpisodeId = mo
	local lastEpisodeId = WarmUpModel.instance:getCurSelectedEpisode()

	if lastEpisodeId == curEpisodeId then
		return
	end

	local isOpen, remainDay = self.viewContainer:isEpisodeDayOpen(curEpisodeId)

	if not isOpen then
		GameFacade.showToast(ToastEnum.V2a0WarmupEpisodeNotOpen, remainDay)
		AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

		return
	end

	if not self.viewContainer:isEpisodeReallyOpen(curEpisodeId) then
		GameFacade.showToast(ToastEnum.V2a0WarmupEpisodeLock)
		AudioMgr.instance:trigger(AudioEnum.UI.UI_Common_Click)

		return
	end

	AudioMgr.instance:trigger(AudioEnum.Talent.play_ui_resonate_close)
	AudioMgr.instance:trigger(AudioEnum4_2.WarmUp.stop_ui_xianjing_crystal_loop)
	self.viewContainer:switchTabWithAnim(curEpisodeId)
end

function V4a2_WarmUp:_refreshRewards()
	local co = self.viewContainer:getEpisodeConfigCur()
	local rewards = split(co.bonus, "|")

	self._rewardCount = #rewards

	for i = 1, self._rewardCount do
		local item = self._rewardItemList[i]

		if not item then
			item = self:_create_WarmUp_rewarditem(i)
			self._rewardItemList[i] = item
		end

		item:onUpdateMO(splitToNumber(rewards[i], "#"))
		item:setActive(true)
	end

	for i = self._rewardCount + 1, #self._rewardItemList do
		self._rewardItemList[i]:setActive(false)
	end
end

function V4a2_WarmUp:openDesc(cb, cbObj)
	local isRecevied, localIsPlay = WarmUpModel.instance:getRLOCCur()

	if isRecevied or localIsPlay then
		if cb then
			cb(cbObj)
		end

		return
	end

	self:_resetTweenDescPos()

	local co = self.viewContainer:getEpisodeConfigCur()
	local duration = math.max(co.time or 0, 1)

	gohelper.setActive(self._goWrongChannel, false)
	gohelper.setActive(self._scroll_TaskDescGo, true)
	AudioMgr.instance:trigger(AudioEnum4_2.WarmUp.play_ui_xianjing_crystal_loop)

	local function _tweenDescDoneCallBack()
		AudioMgr.instance:trigger(AudioEnum4_2.WarmUp.stop_ui_xianjing_crystal_loop)

		if cb then
			cb(cbObj)
		end
	end

	GameUtil.onDestroyViewMember_TweenId(self, "_tweenId")

	self._tweenId = ZProj.TweenHelper.DOTweenFloat(1, 0, duration, self._tweenDescUpdateCb, function()
		self:_tweenDescEndCb(duration, _tweenDescDoneCallBack)
	end, self)
end

local lerp = Mathf.Lerp

function V4a2_WarmUp:_tweenDescUpdateCb(value)
	local bottom = lerp(0, self._taskDescViewportHeight, value)

	self:_setMaskPaddingBottom(bottom)
end

function V4a2_WarmUp:_tweenDescEndCb(maskDurationTime, cb, cbObj)
	local toPosY = self._descHeight - self._taskDescViewportHeight

	if toPosY <= 0 then
		if cb then
			cb(cbObj)
		end

		return
	end

	local duration = toPosY * (maskDurationTime / self._taskDescViewportHeight)

	GameUtil.onDestroyViewMember_TweenId(self, "_movetweenId")

	self._movetweenId = ZProj.TweenHelper.DOLocalMoveY(self._txtTaskContentTran, toPosY, duration, cb, cbObj)
end

function V4a2_WarmUp:_resetTaskContentPos()
	recthelper.setAnchorY(self._txtTaskContentTran, 0)
end

function V4a2_WarmUp:_setMaskPaddingBottom(bottom)
	self._taskDescMask.padding = Vector4(0, bottom, 0, 0)
end

function V4a2_WarmUp:_autoSelectTab()
	local episodeId = WarmUpModel.instance:getCurSelectedEpisode()

	episodeId = episodeId or WarmUpModel.instance:getLatestOpenEpisodeId() or self.viewContainer:getFirstRewardEpisode()

	self.viewContainer:setCurSelectEpisodeIdSlient(episodeId)
	self:_setSelectIndex(self.viewContainer:episode2Index(episodeId))
end

function V4a2_WarmUp:_create_WarmUp_radiotaskitem(index)
	local go = gohelper.cloneInPlace(self._goradiotaskitem)
	local item = V4a2_WarmUp_radiotaskitem.New({
		parent = self,
		baseViewContainer = self.viewContainer
	})

	item:setIndex(index)
	item:init(go)

	return item
end

function V4a2_WarmUp:_create_WarmUp_rewarditem(index)
	local go = gohelper.cloneInPlace(self._gorewarditem)
	local item = V4a2_WarmUp_rewarditem.New({
		parent = self,
		baseViewContainer = self.viewContainer
	})

	item:setIndex(index)
	item:init(go)

	return item
end

function V4a2_WarmUp:_resetTweenDescPos()
	GameUtil.onDestroyViewMember_TweenId(self, "_movetweenId")
	GameUtil.onDestroyViewMember_TweenId(self, "_tweenId")
	self:_resetTaskContentPos()
end

function V4a2_WarmUp:_playAnim(name, cb, cbObj)
	self._animPlayer:Play(name, cb or function()
		return
	end, cbObj)
end

function V4a2_WarmUp:_playQuestionAnim(name, cb, cbObj)
	if not self._goQuestion.activeInHierarchy then
		if cb then
			cb(cbObj)
		end

		return
	end

	self._questionAnimPlayer:Play(name, cb or function()
		return
	end, cbObj)
end

function V4a2_WarmUp:_playSwitchAnim(name)
	if not self._goSwitch.activeInHierarchy then
		return
	end

	self._switchAnimPlayer:Play(name, function()
		return
	end, self)
end

function V4a2_WarmUp:playRewardItemsHasGetAnim()
	for i = 1, self._rewardCount do
		local item = self._rewardItemList[i]

		item:playAnim_hasget()
	end
end

function V4a2_WarmUp:setBlock_scroll(isBlock)
	self._scrollCanvasGroup.blocksRaycasts = not isBlock
end

function V4a2_WarmUp:_setTaskContentToEnd()
	recthelper.setAnchorY(self._txtTaskContentTran, self:_getTaskContentEndPosY())
end

function V4a2_WarmUp:_getTaskContentEndPosY()
	return math.max(0, self._descHeight - self._taskDescViewportHeight)
end

function V4a2_WarmUp:_getOptionGoList()
	return {
		self._gobtn1,
		self._gobtn2,
		self._gobtn3
	}
end

function V4a2_WarmUp:setQuestionPage(isQuestion)
	isQuestion = isQuestion and true or false

	if self._isQuestionPage == isQuestion then
		return
	end

	self._isQuestionPage = isQuestion

	self:_playSwitchAnim(isQuestion and UIAnimationName.Switch or UIAnimationName.Open)

	if isQuestion then
		gohelper.setActive(self._goQuestion, true)
		self:_refreshQuestion()
		AudioMgr.instance:trigger(AudioEnum4_2.WarmUp.play_ui_role_culture_open)
		self:_playQuestionAnim(UIAnimationName.Open)
	else
		self:_playQuestionAnim(UIAnimationName.Close, function()
			gohelper.setActive(self._goQuestion, false)
		end, self)
	end
end

function V4a2_WarmUp:_refreshQuestion()
	local playCO = V3a8_WarmUpConfig.instance:getPlayCO(self.viewContainer:actId(), WarmUpModel.instance:getCurSelectedEpisode())

	if not playCO then
		self._txtQuestion.text = ""

		gohelper.setActive(self._goTips, false)

		return
	end

	self._txtQuestion.text = playCO.issue

	local isDone = WarmUpModel.instance:checkIsDone()

	gohelper.setActive(self._goTips, not isDone)

	local optionGoList = self:_getOptionGoList()

	for i = 1, #optionGoList do
		local item = self._optionItemList[i]

		if not item then
			item = V4a2_WarmUpOptItem.New({
				parent = self,
				baseViewContainer = self.viewContainer
			})

			item:setIndex(i)
			item:init(optionGoList[i])

			self._optionItemList[i] = item
		end

		item:onUpdateMO({
			index = i,
			text = playCO["op" .. i],
			answer = playCO.answer,
			isDone = isDone
		})
	end
end

function V4a2_WarmUp:_onOptionBingo()
	gohelper.setActive(self._goTips, false)
	self.viewContainer:onOptionBingo()
end

return V4a2_WarmUp
