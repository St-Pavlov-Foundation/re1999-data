-- chunkname: @modules/logic/tac/pve/system/formation/TacPveFormation.lua

module("modules.logic.tac.pve.system.formation.TacPveFormation", package.seeall)

local TacPveFormation = class("TacPveFormation", TacFormation)

function TacPveFormation:onInitData(chessIds, freeRecruitCount)
	TacPveFormation.super.onInitData(self)

	self.chessIds = tabletool.copy(chessIds)
	self._guideRecruitGuideId = 42201
	self._guideMergeStepId = 28
	self.recruitWeights = nil
	self.baseRecruitCost = string.splitToNumber(TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PveRecruitCost), "#")[2]
	self.recruitCost = self.baseRecruitCost
	self.freeRecruitCount = freeRecruitCount
	self.sellBonusByLevel = {}
	self.slots = {}

	for index = 1, TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PveRecruitSlotCount, true) do
		self.slots[index] = {}
	end

	self._nextChessUid = 0
end

function TacPveFormation:onInitialize()
	local units = self.world.pveHandler.units

	if units then
		self:_initUnits(units)
	end

	for _, chess in ipairs(self.deployedChess) do
		self.world.actorSystem:updateChessActors(chess)
	end
end

function TacPveFormation:onRelease()
	self.chessIds = nil
	self.recruitWeights = nil
	self.slots = nil

	TacPveFormation.super.onRelease(self)
end

function TacPveFormation:_initUnits(units)
	local formationBoard = self.world.battleWorld.formationBoard

	for _, unit in ipairs(units.boardUnits) do
		local chess = self:createChess(unit.troopId, unit.star)
		local config = TacBattleConfig.instance:getUnitConfig(unit.troopId)

		chess.gridIds = formationBoard:getGridIds(unit.posXIndex, unit.posYIndex, config.gridX, config.gridY)

		table.insert(self.deployedChess, chess)
	end

	for index, unit in ipairs(units.inventoryUnits) do
		self.slots[index].chess = self:createChess(unit.troopId, unit.star)
	end
end

function TacPveFormation:getRecruitCost()
	return self.freeRecruitCount > 0 and 0 or self.recruitCost
end

function TacPveFormation:addFreeRecruitCount(count)
	self.freeRecruitCount = self.freeRecruitCount + count

	self.world:dispatchEvent(TacPveEvent.OnFreeRecruitCountChange_TacPve)
end

function TacPveFormation:hasRecruitSpace()
	if #self.chessIds == 0 then
		return false
	end

	if self:getEmptySlotIndex() then
		return true
	end

	if not self:canDeployChess() then
		return false
	end

	for _, chessId in ipairs(self.chessIds) do
		if not self:_getDeployGridIds(chessId) then
			return false
		end
	end

	return true
end

function TacPveFormation:canRecruitChess()
	return self:hasRecruitSpace() and self.world.currency:hasEnoughGold(self:getRecruitCost())
end

function TacPveFormation:recruitChess()
	if not self:canRecruitChess() then
		return
	end

	local chessId = self:_getRecruitChessId()
	local slotIndex, gridIds = self:getChessPlacement(chessId)

	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.Recruit)

	local chess = self:createChess(chessId)

	if slotIndex then
		self.slots[slotIndex].chess = chess
	else
		self:addDeployedChess(chess, gridIds)
	end

	local costToken = 0

	if self.freeRecruitCount > 0 then
		self:addFreeRecruitCount(-1)
	else
		costToken = self.recruitCost

		self.world.currency:changeGold(-costToken)
	end

	if slotIndex then
		self.world:dispatchEvent(TacPveEvent.OnRecruitChange_TacPve)
	else
		self.world:dispatchEvent(TacPveEvent.OnFormationChange_TacPve)
	end

	self.world.behaviorMgr:dispatchEvent(TacPveTriggerEnum.Event.OnRecruitChess, chess.chessId)
	self.world.rpc:endOperation()
	TacStatHelper.instance:sendPveRecruit(chess, costToken)

	return chess, slotIndex
end

function TacPveFormation:_getDeployGridIds(chessId, extraCapacity)
	if not self:canDeployChess(extraCapacity) then
		return
	end

	local unitConfig = TacBattleConfig.instance:getUnitConfig(chessId)

	for _, gridIds in ipairs(self.world.battleWorld.formationBoard:getGridGroups(unitConfig.gridX, unitConfig.gridY)) do
		if self:canPlaceChess(nil, gridIds) then
			return gridIds
		end
	end
