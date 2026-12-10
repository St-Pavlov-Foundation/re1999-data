-- chunkname: @modules/logic/tac/battle/system/TacBattleCamp.lua

module("modules.logic.tac.battle.system.TacBattleCamp", package.seeall)

local TacBattleCamp = class("TacBattleCamp", QComponent)

function TacBattleCamp:onInitData(campId)
	self.campId = campId
	self.displayUnitId = nil
	self.lineup = nil
	self.leader = nil
	self.previewActors = {}
	self.previewChess = {}
	self._bridgeDataList = {}
end

function TacBattleCamp:onDisable()
	self:clear()
end

function TacBattleCamp:onRelease()
	self.previewActors = nil
	self.previewChess = nil
	self._bridgeDataList = nil
	self.leader = nil
	self.lineup = nil
	self.displayUnitId = nil
end

function TacBattleCamp:clear()
	for index = #self.previewActors, 1, -1 do
		local actor = self.previewActors[index]

		self.world.actorMgr:recycleChessActor(actor)
	end

	tabletool.clear(self.previewActors)
	tabletool.clear(self.previewChess)

	for _, bridgeData in ipairs(self._bridgeDataList) do
		self.world.bridgeSystem:removeBridgeData(bridgeData)
	end

	tabletool.clear(self._bridgeDataList)

	if self.leader then
		self.leader:dispose()
		self.leader:release()
		self:removeComponentByObject(self.leader)

		self.leader = nil
	end

	self.lineup = nil
	self.displayUnitId = nil
end

function TacBattleCamp:loadLineup(lineup, visible)
	self:clear()

	self.lineup = lineup
	self.displayUnitId = lineup.displayUnitId

	if lineup.commanderId and lineup.commanderId ~= 0 then
		self.leader = self:addComponentByObject(TacBattleLeader.New(lineup.commanderId, self.campId))
	end

	for _, bridgeData in ipairs(lineup.bridgeDataList) do
		self:addBridgeData(bridgeData)
	end

	self:_initTalent(lineup.talents)
	self:_createPreviewActors(visible)
end

function TacBattleCamp:_createPreviewActors(visible)
	for _, data in ipairs(self.lineup.chessList) do
		local x, y, z = data.x, data.y, data.z

		if x == nil then
			x, y, z = self.world.formationBoard:getPreviewPosition(data.gridIds, self.campId)
		end

		local actors = self.world.actorMgr:createChessGroup(x, y, z, self.campId, data)

		table.insert(self.previewChess, {
			chessId = data.chessType,
			level = data.level,
			gridIds = data.gridIds,
			x = x,
			y = y,
			z = z,
			actors = actors
		})

		for _, actor in ipairs(actors) do
			actor.data:setVisible(visible)
			actor.gameObject:tickPresentation()
			table.insert(self.previewActors, actor)
		end
	end
end

function TacBattleCamp:setPreviewVisible(visible)
	for _, actor in ipairs(self.previewActors) do
		actor.data:setVisible(visible)
	end
end

function TacBattleCamp:enterBattle()
	local actors = self.previewActors

	self.previewActors = {}

	tabletool.clear(self.previewChess)

	for _, actor in ipairs(actors) do
		actor.data:setVisible(true)
		self.world.actorMgr:registerChessActor(actor)
	end
end

function TacBattleCamp:addBridgeData(bridgeData)
	table.insert(self._bridgeDataList, bridgeData)
	self.world.bridgeSystem:addBridgeData(bridgeData)
end

function TacBattleCamp:_initTalent(talents)
	for _, talent in ipairs(talents) do
		local bridgeData = TacBattleBridgeData.New()

		bridgeData:initTalent(self.campId, talent)

		if #bridgeData.effectSpecs > 0 then
			self:addBridgeData(bridgeData)
		end
	end
end

return TacBattleCamp
