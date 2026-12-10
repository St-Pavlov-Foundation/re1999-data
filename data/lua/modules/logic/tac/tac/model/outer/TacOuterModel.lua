-- chunkname: @modules/logic/tac/tac/model/outer/TacOuterModel.lua

module("modules.logic.tac.tac.model.outer.TacOuterModel", package.seeall)

local TacOuterModel = class("TacOuterModel", BaseModel)

function TacOuterModel:onInit()
	self:reInit()
end

function TacOuterModel:reInit()
	self:reInitData()
end

function TacOuterModel:reInitData()
	self.unlockDiffList = {}
	self.unlockLeaderList = {}
	self.unlockActorList = {}
	self.fightingData = {}
	self.curDiffId = nil
	self.curLeaderId = nil
	self.curActorMap = {}
	self.curActorIdList = {}
	self.levelInfo = {}
	self.recordSlotInfoMap = {}
	self.talentInfoMap = {}
	self.talentSlotLockStateMap = {}
	self.pvpState = TacEnum.PvpState.None
	self.pvpDuelMo = nil
	self.useRecordSlotId = nil
	self.fightResultParam = {}
	self.curPvpInfo = {}
	self.settlementMo = nil
	self.isResultLevelUpLeaveGame = false
	self.playMode = nil
	self.sceneMo = nil
	self.pveCount = 0
	self.pvpCount = 0
	self.tempPvpDuelMo = nil
	self.tempMaxWins = 0
end

function TacOuterModel:onReceiveGetAct249InfoReply(msg)
	self.activityId = msg.activityId

	self:updateTalentPageInfo(msg.info.talentPage)
	self:updateLevelInfo(msg.info.levelInfo)
	self:updateStartPveOptions(msg.info.startPveOptions)
	self:updatePvpInfo(msg.pvp)
	self:setPveCount(msg.info.pveCount or 0)
	self:setPvpCount(msg.info.pvpCount or 0)
end

function TacOuterModel:updatePvpInfo(info)
	self.curPvpInfo.maxWins = info.maxWins or 0
	self.curPvpInfo.rankRate = info.rankRate or 0
	self.curPvpInfo.isUnlock = info.isUnlock or false
	self.curPvpInfo.winsStreak = info.winsStreak or 0
end

function TacOuterModel:getCurPvpInfo()
	return self.curPvpInfo
end

function TacOuterModel:setPveCount(count)
	self.pveCount = count or 0
end

function TacOuterModel:getPveCount()
	return self.pveCount or 0
end

function TacOuterModel:setPvpCount(count)
	self.pvpCount = count or 0
end

function TacOuterModel:getPvpCount()
	return self.pvpCount or 0
end

function TacOuterModel:updateTalentPageInfo(info)
	self.curCoin = info.outToken

	for index, talentInfo in ipairs(info.talents) do
		self:setTalentInfo(talentInfo)
	end
end

function TacOuterModel:setTalentInfo(talentInfo)
	local talentInfoMo = self.talentInfoMap[talentInfo.troopId]

	if not talentInfoMo then
		talentInfoMo = TacTalentInfoMo.New()

		talentInfoMo:init(talentInfo.troopId)

		self.talentInfoMap[talentInfo.troopId] = talentInfoMo
	end

	talentInfoMo:updateInfo(talentInfo)
end

function TacOuterModel:getTalentInfo(actorId)
	return self.talentInfoMap[actorId]
end

function TacOuterModel:onReceiveAct249SetTalentLocksReply(msg)
	self:setTalentInfo(msg.talent)
end

function TacOuterModel:onReceiveAct249RefreshTalentReply(msg)
	self:setTalentInfo(msg.talent)

	self.curCostCoin = msg.costOutToken
	self.curCoin = msg.outToken
end

function TacOuterModel:getCurCoin()
	return self.curCoin
end

