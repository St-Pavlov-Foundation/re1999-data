-- chunkname: @modules/logic/dlc/controller/DLCController.lua

module("modules.logic.dlc.controller.DLCController", package.seeall)

local DLCController = class("DLCController", BaseController)

function DLCController:onInit()
	return
end

function DLCController:reInit()
	return
end

local startNextDownloadDelay = 0.6

function DLCController:addConstEvents()
	DLCDownloadQueueModel.instance:Init()
	DLCCheckResModel.instance:Init()
	DLCCheckResConfigModel.instance:Init()
	self:addEventCb(OptionPackageController.instance, OptionPackageEvent.DownloadProgressRefresh, self._onDownloadProgress, self)
	self:addEventCb(OptionPackageController.instance, OptionPackageEvent.DownladErrorMsg, self._onDownladErrorMsg, self)
	DungeonController.instance:registerCallback(DungeonEvent.OnEndDungeonPush, self._onEndDungeonPush, self)
	ViewMgr.instance:registerCallback(ViewEvent.OnOpenFullViewFinish, self._onOpenFullViewFinish, self, LuaEventSystem.Low)
end

function DLCController:_onDownloadProgress(_, curSize, allSize)
	if self._queuePaused then
		return
	end

	local dlcType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()

	if dlcType then
		DLCTypeInfoModel.instance:updateSize(dlcType, curSize, allSize)
	end
end

function DLCController:_onDownloadFinish()
	local dlcType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()

	if dlcType then
		DLCTypeInfoModel.instance:updateStatus(dlcType, DLCEnum.Status.Downloaded)
	end
end

function DLCController:_onDownladErrorMsg(msgInfo)
	if not msgInfo or msgInfo.finishObj ~= self then
		return
	end

	if self._queuePaused then
		return
	end

	if ViewMgr.instance:isOpen(ViewName.SettingsDLCDownloadView) then
		return
	end

	local forceType = DLCDownloadQueueModel.instance:getForceSetDownloadingDlcType()

	if forceType then
		TaskDispatcher.cancelTask(self._startNextDownloadDlc, self)

		self._nextDownloadDlcType = nil

		DLCController.instance:checkDLCTypeRes(forceType, nil, nil, true)

		return
	end

	local dlcType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()

	if dlcType then
		DLCTypeInfoModel.instance:updateStatus(dlcType, DLCEnum.Status.Pause)
	end

	self:checkNextDownloadDlc()
end

function DLCController:_onEndDungeonPush(msg)
	if not msg or not msg.firstPass then
		return
	end

	local co = DLCConfig.instance:getDLCDownloadCheck(msg.episodeId)

	if not co or not co.dlcList or #co.dlcList == 0 then
		return
	end

	self._pendingDownloadCheck = co
end

function DLCController:_onOpenFullViewFinish(viewName)
	if viewName ~= ViewName.DungeonView then
		return
	end

	local co = self._pendingDownloadCheck

	self._pendingDownloadCheck = nil

	if not co then
		return
	end

	self:_popupDownloadCheck(co.dlcList)
end

function DLCController:_popupDownloadCheck(dlcList)
	local needList = {}

	for i, dlcType in ipairs(dlcList) do
		local infoMO = DLCTypeInfoModel.instance:getDLCTypeInfoMO(dlcType)

		if infoMO then
			local status = infoMO:getStatus()

			if status == DLCEnum.Status.Pause or status == DLCEnum.Status.NotDownload then
				table.insert(needList, dlcType)
			end
		end
	end

	if #needList == 0 then
		return
	end

	local netStr = DeviceModel.instance:getNetworkType() == DeviceEnum.NetWorkType.Wifi and "wifi" or luaLang("dlc_popupdownloadcheck_not_wifi")

	MessageBoxController.instance:showSystemMsgBoxAndSetBtn(MessageBoxIdDefine.ForbidLogin, MsgBoxEnum.BoxType.Yes_No, nil, nil, luaLang("dlc_popupdownloadcheck_later"), "LATER", function()
		self:_startDownloadCheckList(needList)
	end, function()
		self:_addDownloadCheckListToQueue(needList)
	end, nil, self, nil, nil, GameUtil.getSubPlaceholderLuaLangMultParam(luaLang("dlc_popupdownloadcheck"), netStr))
end

