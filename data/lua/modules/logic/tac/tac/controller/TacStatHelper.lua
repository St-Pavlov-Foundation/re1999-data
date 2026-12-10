-- chunkname: @modules/logic/tac/tac/controller/TacStatHelper.lua

module("modules.logic.tac.tac.controller.TacStatHelper", package.seeall)

local TacStatHelper = class("TacStatHelper")

function TacStatHelper:ctor()
	self.gameStartTime = 0
end

function TacStatHelper:initGameStartTime()
	self.gameStartTime = UnityEngine.Time.realtimeSinceStartup
end

function TacStatHelper:_isGMMode()
	local pveWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	if pveWorld and pveWorld.pveHandler then
		return pveWorld.pveHandler.isGM
	end

	local battleWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacBattle)

	return battleWorld ~= nil and battleWorld.parent == nil
end

function TacStatHelper:sendPveFightFinish(isWin, leaderConfig, fightResultActorData, earnCoin)
	if self:_isGMMode() then
		return
	end

	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local sceneMo = TacOuterModel.instance:getPveSceneMo()
	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)
	local battleActorDataList, battleActorNameList = self:buildBattleActorList(fightResultActorData)
	local actorList, actorNameList = self:_buildPveActorLists(world.formation, sceneMo)
	local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(sceneMo.difficultyId, world.pveProcess.currentRound)
	local pveCount = TacOuterModel.instance:getPveCount()

	StatController.instance:track(StatEnum.EventName.TacDungeonFinish, {
		[StatEnum.EventProperties.TacMatchId] = pveCount,
		[StatEnum.EventProperties.TacPlayLevel] = levelInfo.level,
		[StatEnum.EventProperties.TacRivalId] = 0,
		[StatEnum.EventProperties.TacDifficulty] = sceneMo.difficultyId,
		[StatEnum.EventProperties.TacLeader] = self:buildLeaderObject(leaderConfig, world.playerMgr.hp, world.currency.gold),
		[StatEnum.EventProperties.TacActor] = actorList,
		[StatEnum.EventProperties.TacActorList] = actorNameList,
		[StatEnum.EventProperties.TacTechnologyList] = self:getPveTechIdList(world),
		[StatEnum.EventProperties.TacTechnologyLevel] = world.techMgr.level,
		[StatEnum.EventProperties.TacBattlefieldLevel] = world.chessCapacity.level,
		[StatEnum.EventProperties.TacMode] = "PVE",
		[StatEnum.EventProperties.TacNode] = world.pveProcess.currentRound,
		[StatEnum.EventProperties.TacLevelId] = sceneMo.difficultyId,
		[StatEnum.EventProperties.TacLevelType] = nodeConfig.levelType,
		[StatEnum.EventProperties.TacResult] = isWin and "成功" or "失败",
		[StatEnum.EventProperties.TacBattleActor] = battleActorNameList,
		[StatEnum.EventProperties.TacBattleInformation] = battleActorDataList,
		[StatEnum.EventProperties.TacGainToken] = earnCoin
	})
end

function TacStatHelper:sendPveEncounterFinish(encounterId, gainToken)
	if self:_isGMMode() then
		return
	end

	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local sceneMo = TacOuterModel.instance:getPveSceneMo()
	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)
	local leaderConfig = TacOuterConfig.instance:getLeaderConfig(world.playerMgr.leaderId)
	local actorList, actorNameList = self:_buildPveActorLists(world.formation, sceneMo)
	local nodeConfig = TacPveConfig.instance:getRouteNodeConfig(sceneMo.difficultyId, world.pveProcess.currentRound)
	local pveCount = TacOuterModel.instance:getPveCount()

	StatController.instance:track(StatEnum.EventName.TacDungeonFinish, {
		[StatEnum.EventProperties.TacMatchId] = pveCount,
		[StatEnum.EventProperties.TacPlayLevel] = levelInfo.level,
		[StatEnum.EventProperties.TacDifficulty] = sceneMo.difficultyId,
		[StatEnum.EventProperties.TacLeader] = self:buildLeaderObject(leaderConfig, world.playerMgr.hp, world.currency.gold),
		[StatEnum.EventProperties.TacActor] = actorList,
		[StatEnum.EventProperties.TacActorList] = actorNameList,
		[StatEnum.EventProperties.TacTechnologyList] = self:getPveTechIdList(world),
		[StatEnum.EventProperties.TacTechnologyLevel] = world.techMgr.level,
		[StatEnum.EventProperties.TacBattlefieldLevel] = world.chessCapacity.level,
		[StatEnum.EventProperties.TacMode] = "PVE",
		[StatEnum.EventProperties.TacNode] = world.pveProcess.currentRound,
		[StatEnum.EventProperties.TacLevelId] = sceneMo.difficultyId,
		[StatEnum.EventProperties.TacLevelType] = nodeConfig.levelType,
		[StatEnum.EventProperties.TacGainToken] = gainToken or 0,
		[StatEnum.EventProperties.TacEventId] = encounterId
	})
