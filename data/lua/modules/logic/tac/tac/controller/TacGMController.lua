-- chunkname: @modules/logic/tac/tac/controller/TacGMController.lua

module("modules.logic.tac.tac.controller.TacGMController", package.seeall)

local TacGMController = class("TacGMController", BaseController)

function TacGMController:ctor()
	TacGMController.super.ctor(self)

	self._resMgr = nil
	self._loadRunner = nil
	self._battleWorld = nil
	self._skipNodeCallbackId = nil
	self._pendingSkipNodeId = nil
	self._lineupBattleCallbackId = nil
	self._pendingLineupBattle = nil
end

function TacGMController:reInit()
	if self._skipNodeCallbackId then
		GMRpc.instance:removeCallbackById(self._skipNodeCallbackId)

		self._skipNodeCallbackId = nil
	end

	self._pendingSkipNodeId = nil

	self:_clearPendingLineupBattle()
	self:stopBattle()
end

function TacGMController:execute(gm)
	local cmd = gm.cmd
	local battleWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacBattle)
	local pveWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	if cmd == "进入pve" or cmd == "开启战斗" or cmd == "同屏测试" or cmd == "机器人阵容战斗" then
		if pveWorld or battleWorld or self._loadRunner then
			return
		end

		if cmd == "机器人阵容战斗" then
			self:_requestLineupBattle(gm)
		else
			self:_clearPendingLineupBattle()

			if cmd == "进入pve" then
				self:_enterPve(gm)
			else
				self:_loadBattle(gm)
			end
		end
	elseif cmd == "一键加所有科技" then
		if pveWorld then
			local count = pveWorld.techMgr:grantAllTechnologiesForGM()

			GameFacade.showToastString(count > 0 and string.format("已添加 %d 项科技", count) or "当前没有可新增的科技")
		end
	elseif cmd == "添加指定科技" then
		if pveWorld and pveWorld.techMgr:grantTechnologyForGM(TacOuterConfig.instance:getTechConfig(gm.techId)) then
			GameFacade.showToastString("已添加科技 " .. gm.techId)
		end
	elseif cmd == "添加指定事件" then
		self:_addEncounter(pveWorld, gm.eventId)
	elseif cmd == "添加金币" then
		self:_addGold(pveWorld, gm.amount)
	elseif cmd == "获取指定星级单位" then
		self:_grantUnit(pveWorld, gm.chessId, gm.level)
	elseif cmd == "跳到指定节点" then
		self:_skipToNode(pveWorld, gm.nodeId)
	elseif cmd == "战斗胜利" or cmd == "战斗失败" then
		if not battleWorld or not battleWorld.simulation:isRunning() then
			GameFacade.showToastString("当前没有进行中的战斗")

			return
		end

		local winnerCampId = cmd == "战斗胜利" and TacBattleAssetEnum.CampId.Player or TacBattleAssetEnum.CampId.Enemy

		battleWorld.simulation:endBattle({
			timedOut = false,
			winnerCampId = winnerCampId
		})

		if pveWorld then
			GameFacade.showToastString("已判定" .. cmd)
		end
	elseif cmd == "退出" then
		if pveWorld then
			pveWorld.pveHandler:addEventCb(GameSceneMgr.instance, SceneType.TacPve, self._onExitPve, self)
			TacController.instance:exitGame()
		else
			self:stopBattle()
		end
	elseif cmd == "动画模式" then
		TacResMgr.setGpuAnimEnabled(gm.模式 == "GPU")
	elseif cmd == "音效开关" then
		local isOpen = gm.isOpen

		PlayerPrefsHelper.setNumber(PlayerPrefsKey.TacBattleAudioOpen, isOpen and 1 or 0)

		if battleWorld then
			battleWorld.audioSystem:setAudioOpen(isOpen)
		end
	elseif cmd == "Cue开关" then
		local isOpen = gm.isOpen

		PlayerPrefsHelper.setNumber(PlayerPrefsKey.TacBattleCueOpen, isOpen and 1 or 0)

		if battleWorld then
			battleWorld.cueSystem:setCueOpen(isOpen)
		end
	end
