-- chunkname: @modules/logic/tac/pve/system/tech/TacPveFreeTrainingMgr.lua

module("modules.logic.tac.pve.system.tech.TacPveFreeTrainingMgr", package.seeall)

local TacPveFreeTrainingMgr = class("TacPveFreeTrainingMgr", QComponent)

function TacPveFreeTrainingMgr:onInitData()
	self._sourceConfigs = {
		[TacEnum.FreeTrainingSource.Leader20004] = {
			deferToPreparation = false,
			showRemainingHint = false,
			canRefresh = true,
			useQualityPool = false
		},
		[TacEnum.FreeTrainingSource.Expedition] = {
			deferToPreparation = false,
			showRemainingHint = false,
			canRefresh = true,
			useQualityPool = true
		},
		[TacEnum.FreeTrainingSource.Encounter60142] = {
			deferToPreparation = true,
			showRemainingHint = true,
			canRefresh = false,
			useQualityPool = false
		}
	}
	self._inPreparation = false
end

function TacPveFreeTrainingMgr:onInitialize()
	self:addEventCb(self.world, TacPveEvent.OnShowMain_TacPve, self._onShowMain, self)
	self:addEventCb(self.world, TacPveEvent.OnShowRoute_TacPve, self._onLeavePreparation, self)
	self:addEventCb(self.world, TacPveEvent.OnFormationBattleStart_TacPve, self._onLeavePreparation, self)
	self:addEventCb(self.world, TacPveEvent.OnPrepareOperationEnd_TacPve, self._onOperationEnd, self)
end

function TacPveFreeTrainingMgr:onRelease()
	self._sourceConfigs = nil
end

function TacPveFreeTrainingMgr:getActiveConfig()
	return self._sourceConfigs[self.world.extInfo.freeSource]
end

function TacPveFreeTrainingMgr:getActiveQuality()
	return self.world.extInfo.freeQuality
end

function TacPveFreeTrainingMgr:getRemainingHintCount()
	local config = self:getActiveConfig()

	if not config or not config.showRemainingHint then
		return nil
	end

	local source = self.world.extInfo.freeSource
	local total = 1

	for _, item in ipairs(self.world.extInfo.freeQueue) do
		if item.source == source then
			total = total + item.count
		end
	end

	return total
end

function TacPveFreeTrainingMgr:enqueue(source, count, quality)
	local defer = self._sourceConfigs[source].deferToPreparation
	local queue = self.world.extInfo.freeQueue
	local tail = queue[#queue]

	if tail and tail.source == source and tail.quality == quality and tail.defer == defer then
		tail.count = tail.count + count
	else
		table.insert(queue, {
			source = source,
			count = count,
			quality = quality,
			defer = defer
		})
	end

	self.world.extInfo:markDirty()

	if not self.world.rpc:isInOperation() then
		self:_tryGrant(false)
	end
end

function TacPveFreeTrainingMgr:clearPendingBySource(source)
	local queue = self.world.extInfo.freeQueue

	for index = #queue, 1, -1 do
		if queue[index].source == source then
			table.remove(queue, index)
		end
	end

	self.world.extInfo:markDirty()
	self.world:dispatchEvent(TacPveEvent.OnFreeTrainingChange_TacPve)
end

function TacPveFreeTrainingMgr:_onShowMain()
	self._inPreparation = true

	for _, item in ipairs(self.world.extInfo.freeQueue) do
		if item.defer then
			item.defer = false

			self.world.extInfo:markDirty()
		end
	end

	self:_tryGrant(true)
end

function TacPveFreeTrainingMgr:_onLeavePreparation()
	self._inPreparation = false
end

function TacPveFreeTrainingMgr:_onOperationEnd()
	self:_tryGrant(false)
end

function TacPveFreeTrainingMgr:_tryGrant(reopenExisting)
	if not self._inPreparation then
		return
	end

	local tech = self.parent

	if #tech.choices > 0 then
		if reopenExisting then
			ViewMgr.instance:openView(ViewName.TacPveTechSelectView)
		end

		return
	end

	if self:_drawNext() then
		ViewMgr.instance:openView(ViewName.TacPveTechSelectView)
	end

	self.world:dispatchEvent(TacPveEvent.OnFreeTrainingChange_TacPve)
end

function TacPveFreeTrainingMgr:_drawNext()
	local extInfo = self.world.extInfo
	local queue = extInfo.freeQueue
	local consumed = false
	local index = self:_findReadyIndex()

	while index do
		local item = queue[index]

		item.count = item.count - 1

		if item.count == 0 then
			table.remove(queue, index)
		end

		extInfo:markDirty()

		consumed = true

		extInfo:setActiveFreeTraining(item.source, item.quality)

		if self.parent:startFreeTraining(self._sourceConfigs[item.source], item.quality) then
			return true
		end

		extInfo:clearActiveFreeTraining()

		index = self:_findReadyIndex()
	end

	if consumed then
		self.world.rpc:savePrepare(TacEnum.PrepareOperationType.Formation, true)
	end

	return false
end

function TacPveFreeTrainingMgr:_findReadyIndex()
	for index, item in ipairs(self.world.extInfo.freeQueue) do
		if not item.defer then
			return index
		end
	end
end

return TacPveFreeTrainingMgr
