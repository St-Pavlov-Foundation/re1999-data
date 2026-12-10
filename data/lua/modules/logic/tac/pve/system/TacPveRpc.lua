-- chunkname: @modules/logic/tac/pve/system/TacPveRpc.lua

module("modules.logic.tac.pve.system.TacPveRpc", package.seeall)

local TacPveRpc = class("TacPveRpc", QComponent)

function TacPveRpc:onInitData()
	self._operationType = nil
	self._operationDepth = 0
	self._lastPrepareSnapshot = {}
end

function TacPveRpc:onInitialize()
	self:addEventCb(TacController.instance, TacOuterEvent.OnPvePrepareReply, self._onPrepareReply, self)
end

function TacPveRpc:onRelease()
	if self._finishBattleCallbackId then
		TeamAutoChessRpc.instance:removeCallbackById(self._finishBattleCallbackId)

		self._finishBattleCallbackId = nil
	end

	self._lastPrepareSnapshot = nil
end

function TacPveRpc:beginOperation(operationType)
	if self._operationDepth == 0 then
		self._operationType = operationType
	end

	self._operationDepth = self._operationDepth + 1
end

function TacPveRpc:isInOperation()
	return self._operationDepth > 0
end

function TacPveRpc:endOperation()
	self._operationDepth = self._operationDepth - 1

	if self._operationDepth > 0 then
		return
	end

	local operationType = self._operationType

	self._operationType = nil

	self:savePrepare(operationType, true)
	self.world:dispatchEvent(TacPveEvent.OnPrepareOperationEnd_TacPve)
end

function TacPveRpc:saveEnemyLineup(levelId)
	if self.world.pveHandler.isGM then
		return
	end

	TeamAutoChessRpc.instance:sendTeamAutoChessSaveEnemyLineupRequest(levelId)
end

function TacPveRpc:saveEventChoices(choiceIds)
	if self.world.pveHandler.isGM then
		return
	end

	TeamAutoChessRpc.instance:sendTeamAutoChessSaveEventChoicesRequest(choiceIds)
end

function TacPveRpc:beginBattle(callback, callbackObj)
	if self.world.pveHandler.isGM then
		callback(callbackObj, nil, 0)

		return
	end

	local req = TeamAutoChessModule_pb.TeamAutoChessBeginBattleRequest()
	local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(self.world.pveHandler.difficultyId, self.world.pveProcess.currentRound)

	if nodeConfig.levelType == TacEnum.LevelType.AsyncPvp then
		self:_fillBoardUnitAttrs(req.attrs)
	end

	return self:_sendPrepareRequest(req, false, callback, callbackObj)
end

function TacPveRpc:finishBattle(result)
	if self.world.pveHandler.isGM then
		TacController.instance:dispatchEvent(TacOuterEvent.OnPveFinishBattleReply)

		return
	end

	local req = TeamAutoChessModule_pb.TeamAutoChessFinishBattleRequest()

	req.result = result

	if self:_isLastBattleRound() then
		self:_fillBoardUnitAttrs(req.attrs)
	end

	local defeatReward = result == TacEnum.FightResult.Lose and self.world.encounter:hasEventEffect(60131)

	if defeatReward then
		self._finishBattleCallbackId = self:_sendPrepareRequest(req, false, self._onFinishBattleReply, self)
	else
		self:_sendPrepareRequest(req, false)
	end
end

function TacPveRpc:isSavingBattleEventReward()
	return self._finishBattleCallbackId ~= nil
end

function TacPveRpc:_onFinishBattleReply(cmd, resultCode)
	self._finishBattleCallbackId = nil

	if resultCode ~= 0 then
		TacController.instance:exitGame()
	end
end

function TacPveRpc:_isLastBattleRound()
	local process = self.world.pveProcess

	for round = process.currentRound + 1, process.totalRound do
		local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(self.world.pveHandler.difficultyId, round)

		if nodeConfig.levelType ~= TacEnum.LevelType.Encounter then
			return false
		end
	end

	return true
end

function TacPveRpc:hasPendingEventChoice()
	if self.world.pveHandler.isGM then
		return false
	end

	for _, entry in ipairs(ConnectAliveMgr.instance:getUnresponsiveMsgList()) do
		if entry.msg and entry.msg.__cname == "TeamAutoChessCompleteEventRequest" then
			return true
		end
	end

	return false
end

function TacPveRpc:completeEvent(selectedEffectId, callback, callbackObj)
	if self.world.pveHandler.isGM then
		callback(callbackObj, nil, 0)

		return
	end

	local req = TeamAutoChessModule_pb.TeamAutoChessCompleteEventRequest()

	req.selectedEffectId = selectedEffectId

	return self:_sendPrepareRequest(req, false, callback, callbackObj)
end

