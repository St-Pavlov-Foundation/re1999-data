-- chunkname: @modules/logic/tac/pve/system/TacPveChessCapacity.lua

module("modules.logic.tac.pve.system.TacPveChessCapacity", package.seeall)

local TacPveChessCapacity = class("TacPveChessCapacity", QComponent)

function TacPveChessCapacity:onInitData(level)
	self.level = level
	self.maxLevel = #TacPveConfig.instance.battlefieldConfig.configList
	self.capacity = TacPveConfig.instance:getBattlefieldConfig(self.level).capacity
	self._bonusCapacities = {}
	self._maxLevelLimits = {}
	self._lifeCosts = {}
end

function TacPveChessCapacity:onRelease()
	self._bonusCapacities = nil
	self._maxLevelLimits = nil
	self._lifeCosts = nil
end

function TacPveChessCapacity:addBonusCapacity(sourceId, count)
	if self._bonusCapacities[sourceId] == count then
		return
	end

	self._bonusCapacities[sourceId] = count

	self.world:dispatchEvent(TacPveEvent.OnBonusCapacityChange_TacPve)
end

function TacPveChessCapacity:removeBonusCapacity(sourceId)
	if not self._bonusCapacities[sourceId] then
		return
	end

	self._bonusCapacities[sourceId] = nil

	self.world:dispatchEvent(TacPveEvent.OnBonusCapacityChange_TacPve)
end

function TacPveChessCapacity:getCapacity()
	local bonus = 0

	for _, count in pairs(self._bonusCapacities) do
		bonus = bonus + count
	end

	return self.capacity + bonus
end

function TacPveChessCapacity:setMaxLevelLimit(sourceId, level)
	if self._maxLevelLimits[sourceId] == level then
		return
	end

	self._maxLevelLimits[sourceId] = level

	self.world:dispatchEvent(TacPveEvent.OnUpgradeRuleChange_TacPve)
end

function TacPveChessCapacity:removeMaxLevelLimit(sourceId)
	self:setMaxLevelLimit(sourceId, nil)
end

function TacPveChessCapacity:getMaxLevelLimit()
	local limit = self.maxLevel

	for _, level in pairs(self._maxLevelLimits) do
		limit = math.min(limit, level)
	end

	return limit
end

function TacPveChessCapacity:addLifeCost(sourceId, rule)
	if self._lifeCosts[sourceId] == rule then
		return
	end

	self._lifeCosts[sourceId] = rule

	self.world:dispatchEvent(TacPveEvent.OnUpgradeRuleChange_TacPve)
end

function TacPveChessCapacity:removeLifeCost(sourceId)
	if not self._lifeCosts[sourceId] then
		return
	end

	self._lifeCosts[sourceId] = nil

	self.world:dispatchEvent(TacPveEvent.OnUpgradeRuleChange_TacPve)
end

function TacPveChessCapacity:getLifeCost()
	local cost = 0
	local minRemainingHp = 1

	for _, rule in pairs(self._lifeCosts) do
		if type(rule) == "number" then
			cost = cost + rule
		else
			cost = cost + rule.cost
			minRemainingHp = math.max(minRemainingHp, rule.minRemainingHp)
		end
	end

	return cost, minRemainingHp
end

function TacPveChessCapacity:canUpgrade()
	if self.level >= self:getMaxLevelLimit() then
		return
	end

	local lifeCost, minRemainingHp = self:getLifeCost()

	if lifeCost > 0 then
		if minRemainingHp <= self.world.playerMgr.hp - lifeCost then
			return lifeCost, true
		end

		return
	end

	local cost = TacPveConfig.instance:getBattlefieldConfig(self.level).cost

	if self.world.currency:hasEnoughGold(cost) then
		return cost, false
	end
end

function TacPveChessCapacity:upgrade()
	local cost, useLife = self:canUpgrade()

	if not cost then
		return false
	end

	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.UpgradeBattlefield)
	self:_applyLevel(cost, useLife)
	self.world.rpc:endOperation()
	TacStatHelper.instance:sendPveBattlefieldUp(useLife and 0 or cost)

	return true
end

function TacPveChessCapacity:gainLevel(cost)
	if cost ~= nil then
		local currentCost, useLife = self:canUpgrade()

		if currentCost == cost then
			self:_applyLevel(cost, useLife)
		end
	elseif self.level < self:getMaxLevelLimit() then
		self:_applyLevel()
	end
end

function TacPveChessCapacity:_applyLevel(cost, useLife)
	local level = self.level + 1

	self.level = level
	self.capacity = TacPveConfig.instance:getBattlefieldConfig(level).capacity

	if useLife then
		self.world.playerMgr:changeHp(-cost)
	elseif cost ~= nil then
		self.world.currency:changeGold(-cost)
	end

	self.world:dispatchEvent(TacPveEvent.OnChessLimitChange_TacPve)
	self.world.behaviorMgr:dispatchEvent(TacPveTriggerEnum.Event.OnCapacityLevelUp, level)
end

return TacPveChessCapacity
