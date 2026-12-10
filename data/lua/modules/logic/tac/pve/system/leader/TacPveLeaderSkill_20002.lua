-- chunkname: @modules/logic/tac/pve/system/leader/TacPveLeaderSkill_20002.lua

module("modules.logic.tac.pve.system.leader.TacPveLeaderSkill_20002", package.seeall)

local TacPveLeaderSkill_20002 = class("TacPveLeaderSkill_20002", QComponent)

function TacPveLeaderSkill_20002:onInitialize()
	if self.world.playerMgr.leaderId == 20002 and not self.world.pveHandler.isContinue then
		local formation = self.world.formation
		local chess = formation:createChess(TacBattleAssetEnum.ChessType.HeroCommander)

		formation:addDeployedChess(chess, {
			9,
			10,
			14,
			15
		})
	end
end

function TacPveLeaderSkill_20002:onEnable()
	if self.world.playerMgr.leaderId ~= 20002 then
		return
	end

	self:addEventCb(self.world, TacPveEvent.OnBorn_TacPve, self._onBorn, self)
	self:addEventCb(self.world, TacPveEvent.OnChessLimitChange_TacPve, self._onChessLimitChange, self)
	self:addEventCb(self.world, TacPveEvent.OnFormationChange_TacPve, self._refreshCapacityBonus, self)
	self:addEventCb(self.world, TacPveEvent.OnBonusCapacityChange_TacPve, self._refreshCapacityBonus, self)
	self:_refreshCapacityBonus()
end

function TacPveLeaderSkill_20002:onDisable()
	if self._capacityBonus then
		self.world.actorSystem:removeBridgeData(self._capacityBonus)
	end

	self._capacityBonus = nil
	self._emptyCapacity = nil
end

function TacPveLeaderSkill_20002:onRelease()
	self._capacityBonus = nil
	self._emptyCapacity = nil
end

function TacPveLeaderSkill_20002:_onBorn()
	for _, chess in ipairs(self.world.formation.deployedChess) do
		if chess.chessId == TacBattleAssetEnum.ChessType.HeroCommander then
			self:_playChessCue(chess, TacBattleAssetEnum.CueType.WpyyBorn)
			AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_youqu_front_buff)
		end
	end
end

function TacPveLeaderSkill_20002:_onChessLimitChange()
	self:_refreshCapacityBonus()

	local level = self.world.chessCapacity.level

	if level < 3 or level > 12 or level % 3 ~= 0 then
		return
	end

	local formation = self.world.formation
	local recruitChanged = false

	for _, slot in ipairs(formation.slots) do
		if self:_upgradeHeroChess(slot.chess) then
			recruitChanged = true
		end
	end

	for _, chess in ipairs(formation.deployedChess) do
		self:_upgradeHeroChess(chess)
	end

	if recruitChanged then
		self.world:dispatchEvent(TacPveEvent.OnRecruitChange_TacPve)
	end
end

function TacPveLeaderSkill_20002:_upgradeHeroChess(chess)
	local formation = self.world.formation

	if not chess or chess.chessId ~= TacBattleAssetEnum.ChessType.HeroCommander or not formation:canUpgradeChess(chess) then
		return false
	end

	formation:upgradeChess(chess)
	self:_playChessCue(chess, TacBattleAssetEnum.CueType.ChessUpgrade)
	AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_youqu_front_buff)

	return true
end

function TacPveLeaderSkill_20002:_playChessCue(chess, cueType)
	for _, actor in ipairs(self.world.actorSystem:getChessActors(chess)) do
		actor.cue:playCue(cueType)
	end
end

function TacPveLeaderSkill_20002:_getEmptyCapacity()
	return math.max(self.world.chessCapacity:getCapacity() - #self.world.formation.deployedChess, 0)
end

function TacPveLeaderSkill_20002:_refreshCapacityBonus()
	local emptyCapacity = self:_getEmptyCapacity()

	if self._emptyCapacity == emptyCapacity then
		return
	end

	self._emptyCapacity = emptyCapacity

	local actorSystem = self.world.actorSystem

	if self._capacityBonus then
		actorSystem:removeBridgeData(self._capacityBonus)
	end

	self._capacityBonus = TacPveConfig.instance:createLeaderCapacityBonus(TacBattleAssetEnum.CampId.Player, emptyCapacity)

	if self._capacityBonus then
		actorSystem:addBridgeData(self._capacityBonus)
	end
end

function TacPveLeaderSkill_20002:appendBattleData(bridgeDataList)
	if self.world.playerMgr.leaderId ~= 20002 then
		return
	end

	local data = TacPveConfig.instance:createLeaderCapacityBonus(TacBattleAssetEnum.CampId.Player, self:_getEmptyCapacity())

	if data then
		table.insert(bridgeDataList, data)
	end
end

return TacPveLeaderSkill_20002