function TacPveRpc:abandonPve()
	if self.world.pveHandler.isGM then
		TacController.instance:dispatchEvent(TacOuterEvent.OnPveAbandonReply)

		return
	end

	TeamAutoChessRpc.instance:sendTeamAutoChessAbandonPveRequest()
end

function TacPveRpc:savePrepare(operationType, onlyChanges)
	if self.world.pveHandler.isGM then
		return
	end

	local req = TeamAutoChessModule_pb.TeamAutoChessSavePrepareRequest()

	req.operationType = operationType

	self:_sendPrepareRequest(req, onlyChanges)
end

function TacPveRpc:_sendPrepareRequest(req, onlyChanges, callback, callbackObj)
	req.activityId = TacOuterModel.instance:getActivityId()

	local prepareData = req.prepareData

	self:_fillPrepareData(prepareData)

	local snapshot = {}

	for field, value in prepareData:ListFields() do
		local fieldValue = field.message_type and value:SerializeToString() or value

		snapshot[field.name] = fieldValue

		if onlyChanges and fieldValue == self._lastPrepareSnapshot[field.name] then
			prepareData:ClearField(field.name)
		end
	end

	self._lastPrepareSnapshot = snapshot

	return TeamAutoChessRpc.instance:sendMsg(req, callback, callbackObj)
end

function TacPveRpc:_onPrepareReply(resultCode)
	if resultCode ~= 0 then
		tabletool.clear(self._lastPrepareSnapshot)
	end
end

function TacPveRpc:_fillPrepareData(prepareData)
	local world = self.world

	prepareData.innerToken = world.currency.gold
	prepareData.currentHp = world.playerMgr.hp
	prepareData.freeRecruitCharges = world.formation.freeRecruitCount
	prepareData.battlefieldLevel = world.chessCapacity.level
	prepareData.specialtyTroopId = world.leaderSkill20005.chessId

	self:_fillUnits(prepareData.units)
	self:_fillTech(prepareData.tech)
	self:_fillEffects(prepareData.effects)

	prepareData.extInfo = world.extInfo:encode()
end

function TacPveRpc:_fillUnits(units)
	units:SetInParent()

	for _, chess in ipairs(self.world.formation.deployedChess) do
		table.insert(units.boardUnits, self:_createUnit(chess))
	end

	for _, slot in ipairs(self.world.formation.slots) do
		if slot.chess then
			table.insert(units.inventoryUnits, self:_createUnit(slot.chess))
		end
	end
end

function TacPveRpc:_fillBoardUnitAttrs(attrs)
	local formation = self.world.formation

	for _, chess in ipairs(formation.deployedChess) do
		local actor = self.world.actorSystem:getChessActors(chess)[1]

		table.insert(attrs, formation:makeBoardUnitAttr(chess.gridIds[1], actor))
	end
end

function TacPveRpc:_createUnit(chess)
	local config = TacBattleConfig.instance:getUnitConfig(chess.chessId)
	local unit = TeamAutoChessModule_pb.TeamAutoChessUnitNO()

	unit.troopId = chess.chessId
	unit.star = chess.level
	unit.width = config.gridX
	unit.height = config.gridY

	if #chess.gridIds > 0 then
		local gridIndex = chess.gridIds[1] - 1
		local columns = TacBattleConfig.instance.formationBoard.columnCount

		unit.posXIndex = gridIndex % columns + 1
		unit.posYIndex = math.floor(gridIndex / columns) + 1
	else
		unit.posXIndex = 0
		unit.posYIndex = 0
	end

	return unit
end

function TacPveRpc:_fillTech(tech)
	local techMgr = self.world.techMgr

	tech.techLevel = techMgr.level
	tech.techExp = techMgr.exp
	tech.techRefreshCount = techMgr.refreshCount

	for _, techData in ipairs(techMgr.techDataList) do
		table.insert(tech.techIds, techData.config.id)
	end

	tech.pendingTechFreeDraw = techMgr.pendingTechFreeDraw

	for _, config in ipairs(techMgr.choices) do
		table.insert(tech.pendingTechIds, config.id)
	end

	for techId in pairs(techMgr.drawnTechIds) do
		table.insert(tech.drawnTechIds, techId)
	end

	table.sort(tech.drawnTechIds)
end

function TacPveRpc:_fillEffects(effects)
	effects:SetInParent()

	effects.eventToken = self.world.currency.eventToken

	local encounter = self.world.encounter

	if encounter.eventRandomTroopId then
		effects.eventRandomTroopId = encounter.eventRandomTroopId
	end

	for _, effectId in ipairs(encounter.choiceIds) do
		table.insert(effects.pendingEventEffectIds, effectId)
	end

	for _, info in ipairs(encounter.encounterInfos) do
		table.insert(effects.eventEffectIds, info.config.id)
	end
end

return TacPveRpc