function DLCController:_addDownloadCheckListToQueue(dlcList)
	for i, dlcType in ipairs(dlcList) do
		self:addToDownloadQueue(dlcType, true)
	end
end

function DLCController:_startDownloadCheckList(dlcList)
	DLCTypeInfoModel.instance:setRefreshEnable(false)

	for i, dlcType in ipairs(dlcList) do
		local infoMO = DLCTypeInfoModel.instance:getDLCTypeInfoMO(dlcType)

		if infoMO then
			local status = infoMO:getStatus()

			if status == DLCEnum.Status.Pause or status == DLCEnum.Status.NotDownload then
				if DLCDownloadQueueModel.instance:getNowDownloadingDlcType() then
					DLCDownloadQueueModel.instance:addToQueue(dlcType)
				else
					DLCController.instance:checkDLCTypeRes(dlcType, nil, nil, true)
				end
			end
		end
	end

	DLCTypeInfoModel.instance:setRefreshEnable(true)
	DLCTypeInfoModel.instance:refreshActivity()
end

function DLCController:setCheckCallback(callback, callbackObj)
	self._checkCallback = callback
	self._checkCallbackObj = callbackObj

	DLCCheckResModel.instance:reInit()
end

function DLCController:_takeCheckCallback()
	local callback = self._checkCallback
	local callbackObj = self._checkCallbackObj

	self._checkCallback = nil
	self._checkCallbackObj = nil

	return callback, callbackObj
end

function DLCController:_doCheckCallback()
	if not self._queuePaused then
		self:_onDownloadFinish()
	end

	local callback, callbackObj = self:_takeCheckCallback()

	if callback then
		callback(callbackObj)
	end

	ViewMgr.instance:closeView(ViewName.SettingsDLCDownloadView)
	ViewMgr.instance:closeView(ViewName.OptionPackageDownloadView)
	ViewMgr.instance:closeView(ViewName.OptionPackageDownloadView_TOP)

	if self._queuePaused then
		TaskDispatcher.runDelay(self.resumeQueueDownload, self, 0)
	else
		self:checkNextDownloadDlc()
	end
end

function DLCController:checkNextDownloadDlc()
	if self._queuePaused then
		return
	end

	if self._nextDownloadDlcType then
		return
	end

	local dlcType = DLCDownloadQueueModel.instance:getNextDownloadingDlcType()

	if dlcType then
		self._nextDownloadDlcType = dlcType

		TaskDispatcher.runDelay(self._startNextDownloadDlc, self, startNextDownloadDelay)
	end
end

function DLCController:_startNextDownloadDlc()
	local dlcType = self._nextDownloadDlcType

	self._nextDownloadDlcType = nil

	if dlcType then
		if self._queuePaused then
			self._pendingNextDlcType = dlcType

			return
		end

		DLCDownloadQueueModel.instance:getForceSetDownloadingDlcType()
		DLCController.instance:checkDLCTypeRes(dlcType, nil, nil, true)
	end
end

function DLCController:pauseQueueDownload()
	if self._queuePaused then
		return true
	end

	local pausedDlcType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()
	local pendingNext = self._nextDownloadDlcType

	if pausedDlcType == nil and pendingNext == nil then
		return false
	end

	self._queuePaused = true
	self._pausedDlcType = pausedDlcType

	if pausedDlcType and OptionPackageDownloadMgr.instance:pauseDownload() then
		DLCTypeInfoModel.instance:updateStatus(pausedDlcType, DLCEnum.Status.Pause)
	end

	if pendingNext then
		TaskDispatcher.cancelTask(self._startNextDownloadDlc, self)

		self._pendingNextDlcType = pendingNext
		self._nextDownloadDlcType = nil
	end

	return true
end

function DLCController:resumeQueueDownload()
	if not self._queuePaused then
		return
	end

	self._queuePaused = false

	local nowDlcType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()
	local pausedDlcType = self._pausedDlcType

	if nowDlcType and nowDlcType ~= pausedDlcType then
		DLCTypeInfoModel.instance:updateStatus(nowDlcType, DLCEnum.Status.Pause)
	end

	self._pausedDlcType = nil

	local pendingDlcType = self._pendingNextDlcType

	self._pendingNextDlcType = nil

	if pendingDlcType then
		self._nextDownloadDlcType = pendingDlcType

		TaskDispatcher.runDelay(self._startNextDownloadDlc, self, startNextDownloadDelay)

		return
	end

	if pausedDlcType then
		self._nextDownloadDlcType = pausedDlcType

		TaskDispatcher.runDelay(self._startNextDownloadDlc, self, startNextDownloadDelay)
	end

	self:checkNextDownloadDlc()
