-- chunkname: @modules/logic/tac/battle/system/TacTargetQuery.lua

module("modules.logic.tac.battle.system.TacTargetQuery", package.seeall)

local TacTargetQuery = class("TacTargetQuery", QComponent)

function TacTargetQuery:onInitData()
	self._actors = {}
	self._scores = {}
	self._rectangle = TacRectangleShape.New(0, 0)
	self._neighborCounts = {}
	self._targets = {}
	self._targetReservations = {}
end

function TacTargetQuery:onDisable()
	self:clear()
end

function TacTargetQuery:onRelease()
	self._actors = nil
	self._scores = nil
	self._rectangle = nil
	self._targets = nil
	self._targetReservations = nil
	self._neighborCounts = nil
end

function TacTargetQuery:clear()
	tabletool.clear(self._actors)
	tabletool.clear(self._scores)
	tabletool.clear(self._targets)
	tabletool.clear(self._targetReservations)
	tabletool.clear(self._neighborCounts)
end

function TacTargetQuery:getAliveActor(uid)
	local actor = self.world.actorMgr:getActor(uid)

	if self:isAlive(actor) then
		return actor
	end
end

function TacTargetQuery:isAlive(actor)
	return actor ~= nil and actor.isEnable and not actor.isDispose and actor.health:isAlive()
end

function TacTargetQuery:reserveTarget(key, uid)
	local counts = self._targetReservations[key]

	if not counts then
		counts = {}
		self._targetReservations[key] = counts
	end

	counts[uid] = (counts[uid] or 0) + 1
end

function TacTargetQuery:releaseTarget(key, uid)
	local counts = self._targetReservations and self._targetReservations[key]

	if not counts then
		return
	end

	local count = counts[uid]

	if count then
		counts[uid] = count > 1 and count - 1 or nil
	end
end

function TacTargetQuery:reserveTargets(key, uids)
	local counts = self._targetReservations[key]

	if not counts then
		counts = {}
		self._targetReservations[key] = counts
	end

	for _, uid in ipairs(uids) do
		counts[uid] = (counts[uid] or 0) + 1
	end
end

function TacTargetQuery:releaseTargets(key, uids)
	local counts = self._targetReservations and self._targetReservations[key]

	if not counts then
		return
	end

	for _, uid in ipairs(uids) do
		local count = counts[uid]

		if count then
			counts[uid] = count > 1 and count - 1 or nil
		end
	end
end

function TacTargetQuery:matchesTarget(source, selection, target, range)
	if not self:_matches(target, source.data.campId, selection) then
		return false
	end

	range = range or selection.range

	if range then
		local dx, dz = target.data.x - source.data.x, target.data.z - source.data.z

		return dx * dx + dz * dz <= range * range
	end

	return true
end

function TacTargetQuery:findBest(source, selection, range, includeTargetRadius)
	range = range or selection.range

	local data = source.data
	local x, z, campId = data.x, data.z, data.campId
	local candidates = self:_circleCandidates(campId, selection, x, z, range)

	if #candidates == 0 then
		return
	end

	local orders = TacGasAssetEnum.TargetOrder
	local order = selection.order

	if (not order or order == orders.Nearest) and not selection.excludedUids and not selection.excludedTag and not selection.excludedReservation and not selection.requireMissingHp then
		return self:_findNearest(candidates, x, z, range, includeTargetRadius, selection.excludedUid)
	end

	local excludedUid, excludedUids, excludedTag = selection.excludedUid, selection.excludedUids, selection.excludedTag
	local reserved = selection.excludedReservation and self._targetReservations[selection.excludedReservation]
	local attributes = TacGasAssetEnum.Attribute
	local lowestHp = order == orders.LowestHpRatio
	local highestAttack = order == orders.HighestAttack
	local requireMissingHp = selection.requireMissingHp
	local best, bestValue, bestMaxHp

	for index = 1, #candidates do
		local actor = candidates[index].actor
		local targetData = actor.data
		local uid = targetData.uid

		if uid ~= excludedUid and (not excludedUids or not excludedUids[uid]) and (not reserved or not reserved[uid]) and (not excludedTag or not actor.tag:hasTag(excludedTag)) then
			local dx, dz = targetData.x - x, targetData.z - z
			local distance = dx * dx + dz * dz
			local radius = range and range + (includeTargetRadius and actor.shape.radius or 0)

			if not radius or distance <= radius * radius then
				local hp, maxHp
				local eligible = true

				if lowestHp or requireMissingHp then
					hp = actor.attr:getValue(attributes.Hp)
					maxHp = actor.attr:getValue(attributes.MaxHp)

					if requireMissingHp then
						eligible = hp > 0 and hp < maxHp
					end
				end

				if eligible then
					local value = distance

					if lowestHp then
						value = hp
					elseif highestAttack then
						value = actor.attr:getValue(attributes.Attack)
					end

					local better, equal

					if not best then
						better = true
					elseif lowestHp then
						better = value * bestMaxHp < bestValue * maxHp
						equal = value * bestMaxHp == bestValue * maxHp
					elseif highestAttack then
						better, equal = bestValue < value, value == bestValue
					else
						better, equal = value < bestValue, value == bestValue
					end

					if better or equal and uid < best.data.uid then
						best, bestValue, bestMaxHp = actor, value, maxHp
					end
				end
			end
		end
	end

	return best