function TacOuterModel:getTalentSlotLockState(actorId, slotIndex)
	local talentInfoMo = self:getTalentInfo(actorId)

	for index, lockedSlotId in ipairs(talentInfoMo.lockedSlotList) do
		if lockedSlotId == slotIndex then
			return true
		end
	end

	return false
end

function TacOuterModel:getTalentLevel(playMode, isEnemy, actorId, userLineUpMo)
	if playMode == TacEnum.PlayMode.Pvp then
		local lineUpMo = {}

		if userLineUpMo then
			lineUpMo = userLineUpMo
		else
			local pvpDuelMo = self:getPvpDuelMo()

			if not pvpDuelMo then
				logError("pvpDuelMo is Empty")

				return 1
			end

			lineUpMo = isEnemy and pvpDuelMo:getEnemyLineUpMo() or pvpDuelMo:getCurLineUpMo()
		end

		local talentData = lineUpMo and lineUpMo:getTalentData(actorId) or {}

		return talentData.level or 1
	elseif playMode == TacEnum.PlayMode.Pve then
		local sceneMo = self:getPveSceneMo()
		local talentData = sceneMo:getTalentData(actorId) or {}

		return talentData.level or 1
	else
		local talentInfoMo = self:getTalentInfo(actorId)

		return talentInfoMo and talentInfoMo.level or 1
	end
end

function TacOuterModel:getTalentDataMap(playMode, isEnemy, actorId, userLineUpMo)
	if playMode == TacEnum.PlayMode.Pvp then
		local lineUpMo = {}

		if userLineUpMo then
			lineUpMo = userLineUpMo
		else
			local pvpDuelMo = self:getPvpDuelMo()

			if not pvpDuelMo then
				logError("pvpDuelMo is Empty")

				return {}
			end

			lineUpMo = isEnemy and pvpDuelMo:getEnemyLineUpMo() or pvpDuelMo:getCurLineUpMo()
		end

		return lineUpMo and lineUpMo.talentDataMap[actorId] and lineUpMo.talentDataMap[actorId].slotDataMap or {}
	elseif playMode == TacEnum.PlayMode.Pve then
		local sceneMo = self:getPveSceneMo()

		return sceneMo and sceneMo.talentDataMap[actorId] and sceneMo.talentDataMap[actorId].slotDataMap or {}
	else
		local talentInfoMo = self:getTalentInfo(actorId)

		return talentInfoMo and talentInfoMo.talentSlotDataMap or {}
	end
end

function TacOuterModel:isTalentSlotEmpty(playMode, isEnemy, actorId, userLineUpMo)
	local talentDataMap = self:getTalentDataMap(playMode, isEnemy, actorId, userLineUpMo)

	for slotIndex, slotData in pairs(talentDataMap) do
		if slotData.value > 0 then
			return false
		end
	end

	return true
end

function TacOuterModel:updateLevelInfo(info)
	if not info then
		return
	end

	self.levelInfo.level = info.level or 1
	self.levelInfo.totalExp = info.totalExp or 0

	TacController.instance:dispatchEvent(TacOuterEvent.OnUpdateLevelInfo, self.activityId)
end

function TacOuterModel:getCurExp(totalExp)
	local curExp = totalExp or self.levelInfo.totalExp
	local levelConfigList = TacOuterConfig.instance:getPlayLevelCoList()

	for index, levelConfig in ipairs(levelConfigList) do
		if curExp - levelConfig.exp < 0 then
			break
		end

		if index < #levelConfigList then
			curExp = curExp - levelConfig.exp
		end
	end

	return Mathf.Max(curExp, 0)
end

