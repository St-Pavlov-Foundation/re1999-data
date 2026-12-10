-- chunkname: @modules/logic/versionactivity4_2/enter/view/VersionActivity4_2EnterBgmView.lua

module("modules.logic.versionactivity4_2.enter.view.VersionActivity4_2EnterBgmView", package.seeall)

local VersionActivity4_2EnterBgmView = class("VersionActivity4_2EnterBgmView", BaseView)

function VersionActivity4_2EnterBgmView:onInitView()
	if self._editableInitView then
		self:_editableInitView()
	end
end

function VersionActivity4_2EnterBgmView:addEvents()
	self:addEventCb(VersionActivityBaseController.instance, VersionActivityEnterViewEvent.SelectActId, self.onSelectActId, self, LuaEventSystem.Low)
	self:addEventCb(VideoController.instance, VideoEvent.OnVideoPlayFinished, self._onVideoFinished, self, LuaEventSystem.Low)
end

function VersionActivity4_2EnterBgmView:removeEvents()
	self:removeEventCb(VersionActivityBaseController.instance, VersionActivityEnterViewEvent.SelectActId, self.onSelectActId, self, LuaEventSystem.Low)
	self:removeEventCb(VideoController.instance, VideoEvent.OnVideoPlayFinished, self._onVideoFinished, self, LuaEventSystem.Low)
end

function VersionActivity4_2EnterBgmView:_editableInitView()
	self:initActHandle()
end

function VersionActivity4_2EnterBgmView:initActHandle()
	if not self.actHandleDict then
		self.actHandleDict = {}
	end
end

function VersionActivity4_2EnterBgmView:onOpen()
	local activitySettingList = self.viewParam.activitySettingList or {}
	local defaultIndex = VersionActivityEnterHelper.getTabIndex(activitySettingList, self.viewParam.jumpActId)
	local actSetting = activitySettingList[defaultIndex]
	local actId = VersionActivityEnterHelper.getActId(actSetting)

	self._isFirstOpenMainAct = actId == VersionActivity4_2Enum.ActivityId.Dungeon

	self:modifyBgm(actId)

	self._isFirstOpenMainAct = false
end

function VersionActivity4_2EnterBgmView:onSelectActId(actId)
	self:modifyBgm(actId)
end

function VersionActivity4_2EnterBgmView:modifyBgm(actId)
	self._isMainAct = actId == VersionActivity4_2Enum.ActivityId.Dungeon

	local delayTime = 0

	self._waitVideoBgm = nil

	if self._isMainAct then
		AudioBgmManager.instance:modifyAndPlay(AudioBgmEnum.Layer.VersionActivity4_2Main, 0, AudioEnum.Bgm.Stop_LeiMiTeBeiBgm)

		self.playingActId = nil
		self.bgmId = nil

		if self._isFirstOpenMainAct then
			self._isFirstOpenMainAct = false
			delayTime = 3.5

			if self.viewParam.playVideo and not self.viewParam.isExitFight then
				delayTime = VersionActivity4_2Enum.VideoBgmLength
				self._waitVideoBgm = true
			end
		else
			delayTime = 1
		end
	end

	self._actId = actId

	TaskDispatcher.cancelTask(self._doModifyBgm, self)
	TaskDispatcher.runDelay(self._doModifyBgm, self, delayTime)
end

function VersionActivity4_2EnterBgmView:_onVideoFinished(reason)
	if reason ~= VideoEnum.FinishReason.Skipped and reason ~= VideoEnum.FinishReason.OverTime then
		return
	end

	AudioMgr.instance:trigger(AudioEnum4_2.EnterView.stop_1)

	if not self._waitVideoBgm then
		return
	end

	self._waitVideoBgm = nil

	TaskDispatcher.cancelTask(self._doModifyBgm, self)
	self:_doModifyBgm()
end

function VersionActivity4_2EnterBgmView:_doModifyBgm()
	self._waitVideoBgm = nil

	local modifyFunc = self.actHandleDict[self._actId] or self.defaultBgmHandle

	modifyFunc(self, self._actId)
end

function VersionActivity4_2EnterBgmView:defaultBgmHandle(actId)
	if self.playingActId == actId then
		return
	end

	self.playingActId = actId

	local bgmId = ActivityConfig.instance:getActivityEnterViewBgm(actId)

	if bgmId == 0 then
		logError("actId : " .. tostring(actId) .. " 没有配置背景音乐")

		bgmId = AudioEnum.Bgm.Act2_0DungeonBgm
	end

	if not self._isMainAct and bgmId == self.bgmId then
		return
	end

	self.bgmId = bgmId

	local layer = AudioBgmEnum.Layer.VersionActivity4_2Main

	if actId == VersionActivity4_2Enum.ActivityId.Tac then
		AudioBgmManager.instance:setSwitchData(layer, "wanfa_music", "state1")
	else
		AudioBgmManager.instance:setSwitchData(layer)
	end

	AudioBgmManager.instance:modifyBgmAudioId(layer, bgmId)
end

function VersionActivity4_2EnterBgmView:onClose()
	self._waitVideoBgm = nil

	TaskDispatcher.cancelTask(self._doModifyBgm, self)
	AudioMgr.instance:trigger(AudioEnum4_2.EnterView.stop_1)
end

return VersionActivity4_2EnterBgmView
