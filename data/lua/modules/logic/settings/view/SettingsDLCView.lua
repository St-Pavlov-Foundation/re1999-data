-- chunkname: @modules/logic/settings/view/SettingsDLCView.lua

module("modules.logic.settings.view.SettingsDLCView", package.seeall)

local SettingsDLCView = class("SettingsDLCView", BaseView)

function SettingsDLCView:onInitView()
	self.godlcScroll = gohelper.findChild(self.viewGO, "dlcScroll")
	self.delScroll = gohelper.findChild(self.viewGO, "delScroll")
	self._goempty = gohelper.findChild(self.viewGO, "delScroll/#go_empty")
	self._btndownloadall = gohelper.findChildButtonWithAudio(self.viewGO, "dlcScroll/#btn_downloadall")
	self._imgdownloadall_go = gohelper.findChild(self.viewGO, "dlcScroll/#btn_downloadall/image_btn")
	self._btndelMode = gohelper.findChildButtonWithAudio(self.viewGO, "dlcScroll/#btn_del")
	self._txtdownloading = gohelper.findChildText(self.viewGO, "dlcScroll/#txt_Downloading")
	self._btndel = gohelper.findChildButtonWithAudio(self.viewGO, "delScroll/#btn_del")
	self._imgdel_go = gohelper.findChild(self.viewGO, "delScroll/#btn_del/image_btn")
	self._btncancelDel = gohelper.findChildButtonWithAudio(self.viewGO, "delScroll/#btn_cancel")
	self._txtselectSize = gohelper.findChildText(self.viewGO, "delScroll/#txt_selected")
	self._txtleftSize = gohelper.findChildText(self.viewGO, "delScroll/#txt_AvailableSpace")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function SettingsDLCView:addEvents()
	self._btndownloadall:AddClickListener(self.OnClickDownloadAll, self)
	self._btndelMode:AddClickListener(self.OnClickDeleteMode, self)
	self._btndel:AddClickListener(self.OnClickDelete, self)
	self._btncancelDel:AddClickListener(self.OnClickCancelDelete, self)
	self:addEventCb(SettingsController.instance, SettingsEvent.OnChangeSelecetDeleteDLC, self._updateSelectDelete, self)
	self:addEventCb(DLCController.instance, DLCEnum.DownloadEvent.UpdateStatus, self._onUpdateStatus, self)
	self:updateDownloadSpeed()
	TaskDispatcher.runRepeat(self.updateDownloadSpeed, self, 0.5)
	self:addEventCb(SettingsController.instance, SettingsEvent.OnDLCBigTypeChange, self.onSelectChange, self)
end

function SettingsDLCView:removeEvents()
	self._btndownloadall:RemoveClickListener()
	self._btndelMode:RemoveClickListener()
	self._btndel:RemoveClickListener()
	self._btncancelDel:RemoveClickListener()
	self:removeEventCb(SettingsController.instance, SettingsEvent.OnChangeSelecetDeleteDLC, self._updateSelectDelete, self)
	self:removeEventCb(DLCController.instance, DLCEnum.DownloadEvent.UpdateStatus, self._onUpdateStatus, self)
	TaskDispatcher.cancelTask(self.updateDownloadSpeed, self)
	self:removeEventCb(SettingsController.instance, SettingsEvent.OnDLCBigTypeChange, self.onSelectChange, self)
end

function SettingsDLCView:_editableInitView()
	self._checkHasCanDownload = true
	self._checkHasCanDelete = true
	self._lastTimeSize = nil
	self._offSetSize = 0
	self._speedCalc = DLCDownloadSpeedModel.instance

	self._speedCalc:Reset()

	self._index = 1
	self._selectDelList = {}

	self:createTopScroll()
	self:createDLCScroll()
	self:createDeleteScroll()
end

function SettingsDLCView:onUpdateParam()
	return
end

function SettingsDLCView:onOpen()
	return
end

function SettingsDLCView:onSelectChange(index)
	if self._index ~= index then
		self._index = index

		DLCTypeInfoModel.instance:setActivity(self._index)
	end
end

function SettingsDLCView:createTopScroll()
	local scrollParam1 = ListScrollParam.New()

	scrollParam1.scrollGOPath = "scroll_category"
	scrollParam1.prefabType = ScrollEnum.ScrollPrefabFromView
	scrollParam1.prefabUrl = "scroll_category/viewport/categorycontent/#item"
	scrollParam1.cellClass = SettingsDLCTopItem
	scrollParam1.scrollDir = ScrollEnum.ScrollDirH
	scrollParam1.lineCount = 1
	scrollParam1.cellWidth = 352
	scrollParam1.cellHeight = 96
	scrollParam1.cellSpaceH = 0
	scrollParam1.cellSpaceV = 0
	self._categoryScroll = LuaListScrollView.New(SettingsDLCTopListModel.instance, scrollParam1)

	self:addChildView(self._categoryScroll)
	SettingsDLCTopListModel.instance:InitList()

	self._index = 1

	self._categoryScroll:selectCell(self._index, true)
