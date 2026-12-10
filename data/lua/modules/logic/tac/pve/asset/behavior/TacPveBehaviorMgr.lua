-- chunkname: @modules/logic/tac/pve/asset/behavior/TacPveBehaviorMgr.lua

module("modules.logic.tac.pve.asset.behavior.TacPveBehaviorMgr", package.seeall)

local TacPveBehaviorMgr = class("TacPveBehaviorMgr", QBehaviorMgr)

function TacPveBehaviorMgr:onInitData()
	self._sources = {}
	self.conditionMgr = self:addComponentByObject(TacPveConditionMgr.New())
	self.actionMgr = self:addComponentByObject(TacPveActionMgr.New())

	TacPveBehaviorMgr.super.onInitData(self)
end

function TacPveBehaviorMgr:onRelease()
	self._sources = nil

	TacPveBehaviorMgr.super.onRelease(self)
end

function TacPveBehaviorMgr:addSource(owner, asset, isRestore)
	assert(not self._sources[owner], "TAC行为来源已挂载")

	local sourceType = asset.triggers and TacEnum.AttributeSourceType.Encounter or TacEnum.AttributeSourceType.Technology
	local source = {
		bridgeDataList = {},
		sourceType = sourceType,
		sourceConfig = owner.config
	}

	self._sources[owner] = source

	if asset.triggers then
		source.trigger = self:addTrigger(asset, source)

		if not isRestore then
			source.trigger:dispatchEvent(QTriggerEnum.Event.OnTriggerCreate)
		end
	elseif asset.actions then
		for _, action in ipairs(asset.actions) do
			if not isRestore or self.actionMgr.actions[action[1]].isPersistent then
				self:executeAction(action[1], action.param, source)
			end
		end
	end
end

function TacPveBehaviorMgr:removeSource(owner)
	local source = self._sources[owner]

	if not source then
		return
	end

	self._sources[owner] = nil

	if source.trigger then
		self:removeTrigger(source.trigger)
	end

	self.actionMgr:removeSourceEffects(source)
end

return TacPveBehaviorMgr
