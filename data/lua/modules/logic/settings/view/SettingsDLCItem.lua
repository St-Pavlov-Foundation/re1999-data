-- chunkname: @modules/logic/settings/view/SettingsDLCItem.lua

module("modules.logic.settings.view.SettingsDLCItem", package.seeall)

local SettingsDLCItem = class("SettingsDLCItem", ListScrollCell)

function SettingsDLCItem:init(go)
	self._go = go
	self._image = gohelper.findChildSingleImage(self._go, "#image")
	self._txtname = gohelper.findChildText(self._go, "#txt_name")
	self._txtdec = gohelper.findChildText(self._go, "#txt_desc")
	self._btndownload = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_download")
	self._btnresume = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_resume")
	self._btnpause = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_pause")
	self._btntop = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_top")
	self._btncancel = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_cancel")
	self._btndel = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_delete")
	self._gotype1 = gohelper.findChild(self._go, "type1")
	self._txtsize = gohelper.findChildText(self._go, "type1/#txt_size")
	self._imageprogress = gohelper.findChildImage(self._go, "type1/progress")
	self._gotype2 = gohelper.findChild(self._go, "type2")
	self._txtallsize = gohelper.findChildText(self._go, "type2/#txt_num")
	self._goDownloading = gohelper.findChild(self._go, "type1/#txt_Downloading")
	self._goQueued = gohelper.findChild(self._go, "type1/#go_Queued")
	self._goPaused = gohelper.findChild(self._go, "type1/#go_Paused")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function SettingsDLCItem:addEventListeners()
	self._btndownload:AddClickListener(self.OnClickDownload, self)
	self._btnresume:AddClickListener(self.OnClickResume, self)
	self._btnpause:AddClickListener(self.OnClickPause, self)
	self._btntop:AddClickListener(self.OnClickTop, self)
	self._btndel:AddClickListener(self.OnClickDel, self)
	self._btncancel:AddClickListener(self.OnClickCancel, self)
	self:addEventCb(DLCController.instance, DLCEnum.DownloadEvent.ProgressRefresh, self._onDownloadProgress, self)
	self:addEventCb(DLCController.instance, DLCEnum.DownloadEvent.UpdateStatus, self._onUpdateStatus, self)
end

function SettingsDLCItem:removeEventListeners()
	self._btndownload:RemoveClickListener()
	self._btnresume:RemoveClickListener()
	self._btnpause:RemoveClickListener()
	self._btntop:RemoveClickListener()
	self._btndel:RemoveClickListener()
	self._btncancel:RemoveClickListener()
	self:removeEventCb(DLCController.instance, DLCEnum.DownloadEvent.ProgressRefresh, self._onDownloadProgress, self)
	self:removeEventCb(DLCController.instance, DLCEnum.DownloadEvent.UpdateStatus, self._onUpdateStatus, self)
end

function SettingsDLCItem:onUpdateMO(mo)
	self._mo = mo
	self._txtdec.text = mo:getDesc()
	self._txtname.text = mo:getName()

	self._image:LoadImage(mo:getImgPath())

	self._totalSize = self._mo:getTotalSize()
	self._allSizeStr = DLCController.fixSizeStr(self._totalSize)
	self._txtallsize.text = string.format("<color=#C25F30>[%s]</color>", self._allSizeStr)

	self:updateSize()
	self:_updateStatus()
end

function SettingsDLCItem:_updateStatus()
	local status = self._mo:getStatus()

	gohelper.setActive(self._btndownload.gameObject, status == DLCEnum.Status.NotDownload)
	gohelper.setActive(self._btnresume.gameObject, status == DLCEnum.Status.Pause)
	gohelper.setActive(self._btnpause.gameObject, status == DLCEnum.Status.WaitingDownload or status == DLCEnum.Status.Downloading)
	gohelper.setActive(self._btntop.gameObject, status == DLCEnum.Status.WaitingDownload)
	gohelper.setActive(self._btndel.gameObject, status == DLCEnum.Status.Downloaded)
	gohelper.setActive(self._btncancel.gameObject, status == DLCEnum.Status.Pause)
	gohelper.setActive(self._gotype1, status ~= DLCEnum.Status.Downloaded)
	gohelper.setActive(self._gotype2, status == DLCEnum.Status.Downloaded)

	if status == DLCEnum.Status.WaitingDownload then
		self._imageprogress.color = GameUtil.parseColor("#7A5645")
	elseif status == DLCEnum.Status.Pause then
		self._imageprogress.color = GameUtil.parseColor("#85817B")
	elseif status == DLCEnum.Status.Downloading then
		self._imageprogress.color = GameUtil.parseColor("#D66F41")
	else
		self._imageprogress.color = GameUtil.parseColor("#85817B")
	end

	self:updateSize()
