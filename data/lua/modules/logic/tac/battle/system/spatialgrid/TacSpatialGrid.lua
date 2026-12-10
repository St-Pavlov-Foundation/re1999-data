-- chunkname: @modules/logic/tac/battle/system/spatialgrid/TacSpatialGrid.lua

module("modules.logic.tac.battle.system.spatialgrid.TacSpatialGrid", package.seeall)

local TacSpatialGrid = class("TacSpatialGrid", QComponent)

TacSpatialGrid.DirectCellLimit = 16

function TacSpatialGrid:onInitData()
	local mapMgr = self.world.mapMgr

	self._minX, self._minZ = mapMgr.gridMinX, mapMgr.gridMinZ
	self.cellCountX, self.cellCountZ = 35, 35
	self._cellSizeX = (mapMgr.gridMaxX - self._minX) / self.cellCountX
	self._cellSizeZ = (mapMgr.gridMaxZ - self._minZ) / self.cellCountZ
	self.cellEntryCount = 0
	self.proxies = {}
	self._actorProxies = {}
	self.cells = {}
	self.candidateRevision = 0
	self._targetIndex = TacTargetIndex.New(self)
	self._directTargets = {}
end

function TacSpatialGrid:onDisable()
	self:clear()
end

function TacSpatialGrid:onRelease()
	self._targetIndex:release()

	self._targetIndex = nil

	self:clear()

	self.cells = nil
	self.proxies = nil
	self._actorProxies = nil
	self._directTargets = nil
end

function TacSpatialGrid:clear()
	tabletool.clear(self.cells)
	tabletool.clear(self.proxies)
	tabletool.clear(self._actorProxies)
	tabletool.clear(self._directTargets)

	self.cellEntryCount = 0
	self.candidateRevision = self.candidateRevision + 1

	if self._targetIndex then
		self._targetIndex:clear()
	end
end

function TacSpatialGrid:addActor(actor, radius)
	if self._actorProxies[actor] then
		self:updateActor(actor, radius)

		return
	end

	local proxy = TacSpatialGridProxy.New(actor, radius)

	proxy.index = #self.proxies + 1

	table.insert(self.proxies, proxy)

	self._actorProxies[actor] = proxy

	self._targetIndex:addProxy(proxy)
	self:_updateProxyCells(proxy)
end

function TacSpatialGrid:removeActor(actor)
	local proxy = self._actorProxies[actor]

	if not proxy then
		return
	end

	self._targetIndex:removeProxy(proxy)
	self:_removeProxyFromCells(proxy)

	local removeIndex = proxy.index
	local lastProxy = table.remove(self.proxies)

	if lastProxy ~= proxy then
		self.proxies[removeIndex] = lastProxy
		lastProxy.index = removeIndex
	end

	self._actorProxies[actor] = nil
	self.candidateRevision = self.candidateRevision + 1
end

function TacSpatialGrid:sync()
	local proxies = self.proxies

	for index = 1, #proxies do
		local proxy = proxies[index]
		local data = proxy.actor.data
		local x, z = data.x, data.z

		if proxy.x ~= x or proxy.z ~= z then
			proxy.x, proxy.z = x, z

			self:_updateProxyCells(proxy)
		end
	end
end

function TacSpatialGrid:updateActor(actor, radius)
	local proxy = self._actorProxies[actor]

	if not proxy then
		return
	end

	local data = actor.data

	if proxy.x == data.x and proxy.z == data.z and proxy.radius == radius then
		return
	end

	proxy.x, proxy.z = data.x, data.z
	proxy.radius = radius

	self:_updateProxyCells(proxy)
end

function TacSpatialGrid:queryTargetAABB(campId, relation, chessType, minX, minZ, maxX, maxZ)
	return self._targetIndex:queryTargetAABB(campId, relation, chessType, minX, minZ, maxX, maxZ)
end

