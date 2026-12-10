-- chunkname: @modules/logic/tac/battle/components/bridge/TacBattleBridgeComponent.lua

module("modules.logic.tac.battle.components.bridge.TacBattleBridgeComponent", package.seeall)

local TacBattleBridgeComponent = class("TacBattleBridgeComponent", QComponent)

function TacBattleBridgeComponent:onInitData()
	self._applications = {}
end

function TacBattleBridgeComponent:onEnable()
	self._bridgeDataList = self.parent.data.chessData.bridgeDataList or self.world.bridgeSystem.bridgeDataList

	for _, bridgeData in ipairs(self._bridgeDataList) do
		self:addBridgeData(bridgeData)
	end

	self.parent.attr:initHp()
end

function TacBattleBridgeComponent:onDisable()
	tabletool.clear(self._applications)

	self._bridgeDataList = nil
end

function TacBattleBridgeComponent:onRelease()
	self._applications = nil
end

function TacBattleBridgeComponent:addBridgeData(bridgeData, stackCount)
	if bridgeData.applyType ~= TacBattleEnum.BridgeApplyType.Effect and not stackCount then
		return false
	end

	local actor = self.parent

	if not self.world.bridgeTarget:matchesActor(actor, bridgeData.campId, bridgeData.target, bridgeData.chessType) then
		return false
	end

	local application = {
		effectHandles = {},
		abilitySpecs = {}
	}

	self._applications[bridgeData] = application

	actor.tag:addTags(bridgeData.tags)

	for _, spec in ipairs(bridgeData.effectSpecs) do
		local handle = actor.effect:applyEffectSpecToSelf(spec, stackCount)

		if handle then
			table.insert(application.effectHandles, handle)
		end
	end

	for _, ability in ipairs(bridgeData.abilities) do
		local spec = actor.abilitySystem:createAbility(ability.level, ability.id)

		if spec then
			table.insert(application.abilitySpecs, spec)
		end
	end

	return true
end

function TacBattleBridgeComponent:removeBridgeData(bridgeData)
	local application = self._applications[bridgeData]

	if not application then
		return false
	end

	self._applications[bridgeData] = nil

	local actor = self.parent

	actor.tag:removeTags(bridgeData.tags)

	for _, handle in ipairs(application.effectHandles) do
		actor.effect:removeEffect(handle)
	end

	for _, spec in ipairs(application.abilitySpecs) do
		actor.abilitySystem:removeAbility(spec)
	end

	return true
end

function TacBattleBridgeComponent:isBridgeDataApplied(bridgeData)
	return self._applications ~= nil and self._applications[bridgeData] ~= nil
end

function TacBattleBridgeComponent:getBridgeDataList()
	return self._bridgeDataList
end

function TacBattleBridgeComponent:refreshBridgeData()
	for _, bridgeData in ipairs(self._bridgeDataList) do
		if bridgeData.target ~= TacBattleAssetEnum.BridgeTarget.ChessType and bridgeData.applyType == TacBattleEnum.BridgeApplyType.Effect then
			local matches = self.world.bridgeTarget:matchesActor(self.parent, bridgeData.campId, bridgeData.target, bridgeData.chessType)
			local applied = self._applications[bridgeData] ~= nil

			if applied and not matches then
				self:removeBridgeData(bridgeData)
			elseif matches and not applied then
				self:addBridgeData(bridgeData)
			end
		end
	end
end

return TacBattleBridgeComponent
