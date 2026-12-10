-- chunkname: @modules/logic/tac/pve/config/TacPveConfig.lua

module("modules.logic.tac.pve.config.TacPveConfig", package.seeall)

local TacPveConfig = class("TacPveConfig", BaseConfig)

function TacPveConfig:onInit()
	self._routeConfig = nil
	self.battleActions = {
		[TacActionEnum.Action.CreateAllianceEffects] = self._initAllianceEffects,
		[TacActionEnum.Action.CreateAllianceEffectsByCount] = self._initAllianceEffectsByCount,
		[TacActionEnum.Action.CreateAllianceShield] = self._initAllianceShield,
		[TacActionEnum.Action.CreateLeaderAbility] = self._initLeaderAbility,
		[TacActionEnum.Action.CreateAllianceTags] = self._initAllianceTags,
		[TacActionEnum.Action.CreateAllianceAbilities] = self._initAllianceAbilities
	}
	self._battleLevels = require("modules.logic.tac.pve.asset.TacBattleLevels")
	self.eventPools = require("modules.logic.tac.pve.asset.TacEventPools")
end

function TacPveConfig:onConfigLoaded(configName, configTable)
	if configName == "tac_leve_line" then
		self._routeConfig = configTable
	elseif configName == "tac_technology" then
		self.technologyConfig = configTable
	elseif configName == "tac_battlefield" then
		self.battlefieldConfig = configTable
	elseif configName == "tac_constant" then
		self.chessMaxLevel = tonumber(configTable.configDict[TacEnum.ConstId.PveChessMaxLevel].value)
		self.specialtyChessMaxLevel = tonumber(configTable.configDict[TacEnum.ConstId.PveSpecialtyChessMaxLevel].value)
		self.baseSellPrices = string.splitToNumber(configTable.configDict[TacEnum.ConstId.PveSellPrice].value, "|")
	end
end

function TacPveConfig:reqConfigNames()
	return {
		"tac_leve_line",
		"tac_technology",
		"tac_battlefield",
		"tac_constant"
	}
end

function TacPveConfig:getTechnologyConfig(level)
	return self.technologyConfig.configDict[level]
end

function TacPveConfig:isTechnologyAvailableForLineup(techConfig, leaderId, chessIds)
	local armType = tonumber(techConfig.armType)

	if armType == TacBattleAssetEnum.ChessType.HeroCommander then
		return leaderId == TacEnum.LeaderId.Argus
	end

	return not armType or armType == 0 or tabletool.indexOf(chessIds, armType) ~= nil
end

function TacPveConfig:getBattlefieldConfig(level)
	return self.battlefieldConfig.configDict[level]
end

function TacPveConfig:getRouteNodes(difficultyId)
	local difficultyConfig = TacOuterConfig.instance:getDifficultyConfig(difficultyId)
	local nodes = {}

	for _, nodeConfig in pairs(self._routeConfig.configDict[difficultyConfig.levelLine]) do
		table.insert(nodes, nodeConfig)
	end

	table.sort(nodes, self._compareRouteNodes)

	return nodes
end

function TacPveConfig:getRouteNodeConfig(difficultyId, node)
	local difficultyConfig = TacOuterConfig.instance:getDifficultyConfig(difficultyId)

	return self._routeConfig.configDict[difficultyConfig.levelLine][node]
end

function TacPveConfig._compareRouteNodes(left, right)
	return left.node < right.node
end

function TacPveConfig:getBattleLevelConfig(levelId)
	return self._battleLevels[levelId]
end

function TacPveConfig:getEncounterBehaviorAsset(encounterId)
	local assetClass = _G["TacPveTrigger_" .. encounterId]

	if assetClass then
		return assetClass.New()
	end
end

function TacPveConfig:getTechBehaviorAsset(techId)
	local config = TacOuterConfig.instance:getTechConfig(techId)

	if config and config.type == TacEnum.TechnologyType.Attribute then
		return TacPveTechAsset.New(config)
	end

	local assetClass = _G["TacPveTech_" .. techId]

	if assetClass then
		return assetClass.New()
	end
end

function TacPveConfig:getTechAttributes(techId)
	local attributes = {}
	local asset = self:getTechBehaviorAsset(techId)

	if not asset then
		return attributes
	end

	for _, action in ipairs(asset.actions) do
		if action[1] == TacActionEnum.Action.CreateAllianceEffects then
			for _, modifier in ipairs(action.param.effect.modifiers) do
				table.insert(attributes, modifier)
			end
		end
	end

	return attributes
end

function TacPveConfig:appendEncounterBattleData(bridgeDataList, encounterId, campId)
	local asset = self:getEncounterBehaviorAsset(encounterId)

	if not asset then
		return
	end

	local config = TacOuterConfig.instance:getEventEffectConfig(encounterId)

	for _, trigger in ipairs(asset.triggers) do
		if tabletool.indexOf(trigger.events, QTriggerEnum.Event.OnTriggerAdd) and not trigger.conditions then
			self:_appendBattleActions(bridgeDataList, trigger.actions, campId, TacEnum.AttributeSourceType.Encounter, config)
		end
	end
end

function TacPveConfig:appendTechnologyBattleData(bridgeDataList, techId, campId)
	local asset = self:getTechBehaviorAsset(techId)

	if asset then
		local config = TacOuterConfig.instance:getTechConfig(techId)

		self:_appendBattleActions(bridgeDataList, asset.actions, campId, TacEnum.AttributeSourceType.Technology, config)
	end
