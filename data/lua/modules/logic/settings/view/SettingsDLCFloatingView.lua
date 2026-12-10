-- chunkname: @modules/logic/settings/view/SettingsDLCFloatingView.lua

module("modules.logic.settings.view.SettingsDLCFloatingView", package.seeall)

local SettingsDLCFloatingView = class("SettingsDLCFloatingView", BaseView)
local kBtnResourceGapY = 2
local kDLCItemPitch = 216
local kDLCItemSpaceV = 4
local kBtnPanelGapX = 8
local kPanelContentTopOffset = 95

function SettingsDLCFloatingView:onInitView()
	self._moveTrans = gohelper.findChild(self.viewGO, "#go_move").transform
	self._gobtn = gohelper.findChild(self.viewGO, "#go_move/btn_Resource")
	self._scrollTrans = gohelper.findChild(self.viewGO, "#go_move/scroll").transform
	self._txtenvironment = gohelper.findChildText(self.viewGO, "#go_move/top/txt_environment")
	self._txtdownloading = gohelper.findChildText(self.viewGO, "#go_move/top/txt_environment/#txt_num")
	self._btnResource = gohelper.findChildButtonWithAudio(self.viewGO, "#go_move/btn_Resource")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function SettingsDLCFloatingView:addEvents()
	self._btnResource:AddClickListener(self.OnClickbtn, self)
	self:addEventCb(DLCController.instance, DLCEnum.DownloadEvent.UpdateStatus, self._onUpdateStatus, self)
	self:updateDownloadSpeed()
	TaskDispatcher.runRepeat(self.updateDownloadSpeed, self, 0.5)
end

function SettingsDLCFloatingView:removeEvents()
	self._btnResource:RemoveClickListener()
	self:removeEventCb(DLCController.instance, DLCEnum.DownloadEvent.UpdateStatus, self._onUpdateStatus, self)
	TaskDispatcher.cancelTask(self.updateDownloadSpeed, self)
end

function SettingsDLCFloatingView:_editableInitView()
	self._netColor = "#579555"
	self._lastTimeSize = nil
	self._offSetSize = 0
	self._speedCalc = DLCDownloadSpeedModel.instance

	self._speedCalc:Reset()

	local btnTrans = self._btnResource.transform

	btnTrans.anchorMin = Vector2.New(0.5, 1)
	btnTrans.anchorMax = Vector2.New(0.5, 1)
	btnTrans.pivot = Vector2.New(0.5, 0.5)

	if not self._btnResourceMinY then
		self._btnResourceMinY = recthelper.getAnchorY(btnTrans)
	end
end

function SettingsDLCFloatingView:onUpdateParam()
	self:_applyOffsetParam()
end

function SettingsDLCFloatingView:onOpen()
	DLCDownloadQueueModel.instance:refreshList()
	self:_updateBtnResourcePos()
	self:addEventCb(DeviceController.instance, DeviceEvent.OnNetworkTypeChange, self.refreshNetworkType, self)
	self:refreshNetworkType()
end

function SettingsDLCFloatingView:OnClickbtn()
	ViewMgr.instance:closeView(ViewName.SettingsDLCFloatingView)
	MainController.instance:openMainThumbnailView()
	SettingsController.instance:openView(SettingsEnum.CategoryId.DLC)
end

function SettingsDLCFloatingView:refreshNetworkType()
	local networkType = DeviceModel.instance:getNetworkType()

	if networkType == DeviceEnum.NetWorkType.Wifi then
		self._netColor = "#579555"
		self._txtenvironment.text = GameUtil.getSubPlaceholderLuaLangMultParam(luaLang("dlc_floating_network_environment"), self._netColor, "WIFI")
	elseif networkType == DeviceEnum.NetWorkType.None then
		self._txtenvironment.text = lang("dlc_floating_network_environment_no")
	else
		self._netColor = "#E99B56"
		self._txtenvironment.text = GameUtil.getSubPlaceholderLuaLangMultParam(luaLang("dlc_floating_network_environment"), self._netColor, "4G/5G")
	end
end

