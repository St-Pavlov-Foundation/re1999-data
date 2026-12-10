-- chunkname: @modules/logic/versionactivity4_2/ngqz/model/NgqzBlockMo.lua

module("modules.logic.versionactivity4_2.ngqz.model.NgqzBlockMo", package.seeall)

local NgqzBlockMo = pureTable("NgqzBlockMo")

function NgqzBlockMo:init(gameId, groupCo)
	self.blockId = groupCo.blockId
	self.pos = {
		x = 0,
		y = 0
	}

	local pos = NgqzConfig.instance:getBlockGroupPos(gameId, self.blockId)

	self:setPos(pos and pos[1] or 0, pos and pos[2] or 0)

	self.lock = tonumber(groupCo.lock) or 0
	self.elements = {}
	self._elementByLocalPos = {}

	local subCells = NgqzConfig.instance:getBlockSubCells(gameId, self.blockId) or {}

	for _, cell in ipairs(subCells) do
		local elementType = NgqzConfig.instance:getElementType(cell.typeId)

		if cell.typeId and cell.typeId ~= 0 and elementType ~= NgqzEnum.ElementType.Start then
			self:addElement({
				id = cell.id,
				type = elementType,
				typeId = cell.typeId,
				pos = {
					x = cell.pos[1],
					y = cell.pos[2]
				}
			})
		end
	end
end

function NgqzBlockMo:setPos(x, y)
	self.pos.x = x
	self.pos.y = y
end

function NgqzBlockMo:addElement(element)
	table.insert(self.elements, element)

	self._elementByLocalPos[element.pos.x .. "," .. element.pos.y] = element
end

function NgqzBlockMo:removeElementById(elementId)
	for i, elem in ipairs(self.elements) do
		if elem.id == elementId then
			table.remove(self.elements, i)

			self._elementByLocalPos[elem.pos.x .. "," .. elem.pos.y] = nil

			return elem
		end
	end

	return nil
end

function NgqzBlockMo:getElementAtLocalPos(localX, localY)
	return self._elementByLocalPos[localX .. "," .. localY]
end

function NgqzBlockMo:getElementsOfType(elementType)
	local result = {}

	for _, element in ipairs(self.elements) do
		if element.type == elementType then
			table.insert(result, element)
		end
	end

	return result
end

function NgqzBlockMo:hasElementOfType(elementType)
	for _, element in ipairs(self.elements) do
		if element.type == elementType then
			return true
		end
	end

	return false
end

return NgqzBlockMo
