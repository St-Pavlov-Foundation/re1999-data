-- chunkname: @modules/logic/tac/tac/model/outer/TacOuterTechModel.lua

module("modules.logic.tac.tac.model.outer.TacOuterTechModel", package.seeall)

local TacOuterTechModel = class("TacOuterTechModel", ListScrollModel)

function TacOuterTechModel:onInit()
	self:reInit()
end

function TacOuterTechModel:reInit()
	self.techPropDataList = {}
	self.tempList = {}
end

function TacOuterTechModel:updateTechPropDataList(techIdList, eventEffectIdList)
	self.techPropDataList = {}
	self.tempList = tabletool.copy(techIdList)

	if #self.tempList > 0 then
		table.sort(self.tempList, function(a, b)
			local configA = TacOuterConfig.instance:getTechConfig(a)
			local configB = TacOuterConfig.instance:getTechConfig(b)

			if configA.quality ~= configB.quality then
				return tonumber(configA.quality) > tonumber(configB.quality)
			end

			return a < b
		end)
	end

	for index, techId in ipairs(self.tempList) do
		local techPropData = {}

		techPropData.type = TacEnum.TechPropShowType.Tech
		techPropData.id = #self.techPropDataList + 1
		techPropData.techId = techId
		techPropData.config = TacOuterConfig.instance:getTechConfig(techId)

		table.insert(self.techPropDataList, techPropData)
	end

	self.tempList = tabletool.copy(eventEffectIdList)

	if #self.tempList > 0 then
		table.sort(self.tempList, function(a, b)
			local configA = TacOuterConfig.instance:getEventEffectConfig(a)
			local configB = TacOuterConfig.instance:getEventEffectConfig(b)

			if configA.quality ~= configB.quality then
				return tonumber(configA.quality) > tonumber(configB.quality)
			end

			return a < b
		end)
	end

	for index, eventEffectId in ipairs(self.tempList) do
		local techPropData = {}

		techPropData.type = TacEnum.TechPropShowType.Encounter
		techPropData.id = #self.techPropDataList + 1
		techPropData.eventEffectId = eventEffectId
		techPropData.config = TacOuterConfig.instance:getEventEffectConfig(eventEffectId)

		table.insert(self.techPropDataList, techPropData)
	end

	self:setList(self.techPropDataList)
end

function TacOuterTechModel:getTechPropDataList()
	return self.techPropDataList
end

TacOuterTechModel.instance = TacOuterTechModel.New()

return TacOuterTechModel