function TacOuterModel:getCurFullExp(level)
	local levelConfigList = TacOuterConfig.instance:getPlayLevelCoList()
	local maxLevelConfig = levelConfigList[#levelConfigList]
	local maxLevel = maxLevelConfig.id
	local nextLevel = Mathf.Min(level + 1, maxLevel)
	local nextLevelConfig = TacOuterConfig.instance:getPlayLevelConfig(nextLevel)

	return nextLevelConfig.exp
end

function TacOuterModel:getLevelInfo()
	return self.levelInfo
end

function TacOuterModel:getLevelUpTotalExp(totalExp)
	local curLevel = 1
	local totalNeedExp = 0
	local levelConfigList = TacOuterConfig.instance:getPlayLevelCoList()

	for index, levelConfig in ipairs(levelConfigList) do
		totalNeedExp = totalNeedExp + levelConfig.exp

		if totalExp < totalNeedExp then
			break
		end

		curLevel = levelConfig.id
	end

	return curLevel
end

function TacOuterModel:updateStartPveOptions(info)
	self.unlockDiffList = {}
	self.unlockLeaderList = {}
	self.unlockActorList = {}

	for index, diffId in ipairs(info.unlockDifficultyIds) do
		table.insert(self.unlockDiffList, diffId)
	end

	for index, leaderId in ipairs(info.unlockCommanderIds) do
		table.insert(self.unlockLeaderList, leaderId)
	end

	for index, actorId in ipairs(info.unlockTroopIds) do
		table.insert(self.unlockActorList, actorId)
	end

	self.fightingData = {}
	self.fightingData.sceneId = info.sceneSummary and tonumber(info.sceneSummary.sceneId) or 0
	self.fightingData.completedNodeCount = info.sceneSummary and info.sceneSummary.completedNodeCount or 0
	self.fightingData.totalNodeCount = info.sceneSummary and info.sceneSummary.totalNodeCount or 0
end

function TacOuterModel:getFightingData()
	return self.fightingData
end

function TacOuterModel:cleanFightingData()
	self.fightingData = {}
end

function TacOuterModel:onReceiveGetAct249SnapshotsReply(msg)
	self.recordSlotInfoMap = {}

	for index, slotInfo in ipairs(msg.slots) do
		self:setSlotInfo(slotInfo)
	end
end

function TacOuterModel:setSlotInfo(slotInfo)
	local recordSlotInfo = self.recordSlotInfoMap[slotInfo.slotId]

	if not recordSlotInfo then
		recordSlotInfo = TacRecordSlotMo.New()

		recordSlotInfo:init(slotInfo.slotId)

		self.recordSlotInfoMap[slotInfo.slotId] = recordSlotInfo
	end

	recordSlotInfo:updateInfo(slotInfo)
end

function TacOuterModel:getRecordSlotMo(slotId)
	return self.recordSlotInfoMap[slotId]
end

function TacOuterModel:onReceiveAct249SaveSnapshotSlotReply(msg)
	self:setSlotInfo(msg.slot)
end

function TacOuterModel:getActivityId()
	if not self.activityId or self.activityId == 0 then
		return VersionActivity4_2Enum.ActivityId.Tac
	end

	return self.activityId
end

function TacOuterModel:getUnlockDiffList()
	return self.unlockDiffList
end

function TacOuterModel:setCurDiff(diffId)
	self.curDiffId = diffId
end

function TacOuterModel:getCurDiff()
	return self.curDiffId
end

function TacOuterModel:getUnlockLeaderList()
	return self.unlockLeaderList
end

function TacOuterModel:setCurLeader(leaderId)
	self.curLeaderId = leaderId
end

function TacOuterModel:getCurLeader()
	return self.curLeaderId
end

function TacOuterModel:getUnlockActorList()
	return self.unlockActorList
end

function TacOuterModel:getCurActorMap()
	return self.curActorMap
end

function TacOuterModel:getCurActorIdList()
	return self.curActorIdList
end

function TacOuterModel:setCurActor(actorId)
	local selectActorMaxNum = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.SelectActorMaxNum, true)

	if not self.curActorMap[actorId] and selectActorMaxNum > #self.curActorIdList then
		self.curActorMap[actorId] = actorId

		table.insert(self.curActorIdList, actorId)
	else
		self.curActorMap[actorId] = nil

		tabletool.removeValue(self.curActorIdList, actorId)
	end
end

