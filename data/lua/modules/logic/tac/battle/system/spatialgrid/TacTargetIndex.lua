-- chunkname: @modules/logic/tac/battle/system/spatialgrid/TacTargetIndex.lua

module("modules.logic.tac.battle.system.spatialgrid.TacTargetIndex", package.seeall)

local TacTargetIndex = class("TacTargetIndex")

function TacTargetIndex:ctor(grid)
	self._grid = grid
	self.targetRevision = 0
	self._campProxies = {}
	self._typeProxies = {}
	self._campTypeProxies = {}
	self._targetBuckets = {}
	self._targetCache = {}
	self._targetCacheEntries = {}
	self._targetCacheRevision = 0
	self._targetCacheNext = 0
	self._emptyTargets = {}
	self._targetClassIds = {}
	self._targetClassCount = 0
end

function TacTargetIndex:clear()
	self.targetRevision = self.targetRevision + 1

	tabletool.clear(self._campProxies)
	tabletool.clear(self._typeProxies)
	tabletool.clear(self._campTypeProxies)
	tabletool.clear(self._targetBuckets)
	tabletool.clear(self._targetCache)
	tabletool.clear(self._targetCacheEntries)

	self._targetCacheNext = 0
end

function TacTargetIndex:release()
	self:clear()

	self._grid = nil
	self._campProxies = nil
	self._typeProxies = nil
	self._campTypeProxies = nil
	self._targetBuckets = nil
	self._targetCache = nil
	self._targetCacheEntries = nil
	self._emptyTargets = nil
	self._targetClassIds = nil
end

function TacTargetIndex._addToBucket(bucket, proxy)
	local index = #bucket + 1

	bucket[index], bucket[proxy] = proxy, index
end

function TacTargetIndex._removeFromBucket(bucket, proxy)
	local index, count = bucket[proxy], #bucket
	local last = bucket[count]

	bucket[index], bucket[last] = last, index
	bucket[count], bucket[proxy] = nil
end

function TacTargetIndex:addProxy(proxy)
	local data = proxy.actor.data
	local campId = data.campId or false
	local campId, chessType = campId, data.chessType or false

	proxy._targetCampId, proxy._targetChessType = campId, chessType

	local campBucket = self._campProxies[campId]

	if not campBucket then
		campBucket = {}
		self._campProxies[campId] = campBucket
		self._campTypeProxies[campId] = {}
	end

	local typeBucket = self._typeProxies[chessType]

	if not typeBucket then
		typeBucket = {}
		self._typeProxies[chessType] = typeBucket
	end

	local campTypes = self._campTypeProxies[campId]
	local combinedBucket = campTypes[chessType]

	if not combinedBucket then
		combinedBucket = {}
		campTypes[chessType] = combinedBucket
	end

	self._addToBucket(campBucket, proxy)
	self._addToBucket(typeBucket, proxy)
	self._addToBucket(combinedBucket, proxy)

	self.targetRevision = self.targetRevision + 1
end

function TacTargetIndex:removeProxy(proxy)
	local campId, chessType = proxy._targetCampId, proxy._targetChessType

	self._removeFromBucket(self._campProxies[campId], proxy)
	self._removeFromBucket(self._typeProxies[chessType], proxy)
	self._removeFromBucket(self._campTypeProxies[campId][chessType], proxy)

	self.targetRevision = self.targetRevision + 1
end

