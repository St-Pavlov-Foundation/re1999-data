-- chunkname: @modules/logic/tac/pve/system/encounter/TacPveEncounter.lua

module("modules.logic.tac.pve.system.encounter.TacPveEncounter", package.seeall)

local TacPveEncounter = class("TacPveEncounter", QComponent)

function TacPveEncounter:onInitData(effects)
	self.eventRandomTroopId = effects and effects.eventRandomTroopId ~= 0 and effects.eventRandomTroopId or nil
	self._previewEncounterId = nil
	self._previewChessId = nil
	self._pendingSelection = nil
	self._mergeRule = nil
	self._drawCount = TacOuterConfig.instance:getConstValue(TacEnum.ConstId.PveEncounterDrawCount, true)
	self.choiceIds = {}
	self.encounterInfos = {}
	self._selectedEventGroups = {}

	if effects then
		self.choiceIds = tabletool.copy(effects.pendingEventEffectIds)

		if effects.eventEffectIds then
			for _, encounterId in ipairs(effects.eventEffectIds) do
				self:_createEncounterInfo(encounterId)
			end
		end
	end
end

function TacPveEncounter:onInitialize()
	self:addEventCb(self.world, TacPveEvent.OnChessMerge_TacPve, self._onMerge, self)

	for _, info in ipairs(self.encounterInfos) do
		self:_applyEncounter(info, true)
	end
end

function TacPveEncounter:onRelease()
	local pending = self._pendingSelection

	self._pendingSelection = nil
	self._mergeRule = nil

	self:clearRewardPreview()

	if pending and pending.callbackId then
		TeamAutoChessRpc.instance:removeCallbackById(pending.callbackId)
	end

	self.choiceIds = nil
	self.encounterInfos = nil
	self._selectedEventGroups = nil
end

function TacPveEncounter:generateChoices(candidates, totalWeight)
	self.choiceIds = {}

	while #self.choiceIds < self._drawCount and #candidates > 0 do
		local event = self:_drawEncounter(candidates, totalWeight)

		table.insert(self.choiceIds, event.id)

		totalWeight = totalWeight - event.weight

		for index = #candidates, 1, -1 do
			local candidate = candidates[index]

			if candidate.group == event.group then
				totalWeight = totalWeight - candidate.weight

				table.remove(candidates, index)
			end
		end
	end

	self.world.rpc:saveEventChoices(self.choiceIds)
end

function TacPveEncounter:drawRandomTroopId()
	if not self.eventRandomTroopId then
		self.eventRandomTroopId = self:consumePreviewChessId() or self.world.formation:drawRandomActorChessId()
	end

	return self.eventRandomTroopId
end

function TacPveEncounter:willSellInitialReward(encounterId)
	self:clearRewardPreview()

	local asset = TacPveConfig.instance:getEncounterBehaviorAsset(encounterId)

	if not asset then
		return false
	end

	local chessId

	for _, trigger in ipairs(asset.triggers) do
		if tabletool.indexOf(trigger.events, QTriggerEnum.Event.OnTriggerCreate) then
			for _, action in ipairs(trigger.actions) do
				if action[1] == TacActionEnum.Action.GainRandomChess then
					chessId = self.eventRandomTroopId or self.world.formation:drawRandomActorChessId()

					break
				elseif action[1] == TacActionEnum.Action.GainChess then
					chessId = action.param and action.param.chessId or self.world.formation:drawRandomActorChessId()

					break
				end
			end
		end

		if chessId then
			break
		end
	end

	if not chessId or TacBattleConfig.instance:getUnitConfig(chessId).type ~= TacEnum.ActorType.Actor then
		return false
	end

	self._previewEncounterId = encounterId
	self._previewChessId = chessId

	local extraCapacity = TacPveConfig.instance:getEncounterBonusCapacityById(encounterId)
	local slotIndex, gridIds = self.world.formation:getChessPlacement(chessId, extraCapacity)

	return not slotIndex and not gridIds
end

function TacPveEncounter:clearRewardPreview()
	self._previewEncounterId = nil
	self._previewChessId = nil
end

function TacPveEncounter:consumePreviewChessId()
	local chessId = self._previewChessId

	self._previewChessId = nil

	return chessId
end

function TacPveEncounter:enableMergeTraining(rule)
	self._mergeRule = rule

	local extInfo = self.world.extInfo

	extInfo:setMergeCount(extInfo.mergeCount % rule.count)
end