function TacOuterModel:getTargetUnlockState(targetId)
	local unlockCo = TacOuterConfig.instance:getUnlockCo(targetId)
	local curLevel = self.levelInfo.level or 1

	if unlockCo and unlockCo.unlockLevel > 0 and curLevel < unlockCo.unlockLevel then
		return TacEnum.UnlockType.Level, unlockCo.unlockLevel
	elseif unlockCo and unlockCo.unlockDifficulty > 0 and tabletool.indexOf(self.unlockDiffList, unlockCo.unlockDifficulty) then
		return TacEnum.UnlockType.Difficulty, unlockCo.unlockDifficulty
	else
		return TacEnum.UnlockType.None
	end
end

function TacOuterModel:getActorCoDataList()
	local actorCoList = TacBattleConfig.instance:getUnitConfigList()
	local unlockActorList = self:getUnlockActorList()
	local actorCoDataList = {}

	for _, actorCo in ipairs(actorCoList) do
		local actorData = {}

		if actorCo.type == TacEnum.ActorType.Actor then
			actorData.isUnlock = tabletool.indexOf(unlockActorList, actorCo.id) ~= nil
			actorData.config = actorCo
			actorData.unlockConfig = TacOuterConfig.instance:getUnlockCo(actorCo.id)

			table.insert(actorCoDataList, actorData)
		end
	end

	table.sort(actorCoDataList, function(a, b)
		if a.isUnlock ~= b.isUnlock then
			return a.isUnlock
		end

		return a.unlockConfig.sort < b.unlockConfig.sort
	end)

	return actorCoDataList
end

function TacOuterModel:cleanSelectData()
	self.curDiffId = nil
	self.curLeaderId = nil
	self.curActorMap = {}
	self.curActorIdList = {}
end

function TacOuterModel:onReceiveGetAct249PvpInfoReply(msg)
	self.activityId = msg.activityId
	self.pvpState = msg.state

	for index, slotInfo in ipairs(msg.snapshotSlots) do
		self:setSlotInfo(slotInfo)
	end

	self:updatePvpDuelMo(msg.duel)
end

function TacOuterModel:getPvpState()
	return self.pvpState
end

function TacOuterModel:updatePvpDuelMo(info)
	if not info or tonumber(info.duelId) == 0 then
		self.tempPvpDuelMo = self.pvpDuelMo and tabletool.copy(self.pvpDuelMo)

		if not self.tempPvpDuelMo and info.slotId > 0 then
			self.tempPvpDuelMo = TacPvpDuelMo.New()

			self.tempPvpDuelMo:init(info.duelId)
			self.tempPvpDuelMo:updateInfo(info)
		end

		self.pvpDuelMo = nil
		self.useRecordSlotId = info.slotId or 0

		return
	end

	if not self.pvpDuelMo then
		self.pvpDuelMo = TacPvpDuelMo.New()

		self.pvpDuelMo:init(info.duelId)
	end

	self.pvpDuelMo:updateInfo(info)

	self.useRecordSlotId = self.pvpDuelMo.slotId
end

function TacOuterModel:getUseRecordSlotId()
	return self.useRecordSlotId
end

function TacOuterModel:getPvpDuelMo()
	return self.pvpDuelMo
end

function TacOuterModel:getTempPvpDuelMo()
	return self.tempPvpDuelMo
end

function TacOuterModel:cleanTempPvpDuelMo()
	self.tempPvpDuelMo = nil
end

function TacOuterModel:onReceiveAct249PvpStartMatchReply(msg)
	self.useRecordSlotId = msg.slotId

	self:updatePvpDuelMo(msg.duel)

	if self.pvpDuelMo then
		self.pvpState = TacEnum.PvpState.HeroGroup
	end
end

function TacOuterModel:onReceiveAct249PvpAdjustLineupReply(msg)
	self:updatePvpDuelMo(msg.duel)

	self.pvpState = TacEnum.PvpState.Fight
end