end

function TacPveConfig:createLeaderCapacityBonus(campId, emptyCapacity)
	if emptyCapacity <= 0 then
		return
	end

	local effect = TacAttributeEffectAsset.New({
		TacGameplayModifierInfo.New({
			attribute = TacGasAssetEnum.Attribute.GeneralDamageMultiplier,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
			value = emptyCapacity * 0.1
		}),
		TacGameplayModifierInfo.New({
			attribute = TacGasAssetEnum.Attribute.DamageReduction,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
			value = emptyCapacity * 0.05
		})
	})
	local data = TacBattleBridgeData.New()

	data:initEffect(campId, TacBattleAssetEnum.BridgeTarget.ChessType, TacBattleAssetEnum.ChessType.HeroCommander, effect, TacBattleEnum.BridgeApplyType.Effect)
	data:setSource(TacEnum.AttributeSourceType.Leader, TacOuterConfig.instance:getLeaderConfig(TacEnum.LeaderId.Argus))

	return data
end

function TacPveConfig:createLeaderCooldownBonus(campId)
	local effect = TacAttributeEffectAsset.New({
		TacGameplayModifierInfo.New({
			value = 0.2,
			attribute = TacGasAssetEnum.Attribute.CooldownReduction,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed
		})
	})
	local data = TacBattleBridgeData.New()

	data:initEffect(campId, TacBattleAssetEnum.BridgeTarget.ChessType, nil, effect, TacBattleEnum.BridgeApplyType.Effect)
	data:setSource(TacEnum.AttributeSourceType.Leader, TacOuterConfig.instance:getLeaderConfig(TacEnum.LeaderId.Voyager))

	return data
end

function TacPveConfig:getEncounterBonusCapacityById(encounterId)
	local bonus = 0
	local asset = self:getEncounterBehaviorAsset(encounterId)

	if not asset then
		return bonus
	end

	for _, trigger in ipairs(asset.triggers) do
		if tabletool.indexOf(trigger.events, QTriggerEnum.Event.OnTriggerAdd) and not trigger.conditions then
			for _, action in ipairs(trigger.actions) do
				if action[1] == TacActionEnum.Action.AddDeployCapacity then
					bonus = bonus + action.param
				end
			end
		end
	end

	return bonus
end

function TacPveConfig:getEncounterBonusCapacity(encounterIds)
	local bonus = 0

	if not encounterIds then
		return bonus
	end

	for _, encounterId in ipairs(encounterIds) do
		bonus = bonus + self:getEncounterBonusCapacityById(encounterId)
	end

	return bonus
end

function TacPveConfig:appendLeaderBattleData(bridgeDataList, lineup, campId, encounterIds)
	local commanderId = lineup.commanderId

	if commanderId == TacEnum.LeaderId.Argus then
		local battlefieldConfig = self:getBattlefieldConfig(lineup.battlefieldLevel)

		if battlefieldConfig then
			local capacity = battlefieldConfig.capacity + self:getEncounterBonusCapacity(encounterIds)
			local data = self:createLeaderCapacityBonus(campId, capacity - #lineup.chessList)

			if data then
				table.insert(bridgeDataList, data)
			end
		end
	elseif commanderId == TacEnum.LeaderId.Voyager and lineup.techLevel > lineup.battlefieldLevel then
		table.insert(bridgeDataList, self:createLeaderCooldownBonus(campId))
	end
end

function TacPveConfig:_appendBattleActions(bridgeDataList, actions, campId, sourceType, sourceConfig)
	for _, action in ipairs(actions) do
		if self.battleActions[action[1]] then
			local data = TacBattleBridgeData.New()

			self:initBattleData(data, action[1], action.param, campId)
			data:setSource(sourceType, sourceConfig)
			table.insert(bridgeDataList, data)
		end
	end
end

function TacPveConfig:initBattleData(data, actionType, param, campId)
	local init = assert(self.battleActions[actionType], string.format("TAC 行为 %s 没有对应的战斗数据转换", actionType))

	init(self, data, param, campId)
end

function TacPveConfig:_initAllianceEffects(data, param, campId)
	data:initEffect(campId, param.target, param.chessType, param.effect, TacBattleEnum.BridgeApplyType.Effect)
end

function TacPveConfig:_initAllianceEffectsByCount(data, param, campId)
	data:initEffect(campId, param.target, param.chessType, param.effect, TacBattleEnum.BridgeApplyType.EffectByTargetCount)
end

function TacPveConfig:_initAllianceShield(data, param, campId)
	data:initShield(campId, param.target, param.chessType, param.shieldRate)
end

function TacPveConfig:_initLeaderAbility(data, param, campId)
	data:initLeaderAbility(campId, param.abilityId, param.level)
end

function TacPveConfig:_initAllianceTags(data, param, campId)
	data:init(campId, param.target, param.chessType)

	for _, tag in ipairs(param.tags) do
		table.insert(data.tags, tag)
	end
end

function TacPveConfig:_initAllianceAbilities(data, param, campId)
	data:init(campId, param.target, param.chessType)

	for _, ability in ipairs(param.abilities) do
		table.insert(data.abilities, {
			id = ability.id,
			level = ability.level
		})
	end
end

TacPveConfig.instance = TacPveConfig.New()

return TacPveConfig
