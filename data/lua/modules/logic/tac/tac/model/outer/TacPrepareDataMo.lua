-- chunkname: @modules/logic/tac/tac/model/outer/TacPrepareDataMo.lua

module("modules.logic.tac.tac.model.outer.TacPrepareDataMo", package.seeall)

local TacPrepareDataMo = pureTable("TacPrepareDataMo")

function TacPrepareDataMo:init()
	self.innerToken = 0
	self.currentHp = 0
	self.freeRecruitCharges = 0
	self.battlefieldLevel = 0
	self.specialtyTroopId = 0
	self.inventoryActorList = {}
	self.boardActorList = {}
	self.techData = {
		techRefreshCount = 0,
		techExp = 0,
		techLevel = 0,
		pendingTechIdList = {},
		techIdList = {}
	}
	self.effectData = {
		pendingEventEffectIdList = {},
		eventEffectIdList = {}
	}
end

function TacPrepareDataMo:updateInfo(info)
	self.innerToken = info.innerToken or 0
	self.currentHp = info.currentHp or 0
	self.freeRecruitCharges = info.freeRecruitCharges or 0
	self.battlefieldLevel = info.battlefieldLevel or 0
	self.specialtyTroopId = info.specialtyTroopId or 0

	self:updateUnitsData(info.units)
	self:updateTechData(info.tech)
	self:updateEffectData(info.effects)
end

function TacPrepareDataMo:updateUnitsData(unitsInfo)
	self.inventoryActorList = self:_parseUnitList(unitsInfo.inventoryUnits)
	self.boardActorList = self:_parseUnitList(unitsInfo.boardUnits)
end

function TacPrepareDataMo:_parseUnitList(unitInfoList)
	local actorList = {}

	for _, unitInfo in ipairs(unitInfoList) do
		local actorData = {}

		actorData.id = unitInfo.troopId
		actorData.level = unitInfo.star
		actorData.posXIndex = unitInfo.posXIndex
		actorData.posYIndex = unitInfo.posYIndex
		actorData.width = unitInfo.width
		actorData.height = unitInfo.height

		table.insert(actorList, actorData)
	end

	return actorList
end

function TacPrepareDataMo:updateTechData(techInfo)
	self.techData.pendingTechIdList = {}

	for _, techId in ipairs(techInfo.pendingTechIds) do
		table.insert(self.techData.pendingTechIdList, techId)
	end

	self.techData.techIdList = {}

	for _, techId in ipairs(techInfo.techIds) do
		table.insert(self.techData.techIdList, techId)
	end

	self.techData.techLevel = techInfo.techLevel or 0
	self.techData.techExp = techInfo.techExp or 0
	self.techData.techRefreshCount = techInfo.techRefreshCount or 0
end

function TacPrepareDataMo:updateEffectData(effectsInfo)
	self.effectData.pendingEventEffectIdList = {}

	for _, effectId in ipairs(effectsInfo.pendingEventEffectIds) do
		table.insert(self.effectData.pendingEventEffectIdList, effectId)
	end

	self.effectData.eventEffectIdList = {}

	for _, effectId in ipairs(effectsInfo.eventEffectIds) do
		table.insert(self.effectData.eventEffectIdList, effectId)
	end
end

function TacPrepareDataMo:fillPbData(prepareDataPb)
	prepareDataPb.innerToken = self.innerToken
	prepareDataPb.currentHp = self.currentHp
	prepareDataPb.freeRecruitCharges = self.freeRecruitCharges
	prepareDataPb.battlefieldLevel = self.battlefieldLevel
	prepareDataPb.specialtyTroopId = self.specialtyTroopId

	local unitsPb = prepareDataPb.units

	self:_fillUnitPbList(unitsPb.inventoryUnits, self.inventoryActorList)
	self:_fillUnitPbList(unitsPb.boardUnits, self.boardActorList)

	local techPb = prepareDataPb.tech

	for _, techId in ipairs(self.techData.pendingTechIdList) do
		table.insert(techPb.pendingTechIds, techId)
	end

	for _, techId in ipairs(self.techData.techIdList) do
		table.insert(techPb.techIds, techId)
	end

	techPb.techLevel = self.techData.techLevel
	techPb.techExp = self.techData.techExp
	techPb.techRefreshCount = self.techData.techRefreshCount

	local effectsPb = prepareDataPb.effects

	for _, effectId in ipairs(self.effectData.pendingEventEffectIdList) do
		table.insert(effectsPb.pendingEventEffectIds, effectId)
	end

	for _, effectId in ipairs(self.effectData.eventEffectIdList) do
		table.insert(effectsPb.eventEffectIds, effectId)
	end
end

function TacPrepareDataMo:_fillUnitPbList(unitPbList, actorList)
	for _, actorData in ipairs(actorList) do
		local unitPb = TeamAutoChessModule_pb.TeamAutoChessUnitNO()

		unitPb.troopId = actorData.id
		unitPb.star = actorData.level
		unitPb.posXIndex = actorData.posXIndex
		unitPb.posYIndex = actorData.posYIndex
		unitPb.width = actorData.width
		unitPb.height = actorData.height

		table.insert(unitPbList, unitPb)
	end
end

function TacPrepareDataMo:getInventoryActorList()
	return self.inventoryActorList
end

function TacPrepareDataMo:getBoardActorList()
	return self.boardActorList
end

function TacPrepareDataMo:getTechData()
	return self.techData
end

function TacPrepareDataMo:getEffectData()
	return self.effectData
end

return TacPrepareDataMo
