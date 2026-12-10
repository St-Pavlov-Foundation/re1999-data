-- chunkname: @modules/logic/tac/battle/gas/attribute/TacAttributeComponent.lua

module("modules.logic.tac.battle.gas.attribute.TacAttributeComponent", package.seeall)

local TacAttributeComponent = class("TacAttributeComponent", QComponent)

function TacAttributeComponent:onInitData()
	self._layout = nil
	self._baseValues = {}
	self._values = {}
	self._maxValues = {}
	self._attrModHead = {}
	self._isDirty = {}
	self._dirtyList = {}
	self._dirtyCount = 0
	self._pendingOldValues = {}
	self._pendingList = {}
	self._pendingCount = 0
	self._isFlushing = false
	self._modAttr = {}
	self._modType = {}
	self._modValue = {}
	self._modPrev = {}
	self._modNext = {}
	self._modifierCapacity = 0
	self._freeHandles = {}
	self._freeHandleCount = 0
end

function TacAttributeComponent:onSetData()
	local layout = TacBattleConfig.instance:getAttributeLayout()

	self._layout = layout

	for handle = 1, self._modifierCapacity do
		self._modAttr[handle] = nil
	end

	self._modifierCapacity = 0
	self._freeHandleCount = 0
	self._dirtyCount = 0
	self._pendingCount = 0
	self._isFlushing = false

	local attrConfig = self.parent.data.attrConfig
	local initialFields = layout.initialFields
	local initialConstants = layout.initialConstants
	local maxValues = layout.maxValues

	for _, attributeId in ipairs(layout.attributeIds) do
		local field = initialFields[attributeId]

		self._maxValues[attributeId] = maxValues[attributeId]
		self._attrModHead[attributeId] = 0
		self._values[attributeId] = 0
		self._isDirty[attributeId] = false
		self._pendingOldValues[attributeId] = nil

		self:_setBaseValue(attributeId, field and attrConfig[field] or initialConstants[attributeId])
		self:_markChanged(attributeId)
	end

	self:_recomputeDirty()
	self:_clearPending()
end

function TacAttributeComponent:onDisable()
	self:_clearDirty()
	self:_clearPending()
end

function TacAttributeComponent:onRelease()
	self._layout = nil
	self._baseValues = nil
	self._values = nil
	self._maxValues = nil
	self._attrModHead = nil
	self._isDirty = nil
	self._dirtyList = nil
	self._pendingOldValues = nil
	self._pendingList = nil
	self._modAttr = nil
	self._modType = nil
	self._modValue = nil
	self._modPrev = nil
	self._modNext = nil
	self._freeHandles = nil

	TacAttributeComponent.super.onRelease(self)
end

function TacAttributeComponent:getValue(attributeId)
	local value = self._values[attributeId]

	if value then
		return value
	end

	logError("访问未拥有的属性，id:" .. tostring(attributeId), 2)
end

function TacAttributeComponent:getBaseValue(attributeId)
	local value = self._baseValues[attributeId]

	if value then
		return value
	end

	logError("访问未拥有的属性，id:" .. tostring(attributeId), 2)
end

function TacAttributeComponent:getLimits(attributeId)
	if self._layout.hasAttribute[attributeId] then
		return self._layout.minValues[attributeId], self._maxValues[attributeId]
	end

	logError("访问未拥有的属性，id:" .. tostring(attributeId), 2)
end

function TacAttributeComponent:getAttributeIds()
	return self._layout.attributeIds
end

function TacAttributeComponent.evaluate(baseValue, basePercent, baseFixed, percent, fixed, minValue, maxValue)
	local modifiedBase = baseValue * (1 + basePercent) + baseFixed
	local value = modifiedBase * (1 + percent) + fixed

	return math.min(math.max(value, minValue), maxValue)
end

function TacAttributeComponent.truncDisplayValue(value)
	local tolerance = TacBattleEnum.AttrDisplayTolerance

	if value >= 0 then
		return math.floor(value + tolerance)
	end

	return math.ceil(value - tolerance)
