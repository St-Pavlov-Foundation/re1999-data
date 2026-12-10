-- chunkname: @modules/logic/tac/battle/config/TacBattleConfig.lua

module("modules.logic.tac.battle.config.TacBattleConfig", package.seeall)

local TacBattleConfig = class("TacBattleConfig", BaseConfig)

function TacBattleConfig:onInit()
	self._unitConfig = nil
	self._attributeConfig = nil
	self._attributeLayout = nil
	self._unitAttributeConfig = {}
	self._abilityConfig = nil
	self._effectConfig = nil
	self.cacheBattleAssets = true
	self._abilityDefines = {}
	self._abilityBlueprints = {}
	self._effectAssets = {}
	self._timelineAssets = {}
	self._behaviorTrees = {}
	self.formationBoard = {
		rowCount = 5,
		columnCount = 5,
		topLeft = {
			x = 0.08064516129032258,
			y = 0.009433962264150943
		},
		topRight = {
			x = 0.9233870967741935,
			y = 0.009433962264150943
		},
		bottomRight = {
			x = 0.9879032258064516,
			y = 0.9842767295597484
		},
		bottomLeft = {
			x = 0.012096774193548387,
			y = 0.9842767295597484
		}
	}
	self.previewBoard = {
		rowCount = 5,
		columnCount = 10,
		topLeft = {
			x = 0.0711340206185567,
			y = 0.00949367088607595
		},
		topRight = {
			x = 0.9288659793814433,
			y = 0.00949367088607595
		},
		bottomRight = {
			x = 0.9948453608247423,
			y = 0.9778481012658228
		},
		bottomLeft = {
			x = 0.005154639175257732,
			y = 0.9778481012658228
		}
	}
end

function TacBattleConfig:reInit()
	self:onInit()
end

function TacBattleConfig:onConfigLoaded(configName, configTable)
	if configName == "tac_actor" then
		self._unitConfig = configTable
	elseif configName == "tac_attr" then
		self._attributeConfig = configTable
		self._attributeLayout = nil
	elseif configName == "tac_actor_attr" then
		self._unitAttributeConfig = {}

		for _, config in ipairs(configTable.configList) do
			local attributes = self._unitAttributeConfig[config.type]

			if not attributes then
				attributes = {}
				self._unitAttributeConfig[config.type] = attributes
			end

			attributes[config.star] = config
		end
	elseif configName == "tac_ability" then
		self._abilityConfig = configTable
	elseif configName == "tac_effect" then
		self._effectConfig = configTable
	end
end

function TacBattleConfig:reqConfigNames()
	return {
		"tac_actor",
		"tac_attr",
		"tac_actor_attr",
		"tac_ability",
		"tac_effect"
	}
end

function TacBattleConfig:getUnitConfigList()
	return self._unitConfig.configList
end

function TacBattleConfig:getUnitConfig(unitId)
	return self._unitConfig.configDict[unitId]
end

function TacBattleConfig:getActorSpriteConfig(unitId)
	local unitConfig = self:getUnitConfig(unitId)

	return TacActorSpriteAsset[unitConfig.res]
end

function TacBattleConfig:getAttributeConfig(attributeId)
	return self._attributeConfig.configDict[attributeId]
end

function TacBattleConfig:getAttributeLayout()
	if not self._attributeLayout then
		self._attributeLayout = TacAttributeLayout.New(self._attributeConfig.configDict)
	end

	return self._attributeLayout
end

function TacBattleConfig:getUnitAttributeConfig(unitId, level)
	local attributes = self._unitAttributeConfig[unitId]
	local config = attributes[level]

	if not config then
		logError(string.format("tac_actor_attr 缺少兵种 %s 的 %s 星属性配置，使用 1 星配置", unitId, level))

		return attributes[1]
	end

	return config
end

function TacBattleConfig:getAbilityConfig(abilityId)
	return self._abilityConfig.configDict[abilityId]
end

function TacBattleConfig:clearBattleAssetCache()
	tabletool.clear(self._abilityDefines)
	tabletool.clear(self._abilityBlueprints)
	tabletool.clear(self._effectAssets)
	tabletool.clear(self._timelineAssets)
	tabletool.clear(self._behaviorTrees)
end

function TacBattleConfig:preloadBattleAssets()
	if SLFramework.FrameworkSettings.IsEditor then
		self:clearBattleAssetCache()
	end

	if not self.cacheBattleAssets then
		return
	end

	for _, config in ipairs(self._abilityConfig.configList) do
		local abilityDefine = self:getAbilityDefine(config.id)

		if abilityDefine then
			if abilityDefine.timeline then
				self:getTimelineAsset(config.id, abilityDefine.timeline)
			end

			if abilityDefine.blueprint then
				self:getAbilityBlueprint(config.id, abilityDefine)
			end
		end
	end

	for _, config in ipairs(self._effectConfig.configList) do
		if getModulePath("TacEffect_" .. config.id) then
			self:getEffectAsset(config.id)
		end
	end
end

function TacBattleConfig:getAbilityDefine(abilityId)
	return self:_getBattleAsset(self._abilityDefines, abilityId, self._createAbilityDefine)
end

function TacBattleConfig:getAbilityBlueprint(abilityId, abilityDefine)
	return self:_getBattleAsset(self._abilityBlueprints, abilityId, self._createAbilityBlueprint, abilityDefine)
end

function TacBattleConfig:getEffectAsset(effectId)
	return self:_getBattleAsset(self._effectAssets, effectId, self._createEffectAsset)
end

function TacBattleConfig:getTimelineAsset(abilityId, timelineClass)
	local actionTimings = TacAbilityActionTimings[abilityId]
	local cacheKey = actionTimings and abilityId or timelineClass

	return self:_getBattleAsset(self._timelineAssets, cacheKey, self._createTimelineAsset, timelineClass, actionTimings)
end

function TacBattleConfig:getBehaviorTree(behaviorTreeName)
	return self:_getBattleAsset(self._behaviorTrees, behaviorTreeName, self._createBehaviorTree)
end

function TacBattleConfig:_getBattleAsset(cache, id, createAsset, ...)
	if not self.cacheBattleAssets then
		return createAsset(self, id, ...)
	end

	local asset = cache[id]

	if not asset then
		asset = createAsset(self, id, ...)
		cache[id] = asset
	end

	return asset
end

function TacBattleConfig:_createAbilityDefine(abilityId)
	local abilityClass = _G["TacAbility_" .. tostring(abilityId)]

	if abilityClass then
		return abilityClass.New()
	end
end

function TacBattleConfig:_createAbilityBlueprint(abilityId, abilityDefine)
	local graph = abilityDefine.blueprint.New(abilityDefine)

	graph:build(abilityId)

	return graph
end

function TacBattleConfig:_createEffectAsset(effectId)
	local effectClass = assert(_G["TacEffect_" .. tostring(effectId)], "未实现效果 effectId=" .. tostring(effectId))
	local effectAsset = effectClass.New()

	effectAsset.effectId = effectId

	return effectAsset
end

function TacBattleConfig:_createTimelineAsset(_, timelineClass, actionTimings)
	return timelineClass.New(actionTimings)
end

function TacBattleConfig:_createBehaviorTree(behaviorTreeName)
	local behaviorTreeClass = assert(_G[behaviorTreeName], "[TacBattleConfig] 找不到行为树: " .. tostring(behaviorTreeName))
	local treeAsset = behaviorTreeClass.New()

	return QBTTree.New(treeAsset:createBehaviorTree())
end

TacBattleConfig.instance = TacBattleConfig.New()

return TacBattleConfig
