-- chunkname: @modules/logic/necrologiststory/config/NecrologistStoryV4A2Config.lua

module("modules.logic.necrologiststory.config.NecrologistStoryV4A2Config", package.seeall)

local NecrologistStoryV4A2Config = class("NecrologistStoryV4A2Config", NecrologistStoryVersionConfigBase)

function NecrologistStoryV4A2Config:ctor()
	return
end

function NecrologistStoryV4A2Config:reqConfigNames()
	return {
		"hero_story_mode_v4a2_base",
		"hero_story_mode_v4a2_bonus"
	}
end

function NecrologistStoryV4A2Config:onLoadhero_story_mode_v4a2_base(configTable)
	self._baseConfig = configTable
end

function NecrologistStoryV4A2Config:onLoadhero_story_mode_v4a2_bonus(configTable)
	self._bonusConfig = configTable
end

function NecrologistStoryV4A2Config:getBaseConfigList()
	return self._baseConfig.configList
end

function NecrologistStoryV4A2Config:getBaseConfig(id)
	return self._baseConfig.configDict[id]
end

function NecrologistStoryV4A2Config:getBonusConfig(id)
	return self._bonusConfig.configDict[id]
end

function NecrologistStoryV4A2Config:getBonusListByBaseId(baseId)
	local bonusList = {}

	for _, bonus in pairs(self._bonusConfig.configList) do
		if bonus.baseId == baseId then
			table.insert(bonusList, bonus)
		end
	end

	return bonusList
end

NecrologistStoryV4A2Config.instance = NecrologistStoryV4A2Config.New()

return NecrologistStoryV4A2Config
