-- chunkname: @modules/logic/tac/pve/system/leader/TacPveLeaderSkill_20006.lua

module("modules.logic.tac.pve.system.leader.TacPveLeaderSkill_20006", package.seeall)

local TacPveLeaderSkill_20006 = class("TacPveLeaderSkill_20006", QComponent)

function TacPveLeaderSkill_20006:onInitData()
	self._technologyRewards = {
		{
			gold = 3,
			level = 3
		},
		{
			gold = 3,
			level = 5
		},
		{
			gold = 4,
			level = 7
		},
		{
			gold = 6,
			level = 9
		}
	}
end

function TacPveLeaderSkill_20006:onEnable()
	if self.world.playerMgr.leaderId ~= 20006 then
		return
	end

	self:addEventCb(self.world, TacPveEvent.OnTechSelect_TacPve, self._onTechSelect, self)
	self:addEventCb(self.world, TacPveEvent.OnTechLevelChange_TacPve, self._onTechLevelChange, self)
	self:addEventCb(self.world, TacPveEvent.OnChessLimitChange_TacPve, self._refreshCooldownBonus, self)
	self:_refreshCooldownBonus()
end

function TacPveLeaderSkill_20006:onDisable()
	if self._cooldownBonus then
		self.world.actorSystem:removeBridgeData(self._cooldownBonus)
	end

	self._cooldownBonus = nil
end

function TacPveLeaderSkill_20006:onRelease()
	self._cooldownBonus = nil
end

function TacPveLeaderSkill_20006:_onTechSelect(config)
	local reward = self._technologyRewards[tonumber(config.quality)]

	self.world.currency:changeGold(reward.gold)
	self.world:dispatchEvent(TacPveEvent.OnLeaderGoldGainEffect_TacPve)
end

function TacPveLeaderSkill_20006:_onTechLevelChange(level)
	self:_refreshCooldownBonus()

	for quality, reward in ipairs(self._technologyRewards) do
		if level == reward.level then
			self.world.techMgr.freeTraining:enqueue(TacEnum.FreeTrainingSource.Expedition, 1, quality)

			break
		end
	end
end

function TacPveLeaderSkill_20006:_hasCooldownBonus()
	return self.world.techMgr.level > self.world.chessCapacity.level
end

function TacPveLeaderSkill_20006:_refreshCooldownBonus()
	if self:_hasCooldownBonus() then
		if not self._cooldownBonus then
			self._cooldownBonus = TacPveConfig.instance:createLeaderCooldownBonus(TacBattleAssetEnum.CampId.Player)

			self.world.actorSystem:addBridgeData(self._cooldownBonus)
		end
	elseif self._cooldownBonus then
		self.world.actorSystem:removeBridgeData(self._cooldownBonus)

		self._cooldownBonus = nil
	end
end

function TacPveLeaderSkill_20006:appendBattleData(bridgeDataList)
	if self.world.playerMgr.leaderId == 20006 and self:_hasCooldownBonus() then
		table.insert(bridgeDataList, TacPveConfig.instance:createLeaderCooldownBonus(TacBattleAssetEnum.CampId.Player))
	end
end

return TacPveLeaderSkill_20006