end

function SettingsDLCItem:_onDownloadProgress(dlcType, curSize, allSize)
	self:updateSize()
end

function SettingsDLCItem:_onUpdateStatus(dlcType, status)
	self:_updateStatus()
end

function SettingsDLCItem:_onDownladErrorMsg()
	return
end

function SettingsDLCItem:updateSize()
	local needDownloadSize = self._mo:getNeedDownloadSize()
	local downloadSize = self._totalSize - needDownloadSize
	local downloadSizeStr = DLCController.fixSizeStr(downloadSize)
	local fillAmount = self._totalSize > 0 and downloadSize / self._totalSize or 0

	self._imageprogress.fillAmount = fillAmount

	local status = self._mo:getStatus()

	if status == DLCEnum.Status.WaitingDownload then
		self._txtsize.text = GameUtil.getSubPlaceholderLuaLangMultParam(luaLang("dlc_status_waitingdownload"), downloadSizeStr, self._allSizeStr)
	elseif status == DLCEnum.Status.Pause then
		self._txtsize.text = GameUtil.getSubPlaceholderLuaLangMultParam(luaLang("dlc_status_pause"), downloadSizeStr, self._allSizeStr)
	elseif status == DLCEnum.Status.Downloading then
		local speed = DLCDownloadSpeedModel.instance:GetAvgSize()
		local leftTime = speed > 0 and TimeUtil.getFormatTime2(needDownloadSize / speed) or luaLang("dlc_onehour")

		self._txtsize.text = GameUtil.getSubPlaceholderLuaLangMultParam(luaLang("dlc_status_downloading"), downloadSizeStr, self._allSizeStr, leftTime)
	else
		self._txtsize.text = GameUtil.getSubPlaceholderLuaLangMultParam(luaLang("dlc_status_notdownload"), downloadSizeStr, self._allSizeStr)
	end
end

function SettingsDLCItem:OnClickResume()
	if DLCDownloadQueueModel.instance:getNowDownloadingDlcType() then
		DLCController.instance:addToDownloadQueue(self._mo:getDLCType(), true)
	else
		DLCController.instance:checkDLCTypeRes(self._mo:getDLCType(), function()
			return
		end, self, true)
	end
end

function SettingsDLCItem:OnClickDownload()
	if DLCDownloadQueueModel.instance:getNowDownloadingDlcType() then
		DLCController.instance:addToDownloadQueue(self._mo:getDLCType())
	else
		DLCController.instance:checkDLCTypeRes(self._mo:getDLCType(), function()
			return
		end, self, true)
	end
end

function SettingsDLCItem:OnClickPause()
	DLCController.instance:stopDownloadDLCType(self._mo:getDLCType(), true)
	self:onUpdateMO(self._mo)
end

function SettingsDLCItem:OnClickTop()
	DLCController.instance:forceSetDownloadingDlcType(self._mo:getDLCType())
end

function SettingsDLCItem:OnClickCancel()
	local msgBoxType = MsgBoxEnum.BoxType.Yes_No

	MessageBoxController.instance:showSystemMsgBox(MessageBoxIdDefine.ForbidLogin, msgBoxType, function()
		DLCController.instance:stopDownloadDLCType(self._mo:getDLCType(), true)
		DLCController.instance:deleteDLCTypeRes(self._mo:getDLCType())
		self:onUpdateMO(self._mo)
	end, nil, nil, self, nil, nil, luaLang("dlc_cancel_and_delete"))
end

function SettingsDLCItem:OnClickDel()
	local msgBoxType = MsgBoxEnum.BoxType.Yes_No

	MessageBoxController.instance:showSystemMsgBox(MessageBoxIdDefine.ForbidLogin, msgBoxType, function()
		DLCController.instance:deleteDLCTypeRes(self._mo:getDLCType())
		self:onUpdateMO(self._mo)
	end, nil, nil, self, nil, nil, luaLang("dlc_delete"))
end

function SettingsDLCItem:onDestroy()
	return
end

return SettingsDLCItem