end

function TacStatHelper:_buildPveActorLists(formation, sceneMo)
	local actorList, actorNameList = {}, {}

	for _, chess in ipairs(formation.deployedChess) do
		self:_appendPveActor(chess, sceneMo, actorList, actorNameList)
	end

	for _, slot in ipairs(formation.slots) do
		if slot.chess then
			self:_appendPveActor(slot.chess, sceneMo, actorList, actorNameList)
		end
	end

	return actorList, actorNameList
end

function TacStatHelper:_appendPveActor(chess, sceneMo, actorList, actorNameList)
	local unitConfig = TacBattleConfig.instance:getUnitConfig(chess.chessId)
	local name = unitConfig[2]
	local talentData = sceneMo:getTalentData(chess.chessId)
	local entry = {}

	JsonUtil.markAsArray(entry)

	if talentData then
		for _, slot in LuaUtil.pairsByKeys(talentData.slotDataMap) do
			local attrConfig = TacBattleConfig.instance:getAttributeConfig(slot.talentType)

			table.insert(entry, string.format("%s+%.1f%%", attrConfig.name, math.floor(slot.value / 100) / 10))
		end
	end

	table.insert(actorList, {
		id = chess.chessId,
		name = name,
		level = self:_getActorTalentLevel(chess.chessId),
		star = chess.level,
		entry = entry
	})
	table.insert(actorNameList, name)
end

function TacStatHelper:_getActorTalentLevel(actorId)
	local sceneMo = TacOuterModel.instance:getPveSceneMo()
	local talentData = sceneMo:getTalentData(actorId)

	if talentData and talentData.level and talentData.level > 0 then
		return talentData.level
	end

	return 1
end

function TacStatHelper:sendPvpFightFinish(isWin, leaderConfig, fightResultActorData, earnCoin)
	if self:_isGMMode() then
		return
	end

	local pvpDuelMo = TacOuterModel.instance:getPvpDuelMo()
	local curLineUpMo = pvpDuelMo:getCurLineUpMo()
	local previewMo = curLineUpMo:getPreviewMo()
	local recordData = previewMo:getRecordData()
	local playerData = pvpDuelMo:getPlayerData()
	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local battleActorDataList, battleActorNameList = self:buildBattleActorList(fightResultActorData)
	local pvpCount = TacOuterModel.instance:getPvpCount()
	local actorList, actorNameList = self:_buildPvpActorLists(curLineUpMo)

	StatController.instance:track(StatEnum.EventName.TacDungeonFinish, {
		[StatEnum.EventProperties.TacMatchId] = pvpCount,
		[StatEnum.EventProperties.TacPlayLevel] = levelInfo.level,
		[StatEnum.EventProperties.TacRivalId] = tonumber(playerData.userId),
		[StatEnum.EventProperties.TacDifficulty] = 0,
		[StatEnum.EventProperties.TacLeader] = self:buildLeaderObject(leaderConfig, pvpDuelMo.hp, 0),
		[StatEnum.EventProperties.TacActor] = actorList,
		[StatEnum.EventProperties.TacActorList] = actorNameList,
		[StatEnum.EventProperties.TacTechnologyList] = self:getPvpTechIdList(curLineUpMo),
		[StatEnum.EventProperties.TacTechnologyLevel] = recordData.techLevel,
		[StatEnum.EventProperties.TacBattlefieldLevel] = recordData.battlefieldLevel,
		[StatEnum.EventProperties.TacMode] = "PVP",
		[StatEnum.EventProperties.TacNode] = 0,
		[StatEnum.EventProperties.TacLevelId] = 0,
		[StatEnum.EventProperties.TacLevelType] = 0,
		[StatEnum.EventProperties.TacResult] = isWin and "成功" or "失败",
		[StatEnum.EventProperties.TacBattleActor] = battleActorNameList,
		[StatEnum.EventProperties.TacBattleInformation] = battleActorDataList,
		[StatEnum.EventProperties.TacGainToken] = earnCoin
	})
