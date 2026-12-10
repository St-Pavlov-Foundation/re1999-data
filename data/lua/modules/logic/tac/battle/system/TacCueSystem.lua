-- chunkname: @modules/logic/tac/battle/system/TacCueSystem.lua

module("modules.logic.tac.battle.system.TacCueSystem", package.seeall)

local TacCueSystem = class("TacCueSystem", QComponent)

function TacCueSystem:onInitData()
	self._isCueOpen = PlayerPrefsHelper.getNumber(PlayerPrefsKey.TacBattleCueOpen, 1) == 1
	self._presentationCues = {}
	self._durationCues = {}
	self._nextExpireTimeS = math.huge
end

function TacCueSystem:tickDuration(elapsedTime)
	local dueTimeS = elapsedTime + 1e-07

	if dueTimeS < self._nextExpireTimeS then
		return
	end

	local cues = self._durationCues

	self._nextExpireTimeS = math.huge

	for index = #cues, 1, -1 do
		local cue = cues[index]

		if cue then
			local expireTimeS = cue._expireTimeS

			if expireTimeS <= dueTimeS then
				cue:_onExpired()
			elseif expireTimeS < self._nextExpireTimeS then
				self._nextExpireTimeS = expireTimeS
			end
		end
	end
end

function TacCueSystem:setCueOpen(isOpen)
	self._isCueOpen = isOpen
end

function TacCueSystem:isCueOpen()
	return self._isCueOpen
end

function TacCueSystem:tickPresentation()
	if not self._isCueOpen then
		return
	end

	local cues = self._presentationCues

	for index = #cues, 1, -1 do
		local cue = cues[index]

		if cue then
			cue:tickPresentation()
		end
	end
end

function TacCueSystem:onDisable()
	self:_clearList(self._presentationCues, "_presentationIndex")
	self:_clearList(self._durationCues, "_durationIndex")

	self._nextExpireTimeS = math.huge
end

function TacCueSystem:onRelease()
	if self._presentationCues then
		self:_clearList(self._presentationCues, "_presentationIndex")
	end

	if self._durationCues then
		self:_clearList(self._durationCues, "_durationIndex")
	end

	self._presentationCues = nil
	self._durationCues = nil
	self._nextExpireTimeS = nil
	self._isCueOpen = nil
end

function TacCueSystem:registerDurationCue(cue, expireTimeS)
	local list = self._durationCues

	if not list then
		return
	end

	cue._expireTimeS = expireTimeS

	self:_addToList(list, cue, "_durationIndex")

	if expireTimeS < self._nextExpireTimeS then
		self._nextExpireTimeS = expireTimeS
	end
end

function TacCueSystem:unregisterDurationCue(cue)
	self:_removeFromList(self._durationCues, cue, "_durationIndex")
end

function TacCueSystem:registerPresentationCue(cue)
	self:_addToList(self._presentationCues, cue, "_presentationIndex")
end

function TacCueSystem:unregisterPresentationCue(cue)
	self:_removeFromList(self._presentationCues, cue, "_presentationIndex")
end

function TacCueSystem:playCue(cueType, x, y, z, radius)
	if not self._isCueOpen then
		local config = TacCueAsset[cueType]

		if config and config.audioId then
			self.world.audioSystem:playAudio(config.audioId)
		end

		return
	end

	local actor = self.world.actorMgr:spawnCueActor(x, y, z)

	actor.cue:playCue(cueType, radius)
end

function TacCueSystem:_addToList(list, cue, indexField)
	if not list or cue[indexField] then
		return
	end

	local index = #list + 1

	list[index] = cue
	cue[indexField] = index
end

function TacCueSystem:_removeFromList(list, cue, indexField)
	local index = cue[indexField]

	if not index then
		return
	end

	cue[indexField] = nil

	if not list then
		return
	end

	local lastIndex = #list

	if index < lastIndex then
		local lastCue = list[lastIndex]

		list[index] = lastCue
		lastCue[indexField] = index
	end

	list[lastIndex] = nil
end

function TacCueSystem:_clearList(list, indexField)
	for index = #list, 1, -1 do
		list[index][indexField] = nil
		list[index] = nil
	end
end

return TacCueSystem
