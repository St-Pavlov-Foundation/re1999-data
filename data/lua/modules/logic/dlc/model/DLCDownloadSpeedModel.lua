-- chunkname: @modules/logic/dlc/model/DLCDownloadSpeedModel.lua

module("modules.logic.dlc.model.DLCDownloadSpeedModel", package.seeall)

local DLCDownloadSpeedModel = class("DLCDownloadSpeedModel", ListScrollModel)
local FixedQueue = {}

FixedQueue.__index = FixedQueue

function FixedQueue.New(maxLen)
	local self = setmetatable({}, FixedQueue)

	self.maxLen = maxLen or 10
	self.items = {}

	return self
end

function FixedQueue:Add(item)
	table.insert(self.items, item)

	if #self.items > self.maxLen then
		table.remove(self.items, 1)
	end
end

function FixedQueue:Clear()
	self.items = {}
end

function FixedQueue:GetAvg()
	if #self.items == 0 then
		return 0
	end

	local sum = 0

	for i, v in ipairs(self.items) do
		sum = sum + v
	end

	return sum / #self.items
end

local kDefaultWindowSize = 5

function DLCDownloadSpeedModel:Reset(maxLen)
	self._queue = FixedQueue.New(maxLen or kDefaultWindowSize)
end

function DLCDownloadSpeedModel:AddData(size)
	if not self._queue then
		self:Reset()
	end

	self._queue:Add(size or 0)

	return self._queue:GetAvg()
end

function DLCDownloadSpeedModel:GetAvgSize()
	if not self._queue then
		return 0
	end

	return self._queue:GetAvg()
end

DLCDownloadSpeedModel.instance = DLCDownloadSpeedModel.New()

return DLCDownloadSpeedModel
