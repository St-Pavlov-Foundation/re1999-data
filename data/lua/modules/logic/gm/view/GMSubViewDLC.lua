-- chunkname: @modules/logic/gm/view/GMSubViewDLC.lua

module("modules.logic.gm.view.GMSubViewDLC", package.seeall)

local GMSubViewDLC = class("GMSubViewDLC", GMSubViewBase)

function GMSubViewDLC:ctor()
	self.tabName = "DLC"
end

function GMSubViewDLC:initViewContent()
	if self._inited then
		return
	end

	GMSubViewBase.initViewContent(self)
	self:addTitleSplitLine("DLC管理")
	self:addLabel("L1", "DLC名称：")

	self._inpDLC = self:addInputText("L1", "", "")

	self:addButton("L1", "下载", self._onClickDownload, self)
	self:addButton("L1", "删除", self._onClickDelete, self)
	self:addButton("L2", "获取大小", self._onClickGetSize, self)

	self._input = self:addInputText("L2", "", "DLC需要下载大小", nil, nil, {
		w = 1400,
		h = 700
	})
	self._input.inputField.lineType = MultiLineNewline

	self._inpDLC:SetText(PlayerPrefsHelper.getString(PlayerPrefsKey.GMToolViewDLC, ""))
end

function GMSubViewDLC:_onClickDownload()
	local packName = self._inpDLC:GetText()

	PlayerPrefsHelper.setString(PlayerPrefsKey.GMToolViewDLC, packName)

	local diffList, allSize, dlcTypeList = OptionPackageDownloadMgr.instance:getDLCDiff(packName)

	SLFramework.GameUpdate.MassHotUpdate.Instance.useBackground = false

	SLFramework.GameUpdate.MassHotUpdate.Instance:SetLoadFilesLua(diffList)
	SLFramework.GameUpdate.MassHotUpdate.Instance:StartLoad()
end

function GMSubViewDLC:_onClickDelete()
	local packName = self._inpDLC:GetText()

	PlayerPrefsHelper.setString(PlayerPrefsKey.GMToolViewDLC, packName)

	local diffList, allSize, dlcTypeList = OptionPackageDownloadMgr.instance:getDLCDiff(packName)

	for i, v in ipairs(dlcTypeList) do
		SLFramework.ResChecker.Instance:DelResByType(v)
	end
end

function GMSubViewDLC:_onClickGetSize()
	local packName = self._inpDLC:GetText()

	PlayerPrefsHelper.setString(PlayerPrefsKey.GMToolViewDLC, packName)

	local diffList, allSize, dlcTypeList = OptionPackageDownloadMgr.instance:getDLCDiff(packName)

	self._inpDLC:SetText(string.format("DLC需要下载大小:%s\n%s", HotUpdateMgr.fixSizeMB(allSize), allSize))
end

return GMSubViewDLC
