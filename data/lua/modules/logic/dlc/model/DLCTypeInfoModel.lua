-- chunkname: @modules/logic/dlc/model/DLCTypeInfoModel.lua

module("modules.logic.dlc.model.DLCTypeInfoModel", package.seeall)

local DLCTypeInfoModel = class("DLCTypeInfoModel", ListScrollModel)

function DLCTypeInfoModel:Init()
	if self._hasInit then
		return
	end

	self._hasInit = true
	self.allData = {}
	self.allDataDict = {}

	local index = 1
	local dlcTypeList = DLCConfig.instance:getAllDLCType()

	for i, v in pairs(dlcTypeList) do
		local dlcType = v.packName
		local newResItem = DLCTypeInfoMO.New()

		newResItem:init(dlcType)

		newResItem.id = index
		index = index + 1

		table.insert(self.allData, newResItem)

		self.allDataDict[dlcType] = newResItem
	end
end

function DLCTypeInfoModel:setActivity(id)
	self._index = id

	local co = DLCConfig.instance:getDLCDownloadGroup(id)
	local list = {}

	if co then
		for i, dlcType in ipairs(co.dlcList) do
			local infoMO = self:getDLCTypeInfoMO(dlcType)

			if infoMO then
				table.insert(list, infoMO)
			end
		end
	end

	table.sort(list, function(a, b)
		if a:getStatus() == b:getStatus() then
			return a:getPriority() < b:getPriority()
		end

		return a:getStatus() > b:getStatus()
	end)
	self:setList(list)
end

function DLCTypeInfoModel:refreshActivity()
	if self._refreshEnable == false then
		return
	end

	if self._index then
		self:setActivity(self._index)
	end
end

function DLCTypeInfoModel:setRefreshEnable(enable)
	self._refreshEnable = enable
end

function DLCTypeInfoModel:updateAllData()
	return
end

function DLCTypeInfoModel:updateSize(dlcType, curSize, allSize)
	local infoMO = self:getDLCTypeInfoMO(dlcType)

	if infoMO then
		infoMO:updateSize(curSize, allSize)
		DLCController.instance:dispatchEvent(DLCEnum.DownloadEvent.ProgressRefresh, dlcType, curSize, allSize)
	end
end

function DLCTypeInfoModel:updateStatus(dlcType, status)
	logNormal("DLCTypeInfoModel:updateStatus dlcType = " .. dlcType .. " status = " .. status)

	local infoMO = self:getDLCTypeInfoMO(dlcType)

	if infoMO then
		infoMO:setStatus(status)
		DLCController.instance:dispatchEvent(DLCEnum.DownloadEvent.UpdateStatus, dlcType, status)

		if status == DLCEnum.Status.Downloaded or status == DLCEnum.Status.NotDownload then
			self:updateAllNeedDownloadSize()
			infoMO:markLastDownloadedSize()
		end

		if status == DLCEnum.Status.Pause then
			infoMO:markLastDownloadedSize()
		end
	end

	DLCTypeInfoModel.instance:refreshActivity()
end

function DLCTypeInfoModel:getDLCTypeInfoMO(dlcType)
	return self.allDataDict and self.allDataDict[dlcType]
end

function DLCTypeInfoModel:getAllDataDict()
	return self.allDataDict
end

function DLCTypeInfoModel:updateAllNeedDownloadSize()
	for i, mo in pairs(self.allDataDict) do
		mo:updateNeedDownloadSize()
	end
end

DLCTypeInfoModel.instance = DLCTypeInfoModel.New()

DLCTypeInfoModel.instance:Init()

return DLCTypeInfoModel
