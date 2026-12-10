-- chunkname: @modules/logic/necrologiststory/model/NecrologistV4A2MO.lua

module("modules.logic.necrologiststory.model.NecrologistV4A2MO", package.seeall)

local NecrologistV4A2MO = class("NecrologistV4A2MO", NecrologistStoryGameBaseMO)

function NecrologistV4A2MO:onInit()
	return
end

function NecrologistV4A2MO:isBaseUnlock(baseId)
	local config = NecrologistStoryV4A2Config.instance:getBaseConfig(baseId)

	if not config then
		return true
	end

	local preId = config.preId

	if preId and preId > 0 then
		return self:isBaseFinish(preId)
	end

	return true
end

function NecrologistV4A2MO:isBaseFinish(baseId)
	local config = NecrologistStoryV4A2Config.instance:getBaseConfig(baseId)

	if not config then
		return true
	end

	local avgId = config.avgId

	if avgId and avgId > 0 then
		return self:isStoryFinish(avgId)
	end

	return true
end

function NecrologistV4A2MO:isComplete()
	local baseList = NecrologistStoryV4A2Config.instance:getBaseConfigList()

	for _, baseConfig in ipairs(baseList) do
		if not self:isBaseFinish(baseConfig.id) then
			return false
		end
	end

	return true
end

return NecrologistV4A2MO