end

function TacPveFormation:getChessPlacement(chessId, extraCapacity)
	local slotIndex = self:getEmptySlotIndex()

	if slotIndex then
		return slotIndex
	end

	return nil, self:_getDeployGridIds(chessId, extraCapacity)
end

function TacPveFormation:drawRandomActorChessId()
	local selected
	local count = 0

	for _, chessId in ipairs(self.chessIds) do
		if TacBattleConfig.instance:getUnitConfig(chessId).type == TacEnum.ActorType.Actor then
			count = count + 1

			if math.random(count) == 1 then
				selected = chessId
			end
		end
	end

	return selected
end

function TacPveFormation:addRewardChess(chessId, level)
	local slotIndex, gridIds = self:getChessPlacement(chessId)

	if not slotIndex and not gridIds then
		local sellLevel = self:getChessLevel(chessId, level)

		self.world.currency:changeGold(TacPveConfig.instance.baseSellPrices[sellLevel])

		return
	end

	local chess = self:createChess(chessId, level)

	if slotIndex then
		self.slots[slotIndex].chess = chess

		self.world:dispatchEvent(TacPveEvent.OnRecruitChange_TacPve)
	else
		self:addDeployedChess(chess, gridIds)
		self.world:dispatchEvent(TacPveEvent.OnFormationChange_TacPve)
	end
end

function TacPveFormation:_getRecruitChessId()
	local guideChessId = self:_getGuideRecruitChessId()

	if guideChessId then
		return guideChessId
	end

	return self:_randomRecruitChessId()
end

function TacPveFormation:_getGuideRecruitChessId()
	if GuideController.instance:isForbidGuides() then
		return nil
	end

	local guideMO = GuideModel.instance:getById(self._guideRecruitGuideId)

	if not guideMO or guideMO.currStepId <= 0 or guideMO.currStepId > self._guideMergeStepId then
		return nil
	end

	if #self.deployedChess > 0 then
		return nil
	end

	local occupiedCount = 0

	for _, slot in ipairs(self.slots) do
		if slot.chess then
			occupiedCount = occupiedCount + 1
		end
	end

	if occupiedCount == 0 then
		return self.chessIds[1]
	end

	local firstChess = self.slots[1] and self.slots[1].chess

	if occupiedCount == 1 and firstChess and firstChess.level == 1 and self:canUpgradeChess(firstChess) then
		return firstChess.chessId
	end

	return nil
end

function TacPveFormation:_randomRecruitChessId()
	if not self.recruitWeights then
		return self.chessIds[math.random(#self.chessIds)]
	end

	local totalWeight = 0

	for _, weight in ipairs(self.recruitWeights) do
		totalWeight = totalWeight + weight
	end

	local value = math.random() * totalWeight

	for index = 1, #self.chessIds - 1 do
		local weight = self.recruitWeights[index]

		if value < weight then
			return self.chessIds[index]
		end

		value = value - weight
	end

	return self.chessIds[#self.chessIds]
end

function TacPveFormation:createChess(chessId, level)
	local chess = TacPveChessData.New()

	self._nextChessUid = self._nextChessUid + 1
	chess.uid = self._nextChessUid
	chess.chessId = chessId
	chess.level = self:getChessLevel(chessId, level or 1)

	return chess
end

function TacPveFormation:swapSlotChess(fromIndex, toIndex)
	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.Formation)

	local fromSlot, toSlot = self.slots[fromIndex], self.slots[toIndex]

	fromSlot.chess, toSlot.chess = toSlot.chess, fromSlot.chess

	self.world:dispatchEvent(TacPveEvent.OnRecruitChange_TacPve)
	self.world.rpc:endOperation()
end

function TacPveFormation:canSellChess(chess)
	return chess ~= nil and chess.chessId ~= TacBattleAssetEnum.ChessType.HeroCommander
end

function TacPveFormation:getSellPrice(level)
	return TacPveConfig.instance.baseSellPrices[level] + (self.sellBonusByLevel[level] or 0)
end

function TacPveFormation:_sellChess(chess)
	self.world.actorSystem:destroyChessActors(chess.uid)
	self.world.currency:changeGold(self:getSellPrice(chess.level))
	self.world:dispatchEvent(TacPveEvent.OnChessSell_TacPve, chess)
end

function TacPveFormation:sellSlotChess(slotIndex)
	local slot = self.slots[slotIndex]
	local chess = slot and slot.chess

	if not self:canSellChess(chess) then
		return false
	end

	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.Sell)

	slot.chess = nil

	self:_sellChess(chess)
	self.world:dispatchEvent(TacPveEvent.OnRecruitChange_TacPve)
	self.world.rpc:endOperation()

	return true
end

function TacPveFormation:getEmptySlotIndex()
	for index, slot in ipairs(self.slots) do
		if not slot.chess then
			return index
		end
	end
end

function TacPveFormation:canDeployChess(extraCapacity)
	return #self.deployedChess < self.world.chessCapacity:getCapacity() + (extraCapacity or 0)
end

function TacPveFormation:deployChess(slotIndex, gridIds, targetChess)
	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.Formation)

	local chess = self.slots[slotIndex].chess

	if targetChess then
		self:_removeDeployedChess(targetChess)
	end

	self.slots[slotIndex].chess = targetChess

	self:addDeployedChess(chess, gridIds)
	self.world:dispatchEvent(TacPveEvent.OnRecruitChange_TacPve)

	if not targetChess then
		self.world:dispatchEvent(TacPveEvent.OnFormationChange_TacPve)
	end

	self.world.rpc:endOperation()
	TacController.instance:dispatchEvent(TacOuterEvent.OnPveChessDeployed)