function SettingsDLCFloatingView:_applyOffsetParam()
	local param = self.viewParam
	local moveTrans = self._moveTrans
	local parent = moveTrans.parent
	local halfBtn = param.size / 2
	local snapSide = param.snapSide
	local btnPos = recthelper.screenPosToAnchorPos(param.toScreenPos, parent)
	local halfPanelW = recthelper.getWidth(moveTrans) / 2
	local halfScreenW = recthelper.getWidth(parent) / 2
	local screenH = recthelper.getHeight(parent)
	local halfScreenH = screenH / 2

	btnPos.y = btnPos.y - halfScreenH

	if snapSide == 0 then
		panelX = btnPos.x + halfBtn + halfPanelW
		panelY = btnPos.y + self._totalH / 2
	elseif snapSide == 1 then
		panelX = btnPos.x - halfBtn - halfPanelW
		panelY = btnPos.y + self._totalH / 2
	elseif snapSide == 2 then
		panelX = btnPos.x
		panelY = btnPos.y + self._totalH + halfBtn
	else
		panelX = btnPos.x
		panelY = btnPos.y - halfBtn
	end

	panelX = Mathf.Max(-1 * halfScreenW + halfPanelW, panelX)
	panelX = Mathf.Min(halfScreenW - halfPanelW, panelX)
	panelY = Mathf.Min(0, panelY)
	panelY = Mathf.Max(-1 * screenH + self._totalH, panelY)

	recthelper.setAnchor(moveTrans, panelX, panelY)
end

function SettingsDLCFloatingView:_updateBtnResourcePos()
	local btnY = self._btnResourceMinY
	local count = DLCDownloadQueueModel.instance:getCount()
	local scrollY = recthelper.getAnchorY(self._scrollTrans)
	local scrollH = recthelper.getHeight(self._scrollTrans)
	local lastItemBottomY = scrollY + scrollH / 2 - (count * kDLCItemPitch - kDLCItemSpaceV)
	local moveH = recthelper.getHeight(self._moveTrans)

	btnY = lastItemBottomY - recthelper.getHeight(self._btnResource.transform) / 2 - kBtnResourceGapY - moveH / 2

	if btnY < self._btnResourceMinY then
		btnY = self._btnResourceMinY
	end

	self._totalH = -1 * btnY + 41

	recthelper.setAnchorY(self._btnResource.transform, btnY)
	self:_applyOffsetParam()
end

function SettingsDLCFloatingView:onClose()
	self:removeEventCb(DeviceController.instance, DeviceEvent.OnNetworkTypeChange, self.refreshNetworkType, self)
end

function SettingsDLCFloatingView:onDestroyView()
	return
end

function SettingsDLCFloatingView:_onUpdateStatus(dlcType, status)
	if DLCDownloadQueueModel.instance:getCount() == 0 then
		self:closeThis()

		return
	end

	local nowType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()

	if nowType == dlcType then
		DLCDownloadQueueModel.instance:refreshList()
		self:_updateBtnResourcePos()
	end

	if status == DLCEnum.Status.Downloading then
		self._speedCalc:Reset()

		local nowDownloadMO = DLCTypeInfoModel.instance:getDLCTypeInfoMO(dlcType)

		if nowDownloadMO then
			self.nowDownloadName = nowDownloadMO:getName()
			self._lastTimeSize = nowDownloadMO:getCurSize()
		end
	end

	self:updateDownloadInfo()
end

function SettingsDLCFloatingView:updateDownloadSpeed()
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

function SettingsDLCFloatingView:updateDownloadInfo()
	local nowDownloadDLCType = DLCDownloadQueueModel.instance:getNowDownloadingDlcType()
	local speedStr = string.format("%s/s", HotUpdateMgr.fixSizeStr(self._offSetSize))
	local nowDownloadMO

	if nowDownloadDLCType then
		nowDownloadMO = DLCTypeInfoModel.instance:getDLCTypeInfoMO(nowDownloadDLCType)
	end

	if not nowDownloadMO or nowDownloadMO:getStatus() ~= DLCEnum.Status.Downloading then
		speedStr = "0KB/s"
	end

	self._txtdownloading.text = string.format("<color=%s>%s</color>", self._netColor, speedStr)
end

return SettingsDLCFloatingView
