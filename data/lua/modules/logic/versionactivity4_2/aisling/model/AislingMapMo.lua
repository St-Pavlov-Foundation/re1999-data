-- chunkname: @modules/logic/versionactivity4_2/aisling/model/AislingMapMo.lua

module("modules.logic.versionactivity4_2.aisling.model.AislingMapMo", package.seeall)

local AislingMapMo = class("AislingMapMo")

function AislingMapMo:ctor(cols, rows)
	self._cols = cols or 0
	self._rows = rows or 0
	self._nodeGrid = {}
	self._ghostSpawnList = {}
	self._entryX = nil
	self._entryY = nil
	self._exitX = nil
	self._exitY = nil

	for x = 0, self._cols - 1 do
		self._nodeGrid[x] = {}

		for y = 0, self._rows - 1 do
			self._nodeGrid[x][y] = AislingEnum.MapNodeType.Passage
		end
	end
end

function AislingMapMo:getCols()
	return self._cols
end

function AislingMapMo:getRows()
	return self._rows
end

function AislingMapMo:isInBounds(x, y)
	return x ~= nil and y ~= nil and x >= 0 and y >= 0 and x < self._cols and y < self._rows
end

function AislingMapMo:getNode(x, y)
	if not self:isInBounds(x, y) then
		return nil
	end

	return self._nodeGrid[x][y]
end

function AislingMapMo:setNode(x, y, nodeType)
	if not self:isInBounds(x, y) then
		return
	end

	self._nodeGrid[x][y] = nodeType
end

function AislingMapMo:isWalkable(x, y)
	local nodeType = self:getNode(x, y)

	return nodeType ~= nil and nodeType ~= AislingEnum.MapNodeType.Wall
end

function AislingMapMo:setEntryCell(x, y)
	self._entryX = x
	self._entryY = y
end

function AislingMapMo:getEntryCell()
	return self._entryX, self._entryY
end

function AislingMapMo:setExitCell(x, y)
	self._exitX = x
	self._exitY = y
end

function AislingMapMo:getExitCell()
	return self._exitX, self._exitY
end

function AislingMapMo:addGhostSpawn(spawn)
	table.insert(self._ghostSpawnList, spawn)
end

function AislingMapMo:getGhostSpawnList()
	return self._ghostSpawnList
end

return AislingMapMo
