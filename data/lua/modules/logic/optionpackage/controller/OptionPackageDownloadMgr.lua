-- chunkname: @modules/logic/optionpackage/controller/OptionPackageDownloadMgr.lua

module("modules.logic.optionpackage.controller.OptionPackageDownloadMgr", package.seeall)

local OptionPackageDownloadMgr = class("OptionPackageDownloadMgr", BaseController)

OptionPackageDownloadMgr.instance = OptionPackageDownloadMgr.New()

function OptionPackageDownloadMgr:useLuaCheck()
	return self._useLuaCheck
end

function OptionPackageDownloadMgr:initResInfo()
	if ProjBooter.instance:isUseBigZip() then
		return
	end

	self._useLuaCheck = true

	local url, backupUrl = GameUrlConfig.getMassHotUpdateUrl()
	local gameId = SDKMgr.instance:getGameId()

	url = url .. "/" .. gameId
	backupUrl = backupUrl .. "/" .. gameId

	SLFramework.GameUpdate.MassHotUpdate.Instance:SetUrlAndBackupUrl(url, backupUrl)

	if self._useLuaCheck then
		if GameResMgr.IsFromEditorDir then
			local resInfoPath = "configs/resinfo.json"

			loadNonAbAsset(resInfoPath, SLFramework.AssetType.TEXT, self._onLoadResinfo, self)
		else
			local resInfoPath = "configs/resinfo" .. SLFramework.FrameworkSettings.DataExt

			loadNonAbAsset(resInfoPath, SLFramework.AssetType.DATA, self._onLoadResinfo, self)
		end
	else
		SLFramework.ResChecker.Instance:CheckAllResFast()
	end
end

function OptionPackageDownloadMgr:_onLoadResinfo(assetItem)
	local jsonString = GameResMgr.IsFromEditorDir and assetItem.TextAsset or SLFramework.GameUpdate.UnityZipUtil.UnzipStr(assetItem.DataAsset)
	local remoteJson = cjson.decode(jsonString)

	self:refreshFileLocalHash()

	self._allFileRemoteInfo = {}
	self._dlcFileListDic = {}
	self._mainFileDict = {}
	self._fileDlcRefDict = {}

	local remoteDlcDic = remoteJson[SLFramework.ResChecker.KEY_DLC]

	for dlcType, v in pairs(remoteDlcDic) do
		local fileList = {}

		for key, value in pairs(v) do
			table.insert(fileList, key)

			self._allFileRemoteInfo[key] = value

			local ref = self._fileDlcRefDict[key]

			if ref == nil then
				self._fileDlcRefDict[key] = dlcType
			elseif type(ref) == "string" then
				self._fileDlcRefDict[key] = {
					[ref] = true,
					[dlcType] = true
				}
			else
				ref[dlcType] = true
			end
		end

		self._dlcFileListDic[dlcType] = fileList
	end

	local remoteMainDic = remoteJson[SLFramework.ResChecker.KEY_MAIN]

	if remoteMainDic then
		for dlcType, v in pairs(remoteMainDic) do
			local fileList = {}

			for key, value in pairs(v) do
				table.insert(fileList, key)

				self._allFileRemoteInfo[key] = value
				self._mainFileDict[key] = true
			end

			if dlcType ~= SLFramework.ResChecker.KEY_BASE_RES then
				self._dlcFileListDic[dlcType] = fileList
			end
		end
	end
end

function OptionPackageDownloadMgr:refreshFileLocalHash()
	local jsonString = SLFramework.FileHelper.ReadText(ResCheckMgr.instance._loaclHashPath)

	self._allFileLocalHash = string.nilorempty(jsonString) and {} or cjson.decode(jsonString)
end

function OptionPackageDownloadMgr:updateFileLocalHash(fileName, hash)
	self._allFileLocalHash[fileName] = hash
end

function OptionPackageDownloadMgr:delFileLocalHash(fileName)
	self._allFileLocalHash[fileName] = nil
end

function OptionPackageDownloadMgr:checkHashFast(fileName)
	if GameResMgr.IsFromEditorDir then
		return true
	elseif self._allFileRemoteInfo[fileName] then
		return self._allFileRemoteInfo[fileName].md5 == self._allFileLocalHash[fileName]
	else
		logError("OptionPackageDownloadMgr:checkHashFast Error", fileName)

		return true
	end
end

