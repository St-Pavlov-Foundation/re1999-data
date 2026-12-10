-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterActorGridComp.lua

module("modules.logic.tac.tac.view.outer.TacOuterActorGridComp", package.seeall)

local TacOuterActorGridComp = class("TacOuterActorGridComp", LuaCompBase)

function TacOuterActorGridComp:ctor(gridData)
	self.columnCount = 5
	self.rowCount = 5
	self.gridRoot = gridData.gridRoot
	self.actorRoot = gridData.actorRoot
	self.actorGroupItem = gridData.actorGroupItem
	self.viewAbLoader = gridData.viewAbLoader
	self.isPlayIdle = gridData.isPlayIdle
end

function TacOuterActorGridComp:init(go)
	self:__onInit()

	for index = 0, self.actorRoot.transform.childCount - 1 do
		gohelper.setActive(self.actorRoot.transform:GetChild(index).gameObject, false)
	end

	self:createGrids()

	self.actorGroupItemList = self:getUserDataTb_()
end

function TacOuterActorGridComp:addEventListeners()
	return
end

function TacOuterActorGridComp:removeEventListeners()
	return
end

function TacOuterActorGridComp:refreshUI(actorDataList)
	self.actorDataList = actorDataList

	self:createAndRefreshActors()
end

function TacOuterActorGridComp:createGrids()
	self.gridIntersectionMap = self:getGridIntersectionMap()

	if not self.gridIntersectionMap then
		return
	end

	self.grids = {}

	for row = 1, self.rowCount do
		self.grids[row] = {}

		for column = 1, self.columnCount do
			local position = self:getGridCenter(column, row)
			local go = gohelper.create2d(self.actorRoot, string.format("go_gridItem%d_%d", column, row))

			self:setCenterPosition(go.transform, position)
			recthelper.setSize(go.transform, 0, 0)

			self.grids[row][column] = {
				go = go,
				position = position,
				topLeft = self.gridIntersectionMap[row][column],
				topRight = self.gridIntersectionMap[row][column + 1],
				bottomLeft = self.gridIntersectionMap[row + 1][column],
				bottomRight = self.gridIntersectionMap[row + 1][column + 1]
			}
		end
	end
end

function TacOuterActorGridComp:getGridIntersectionMap()
	local rowLineList = self:getGridLines("row", self.rowCount)
	local columnLineList = self:getGridLines("column", self.columnCount)

	if not rowLineList or not columnLineList then
		return nil
	end

	local intersections = {}

	for row = 1, self.rowCount + 1 do
		intersections[row] = {}

		for column = 1, self.columnCount + 1 do
			local point = self:getLineIntersection(rowLineList[row], columnLineList[column])

			if not point then
				logError(string.format("阵容预览网格 row%d 与 column%d 无法求交点，请检查线长度或平行关系", row - 1, column - 1))

				return nil
			end

			intersections[row][column] = point
		end
	end

	return intersections
end

function TacOuterActorGridComp:getGridLines(prefix, count)
	local lines = {}

	for index = 0, count do
		local path = prefix .. index
		local go = gohelper.findChild(self.gridRoot, path)

		if gohelper.isNil(go) then
			logError("阵容预览缺少网格线：" .. path)

			return nil
		end

		lines[index + 1] = {
			startPosition = self:getLineEndPosition(go.transform, false),
			endPosition = self:getLineEndPosition(go.transform, true)
		}
	end

	return lines
end

function TacOuterActorGridComp:getLineEndPosition(lineTransform, isEnd)
	local rect = lineTransform.rect
	local x, y = rect.center.x, rect.center.y

	if rect.width >= rect.height then
		x = isEnd and rect.xMax or rect.xMin
	else
		y = isEnd and rect.yMax or rect.yMin
	end

	local worldPosition = lineTransform:TransformPoint(Vector3.New(x, y, 0))
	local position = self.actorRoot.transform:InverseTransformPoint(worldPosition)

	return Vector2.New(position.x, position.y)
end

function TacOuterActorGridComp:getLineIntersection(rowLine, columnLine)
	local rowStart, rowEnd = rowLine.startPosition, rowLine.endPosition
	local columnStart, columnEnd = columnLine.startPosition, columnLine.endPosition
	local a1 = rowEnd.y - rowStart.y
	local b1 = rowStart.x - rowEnd.x
	local c1 = a1 * rowStart.x + b1 * rowStart.y
	local a2 = columnEnd.y - columnStart.y
	local b2 = columnStart.x - columnEnd.x
	local c2 = a2 * columnStart.x + b2 * columnStart.y
	local denominator = a1 * b2 - a2 * b1
	local lengthProduct = math.sqrt((a1 * a1 + b1 * b1) * (a2 * a2 + b2 * b2))

	if lengthProduct == 0 or math.abs(denominator) <= lengthProduct * 1e-06 then
		return nil
	end

	local x = (c1 * b2 - c2 * b1) / denominator
	local y = (a1 * c2 - a2 * c1) / denominator

	return Vector2.New(x, y)