end

function TacGMController:_enterPve(gm)
	local loadingViewName = GameGlobalMgr.instance:getLoadingState():getLoadingViewName()

	if GameSceneMgr.instance:isLoading() or GameSceneMgr.instance:isClosing() or loadingViewName then
		GameFacade.showToastString("场景加载中，请稍后再试")

		return
	end

	local handler = TacPveHandler.New({
		curLevel = 1,
		isGM = true,
		difficultyId = gm.难度ID,
		leaderId = gm.指挥官ID,
		chessIds = gm.棋子ID,
		asyncPvpOpponent = gm.asyncPvpOpponent
	})

	handler:enterPve()
end

function TacGMController:_onExitPve(sceneId, isEnter)
	if isEnter == 0 then
		GameFacade.showToastString("已退出 PVE")
	end
end

function TacGMController:_addEncounter(pveWorld, eventId)
	if not pveWorld then
		GameFacade.showToastString("请先进入PVE")

		return
	end

	eventId = tonumber(eventId)

	if not eventId or not TacOuterConfig.instance:getEventEffectConfig(eventId) then
		GameFacade.showToastString("请输入有效的事件ID")

		return
	end

	if pveWorld.encounter:grantEncounterForGM(eventId) then
		GameFacade.showToastString("已添加事件 " .. eventId)
	else
		GameFacade.showToastString("当前已拥有该事件")
	end
end

function TacGMController:_addGold(pveWorld, amount)
	if not pveWorld then
		GameFacade.showToastString("请先进入PVE")

		return
	end

	amount = tonumber(amount)

	if not amount or amount < 1 or amount % 1 ~= 0 then
		GameFacade.showToastString("请输入正整数金币数量")

		return
	end

	pveWorld.currency:changeGold(amount)
	GameFacade.showToastString("金币已添加，当前余额 " .. pveWorld.currency.gold)
end

function TacGMController:_grantUnit(pveWorld, chessId, level)
	if not pveWorld then
		GameFacade.showToastString("请先进入PVE")

		return
	end

	chessId = tonumber(chessId)

	if not chessId or not TacBattleConfig.instance:getUnitConfig(chessId) then
		GameFacade.showToastString("请输入有效的单位ID")

		return
	end

	level = tonumber(level)

	local formation = pveWorld.formation

	if not level or not TacOuterConfig.instance:getActorOffsetConfig(chessId, level) or formation:getChessLevel(chessId, level) ~= level then
		GameFacade.showToastString("该单位当前无法获得此星级，请重新输入")

		return
	end

	local slotIndex, gridIds = formation:getChessPlacement(chessId)

	if not slotIndex and not gridIds then
		GameFacade.showToastString("备战栏和场上都没有可放置该单位的位置")

		return
	end

	formation:addRewardChess(chessId, level)
	GameFacade.showToastString(string.format("已获得 %d 星单位 %d", level, chessId))
end

function TacGMController:_skipToNode(pveWorld, nodeId)
	if not pveWorld then
		GameFacade.showToastString("请先进入PVE")

		return
	end

	nodeId = tonumber(nodeId)

	if not nodeId or nodeId < 1 or nodeId % 1 ~= 0 then
		GameFacade.showToastString("请输入正整数节点编号")

		return
	end

	local pveProcess = pveWorld.pveProcess

	if not pveProcess:canSkipToNode(nodeId) then
		if pveProcess.isInBattle then
			GameFacade.showToastString("战斗中无法跳到指定节点")
		elseif not pveWorld.pveHandler.isGM and nodeId <= pveProcess.currentRound then
			GameFacade.showToastString("目标节点编号必须大于当前节点")
		else
			GameFacade.showToastString("当前状态无法跳到指定节点")
		end

		return
	end

	if pveWorld.pveHandler.isGM then
		pveProcess:skipToNode(nodeId)

		return
	end

	if self._skipNodeCallbackId then
		GMRpc.instance:removeCallbackById(self._skipNodeCallbackId)

		self._skipNodeCallbackId = nil
	end

	self._pendingSkipNodeId = nodeId

	local req = GMModule_pb.GMRequest()

	req.commandText = "act249SkipToNode " .. nodeId

	logNormal("sendGMRequest: " .. req.commandText)

	self._skipNodeCallbackId = GMRpc.instance:sendMsg(req, self._onSkipToNodeReply, self)