function OptionPackageDownloadMgr:getFileSize(fileName)
	return self._allFileRemoteInfo[fileName].size
end

function OptionPackageDownloadMgr:getPackageDLCList(packageName)
	local dlcTypeList = {}
	local langStrList = {}

	tabletool.addValues(langStrList, OptionPackageEnum.NeedPackLangList)

	local forecSelect = HotUpdateVoiceMgr.ForceSelect or {}
	local defaultVoiceLang = GameConfig:GetDefaultVoiceShortcut()
	local curVoiceLang = GameConfig:GetCurVoiceShortcut()

	if not tabletool.indexOf(langStrList, defaultVoiceLang) then
		table.insert(langStrList, defaultVoiceLang)
	end

	for langStr, _ in pairs(forecSelect) do
		if not tabletool.indexOf(langStrList, langStr) then
			table.insert(langStrList, langStr)
		end
	end

	if not tabletool.indexOf(langStrList, curVoiceLang) then
		table.insert(langStrList, curVoiceLang)
	end

	if langStrList and #langStrList > 0 then
		local langPackList = HotUpdateOptionPackageMgr.instance:formatLangPackList(langStrList, {
			packageName
		})

		tabletool.addValues(dlcTypeList, langPackList)
	end

	return dlcTypeList
end

function OptionPackageDownloadMgr:_getAllLangPackList(packageName)
	local langStrList = {}

	tabletool.addValues(langStrList, OptionPackageEnum.NeedPackLangList)
	tabletool.addValues(langStrList, HotUpdateVoiceMgr.instance:getSupportVoiceLangs())

	return HotUpdateOptionPackageMgr.instance:formatLangPackList(langStrList, {
		packageName
	})
end

function OptionPackageDownloadMgr:getDLCDiff(packageName)
	local dlcTypeList = self:getPackageDLCList(packageName)
	local diffList, allSize = self:checkLocalHash(dlcTypeList)

	return diffList, allSize, dlcTypeList
end

function OptionPackageDownloadMgr:checkDlcTotalSize(dlcType)
	local dlcTypeList = self:getPackageDLCList(dlcType)
	local allSize = 0

	for i, v in pairs(dlcTypeList) do
		local fileList = self._dlcFileListDic[v]

		if fileList then
			for n, fileName in pairs(fileList) do
				allSize = allSize + self:getFileSize(fileName)
			end
		end
	end

	return allSize
end

function OptionPackageDownloadMgr:checkLocalHash(dlcTypeList)
	local diffList = {}
	local allSize = 0

	if self._useLuaCheck then
		for i, v in pairs(dlcTypeList) do
			local fileList = self._dlcFileListDic[v]

			if fileList then
				for n, fileName in pairs(fileList) do
					if self:checkHashFast(fileName) == false then
						table.insert(diffList, fileName)

						allSize = allSize + self:getFileSize(fileName)
					end
				end
			end
		end
	else
		SLFramework.ResChecker.Instance:CheckAllResFast()

		allSize = SLFramework.ResChecker.Instance:GetUnmatchResSize(dlcTypeList)
		allSize = tonumber(tostring(allSize))
	end

	return diffList, allSize
end

function OptionPackageDownloadMgr:GetUnmatchResSize(dlcType)
	local allSize = 0

	if self._useLuaCheck then
		local fileList = self._dlcFileListDic[dlcType]

		if fileList then
			for n, fileName in pairs(fileList) do
				if self:checkHashFast(fileName) == false then
					allSize = allSize + self:getFileSize(fileName)
				end
			end
		end
	else
		allSize = SLFramework.ResChecker.Instance:GetUnmatchResSize(dlcType)
		allSize = tonumber(tostring(allSize))
	end

	return allSize
end

function OptionPackageDownloadMgr:startDownload(packSetName, fileList, dlcTypeList, onFinish, finishObj)
	self._packSetName = packSetName
	SLFramework.GameUpdate.MassHotUpdate.Instance.useBackground = false
	self._onDownloadFinish = onFinish
	self._onDownloadFinishObj = finishObj

	self:_setupDownload()

	if self._useLuaCheck then
		SLFramework.GameUpdate.MassHotUpdate.Instance:SetLoadFilesLua(fileList)
	else
		SLFramework.ResChecker.Instance:LoadUnmatchRes(dlcTypeList)
	end

	SLFramework.GameUpdate.MassHotUpdate.Instance:StartLoad()

	local allSize = SLFramework.GameUpdate.MassHotUpdate.Instance:GetAllSize()

	self._allSize = tonumber(tostring(allSize))
