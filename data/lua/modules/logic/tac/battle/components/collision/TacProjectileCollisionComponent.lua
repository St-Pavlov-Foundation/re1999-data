-- chunkname: @modules/logic/tac/battle/components/collision/TacProjectileCollisionComponent.lua

module("modules.logic.tac.battle.components.collision.TacProjectileCollisionComponent", package.seeall)

local TacProjectileCollisionComponent = class("TacProjectileCollisionComponent", QComponent)

function TacProjectileCollisionComponent:onInitData()
	self._shape = self.parent.data.config.collision
	self._hitPool = {}
	self._hits = {}
end

function TacProjectileCollisionComponent:onSetData(campId)
	self._campId = campId
end

function TacProjectileCollisionComponent:onDisable()
	self._campId = nil

	tabletool.clear(self._hits)
end

function TacProjectileCollisionComponent:onRelease()
	self._shape = nil
	self._hitPool = nil
	self._hits = nil
end

function TacProjectileCollisionComponent:collectHits(startX, startZ, endX, endZ, excludedUids)
	local deltaX, deltaZ = endX - startX, endZ - startZ
	local distance = math.sqrt(deltaX * deltaX + deltaZ * deltaZ)
	local directionX, directionZ

	if distance > 0 then
		directionX, directionZ = deltaX / distance, deltaZ / distance
	else
		local data = self.parent.data
		local directionLength = math.sqrt(data.directionX * data.directionX + data.directionZ * data.directionZ)

		directionX, directionZ = 1, 0

		if directionLength > 0 then
			directionX, directionZ = data.directionX / directionLength, data.directionZ / directionLength
		end
	end

	local shape = self._shape
	local scale = self.parent.data.config.scale or 1
	local minX, minZ, maxX, maxZ = shape:getAABB(startX, startZ, directionX, directionZ, scale)

	minX, minZ = minX + math.min(deltaX, 0), minZ + math.min(deltaZ, 0)
	maxX, maxZ = maxX + math.max(deltaX, 0), maxZ + math.max(deltaZ, 0)

	local candidates, candidateCount = self.world.spatialGrid:queryTargetAABBDirect(self._campId, TacGasAssetEnum.TargetRelation.Enemy, nil, minX, minZ, maxX, maxZ)
	local hits, hitPool, count = self._hits, self._hitPool, 0

	for index = 1, candidateCount do
		local proxy = candidates[index]
		local data = proxy.actor.data

		if not excludedUids[data.uid] then
			local radius = proxy.radius
			local padRadius = radius + 1e-05

			if minX <= data.x + padRadius and maxX >= data.x - padRadius and minZ <= data.z + padRadius and maxZ >= data.z - padRadius then
				local fraction = shape:sweepCircle(startX, startZ, directionX, directionZ, distance, data.x, data.z, radius, scale)

				if fraction then
					count = count + 1

					local hit = hitPool[count]

					if not hit then
						hit = {}
						hitPool[count] = hit
					end

					hit.uid, hit.fraction = data.uid, fraction
					hits[count] = hit
				end
			end
		end
	end

	for index = count + 1, #hits do
		hits[index] = nil
	end

	if count > 1 then
		table.sort(hits, self._compareHits)
	end

	return hits
end

function TacProjectileCollisionComponent._compareHits(a, b)
	if a.fraction == b.fraction then
		return a.uid < b.uid
	end

	return a.fraction < b.fraction
end

return TacProjectileCollisionComponent