function TacOuterModel:setFightResultParam(param)
	self.fightResultParam.duelId = param.duelId
	self.fightResultParam.result = param.result
	self.fightResultParam.wins = param.wins
	self.fightResultParam.rewardToken = param.rewardToken or 0
	self.fightResultParam.tokenAfter = param.tokenAfter or 0
	self.fightResultParam.lastLevel = self.levelInfo.level or 1
	self.fightResultParam.lastTotalExp = self.levelInfo.totalExp or 0
	self.fightResultParam.hp = param.hp or 0

	self:updateLevelInfo(param.levelInfo)
end

function TacOuterModel:onReceiveAct249PvpSettleDuelReply(msg)
	self:setFightResultParam(msg)

	if msg.wins ~= nil then
		self.curPvpInfo.maxWins = msg.wins
	end

	if msg.winsStreak ~= nil then
		self.curPvpInfo.winsStreak = msg.winsStreak
	end
end

function TacOuterModel:onReceiveGiveUpAct249PvpReply(msg)
	self:setFightResultParam(msg)

	self.curPvpInfo.maxWins = 0
	self.curPvpInfo.winsStreak = 0
end

function TacOuterModel:getFightResultParam()
	return self.fightResultParam
end

function TacOuterModel:cleanFightResultParam()
	self.fightResultParam = {}
end

function TacOuterModel:onReceiveTeamAutoChessFinishBattleReply(msg)
	if msg.settlement then
		self:updateSettlementMo(msg.settlement)
	else
		self.settlementMo = nil
	end
end

function TacOuterModel:onReceiveTeamAutoChessAbandonPveReply(msg)
	if msg.settlement then
		self:updateSettlementMo(msg.settlement)
	end

	self:cleanFightingData()
end

function TacOuterModel:updateSettlementMo(info)
	if not self.settlementMo then
		self.settlementMo = TacSettlementMo.New()

		self.settlementMo:init(info.sceneId)
	end

	self.settlementMo:updateInfo(info)
end

function TacOuterModel:getSettlementMo()
	return self.settlementMo
end

function TacOuterModel:cleanSettlementMo()
	self.settlementMo = nil
end

function TacOuterModel:getTalentAttrValue(actorId, attrId, attrNum)
	local talentValue = 0
	local talentInfoMo = self:getTalentInfo(actorId)

	if talentInfoMo and next(talentInfoMo.talentSlotDataMap) then
		for _, slotData in pairs(talentInfoMo.talentSlotDataMap) do
			if slotData.talentType == attrId then
				talentValue = talentValue + slotData.value
			end
		end
	end

	local attrConfig = TacBattleConfig.instance:getAttributeConfig(attrId)

	if talentValue == 0 then
		return attrNum
	end

	if attrConfig.isFixed then
		return attrNum + math.floor(talentValue / 1000)
	end

	return TacAttributeComponent.truncDisplayValue(attrNum * (1 + math.floor(talentValue / 100) / 10 / 100))
end

function TacOuterModel:setResultLevelUpLeaveGame(isClick)
	self.isResultLevelUpLeaveGame = isClick
end

function TacOuterModel:getResultLevelUpLeaveGame()
	return self.isResultLevelUpLeaveGame
end

function TacOuterModel:setPlayMode(playMode)
	self.playMode = playMode
end

function TacOuterModel:getPlayMode()
	return self.playMode
end

function TacOuterModel:setPveSceneMo(sceneInfo)
	if not self.sceneMo then
		self.sceneMo = TacSceneMo.New()

		self.sceneMo:init(sceneInfo.sceneId)
	end

	self.sceneMo:updateInfo(sceneInfo)
end

function TacOuterModel:getPveSceneMo()
	return self.sceneMo
end

function TacOuterModel:setTempMaxWins(maxWins)
	self.tempMaxWins = maxWins
end

function TacOuterModel:getTempMaxWins()
	return self.tempMaxWins or 0
end

TacOuterModel.instance = TacOuterModel.New()

return TacOuterModel
