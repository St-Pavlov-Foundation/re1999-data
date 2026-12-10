-- chunkname: @modules/logic/settings/view/SettingsDLCFloatingItem.lua

module("modules.logic.settings.view.SettingsDLCFloatingItem", package.seeall)

local SettingsDLCFloatingItem = class("SettingsDLCFloatingItem", ListScrollCell)

function SettingsDLCFloatingItem:init(go)
	self._go = go
	self._image = gohelper.findChildSingleImage(self._go, "#image")
	self._txtname = gohelper.findChildText(self._go, "#txt_name")
	self._btndownload = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_download")
	self._btnresume = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_resume")
	self._btnpause = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_pause")
	self._btntop = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_top")
	self._btncancel = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_cancel")
	self._btndel = gohelper.findChildButtonWithAudio(self._go, "right/#go_btns/#btn_delete")
	self._imageprogress = gohelper.findChildImage(self._go, "bg_progress/progress")
	self._txtstatus = gohelper.findChildText(self._go, "#txt_status")
	self._txtsize = gohelper.findChildText(self._go, "#txt_size")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function SettingsDLCFloatingItem:addEventListeners()
	self._btndownload:AddClickListener(self.OnClickDownload, self)
	self._btnresume:AddClickListener(self.OnClickResume, self)
	self._btnpause:AddClickListener(self.OnClickPause, self)
	self._btntop:AddClickListener(self.OnClickTop, self)
	self._btndel:AddClickListener(self.OnClickDel, self)
	self._btncancel:AddClickListener(self.OnClickCancel, self)
	self:addEventCb(DLCController.instance, DLCEnum.DownloadEvent.ProgressRefresh, self._onDownloadProgress, self)
	self:addEventCb(DLCController.instance, DLCEnum.DownloadEvent.UpdateStatus, self._onUpdateStatus, self)
end

function SettingsDLCFloatingItem:removeEventListeners()
	self._btndownload:RemoveClickListener()
	self._btnresume:RemoveClickListener()
	self._btnpause:RemoveClickListener()
	self._btntop:RemoveClickListener()
	self._btndel:RemoveClickListener()
	self._btncancel:RemoveClickListener()
	self:removeEventCb(DLCController.instance, DLCEnum.DownloadEvent.ProgressRefresh, self._onDownloadProgress, self)
	self:removeEventCb(DLCController.instance, DLCEnum.DownloadEvent.UpdateStatus, self._onUpdateStatus, self)
end

function SettingsDLCFloatingItem:onUpdateMO(mo)
	self._mo = mo
	self._txtname.text = mo:getName()

	self._image:LoadImage(mo:getImgPath())
	self:updateSize()
	self:_updateStatus()
end

function SettingsDLCFloatingItem:_updateStatus()
	local status = self._mo:getStatus()

	gohelper.setActive(self._btndownload.gameObject, status == DLCEnum.Status.NotDownload or status == DLCEnum.Status.Pause)
	gohelper.setActive(self._btnpause.gameObject, status == DLCEnum.Status.WaitingDownload or status == DLCEnum.Status.Downloading)
	gohelper.setActive(self._btntop.gameObject, status == DLCEnum.Status.WaitingDownload)
	gohelper.setActive(self._btndel.gameObject, false)
	gohelper.setActive(self._btncancel.gameObject, false)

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

function SettingsDLCFloatingItem:_onDownloadProgress(dlcType, curSize, allSize)
	self:updateSize()
end

function SettingsDLCFloatingItem:_onUpdateStatus(dlcType, status)
	self:_updateStatus()
end

function SettingsDLCFloatingItem:_onDownladErrorMsg()
	return
end

function SettingsDLCFloatingItem:updateSize()
	local totalSize = self._mo:getTotalSize()
	local needDownloadSize = self._mo:getNeedDownloadSize()
	local downloadSize = totalSize - needDownloadSize
	local allSizeStr = DLCController.fixSizeStr(totalSize)
	local downloadSizeStr = DLCController.fixSizeStr(downloadSize)
	local fillAmount = totalSize > 0 and downloadSize / totalSize or 0

	self._imageprogress.fillAmount = fillAmount

	if self._mo:getStatus() == DLCEnum.Status.WaitingDownload then
		self._txtstatus.text = luaLang("dlc_status_waitingdownload_2")
		self._txtsize.text = string.format("<color=#976A55>%s/%s</color>", downloadSizeStr, allSizeStr)
	elseif self._mo:getStatus() == DLCEnum.Status.Pause then
		self._txtstatus.text = luaLang("dlc_status_pause_2")
		self._txtsize.text = string.format("<color=#84807A>%s/%s</color>", downloadSizeStr, allSizeStr)
	elseif self._mo:getStatus() == DLCEnum.Status.Downloading then
		local speed = DLCDownloadSpeedModel.instance:GetAvgSize()

		self._txtstatus.text = speed > 0 and string.format("<color=#C25F30>%s</color>", TimeUtil.getFormatTime2(needDownloadSize / speed)) or ""
		self._txtsize.text = string.format("<color=#C25F30>%s/%s</color>", downloadSizeStr, allSizeStr)
	else
		self._txtstatus.text = ""
		self._txtsize.text = string.format("%s/%s", downloadSizeStr, allSizeStr)
	end
end

function SettingsDLCFloatingItem:OnClickResume()
	if DLCDownloadQueueModel.instance:getNowDownloadingDlcType() then
		DLCController.instance:addToDownloadQueue(self._mo:getDLCType(), function()
			return
		end, self, true)
	else
		DLCController.instance:checkDLCTypeRes(self._mo:getDLCType(), function()
			return
		end, self, true)
	end
end

function SettingsDLCFloatingItem:OnClickDownload()
	if DLCDownloadQueueModel.instance:getNowDownloadingDlcType() then
		DLCController.instance:addToDownloadQueue(self._mo:getDLCType(), function()
			return
		end, self, true)
	else
		DLCController.instance:checkDLCTypeRes(self._mo:getDLCType(), function()
			return
		end, self, true)
	end
end

function SettingsDLCFloatingItem:OnClickPause()
	DLCController.instance:stopDownloadDLCType(self._mo:getDLCType(), true)
	self:onUpdateMO(self._mo)
end

function SettingsDLCFloatingItem:OnClickTop()
	DLCController.instance:forceSetDownloadingDlcType(self._mo:getDLCType())
end

function SettingsDLCFloatingItem:OnClickCancel()
	local msgBoxType = MsgBoxEnum.BoxType.Yes_No

	MessageBoxController.instance:showSystemMsgBox(MessageBoxIdDefine.ForbidLogin, msgBoxType, function()
		DLCController.instance:stopDownloadDLCType(self._mo:getDLCType(), true)
		DLCController.instance:deleteDLCTypeRes(self._mo:getDLCType())
		self:onUpdateMO(self._mo)
	end, nil, nil, self, nil, nil, luaLang("dlc_cancel_and_delete"))
end

function SettingsDLCFloatingItem:OnClickDel()
	local msgBoxType = MsgBoxEnum.BoxType.Yes_No

	MessageBoxController.instance:showSystemMsgBox(MessageBoxIdDefine.ForbidLogin, msgBoxType, function()
		DLCController.instance:deleteDLCTypeRes(self._mo:getDLCType())
	end, nil, nil, self, nil, nil, luaLang("dlc_delete"))
end

function SettingsDLCFloatingItem:onDestroy()
	return
end

return SettingsDLCFloatingItem