end

function TacTargetQuery:_findNearest(candidates, x, z, range, includeTargetRadius, excludedUid)
	local best, bestDistance

	for index = 1, #candidates do
		local actor = candidates[index].actor
		local data = actor.data

		if data.uid ~= excludedUid then
			local dx, dz = data.x - x, data.z - z
			local distance = dx * dx + dz * dz
			local radius = range and range + (includeTargetRadius and actor.shape.radius or 0)

			if (not radius or distance <= radius * radius) and (not best or distance < bestDistance or distance == bestDistance and data.uid < best.data.uid) then
				best, bestDistance = actor, distance
			end
		end
	end

	return best
end

function TacTargetQuery:countInRange(source, filter, range, maxCount)
	local data = source.data
	local x, z, campId = data.x, data.z, data.campId
	local candidates = self:_circleCandidates(campId, filter, x, z, range)

	if #candidates == 0 then
		return 0
	end

	local stopCount = maxCount == true and 1 or maxCount
	local excludedUid, excludedUids, excludedTag = filter.excludedUid, filter.excludedUids, filter.excludedTag
	local reserved = filter.excludedReservation and self._targetReservations[filter.excludedReservation]
	local requireMissingHp, attributes = filter.requireMissingHp, TacGasAssetEnum.Attribute
	local count, rangeSqr = 0, range * range

	for index = 1, #candidates do
		local actor = candidates[index].actor
		local targetData = actor.data
		local uid = targetData.uid

		if uid ~= excludedUid and (not excludedUids or not excludedUids[uid]) and (not reserved or not reserved[uid]) and (not excludedTag or not actor.tag:hasTag(excludedTag)) then
			local dx, dz = targetData.x - x, targetData.z - z

			if rangeSqr >= dx * dx + dz * dz then
				local hp = requireMissingHp and actor.attr:getValue(attributes.Hp)

				if not requireMissingHp or hp > 0 and hp < actor.attr:getValue(attributes.MaxHp) then
					count = count + 1

					if stopCount and stopCount <= count then
						return count
					end
				end
			end
		end
	end

	return count
end

function TacTargetQuery:collectAll(campId, filter, limit, output)
	output = output or self._targets

	tabletool.clear(output)

	if limit and limit <= 0 then
		return output
	end

	local candidates = self:_filterCandidates(self:_circleCandidates(campId, filter), filter)
	local count = #candidates

	if limit and limit < count then
		count = limit
	end

	for index = 1, count do
		output[index] = candidates[index]
	end

	if count > 1 and not filter.unsorted then
		table.sort(output, self._sortUid)
	end

	return output
end