end

function DLCController:stopDownloadDLCType(dlcType, checkNext)
	local nowDownloadDLCType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()

	DLCDownloadQueueModel.instance:removeToQueue(dlcType)

	local cancelPending = self._nextDownloadDlcType == dlcType

	if cancelPending then
		TaskDispatcher.cancelTask(self._startNextDownloadDlc, self)

		self._nextDownloadDlcType = nil

		DLCDownloadQueueModel.instance:getForceSetDownloadingDlcType()
	end

	DLCTypeInfoModel.instance:updateStatus(dlcType, DLCEnum.Status.Pause)

	if nowDownloadDLCType == dlcType then
		OptionPackageDownloadMgr.instance:StopDownload(true)

		if checkNext then
			self:checkNextDownloadDlc()
		end
	elseif cancelPending and checkNext then
		self:checkNextDownloadDlc()
	end
end

function DLCController:deleteDLCTypeRes(dlcType)
	OptionPackageDownloadMgr.instance:deleteDLCTypeRes(dlcType)
	DLCTypeInfoModel.instance:updateStatus(dlcType, DLCEnum.Status.NotDownload)
end

function DLCController:deleteDLCTypeResByList(dlcTypeList, delFileList)
	for fileName, _ in pairs(delFileList) do
		SLFramework.FileHelper.DeleteFile(SLFramework.FrameworkSettings.PersistentResRootDir .. "/" .. fileName)
		OptionPackageDownloadMgr.instance:delFileLocalHash(fileName)
		SLFramework.ResChecker.Instance:UpdateLoalHashConfig(fileName, "", false)
	end

	for dlcType, v in pairs(dlcTypeList) do
		if v then
			HotUpdateOptionPackageMgr.instance:delLocalPackSetName(dlcType)
			DLCTypeInfoModel.instance:updateStatus(dlcType, DLCEnum.Status.NotDownload)
		end
	end

	SLFramework.ResChecker.Instance:SaveLoalHashConfig()
end

function DLCController:forceSetDownloadingDlcType(dlcType)
	if DLCDownloadQueueModel.instance:getNowDownloadingDlcType() == dlcType then
		return
	end

	if DLCDownloadQueueModel.instance:getNowDownloadingDlcType() then
		OptionPackageDownloadMgr.instance:StopDownload(true)
	end

	DLCDownloadQueueModel.instance:forceSetDownloadingDlcType(dlcType)
	TaskDispatcher.cancelTask(self._startNextDownloadDlc, self)

	if self._nextDownloadDlcType then
		table.insert(DLCDownloadQueueModel.instance.downloadQueue, 1, self._nextDownloadDlcType)

		self._nextDownloadDlcType = nil
	end

	DLCDownloadQueueModel.instance:setDownloadingDlcType(dlcType)
	DLCTypeInfoModel.instance:updateStatus(dlcType, DLCEnum.Status.Downloading)

	self._nextDownloadDlcType = dlcType

	TaskDispatcher.runDelay(self._startNextDownloadDlc, self, startNextDownloadDelay)
end

function DLCController:addToDownloadQueue(dlcType, skipCheck)
	local dlcMO = DLCTypeInfoModel.instance:getDLCTypeInfoMO(dlcType)

	if not dlcMO then
		return
	end

	if skipCheck then
		DLCDownloadQueueModel.instance:addToQueue(dlcType)
	else
		local needDownloadSize, size, units = OptionPackageHelper.getLeftSizeMBorGB(dlcMO:getNeedDownloadSize(), 0)
		local tipsStr = formatLuaLang("dlc_addToDownloadQueue", needDownloadSize, units)
		local msgBoxType = MsgBoxEnum.BoxType.Yes_No

		MessageBoxController.instance:showSystemMsgBox(MessageBoxIdDefine.ForbidLogin, msgBoxType, function()
			DLCDownloadQueueModel.instance:addToQueue(dlcType)
		end, nil, nil, self, nil, nil, tipsStr)
	end
end

