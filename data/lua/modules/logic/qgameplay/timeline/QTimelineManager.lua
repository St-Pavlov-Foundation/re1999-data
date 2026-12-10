-- chunkname: @modules/logic/qgameplay/timeline/QTimelineManager.lua

module("modules.logic.qgameplay.timeline.QTimelineManager", package.seeall)

local QTimelineManager = class("QTimelineManager", QComponent)

function QTimelineManager:onInitData()
	self._activePlayers = {}
	self._playerIndices = {}
	self._pendingPlayers = {}
	self._pendingMap = {}
	self._isTicking = false
	self._needsCompact = false
	self._clearEpoch = 0
end

function QTimelineManager:onDisable()
	self:clear()
end

function QTimelineManager:onRelease()
	self:clear()

	self._activePlayers = nil
	self._playerIndices = nil
	self._pendingPlayers = nil
	self._pendingMap = nil
end

function QTimelineManager:tick(dt)
	local players = self._activePlayers

	if not players or self._isTicking or dt <= 0 then
		return
	end

	local count = #players

	if count == 0 then
		if #self._pendingPlayers > 0 then
			self:_activatePendingPlayers()
		end

		return
	end

	self._isTicking = true

	local epoch = self._clearEpoch

	for index = 1, count do
		if self._clearEpoch ~= epoch then
			break
		end

		local player = players[index]

		if player then
			player:tick(dt)
		end
	end

	self._isTicking = false

	if self._clearEpoch == epoch then
		if self._needsCompact then
			self:_compactPlayers()
		end

		if #self._pendingPlayers > 0 then
			self:_activatePendingPlayers()
		end
	end
end

function QTimelineManager:registerPlayer(player)
	local players = self._activePlayers

	if not players or self._playerIndices[player] or self._pendingMap[player] then
		return
	end

	if self._isTicking then
		self._pendingMap[player] = true

		local pending = self._pendingPlayers

		pending[#pending + 1] = player
	else
		local index = #players + 1

		players[index] = player
		self._playerIndices[player] = index
	end
end

function QTimelineManager:unregisterPlayer(player)
	local players = self._activePlayers

	if not players then
		return
	end

	if self._pendingMap[player] then
		self._pendingMap[player] = nil
	end

	local index = self._playerIndices[player]

	if not index then
		return
	end

	self._playerIndices[player] = nil

	if self._isTicking then
		players[index] = false
		self._needsCompact = true
	else
		local lastIndex = #players

		if index < lastIndex then
			local lastPlayer = players[lastIndex]

			players[index] = lastPlayer
			self._playerIndices[lastPlayer] = index
		end

		players[lastIndex] = nil
	end
end

function QTimelineManager:clear()
	if not self._activePlayers then
		return
	end

	self._clearEpoch = self._clearEpoch + 1
	self._needsCompact = false

	tabletool.clear(self._activePlayers)
	tabletool.clear(self._playerIndices)
	tabletool.clear(self._pendingPlayers)
	tabletool.clear(self._pendingMap)
end

function QTimelineManager:_compactPlayers()
	self._needsCompact = false

	local players = self._activePlayers
	local indices = self._playerIndices
	local count = #players
	local writeIndex = 0

	for readIndex = 1, count do
		local player = players[readIndex]

		if player then
			writeIndex = writeIndex + 1
			players[writeIndex] = player
			indices[player] = writeIndex
		end
	end

	for index = writeIndex + 1, count do
		players[index] = nil
	end
end

function QTimelineManager:_activatePendingPlayers()
	local pending = self._pendingPlayers
	local pendingMap = self._pendingMap
	local players = self._activePlayers
	local indices = self._playerIndices

	for index = 1, #pending do
		local player = pending[index]

		pending[index] = nil

		if pendingMap[player] then
			pendingMap[player] = nil

			local slot = #players + 1

			players[slot] = player
			indices[player] = slot
		end
	end
end

return QTimelineManager