end

function OptionPackageDownloadMgr:startDownloadLua(fileList, nonABList, onFinish, finishObj)
	self._packSetName = nil
	self._onDownloadFinish = onFinish
	self._onDownloadFinishObj = finishObj
	SLFramework.GameUpdate.MassHotUpdate.Instance.useBackground = false

	self:_setupDownload()
	SLFramework.GameUpdate.MassHotUpdate.Instance:SetLoadResLua(fileList, nonABList)
	SLFramework.GameUpdate.MassHotUpdate.Instance:StartLoad()

	local allSize = SLFramework.GameUpdate.MassHotUpdate.Instance:GetAllSize()

	self._allSize = tonumber(tostring(allSize))
end

function OptionPackageDownloadMgr:_setupDownload()
	self:clear()

	self._statHotUpdatePerList = {}
	self._statHotUpdatePerList[1] = {
		0,
		"start"
	}
	self._statHotUpdatePerList[2] = {
		0.5,
		"50%"
	}
	self._statHotUpdatePerList[3] = {
		1,
		"100%"
	}
	self._statHotUpdatePerNum = #self._statHotUpdatePerList
	self._nowStatHotUpdatePerIndex = 1
	self._downLoadStartTime = math.floor(Time.realtimeSinceStartup * 1000)
	self.eventDispatcher = SLFramework.GameLuaEventDispatcher.Instance

	self.eventDispatcher:AddListener(self.eventDispatcher.MassHotUpdate_DownloadFinish, self.onDownloadFinish, self)
	self.eventDispatcher:AddListener(self.eventDispatcher.MassHotUpdate_Progress, self.onDownloadProgress, self)
	self.eventDispatcher:AddListener(self.eventDispatcher.MassHotUpdate_NotEnoughDiskSpace, self._onDiskSpaceNotEnough, self)
	self.eventDispatcher:AddListener(self.eventDispatcher.MassHotUpdate_OneFileDownloadFinish, self.onOneFileDownloadFinish, self)
	self.eventDispatcher:AddListener(204, self.onDownloadNumProgress, self)

	self._allSize = 0
	self._lastRecvSize = 0
	self._isDownloading = true
	self._userStop = false
	self._setupVersion = (self._setupVersion or 0) + 1
end

function OptionPackageDownloadMgr:_finish()
	if self._packSetName then
		HotUpdateOptionPackageMgr.instance:addLocalPackSetName(self._packSetName)
	end

	self:clear()

	if not self._useLuaCheck then
		SLFramework.ResChecker.Instance:CheckAllResFast()
	end

	if self._onDownloadFinish then
		self._onDownloadFinish(self._onDownloadFinishObj)
	end

	OptionPackageController.instance:dispatchEvent(OptionPackageEvent.DownloadFinish)
end

function OptionPackageDownloadMgr:clear()
	self._isDownloading = false

	if self.eventDispatcher then
		self.eventDispatcher:RemoveListener(self.eventDispatcher.MassHotUpdate_DownloadFinish)
		self.eventDispatcher:RemoveListener(self.eventDispatcher.MassHotUpdate_Progress)
		self.eventDispatcher:RemoveListener(self.eventDispatcher.MassHotUpdate_NotEnoughDiskSpace)
		self.eventDispatcher:RemoveListener(self.eventDispatcher.MassHotUpdate_OneFileDownloadFinish)
		self.eventDispatcher:RemoveListener(204)
	end
end

function OptionPackageDownloadMgr:onOneFileDownloadFinish(downloadInfo, succ, failError, errorMsg)
	if self._useLuaCheck and succ then
		self:updateFileLocalHash(downloadInfo.fileName, downloadInfo.hash)
	end
end