function DLCController:checkDLCTypeRes(dlcType, callback, callbackObj, skipCheck)
	self:setCheckCallback(callback, callbackObj)

	local diffList, allSize, dlcTypeList = OptionPackageDownloadMgr.instance:getDLCDiff(dlcType)

	if allSize > 0 then
		local needDownloadSize, size, units = OptionPackageHelper.getLeftSizeMBorGB(allSize, 0)
		local msgBoxType = MsgBoxEnum.BoxType.Yes_No

		if skipCheck then
			DLCDownloadQueueModel.instance:setDownloadingDlcType(dlcType)
			DLCTypeInfoModel.instance:updateStatus(dlcType, DLCEnum.Status.Downloading)
			OptionPackageDownloadMgr.instance:startDownload(dlcType, diffList, dlcTypeList, self._doCheckCallback, self)
		else
			local tipsStr = formatLuaLang("dlc_checkRes_2", needDownloadSize, units)

			MessageBoxController.instance:showSystemMsgBox(MessageBoxIdDefine.ForbidLogin, msgBoxType, function()
				DLCDownloadQueueModel.instance:setDownloadingDlcType(dlcType)
				DLCTypeInfoModel.instance:updateStatus(dlcType, DLCEnum.Status.Downloading)
				OptionPackageDownloadMgr.instance:startDownload(dlcType, diffList, dlcTypeList, self._doCheckCallback, self)
			end, nil, nil, self, nil, nil, tipsStr)
		end
	else
		DLCTypeInfoModel.instance:updateStatus(dlcType, DLCEnum.Status.Downloaded)
		HotUpdateOptionPackageMgr.instance:addLocalPackSetName(dlcType)
		self:_doCheckCallback()
	end
end

function DLCController:checkDLCTypeRes_enter(dlcType, callback, callbackObj, skipCheck, callback_no, callbackObj_no)
	local data = {}

	data.dlcType = dlcType

	if DLCDownloadQueueModel.instance:getNowDownloadingDlcType() == dlcType then
		ViewMgr.instance:openView(ViewName.SettingsDLCDownloadView, data)

		return
	end

	local diffList, allSize, dlcTypeList = OptionPackageDownloadMgr.instance:getDLCDiff(dlcType)

	if allSize > 0 then
		local needDownloadSize, size, units = OptionPackageHelper.getLeftSizeMBorGB(allSize, 0)

		if skipCheck then
			self:forceSetDownloadingDlcType(dlcType)
			ViewMgr.instance:openView(ViewName.SettingsDLCDownloadView, data)
		else
			local tipsStr = formatLuaLang("checkdlctyperes_enter", needDownloadSize, units)

			MessageBoxController.instance:showSystemMsgBoxAndSetBtn(MessageBoxIdDefine.ForbidLogin, MsgBoxEnum.BoxType.Yes_No, luaLang("dlc_download_full"), "DOWNLOAD", luaLang("dlc_download_skip"), "CONTINUE", function()
				self:forceSetDownloadingDlcType(dlcType)
				ViewMgr.instance:openView(ViewName.SettingsDLCDownloadView, data)
			end, callback_no, nil, self, callbackObj_no, nil, tipsStr)
		end
	else
		DLCTypeInfoModel.instance:updateStatus(dlcType, DLCEnum.Status.Downloaded)
		HotUpdateOptionPackageMgr.instance:addLocalPackSetName(dlcType)

		if callback then
			callback(callbackObj)
		end
	end
end

function DLCController:checkEpisodeRes(episodeId, callback, callbackObj)
	self:setCheckCallback(callback, callbackObj)
	DLCCheckResConfigModel.instance:ensureEpisodeLoaded(episodeId, function()
		local ref = DLCCheckResConfigModel.instance:getEpisodeRef(episodeId)

		if not ref then
			logError("DLC检查资源配置中不存在 episode: " .. tostring(episodeId))
			self:_checkRes()

			return
		end

		local total = #ref.battles + #ref.stories

		if total == 0 then
			self:_checkRes()

			return
		end

		local done = 0

		local function onOneLoaded()
			done = done + 1

			if done == total then
				self:_checkRes(MsgBoxEnum.BoxType.Yes_No)
			end
		end

		for _, battleId in ipairs(ref.battles) do
			DLCCheckResConfigModel.instance:ensureBattleLoaded(battleId, function()
				self:_addCheckRes(DLCCheckResConfigModel.instance:getBattleRes(battleId))
				onOneLoaded()
			end)
		end

		for _, storyId in ipairs(ref.stories) do
			DLCCheckResConfigModel.instance:ensureStoryLoaded(storyId, function()
				self:_addCheckRes(DLCCheckResConfigModel.instance:getStoryRes(storyId))
				onOneLoaded()
			end)
		end
	end)
