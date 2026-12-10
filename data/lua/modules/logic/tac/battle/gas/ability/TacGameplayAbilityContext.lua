-- chunkname: @modules/logic/tac/battle/gas/ability/TacGameplayAbilityContext.lua

module("modules.logic.tac.battle.gas.ability.TacGameplayAbilityContext", package.seeall)

local TacGameplayAbilityContext = class("TacGameplayAbilityContext")

function TacGameplayAbilityContext:ctor(spec, caster, targetUid)
	if spec then
		self:setData(spec, caster, targetUid)
	end
end

function TacGameplayAbilityContext:setData(spec, caster, targetUid)
	self.spec = spec
	self.caster = caster
	self.targetUid = targetUid
	self.targetDirectionX = nil
	self.targetDirectionZ = nil

	if targetUid then
		local targetActor = caster.world.targetQuery:getAliveActor(targetUid)

		if targetActor then
			local casterX, casterZ = caster.data:getPositionXZ()
			local targetX, targetZ = targetActor.data:getPositionXZ()
			local deltaX = targetX - casterX
			local deltaZ = targetZ - casterZ
			local lengthSqr = deltaX * deltaX + deltaZ * deltaZ

			if lengthSqr > 0 then
				local inverseLength = 1 / math.sqrt(lengthSqr)

				self.targetDirectionX = deltaX * inverseLength
				self.targetDirectionZ = deltaZ * inverseLength
			end
		end
	end
end

function TacGameplayAbilityContext:clear()
	self.spec = nil
	self.caster = nil
	self.targetUid = nil
	self.targetDirectionX = nil
	self.targetDirectionZ = nil
end

return TacGameplayAbilityContext
