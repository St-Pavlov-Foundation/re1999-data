-- chunkname: @modules/logic/tac/battle/system/spatialgrid/TacSpatialGridProxy.lua

module("modules.logic.tac.battle.system.spatialgrid.TacSpatialGridProxy", package.seeall)

local TacSpatialGridProxy = class("TacSpatialGridProxy")

function TacSpatialGridProxy:ctor(actor, radius)
	self.actor = actor
	self.radius = radius

	local data = actor.data

	self.x = data.x
	self.z = data.z
	self._minCellX = nil
	self._maxCellX = nil
	self._minCellZ = nil
	self._maxCellZ = nil
	self.index = 0
	self.cellKeys = {}
end

return TacSpatialGridProxy
