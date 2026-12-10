-- chunkname: @modules/logic/tac/battle/system/TacBattleData.lua

module("modules.logic.tac.battle.system.TacBattleData", package.seeall)

local TacBattleData = class("TacBattleData", QComponent)

function TacBattleData:onInitData()
	self.engineerCoin = 0
	self._earnCoin = 0
	self._earnCoinFail = 0
	self._winBonus = nil
	self._survivorBonus = nil
	self.campHp = {
		[TacBattleAssetEnum.CampId.Player] = {
			hp = 0,
			maxHp = 0
		},
		[TacBattleAssetEnum.CampId.Enemy] = {
			hp = 0,
			maxHp = 0
		}
	}
	self._dirtyCampHp = {}
end

function TacBattleData:onDisable()
	self:clear()
end

function TacBattleData:onRelease()
	self.engineerCoin = nil
	self._earnCoin = nil
	self._earnCoinFail = nil
	self._winBonus = nil
	self._survivorBonus = nil
	self.campHp = nil
	self._dirtyCampHp = nil

	TacBattleData.super.onRelease(self)
end

function TacBattleData:clear()
	self.engineerCoin = 0
	self._earnCoin = 0
	self._earnCoinFail = 0
	self._winBonus = nil
	self._survivorBonus = nil

	tabletool.clear(self._dirtyCampHp)
	self:onBattleEnd()

	for campId, campHp in pairs(self.campHp) do
		campHp.hp = 0
		campHp.maxHp = 0

		self:dispatchEvent(TacBattleEvent.OnCampHpChange_TacBattle, campId)
	end
end

function TacBattleData:onBattleStart(options)
	self._earnCoin = options.earnCoin or 0
	self._earnCoinFail = options.earnCoinFail or 0
	self._winBonus = options.winBonus
	self._survivorBonus = options.survivorBonus
end

function TacBattleData:onBattleEnd()
	self:flushCampHpChange()
	self:removeEventCb(self.world, TacBattleEvent.OnActorHpChange_TacBattle, self._onActorHpChange, self)
	self:removeEventCb(self.world, TacBattleEvent.OnChessMaxHpChange_TacBattle, self._onChessMaxHpChange, self)
	self:removeEventCb(self.world, TacBattleEvent.OnChessCreate_TacBattle, self._onChessCreate, self)
end

function TacBattleData:calculateEarnCoin(isWin, battleDurationS)
	local earnCoin = (isWin and self._earnCoin or self._earnCoinFail) + self.engineerCoin
	local survivorBonus = self._survivorBonus

	if survivorBonus then
		local playerCampId = TacBattleAssetEnum.CampId.Player

		for _, actor in ipairs(self.world.actorMgr:getAliveCharacterList()) do
			if actor.data.campId == playerCampId and actor.data.chessType == survivorBonus.chessType then
				earnCoin = earnCoin + survivorBonus.coin
			end
		end
	end

	local winBonus = self._winBonus

	if isWin and winBonus then
		if battleDurationS < winBonus.timeLimitS then
			earnCoin = earnCoin + winBonus.quickWinCoin
		else
			earnCoin = earnCoin + winBonus.coin
		end
	end

	return earnCoin
end

function TacBattleData:initHp()
	tabletool.clear(self._dirtyCampHp)

	for _, campHp in pairs(self.campHp) do
		campHp.hp = 0
		campHp.maxHp = 0
	end

	for _, actor in ipairs(self.world.actorMgr:getCharacterList()) do
		local campHp = self.campHp[actor.data.campId]

		campHp.hp = campHp.hp + actor.attr:getValue(TacGasAssetEnum.Attribute.Hp)
		campHp.maxHp = campHp.maxHp + actor.attr:getValue(TacGasAssetEnum.Attribute.MaxHp)
	end

	self:addEventCb(self.world, TacBattleEvent.OnActorHpChange_TacBattle, self._onActorHpChange, self)
	self:addEventCb(self.world, TacBattleEvent.OnChessMaxHpChange_TacBattle, self._onChessMaxHpChange, self)
	self:addEventCb(self.world, TacBattleEvent.OnChessCreate_TacBattle, self._onChessCreate, self, LuaEventSystem.High)

	for campId in pairs(self.campHp) do
		self:dispatchEvent(TacBattleEvent.OnCampHpChange_TacBattle, campId)
	end
end

function TacBattleData:flushCampHpChange()
	local dirty = self._dirtyCampHp

	for campId in pairs(dirty) do
		dirty[campId] = nil

		self:dispatchEvent(TacBattleEvent.OnCampHpChange_TacBattle, campId)
	end
end

function TacBattleData:_onChessCreate(actor)
	local campId = actor.data.campId
	local campHp = self.campHp[campId]

	campHp.hp = campHp.hp + actor.attr:getValue(TacGasAssetEnum.Attribute.Hp)
	campHp.maxHp = campHp.maxHp + actor.attr:getValue(TacGasAssetEnum.Attribute.MaxHp)
	self._dirtyCampHp[campId] = true
end

function TacBattleData:_onActorHpChange(actor, newHp, oldHp)
	local campId = actor.data.campId
	local campHp = self.campHp[campId]

	campHp.hp = campHp.hp + newHp - oldHp
	self._dirtyCampHp[campId] = true
end

function TacBattleData:_onChessMaxHpChange(actor, delta)
	if self.world.actorMgr:isAliveChess(actor) then
		local campId = actor.data.campId
		local campHp = self.campHp[campId]

		campHp.maxHp = campHp.maxHp + delta
		self._dirtyCampHp[campId] = true
	end
end

return TacBattleData
