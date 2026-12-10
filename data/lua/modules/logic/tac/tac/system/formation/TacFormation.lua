-- chunkname: @modules/logic/tac/tac/system/formation/TacFormation.lua

module("modules.logic.tac.tac.system.formation.TacFormation", package.seeall)

local TacFormation = class("TacFormation", QComponent)

function TacFormation:onInitData()
	self._formationBoard = self.world.battleWorld.formationBoard
	self.deployedChess = {}
	self._placementCandidates = {}
end

function TacFormation:onRelease()
	self._formationBoard = nil
	self.deployedChess = nil
	self._placementCandidates = nil
end

function TacFormation:makeBoardUnitAttr(gridId, actor)
	local columns = TacBattleConfig.instance.formationBoard.columnCount
	local gridIndex = gridId - 1
	local unit = TeamAutoChessModule_pb.TeamAutoChessBoardUnitAttrNO()

	unit.posXIndex = gridIndex % columns + 1
	unit.posYIndex = math.floor(gridIndex / columns) + 1

	local checkAttrs = TacOuterConfig.instance.boardUnitCheckAttrMap

	for _, attributeId in ipairs(actor.attr:getAttributeIds()) do
		if checkAttrs[attributeId] then
			local attr = TeamAutoChessModule_pb.TeamAutoChessAttrNO()

			attr.attrId = attributeId
			attr.value = math.floor(actor.attr:getValue(attributeId) * 1000 + 0.5)

			table.insert(unit.attrs, attr)
		end
	end

	return unit
end

function TacFormation:canSwapChess(chess, targetChess)
	local config = TacBattleConfig.instance:getUnitConfig(chess.chessId)
	local targetConfig = TacBattleConfig.instance:getUnitConfig(targetChess.chessId)

	return config.gridX == targetConfig.gridX and config.gridY == targetConfig.gridY
end

function TacFormation:swapChess(chess, targetChess)
	local gridIds = chess.gridIds

	self:moveChess(chess, targetChess.gridIds)
	self:moveChess(targetChess, gridIds)
end

function TacFormation:getPlacementGridIds(chess, screenPosition, canPlaceEmpty)
	local gridId, campId = self._formationBoard:screenToGridId(screenPosition)

	if not gridId or campId ~= TacBattleAssetEnum.CampId.Player then
		return
	end

	local targetChess = self:getChessAtGrid(gridId)

	if targetChess and targetChess ~= chess then
		if self:canSwapChess(chess, targetChess) then
			return targetChess.gridIds, targetChess
		end

		return
	end

	if canPlaceEmpty == false then
		return
	end

	local config = TacBattleConfig.instance:getUnitConfig(chess.chessId)
	local candidates = self._placementCandidates

	tabletool.clear(candidates)

	for _, gridIds in ipairs(self._formationBoard:getGridGroups(config.gridX, config.gridY)) do
		if tabletool.indexOf(gridIds, gridId) and self:canPlaceChess(chess, gridIds) then
			table.insert(candidates, gridIds)
		end
	end

	return self._formationBoard:getNearestGridIds(screenPosition, candidates)
end

function TacFormation:canPlaceChess(chess, gridIds)
	for _, gridId in ipairs(gridIds) do
		local occupant = self:getChessAtGrid(gridId)

		if occupant and occupant ~= chess then
			return false
		end
	end

	return true
end

function TacFormation:getAvailableGridIds(chess, canPlaceEmpty)
	local availableGridIds = {}

	if canPlaceEmpty ~= false then
		local config = TacBattleConfig.instance:getUnitConfig(chess.chessId)

		for _, gridIds in ipairs(self._formationBoard:getGridGroups(config.gridX, config.gridY)) do
			if self:canPlaceChess(chess, gridIds) then
				for _, gridId in ipairs(gridIds) do
					availableGridIds[gridId] = true
				end
			end
		end
	end

	for _, targetChess in ipairs(self.deployedChess) do
		if targetChess ~= chess and self:canSwapChess(chess, targetChess) then
			for _, gridId in ipairs(targetChess.gridIds) do
				availableGridIds[gridId] = true
			end
		end
	end

	return availableGridIds
end

function TacFormation:getChessAtGrid(gridId)
	for _, chess in ipairs(self.deployedChess) do
		for _, occupiedId in ipairs(chess.gridIds) do
			if occupiedId == gridId then
				return chess
			end
		end
	end
end

return TacFormation
