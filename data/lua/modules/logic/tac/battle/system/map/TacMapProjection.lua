-- chunkname: @modules/logic/tac/battle/system/map/TacMapProjection.lua

module("modules.logic.tac.battle.system.map.TacMapProjection", package.seeall)

local TacMapProjection = class("TacMapProjection", QComponent)

function TacMapProjection:onInitData()
	self.sceneTiltAngle = 45

	local angle = math.rad(self.sceneTiltAngle)

	self.projectionSin = math.sin(angle)
	self.projectionCos = math.cos(angle)

	local depthOffset = TacBattleEnum.CameraDepthOffset
	local projectileDepth = self.world.mapMgr.gridMinZ * self.projectionCos - depthOffset.Foreground - depthOffset.Projectile

	self._projectileOffsetY = -self.projectionSin * projectileDepth
	self._projectileOffsetZ = self.projectionCos * projectileDepth
end

function TacMapProjection:onRelease()
	self.sceneTiltAngle = nil
	self.projectionSin = nil
	self.projectionCos = nil
	self._projectileOffsetY = nil
	self._projectileOffsetZ = nil
end

function TacMapProjection:projectPosition(x, y, z)
	return x, y * self.projectionCos, z + y * self.projectionSin
end

function TacMapProjection:projectProjectilePosition(x, y, z)
	local projectedY = y + z * self.projectionSin

	return x, projectedY * self.projectionCos + self._projectileOffsetY, projectedY * self.projectionSin + self._projectileOffsetZ
end

function TacMapProjection:unprojectPosition(x, y, z)
	y = y / self.projectionCos

	return x, y, z - y * self.projectionSin
end

function TacMapProjection:getProjectedDirectionAngle(x, y, z)
	return math.deg(math.atan2(y + z * self.projectionSin, x))
end

function TacMapProjection:screenToWorldPos(screenPos)
	local ray = CameraMgr.instance:getMainCamera():ScreenPointToRay(Vector3.New(screenPos.x, screenPos.y, 0))
	local origin = ray.origin
	local direction = ray.direction
	local distance = -origin.y / direction.y

	return origin.x + direction.x * distance, 0, origin.z + direction.z * distance
end

return TacMapProjection