end

function TacOuterActorGridComp:getGridCenter(column, row)
	return self:getAreaCenter(column, row, 1, 1)
end

function TacOuterActorGridComp:getAreaCenter(column, row, gridX, gridY)
	if column < 1 or row < 1 or gridX < 1 or gridY < 1 or column + gridX - 1 > self.columnCount or row + gridY - 1 > self.rowCount then
		return nil
	end

	local centerColumn = column + gridX * 0.5
	local centerRow = row + gridY * 0.5
	local leftColumn, rightColumn = math.floor(centerColumn), math.ceil(centerColumn)
	local topRow, bottomRow = math.floor(centerRow), math.ceil(centerRow)
	local topLeft = self.gridIntersectionMap[topRow][leftColumn]
	local topRight = self.gridIntersectionMap[topRow][rightColumn]
	local bottomLeft = self.gridIntersectionMap[bottomRow][leftColumn]
	local bottomRight = self.gridIntersectionMap[bottomRow][rightColumn]
	local centerX = (topLeft.x + topRight.x + bottomLeft.x + bottomRight.x) * 0.25
	local centerY = (topLeft.y + topRight.y + bottomLeft.y + bottomRight.y) * 0.25

	return Vector2.New(centerX, centerY)
end

function TacOuterActorGridComp:setCenterPosition(rectTransform, position)
	local anchor = self.actorRoot.transform.pivot

	rectTransform.anchorMin = anchor
	rectTransform.anchorMax = anchor
	rectTransform.pivot = Vector2.New(0.5, 0.5)

	transformhelper.setLocalPos(rectTransform, position.x, position.y, 0)
end

function TacOuterActorGridComp:createAndRefreshActors()
	table.sort(self.actorDataList, function(a, b)
		return a.posYIndex < b.posYIndex
	end)

	for index, actorData in ipairs(self.actorDataList) do
		local actorGroupItem = self.actorGroupItemList[index]
		local actorConfig = actorGroupItem and actorGroupItem.actorConfig or TacBattleConfig.instance:getUnitConfig(actorData.id)
		local centerPosition = actorConfig and self:getAreaCenter(actorData.posXIndex, actorData.posYIndex, actorConfig.gridX, actorConfig.gridY)

		if not centerPosition then
			logError(string.format("阵容预览角色 %s 占格位置无效", actorData.id))
		else
			if not actorGroupItem then
				actorGroupItem = {
					go = gohelper.clone(self.actorGroupItem, self.actorRoot, "actorGroupItem_" .. actorData.id)
				}
				actorGroupItem.comp = MonoHelper.addNoUpdateLuaComOnceToGo(actorGroupItem.go, TacOuterActorGroupItemComp)
				self.actorGroupItemList[index] = actorGroupItem

				gohelper.setActive(actorGroupItem.actorItemGO, false)
			end

			actorGroupItem.comp:initItem(actorData, self.isPlayIdle, self.viewAbLoader)

			actorGroupItem.curGridIndexList = {}

			for curPosX = actorData.posXIndex, actorData.posXIndex + actorConfig.gridX - 1 do
				for curPosY = actorData.posYIndex, actorData.posYIndex + actorConfig.gridY - 1 do
					if curPosX >= 1 and curPosX <= self.columnCount and curPosY >= 1 and curPosY <= self.rowCount then
						local gridIndexStr = string.format("%d_%d", curPosX, curPosY)

						table.insert(actorGroupItem.curGridIndexList, gridIndexStr)
					end
				end
			end

			gohelper.setActive(actorGroupItem.go, true)
			actorGroupItem.comp:setLimitHeight(TacEnum.ActorHeight.RecordPreview * actorConfig.gridY)

			local actorTransform = actorGroupItem.go.transform
			local anchor = self.actorRoot.transform.pivot

			actorTransform.anchorMin = anchor
			actorTransform.anchorMax = anchor

			recthelper.setAnchor(actorTransform, centerPosition.x, centerPosition.y)
			actorGroupItem.comp:setActorInGridCenter()
		end
	end
end

function TacOuterActorGridComp:onDestroy()
	self.grids = nil
	self.gridIntersectionMap = nil
end

return TacOuterActorGridComp
