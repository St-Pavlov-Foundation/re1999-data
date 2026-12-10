-- chunkname: @modules/logic/tac/tac/config/TacOuterConfig.lua

module("modules.logic.tac.tac.config.TacOuterConfig", package.seeall)

local TacOuterConfig = class("TacOuterConfig", BaseConfig)

function TacOuterConfig:ctor()
	self.attributeIcon = {
		[TacGasAssetEnum.Attribute.Hp] = "tac_talent_icon_1",
		[TacGasAssetEnum.Attribute.MaxHp] = "tac_talent_icon_1",
		[TacGasAssetEnum.Attribute.Attack] = "tac_talent_icon_2",
		[TacGasAssetEnum.Attribute.Defense] = "tac_talent_icon_3",
		[TacGasAssetEnum.Attribute.MoveSpeed] = "tac_talent_icon_4",
		[TacGasAssetEnum.Attribute.AttackSpeed] = "tac_talent_icon_5"
	}
end

function TacOuterConfig:reqConfigNames()
	return {
		"tac_actor_offset",
		"tac_leader",
		"tac_difficulty",
		"tac_constant",
		"tac_unlock",
		"tac_play_level",
		"tac_technology_effect",
		"tac_event_effect",
		"tac_task",
		"tac_talent_attr",
		"tac_talent_tree",
		"tac_pvp_rule"
	}
end

function TacOuterConfig:onConfigLoaded(configName, configTable)
	if configName == "tac_actor_offset" then
		self.actorOffsetConfig = configTable
		self._actorMaxLevels = {}

		for _, config in ipairs(configTable.configList) do
			self._actorMaxLevels[config.id] = math.max(self._actorMaxLevels[config.id] or 0, config.level)
		end
	elseif configName == "tac_leader" then
		self.leaderConfig = configTable
	elseif configName == "tac_difficulty" then
		self.difficultyConfig = configTable
	elseif configName == "tac_constant" then
		self._constConfig = configTable

		local checkAttrIds = string.splitToNumber(self:getConstValue(TacEnum.ConstId.BoardUnitCheckAttrIds), "|")

		self.boardUnitCheckAttrMap = GameUtil.listToDict(checkAttrIds)
	elseif configName == "tac_unlock" then
		self.unlockConfig = configTable

		self:buildUnlockCoData()
	elseif configName == "tac_play_level" then
		self.playLevelConfig = configTable
	elseif configName == "tac_technology_effect" then
		self.technologyEffectConfig = configTable
	elseif configName == "tac_event_effect" then
		self.encounterEffectConfig = configTable
	elseif configName == "tac_task" then
		self.taskConfig = configTable
	elseif configName == "tac_talent_attr" then
		self.talentAttrConfig = configTable

		self:buildTalentAttrMap()
	elseif configName == "tac_talent_tree" then
		self.talentTreeConfig = configTable

		self:buildTalentRecommendAttr()
	elseif configName == "tac_pvp_rule" then
		self.pvpRuleConfig = configTable

		self:buildPvpRuleList()
	end
end

function TacOuterConfig:getConstValue(constId, isNumber)
	local constCo = self._constConfig.configDict[constId]
	local value = constCo and constCo.value

	if isNumber then
		value = tonumber(value)
	end

	return value
end

function TacOuterConfig:getActorOffsetConfig(actorId, level)
	return self.actorOffsetConfig.configDict[actorId] and self.actorOffsetConfig.configDict[actorId][level]
end

function TacOuterConfig:getActorMaxLevel(actorId)
	return self._actorMaxLevels[actorId]
end

function TacOuterConfig:getLeaderConfig(leaderId)
	return self.leaderConfig.configDict[leaderId]
end

function TacOuterConfig:getLeaderCoList()
	return self.leaderConfig.configList
end

function TacOuterConfig:getDifficultyConfig(difficulty)
	return self.difficultyConfig.configDict[difficulty]
end

function TacOuterConfig:getDifficultyCoList()
	return self.difficultyConfig.configList
end

function TacOuterConfig:buildUnlockCoData()
	self.targetUnlockCoMap = {}

	for _, unlockCo in ipairs(self.unlockConfig.configList) do
		self.targetUnlockCoMap[unlockCo.targetId] = unlockCo
	end
end

function TacOuterConfig:getUnlockCo(targetId)
	return self.targetUnlockCoMap[targetId]
end

function TacOuterConfig:getPlayLevelConfig(level)
	return self.playLevelConfig.configDict[level]
end

function TacOuterConfig:getPlayLevelCoList()
	return self.playLevelConfig.configList
end

function TacOuterConfig:getTaskConfig(taskId)
	return self.taskConfig.configDict[taskId]
end

function TacOuterConfig:getTaskCoList(activityId, taskType)
	if not activityId and not taskType then
		return self.taskConfig.configList
	end

	local configList = {}

	for _, config in ipairs(self.taskConfig.configList) do
		if (not activityId or config.activityId == activityId) and (not taskType or config.type == taskType) then
			table.insert(configList, config)
		end
	end

	return configList
end

function TacOuterConfig:getTechConfig(techId)
	return self.technologyEffectConfig.configDict[techId]
end

function TacOuterConfig:getTechCoList()
	return self.technologyEffectConfig.configList
end

function TacOuterConfig:getUrlCo(urlId)
	local urlConfig = lua_tac_url

	if not urlConfig then
		return nil
	end

	return urlConfig.configDict[urlId]
end

function TacOuterConfig.formatUrlTitleKey(title)
	local key = string.gsub(title, "【", "")

	key = string.gsub(key, "】", "")
	key = string.gsub(key, "%[", "")
	key = string.gsub(key, "%]", "")
	key = string.gsub(key, "^%s*(.-)%s*$", "%1")

	return key