function TacTargetQuery:collectCircle(campId, x, z, radius, filter, limit, output)
	output = output or self._targets

	tabletool.clear(output)

	local candidates, candidateCount = self:_circleCandidatesDirect(campId, filter, x, z, radius)

	if candidateCount == 0 then
		return output
	end

	local excludedUid, excludedUids, excludedTag = filter.excludedUid, filter.excludedUids, filter.excludedTag
	local reserved = filter.excludedReservation and self._targetReservations[filter.excludedReservation]
	local requireMissingHp = filter.requireMissingHp
	local hasDynamicFilter = excludedUid ~= nil or excludedUids ~= nil or reserved ~= nil or excludedTag ~= nil or requireMissingHp
	local overlap = filter.overlap
	local attributes = TacGasAssetEnum.Attribute
	local count = 0

	for index = 1, candidateCount do
		local proxy = candidates[index]
		local actor = proxy.actor
		local data = actor.data
		local eligible = true

		if hasDynamicFilter then
			local uid = data.uid

			if uid == excludedUid or excludedUids and excludedUids[uid] or reserved and reserved[uid] or excludedTag and actor.tag:hasTag(excludedTag) then
				eligible = false
			elseif requireMissingHp then
				local hp = actor.attr:getValue(attributes.Hp)

				eligible = hp > 0 and hp < actor.attr:getValue(attributes.MaxHp)
			end
		end

		if eligible then
			local dx, dz = data.x - x, data.z - z
			local distance = dx * dx + dz * dz
			local hitRadius = radius + (overlap and proxy.radius or 0)

			if distance <= hitRadius * hitRadius then
				if limit then
					count = self:_insertNearest(output, count, actor, distance, limit)
				else
					count = count + 1
					output[count] = actor
				end
			end
		end
	end

	if not limit and count > 1 and not filter.unsorted then
		table.sort(output, self._sortUid)
	end

	return output
end

function TacTargetQuery:collectRectangle(campId, x, z, dx, dz, length, width, filter, limit)
	local rectangle = self._rectangle

	rectangle.length, rectangle.width = length, width

	return self:_collectShape(campId, rectangle, x, z, dx, dz, 1, filter, limit)
end

function TacTargetQuery:collectArea(campId, area, x, z, forwardX, filter, output)
	x, z = area:getChessPosition(x, z, forwardX)

	return self:_collectShape(campId, area.shape, x, z, forwardX, 0, 1, filter, nil, output)
end

