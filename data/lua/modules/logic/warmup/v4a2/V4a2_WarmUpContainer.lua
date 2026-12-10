-- chunkname: @modules/logic/warmup/v4a2/V4a2_WarmUpContainer.lua

module("modules.logic.warmup.v4a2.V4a2_WarmUpContainer", package.seeall)

local V4a2_WarmUpContainer = class("V4a2_WarmUpContainer", Activity125WarmUpViewBaseContainer)
local StateEpisode = WarmUpEnum.EpisodeState

function V4a2_WarmUpContainer:buildViews()
	self._warmUp = V4a2_WarmUp.New()
	self._warmUpLeftView = V4a2_WarmUpLeftView.New()

	return {
		self._warmUp,
		self._warmUpLeftView
	}
end

function V4a2_WarmUpContainer:onContainerInit()
	self._needWaitCount = 0
	self._isWaitingPlayHasGetAnim = false
	self._unlockAnimEpisodes = {}

	V4a2_WarmUpContainer.super.onContainerInit(self)
end

function V4a2_WarmUpContainer:onContainerOpen()
	self._warmUp:setBlock_scroll(false)
	V4a2_WarmUpContainer.super.onContainerOpen(self)

	if self._needWaitCount > 0 then
		self:tryTweenDesc()
	end
end

function V4a2_WarmUpContainer:onContainerClose()
	UIBlockMgrExtend.setNeedCircleMv(true)
	V4a2_WarmUpContainer.super.onContainerClose(self)
end

function V4a2_WarmUpContainer:onContainerDestroy()
	self:setCurSelectEpisodeIdSlient(nil)

	self._needWaitCount = 0
	self._isPlaying = false

	AudioMgr.instance:trigger(AudioEnum.UI.Stop_UI_Bus)
	V4a2_WarmUpContainer.super.onContainerDestroy(self)
end

function V4a2_WarmUpContainer:onContainerCloseFinish()
	self:_play_stop_UI_Bus()
end

function V4a2_WarmUpContainer:onDataUpdateFirst()
	self._warmUp:onDataUpdateFirst()

	local episodeId = WarmUpModel.instance:getCurSelectedEpisode()
	local episodeState = WarmUpModel.instance:getEpisodeState(episodeId)

	if episodeState ~= StateEpisode.SwipeDone then
		local isDone = WarmUpModel.instance:checkIsDone()

		self:setQuestionPage(not isDone)
	end
end

function V4a2_WarmUpContainer:onDataUpdate()
	self._warmUp:onDataUpdate()
	self._warmUpLeftView:onDataUpdate()

	local episodeId = WarmUpModel.instance:getCurSelectedEpisode()
	local episodeState = WarmUpModel.instance:getEpisodeState(episodeId)

	if episodeState ~= StateEpisode.SwipeDone then
		local isDone = WarmUpModel.instance:checkIsDone()

		self:setQuestionPage(not isDone)
	end
end

function V4a2_WarmUpContainer:onDataUpdateDoneFirst()
	self:tryTweenDesc()
end

function V4a2_WarmUpContainer:onSwitchEpisode()
	self._isWaitingPlayHasGetAnim = false

	self:_play_stop_UI_Bus()
	self._warmUp:setBlock_scroll(false)
	self._warmUp:onSwitchEpisode()
	self._warmUpLeftView:onSwitchEpisode()

	local episodeId = WarmUpModel.instance:getCurSelectedEpisode()
	local episodeState = WarmUpModel.instance:getEpisodeState(episodeId)

	if episodeState ~= StateEpisode.SwipeDone then
		local isDone = WarmUpModel.instance:checkIsDone()

		self:setQuestionPage(not isDone)
	end
end

function V4a2_WarmUpContainer:onUpdateActivity()
	if self._isPlaying then
		self:setLocalIsPlayCur()
		self._warmUp:onUpdateActivity()

		self._isPlaying = false
	end
end

function V4a2_WarmUpContainer:episode2Index(episodeId)
	return episodeId
end

function V4a2_WarmUpContainer:switchTabWithAnim(curEpisodeId)
	self._isPlaying = false

	if not curEpisodeId then
		return
	end

	self:setCurSelectEpisodeIdSlient(curEpisodeId)
	Activity125Controller.instance:dispatchEvent(Activity125Event.SwitchEpisode)
end

function V4a2_WarmUpContainer:sendFinishAct125EpisodeRequest(...)
	self._isWaitingPlayHasGetAnim = true

	V4a2_WarmUpContainer.super.sendFinishAct125EpisodeRequest(self, ...)
end

function V4a2_WarmUpContainer:onCloseViewFinish(viewName)
	if viewName ~= ViewName.CommonPropView then
		return
	end

	self._warmUp:playRewardItemsHasGetAnim()

	self._isWaitingPlayHasGetAnim = false
end

function V4a2_WarmUpContainer:isWaitingPlayHasGetAnim()
	return self._isWaitingPlayHasGetAnim
end

function V4a2_WarmUpContainer:setUnlockAnimPlaying(episodeId, isPlaying)
	self._unlockAnimEpisodes[episodeId] = isPlaying or nil

	if isPlaying then
		return
	end

	self._warmUpLeftView:onDataUpdate()
end

function V4a2_WarmUpContainer:isUnlockAnimPlaying(episodeId)
	return self._unlockAnimEpisodes[episodeId] == true
end

function V4a2_WarmUpContainer:tryTweenDesc()
	self._needWaitCount = 0

	local isRecevied, localIsPlay = WarmUpModel.instance:getRLOCCur()
	local isDone = WarmUpModel.instance:checkIsDone()

	if isRecevied or localIsPlay or not isDone then
		return
	end

	self:setLocalIsPlayCurByUser()
	self:openDesc()
end

function V4a2_WarmUpContainer:openDesc()
	self._warmUp:setBlock_scroll(true)
	self:addNeedWaitCount()
	self._warmUp:openDesc(function()
		self._isPlaying = false

		self:onAnimDone()
		self._warmUp:setBlock_scroll(false)
		AudioMgr.instance:trigger(AudioEnum.UI.play_ui_wulu_atticletter_write_stop)
	end)
end

function V4a2_WarmUpContainer:addNeedWaitCount()
	self._needWaitCount = (self._needWaitCount or 0) + 1
end

function V4a2_WarmUpContainer:onAnimDone()
	self._needWaitCount = self._needWaitCount - 1

	if self._needWaitCount > 0 then
		return
	end

	self:setLocalIsPlayCur()
	self._warmUp:_refresh()
end

function V4a2_WarmUpContainer:saveStateDone(episodeId, isDone)
	WarmUpModel.instance:saveEpisodeState(episodeId, isDone and StateEpisode.Done or StateEpisode.None)

	if isDone then
		self:onAnimDone()
	end
end

function V4a2_WarmUpContainer:setLocalIsPlayCurByUser()
	self._isPlaying = true
end

function V4a2_WarmUpContainer:_play_stop_UI_Bus()
	if not self._isPlaying then
		AudioMgr.instance:trigger(AudioEnum.UI.play_ui_wulu_atticletter_write_stop)
	end
end

function V4a2_WarmUpContainer:setQuestionPage(isShow)
	self._warmUpLeftView:setCardsVisible(not isShow)
	self._warmUp:setQuestionPage(isShow)
end

function V4a2_WarmUpContainer:showQuestionPage()
	self:setQuestionPage(true)
end

function V4a2_WarmUpContainer:onOptionBingo()
	self._warmUp:setQuestionPage(false)
	self._warmUpLeftView:playReveal()
end

return V4a2_WarmUpContainer