end

function SettingsDLCView:createDLCScroll()
	local scrollParam2 = ListScrollParam.New()

	scrollParam2.scrollGOPath = "dlcScroll"
	scrollParam2.prefabType = ScrollEnum.ScrollPrefabFromView
	scrollParam2.prefabUrl = "dlcScroll/Viewport/Content/#go_item"
	scrollParam2.cellClass = SettingsDLCItem
	scrollParam2.scrollDir = ScrollEnum.ScrollDirV
	scrollParam2.lineCount = 1
	scrollParam2.cellWidth = 1597
	scrollParam2.cellHeight = 260
	scrollParam2.cellSpaceH = 18
	scrollParam2.cellSpaceV = 0
	scrollParam2.startSpace = 42
	self._dlcScroll = LuaListScrollView.New(DLCTypeInfoModel.instance, scrollParam2)

	self:addChildView(self._dlcScroll)
	DLCTypeInfoModel.instance:Init()
	DLCTypeInfoModel.instance:setActivity(self._index)
	self:checkHasCanDownload()
end

function SettingsDLCView:createDeleteScroll()
	local scrollParam2 = ListScrollParam.New()

	scrollParam2.scrollGOPath = "delScroll"
	scrollParam2.prefabType = ScrollEnum.ScrollPrefabFromView
	scrollParam2.prefabUrl = "delScroll/Viewport/Content/#go_item"
	scrollParam2.cellClass = SettingsDLCDelItem
	scrollParam2.scrollDir = ScrollEnum.ScrollDirV
	scrollParam2.lineCount = 1
	scrollParam2.cellWidth = 1597
	scrollParam2.cellHeight = 260
	scrollParam2.cellSpaceH = 18
	scrollParam2.cellSpaceV = 0
	scrollParam2.startSpace = 42
	self._delScroll = LuaListScrollView.New(SettingsDLCDeleteListModel.instance, scrollParam2)

	self:addChildView(self._delScroll)
end

function SettingsDLCView:_updateSelectDelete()
	local selectDelDict = SettingsDLCDeleteListModel.instance:getSelectDelDict()
	local list = {}
	local allFileSize = 0

	for i, v in pairs(selectDelDict) do
		if v then
			local mo = DLCTypeInfoModel.instance:getDLCTypeInfoMO(i)

			if mo then
				allFileSize = allFileSize + mo:getTotalSize()
			end
		end
	end

	self._txtselectSize.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("dlc_settingview_delete_filesize_desc"), DLCController.fixSizeStr(allFileSize))
end

function SettingsDLCView:OnClickDownloadAll()
	if not self._checkHasCanDownload then
		return
	end

	local msgBoxType = MsgBoxEnum.BoxType.Yes_No

	MessageBoxController.instance:showSystemMsgBox(MessageBoxIdDefine.ForbidLogin, msgBoxType, function()
		DLCTypeInfoModel.instance:setRefreshEnable(false)

		local list = DLCTypeInfoModel.instance:getList()

		for i, v in ipairs(list) do
			local status = v:getStatus()

			if status == DLCEnum.Status.Pause or status == DLCEnum.Status.NotDownload then
				if DLCDownloadQueueModel.instance:getNowDownloadingDlcType() then
					DLCDownloadQueueModel.instance:addToQueue(v:getDLCType())
				else
					DLCController.instance:checkDLCTypeRes(v:getDLCType(), nil, nil, true)
				end
			end
		end

		DLCTypeInfoModel.instance:setRefreshEnable(true)
		DLCTypeInfoModel.instance:refreshActivity()
	end, nil, nil, self, nil, nil, luaLang("dlc_settingview_download_allfile_desc"))
end

function SettingsDLCView:OnClickDeleteMode()
	gohelper.setActive(self.godlcScroll, false)
	gohelper.setActive(self.delScroll, true)
	self:refreshDLCDeleteList()
end

function SettingsDLCView:OnClickCancelDelete()
	gohelper.setActive(self.godlcScroll, true)
	gohelper.setActive(self.delScroll, false)
end

