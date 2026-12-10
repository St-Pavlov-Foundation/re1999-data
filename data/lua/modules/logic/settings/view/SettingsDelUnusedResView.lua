-- chunkname: @modules/logic/settings/view/SettingsDelUnusedResView.lua

module("modules.logic.settings.view.SettingsDelUnusedResView", package.seeall)

local SettingsDelUnusedResView = class("SettingsDelUnusedResView", BaseView)

function SettingsDelUnusedResView:onInitView()
	self._scrollcontent = gohelper.findChild(self.viewGO, "view/#scroll_content/viewport/content")
	self._btndelete = gohelper.findChildButtonWithAudio(self.viewGO, "view/btn/#btn_delete")
	self._btncancel = gohelper.findChildButtonWithAudio(self.viewGO, "view/btn/#btn_cancel")
	self._simageleftbg = gohelper.findChildSingleImage(self.viewGO, "view/bg/#simage_leftbg")
	self._simagerightbg = gohelper.findChildSingleImage(self.viewGO, "view/bg/#simage_rightbg")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function SettingsDelUnusedResView:addEvents()
	self._btncancel:AddClickListener(self._btncloseOnClick, self)
	self._btndelete:AddClickListener(self._btndeleteOnClick, self)
end

function SettingsDelUnusedResView:removeEvents()
	self._btncancel:RemoveClickListener()
	self._btndelete:RemoveClickListener()
end

function SettingsDelUnusedResView:_btndeleteOnClick()
	if OptionPackageDownloadMgr.instance:useLuaCheck() then
		if self._selecetType == 2 then
			for i, packname in pairs(OptionPackageEnum.Package) do
				OptionPackageDownloadMgr.instance:deleteDLCTypeRes(packname)
			end
		end

		SLFramework.ResChecker.Instance:DelUnusedRes(1)
	else
		if self._selecetType == 2 then
			local supportLangList = HotUpdateVoiceMgr.instance:getSupportVoiceLangs()

			for i, packname in pairs(OptionPackageEnum.Package) do
				HotUpdateOptionPackageMgr.instance:delLocalPackSetName(packname)
			end
		end

		SLFramework.ResChecker.Instance:DelUnusedRes(self._selecetType)
	end

	PlayerPrefsHelper.setNumber(PlayerPrefsKey.Manual_FixRes, 1)
	SLFramework.FileHelper.DeleteFile(SLFramework.ResChecker.OutVersionPath)
	ResCheckMgr.instance:DeleteOutVersion()
	GameFacade.showMessageBox(MessageBoxIdDefine.DeleteUnusedResDone, MsgBoxEnum.BoxType.Yes, function()
		PlayerPrefsHelper.save()

		if BootNativeUtil.isAndroid() then
			if SDKMgr.restartGame ~= nil then
				SDKMgr.instance:restartGame()
			else
				ProjBooter.instance:quitGame()
			end
		else
			ProjBooter.instance:quitGame()
		end
	end)
	self:closeThis()
end

function SettingsDelUnusedResView:_btncloseOnClick()
	SLFramework.ResChecker.Instance:ClearUnusedResList()
	self:closeThis()
end

function SettingsDelUnusedResView:_editableInitView()
	self._simageleftbg:LoadImage(ResUrl.getCommonIcon("bg_1"))
	self._simagerightbg:LoadImage(ResUrl.getCommonIcon("bg_2"))

	local saveType = {
		"res-HD"
	}
	local unusedResSizeArr = SLFramework.ResChecker.Instance:GetUnusedResSize(saveType)
	local delDLCTypeList = {}

	for i, dlcType in pairs(OptionPackageEnum.Package) do
		table.insert(delDLCTypeList, dlcType)
	end

	local size1 = tonumber(tostring(unusedResSizeArr[0]))
	local size2 = tonumber(tostring(unusedResSizeArr[1])) + size1

	if OptionPackageDownloadMgr.instance:useLuaCheck() then
		local allFileDict, allFileSize = OptionPackageDownloadMgr.instance:getCanDeleteDLCTypeRes(delDLCTypeList, true)

		size2 = size1 + allFileSize
	end

	local sizeStr1 = size1 > 0 and HotUpdateMgr.fixSizeStr(size1) or "0KB"
	local sizeStr2 = size2 > 0 and HotUpdateMgr.fixSizeStr(size2) or "0KB"

	self._listData = {
		{
			type = 1,
			txt = luaLang("SettingsDelUnusedResView_1"),
			tips = luaLang("SettingsDelUnusedResView_1_tips"),
			sizeStr = sizeStr1
		},
		{
			type = 2,
			txt = luaLang("SettingsDelUnusedResView_2"),
			tips = luaLang("SettingsDelUnusedResView_2_tips"),
			sizeStr = sizeStr2
		}
	}

	self.viewContainer:setListData(self._listData)

	self._cellList = {}

	for i, v in ipairs(self._listData) do
		local go1 = self:getResInst(self.viewContainer._viewSetting.otherRes[1], self._scrollcontent, "cell_" .. i)
		local cell = SettingsDelUnusedResListItem.New()

		cell:initGO(go1)
		cell:onUpdateMO(v)
		table.insert(self._cellList, cell)
	end

	self:selectCell(1)
end

function SettingsDelUnusedResView:selectCell(selecetType)
	for i, cell in ipairs(self._cellList) do
		local isSelect = cell._mo.type == selecetType

		cell:onSelect(isSelect)

		if isSelect then
			self._selecetType = selecetType
		end
	end
end

function SettingsDelUnusedResView:onUpdateParam()
	self:_refreshButton()
end

function SettingsDelUnusedResView:onOpen()
	self:addEventCb(SettingsVoicePackageController.instance, SettingsEvent.OnChangeSelecetDelUnusedRes, self.selectCell, self)
end

function SettingsDelUnusedResView:onClose()
	self:removeEventCb(SettingsVoicePackageController.instance, SettingsEvent.OnChangeSelecetDelUnusedRes, self.selectCell, self)

	for i, cell in ipairs(self._cellList) do
		cell:onClose()
	end
end

function SettingsDelUnusedResView:onDestroyView()
	self._simageleftbg:UnLoadImage()
	self._simagerightbg:UnLoadImage()
end

return SettingsDelUnusedResView
