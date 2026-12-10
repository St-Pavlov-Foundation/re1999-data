-- chunkname: @modules/logic/versionactivity4_2/aisling/helper/AislingHelper.lua

module("modules.logic.versionactivity4_2.aisling.helper.AislingHelper", package.seeall)

local AislingHelper = _M

function AislingHelper.parseMapSize(mapSize)
	local cols, rows = string.match(mapSize or "", "(%d+)" .. AislingEnum.MapSizeSplit .. "(%d+)")

	return tonumber(cols) or 0, tonumber(rows) or 0
end

function AislingHelper.splitString(text, split)
	local result = {}

	if string.nilorempty(text) or string.nilorempty(split) then
		return result
	end

	local startIndex = 1

	while true do
		local beginIndex, endIndex = string.find(text, split, startIndex, true)

		if not beginIndex then
			table.insert(result, string.sub(text, startIndex))

			break
		end

		table.insert(result, string.sub(text, startIndex, beginIndex - 1))

		startIndex = endIndex + 1
	end

	return result
end

function AislingHelper.parseMapData(mapData)
	local cellList = {}

	if string.nilorempty(mapData) then
		return cellList
	end

	for _, entityText in ipairs(AislingHelper.splitString(mapData, AislingEnum.MapDataEntitySplit)) do
		local cell = AislingHelper._parseCellEntity(entityText, AislingEnum.MapDataEntitySplit)

		if cell then
			table.insert(cellList, {
				x = cell.x,
				y = cell.y,
				nodeType = tonumber(cell.values[AislingEnum.MapDataField.NodeType])
			})
		end
	end

	return cellList
end

function AislingHelper.parseEnemyData(enemyData)
	local spawnList = {}

	if string.nilorempty(enemyData) then
		return spawnList
	end

	for _, entityText in ipairs(AislingHelper.splitString(enemyData, AislingEnum.EnemyDataEntitySplit)) do
		local cell = AislingHelper._parseCellEntity(entityText, AislingEnum.EnemyDataEntitySplit)

		if cell then
			table.insert(spawnList, {
				x = cell.x,
				y = cell.y,
				ghostId = tonumber(cell.values[AislingEnum.EnemyDataField.GhostId])
			})
		end
	end

	return spawnList
end

function AislingHelper._parseCellEntity(entityText, entitySplit)
	if string.nilorempty(entityText) then
		return nil
	end

	local fieldList = AislingHelper.splitString(entityText, AislingEnum.MapDataFieldSplit)
	local col = tonumber(fieldList[AislingEnum.MapDataField.X])
	local row = tonumber(fieldList[AislingEnum.MapDataField.Y])

	if not col or not row then
		logWarn(string.format("[AislingHelper] %s 配置格式错误:%s", tostring(entitySplit), entityText))

		return nil
	end

	return {
		x = col - AislingEnum.ConfigCellIndexOffset,
		y = row - AislingEnum.ConfigCellIndexOffset,
		values = fieldList
	}
end

function AislingHelper.getStepSeconds(levelCo, isGhost)
	if not levelCo then
		return 0
	end

	local stepValue = isGhost and levelCo.ghostStepSeconds or levelCo.playerStepSeconds

	return AislingHelper.getMilliSeconds(stepValue)
end

function AislingHelper.getMilliSeconds(milliSeconds)
	return (tonumber(milliSeconds) or 0) * AislingEnum.StepSecondsUnit
end

function AislingHelper.getDirectionOffset(direction)
	local offset = direction and AislingEnum.DirectionOffset[direction]

	if not offset then
		return 0, 0
	end

	return offset.x, offset.y
end

function AislingHelper.getNextCell(x, y, direction, mapMo)
	local dx, dy = AislingHelper.getDirectionOffset(direction)

	if dx == 0 and dy == 0 or x == nil or y == nil then
		return nil, nil
	end

	local nx, ny = x + dx, y + dy

	if not mapMo then
		return nx, ny
	end

	if dy ~= 0 then
		if ny < 0 or ny >= mapMo:getRows() then
			return nil, nil
		end
	elseif mapMo:getCols() > 0 then
		nx = nx % mapMo:getCols()
	end

	return nx, ny
end

function AislingHelper.getGridDistance(x1, y1, x2, y2)
	return math.abs(x1 - x2) + math.abs(y1 - y2)
end

function AislingHelper.clampCellX(x, mapMo)
	local cols = mapMo and mapMo:getCols() or 0

	if cols <= 0 then
		return x
	end

	if x < 0 then
		return 0
	end

	if x > cols - 1 then
		return cols - 1
	end

	return x
end

function AislingHelper.clampCellY(y, mapMo)
	local rows = mapMo and mapMo:getRows() or 0

	if rows <= 0 then
		return y
	end

	if y < 0 then
		return 0
	end

	if y > rows - 1 then
		return rows - 1
	end

	return y
end

return AislingHelper