function OptionPackageDownloadMgr:onDownloadFinish(failedFileCount, failSize, errorCodeList, errorMsgList)
	local userStop = self._userStop

	self._userStop = false

	if self._stopSetupVersion then
		if self._stopSetupVersion ~= self._setupVersion then
			self._stopSetupVersion = nil

			return
		end

		self._stopSetupVersion = nil
	end

	failSize = tonumber(tostring(failSize))

	local recvSize = self._allSize - failSize

	logNormal("OptionPackageDownloadMgr:onDownloadFinish  :    recvSize = " .. recvSize .. "    failSize = " .. failSize)

	self._lastRecvSize = recvSize

	self:refreshFileLocalHash()

	if failedFileCount == 0 then
		self:_finish()
	elseif userStop then
		self:clear()
	else
		local ErrorDefine = SLFramework.GameUpdate.FailError
		local failedTip, count
		local mainCode = 0

		if errorCodeList.Count > 0 then
			failedTip = MassHotUpdateMgr.instance:_getDownloadFailedTip(errorCodeList[0], errorMsgList[0])
			count = errorCodeList.Count
		else
			failedTip = booterLang("download_fail_time_out")
			count = 1
		end

		for i = 1, count - 1 do
			local code = errorCodeList[i]

			if code == ErrorDefine.NoEnoughDisk then
				mainCode = ErrorDefine.NoEnoughDisk
				failedTip = MassHotUpdateMgr.instance:_getDownloadFailedTip(errorCodeList[i], errorMsgList[i])

				break
			end
		end

		if mainCode == ErrorDefine.NoEnoughDisk then
			self:_onDiskSpaceNotEnough()
		else
			self:_showErrorMsgBox(failedTip)
		end
	end
end

function OptionPackageDownloadMgr:onDownloadProgress(curSize, allSize)
	local curSizeNum = tonumber(tostring(curSize))

	curSize = self._lastRecvSize + curSizeNum

	logNormal("下载进度" .. tonumber(tostring(curSize)) .. "/" .. tonumber(tostring(allSize)))
	OptionPackageController.instance:dispatchEvent(OptionPackageEvent.DownloadProgressRefresh, "", tonumber(tostring(curSize)), tonumber(tostring(allSize)))
end

function OptionPackageDownloadMgr:onDownloadNumProgress()
	return
end

function OptionPackageDownloadMgr:_onDiskSpaceNotEnough()
	logNormal("sdk空间不足下载失败")

	local tipsStr = booterLang("download_fail_no_enough_disk")

	ToastController.instance:showToast(ToastEnum.NoEnoughDisk)
	self:_showErrorMsgBox(tipsStr)
end

function OptionPackageDownloadMgr:_showErrorMsgBox(tipsStr)
	local messageBoxId = MessageBoxIdDefine.OptPackDownloadError
	local msgBoxType = MsgBoxEnum.BoxType.Yes_No
	local yesStr = booterLang("retry")
	local yesStrEn = "RETRY"
	local noStr = booterLang("exit")
	local noStrEn = "CANCEL"
	local yesCallback = self._retryDownload
	local noCallback = self._exitDownload
	local msgInfo = {
		msg = MessageBoxConfig.instance:getMessage(messageBoxId),
		msgBoxType = msgBoxType,
		yesCallback = yesCallback,
		noCallback = noCallback,
		yesCallbackObj = self,
		noCallbackObj = self,
		yesStr = yesStr,
		noStr = noStr,
		yesStrEn = yesStrEn,
		noStrEn = noStrEn,
		packSetName = self._packSetName,
		finishObj = self._onDownloadFinishObj,
		extra = tipsStr
	}

	OptionPackageController.instance:dispatchEvent(OptionPackageEvent.DownladErrorMsg, msgInfo)
end

function OptionPackageDownloadMgr:_retryDownload()
	SLFramework.GameUpdate.MassHotUpdate.Instance:RetryFailedFiles()
end

function OptionPackageDownloadMgr:_exitDownload()
	if self._isDownloading then
		self._userStop = true
		self._stopSetupVersion = self._setupVersion
	end

	SLFramework.GameUpdate.MassHotUpdate.Instance:StopDownload()
	OptionPackageController.instance:stopDownload()
end

function OptionPackageDownloadMgr:StopDownload(byUser)
	if byUser and self._isDownloading then
		self._userStop = true
		self._stopSetupVersion = self._setupVersion
	end

	logNormal("OptionPackageDownloadMgr:StopDownload")
	SLFramework.GameUpdate.MassHotUpdate.Instance:StopDownload()
	OptionPackageController.instance:stopDownload()

	if not self._useLuaCheck then
		SLFramework.ResChecker.Instance:CheckAllResFast()
	end
end

