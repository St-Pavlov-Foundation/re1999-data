-- chunkname: @modules/logic/tac/pve/system/tech/TacPveTechMgr.lua

module("modules.logic.tac.pve.system.tech.TacPveTechMgr", package.seeall)

local TacPveTechMgr = class("TacPveTechMgr", QComponent)

function TacPveTechMgr:onInitData(tech)
	self.level = tech and tech.techLevel or 1
	self.exp = tech and tech.techExp or 0
	self.refreshCount = tech and tech.techRefreshCount or 0
	self.maxRefreshCount = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PveTechnologyRefreshCount, true)
	self._extraRefreshCounts = {}
	self._drawCount = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PveTechnologyDrawCount, true)
	self.pendingTechFreeDraw = tech and tech.pendingTechFreeDraw or false
	self.choices = {}
	self.techDataList = {}
	self.drawnTechIds = {}

	if tech then
		for _, techId in ipairs(tech.pendingTechIds) do
			table.insert(self.choices, TacOuterConfig.instance:getTechConfig(techId))

			self.drawnTechIds[techId] = true
		end

		for _, techId in ipairs(tech.techIds) do
			self:_createTechData(techId)
		end

		for _, techId in ipairs(tech.drawnTechIds) do
			self.drawnTechIds[techId] = true
		end
	end

	self.freeTraining = self:addComponentByObject(TacPveFreeTrainingMgr.New())
end

function TacPveTechMgr:onInitialize()
	for _, techData in ipairs(self.techDataList) do
		self:_applyTechnology(techData, true)
	end
end

function TacPveTechMgr:onRelease()
	self.choices = nil
	self.techDataList = nil
	self.drawnTechIds = nil
	self._extraRefreshCounts = nil
	self.freeTraining = nil
end

function TacPveTechMgr:startFreeTraining(config, quality)
	return self:_startDraw(true, 0, config.canRefresh, config.useQualityPool, quality)
end

function TacPveTechMgr:canGenerateChoices(isFree)
	local pools, count = self:_buildPools({})

	if count >= (isFree and 1 or self._drawCount) then
		return pools
	end
end

function TacPveTechMgr:getTrainingCost()
	if self.pendingTechFreeDraw and #self.choices > 0 then
		return 0
	end

	return TacPveConfig.instance:getTechnologyConfig(self.level).cost
end

function TacPveTechMgr:getMaxRefreshCount()
	return self.maxRefreshCount + self:getExtraRefreshCount()
end

function TacPveTechMgr:isRefreshEnabled()
	local config = self.freeTraining:getActiveConfig()

	return not config or config.canRefresh
end

function TacPveTechMgr:getRemainingFreeTrainingHintCount()
	return self.freeTraining:getRemainingHintCount()
end

function TacPveTechMgr:tryStartTraining()
	local cost = self:getTrainingCost()

	if cost > 0 and not self.world.currency:hasEnoughGold(cost) then
		return false
	end

	self.world.extInfo:clearActiveFreeTraining()

	return self:_startDraw(false, cost, true, false, nil)
end