end

function TacGMController:_onSkipToNodeReply(cmd, resultCode, msg)
	self._skipNodeCallbackId = nil

	local nodeId = self._pendingSkipNodeId

	self._pendingSkipNodeId = nil

	if resultCode ~= 0 or msg.result ~= 0 then
		return
	end

	local pveWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	if pveWorld and pveWorld.pveProcess:canSkipToNode(nodeId) then
		pveWorld.pveProcess:skipToNode(nodeId)
	end
end

function TacGMController:_loadBattle(gm)
	self._resMgr = TacResMgr.New()

	self._resMgr:enable()

	self._loadRunner = QBPRunner.New(QBPEnum.ExecutionFailurePolicy.AbortBranch)

	self._loadRunner:enable()

	local sequence = QBPNode_Sequence.New()

	sequence:addNode(QBPNode_ResLoad.New(self._resMgr:getResPaths(), self._resMgr, self._resMgr.setResLoader))
	sequence:addNode(QBPNode_Action.New(self, self._prepareBattle, QBPEnum.ActionMode.Direct, gm))
	sequence:addNode(QBPNode_WaitOpenView.New(ViewName.TacBattleView))
	sequence:addNode(QBPNode_Action.New(self, self._startBattle))
	self._loadRunner:execute({
		QBPNode_Start.New(sequence)
	})
end

function TacGMController:_prepareBattle(gm)
	local rootGo = GameSceneMgr.instance:getCurScene():getSceneContainerGO()

	self._battleWorld = QGameplayController.instance:createWorld(QGameplayEnum.WorldType.TacBattle, rootGo, self._resMgr)

	self._battleWorld:enable()

	local screenCount = gm.cmd == "同屏测试" and gm.棋子总数量 / 2 or nil

	self:_loadLineup(TacBattleAssetEnum.CampId.Player, gm.指挥官ID, gm.左方阵容, screenCount)

	if gm.enemyLineupNo then
		local enemyLineup = self:_buildEnemyProtocolLineup(gm.enemyLineupNo, gm.maxWins)

		self._battleWorld:getCamp(TacBattleAssetEnum.CampId.Enemy):loadLineup(enemyLineup, false)
	else
		local enemyLeaderId = gm.敌方指挥官ID

		if screenCount and (not enemyLeaderId or enemyLeaderId == 0) then
			enemyLeaderId = gm.指挥官ID
		end

		self:_loadLineup(TacBattleAssetEnum.CampId.Enemy, enemyLeaderId, gm.右方阵容, screenCount)
	end
end

function TacGMController:_startBattle()
	if not self._battleWorld then
		return
	end

	self._battleWorld.prewarmSystem:executeImmediately()
	self._battleWorld:startBattle({}, self.stopBattle, self)
end

function TacGMController:stopBattle()
	self:_clearPendingLineupBattle()

	if self._loadRunner then
		self._loadRunner:release()

		self._loadRunner = nil
	end

	if self._battleWorld then
		QGameplayController.instance:removeWorld(self._battleWorld.worldType)

		self._battleWorld = nil
	end

	if self._resMgr then
		self._resMgr:release()

		self._resMgr = nil
	end
end

function TacGMController:_loadLineup(campId, leaderId, chessConfigs, screenCount)
	local lineup = TacBattleLineup.New()

	lineup.commanderId = leaderId

	if screenCount then
		lineup.chessList = self:_createScreenChess(chessConfigs, screenCount, campId)

		self:_addScreenEncounters(lineup, campId)
		self:_addScreenTechnologies(lineup, campId)
	else
		lineup.chessList = self:_createFormationChess(chessConfigs, campId)
	end

	self._battleWorld:getCamp(campId):loadLineup(lineup, false)
end

