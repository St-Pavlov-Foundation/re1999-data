-- chunkname: @modules/logic/tac/battle/system/bridge/TacBattleBridgeSystem.lua

module("modules.logic.tac.battle.system.bridge.TacBattleBridgeSystem", package.seeall)

local TacBattleBridgeSystem = class("TacBattleBridgeSystem", QComponent)

function TacBattleBridgeSystem:onInitData()
	self.bridgeDataList = {}
	self._leaderAbilitySpecs = {}
end

function TacBattleBridgeSystem:onDisable()
	self:clearLeaderAbilities()
end

function TacBattleBridgeSystem:onRelease()
	self.bridgeDataList = nil
	self._leaderAbilitySpecs = nil
end

function TacBattleBridgeSystem:applyBattleEffects()
	for _, bridgeData in ipairs(self.bridgeDataList) do
		if bridgeData.applyType == TacBattleEnum.BridgeApplyType.LeaderAbility then
			self:_applyLeaderAbilities(bridgeData)
		elseif bridgeData.applyType == TacBattleEnum.BridgeApplyType.EffectByTargetCount then
			self:_applyEffectsByTargetCount(bridgeData)
		end
	end

	for _, bridgeData in ipairs(self.bridgeDataList) do
		if bridgeData.applyType == TacBattleEnum.BridgeApplyType.MaxHpShield then
			self:_applyMaxHpShield(bridgeData)
		end
	end
end

function TacBattleBridgeSystem:_applyEffectsByTargetCount(bridgeData)
	local actors = self.world.bridgeTarget:getActors(bridgeData.campId, bridgeData.target, bridgeData.chessType)

	for _, actor in ipairs(actors) do
		actor.bridge:addBridgeData(bridgeData, #actors)
		actor.attr:initHp()
	end
end

function TacBattleBridgeSystem:_applyMaxHpShield(bridgeData)
	local actors = self.world.bridgeTarget:getActors(bridgeData.campId, bridgeData.target, bridgeData.chessType)
	local effectAsset = TacBattleConfig.instance:getEffectAsset(TacGasAssetEnum.EffectId.MaxHpShield)

	for _, actor in ipairs(actors) do
		local shieldValue = actor.attr:getValue(TacGasAssetEnum.Attribute.MaxHp) * bridgeData.shieldRate

		if shieldValue > 0 then
			local spec = self.world.gameplayAbilitySystem:createEffectSpec(effectAsset, nil, bridgeData)

			spec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.ShieldValue, shieldValue)
			actor.effect:applyEffectSpecToSelf(spec)
		end
	end
end

function TacBattleBridgeSystem:clearLeaderAbilities()
	for bridgeData in pairs(self._leaderAbilitySpecs) do
		self:_removeLeaderAbilities(bridgeData)
	end
end

function TacBattleBridgeSystem:addBridgeData(bridgeData)
	table.insert(self.bridgeDataList, bridgeData)
end

function TacBattleBridgeSystem:removeBridgeData(bridgeData)
	tabletool.removeValue(self.bridgeDataList, bridgeData)
	self:_removeLeaderAbilities(bridgeData)
end

function TacBattleBridgeSystem:_applyLeaderAbilities(bridgeData)
	local leader = self.world:getCamp(bridgeData.campId).leader

	if not leader then
		return
	end

	local abilitySystem = leader.abilitySystem
	local specs = {}

	self._leaderAbilitySpecs[bridgeData] = specs

	for _, ability in ipairs(bridgeData.abilities) do
		table.insert(specs, abilitySystem:createAbility(ability.level, ability.id))
	end
end

function TacBattleBridgeSystem:_removeLeaderAbilities(bridgeData)
	local specs = self._leaderAbilitySpecs[bridgeData]

	if not specs then
		return
	end

	self._leaderAbilitySpecs[bridgeData] = nil

	for _, spec in ipairs(specs) do
		spec.parent:removeAbility(spec)
	end
end

return TacBattleBridgeSystem
