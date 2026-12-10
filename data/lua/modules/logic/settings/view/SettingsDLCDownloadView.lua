-- chunkname: @modules/logic/settings/view/SettingsDLCDownloadView.lua

module("modules.logic.settings.view.SettingsDLCDownloadView", package.seeall)

local SettingsDLCDownloadView = class("SettingsDLCDownloadView", BaseView)

function SettingsDLCDownloadView:onInitView()
	self._txtpercent = gohelper.findChildText(self.viewGO, "view/progress/#txt_percent")
	self._imageprogress = gohelper.findChildImage(self.viewGO, "view/progress/loadingline/#img_progress")
	self._goprogress = gohelper.findChild(self.viewGO, "view/progress")
	self._gomessgeBox = gohelper.findChild(self.viewGO, "view/#go_messgeBox")
	self._txtdesc = gohelper.findChildText(self.viewGO, "view/#go_messgeBox/#txt_desc")
	self._btnyes = gohelper.findChildButtonWithAudio(self.viewGO, "view/#go_messgeBox/#btn_yes")
	self._btnno = gohelper.findChildButtonWithAudio(self.viewGO, "view/#go_messgeBox/#btn_no")
	self._btncancel = gohelper.findChildButtonWithAudio(self.viewGO, "view/progress/#btn_cancel")
	self._btnhide = gohelper.findChildButtonWithAudio(self.viewGO, "view/progress/#btn_hide")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function SettingsDLCDownloadView:addEvents()
	self._btnyes:AddClickListener(self._btnyesOnClick, self)
	self._btnno:AddClickListener(self._btnnoOnClick, self)
	self._btncancel:AddClickListener(self._btncancelOnClick, self)
	self._btnhide:AddClickListener(self._btnhideOnClick, self)
end

function SettingsDLCDownloadView:removeEvents()
	self._btnyes:RemoveClickListener()
	self._btnno:RemoveClickListener()
	self._btncancel:RemoveClickListener()
	self._btnhide:RemoveClickListener()
end

function SettingsDLCDownloadView:_btnyesOnClick()
	DLCController.instance:checkDLCTypeRes(self._dlcType, nil, nil, true)
	self:_showMessgeBoxGo(false)
end

function SettingsDLCDownloadView:_btnnoOnClick()
	DLCController.instance:stopDownloadDLCType(self._dlcType, true)
	self:closeThis()
end

function SettingsDLCDownloadView:_btncancelOnClick()
	DLCController.instance:stopDownloadDLCType(self._dlcType, true)
	self:closeThis()
end

function SettingsDLCDownloadView:_btnhideOnClick()
	self:closeThis()
end

function SettingsDLCDownloadView:_editableInitView()
	self._goNo = self._btnno.gameObject
	self._goYes = self._btnyes.gameObject
	self._txtYes = gohelper.findChildText(self._goYes, "#txt_confirm")
	self._txtNo = gohelper.findChildText(self._goNo, "#txt_cancel")
	self._txtYesen = gohelper.findChildText(self._goYes, "#txt_seitchen")
	self._txtNoen = gohelper.findChildText(self._goNo, "#txt_cancelen")

	self:_showMessgeBoxGo(false)
end

function SettingsDLCDownloadView:onOpen()
	self._dlcType = self.viewParam.dlcType

	logNormal("SettingsDLCDownloadView:onOpen dlcType = " .. self._dlcType)

	self._mo = DLCTypeInfoModel.instance:getDLCTypeInfoMO(self._dlcType)

	self:_onDownloadProgress()
	self:addEventCb(OptionPackageController.instance, OptionPackageEvent.DownloadProgressRefresh, self._onDownloadProgress, self)
	self:addEventCb(OptionPackageController.instance, OptionPackageEvent.DownladErrorMsg, self._onDownladErrorMsg, self)
end

function SettingsDLCDownloadView:onClose()
	DLCController.instance:resumeQueueDownload()
end

function SettingsDLCDownloadView:_show(percent, progressMsg)
	self._imageprogress.fillAmount = percent
	self._txtpercent.text = progressMsg
end

function SettingsDLCDownloadView:_onDownloadProgress(dlcType, curSize, allSize)
	if self._mo:getStatus() == DLCEnum.Status.Downloaded then
		curSize = self._mo:getTotalDownloadSize()
		totalSize = self._mo:getTotalDownloadSize()
	else
		curSize = self._mo:getCurSize()
		totalSize = self._mo:getTotalSize()
	end

	local percent = curSize / totalSize
	local s1 = HotUpdateMgr.fixSizeStr(curSize)
	local s2 = HotUpdateMgr.fixSizeStr(totalSize)

	self._downProgressS1 = s1
	self._downProgressS2 = s2

	local progressMsg

	if UnityEngine.Application.internetReachability == UnityEngine.NetworkReachability.ReachableViaLocalAreaNetwork then
		progressMsg = string.format(booterLang("download_info_wifi"), s1, s2)
	else
		progressMsg = string.format(booterLang("download_info"), s1, s2)
	end

	self:_show(percent, progressMsg)
end

function SettingsDLCDownloadView:_showMessgeBoxGo(v)
	gohelper.setActive(self._gomessgeBox, v)
	gohelper.setActive(self._goprogress, v == false)
end

function SettingsDLCDownloadView:_showErrorUI()
	self:_showMessgeBoxGo(self._errorMsgInfo ~= nil)

	if self._errorMsgInfo then
		local tip = self._errorMsgInfo.msg

		self._txtdesc.text = tip

		local yesStr = self._errorMsgInfo.yesStr or luaLang("confirm")
		local noStr = self._errorMsgInfo.noStr or luaLang("cancel")
		local yesStrEn = self._errorMsgInfo.yesStrEn or "CONFIRM"
		local noStrEn = self._errorMsgInfo.noStrEn or "CANCEL"

		self._txtYes.text = yesStr
		self._txtNo.text = noStr
		self._txtYesen.text = yesStrEn
		self._txtNoen.text = noStrEn
	end
end

function SettingsDLCDownloadView:_onDownladErrorMsg(msgInfo)
	self._errorMsgInfo = msgInfo

	self:_showErrorUI()
end

return SettingsDLCDownloadView
