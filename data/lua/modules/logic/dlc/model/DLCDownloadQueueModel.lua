-- chunkname: @modules/logic/dlc/model/DLCDownloadQueueModel.lua

module("modules.logic.dlc.model.DLCDownloadQueueModel", package.seeall)

local DLCDownloadQueueModel = class("DLCDownloadQueueModel", ListScrollModel)

function DLCDownloadQueueModel:Init()
	self:reInit()
end

function DLCDownloadQueueModel:reInit()
	self:clearQueue()
end

function DLCDownloadQueueModel:clearQueue()
	self.downloadQueue = {}
end

function DLCDownloadQueueModel:getQueueNum()
	return #self.downloadQueue
end

function DLCDownloadQueueModel:addToQueue(dlcType)
	if tabletool.indexOf(self.downloadQueue, dlcType) then
		return
	end

	table.insert(self.downloadQueue, dlcType)
	DLCTypeInfoModel.instance:updateStatus(dlcType, DLCEnum.Status.WaitingDownload)
end

function DLCDownloadQueueModel:removeToQueue(dlcType)
	if tabletool.indexOf(self.downloadQueue, dlcType) then
		tabletool.removeValue(self.downloadQueue, dlcType)
	end
end

function DLCDownloadQueueModel:setDownloadingDlcType(dlcType)
	if self._nowDownloadingDlcType == dlcType then
		return
	end

	if self._nowDownloadingDlcType then
		table.insert(self.downloadQueue, 1, self._nowDownloadingDlcType)
		DLCTypeInfoModel.instance:updateStatus(self._nowDownloadingDlcType, DLCEnum.Status.WaitingDownload)
	end

	for i = #self.downloadQueue, 1, -1 do
		if self.downloadQueue[i] == dlcType then
			table.remove(self.downloadQueue, i)
		end
	end

	self._nowDownloadingDlcType = dlcType
end

function DLCDownloadQueueModel:getNextDownloadingDlcType()
	self._nowDownloadingDlcType = nil

	if #self.downloadQueue == 0 then
		return nil
	end

	local nextDlcType = table.remove(self.downloadQueue, 1)

	return nextDlcType
end

function DLCDownloadQueueModel:getNowDownloadingDlcType()
	return self._nowDownloadingDlcType
end

function DLCDownloadQueueModel:forceSetDownloadingDlcType(dlcType)
	self._forceSetDownloadingDlcType = dlcType
end

function DLCDownloadQueueModel:getForceSetDownloadingDlcType()
	local temp = self._forceSetDownloadingDlcType

	self._forceSetDownloadingDlcType = nil

	return temp
end

function DLCDownloadQueueModel:refreshList()
	local list = {}

	if self._nowDownloadingDlcType then
		local infoMO = DLCTypeInfoModel.instance:getDLCTypeInfoMO(self._nowDownloadingDlcType)

		if infoMO and infoMO:getStatus() == DLCEnum.Status.Downloading then
			table.insert(list, infoMO)
		end
	end

	for i, dlcType in ipairs(self.downloadQueue) do
		local infoMO = DLCTypeInfoModel.instance:getDLCTypeInfoMO(dlcType)

		if infoMO then
			table.insert(list, infoMO)
		end
	end

	local all = DLCTypeInfoModel.instance:getAllDataDict()

	for i, infoMO in pairs(all) do
		if infoMO:getStatus() == DLCEnum.Status.Pause then
			table.insert(list, infoMO)
		end
	end

	self:setList(list)
end

DLCDownloadQueueModel.instance = DLCDownloadQueueModel.New()

return DLCDownloadQueueModel