end

function TacAttributeComponent:initHp()
	local hp = TacGasAssetEnum.Attribute.Hp
	local maxHp = math.max(self._maxValues[hp], self._layout.minValues[hp])

	self._baseValues[hp] = maxHp
	self._values[hp] = maxHp
end

function TacAttributeComponent:applyBaseModifier(attributeId, modifierType, value)
	local oldValue = self._values[attributeId]

	if oldValue == nil then
		logError("访问未拥有的属性，id:" .. tostring(attributeId), 2)

		return
	end

	local layout = self._layout
	local baseValue = self._baseValues[attributeId]
	local types = TacGasAssetEnum.AttributeModifierType

	if modifierType == types.Percent or modifierType == types.BasePercent then
		value = baseValue * value
	end

	local newBase = baseValue + value
	local isDirect = layout.isDirect[attributeId]

	if isDirect then
		newBase = math.min(math.max(newBase, layout.minValues[attributeId]), self._maxValues[attributeId])
	end

	self._baseValues[attributeId] = newBase

	if isDirect and not layout.limitFollowers[attributeId] and not self._isFlushing and self._pendingCount == 0 then
		self._values[attributeId] = newBase

		if newBase ~= oldValue then
			self._isFlushing = true

			self.parent:dispatchEvent(layout.eventNames[attributeId], newBase, oldValue)

			self._isFlushing = false

			if self._pendingCount > 0 then
				self:_flushNotifications()
			end
		end

		return oldValue, newBase
	end

	self:_markChanged(attributeId)
	self:_recomputeDirty()

	local newValue = self._values[attributeId]

	self:_flushNotifications()

	return oldValue, newValue
end

function TacAttributeComponent:applyBaseModifiers(modifiers, first, last)
	first = first or 1
	last = last or #modifiers

	self:_checkAttributes(modifiers, first, last)

	for index = first, last do
		local modifier = modifiers[index]

		self:_modifyBase(modifier.attribute, modifier.modifierType, modifier.value)
	end

	self:_commit()
end

function TacAttributeComponent:applyModifiers(modifierInfos, magnitudes, scale, handles)
	local count = #modifierInfos

	if count == 0 then
		return
	end

	self:_checkAttributes(modifierInfos, 1, count)

	local changed = false

	for index = 1, count do
		local magnitude = magnitudes[index]
		local handle = handles[index]

		if magnitude ~= nil then
			local modifierInfo = modifierInfos[index]
			local modifierChanged

			handle, modifierChanged = self:_setModifier(handle, modifierInfo.attribute, modifierInfo.modifierType, magnitude * scale)
			handles[index] = handle

			if modifierChanged then
				changed = true
			end
		elseif handle then
			self:_releaseModifier(handle)

			handles[index] = nil
			changed = true
		end
	end

	if changed then
		self:_commit()
	end
end

function TacAttributeComponent:removeModifiers(handles, slotCount)
	local count = slotCount or #handles

	if count == 0 then
		return
	end

	for index = count, 1, -1 do
		local handle = handles[index]

		if handle then
			self:_releaseModifier(handle)

			handles[index] = nil
		end
	end

	if self._dirtyCount > 0 then
		self:_commit()
	end
end

function TacAttributeComponent:getModifierCapacity()
	return self._modifierCapacity
end

function TacAttributeComponent:getModifier(handle)
	local attributeId = self._modAttr[handle]

	if handle > self._modifierCapacity or not attributeId then
		return
	end

	return attributeId, self._modType[handle], self._modValue[handle]
end

function TacAttributeComponent:_checkAttributes(modifiers, first, last)
	local hasAttribute = self._layout.hasAttribute

	for index = first, last do
		local attributeId = modifiers[index].attribute

		if not hasAttribute[attributeId] then
			logError("访问未拥有的属性，id:" .. tostring(attributeId), 3)
		end
	end
end

