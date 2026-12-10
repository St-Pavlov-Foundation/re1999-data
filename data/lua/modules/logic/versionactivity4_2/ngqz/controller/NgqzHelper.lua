-- chunkname: @modules/logic/versionactivity4_2/ngqz/controller/NgqzHelper.lua

module("modules.logic.versionactivity4_2.ngqz.controller.NgqzHelper", package.seeall)

local NgqzHelper = _M

function NgqzHelper.getDirectionOffset(direction)
	local offset = NgqzEnum.DirectionOffset[direction]

	if offset then
		return offset.x, offset.y
	end

	return 0, 0
end

function NgqzHelper.getCellPixelSize(boardSize)
	local boardPixel = NgqzEnum.BoardPixelSize
	local cellW = boardSize.x > 0 and boardPixel.x / boardSize.x or 0
	local cellH = boardSize.y > 0 and boardPixel.y / boardSize.y or 0

	return cellW, cellH
end

function NgqzHelper.getUnitScale(boardSize)
	local baseSize = NgqzEnum.UnitBaseBoardSize
	local scaleX = boardSize.x > 0 and baseSize.x / boardSize.x or 1
	local scaleY = boardSize.y > 0 and baseSize.y / boardSize.y or 1

	return scaleX, scaleY
end

function NgqzHelper.smallCellToPixelPos(smallX, smallY, boardSize)
	local smallSize = NgqzEnum.SmallGridSize
	local cellW, cellH = NgqzHelper.getCellPixelSize(boardSize)
	local smallPxX = cellW / smallSize
	local smallPxY = cellH / smallSize
	local halfBoardX = boardSize.x * cellW / 2
	local halfBoardY = boardSize.y * cellH / 2
	local x = smallPxX * (smallX - 1) + smallPxX / 2 - halfBoardX
	local y = halfBoardY - (smallPxY * (smallY - 1) + smallPxY / 2)

	return x, y
end

function NgqzHelper.gridToPixelPos(gridX, gridY, boardSize)
	local cellW, cellH = NgqzHelper.getCellPixelSize(boardSize)
	local halfBoardX = boardSize.x * cellW / 2
	local halfBoardY = boardSize.y * cellH / 2
	local x = cellW * (gridX - 1) + cellW / 2 - halfBoardX
	local y = halfBoardY - (cellH * (gridY - 1) + cellH / 2)

	return x, y
end

function NgqzHelper.getLargeCellCoord(smallX, smallY)
	local smallSize = NgqzEnum.SmallGridSize

	return math.floor((smallX - 1) / smallSize) + 1, math.floor((smallY - 1) / smallSize) + 1
end

function NgqzHelper.getLocalSmallCoord(smallX, smallY)
	local smallSize = NgqzEnum.SmallGridSize

	return (smallX - 1) % smallSize + 1, (smallY - 1) % smallSize + 1
end

function NgqzHelper.getBlockLocalPixelOffset(localSX, localSY, boardSize)
	local cellW, cellH = NgqzHelper.getCellPixelSize(boardSize)
	local smallPxX = cellW / NgqzEnum.SmallGridSize
	local smallPxY = cellH / NgqzEnum.SmallGridSize
	local halfW = cellW / 2
	local halfH = cellH / 2

	return smallPxX * (localSX - 1) + smallPxX / 2 - halfW, halfH - (smallPxY * (localSY - 1) + smallPxY / 2)
end

function NgqzHelper.getAbsSmallPos(largeX, largeY, localX, localY)
	local smallSize = NgqzEnum.SmallGridSize

	return (largeX - 1) * smallSize + localX, (largeY - 1) * smallSize + localY
end

function NgqzHelper.isSmallCellAdjacent(x1, y1, x2, y2)
	return math.abs(x1 - x2) + math.abs(y1 - y2) == 1
end

function NgqzHelper.showRejectToast(failReason)
	if failReason == NgqzEnum.MoveCheckType.Lock then
		GameFacade.showToast(ToastEnum.NgqzLockBoard)
	elseif failReason == NgqzEnum.MoveCheckType.Exit then
		GameFacade.showToast(ToastEnum.NgqzNotPassTask)
	end
end

return NgqzHelper
