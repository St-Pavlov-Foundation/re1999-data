-- chunkname: @modules/logic/tac/battle/system/TacBattleEntry.lua

module("modules.logic.tac.battle.system.TacBattleEntry", package.seeall)

local TacBattleEntry = class("TacBattleEntry", QComponent)

TacBattleEntry.EnemyEntryMinZ = -18
TacBattleEntry.EnemyEntryMaxZ = 2

function TacBattleEntry:onInitData()
	self._entryTweenId = nil
	self._entryMoves = nil
	self._entryCallback = nil
	self._entryCallbackObj = nil
end

function TacBattleEntry:onUnregister()
	self:stopEntry()
end

function TacBattleEntry:onRelease()
	self._entryTweenId = nil
	self._entryMoves = nil
	self._entryCallback = nil
	self._entryCallbackObj = nil
end

function TacBattleEntry:playEntry(actors, duration, callback, callbackObj)
	self:stopEntry()

	self._entryMoves = {}
	self._entryCallback = callback
	self._entryCallbackObj = callbackObj

	local formationBoard = self.world.formationBoard
	local enemyMinZ, enemyMaxZ

	for _, actor in ipairs(actors) do
		local data = actor.data
		local x, y, z = formationBoard:getPreviewPosition(data.chessData.gridIds, data.campId)
		local offset = data.chessData.groupOffset

		if data.campId == TacBattleAssetEnum.CampId.Enemy then
			enemyMinZ = enemyMinZ and math.min(enemyMinZ, data.z) or data.z
			enemyMaxZ = enemyMaxZ and math.max(enemyMaxZ, data.z) or data.z
		end

		data:setDirection(data.campId == TacBattleAssetEnum.CampId.Player and 1 or -1)
		table.insert(self._entryMoves, {
			actor = actor,
			x = data.x,
			y = data.y,
			z = data.z,
			targetX = x + offset.x,
			targetY = y + offset.y,
			targetZ = z + offset.z
		})
	end

	if enemyMinZ then
		local depth = enemyMaxZ - enemyMinZ

		for _, move in ipairs(self._entryMoves) do
			if move.actor.data.campId == TacBattleAssetEnum.CampId.Enemy then
				local progress = depth > 0 and (move.z - enemyMinZ) / depth or 0.5

				move.z = TacBattleEntry.EnemyEntryMinZ + (TacBattleEntry.EnemyEntryMaxZ - TacBattleEntry.EnemyEntryMinZ) * progress

				move.actor.data:setPosition(move.x, move.y, move.z)
			end
		end
	end

	for _, actor in ipairs(actors) do
		actor:setRunPresentationEnabled(true)
	end

	if #actors > 0 then
		self.world.audioSystem:playRunAudio()
	end

	self._entryTweenId = ZProj.TweenHelper.DOTweenFloat(0, 1, duration, self._onEntryUpdate, self._onEntryComplete, self, nil, EaseType.Linear)
end

function TacBattleEntry:stopEntry()
	if self._entryTweenId then
		ZProj.TweenHelper.KillById(self._entryTweenId, false)

		self._entryTweenId = nil
	end

	if self._entryMoves then
		for _, move in ipairs(self._entryMoves) do
			move.actor:setRunPresentationEnabled(false)
		end

		self._entryMoves = nil
	end

	self.world.audioSystem:stopRunAudio()

	self._entryCallback = nil
	self._entryCallbackObj = nil
end

function TacBattleEntry:_onEntryUpdate(progress)
	for _, move in ipairs(self._entryMoves) do
		move.actor.data:setPosition(move.x + (move.targetX - move.x) * progress, move.y + (move.targetY - move.y) * progress, move.z + (move.targetZ - move.z) * progress)
	end
end

function TacBattleEntry:_onEntryComplete()
	self._entryTweenId = nil

	self:_onEntryUpdate(1)

	local callback, callbackObj = self._entryCallback, self._entryCallbackObj

	self:stopEntry()
	callback(callbackObj)
end

return TacBattleEntry