end

function TacStatHelper:buildBattleActorList(unitStatisticsList)
	local battleActorDataList = {}
	local battleActorNameList = {}

	if not unitStatisticsList then
		return battleActorDataList, battleActorNameList
	end

	for _, data in ipairs(unitStatisticsList) do
		local actorCo = TacBattleConfig.instance:getUnitConfig(data.chessType)
		local name = actorCo[2]
		local actorData = {
			id = data.chessType,
			name = name,
			star = data.star,
			kills = data.kills,
			harm = data.damage,
			injurt = data.damageTaken,
			treat = data.healing
		}

		table.insert(battleActorDataList, actorData)
		table.insert(battleActorNameList, name)
	end

	return battleActorDataList, battleActorNameList
end

function TacStatHelper:getPvpActorStar(previewMo, actorId)
	local recordActorList = previewMo:getRecordActorList()

	for _, actorData in ipairs(recordActorList) do
		if actorData.id == actorId then
			return actorData.level
		end
	end

	return 1
end

function TacStatHelper:buildLeaderObject(leaderConfig, hp, token)
	local leaderObject = {}

	leaderObject.name = leaderConfig.name
	leaderObject.hp = hp
	leaderObject.token = token

	return leaderObject
end

function TacStatHelper:getPveTechIdList(world)
	local teachIdList = {}
	local techMgr = world.techMgr

	if techMgr and techMgr.techDataList then
		for _, techData in ipairs(techMgr.techDataList) do
			table.insert(teachIdList, techData.config.id)
		end
	end

	local encounter = world.encounter

	if encounter and encounter.encounterInfos then
		for _, info in ipairs(encounter.encounterInfos) do
			table.insert(teachIdList, info.config.id)
		end
	end

	return teachIdList
end

function TacStatHelper:getPvpTechIdList(curLineUpMo)
	local techIdList = {}

	tabletool.addValues(techIdList, curLineUpMo:getTechIdList())
	tabletool.addValues(techIdList, curLineUpMo:getEventEffectIdList())

	return techIdList
end

function TacStatHelper:sendPveSelectTechnology(technologyId, optionalTechIds, costToken)
	if self:_isGMMode() then
		return
	end

	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local sceneMo = TacOuterModel.instance:getPveSceneMo()
	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)
	local actorList, actorNameList = self:_buildPveActorLists(world.formation, sceneMo)
	local pveCount = TacOuterModel.instance:getPveCount()

	StatController.instance:track(StatEnum.EventName.TacSelectTechnology, {
		[StatEnum.EventProperties.TacMatchId] = pveCount,
		[StatEnum.EventProperties.TacPlayLevel] = levelInfo.level,
		[StatEnum.EventProperties.TacDifficulty] = sceneMo.difficultyId,
		[StatEnum.EventProperties.TacLeader] = self:buildLeaderObject(TacOuterConfig.instance:getLeaderConfig(world.playerMgr.leaderId), world.playerMgr.hp, world.currency.gold),
		[StatEnum.EventProperties.TacActor] = actorList,
		[StatEnum.EventProperties.TacActorList] = actorNameList,
		[StatEnum.EventProperties.TacTechnologyList] = self:getPveTechIdList(world),
		[StatEnum.EventProperties.TacTechnologyLevel] = world.techMgr.level,
		[StatEnum.EventProperties.TacBattlefieldLevel] = world.chessCapacity.level,
		[StatEnum.EventProperties.TacNode] = world.pveProcess.currentRound,
		[StatEnum.EventProperties.TacTechnologyId] = technologyId,
		[StatEnum.EventProperties.TacOptionalTechnologyId] = optionalTechIds,
		[StatEnum.EventProperties.TacCostToken] = costToken
	})
end

