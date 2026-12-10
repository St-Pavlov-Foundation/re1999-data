-- chunkname: @modules/logic/tac/battle/system/map/TacFormationBoard.lua

module("modules.logic.tac.battle.system.map.TacFormationBoard", package.seeall)

local TacFormationBoard = class("TacFormationBoard", QComponent)

function TacFormationBoard:onInitData()
	self._formationOffsetZ = -1
	self._actorGroupSpacingScale = 1
	self._gridGroups = {}
	self._selectedGridIds = nil
	self._gridSelectionActive = false
end

function TacFormationBoard:onInitialize()
	local mapMgr = self.world.mapMgr
	local board = TacBattleConfig.instance.formationBoard
	local gridCount = board.columnCount * board.rowCount

	self._gridHighlights = self:_createGridHighlights(mapMgr.gridGo, gridCount)
	self._previewGridHighlights = self:_createGridHighlights(mapMgr.previewGridGo, gridCount)

	self:setGridHighlights()
	self:_initGrids()
end

function TacFormationBoard:onDisable()
	self:setGridHighlights()
end

function TacFormationBoard:onRelease()
	self._gridHighlights = nil
	self._previewGridHighlights = nil
	self._gridGroups = nil
	self._selectedGridIds = nil
	self._gridPositions = nil
	self._previewGridPositions = nil
	self._grids = nil
	self._previewGrids = nil
end

function TacFormationBoard:setGridHighlights(gridIds)
	self._selectedGridIds = nil
	self._gridSelectionActive = false

	local isPreview = self.world.mapMgr.isPreview

	self:_refreshGridHighlights(self._gridHighlights, gridIds, not isPreview)
	self:_refreshGridHighlights(self._previewGridHighlights, gridIds, isPreview)
end

function TacFormationBoard:setGridSelection(gridIds)
	if self._gridSelectionActive and self._selectedGridIds == gridIds then
		return
	end

	self._gridSelectionActive = true
	self._selectedGridIds = gridIds

	local highlights = self.world.mapMgr.isPreview and self._previewGridHighlights or self._gridHighlights

	for gridId, highlight in ipairs(highlights) do
		if highlight.visible then
			local animation = gridIds and tabletool.indexOf(gridIds, gridId) and "select" or "unselect"

			if highlight.animation ~= animation then
				highlight.animator:Play(animation, 0, 0)

				highlight.animation = animation
			end
		end
	end
end

function TacFormationBoard:getGridIds(column, row, gridX, gridY)
	local columns = TacBattleConfig.instance.formationBoard.columnCount
	local gridIds = {}

	for y = row, row + gridY - 1 do
		for x = column, column + gridX - 1 do
			table.insert(gridIds, (y - 1) * columns + x)
		end
	end

	return gridIds
end

function TacFormationBoard:getGridGroups(gridX, gridY)
	local groupsByHeight = self._gridGroups[gridX]

	if not groupsByHeight then
		groupsByHeight = {}
		self._gridGroups[gridX] = groupsByHeight
	end

	if groupsByHeight[gridY] then
		return groupsByHeight[gridY]
	end

	local board = TacBattleConfig.instance.formationBoard
	local groups = {}

	for row = 0, board.rowCount - gridY do
		for column = 0, board.columnCount - gridX do
			table.insert(groups, self:getGridIds(column + 1, row + 1, gridX, gridY))
		end
	end

	groupsByHeight[gridY] = groups

	return groups
end

function TacFormationBoard:getNearestGridIds(screenPosition, candidates)
	local projection = self.world.projection
	local pointerX, _, pointerZ = projection:screenToWorldPos(screenPosition)
	local isPreview = self.world.mapMgr.isPreview
	local nearestGridIds, nearestDistance

	for _, gridIds in ipairs(candidates) do
		local x, y, z

		if isPreview then
			x, y, z = self:getPreviewPosition(gridIds, TacBattleAssetEnum.CampId.Player)
		else
			x, y, z = self:getFormationPosition(gridIds)
		end

		local dx = x - pointerX
		local dy = y * projection.projectionCos + (z - pointerZ) * projection.projectionSin
		local distance = dx * dx + dy * dy

		if not nearestDistance or distance < nearestDistance then
			nearestGridIds, nearestDistance = gridIds, distance
		end
	end

	return nearestGridIds
end