end

function TacPveFormation:addDeployedChess(chess, gridIds)
	chess.gridIds = gridIds

	table.insert(self.deployedChess, chess)
	self.world.actorSystem:updateChessActors(chess)
end

function TacPveFormation:moveChess(chess, gridIds)
	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.Formation)

	chess.gridIds = gridIds

	self.world.actorSystem:updateChessActors(chess)
	self.world.rpc:endOperation()
end

function TacPveFormation:swapChess(chess, targetChess)
	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.Formation)
	TacPveFormation.super.swapChess(self, chess, targetChess)
	self.world.rpc:endOperation()
end

function TacPveFormation:returnChess(chess, slotIndex)
	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.Formation)
	self:_removeDeployedChess(chess)

	self.slots[slotIndex].chess = chess

	self.world:dispatchEvent(TacPveEvent.OnRecruitChange_TacPve)
	self.world:dispatchEvent(TacPveEvent.OnFormationChange_TacPve)
	self.world.rpc:endOperation()
end

function TacPveFormation:canMergeChess(chess, targetChess)
	if not targetChess or chess == targetChess or chess.level ~= targetChess.level then
		return false
	end

	return chess.chessId == targetChess.chessId and self:canUpgradeChess(chess)
end

function TacPveFormation:mergeChess(chess, targetChess)
	if not self:canMergeChess(chess, targetChess) then
		return
	end

	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.Merge)

	local sourceDeployed = #chess.gridIds > 0
	local targetDeployed = #targetChess.gridIds > 0

	if sourceDeployed then
		self:_removeDeployedChess(chess)
	else
		for _, slot in ipairs(self.slots) do
			if slot.chess == chess then
				slot.chess = nil

				break
			end
		end
	end

	self.world.actorSystem:destroyChessActors(chess.uid)
	self:upgradeChess(targetChess)
	self.world:dispatchEvent(TacPveEvent.OnChessMerge_TacPve, targetChess)

	if targetDeployed then
		self.world.actorSystem:playMergeAnimation(targetChess.uid)
	end

	if not sourceDeployed or not targetDeployed then
		self.world:dispatchEvent(TacPveEvent.OnRecruitChange_TacPve, targetChess)
	end

	if sourceDeployed then
		self.world:dispatchEvent(TacPveEvent.OnFormationChange_TacPve)
	end

	self.world.rpc:endOperation()
	TacController.instance:dispatchEvent(TacOuterEvent.OnPveChessMerged)

	if targetDeployed then
		TacController.instance:dispatchEvent(TacOuterEvent.OnPveChessDeployed)
	end
end

function TacPveFormation:canUpgradeChess(chess)
	local nextLevel = chess.level + 1

	return self:getChessLevel(chess.chessId, nextLevel) > chess.level and TacOuterConfig.instance:getActorOffsetConfig(chess.chessId, nextLevel) ~= nil
end

function TacPveFormation:upgradeChess(chess)
	if not self:canUpgradeChess(chess) then
		return
	end

	local level = chess.level + 1

	self:setChessLevel(chess, level)
	self.world.behaviorMgr:dispatchEvent(TacPveTriggerEnum.Event.OnChessLevelUp, chess.chessId, level)
