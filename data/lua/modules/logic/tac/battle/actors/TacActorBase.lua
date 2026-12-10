-- chunkname: @modules/logic/tac/battle/actors/TacActorBase.lua

module("modules.logic.tac.battle.actors.TacActorBase", package.seeall)

local TacActorBase = class("TacActorBase", QComponent)

function TacActorBase:destroy(delay)
	self:cancelTask(self._destroy, self)

	if delay and delay > 0 then
		self:runDelay(self._destroy, self, delay)

		return
	end

	self:_destroy()
end

function TacActorBase:_destroy()
	self.world.actorMgr:destroyActor(self)
end

function TacActorBase:getForwardX()
	return self.data.flipX and 1 or -1
end

return TacActorBase
