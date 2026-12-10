-- chunkname: @modules/logic/tac/battle/system/bridge/TacBattleBridgeTarget.lua

module("modules.logic.tac.battle.system.bridge.TacBattleBridgeTarget", package.seeall)

local TacBattleBridgeTarget = class("TacBattleBridgeTarget", QComponent)

function TacBattleBridgeTarget:getActors(campId, target, chessType)
	local targets = {}

	for _, actor in ipairs(self.world.actorMgr:getCharacterList()) do
		if self:matchesActor(actor, campId, target, chessType) then
			table.insert(targets, actor)
		end
	end

	return targets
end

function TacBattleBridgeTarget:matchesActor(actor, campId, target, chessType)
	if target == TacBattleAssetEnum.BridgeTarget.Leader then
		return false
	end

	local data = actor.data

	if campId and campId ~= data.campId then
		return false
	end

	if target == TacBattleAssetEnum.BridgeTarget.ChessType then
		return not chessType or chessType == 0 or chessType == data.chessType
	end

	local gridIds = data.chessData.gridIds

	return gridIds ~= nil and self:_isInTargetColumn(gridIds, data.campId, target)
end

function TacBattleBridgeTarget:_isInTargetColumn(gridIds, campId, target)
	local columnCount = TacBattleConfig.instance.formationBoard.columnCount
	local column = target == TacBattleAssetEnum.BridgeTarget.FirstColumn and columnCount - 1 or 0

	if campId == TacBattleAssetEnum.CampId.Enemy then
		column = columnCount - 1 - column
	end

	for _, gridId in ipairs(gridIds) do
		if (gridId - 1) % columnCount == column then
			return true
		end
	end

	return false
end

return TacBattleBridgeTarget
