-- chunkname: @modules/logic/tac/pve/asset/behavior/TacPveActionMgr.lua

module("modules.logic.tac.pve.asset.behavior.TacPveActionMgr", package.seeall)

local TacPveActionMgr = class("TacPveActionMgr", QActionMgr)

function TacPveActionMgr:onInitData()
	TacPveActionMgr.super.onInitData(self)

	self.actions = {
		[TacActionEnum.Action.GainFreeRecruitment] = {
			func = self._getFreeRecruitment
		},
		[TacActionEnum.Action.GainChess] = {
			func = self._gainChess
		},
		[TacActionEnum.Action.GainRandomChess] = {
			func = self._gainRandomChess
		},
		[TacActionEnum.Action.GainGold] = {
			func = self._gainGold
		},
		[TacActionEnum.Action.ConvertAllChessToRandom] = {
			func = self._convertAllChessToRandom
		},
		[TacActionEnum.Action.UpgradeRandomChess] = {
			func = self._upgradeRandomChess
		},
		[TacActionEnum.Action.GainTechExperience] = {
			func = self._gainTechExperience
		},
		[TacActionEnum.Action.GainTechRefreshCount] = {
			isPersistent = true,
			func = self._gainTechRefreshCount
		},
		[TacActionEnum.Action.GainExtraGold] = {
			isPersistent = true,
			func = self._gainExtraGold
		},
		[TacActionEnum.Action.AddDeployCapacity] = {
			isPersistent = true,
			func = self._addDeployCapacity
		},
		[TacActionEnum.Action.SetBaseLevelLimit] = {
			isPersistent = true,
			func = self._setBaseLevelLimit
		},
		[TacActionEnum.Action.GainGoldBySurvivors] = {
			func = self._gainGoldBySurvivors
		},
		[TacActionEnum.Action.GainGoldByHoldings] = {
			func = self._gainGoldByHoldings
		},
		[TacActionEnum.Action.SetUpgradeLifeCost] = {
			isPersistent = true,
			func = self._setUpgradeLifeCost
		},
		[TacActionEnum.Action.SpendGoldToUpgradeBoard] = {
			func = self._spendGoldToUpgradeBoard
		},
		[TacActionEnum.Action.GainCapacityLevel] = {
			func = self._gainCapacityLevel
		},
		[TacActionEnum.Action.TradeLifeForGold] = {
			func = self._tradeLifeForGold
		},
		[TacActionEnum.Action.GainTrainingByBoardStars] = {
			func = self._gainTrainingByBoardStars
		},
		[TacActionEnum.Action.EnableMergeTraining] = {
			func = self._enableMergeTraining
		}
	}

	for actionType in pairs(TacPveConfig.instance.battleActions) do
		self.actions[actionType] = {
			isPersistent = true,
			func = self._addBattleData
		}
	end
end

function TacPveActionMgr:removeSourceEffects(source)
	for _, data in ipairs(source.bridgeDataList) do
		self.world.actorSystem:removeBridgeData(data)
	end

	tabletool.clear(source.bridgeDataList)
	self.world.techMgr:removeExtraRefreshCount(source)
	self.world.currency:removeExtraGoldCount(source)
	self.world.chessCapacity:removeBonusCapacity(source)
	self.world.chessCapacity:removeMaxLevelLimit(source)
	self.world.chessCapacity:removeLifeCost(source)
end

function TacPveActionMgr:_getFreeRecruitment(context, eventParams, count)
	self.world.formation:addFreeRecruitCount(count)
end

function TacPveActionMgr:_gainChess(source, eventParams, param)
	local world = self.world
	local chessId = param.chessId

	if param.useEventChess then
		chessId = eventParams[1]
	else
		chessId = chessId or world.encounter:consumePreviewChessId() or world.formation:drawRandomActorChessId()
	end

	if not chessId then
		return
	end

	local unitConfig = TacBattleConfig.instance:getUnitConfig(chessId)

	if unitConfig.type ~= TacEnum.ActorType.Actor then
		return
	end

	world.formation:addRewardChess(chessId, param.level)

	if param.firstGoldPerRound and world.extInfo:tryClaimGiftGold(source.sourceConfig.id, world.pveProcess.currentRound) then
		world.currency:changeGold(param.firstGoldPerRound)
	end