function OptionPackageDownloadMgr:pauseDownload()
	if not self._isDownloading then
		return false
	end

	self._userStop = true
	self._stopSetupVersion = self._setupVersion

	SLFramework.GameUpdate.MassHotUpdate.Instance:StopDownload()

	return self._isDownloading
end

function OptionPackageDownloadMgr:_getDownloadedPackNameDict(dlcList)
	local downloadedPackNameDict = {}
	local localPackNameList = HotUpdateOptionPackageMgr.instance:getPackageNameList()

	for _, localPackName in ipairs(localPackNameList) do
		if not tabletool.indexOf(dlcList, localPackName) then
			local packNameList = self:_getAllLangPackList(localPackName)

			for _, packname in ipairs(packNameList) do
				downloadedPackNameDict[packname] = true
			end
		end
	end

	return downloadedPackNameDict
end

function OptionPackageDownloadMgr:_isFileReferenced(fileName, downloadedPackNameDict)
	if self._mainFileDict[fileName] then
		return true
	end

	local ref = self._fileDlcRefDict[fileName]

	if ref == nil then
		return false
	end

	if type(ref) == "table" then
		for packname in pairs(ref) do
			if downloadedPackNameDict[packname] then
				return true
			end
		end

		return false
	end

	return downloadedPackNameDict[ref] ~= nil
end

function OptionPackageDownloadMgr:deleteDLCTypeRes(dlcType)
	HotUpdateOptionPackageMgr.instance:delLocalPackSetName(dlcType)

	local downloadedPackNameDict = self:_getDownloadedPackNameDict({
		dlcType
	})
	local dlcTypeList = self:getPackageDLCList(dlcType)

	for i, packname in pairs(dlcTypeList) do
		local fileList = self._dlcFileListDic and self._dlcFileListDic[packname]

		if fileList then
			for n, fileName in pairs(fileList) do
				if not self:_isFileReferenced(fileName, downloadedPackNameDict) then
					SLFramework.FileHelper.DeleteFile(SLFramework.FrameworkSettings.PersistentResRootDir .. "/" .. fileName)
					self:delFileLocalHash(fileName)
					SLFramework.ResChecker.Instance:UpdateLoalHashConfig(fileName, "", false)
				end
			end
		end
	end

	SLFramework.ResChecker.Instance:SaveLoalHashConfig()
end

function OptionPackageDownloadMgr:getCanDeleteDLCTypeRes(dlcList, checkExist)
	local downloadedPackNameDict = self:_getDownloadedPackNameDict(dlcList)
	local dlcTypeDict = {}

	for i, dlcType in pairs(dlcList) do
		local list = self:getPackageDLCList(dlcType)

		for n, m in pairs(list) do
			dlcTypeDict[m] = true
		end
	end

	local allFileDict = {}
	local allFileSize = 0

	for packname, _ in pairs(dlcTypeDict) do
		local fileList = self._dlcFileListDic and self._dlcFileListDic[packname]

		if fileList then
			for n, fileName in pairs(fileList) do
				if not self:_isFileReferenced(fileName, downloadedPackNameDict) and not allFileDict[fileName] and (not checkExist or SLFramework.FileHelper.IsFileExists(SLFramework.FrameworkSettings.PersistentResRootDir .. "/" .. fileName)) then
					allFileDict[fileName] = true
					allFileSize = allFileSize + self:getFileSize(fileName)
				end
			end
		end
	end

	return allFileDict, allFileSize
end

function OptionPackageDownloadMgr:deletePack(packname)
	HotUpdateOptionPackageMgr.instance:delLocalPackSetName(packname)

	if not ProjBooter.instance:isUseBigZip() then
		if self._useLuaCheck then
			local fileList = self._dlcFileListDic[packname]

			if fileList then
				for n, fileName in pairs(fileList) do
					SLFramework.FileHelper.DeleteFile(SLFramework.FrameworkSettings.PersistentResRootDir .. "/" .. fileName)
					self:delFileLocalHash(fileName)
					SLFramework.ResChecker.Instance:UpdateLoalHashConfig(fileName, "", false)
				end
			end

			SLFramework.ResChecker.Instance:SaveLoalHashConfig()
		else
			SLFramework.ResChecker.Instance:DelBigTypeLoalHash(packname)
			SLFramework.ResChecker.Instance:CheckAllResFast()
		end
	end
end

return OptionPackageDownloadMgr