function TacTargetQuery:getSameTypeNeighborCount(source, range, interval)
	local data = source.data
	local campId, chessType = data.campId, data.chessType
	local entries, entry = self._neighborCounts

	for index = 1, #entries do
		local current = entries[index]

		if current.campId == campId and current.chessType == chessType and current.range == range and current.interval == interval then
			entry = current

			break
		end
	end

	if not entry then
		entry = {
			campId = campId,
			chessType = chessType,
			range = range,
			interval = interval,
			counts = {}
		}
		entries[#entries + 1] = entry
	end

	local now = self.world.simulation.elapsedTime
	local grid = self.world.spatialGrid
	local revision = grid:getTargetRevision()

	if entry.revision ~= revision or now + 1e-06 >= entry.nextUpdateTime then
		local candidates = grid:queryTargetAABB(campId, TacGasAssetEnum.TargetRelation.Ally, chessType)
		local counts, rangeSqr = entry.counts, range * range

		tabletool.clear(counts)

		for index = 1, #candidates do
			counts[candidates[index].actor.data.uid] = 0
		end

		for i = 1, #candidates - 1 do
			local a = candidates[i].actor.data
			local count = counts[a.uid]

			for j = i + 1, #candidates do
				local b = candidates[j].actor.data
				local dx, dz = b.x - a.x, b.z - a.z

				if rangeSqr >= dx * dx + dz * dz then
					count = count + 1
					counts[b.uid] = counts[b.uid] + 1
				end
			end

			counts[a.uid] = count
		end

		entry.revision = revision
		entry.nextUpdateTime = now + interval
	end

	return entry.counts[data.uid] or 0
end

function TacTargetQuery:_matches(actor, campId, filter)
	if not self:isAlive(actor) then
		return false
	end

	local data = actor.data
	local relation = filter.relation
	local reserved = filter.excludedReservation and self._targetReservations[filter.excludedReservation]

	if relation == TacGasAssetEnum.TargetRelation.Enemy and data.campId == campId or relation == TacGasAssetEnum.TargetRelation.Ally and data.campId ~= campId or filter.chessType and filter.chessType ~= data.chessType or filter.excludedUid == data.uid or filter.excludedUids and filter.excludedUids[data.uid] or reserved and reserved[data.uid] then
		return false
	end

	if filter.requireMissingHp then
		local hp = actor.attr:getValue(TacGasAssetEnum.Attribute.Hp)

		if hp <= 0 or hp >= actor.attr:getValue(TacGasAssetEnum.Attribute.MaxHp) then
			return false
		end
	end

	return not filter.excludedTag or not actor.tag:hasTag(filter.excludedTag)
end

function TacTargetQuery:_filterCandidates(candidates, filter)
	local excludedUid, excludedUids, excludedTag = filter.excludedUid, filter.excludedUids, filter.excludedTag
	local requireMissingHp = filter.requireMissingHp
	local actors, count = self._actors, 0
	local reserved = filter.excludedReservation and self._targetReservations[filter.excludedReservation]
	local attributes = TacGasAssetEnum.Attribute

	for index = 1, #candidates do
		local actor = candidates[index].actor
		local uid = actor.data.uid

		if uid ~= excludedUid and (not excludedUids or not excludedUids[uid]) and (not reserved or not reserved[uid]) and (not excludedTag or not actor.tag:hasTag(excludedTag)) then
			local hp = requireMissingHp and actor.attr:getValue(attributes.Hp)

			if not requireMissingHp or hp > 0 and hp < actor.attr:getValue(attributes.MaxHp) then
				count = count + 1
				actors[count] = actor
			end
		end
	end

	for index = count + 1, #actors do
		actors[index] = nil
	end

	return actors
end

function TacTargetQuery:_circleCandidates(campId, filter, x, z, radius)
	local grid = self.world.spatialGrid

	if not radius then
		return grid:queryTargetAABB(campId, filter.relation, filter.chessType)
	end

	return grid:queryTargetAABB(campId, filter.relation, filter.chessType, x - radius, z - radius, x + radius, z + radius)
end

function TacTargetQuery:_circleCandidatesDirect(campId, filter, x, z, radius)
	local grid = self.world.spatialGrid

	if not radius then
		return grid:queryTargetAABBDirect(campId, filter.relation, filter.chessType)
	end

	return grid:queryTargetAABBDirect(campId, filter.relation, filter.chessType, x - radius, z - radius, x + radius, z + radius)
end

function TacTargetQuery:_collectShape(campId, shape, x, z, dx, dz, scale, filter, limit, output)
	output = output or self._targets

	tabletool.clear(output)

	local minX, minZ, maxX, maxZ = shape:getAABB(x, z, dx, dz, scale)
	local count = 0

	if minX then
		local candidates, candidateCount = self.world.spatialGrid:queryTargetAABBDirect(campId, filter.relation, filter.chessType, minX, minZ, maxX, maxZ)

		if candidateCount > 0 then
			local excludedUid, excludedUids, excludedTag = filter.excludedUid, filter.excludedUids, filter.excludedTag
			local reserved = filter.excludedReservation and self._targetReservations[filter.excludedReservation]
			local requireMissingHp = filter.requireMissingHp
			local hasDynamicFilter = excludedUid ~= nil or excludedUids ~= nil or reserved ~= nil or excludedTag ~= nil or requireMissingHp
			local attributes = TacGasAssetEnum.Attribute

			for index = 1, candidateCount do
				local proxy = candidates[index]
				local actor = proxy.actor
				local data = actor.data
				local eligible = true

				if hasDynamicFilter then
					local uid = data.uid

					if uid == excludedUid or excludedUids and excludedUids[uid] or reserved and reserved[uid] or excludedTag and actor.tag:hasTag(excludedTag) then
						eligible = false
					elseif requireMissingHp then
						local hp = actor.attr:getValue(attributes.Hp)

						eligible = hp > 0 and hp < actor.attr:getValue(attributes.MaxHp)
					end
				end

				if eligible then
					local forward = limit and (data.x - x) * dx + (data.z - z) * dz

					if (not limit or forward > 0) and shape:overlapsCircle(x, z, dx, dz, data.x, data.z, proxy.radius, scale) then
						if limit then
							count = self:_insertNearest(output, count, actor, forward, limit)
						else
							count = count + 1
							output[count] = actor
						end
					end
				end
			end
		end
	end

	if not limit and count > 1 and not filter.unsorted then
		table.sort(output, self._sortUid)
	end

	return output
end

function TacTargetQuery:_insertNearest(output, count, actor, score, limit)
	local scores = self._scores

	if limit == 0 then
		return 0
	end

	if count == limit and (score > scores[count] or scores[count] == score and output[count].data.uid < actor.data.uid) then
		return count
	end

	local index = count + 1

	while index > 1 do
		local previous = index - 1

		if score > scores[previous] or scores[previous] == score and output[previous].data.uid < actor.data.uid then
			break
		end

		if index <= limit then
			output[index], scores[index] = output[previous], scores[previous]
		end

		index = previous
	end

	if index <= limit then
		output[index], scores[index] = actor, score
	end

	return math.min(count + 1, limit)
end

function TacTargetQuery._sortUid(a, b)
	return a.data.uid < b.data.uid
end

return TacTargetQuery