function TacStatHelper:sendPveBattlefieldUp(costToken)
	if self:_isGMMode() then
		return
	end

	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local sceneMo = TacOuterModel.instance:getPveSceneMo()
	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)
	local actorList, actorNameList = self:_buildPveActorLists(world.formation, sceneMo)
	local pveCount = TacOuterModel.instance:getPveCount()

	StatController.instance:track(StatEnum.EventName.TacBattlefieldUp, {
		[StatEnum.EventProperties.TacMatchId] = pveCount,
		[StatEnum.EventProperties.TacPlayLevel] = levelInfo.level,
		[StatEnum.EventProperties.TacDifficulty] = sceneMo.difficultyId,
		[StatEnum.EventProperties.TacLeader] = self:buildLeaderObject(TacOuterConfig.instance:getLeaderConfig(world.playerMgr.leaderId), world.playerMgr.hp, world.currency.gold),
		[StatEnum.EventProperties.TacActor] = actorList,
		[StatEnum.EventProperties.TacActorList] = actorNameList,
		[StatEnum.EventProperties.TacTechnologyList] = self:getPveTechIdList(world),
		[StatEnum.EventProperties.TacTechnologyLevel] = world.techMgr.level,
		[StatEnum.EventProperties.TacBattlefieldLevel] = world.chessCapacity.level,
		[StatEnum.EventProperties.TacNode] = world.pveProcess.currentRound,
		[StatEnum.EventProperties.TacCostToken] = costToken
	})
end

function TacStatHelper:sendPveRecruit(chess, costToken)
	if self:_isGMMode() then
		return
	end

	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local sceneMo = TacOuterModel.instance:getPveSceneMo()
	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)
	local unitConfig = TacBattleConfig.instance:getUnitConfig(chess.chessId)
	local recruitActor = {
		id = chess.chessId,
		name = unitConfig.name,
		star = chess.level
	}
	local actorList, actorNameList = self:_buildPveActorLists(world.formation, sceneMo)
	local pveCount = TacOuterModel.instance:getPveCount()

	StatController.instance:track(StatEnum.EventName.TacRecruit, {
		[StatEnum.EventProperties.TacMatchId] = pveCount,
		[StatEnum.EventProperties.TacPlayLevel] = levelInfo.level,
		[StatEnum.EventProperties.TacDifficulty] = sceneMo.difficultyId,
		[StatEnum.EventProperties.TacLeader] = self:buildLeaderObject(TacOuterConfig.instance:getLeaderConfig(world.playerMgr.leaderId), world.playerMgr.hp, world.currency.gold),
		[StatEnum.EventProperties.TacActor] = actorList,
		[StatEnum.EventProperties.TacActorList] = actorNameList,
		[StatEnum.EventProperties.TacTechnologyList] = self:getPveTechIdList(world),
		[StatEnum.EventProperties.TacTechnologyLevel] = world.techMgr.level,
		[StatEnum.EventProperties.TacBattlefieldLevel] = world.chessCapacity.level,
		[StatEnum.EventProperties.TacNode] = world.pveProcess.currentRound,
		[StatEnum.EventProperties.TacRecruitActor] = recruitActor,
		[StatEnum.EventProperties.TacCostToken] = costToken
	})
end

function TacStatHelper:sendPveSettlement(result)
	if self:_isGMMode() then
		return
	end

	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local sceneMo = TacOuterModel.instance:getPveSceneMo()
	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	if world and world.isDispose then
		world = nil
	end

	local useTime = self.gameStartTime > 0 and result ~= TacEnum.FightSettleState.Reset and math.floor(UnityEngine.Time.realtimeSinceStartup - self.gameStartTime) or 0
	local leaderObject
	local actorList, actorNameList = {}, {}

	if world then
		leaderObject = self:buildLeaderObject(TacOuterConfig.instance:getLeaderConfig(world.playerMgr.leaderId), world.playerMgr.hp, world.currency.gold)
		actorList, actorNameList = self:_buildPveActorLists(world.formation, sceneMo)
	else
		leaderObject = {}
	end

	local pveCount = TacOuterModel.instance:getPveCount()

	StatController.instance:track(StatEnum.EventName.TacPveSettlement, {
		[StatEnum.EventProperties.TacMatchId] = pveCount,
		[StatEnum.EventProperties.TacPlayLevel] = levelInfo.level,
		[StatEnum.EventProperties.TacDifficulty] = sceneMo and sceneMo.difficultyId or 0,
		[StatEnum.EventProperties.TacLeader] = leaderObject,
		[StatEnum.EventProperties.TacActor] = world and actorList or {},
		[StatEnum.EventProperties.TacActorList] = world and actorNameList or {},
		[StatEnum.EventProperties.TacTechnologyList] = world and self:getPveTechIdList(world) or {},
		[StatEnum.EventProperties.TacTechnologyLevel] = world and world.techMgr.level or 1,
		[StatEnum.EventProperties.TacBattlefieldLevel] = world and world.chessCapacity.level or 1,
		[StatEnum.EventProperties.TacNode] = world and world.pveProcess.currentRound or 1,
		[StatEnum.EventProperties.TacUseTime] = useTime,
		[StatEnum.EventProperties.TacResult] = result
	})