end

function TacPveFormation:getChessLevel(chessId, level)
	local config = TacPveConfig.instance

	level = math.min(level, config.chessMaxLevel, TacOuterConfig.instance:getActorMaxLevel(chessId))

	if self.world.leaderSkill20005:isStarChess(chessId) then
		if level == config.chessMaxLevel and TacOuterConfig.instance:getActorOffsetConfig(chessId, level + 1) then
			level = level + 1
		end

		return math.min(level, config.specialtyChessMaxLevel)
	end

	return level
end

function TacPveFormation:setChessLevel(chess, level)
	level = self:getChessLevel(chess.chessId, level)

	if chess.level == level then
		return
	end

	chess.level = level

	self.world.actorSystem:rebuildChessActors(chess)
end

function TacPveFormation:convertAllChessToRandom()
	for _, chess in ipairs(self.deployedChess) do
		local chessId = self:_randomConvertChessId(chess, true)

		if chessId and chessId ~= chess.chessId then
			chess.chessId = chessId
			chess.level = self:getChessLevel(chessId, chess.level)

			self.world.actorSystem:rebuildChessActors(chess)
		end
	end

	for _, slot in ipairs(self.slots) do
		if slot.chess then
			local chess = slot.chess
			local chessId = self:_randomConvertChessId(chess, false)

			if chessId and chessId ~= chess.chessId then
				chess.chessId = chessId
				chess.level = self:getChessLevel(chessId, chess.level)

				self.world.actorSystem:rebuildChessActors(chess)
			end
		end
	end

	self.world:dispatchEvent(TacPveEvent.OnRecruitChange_TacPve)
	self.world:dispatchEvent(TacPveEvent.OnFormationChange_TacPve)
end

function TacPveFormation:_randomConvertChessId(chess, isDeployed)
	local chessConfig = TacBattleConfig.instance:getUnitConfig(chess.chessId)

	if chessConfig.type ~= TacEnum.ActorType.Actor then
		return
	end

	local candidates = {}

	for _, chessId in ipairs(self.chessIds) do
		local unitConfig = TacBattleConfig.instance:getUnitConfig(chessId)
		local level = self:getChessLevel(chessId, chess.level)

		if unitConfig.type == TacEnum.ActorType.Actor and (not isDeployed or unitConfig.gridX == chessConfig.gridX and unitConfig.gridY == chessConfig.gridY) and TacOuterConfig.instance:getActorOffsetConfig(chessId, level) ~= nil then
			table.insert(candidates, chessId)
		end
	end

	if #candidates > 0 then
		return candidates[math.random(#candidates)]
	end
end

function TacPveFormation:upgradeRandomChess(count)
	local candidates = {}

	for _, chess in ipairs(self.deployedChess) do
		if self:canUpgradeChess(chess) then
			table.insert(candidates, chess)
		end
	end

	for _, slot in ipairs(self.slots) do
		if slot.chess and self:canUpgradeChess(slot.chess) then
			table.insert(candidates, slot.chess)
		end
	end

	if #candidates == 0 then
		return
	end

	for index = 1, math.min(count, #candidates) do
		self:upgradeChess(table.remove(candidates, math.random(#candidates)))
	end

	self.world:dispatchEvent(TacPveEvent.OnRecruitChange_TacPve)
	self.world:dispatchEvent(TacPveEvent.OnFormationChange_TacPve)
end

function TacPveFormation:sellDeployedChess(chess)
	if not self:canSellChess(chess) then
		return false
	end

	self.world.rpc:beginOperation(TacEnum.PrepareOperationType.Sell)
	self:_removeDeployedChess(chess)
	self:_sellChess(chess)
	self.world:dispatchEvent(TacPveEvent.OnFormationChange_TacPve)
	self.world.rpc:endOperation()

	return true
end

function TacPveFormation:_removeDeployedChess(chess)
	table.remove(self.deployedChess, tabletool.indexOf(self.deployedChess, chess))

	chess.gridIds = {}

	self.world.actorSystem:updateChessActors(chess)
end

function TacPveFormation:getPlacementGridIds(chess, screenPosition)
	return TacPveFormation.super.getPlacementGridIds(self, chess, screenPosition, #chess.gridIds > 0 or self:canDeployChess())
end

function TacPveFormation:getAvailableGridIds(chess)
	return TacPveFormation.super.getAvailableGridIds(self, chess, #chess.gridIds > 0 or self:canDeployChess())
end

return TacPveFormation