end

function TacPveActionMgr:_gainRandomChess(context, eventParams, param)
	local chessId = self.world.encounter:drawRandomTroopId()

	if chessId then
		self.world.formation:addRewardChess(chessId, param.level)
	end
end

function TacPveActionMgr:_gainGold(context, eventParams, count)
	self.world.currency:changeGold(count)
end

function TacPveActionMgr:_gainExtraGold(source, eventParams, count)
	self.world.currency:setExtraGoldCount(source, count)
end

function TacPveActionMgr:_addDeployCapacity(source, eventParams, count)
	self.world.chessCapacity:addBonusCapacity(source, count)
end

function TacPveActionMgr:_setBaseLevelLimit(source, eventParams, level)
	self.world.chessCapacity:setMaxLevelLimit(source, level)
end

function TacPveActionMgr:_gainGoldBySurvivors(context, eventParams, param)
	local rate = param
	local coinCount = 1

	if type(param) == "table" then
		rate = param.triggerRate
		coinCount = param.coinCount
	end

	local battleWorld = self.world.battleWorld

	for _, actor in ipairs(battleWorld.actorMgr:getAliveCharacterList()) do
		if actor.data.campId == TacBattleAssetEnum.CampId.Player and rate > math.random() then
			self.world.currency:changeGold(coinCount)
		end
	end
end

function TacPveActionMgr:_gainGoldByHoldings(context, eventParams, param)
	local extra = math.floor(self.world.currency.gold / param.base) * param.gain

	if extra > 0 then
		self.world.currency:changeGold(extra)
	end
end

function TacPveActionMgr:_setUpgradeLifeCost(source, eventParams, rule)
	self.world.chessCapacity:addLifeCost(source, rule)
end

function TacPveActionMgr:_gainTechExperience(context, eventParams, exp)
	self.world.techMgr:addExp(exp)
end

function TacPveActionMgr:_gainTechRefreshCount(source, eventParams, count)
	self.world.techMgr:setExtraRefreshCount(source, count)
end

function TacPveActionMgr:_addBattleData(source, eventParams, param, actionType)
	local data = TacBattleBridgeData.New()

	TacPveConfig.instance:initBattleData(data, actionType, param, TacBattleAssetEnum.CampId.Player)
	data:setSource(source.sourceType, source.sourceConfig)
	table.insert(source.bridgeDataList, data)
	self.world.actorSystem:addBridgeData(data)
end

function TacPveActionMgr:_convertAllChessToRandom(context, eventParams, param)
	self.world.formation:convertAllChessToRandom()
end

function TacPveActionMgr:_upgradeRandomChess(context, eventParams, count)
	self.world.formation:upgradeRandomChess(count)
end

function TacPveActionMgr:_spendGoldToUpgradeBoard(context, eventParams, maxLevel)
	local world = self.world
	local board = tabletool.copy(world.formation.deployedChess)

	world.currency:changeGold(-world.currency.gold)

	for _, chess in ipairs(board) do
		if maxLevel > chess.level then
			world.formation:upgradeChess(chess)
		end
	end

	world:dispatchEvent(TacPveEvent.OnFormationChange_TacPve)
end

function TacPveActionMgr:_gainCapacityLevel()
	self.world.chessCapacity:gainLevel()
end

function TacPveActionMgr:_gainTrainingByBoardStars(context, eventParams, minStar)
	local count = 0

	for _, chess in ipairs(self.world.formation.deployedChess) do
		if minStar <= chess.level then
			count = count + 1
		end
	end

	if count > 0 then
		self.world.techMgr.freeTraining:enqueue(TacEnum.FreeTrainingSource.Encounter60142, count)
	end
end

function TacPveActionMgr:_enableMergeTraining(context, eventParams, rule)
	self.world.encounter:enableMergeTraining(rule)
end

function TacPveActionMgr:_tradeLifeForGold(context, eventParams, goldPerHp)
	local spent = self.world.playerMgr.hp - 1

	if spent > 0 then
		self.world.playerMgr:changeHp(-spent)
		self.world.currency:changeGold(spent * goldPerHp)
	end
end

return TacPveActionMgr