end

function TacStatHelper:sendPvpSettlement(result)
	if self:_isGMMode() then
		return
	end

	local pvpDuelMo = TacOuterModel.instance:getTempPvpDuelMo() or TacOuterModel.instance:getPvpDuelMo() or {}
	local curLineUpMo = pvpDuelMo.curLineUpMo
	local previewMo = curLineUpMo:getPreviewMo()
	local recordData = previewMo:getRecordData()
	local levelInfo = TacOuterModel.instance:getLevelInfo()
	local fightResultParam = TacOuterModel.instance:getFightResultParam()
	local actorList, actorNameList = self:_buildPvpActorLists(curLineUpMo)
	local hp = pvpDuelMo.hp

	if fightResultParam.result == TacEnum.FightResult.Lose then
		hp = pvpDuelMo.hp - TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PvpLoseHp, true)
	end

	local loseHp = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PvpLoseHp, true)
	local loseCount = loseHp > 0 and (TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PvpInitialHp, true) - math.max(0, hp)) / loseHp or 0
	local round = (fightResultParam.wins or 0) + loseCount
	local useTime = self.gameStartTime > 0 and result ~= TacEnum.FightSettleState.Reset and math.floor(UnityEngine.Time.realtimeSinceStartup - self.gameStartTime) or 0

	StatController.instance:track(StatEnum.EventName.TacPvpSettlement, {
		[StatEnum.EventProperties.TacMatchId] = TacOuterModel.instance:getPvpCount(),
		[StatEnum.EventProperties.TacPlayLevel] = levelInfo.level,
		[StatEnum.EventProperties.TacLeader] = self:buildLeaderObject(TacOuterConfig.instance:getLeaderConfig(recordData.commanderId), hp, 0),
		[StatEnum.EventProperties.TacActor] = actorList,
		[StatEnum.EventProperties.TacActorList] = actorNameList,
		[StatEnum.EventProperties.TacTechnologyList] = self:getPvpTechIdList(curLineUpMo),
		[StatEnum.EventProperties.TacTechnologyLevel] = recordData.techLevel,
		[StatEnum.EventProperties.TacBattlefieldLevel] = recordData.battlefieldLevel,
		[StatEnum.EventProperties.TacRound] = round,
		[StatEnum.EventProperties.TacUseTime] = useTime,
		[StatEnum.EventProperties.TacResult] = result,
		[StatEnum.EventProperties.TacWinCount] = fightResultParam.wins
	})
end

function TacStatHelper:_buildPvpActorLists(lineUpMo)
	local actorList, actorNameList = {}, {}

	for _, actorData in ipairs(lineUpMo:getRecordActorList()) do
		local actorId = actorData.id
		local actorCo = TacBattleConfig.instance:getUnitConfig(actorId)
		local name = actorCo[2]
		local talentData = lineUpMo:getTalentData(actorId)
		local entry = {}

		JsonUtil.markAsArray(entry)

		if talentData then
			for _, slot in LuaUtil.pairsByKeys(talentData.slotDataMap) do
				local attrConfig = TacBattleConfig.instance:getAttributeConfig(slot.talentType)

				table.insert(entry, string.format("%s+%.1f%%", attrConfig.name, math.floor(slot.value / 100) / 10))
			end
		end

		table.insert(actorList, {
			id = actorId,
			name = name,
			level = talentData and talentData.level and talentData.level or 1,
			star = actorData.level,
			entry = entry
		})
		table.insert(actorNameList, name)
	end

	return actorList, actorNameList
end

function TacStatHelper:sendButtonClick(viewName, buttonName)
	if self:_isGMMode() then
		return
	end

	StatController.instance:track(StatEnum.EventName.CollegeButtonClick, {
		[StatEnum.EventProperties.TacInterfaceName] = viewName,
		[StatEnum.EventProperties.TacButtonName] = buttonName
	})
end

TacStatHelper.instance = TacStatHelper.New()

return TacStatHelper