function TacFormationBoard:_getCenterIndices(gridIds)
	local columns = TacBattleConfig.instance.formationBoard.columnCount
	local first, last = gridIds[1] - 1, gridIds[#gridIds] - 1
	local column = first % columns + last % columns + 2
	local row = math.floor(first / columns) + math.floor(last / columns) + 2

	return column, row
end

function TacFormationBoard:getGridCenter(gridIds)
	local column, row = self:_getCenterIndices(gridIds)

	return self._gridPositions[row][column]
end

function TacFormationBoard:getFormationPosition(gridIds)
	local position = self:getGridCenter(gridIds)

	return position.x, position.y, position.z + self._formationOffsetZ
end

function TacFormationBoard:getPreviewPosition(gridIds, campId)
	local column, row = self:_getCenterIndices(gridIds)

	if campId == TacBattleAssetEnum.CampId.Enemy then
		column = column + TacBattleConfig.instance.formationBoard.columnCount * 2
	end

	local position = self._previewGridPositions[row][column]

	return position.x, position.y, position.z + self._formationOffsetZ
end

function TacFormationBoard:getActorGroupPositions(x, y, z, chessData)
	local config = TacOuterConfig.instance:getActorOffsetConfig(chessData.chessType, chessData.level)
	local offsets = GameUtil.splitString2(config.uiOffset, true)
	local spriteConfig = TacBattleConfig.instance:getActorSpriteConfig(chessData.chessType)
	local attrConfig = TacBattleConfig.instance:getUnitAttributeConfig(chessData.chessType, chessData.level)
	local actorScale = attrConfig.size * TacBattleEnum.ActorScale
	local pixelScale = spriteConfig.uiPixelToWorldScale * actorScale / config.scale * self._actorGroupSpacingScale
	local depthScale = pixelScale / self.world.projection.projectionSin
	local positions = {}

	for _, offset in ipairs(offsets) do
		table.insert(positions, Vector3.New(x + offset[1] * pixelScale, y, z + offset[2] * depthScale))
	end

	return positions
end

function TacFormationBoard:screenToGridId(screenPos)
	local x, _, z = self.world.projection:screenToWorldPos(screenPos)
	local isPreview = self.world.mapMgr.isPreview
	local grids = isPreview and self._previewGrids or self._grids

	for gridId, corners in ipairs(grids) do
		local inside = true

		for index = 1, 4 do
			local p0, p1 = corners[index], corners[index % 4 + 1]
			local dx, dz = p1.x - p0.x, p1.z - p0.z
			local cross = dx * (z - p0.z) - dz * (x - p0.x)
			local tolerance = (math.abs(dx) + math.abs(dz)) * 0.0002
			local excludedEdge = index == 2 or index == 3

			if tolerance < cross or excludedEdge and cross >= -tolerance then
				inside = false

				break
			end
		end

		if inside then
			if isPreview then
				local columns = TacBattleConfig.instance.formationBoard.columnCount
				local previewColumns = TacBattleConfig.instance.previewBoard.columnCount
				local column = (gridId - 1) % previewColumns
				local row = math.floor((gridId - 1) / previewColumns)
				local campId = column < columns and TacBattleAssetEnum.CampId.Player or TacBattleAssetEnum.CampId.Enemy

				return row * columns + column % columns + 1, campId
			end

			return gridId, TacBattleAssetEnum.CampId.Player
		end
	end
end

function TacFormationBoard:getActorAtPosition(position, actorLists)
	local camera = CameraMgr.instance:getMainCamera()
	local ray = camera:ScreenPointToRay(Vector3.New(position.x, position.y, 0))
	local sortAxis = camera.transparencySortAxis
	local selectedActor, nearestDistance

	for _, actors in ipairs(actorLists) do
		for _, actor in ipairs(actors) do
			local distance = self:_getActorHitDistance(actor, ray, sortAxis)

			if distance and (not nearestDistance or distance < nearestDistance) then
				selectedActor, nearestDistance = actor, distance
			end
		end
	end

	return selectedActor
end

function TacFormationBoard:_getActorHitDistance(actor, ray, sortAxis)
	local gameObject = actor.gameObject
	local renderer = gameObject:getRenderer()

	if not renderer or not renderer.enabled or not renderer.gameObject.activeInHierarchy then
		return
	end

	local minX, minY, maxX, maxY = gameObject:getSpriteLocalRect()

	if not minX then
		return
	end

	local transform = gameObject:getSpriteTransform()
	local origin = transform:InverseTransformPoint(ray.origin)
	local direction = transform:InverseTransformVector(ray.direction)
	local distance = -origin.z / direction.z
	local x, y = origin.x + direction.x * distance, origin.y + direction.y * distance
	local flipX = actor.data.flipX

	x = flipX and -x or x

	if distance >= 0 and minX <= x and x <= maxX and minY <= y and y <= maxY then
		local centerX = (minX + maxX) * 0.5
		local center = transform:TransformPoint(flipX and -centerX or centerX, (minY + maxY) * 0.5, 0)

		return center.x * sortAxis.x + center.y * sortAxis.y + center.z * sortAxis.z
	end
end

function TacFormationBoard:_initGrids()
	local mapMgr = self.world.mapMgr
	local board = TacBattleConfig.instance.formationBoard
	local previewBoard = TacBattleConfig.instance.previewBoard

	self._gridPositions = self:_createGridPositions(mapMgr.gridGo, board)
	self._previewGridPositions = self:_createGridPositions(mapMgr.previewGridGo, previewBoard)
	self._grids = self:_createGrids(self._gridPositions, board)
	self._previewGrids = self:_createGrids(self._previewGridPositions, previewBoard)
end

function TacFormationBoard:_createGrids(positions, board)
	local grids = {}

	for row = 0, board.rowCount - 1 do
		local top, bottom = positions[row * 2 + 1], positions[row * 2 + 3]

		for column = 0, board.columnCount - 1 do
			local left, right = column * 2 + 1, column * 2 + 3

			table.insert(grids, {
				top[left],
				top[right],
				bottom[right],
				bottom[left]
			})
		end
	end

	return grids
end

function TacFormationBoard:_createGridPositions(gridGo, board)
	local p0, p1, p2, p3 = board.topLeft, board.topRight, board.bottomRight, board.bottomLeft
	local dx1, dx2 = p1.x - p2.x, p3.x - p2.x
	local dy1, dy2 = p1.y - p2.y, p3.y - p2.y
	local dx3, dy3 = p0.x - p1.x + p2.x - p3.x, p0.y - p1.y + p2.y - p3.y
	local determinant = dx1 * dy2 - dx2 * dy1
	local g = (dx3 * dy2 - dx2 * dy3) / determinant
	local h = (dx1 * dy3 - dx3 * dy1) / determinant
	local a, b, c = p1.x - p0.x + g * p1.x, p3.x - p0.x + h * p3.x, p0.x
	local d, e, f = p1.y - p0.y + g * p1.y, p3.y - p0.y + h * p3.y, p0.y
	local gridTransform = gridGo.transform
	local bounds = gridGo:GetComponent("SpriteRenderer").sprite.bounds
	local projection = self.world.projection
	local projectionCot = projection.projectionCos / projection.projectionSin
	local gridPositions = {}

	for row = 0, board.rowCount * 2 do
		local positions = {}

		gridPositions[row + 1] = positions

		for column = 0, board.columnCount * 2 do
			local u, v = column / (board.columnCount * 2), row / (board.rowCount * 2)
			local denominator = g * u + h * v + 1
			local textureX, textureY = (a * u + b * v + c) / denominator, (d * u + e * v + f) / denominator
			local spritePosition = Vector3.New(bounds.min.x + textureX * bounds.size.x, bounds.max.y - textureY * bounds.size.y, bounds.center.z)
			local position = gridTransform:TransformPoint(spritePosition)

			positions[column + 1] = Vector3.New(position.x, 0, position.z + position.y * projectionCot)
		end
	end

	return gridPositions
end

function TacFormationBoard:_createGridHighlights(gridGo, gridCount)
	local highlights = {}

	for gridId = 1, gridCount do
		local go = gohelper.findChild(gridGo, "gezi_" .. gridId)

		highlights[gridId] = {
			go = go,
			animator = go:GetComponent(typeof(UnityEngine.Animator))
		}
	end

	return highlights
end

function TacFormationBoard:_refreshGridHighlights(highlights, gridIds, visible)
	for gridId, highlight in ipairs(highlights) do
		highlight.visible = visible and gridIds ~= nil and gridIds[gridId] == true

		gohelper.setActive(highlight.go, highlight.visible)

		highlight.animation = nil

		if highlight.visible then
			highlight.animator:Play("loop", 0, 0)

			highlight.animation = "loop"
		end
	end
end

return TacFormationBoard
