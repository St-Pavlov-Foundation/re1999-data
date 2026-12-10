-- chunkname: @modules/logic/tac/battle/system/TacBattleLineup.lua

module("modules.logic.tac.battle.system.TacBattleLineup", package.seeall)

local TacBattleLineup = class("TacBattleLineup")

function TacBattleLineup:ctor()
	self.commanderId = nil
	self.displayUnitId = nil
	self.techLevel = 1
	self.battlefieldLevel = 1
	self.chessList = {}
	self.bridgeDataList = {}
	self.talents = {}
end

function TacBattleLineup:initPlayerLineup(lineup, campId)
	self.commanderId = lineup.commanderId
	self.techLevel = lineup.techLevel or 1
	self.battlefieldLevel = lineup.battlefieldLevel or 1

	self:setTalents(lineup.talents)

	local columns = TacBattleConfig.instance.formationBoard.columnCount

	for _, unit in ipairs(lineup.boardUnits) do
		local config = TacBattleConfig.instance:getUnitConfig(unit.troopId)
		local column = unit.posXIndex

		if campId == TacBattleAssetEnum.CampId.Enemy then
			column = columns - column - config.gridX + 2
		end

		local gridIds = {}

		for y = unit.posYIndex, unit.posYIndex + config.gridY - 1 do
			for x = column, column + config.gridX - 1 do
				table.insert(gridIds, (y - 1) * columns + x)
			end
		end

		table.insert(self.chessList, {
			chessType = unit.troopId,
			level = unit.star,
			gridIds = gridIds
		})
	end
end

function TacBattleLineup:setTalents(talents)
	self.talents = {}

	for _, talent in ipairs(talents) do
		local data = {
			troopId = talent.troopId,
			slots = {}
		}

		for _, slot in ipairs(talent.slots) do
			table.insert(data.slots, {
				slotIndex = slot.slotIndex,
				talentType = slot.talentType,
				value = slot.value
			})
		end

		table.insert(self.talents, data)
	end
end

function TacBattleLineup:initBattleLevel(config)
	self.displayUnitId = config.displayUnitId

	for _, chess in ipairs(config.chess) do
		local level = chess.level

		if level == nil then
			level = TacBattleConfig.instance:getUnitConfig(chess.id).level or 1
		end

		table.insert(self.chessList, {
			chessType = chess.id,
			level = level,
			gridIds = tabletool.copy(chess.gridId),
			attr = tabletool.copy(chess.attr)
		})
	end
end

function TacBattleLineup:makeBoardUnits(campId)
	local units = {}
	local columns = TacBattleConfig.instance.formationBoard.columnCount

	for _, chess in ipairs(self.chessList) do
		local config = TacBattleConfig.instance:getUnitConfig(chess.chessType)
		local gridIndex = chess.gridIds[1] - 1
		local column = gridIndex % columns + 1

		if campId == TacBattleAssetEnum.CampId.Enemy then
			column = columns - column - config.gridX + 2
		end

		table.insert(units, {
			troopId = chess.chessType,
			star = chess.level,
			posXIndex = column,
			posYIndex = math.floor(gridIndex / columns) + 1,
			width = config.gridX,
			height = config.gridY
		})
	end

	return units
end

return TacBattleLineup