function TacAttributeComponent:_modifyBase(attributeId, modifierType, value)
	local baseValue = self._baseValues[attributeId]
	local types = TacGasAssetEnum.AttributeModifierType

	if modifierType == types.Percent or modifierType == types.BasePercent then
		value = baseValue * value
	end

	self:_setBaseValue(attributeId, baseValue + value)
	self:_markChanged(attributeId)
end

function TacAttributeComponent:_setBaseValue(attributeId, value)
	local layout = self._layout

	if layout.isDirect[attributeId] then
		value = math.min(math.max(value, layout.minValues[attributeId]), self._maxValues[attributeId])
	end

	self._baseValues[attributeId] = value
end

function TacAttributeComponent:_setModifier(handle, attributeId, modifierType, value)
	if handle then
		local oldAttr = self._modAttr[handle]

		if oldAttr == attributeId and self._modType[handle] == modifierType and self._modValue[handle] == value then
			return handle, false
		end

		if oldAttr ~= attributeId then
			self:_unlinkModifier(handle, oldAttr)
			self:_markChanged(oldAttr)

			self._modAttr[handle] = attributeId

			self:_linkModifier(handle, attributeId)
		end
	else
		handle = self:_acquireHandle()
		self._modAttr[handle] = attributeId

		self:_linkModifier(handle, attributeId)
	end

	self._modType[handle] = modifierType
	self._modValue[handle] = value

	self:_markChanged(attributeId)

	return handle, true
end

function TacAttributeComponent:_releaseModifier(handle)
	local attributeId = self._modAttr[handle]

	if handle > self._modifierCapacity or not attributeId then
		logError("移除了未持有的属性修正，handle:" .. tostring(handle))

		return
	end

	self:_unlinkModifier(handle, attributeId)

	self._modAttr[handle] = nil

	local freeCount = self._freeHandleCount + 1

	self._freeHandleCount = freeCount
	self._freeHandles[freeCount] = handle

	self:_markChanged(attributeId)
end

function TacAttributeComponent:_acquireHandle()
	local freeCount = self._freeHandleCount

	if freeCount > 0 then
		self._freeHandleCount = freeCount - 1

		return self._freeHandles[freeCount]
	end

	local capacity = self._modifierCapacity + 1

	self._modifierCapacity = capacity

	return capacity
end

function TacAttributeComponent:_linkModifier(handle, attributeId)
	local head = self._attrModHead[attributeId] or 0

	self._modPrev[handle] = 0
	self._modNext[handle] = head

	if head ~= 0 then
		self._modPrev[head] = handle
	end

	self._attrModHead[attributeId] = handle
end

function TacAttributeComponent:_unlinkModifier(handle, attributeId)
	local prevHandle = self._modPrev[handle]
	local nextHandle = self._modNext[handle]

	if prevHandle ~= 0 then
		self._modNext[prevHandle] = nextHandle
	else
		self._attrModHead[attributeId] = nextHandle
	end

	if nextHandle ~= 0 then
		self._modPrev[nextHandle] = prevHandle
	end

	self._modPrev[handle] = 0
	self._modNext[handle] = 0
end

function TacAttributeComponent:_markChanged(attributeId)
	if self._pendingOldValues[attributeId] == nil then
		self._pendingOldValues[attributeId] = self._values[attributeId]

		local pendingCount = self._pendingCount + 1

		self._pendingCount = pendingCount
		self._pendingList[pendingCount] = attributeId
	end

	if not self._isDirty[attributeId] then
		self._isDirty[attributeId] = true

		local dirtyCount = self._dirtyCount + 1

		self._dirtyCount = dirtyCount
		self._dirtyList[dirtyCount] = attributeId
	end
end

function TacAttributeComponent:_commit()
	self:_recomputeDirty()
	self:_flushNotifications()
end

function TacAttributeComponent:_recomputeDirty()
	local dirtyList = self._dirtyList
	local isDirty = self._isDirty
	local index = 1

	while index <= self._dirtyCount do
		local attributeId = dirtyList[index]

		dirtyList[index] = nil
		index = index + 1

		if isDirty[attributeId] then
			self:_recompute(attributeId)
		end
	end

	self._dirtyCount = 0