function TacPveTechMgr:_startDraw(isFree, cost, canRefresh, useQualityPool, quality)
	if #self.choices > 0 then
		return false
	end

	local candidates, pools

	if useQualityPool then
		candidates = self:_buildQualityCandidates(quality)

		if #candidates == 0 then
			return false
		end
	else
		pools = self:canGenerateChoices(isFree)

		if not pools then
			return false
		end
	end

	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.DrawTech)

	self.choices = {}
	self.drawnTechIds = {}
	self.pendingTechFreeDraw = isFree

	if useQualityPool then
		for _ = 1, math.min(self._drawCount, #candidates) do
			local config = table.remove(candidates, math.random(#candidates))

			table.insert(self.choices, config)

			self.drawnTechIds[config.id] = true
		end
	else
		for _ = 1, self._drawCount do
			local config = self:_drawTechnology(pools)

			if not config then
				break
			end

			table.insert(self.choices, config)
		end
	end

	self.refreshCount = canRefresh and self:getMaxRefreshCount() or 0

	if cost > 0 then
		self.world.currency:changeGold(-cost)
	end

	self.world.rpc:endOperation()
	self.world:dispatchEvent(TacPveEvent.OnTechChoicesGenerated_TacPve)

	return true
end

function TacPveTechMgr:setExtraRefreshCount(sourceId, count)
	self._extraRefreshCounts[sourceId] = count
end

function TacPveTechMgr:removeExtraRefreshCount(sourceId)
	self._extraRefreshCounts[sourceId] = nil
end

function TacPveTechMgr:getExtraRefreshCount()
	local extra = 0

	for _, count in pairs(self._extraRefreshCounts) do
		extra = extra + count
	end

	return extra
end

function TacPveTechMgr:_isActiveQualityPool()
	local config = self.freeTraining:getActiveConfig()

	return config and config.useQualityPool
end

function TacPveTechMgr:canRefreshChoice(index)
	if not self:isRefreshEnabled() or index < 1 or index > #self.choices or self.refreshCount <= 0 then
		return
	end

	if self:_isActiveQualityPool() then
		local candidates = self:_buildQualityCandidates(self.freeTraining:getActiveQuality(), self.drawnTechIds)

		if #candidates > 0 then
			return candidates
		end

		return
	end

	local pools, count = self:_buildPools(self.drawnTechIds)

	if count > 0 then
		return pools
	end
end

function TacPveTechMgr:refreshChoice(index, poolData)
	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.DrawTech)

	if self:_isActiveQualityPool() then
		local config = table.remove(poolData, math.random(#poolData))

		self.drawnTechIds[config.id] = true
		self.choices[index] = config
	else
		self.choices[index] = self:_drawTechnology(poolData)
	end

	self.refreshCount = self.refreshCount - 1

	self.world.rpc:endOperation()
end

function TacPveTechMgr:selectTechnology(index)
	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.SelectTech)

	local techConfig = self.choices[index]
	local wasFreeDraw = self.pendingTechFreeDraw

	self.choices = {}
	self.drawnTechIds = {}
	self.pendingTechFreeDraw = false
	self.refreshCount = 0

	self.world.extInfo:clearActiveFreeTraining()

	if not wasFreeDraw then
		self:addExp(TacPveConfig.instance:getTechnologyConfig(self.level).singleExp)
	end

	local techData = self:_createTechData(techConfig.id)

	self:_applyTechnology(techData, false)
	self:_notifyTechSelect(techData.config)
	self.world.rpc:endOperation()
end

function TacPveTechMgr:grantTechnologyForGM(config)
	return self:grantTechnology(config, true)
end

function TacPveTechMgr:grantTechnology(config, onlyNew)
	if config and self:canAcquireTechnology(config, onlyNew) then
		local techData = self:_createTechData(config.id)

		self:_applyTechnology(techData, false)
		self:_notifyTechSelect(techData.config)

		return true
	end
end

function TacPveTechMgr:_notifyTechSelect(config)
	local armType = tonumber(config.armType) or 0

	self.world:dispatchEvent(TacPveEvent.OnTechSelect_TacPve, config, armType)
	self.world.behaviorMgr:dispatchEvent(TacPveTriggerEnum.Event.OnTechSelect)
end

function TacPveTechMgr:grantAllTechnologiesForGM()
	local count = 0

	for _, config in ipairs(TacOuterConfig.instance:getTechCoList()) do
		if self:grantTechnologyForGM(config) then
			count = count + 1
		end
	end

	return count
end

function TacPveTechMgr:_applyTechnology(techData, isRestore)
	local asset = TacPveConfig.instance:getTechBehaviorAsset(techData.config.id)

	if asset then
		self.world.behaviorMgr:addSource(techData, asset, isRestore)
	end
end

function TacPveTechMgr:_createTechData(techId)
	local techData = TacPveTechData.New()

	techData:init(TacOuterConfig.instance:getTechConfig(techId))
	table.insert(self.techDataList, techData)

	return techData
end

function TacPveTechMgr:removeTechnology(techId)
	for index, techData in ipairs(self.techDataList) do
		if techData.config.id == techId then
			table.remove(self.techDataList, index)
			self.world.behaviorMgr:removeSource(techData)

			return
		end
	end
end

function TacPveTechMgr:canAcquireTechnology(techConfig, onlyNew)
	if not TacPveConfig.instance:isTechnologyAvailableForLineup(techConfig, self.world.playerMgr.leaderId, self.world.formation.chessIds) then
		return false
	end

	if not onlyNew and techConfig.isStack == 1 then
		return true
	end

	for _, techData in ipairs(self.techDataList) do
		if techData.config.id == techConfig.id then
			return false
		end
	end

	return true
end

function TacPveTechMgr:addExp(exp)
	self.exp = self.exp + exp

	if self._applyingExperience then
		return
	end

	self._applyingExperience = true

	local config = TacPveConfig.instance:getTechnologyConfig(self.level)
	local nextConfig = TacPveConfig.instance:getTechnologyConfig(self.level + 1)

	while nextConfig and self.exp >= config.totalExp do
		self.exp = self.exp - config.totalExp
		self.level = self.level + 1
		config = nextConfig
		nextConfig = TacPveConfig.instance:getTechnologyConfig(self.level + 1)

		self.world:dispatchEvent(TacPveEvent.OnTechLevelChange_TacPve, self.level)
		self.world.behaviorMgr:dispatchEvent(TacPveTriggerEnum.Event.OnTechLevelUp, self.level)
	end

	self._applyingExperience = false

	self.world:dispatchEvent(TacPveEvent.OnTechExpChange_TacPve)
end

function TacPveTechMgr:_buildQualityCandidates(quality, excludedIds)
	local candidates = {}

	for _, config in ipairs(TacOuterConfig.instance.technologyEffectConfig.configList) do
		if tonumber(config.type) == TacEnum.TechnologyType.Attribute and tonumber(config.quality) == quality and (not excludedIds or not excludedIds[config.id]) and self:canAcquireTechnology(config) then
			table.insert(candidates, config)
		end
	end

	return candidates
end

function TacPveTechMgr:_buildPools(excludedIds)
	local config = TacPveConfig.instance:getTechnologyConfig(self.level)
	local weights = {
		config.copperWeight,
		config.sliverWeight,
		config.goldWeight,
		config.colorWeight
	}
	local pools = {}

	for quality, weight in ipairs(weights) do
		pools[quality] = {
			weight = weight,
			configs = {}
		}
	end

	local count = 0

	for _, effectConfig in ipairs(TacOuterConfig.instance.technologyEffectConfig.configList) do
		local pool = pools[tonumber(effectConfig.quality)]

		if pool.weight > 0 and not excludedIds[effectConfig.id] and self:canAcquireTechnology(effectConfig) then
			table.insert(pool.configs, effectConfig)

			count = count + 1
		end
	end

	return pools, count
end

function TacPveTechMgr:_drawTechnology(pools)
	local totalWeight = 0

	for _, pool in ipairs(pools) do
		if #pool.configs > 0 then
			totalWeight = totalWeight + pool.weight
		end
	end

	local weight = math.random() * totalWeight

	for _, pool in ipairs(pools) do
		if #pool.configs > 0 then
			if weight < pool.weight then
				local config = table.remove(pool.configs, math.random(#pool.configs))

				self.drawnTechIds[config.id] = true

				return config
			end

			weight = weight - pool.weight
		end
	end
end

return TacPveTechMgr