function TacSpatialGrid:queryTargetAABBDirect(campId, relation, chessType, minX, minZ, maxX, maxZ)
	if not minX then
		local result = self._targetIndex:queryTargetAABB(campId, relation, chessType)

		return result, #result
	end

	if self.cellEntryCount == 0 then
		return self._directTargets, 0
	end

	local minCellX, maxCellX, minCellZ, maxCellZ = self:getCellRange(minX, minZ, maxX, maxZ)
	local queryCellCount = (maxCellX - minCellX + 1) * (maxCellZ - minCellZ + 1)

	if queryCellCount > TacSpatialGrid.DirectCellLimit then
		local result = self._targetIndex:queryTargetAABB(campId, relation, chessType, minX, minZ, maxX, maxZ)

		return result, #result
	end

	local output = self._directTargets
	local count = 0
	local cells = self.cells
	local cellCountZ = self.cellCountZ
	local relations = TacGasAssetEnum.TargetRelation
	local targetCampId = campId or false
	local isEnemy = relation == relations.Enemy
	local isAlly = relation == relations.Ally

	if queryCellCount == 1 then
		local cell = cells[minCellX * cellCountZ + minCellZ]

		if cell then
			for index = 1, #cell do
				local proxy = cell[index]

				if (not isEnemy or proxy._targetCampId ~= targetCampId) and (not isAlly or proxy._targetCampId == targetCampId) and (not chessType or proxy._targetChessType == chessType) then
					count = count + 1
					output[count] = proxy
				end
			end
		end

		return output, count
	end

	for cellX = minCellX, maxCellX do
		local row = cellX * cellCountZ

		for cellZ = minCellZ, maxCellZ do
			local cell = cells[row + cellZ]

			if cell then
				for index = 1, #cell do
					local proxy = cell[index]

					if (not isEnemy or proxy._targetCampId ~= targetCampId) and (not isAlly or proxy._targetCampId == targetCampId) and (not chessType or proxy._targetChessType == chessType) and (cellX == minCellX or cellX == proxy._minCellX) and (cellZ == minCellZ or cellZ == proxy._minCellZ) then
						count = count + 1
						output[count] = proxy
					end
				end
			end
		end
	end

	return output, count
end

function TacSpatialGrid:getTargetRevision()
	return self._targetIndex.targetRevision
end

function TacSpatialGrid:getCellRange(minX, minZ, maxX, maxZ)
	local floor = math.floor
	local originX, originZ = self._minX, self._minZ
	local sizeX, sizeZ = self._cellSizeX, self._cellSizeZ
	local endX, endZ = self.cellCountX - 1, self.cellCountZ - 1
	local minCellX = floor((minX - originX) / sizeX)
	local maxCellX = floor((maxX - originX) / sizeX)
	local minCellZ = floor((minZ - originZ) / sizeZ)
	local maxCellZ = floor((maxZ - originZ) / sizeZ)

	if minCellX < 0 then
		minCellX = 0
	elseif endX < minCellX then
		minCellX = endX
	end

	if maxCellX < 0 then
		maxCellX = 0
	elseif endX < maxCellX then
		maxCellX = endX
	end

	if minCellZ < 0 then
		minCellZ = 0
	elseif endZ < minCellZ then
		minCellZ = endZ
	end

	if maxCellZ < 0 then
		maxCellZ = 0
	elseif endZ < maxCellZ then
		maxCellZ = endZ
	end

	return minCellX, maxCellX, minCellZ, maxCellZ
end

function TacSpatialGrid:_updateProxyCells(proxy)
	local radius = proxy.radius
	local minCellX, maxCellX, minCellZ, maxCellZ = self:getCellRange(proxy.x - radius, proxy.z - radius, proxy.x + radius, proxy.z + radius)

	if proxy._minCellX == minCellX and proxy._maxCellX == maxCellX and proxy._minCellZ == minCellZ and proxy._maxCellZ == maxCellZ then
		return
	end

	self:_removeProxyFromCells(proxy)

	proxy._minCellX = minCellX
	proxy._maxCellX = maxCellX
	proxy._minCellZ = minCellZ
	proxy._maxCellZ = maxCellZ

	self:_insertProxy(proxy)

	self.candidateRevision = self.candidateRevision + 1
end

function TacSpatialGrid:_insertProxy(proxy)
	local cells, cellKeys = self.cells, proxy.cellKeys
	local cellCountZ = self.cellCountZ
	local keyCount = 0

	for cellX = proxy._minCellX, proxy._maxCellX do
		local rowKey = cellX * cellCountZ

		for cellZ = proxy._minCellZ, proxy._maxCellZ do
			local cellKey = rowKey + cellZ
			local cell = cells[cellKey]

			if not cell then
				cell = {}
				cells[cellKey] = cell
			end

			local index = #cell + 1

			cell[index] = proxy
			cell[proxy] = index
			keyCount = keyCount + 1
			cellKeys[keyCount] = cellKey
		end
	end

	self.cellEntryCount = self.cellEntryCount + keyCount
end

function TacSpatialGrid:_removeProxyFromCells(proxy)
	local cells, cellKeys = self.cells, proxy.cellKeys

	self.cellEntryCount = self.cellEntryCount - #cellKeys

	for keyIndex = 1, #cellKeys do
		local cellKey = cellKeys[keyIndex]
		local cell = cells[cellKey]
		local index, count = cell[proxy], #cell
		local lastProxy = cell[count]

		cell[index] = lastProxy
		cell[lastProxy] = index
		cell[count] = nil
		cell[proxy] = nil
		cellKeys[keyIndex] = nil
	end
end

return TacSpatialGrid
