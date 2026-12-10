-- chunkname: @modules/logic/tac/battle/components/TacTagComponent.lua

module("modules.logic.tac.battle.components.TacTagComponent", package.seeall)

local TacTagComponent = class("TacTagComponent", QComponent)

TacTagComponent._tagSeparator = string.byte(".")
TacTagComponent._parentTagCache = {}

function TacTagComponent:onInitData()
	self._tag = {}
	self._tagWithParent = {}
	self._distinctTagCount = {}
	self._pendingTags = {}
	self._pendingOldCounts = {}
	self._pendingNewCounts = {}
	self._pendingCount = 0
	self._batchIndex = {}
	self._dispatchEpoch = 0
end

function TacTagComponent:onSetData(tags)
	if tags then
		self:addTags(tags)
	end
end

function TacTagComponent:onDisable()
	self._dispatchEpoch = self._dispatchEpoch + 1

	tabletool.clear(self._tag)
	tabletool.clear(self._tagWithParent)
	tabletool.clear(self._distinctTagCount)
	tabletool.clear(self._pendingTags)
	tabletool.clear(self._pendingOldCounts)
	tabletool.clear(self._pendingNewCounts)
	tabletool.clear(self._batchIndex)

	self._pendingCount = 0
end

function TacTagComponent:onRelease()
	self._tag = nil
	self._tagWithParent = nil
	self._distinctTagCount = nil
	self._pendingTags = nil
	self._pendingOldCounts = nil
	self._pendingNewCounts = nil
	self._batchIndex = nil
	self._pendingCount = nil
	self._dispatchEpoch = nil
end

function TacTagComponent.getParentTag(tag)
	local cache = TacTagComponent._parentTagCache
	local parentTag = cache[tag]

	if parentTag == nil then
		parentTag = string.match(tag, "^(.*)%.") or false
		cache[tag] = parentTag
	end

	return parentTag
end

function TacTagComponent.matchesTag(tag, queryTag)
	return tag == queryTag or string.byte(tag, #queryTag + 1) == TacTagComponent._tagSeparator and string.find(tag, queryTag, 1, true) == 1
end

function TacTagComponent.matchesTagQuery(tags, requiredTag, excludedTag)
	if not tags or not requiredTag then
		return false
	end

	local matches = false

	for _, tag in ipairs(tags) do
		if excludedTag and TacTagComponent.matchesTag(tag, excludedTag) then
			return false
		end

		matches = matches or TacTagComponent.matchesTag(tag, requiredTag)

		if matches and not excludedTag then
			return true
		end
	end

	return matches
end

function TacTagComponent.buildStaticTagSet(tags)
	if not tags or #tags == 0 then
		return false
	end

	local tagSet = {}

	for _, tag in ipairs(tags) do
		local current = tag

		while current do
			tagSet[current] = true
			current = TacTagComponent.getParentTag(current)
		end
	end

	return tagSet
end

function TacTagComponent:addTag(tag)
	local startIndex = self._pendingCount + 1

	self:_updateTagCount(tag, 1, false)
	self:_dispatchTagChanges(startIndex)
end

function TacTagComponent:addTags(tags)
	self:_updateTags(tags, 1)
end

function TacTagComponent:removeTag(tag)
	local startIndex = self._pendingCount + 1

	self:_updateTagCount(tag, -1, false)
	self:_dispatchTagChanges(startIndex)
end

function TacTagComponent:removeTags(tags)
	self:_updateTags(tags, -1)
end

function TacTagComponent:hasTag(tag)
	return (self._tagWithParent[tag] or 0) > 0
end

function TacTagComponent:getTagCount(tag)
	return self._tagWithParent[tag] or 0
end

function TacTagComponent:getDistinctTagCount(tag)
	return self._distinctTagCount[tag] or 0
end

function TacTagComponent:_updateTags(tags, delta)
	local startIndex = self._pendingCount + 1

	for _, explicitTag in ipairs(tags) do
		self:_updateTagCount(explicitTag, delta, true)
	end

	local endIndex = self._pendingCount

	if endIndex < startIndex then
		return
	end

	local pendingTags = self._pendingTags
	local newCounts = self._pendingNewCounts
	local tagWithParent = self._tagWithParent
	local batchIndex = self._batchIndex

	for index = startIndex, endIndex do
		local tag = pendingTags[index]

		batchIndex[tag] = nil
		newCounts[index] = tagWithParent[tag] or 0
	end

	self:_dispatchTagChanges(startIndex)
end

function TacTagComponent:_updateTagCount(tag, delta, isBatch)
	local explicitCount = self._tag[tag] or 0

	if delta < 0 and explicitCount == 0 then
		return
	end

	local newExplicitCount = explicitCount + delta

	self._tag[tag] = newExplicitCount > 0 and newExplicitCount or nil

	local distinctDelta = 0

	if explicitCount == 0 and newExplicitCount > 0 then
		distinctDelta = 1
	elseif explicitCount > 0 and newExplicitCount == 0 then
		distinctDelta = -1
	end

	local pendingTags = self._pendingTags
	local oldCounts = self._pendingOldCounts
	local newCounts = self._pendingNewCounts
	local pendingCount = self._pendingCount
	local tagWithParent = self._tagWithParent
	local distinctCounts = self._distinctTagCount
	local batchIndex = isBatch and self._batchIndex or nil

	while tag do
		local count = tagWithParent[tag] or 0
		local newCount = count + delta

		tagWithParent[tag] = newCount > 0 and newCount or nil

		if distinctDelta ~= 0 then
			local distinctCount = (distinctCounts[tag] or 0) + distinctDelta

			distinctCounts[tag] = distinctCount > 0 and distinctCount or nil
		end

		if batchIndex then
			if not batchIndex[tag] then
				pendingCount = pendingCount + 1
				pendingTags[pendingCount] = tag
				oldCounts[pendingCount] = count
				batchIndex[tag] = pendingCount
			end
		else
			pendingCount = pendingCount + 1
			pendingTags[pendingCount] = tag
			oldCounts[pendingCount] = count
			newCounts[pendingCount] = newCount
		end

		tag = TacTagComponent.getParentTag(tag)
	end

	self._pendingCount = pendingCount
end

function TacTagComponent:_dispatchTagChanges(startIndex)
	local endIndex = self._pendingCount

	if endIndex < startIndex then
		return
	end

	local pendingTags = self._pendingTags
	local oldCounts = self._pendingOldCounts
	local newCounts = self._pendingNewCounts
	local eventType = TacBattleEnum.GameplayTagEventType
	local epoch = self._dispatchEpoch

	for index = startIndex, endIndex do
		if self._dispatchEpoch ~= epoch then
			return
		end

		local tag = pendingTags[index]
		local oldCount = oldCounts[index]
		local newCount = newCounts[index]

		pendingTags[index] = nil
		oldCounts[index] = nil
		newCounts[index] = nil

		if newCount ~= oldCount then
			local eventName = TacBattleEvent.getOnGameplayTagEvent(tag, eventType.AnyCountChange)

			self.parent:dispatchEvent(eventName, tag, newCount)

			if self._dispatchEpoch ~= epoch then
				return
			end

			if oldCount == 0 ~= (newCount == 0) then
				local changeType = newCount > 0 and eventType.Added or eventType.Removed

				eventName = TacBattleEvent.getOnGameplayTagEvent(tag, changeType)

				self.parent:dispatchEvent(eventName, tag, newCount)
			end
		end
	end

	if self._dispatchEpoch == epoch then
		self._pendingCount = startIndex - 1
	end
end

return TacTagComponent