end

function TacAttributeComponent:_recompute(attributeId)
	self._isDirty[attributeId] = false

	local layout = self._layout
	local handle = self._attrModHead[attributeId]
	local value

	if handle == 0 then
		value = math.min(math.max(self._baseValues[attributeId], layout.minValues[attributeId]), self._maxValues[attributeId])
	else
		value = self:_evaluateWithModifiers(attributeId, handle)
	end

	self._values[attributeId] = value

	local followers = layout.limitFollowers[attributeId]

	if followers then
		for index = 1, #followers do
			self:_setMaxValue(followers[index], value)
		end
	end
end

function TacAttributeComponent:_setMaxValue(attributeId, maxValue)
	local oldMax = self._maxValues[attributeId]

	if oldMax == maxValue then
		return
	end

	self._maxValues[attributeId] = maxValue

	if self._layout.isDirect[attributeId] then
		if maxValue < self._baseValues[attributeId] then
			self:_setBaseValue(attributeId, maxValue)
			self:_markChanged(attributeId)
		end
	else
		self:_markChanged(attributeId)
	end
end

function TacAttributeComponent:_evaluateWithModifiers(attributeId, handle)
	local basePercent, baseFixed, percent, fixed = 0, 0, 0, 0
	local modifierType = TacGasAssetEnum.AttributeModifierType
	local modType, modValue, modNext = self._modType, self._modValue, self._modNext

	while handle ~= 0 do
		local mType = modType[handle]
		local val = modValue[handle]

		if mType == modifierType.Percent then
			percent = percent + val
		elseif mType == modifierType.Fixed then
			fixed = fixed + val
		elseif mType == modifierType.BasePercent then
			basePercent = basePercent + val
		elseif mType == modifierType.BaseFixed then
			baseFixed = baseFixed + val
		end

		handle = modNext[handle]
	end

	return TacAttributeComponent.evaluate(self._baseValues[attributeId], basePercent, baseFixed, percent, fixed, self._layout.minValues[attributeId], self._maxValues[attributeId])
end

function TacAttributeComponent:_flushNotifications()
	if self._isFlushing or self._pendingCount == 0 then
		return
	end

	self._isFlushing = true

	local pendingList = self._pendingList
	local pendingOldValues = self._pendingOldValues
	local values = self._values
	local eventNames = self._layout.eventNames
	local parent = self.parent

	while self._pendingCount > 0 do
		local count = self._pendingCount
		local attributeId

		if count == 1 then
			attributeId = pendingList[1]
			pendingList[1] = nil
			self._pendingCount = 0
		else
			local minIndex = 1

			attributeId = pendingList[1]

			for index = 2, count do
				local id = pendingList[index]

				if id < attributeId then
					attributeId = id
					minIndex = index
				end
			end

			pendingList[minIndex] = pendingList[count]
			pendingList[count] = nil
			self._pendingCount = count - 1
		end

		local oldValue = pendingOldValues[attributeId]

		pendingOldValues[attributeId] = nil

		local newValue = values[attributeId]

		if newValue ~= oldValue then
			parent:dispatchEvent(eventNames[attributeId], newValue, oldValue)
		end
	end

	self._isFlushing = false
end

function TacAttributeComponent:_clearDirty()
	local dirtyList = self._dirtyList
	local isDirty = self._isDirty

	for index = 1, self._dirtyCount do
		isDirty[dirtyList[index]] = false
		dirtyList[index] = nil
	end

	self._dirtyCount = 0
end

function TacAttributeComponent:_clearPending()
	local pendingList = self._pendingList
	local pendingOldValues = self._pendingOldValues

	for index = 1, self._pendingCount do
		pendingOldValues[pendingList[index]] = nil
		pendingList[index] = nil
	end

	self._pendingCount = 0
end

return TacAttributeComponent
