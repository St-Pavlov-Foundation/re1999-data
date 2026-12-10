-- chunkname: @modules/logic/tac/battle/gas/components/TacDamageAbsorptionComponent.lua

module("modules.logic.tac.battle.gas.components.TacDamageAbsorptionComponent", package.seeall)

local TacDamageAbsorptionComponent = class("TacDamageAbsorptionComponent", QComponent)

function TacDamageAbsorptionComponent:onInitData()
	self._absorbers = {}
	self._absorbDepth = 0
	self._hasRemovedSlot = false
end

function TacDamageAbsorptionComponent:onDisable()
	tabletool.clear(self._absorbers)

	self._absorbDepth = 0
	self._hasRemovedSlot = false
end

function TacDamageAbsorptionComponent:onRelease()
	self._absorbers = nil

	TacDamageAbsorptionComponent.super.onRelease(self)
end

function TacDamageAbsorptionComponent:addAbsorber(absorber)
	assert(absorber and absorber.absorbDamage, "伤害吸收源必须实现absorbDamage")

	if not tabletool.indexOf(self._absorbers, absorber) then
		self._absorbers[#self._absorbers + 1] = absorber
	end
end

function TacDamageAbsorptionComponent:removeAbsorber(absorber)
	local index = tabletool.indexOf(self._absorbers, absorber)

	if not index then
		return
	end

	if self._absorbDepth > 0 then
		self._absorbers[index] = false
		self._hasRemovedSlot = true
	else
		table.remove(self._absorbers, index)
	end
end

function TacDamageAbsorptionComponent:absorbDamage(damage)
	local absorbers = self._absorbers
	local depth = self._absorbDepth

	self._absorbDepth = depth + 1

	for index = 1, #absorbers do
		if damage <= 0 then
			break
		end

		local absorber = absorbers[index]

		if absorber and not absorber.isDispose then
			damage = absorber:absorbDamage(damage)
		end
	end

	self._absorbDepth = depth

	if depth == 0 and self._hasRemovedSlot then
		self:_compact()
	end

	return damage
end

function TacDamageAbsorptionComponent:_compact()
	local absorbers = self._absorbers
	local count = #absorbers
	local writeIndex = 1

	for readIndex = 1, count do
		local absorber = absorbers[readIndex]

		if absorber then
			absorbers[writeIndex] = absorber
			writeIndex = writeIndex + 1
		end
	end

	for index = writeIndex, count do
		absorbers[index] = nil
	end

	self._hasRemovedSlot = false
end

return TacDamageAbsorptionComponent
