-- chunkname: @modules/logic/fight/mgr/FightSilentAssetLoaderMgr.lua

module("modules.logic.fight.mgr.FightSilentAssetLoaderMgr", package.seeall)

local FightSilentAssetLoaderMgr = class("FightSilentAssetLoaderMgr", FightBaseClass)
local DEFAULT_INTERVAL = 0.2

function FightSilentAssetLoaderMgr:onConstructor(interval)
	self._interval = interval or DEFAULT_INTERVAL
	self._pendingQueue = {}
	self._trackedSet = {}
	self._loadingItems = {}
	self._timer = nil
end

function FightSilentAssetLoaderMgr:addAsset(path)
	if not path or path == "" then
		return
	end

	if self._trackedSet[path] then
		return
	end

	self._trackedSet[path] = true

	table.insert(self._pendingQueue, path)
	self:_ensureTimer()
end

function FightSilentAssetLoaderMgr:addAssets(pathList)
	if not pathList then
		return
	end

	for i = 1, #pathList do
		self:addAsset(pathList[i])
	end
end

function FightSilentAssetLoaderMgr:unloadAsset(path)
	if not path or path == "" then
		return
	end

	self:_removeFromPending(path)

	local item = self._loadingItems and self._loadingItems[path]

	if item then
		self._loadingItems[path] = nil

		if not item.IS_DISPOSED then
			item:disposeSelf()
		end
	end

	if self._trackedSet then
		self._trackedSet[path] = nil
	end
end

function FightSilentAssetLoaderMgr:unloadAssets(pathList)
	if not pathList then
		return
	end

	for i = 1, #pathList do
		self:unloadAsset(pathList[i])
	end
end

function FightSilentAssetLoaderMgr:unloadAll()
	self:com_cancelTimer(self._timer)

	self._timer = nil

	if self._loadingItems then
		for _, item in pairs(self._loadingItems) do
			if not item.IS_DISPOSED then
				item:disposeSelf()
			end
		end
	end

	self._loadingItems = {}
	self._pendingQueue = {}
	self._trackedSet = {}
end

function FightSilentAssetLoaderMgr:isAssetReady(path)
	return FightGameMgr.loaderMgr:getAsset(path) ~= nil
end

function FightSilentAssetLoaderMgr:_ensureTimer()
	if self._timer then
		return
	end

	self._timer = self:com_registRepeatTimer(self._onTimer, self._interval, -1)
end

function FightSilentAssetLoaderMgr:_onTimer()
	if #self._pendingQueue == 0 then
		self:com_cancelTimer(self._timer)

		self._timer = nil

		return
	end

	local path = table.remove(self._pendingQueue, 1)
	local item = self:newClass(FightLoaderItem, path, self._onAssetLoaded, self, path)

	self._loadingItems[path] = item

	item:startLoad()
end

function FightSilentAssetLoaderMgr:_removeFromPending(path)
	local queue = self._pendingQueue

	if not queue then
		return
	end

	for i = #queue, 1, -1 do
		if queue[i] == path then
			table.remove(queue, i)
		end
	end
end

function FightSilentAssetLoaderMgr:_onAssetLoaded(success, assetItem, path)
	return
end

function FightSilentAssetLoaderMgr:onDestructor()
	self:com_cancelTimer(self._timer)

	self._timer = nil
	self._pendingQueue = nil
	self._trackedSet = nil
	self._loadingItems = nil
end

return FightSilentAssetLoaderMgr
