-- chunkname: @modules/logic/tac/pve/TacPveHandler.lua

module("modules.logic.tac.pve.TacPveHandler", package.seeall)

local TacPveHandler = class("TacPveHandler", QObject)

function TacPveHandler:onInitData(param)
	self.isGM = param.isGM or false
	self.isContinue = param.isContinue or false
	self.difficultyId = param.difficultyId
	self.leaderId = param.leaderId
	self.chessIds = tabletool.copy(param.chessIds)
	self._exitCallback = param.exitCallback
	self._exitCallbackObj = param.exitCallbackObj
	self.state = param.state
	self.curLevel = param.curLevel or 1
	self.enemyLineupId = param.enemyLineupId
	self.innerToken = param.innerToken or tonumber(TacOuterConfig.instance:getDifficultyConfig(self.difficultyId).initGold)
	self.currentHp = param.currentHp or TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PveInitialHp, true)
	self.freeRecruitCharges = param.freeRecruitCharges or 0
	self.battlefieldLevel = param.battlefieldLevel or 1
	self.specialtyTroopId = param.specialtyTroopId or 0
	self.units = param.units
	self.tech = param.tech
	self.effects = param.effects
	self.asyncPvpOpponents = {}

	if param.asyncPvpOpponent then
		for _, opponent in ipairs(param.asyncPvpOpponent) do
			self.asyncPvpOpponents[opponent.asyncPvpNodeId] = opponent
		end
	end

	self.talentSnapshot = param.talentSnapshot
	self.nodeResults = {}

	if param.nodeResults then
		for _, nodeResult in ipairs(param.nodeResults) do
			self.nodeResults[nodeResult.nodeId] = nodeResult.result
			self.curLevel = math.max(self.curLevel, nodeResult.nodeId + 1)
		end
	end

	self.extInfo = TacPveExtInfoMo.New()

	self.extInfo:init(param.extInfo, self)
end

function TacPveHandler:onEnable()
	self:addEventCb(GameSceneMgr.instance, SceneEventName.ExitScene, self._onExitScene, self)
end

function TacPveHandler:onRelease()
	self.units = nil
	self.tech = nil
	self.effects = nil
	self.extInfo = nil
	self.talentSnapshot = nil
	self.asyncPvpOpponents = nil
	self.nodeResults = nil
	self._exitCallback = nil
	self._exitCallbackObj = nil
end

function TacPveHandler:hasOpponentLineup(nodeId)
	local opponent = self.asyncPvpOpponents[nodeId]

	return opponent ~= nil and opponent.lineup ~= nil and opponent.lineup.boardUnits ~= nil and #opponent.lineup.boardUnits > 0
end

function TacPveHandler:makeOpponentLineup(nodeId)
	local opponent = self.asyncPvpOpponents[nodeId]

	assert(opponent and opponent.lineup, string.format("TAC PVE 节点 %s 缺少冻结的玩家对手阵容", nodeId))

	local lineup = TacBattleLineup.New()

	lineup:initPlayerLineup(opponent.lineup, TacBattleAssetEnum.CampId.Enemy)

	for _, eventId in ipairs(opponent.lineup.eventEffectIds) do
		TacPveConfig.instance:appendEncounterBattleData(lineup.bridgeDataList, eventId, TacBattleAssetEnum.CampId.Enemy)
	end

	for _, techId in ipairs(opponent.lineup.techIds) do
		TacPveConfig.instance:appendTechnologyBattleData(lineup.bridgeDataList, techId, TacBattleAssetEnum.CampId.Enemy)
	end

	TacPveConfig.instance:appendLeaderBattleData(lineup.bridgeDataList, lineup, TacBattleAssetEnum.CampId.Enemy, opponent.lineup.eventEffectIds)

	return lineup
end

function TacPveHandler:enterPve()
	self:enable()

	GameSceneMgr.instance:getScene(SceneType.TacPve).pveHandler = self

	GameSceneMgr.instance:dispatchEvent(SceneEventName.SetLoadingTypeOnce, GameLoadingState.TacPveRouteView)
	GameSceneMgr.instance:startScene(SceneType.TacPve, 1, 1)
end

function TacPveHandler:_onExitScene(sceneType)
	if sceneType ~= SceneType.TacPve then
		return
	end

	self:removeEventCb(GameSceneMgr.instance, SceneEventName.ExitScene, self._onExitScene, self)

	local callback, callbackObj = self._exitCallback, self._exitCallbackObj

	self:release()

	if callback then
		callback(callbackObj)
	end
end

return TacPveHandler
