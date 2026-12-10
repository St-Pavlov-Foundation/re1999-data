-- chunkname: @modules/logic/versionactivity4_2/aisling/model/AislingEntityMo.lua

module("modules.logic.versionactivity4_2.aisling.model.AislingEntityMo", package.seeall)

local AislingEntityMo = class("AislingEntityMo")

function AislingEntityMo:ctor(x, y)
	self.x = x or 0
	self.y = y or 0
	self.dir = nil
	self.nextDir = nil
	self.stepSeconds = 0
	self._moveTimer = 0
end

function AislingEntityMo:setCell(x, y)
	self.x = x
	self.y = y
end

function AislingEntityMo:getCell()
	return self.x, self.y
end

function AislingEntityMo:setDirection(direction)
	self.dir = direction
end

function AislingEntityMo:getDirection()
	return self.dir
end

function AislingEntityMo:setNextDirection(direction)
	self.nextDir = direction
end

function AislingEntityMo:getNextDirection()
	return self.nextDir
end

function AislingEntityMo:setStepSeconds(seconds)
	self.stepSeconds = seconds or 0
end

function AislingEntityMo:resetMoveTimer()
	self._moveTimer = 0
end

function AislingEntityMo:addMoveTime(dt)
	if self.stepSeconds <= 0 or not dt or dt <= 0 then
		return 0
	end

	self._moveTimer = self._moveTimer + dt

	local stepCount = math.floor(self._moveTimer / self.stepSeconds)

	if stepCount > 0 then
		self._moveTimer = self._moveTimer - stepCount * self.stepSeconds
	end

	return stepCount
end

return AislingEntityMo