function SettingsDLCView:OnClickDelete()
	if not self._checkHasCanDelete then
		return
	end

	local msgBoxType = MsgBoxEnum.BoxType.Yes_No

	MessageBoxController.instance:showSystemMsgBox(MessageBoxIdDefine.ForbidLogin, msgBoxType, self.OnDelete, nil, nil, self, nil, nil, luaLang("dlc_settingview_delete_allfile_desc"))
end

function SettingsDLCView:OnDelete()
	local selectDelDict = SettingsDLCDeleteListModel.instance:getSelectDelDict()
	local list = {}
	local allFileSize = 0

	for i, v in pairs(selectDelDict) do
		if v then
			table.insert(list, i)
		end
	end

	if #list > 0 then
		self._delFileList, allFileSize = OptionPackageDownloadMgr.instance:getCanDeleteDLCTypeRes(list)
	else
		self._delFileList = {}
	end

	DLCController.instance:deleteDLCTypeResByList(selectDelDict, self._delFileList)
	self:refreshDLCDeleteList()
end

function SettingsDLCView:refreshDLCDeleteList()
	SettingsDLCDeleteListModel.instance:refreshDLCDeleteList()

	self._txtleftSize.text = GameUtil.getSubPlaceholderLuaLangOneParam(luaLang("dlc_settingview_spare_disk_space"), DLCController.fixSizeStr(tonumber(tostring(SDKMgr.instance:getAvailableInternalSize()))))

	gohelper.setActive(self._goempty, #SettingsDLCDeleteListModel.instance:getList() <= 0)
	self:_updateSelectDelete()

	self._checkHasCanDelete = #SettingsDLCDeleteListModel.instance:getList() > 0

	ZProj.UGUIHelper.SetGrayFactor(self._imgdel_go, self._checkHasCanDelete and 0 or 1)
end

function SettingsDLCView:onClose()
	return
end

function SettingsDLCView:onDestroyView()
	return
end

function SettingsDLCView:updateDownloadSpeed()
	local nowDownloadDLCType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()

	if not nowDownloadDLCType then
		self._lastTimeSize = nil
		self._offSetSize = 0

		self._speedCalc:Reset()
	else
		local nowDownloadMO = DLCTypeInfoModel.instance:getDLCTypeInfoMO(nowDownloadDLCType)

		if not nowDownloadMO then
			self._lastTimeSize = nil
			self._offSetSize = 0

			self._speedCalc:Reset()
		else
			local nowSize = nowDownloadMO:getCurSize()

			if self._lastTimeSize then
				local delta = nowSize - self._lastTimeSize

				if delta < 0 then
					delta = 0
				end

				self._offSetSize = self._speedCalc:AddData(delta)
			else
				self._offSetSize = 0
			end

			self._lastTimeSize = nowSize
		end
	end

	self:updateDownloadInfo()
end

function SettingsDLCView:_onUpdateStatus(dlcType, status)
	if status == DLCEnum.Status.Downloading then
		self._speedCalc:Reset()

		local nowDownloadMO = DLCTypeInfoModel.instance:getDLCTypeInfoMO(dlcType)

		if nowDownloadMO then
			self._lastTimeSize = nowDownloadMO:getCurSize()
		end
	end

	self:checkHasCanDownload()
	self:updateDownloadInfo()
end

function SettingsDLCView:checkHasCanDownload()
	local list = DLCTypeInfoModel.instance:getList()

	self._checkHasCanDownload = false

	for i, v in ipairs(list) do
		local status = v:getStatus()

		if status ~= DLCEnum.Status.Downloaded then
			self._checkHasCanDownload = true

			break
		end
	end

	ZProj.UGUIHelper.SetGrayFactor(self._imgdownloadall_go, self._checkHasCanDownload and 0 or 1)
end

function SettingsDLCView:updateDownloadInfo()
	local nowDownloadDLCType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()
	local speedStr = string.format("%s/s", DLCController.fixSizeStr(self._offSetSize))
	local nowDownloadMO

	if nowDownloadDLCType then
		nowDownloadMO = DLCTypeInfoModel.instance:getDLCTypeInfoMO(nowDownloadDLCType)
	end

	if not nowDownloadMO or nowDownloadMO:getStatus() ~= DLCEnum.Status.Downloading then
		self.nowDownloadName = luaLang("dlc_settingview_download_nothing_desc")
		speedStr = "0KB/s"
	else
		self.nowDownloadName = nowDownloadMO:getName()
	end

	self._txtdownloading.text = GameUtil.getSubPlaceholderLuaLangThreeParam(luaLang("dlc_settingview_download_queue_desc"), self.nowDownloadName, speedStr, DLCDownloadQueueModel.instance:getQueueNum())
end

return SettingsDLCView