end

function TacOuterConfig:getUrlCoByTitle(title)
	local urlConfig = lua_tac_url

	if not urlConfig or string.nilorempty(title) then
		return nil
	end

	if not self._urlCoTitleMap then
		self._urlCoTitleMap = {}

		for _, co in ipairs(urlConfig.configList) do
			self._urlCoTitleMap[co.urlTitle] = co
			self._urlCoTitleMap[TacOuterConfig.formatUrlTitleKey(co.urlTitle)] = co
		end
	end

	return self._urlCoTitleMap[title] or self._urlCoTitleMap[TacOuterConfig.formatUrlTitleKey(title)]
end

function TacOuterConfig:formatUrlDesc(desc)
	if string.nilorempty(desc) or not string.find(desc, "<u>", 1, true) then
		return desc, false
	end

	local hasLink = false
	local result = string.gsub(desc, "<u>(.-)</u>", function(text)
		local urlCo = self:getUrlCoByTitle(text) or self:getUrlCo(tonumber(text))

		if not urlCo then
			return string.format("<u>%s</u>", text)
		end

		hasLink = true

		return string.format("<u><link=%s>%s</link></u>", urlCo.id, text)
	end)

	return result, hasLink
end

function TacOuterConfig:getEventEffectConfig(eventEffectId)
	return self.encounterEffectConfig.configDict[eventEffectId]
end

function TacOuterConfig:getEventEffectCoList()
	return self.encounterEffectConfig.configList
end

function TacOuterConfig:getLevelTaskCoByLevel(level)
	for _, config in ipairs(self.taskConfig.configList) do
		if config.type == TaskEnum.TaskType.TacLevel then
			local listenerParamData = string.splitToNumber(config.listenerParam, "#")

			if listenerParamData[2] == level then
				return config
			end
		end
	end
end

function TacOuterConfig:getTalentAttrConfig(attrId, level)
	for _, config in ipairs(self.talentAttrConfig.configList) do
		if config.attrIndex == attrId and config.level == level then
			return config
		end
	end
end

function TacOuterConfig:buildTalentRecommendAttr()
	self.talentRecommendAttrMap = {}

	for _, config in ipairs(self.talentTreeConfig.configList) do
		self.talentRecommendAttrMap[config.armsType] = self.talentRecommendAttrMap[config.armsType] or {}

		local recommendAttrList = string.splitToNumber(config.attrRecommend, "#")

		self.talentRecommendAttrMap[config.armsType][config.slotId] = recommendAttrList
	end
end

function TacOuterConfig:getTalentRecommendAttrList(actorId, slotId)
	return self.talentRecommendAttrMap[actorId] and self.talentRecommendAttrMap[actorId][slotId] or {}
end

function TacOuterConfig:buildTalentAttrMap()
	self.talentAttrMap = {}

	for _, config in ipairs(self.talentAttrConfig.configList) do
		if not self.talentAttrMap[config.attrIndex] then
			self.talentAttrMap[config.attrIndex] = {}
		end

		table.insert(self.talentAttrMap[config.attrIndex], config)
	end

	for _, configList in ipairs(self.talentAttrMap) do
		table.sort(configList, function(a, b)
			return a.level < b.level
		end)
	end
end

function TacOuterConfig:getTalentAttrList(attrId)
	return self.talentAttrMap[attrId] or {}
end

function TacOuterConfig:getMaxTalentAttrValue(attrId)
	local attrList = self:getTalentAttrList(attrId)

	if #attrList == 0 then
		return 0
	end

	local talentAttrConfig = attrList[#attrList]
	local attrRangeList = string.splitToNumber(talentAttrConfig.attrRange, "#")

	return attrRangeList[#attrRangeList]
end

function TacOuterConfig._sortWinRule(a, b)
	return a.winNum < b.winNum
end

function TacOuterConfig._sortWinStreakRule(a, b)
	return a.winstreakNum < b.winstreakNum
end

function TacOuterConfig:buildPvpRuleList()
	self._pvpWinRuleList = {}
	self._pvpWinStreakRuleList = {}

	for _, config in ipairs(self.pvpRuleConfig.configList) do
		if config.type == 1 then
			table.insert(self._pvpWinRuleList, config)
		elseif config.type == 2 then
			table.insert(self._pvpWinStreakRuleList, config)
		end
	end

	table.sort(self._pvpWinRuleList, TacOuterConfig._sortWinRule)
	table.sort(self._pvpWinStreakRuleList, TacOuterConfig._sortWinStreakRule)
end

function TacOuterConfig:getPvpRulePower(winNum, winStreak)
	local attackPower = 0
	local defensePower = 0
	local winConfig, streakConfig

	if self._pvpWinRuleList then
		for i = #self._pvpWinRuleList, 1, -1 do
			local config = self._pvpWinRuleList[i]

			if winNum >= config.winNum then
				winConfig = config
				attackPower = attackPower + (config.attackPower or 0)
				defensePower = defensePower + (config.defensePower or 0)

				break
			end
		end
	end

	if self._pvpWinStreakRuleList then
		for i = #self._pvpWinStreakRuleList, 1, -1 do
			local config = self._pvpWinStreakRuleList[i]

			if winStreak >= config.winstreakNum then
				streakConfig = config
				attackPower = attackPower + (config.attackPower or 0)
				defensePower = defensePower + (config.defensePower or 0)

				break
			end
		end
	end

	return attackPower / 1000, defensePower / 1000, winConfig, streakConfig
end

TacOuterConfig.instance = TacOuterConfig.New()

return TacOuterConfig