function TacGMController:_createFormationChess(chessConfigs, campId)
	local formationBoard = self._battleWorld.formationBoard
	local chesses = {}

	for _, chessConfig in ipairs(chessConfigs) do
		local chess = {
			chessType = chessConfig.棋子ID,
			level = chessConfig.等级,
			gridIds = chessConfig.格子ID
		}

		chess.x, chess.y, chess.z = formationBoard:getPreviewPosition(chess.gridIds, campId)

		table.insert(chesses, chess)
	end

	return chesses
end

function TacGMController:_createScreenChess(chessTypes, count, campId)
	local columnCount = 10
	local rowCount = math.ceil(count / columnCount)
	local mapMgr = self._battleWorld.mapMgr
	local minX = mapMgr.spawnMinX
	local maxX = mapMgr.spawnMaxX
	local minZ = mapMgr.spawnMinZ
	local maxZ = mapMgr.spawnMaxZ
	local halfWidth = (maxX - minX) / 2
	local startX = mapMgr.mapCenter.x + (campId == TacBattleAssetEnum.CampId.Player and minX or minX + halfWidth)
	local cellSpacingX = halfWidth / columnCount
	local cellSpacingZ = (maxZ - minZ) / rowCount
	local chesses = {}

	for index = 1, count do
		local column = (index - 1) % columnCount
		local row = math.floor((index - 1) / columnCount)
		local chessType = chessTypes[(index - 1) % #chessTypes + 1]
		local chess = {
			level = 1,
			chessType = chessType
		}

		chess.x = startX + (column + 0.5) * cellSpacingX
		chess.y = 0
		chess.z = mapMgr.mapCenter.z + maxZ - (row + 0.5) * cellSpacingZ

		table.insert(chesses, chess)
	end

	return chesses
end

function TacGMController:_addScreenEncounters(lineup, campId)
	local pveConfig = TacPveConfig.instance
	local difficulties = TacOuterConfig.instance:getDifficultyCoList()
	local selectedGroups = {}

	for _, node in ipairs(pveConfig:getRouteNodes(difficulties[#difficulties].id)) do
		if node.levelType == TacEnum.LevelType.Encounter then
			self:_addScreenTestEncounter(lineup, campId, node, selectedGroups)
		end
	end
end

function TacGMController:_addScreenTestEncounter(lineup, campId, node, selectedGroups)
	local pveConfig = TacPveConfig.instance

	for _, poolId in ipairs(string.splitToNumber(node.levelGroup, "|")) do
		for _, event in ipairs(pveConfig.eventPools[poolId].events) do
			local config = TacOuterConfig.instance:getEventEffectConfig(event.id)

			if event.weight > 0 and not selectedGroups[config.group] then
				local bonuses = {}

				pveConfig:appendEncounterBattleData(bonuses, event.id, campId)

				for _, bonus in ipairs(bonuses) do
					if bonus.target == TacBattleAssetEnum.BridgeTarget.ChessType or bonus.target == TacBattleAssetEnum.BridgeTarget.Leader then
						table.insert(lineup.bridgeDataList, bonus)

						selectedGroups[config.group] = true
					end
				end

				if selectedGroups[config.group] then
					return
				end
			end
		end
	end
end

function TacGMController:_addScreenTechnologies(lineup, campId)
	local pveConfig = TacPveConfig.instance
	local chessIds = {}
	local maxCount = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.SelectActorMaxNum, true)

	for _, chess in ipairs(lineup.chessList) do
		local chessId = chess.chessType

		if TacBattleConfig.instance:getUnitConfig(chessId).type == TacEnum.ActorType.Actor and not tabletool.indexOf(chessIds, chessId) then
			table.insert(chessIds, chessId)

			if #chessIds == maxCount then
				break
			end
		end
	end

	local techLevels = pveConfig.technologyConfig.configList

	lineup.techLevel = techLevels[#techLevels].id

	for _, config in ipairs(TacOuterConfig.instance:getTechCoList()) do
		if pveConfig:isTechnologyAvailableForLineup(config, lineup.commanderId, chessIds) then
			pveConfig:appendTechnologyBattleData(lineup.bridgeDataList, config.id, campId)
		end
	end
end

function TacGMController:_clearPendingLineupBattle()
	if self._lineupBattleCallbackId then
		GMRpc.instance:removeCallbackById(self._lineupBattleCallbackId)

		self._lineupBattleCallbackId = nil
	end

	self._pendingLineupBattle = nil
end

function TacGMController:_requestLineupBattle(gm)
	self:_clearPendingLineupBattle()

	self._pendingLineupBattle = gm

	local req = GMModule_pb.GMRequest()

	req.commandText = string.format("act249PushRobotLineup %d %d", gm.robotType, gm.robotId)

	logNormal("sendGMRequest: " .. req.commandText)

	self._lineupBattleCallbackId = GMRpc.instance:sendMsg(req, self._onLineupBattleReply, self)
end

function TacGMController:_onLineupBattleReply(cmd, resultCode, msg)
	self._lineupBattleCallbackId = nil

	if resultCode ~= 0 or msg.result ~= 0 then
		self._pendingLineupBattle = nil
	end
end

function TacGMController:onReceiveLineupBattlePush(enemyLineupNo, maxWins)
	local pending = self._pendingLineupBattle

	self._pendingLineupBattle = nil

	if not pending then
		return
	end

	local battleWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacBattle)
	local pveWorld = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	if pveWorld or battleWorld or self._loadRunner then
		return
	end

	if not enemyLineupNo or not enemyLineupNo.boardUnits or #enemyLineupNo.boardUnits == 0 then
		GameFacade.showToastString("协议返回的敌方阵容为空")

		return
	end

	pending.enemyLineupNo = enemyLineupNo
	pending.maxWins = maxWins

	self:_loadBattle(pending)
end

function TacGMController:_buildEnemyProtocolLineup(enemyLineupNo, maxWins)
	local campId = TacBattleAssetEnum.CampId.Enemy
	local lineup = TacBattleLineup.New()

	lineup:initPlayerLineup(enemyLineupNo, campId)

	local eventEffectIds = enemyLineupNo.eventEffectIds or {}

	for _, eventId in ipairs(eventEffectIds) do
		TacPveConfig.instance:appendEncounterBattleData(lineup.bridgeDataList, eventId, campId)
	end

	if enemyLineupNo.techIds then
		for _, techId in ipairs(enemyLineupNo.techIds) do
			TacPveConfig.instance:appendTechnologyBattleData(lineup.bridgeDataList, techId, campId)
		end
	end

	TacPveConfig.instance:appendLeaderBattleData(lineup.bridgeDataList, lineup, campId, eventEffectIds)
	self:_appendEnemyPvpRuleBonus(lineup, maxWins)

	return lineup
end

function TacGMController:_appendEnemyPvpRuleBonus(lineup, maxWins)
	local winNum = maxWins or 0
	local attackPower, defensePower = TacOuterConfig.instance:getPvpRulePower(winNum, 0)

	if attackPower == 0 and defensePower == 0 then
		return
	end

	local modifiers = {}

	if attackPower ~= 0 then
		table.insert(modifiers, TacGameplayModifierInfo.New({
			attribute = TacGasAssetEnum.Attribute.ExtraDamageMultiplier,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
			value = attackPower
		}))
	end

	if defensePower ~= 0 then
		table.insert(modifiers, TacGameplayModifierInfo.New({
			attribute = TacGasAssetEnum.Attribute.DamageReduction,
			modifierType = TacGasAssetEnum.AttributeModifierType.Fixed,
			value = defensePower
		}))
	end

	local effect = TacAttributeEffectAsset.New(modifiers)
	local bridgeData = TacBattleBridgeData.New()

	bridgeData:initEffect(TacBattleAssetEnum.CampId.Enemy, TacBattleAssetEnum.BridgeTarget.ChessType, nil, effect, TacBattleEnum.BridgeApplyType.Effect)
	bridgeData:setSource(TacEnum.AttributeSourceType.PvpRule, {
		name = string.format("胜场%d", winNum)
	})
	table.insert(lineup.bridgeDataList, bridgeData)
end

TacGMController.instance = TacGMController.New()

return TacGMController