function TacTargetIndex:queryTargetAABB(campId, relation, chessType, minX, minZ, maxX, maxZ)
	campId = campId or false

	local buckets, proxyCount

	if not minX then
		buckets, proxyCount = self:_getTargetBuckets(campId, relation, chessType)

		if proxyCount == 0 then
			return self._emptyTargets
		elseif #buckets == 1 then
			return buckets[1]
		end
	end

	local grid = self._grid
	local minCellX, maxCellX, minCellZ, maxCellZ

	if minX then
		minCellX, maxCellX, minCellZ, maxCellZ = grid:getCellRange(minX, minZ, maxX, maxZ)
	end

	local candidateRevision = grid.candidateRevision

	if self._targetCacheRevision ~= candidateRevision then
		tabletool.clear(self._targetCache)

		self._targetCacheNext = 0
		self._targetCacheRevision = candidateRevision
	end

	local key = self:_getTargetCacheKey(campId, relation, chessType, minCellX, maxCellX, minCellZ, maxCellZ)
	local entry = self._targetCache[key]

	if entry then
		return entry.proxies
	end

	if not buckets then
		buckets, proxyCount = self:_getTargetBuckets(campId, relation, chessType)
	end

	if proxyCount == 0 then
		return self._emptyTargets
	end

	local nextIndex = self._targetCacheNext % 128 + 1

	self._targetCacheNext = nextIndex
	entry = self._targetCacheEntries[nextIndex]

	if not entry then
		entry = {
			proxies = {}
		}
		self._targetCacheEntries[nextIndex] = entry
	elseif self._targetCache[entry.key] == entry then
		self._targetCache[entry.key] = nil
	end

	entry.key = key
	self._targetCache[key] = entry

	local output, count = entry.proxies, 0
	local queryCellCount = minCellX and (maxCellX - minCellX + 1) * (maxCellZ - minCellZ + 1)
	local cellCountX, cellCountZ = grid.cellCountX, grid.cellCountZ

	if not queryCellCount or queryCellCount * grid.cellEntryCount >= proxyCount * cellCountX * cellCountZ then
		for bucketIndex = 1, #buckets do
			local bucket = buckets[bucketIndex]

			for index = 1, #bucket do
				local proxy = bucket[index]

				if not minCellX or minCellX <= proxy._maxCellX and maxCellX >= proxy._minCellX and minCellZ <= proxy._maxCellZ and maxCellZ >= proxy._minCellZ then
					count = count + 1
					output[count] = proxy
				end
			end
		end
	else
		local relations = TacGasAssetEnum.TargetRelation
		local isEnemy = relation == relations.Enemy
		local isEnemy, isAlly = isEnemy, relation == relations.Ally
		local cells = grid.cells

		for cellX = minCellX, maxCellX do
			local row = cellX * cellCountZ

			for cellZ = minCellZ, maxCellZ do
				local cell = cells[row + cellZ]

				if cell then
					for index = 1, #cell do
						local proxy = cell[index]

						if (not isEnemy or proxy._targetCampId ~= campId) and (not isAlly or proxy._targetCampId == campId) and (not chessType or proxy._targetChessType == chessType) and (cellX == minCellX or cellX == proxy._minCellX) and (cellZ == minCellZ or cellZ == proxy._minCellZ) then
							count = count + 1
							output[count] = proxy
						end
					end
				end
			end
		end
	end

	for index = count + 1, #output do
		output[index] = nil
	end

	return output
end

function TacTargetIndex:_getTargetBuckets(campId, relation, chessType)
	local buckets = self._targetBuckets
	local count, proxyCount = 0, 0
	local relations = TacGasAssetEnum.TargetRelation

	if relation == relations.Enemy then
		for currentCamp, campBucket in pairs(self._campProxies) do
			if currentCamp ~= campId then
				local bucket

				if chessType then
					local campTypes = self._campTypeProxies[currentCamp]

					bucket = campTypes and campTypes[chessType]
				else
					bucket = campBucket
				end

				if bucket and #bucket > 0 then
					count = count + 1
					buckets[count] = bucket
					proxyCount = proxyCount + #bucket
				end
			end
		end
	else
		local bucket

		if relation == relations.Ally then
			if chessType then
				local campTypes = self._campTypeProxies[campId]

				bucket = campTypes and campTypes[chessType]
			else
				bucket = self._campProxies[campId]
			end
		elseif chessType then
			bucket = self._typeProxies[chessType]
		else
			bucket = self._grid.proxies
		end

		if bucket and #bucket > 0 then
			count, proxyCount = 1, #bucket
			buckets[1] = bucket
		end
	end

	for index = count + 1, #buckets do
		buckets[index] = nil
	end

	return buckets, proxyCount
end

function TacTargetIndex:_getTargetCacheKey(campId, relation, chessType, minCellX, maxCellX, minCellZ, maxCellZ)
	relation, chessType = relation or false, chessType or false

	local classIds = self._targetClassIds
	local relationIds = classIds[campId]

	if not relationIds then
		relationIds = {}
		classIds[campId] = relationIds
	end

	local typeIds = relationIds[relation]

	if not typeIds then
		typeIds = {}
		relationIds[relation] = typeIds
	end

	local classId = typeIds[chessType]

	if not classId then
		classId = self._targetClassCount + 1
		self._targetClassCount = classId
		typeIds[chessType] = classId
	end

	local countX, countZ = self._grid.cellCountX, self._grid.cellCountZ
	local cellRangeKey = 0

	if minCellX then
		cellRangeKey = ((minCellX * countX + maxCellX) * countZ + minCellZ) * countZ + maxCellZ + 1
	end

	return classId * (countX * countX * countZ * countZ + 1) + cellRangeKey
end

return TacTargetIndex
