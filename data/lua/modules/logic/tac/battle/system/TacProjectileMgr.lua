-- chunkname: @modules/logic/tac/battle/system/TacProjectileMgr.lua

module("modules.logic.tac.battle.system.TacProjectileMgr", package.seeall)

local TacProjectileMgr = class("TacProjectileMgr", QComponent)

function TacProjectileMgr:onInitData()
	self._projectiles = {}
end

function TacProjectileMgr:tickPostPhysics(dt)
	local projectiles = self._projectiles
	local index = 1

	for _ = 1, 101 do
		local batchEnd = #projectiles

		while index <= batchEnd do
			local projectile = projectiles[index]

			if projectile:tick(dt) then
				table.remove(projectiles, index)

				batchEnd = batchEnd - 1

				projectile:destroy()
			else
				index = index + 1
			end
		end

		if index > #projectiles then
			return
		end
	end
end

function TacProjectileMgr:tickPresentation(dt)
	for _, projectile in ipairs(self._projectiles) do
		projectile.gameObject:tickPresentation(dt)
	end
end

function TacProjectileMgr:onDisable()
	self:clear()
end

function TacProjectileMgr:onRelease()
	self._projectiles = nil
end

function TacProjectileMgr:spawnProjectile(spawnParams)
	local projectile = self.world.actorMgr:spawnProjectileActor(spawnParams)

	table.insert(self._projectiles, projectile)

	local config = TacProjectileAsset[spawnParams.projectileType]

	if config and config.launchAudioId then
		self.world.audioSystem:playAudio(config.launchAudioId)
	end
end

function TacProjectileMgr:clear()
	for _, projectile in ipairs(self._projectiles) do
		projectile:destroy()
	end

	tabletool.clear(self._projectiles)
end

return TacProjectileMgr