function TacPveEncounter:_onMerge()
	if not self._mergeRule then
		return
	end

	local extInfo = self.world.extInfo
	local mergeCount = extInfo.mergeCount + 1

	if mergeCount >= self._mergeRule.count and self.world.techMgr:grantTechnology(TacOuterConfig.instance:getTechConfig(self._mergeRule.techId)) then
		mergeCount = mergeCount - self._mergeRule.count
	end

	extInfo:setMergeCount(mergeCount)
end

function TacPveEncounter:hasEventEffect(eventId)
	for _, info in ipairs(self.encounterInfos) do
		if info.config.id == eventId then
			return true
		end
	end

	return false
end

function TacPveEncounter:isSelectionPending()
	return self._pendingSelection ~= nil
end

function TacPveEncounter:selectEncounter(encounterId)
	if self:isSelectionPending() or not self.choiceIds or not tabletool.indexOf(self.choiceIds, encounterId) or self.world.rpc:hasPendingEventChoice() then
		return
	end

	local selection = {
		encounterId = encounterId
	}

	self._pendingSelection = selection

	local goldBefore = self.world.currency.gold

	if self._previewEncounterId ~= encounterId then
		self:clearRewardPreview()
	end

	self.choiceIds = {}

	local info = self:_createEncounterInfo(encounterId)

	self:_applyEncounter(info, false)
	self:clearRewardPreview()

	selection.gainToken = math.max(0, self.world.currency.gold - goldBefore)
	selection.callbackId = self.world.rpc:completeEvent(encounterId, self._onCompleteEventReply, self)
end

function TacPveEncounter:_onCompleteEventReply(cmd, resultCode)
	local selection = self._pendingSelection

	if not selection or selection.rejected then
		return
	end

	if resultCode ~= 0 then
		selection.rejected = true
		selection.callbackId = nil

		TacController.instance:exitGame()

		return
	end

	self._pendingSelection = nil

	TacStatHelper.instance:sendPveEncounterFinish(selection.encounterId, selection.gainToken or 0)
	self.world:dispatchEvent(TacPveEvent.OnEncounterSelectFinish_TacPve)
end

function TacPveEncounter:grantEncounterForGM(encounterId)
	for _, info in ipairs(self.encounterInfos) do
		if info.config.id == encounterId then
			return false
		end
	end

	local info = self:_createEncounterInfo(encounterId)

	self:_applyEncounter(info, false)

	return true
end

function TacPveEncounter:_createEncounterInfo(encounterId)
	local config = TacOuterConfig.instance:getEventEffectConfig(encounterId)
	local info = TacPveEncounterInfo.New()

	info:init(config)
	table.insert(self.encounterInfos, info)

	self._selectedEventGroups[config.group] = true

	return info
end

function TacPveEncounter:_applyEncounter(info, isRestore)
	local asset = TacPveConfig.instance:getEncounterBehaviorAsset(info.config.id)

	if asset then
		self.world.behaviorMgr:addSource(info, asset, isRestore)
	end
end

function TacPveEncounter:removeEncounter(encounterId)
	for index, info in ipairs(self.encounterInfos) do
		if info.config.id == encounterId then
			table.remove(self.encounterInfos, index)
			self.world.behaviorMgr:removeSource(info)

			if encounterId == 60038 then
				self._mergeRule = nil

				self.world.extInfo:setMergeCount(0)
			elseif encounterId == 60142 then
				self.world.techMgr.freeTraining:clearPendingBySource(TacEnum.FreeTrainingSource.Encounter60142)
			end

			return
		end
	end
end

function TacPveEncounter:canGenerateChoices(poolId)
	local candidates = {}
	local totalWeight = 0

	for _, event in ipairs(TacPveConfig.instance.eventPools[poolId].events) do
		local config = TacOuterConfig.instance:getEventEffectConfig(event.id)

		if event.weight > 0 and not self._selectedEventGroups[config.group] then
			table.insert(candidates, {
				id = event.id,
				weight = event.weight,
				group = config.group
			})

			totalWeight = totalWeight + event.weight
		end
	end

	if #candidates > 0 then
		return candidates, totalWeight
	end
end

function TacPveEncounter:_drawEncounter(candidates, totalWeight)
	local weight = math.random() * totalWeight

	for index, event in ipairs(candidates) do
		if weight < event.weight then
			return table.remove(candidates, index)
		end

		weight = weight - event.weight
	end
end

return TacPveEncounter