end

function DLCController:checkplayStoriesRes(storyIds, callback, callbackObj)
	if callback then
		self:setCheckCallback(callback, callbackObj)
	end

	local total = #storyIds

	if total == 0 then
		self:_checkRes()

		return
	end

	local done = 0

	for _, storyId in ipairs(storyIds) do
		DLCCheckResConfigModel.instance:ensureStoryLoaded(storyId, function()
			local res = DLCCheckResConfigModel.instance:getStoryRes(storyId)

			if not res then
				logError("DLC检查资源配置中不存在 story: " .. tostring(storyId))
			end

			self:_addCheckRes(res)

			done = done + 1

			if done == total then
				self:_checkRes()
			end
		end)
	end
end

function DLCController:checktBattleRes(battleId, callback, callbackObj)
	if callback then
		self:setCheckCallback(callback, callbackObj)
	end

	DLCCheckResConfigModel.instance:ensureBattleLoaded(battleId, function()
		local res = DLCCheckResConfigModel.instance:getBattleRes(battleId)

		if not res then
			logError("DLC检查资源配置中不存在 battle: " .. tostring(battleId))
		end

		self:_addCheckRes(res)
		self:_checkRes()
	end)
end

function DLCController:_addCheckRes(res)
	if not res then
		return
	end

	for _, path in ipairs(res.assets or {}) do
		DLCCheckResModel.instance:addAssets(path)
	end

	for _, videoName in ipairs(res.media or {}) do
		DLCCheckResModel.instance:addVideo(langVideoUrl(videoName))
	end

	for _, audioName in ipairs(res.audio or {}) do
		DLCCheckResModel.instance:addAudio(audioName)
	end

	for _, audioName in ipairs(res.audioLang or {}) do
		DLCCheckResModel.instance:addAudioLang(audioName)
	end
end

function DLCController:checkRes(resList, callback, callbackObj, msgBoxType)
	self:setCheckCallback(callback, callbackObj)

	for _, path in ipairs(resList) do
		DLCCheckResModel.instance:addAssets(path)
	end

	self:_checkRes(msgBoxType)
end

function DLCController:_checkRes(msgBoxType)
	local size = DLCCheckResModel.instance:getSize()

	if size > 0 then
		logNormal("缺失资源大小:" .. size)

		local needDownloadSize, size, units = OptionPackageHelper.getLeftSizeMBorGB(size, 0)
		local tipsStr = formatLuaLang("dlc_checkRes", needDownloadSize, units)

		msgBoxType = msgBoxType or MsgBoxEnum.BoxType.Yes

		MessageBoxController.instance:showSystemMsgBox(MessageBoxIdDefine.ForbidLogin, msgBoxType, self._downLoadRes, nil, nil, self, nil, nil, tipsStr)
	else
		local callback, callbackObj = self:_takeCheckCallback()

		if callback then
			callback(callbackObj)
		end
	end
end

function DLCController:_downLoadRes()
	self:pauseQueueDownload()

	self._enterResDownloadParams = {
		DLCCheckResModel.instance:getABassetList(),
		DLCCheckResModel.instance:getNoABassetList()
	}

	ViewMgr.instance:openView(ViewName.OptionPackageDownloadView_TOP)
	TaskDispatcher.runDelay(self._startEnterResDownload, self, startNextDownloadDelay)
end

function DLCController:_startEnterResDownload()
	local params = self._enterResDownloadParams

	self._enterResDownloadParams = nil

	OptionPackageDownloadMgr.instance:startDownloadLua(params[1], params[2], self._doCheckCallback, self)
end

function DLCController.fixSizeStr(size)
	local ret = size / HotUpdateMgr.MB_SIZE
	local units = "MB"

	if ret < 1 then
		ret = size / HotUpdateMgr.KB_SIZE
		units = "KB"

		if ret < 0.01 and ret > 0 then
			ret = 0.01
		end
	end

	ret = ret - ret % 0.01

	return string.format("%.2f %s", ret, units)
end

DLCController.instance = DLCController.New()

return DLCController
