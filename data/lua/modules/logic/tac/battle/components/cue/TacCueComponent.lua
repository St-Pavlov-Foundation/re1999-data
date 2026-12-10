-- chunkname: @modules/logic/tac/battle/components/cue/TacCueComponent.lua

module("modules.logic.tac.battle.components.cue.TacCueComponent", package.seeall)

local TacCueComponent = class("TacCueComponent", QComponent)

function TacCueComponent:onInitData()
	self._activeCues = {}
	self._activeCueCounts = {}
	self._whileActiveCueCounts = nil
	self._whileActiveCueIds = nil
	self._cueId = 0
end

function TacCueComponent:onSetData(onEmptyCallback, onEmptyCallbackObj)
	self._onEmptyCallback = onEmptyCallback
	self._onEmptyCallbackObj = onEmptyCallbackObj
end

function TacCueComponent:onDisable()
	self:_clearCues()

	self._onEmptyCallback = nil
	self._onEmptyCallbackObj = nil
end

function TacCueComponent:onRelease()
	for _, cue in pairs(self._activeCues) do
		cue:release()
	end

	self._activeCues = nil
	self._activeCueCounts = nil
	self._whileActiveCueCounts = nil
	self._whileActiveCueIds = nil
	self._cueId = nil
end

function TacCueComponent:playEffectCues(cueTypes, effectCueType)
	if not cueTypes then
		return
	end

	for _, cueType in ipairs(cueTypes) do
		if TacCueAsset[cueType].effectCueType == effectCueType then
			self:playCue(cueType)
		end
	end
end

function TacCueComponent:attachEffectCues(spec, attachedCueTypes)
	if not spec.cues then
		return
	end

	for _, cueType in ipairs(spec.cues) do
		if TacCueAsset[cueType].effectCueType == TacBattleAssetEnum.EffectCueType.WhileActive then
			self:_acquireWhileActiveCue(cueType)
			table.insert(attachedCueTypes, cueType)
		end
	end
end

function TacCueComponent:_acquireWhileActiveCue(cueType)
	local counts = self._whileActiveCueCounts

	if not counts then
		counts = {}
		self._whileActiveCueCounts = counts
		self._whileActiveCueIds = {}
	end

	local count = (counts[cueType] or 0) + 1

	counts[cueType] = count

	if count == 1 then
		self._whileActiveCueIds[cueType] = self:playCue(cueType)
	end
end

function TacCueComponent:removeEffectCues(attachedCueTypes)
	local counts = self._whileActiveCueCounts

	if not counts or #attachedCueTypes == 0 then
		return
	end

	local cueIds = self._whileActiveCueIds

	for _, cueType in ipairs(attachedCueTypes) do
		local count = counts[cueType]

		if count then
			count = count - 1

			if count > 0 then
				counts[cueType] = count
			else
				counts[cueType] = nil

				local cueId = cueIds[cueType]

				cueIds[cueType] = nil

				if cueId then
					self:removeCue(cueId)
				end
			end
		end
	end
end

function TacCueComponent:playCues(cueTypes, radius)
	for _, cueType in ipairs(cueTypes) do
		self:playCue(cueType, radius)
	end
end

function TacCueComponent:playCue(cueType, radius, offsetX, position, playSpeed)
	local config = TacCueAsset[cueType]

	if not self.world.cueSystem:isCueOpen() then
		if config.audioId then
			self.world.audioSystem:playAudio(config.audioId)
		end

		return
	end

	local count = self._activeCueCounts[cueType] or 0

	if config.maxCount and count >= config.maxCount then
		return
	end

	self._cueId = self._cueId + 1

	local cueId = self._cueId
	local cue = self.world.tacPoolMgr.activeCuePools[cueType]:get({
		config.resPath,
		self.removeCue
	}, cueType, self.parent, self, cueId, radius, offsetX, position, playSpeed)

	self._activeCues[cueId] = cue
	self._activeCueCounts[cueType] = count + 1

	if config.audioId then
		self.world.audioSystem:playAudio(config.audioId)
	end

	return cueId
end

function TacCueComponent:removeCue(cueId)
	local cue = self._activeCues[cueId]

	if not cue then
		return
	end

	self._activeCues[cueId] = nil
	self._activeCueCounts[cue.cueType] = self._activeCueCounts[cue.cueType] - 1

	self.world.tacPoolMgr.activeCuePools[cue.cueType]:recycle(cue)

	if self._onEmptyCallback and not next(self._activeCues) then
		self._onEmptyCallback(self._onEmptyCallbackObj)
	end
end

function TacCueComponent:_clearCues()
	for _, cue in pairs(self._activeCues) do
		self.world.tacPoolMgr.activeCuePools[cue.cueType]:recycle(cue)
	end

	tabletool.clear(self._activeCues)
	tabletool.clear(self._activeCueCounts)

	if self._whileActiveCueCounts then
		tabletool.clear(self._whileActiveCueCounts)
		tabletool.clear(self._whileActiveCueIds)
	end
end

return TacCueComponent
