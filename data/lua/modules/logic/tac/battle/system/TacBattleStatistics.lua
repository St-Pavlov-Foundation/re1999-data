-- chunkname: @modules/logic/tac/battle/system/TacBattleStatistics.lua

module("modules.logic.tac.battle.system.TacBattleStatistics", package.seeall)

local TacBattleStatistics = class("TacBattleStatistics", QComponent)

function TacBattleStatistics:onInitData()
	self.chessStatistics = {}
	self.totalStatistics = nil
	self.unitStatisticsList = {}
	self._unitStatisticsByGroupId = {}
	self._unitStatisticsByActorUid = {}
end

function TacBattleStatistics:onBattleStart()
	self:addEventCb(self.world, TacBattleEvent.OnRecordDamage_TacBattle, self._onRecordDamage, self)
	self:addEventCb(self.world, TacBattleEvent.OnHealingApplied_TacBattle, self._onHealingApplied, self)
end

function TacBattleStatistics:onBattleEnd()
	self:removeEventCb(self.world, TacBattleEvent.OnRecordDamage_TacBattle, self._onRecordDamage, self)
	self:removeEventCb(self.world, TacBattleEvent.OnHealingApplied_TacBattle, self._onHealingApplied, self)

	self.totalStatistics = {
		damage = 0,
		kills = 0,
		count = 0,
		damageTaken = 0,
		averageDamage = 0,
		healing = 0
	}

	local totalStatistics = self.totalStatistics

	for _, statistics in pairs(self.chessStatistics) do
		statistics.averageDamage = math.floor(statistics.damage / statistics.count)
		statistics.damage = math.floor(statistics.damage)
		statistics.damageTaken = math.floor(statistics.damageTaken)
		statistics.healing = math.floor(statistics.healing)
		totalStatistics.count = totalStatistics.count + statistics.count
		totalStatistics.kills = totalStatistics.kills + statistics.kills
		totalStatistics.damage = totalStatistics.damage + statistics.damage
		totalStatistics.averageDamage = totalStatistics.averageDamage + statistics.averageDamage
		totalStatistics.damageTaken = totalStatistics.damageTaken + statistics.damageTaken
		totalStatistics.healing = totalStatistics.healing + statistics.healing
	end

	for _, statistics in pairs(self.chessStatistics) do
		statistics.countRatio = totalStatistics.count > 0 and statistics.count / totalStatistics.count or 0
		statistics.killsRatio = totalStatistics.kills > 0 and statistics.kills / totalStatistics.kills or 0
		statistics.averageDamageRatio = totalStatistics.averageDamage > 0 and statistics.averageDamage / totalStatistics.averageDamage or 0
		statistics.damageTakenRatio = totalStatistics.damageTaken > 0 and statistics.damageTaken / totalStatistics.damageTaken or 0
		statistics.healingRatio = totalStatistics.healing > 0 and statistics.healing / totalStatistics.healing or 0
	end

	for _, unitStat in ipairs(self.unitStatisticsList) do
		unitStat.damage = math.floor(unitStat.damage)
		unitStat.damageTaken = math.floor(unitStat.damageTaken)
		unitStat.healing = math.floor(unitStat.healing)
	end
end

function TacBattleStatistics:onDisable()
	self:clear()
end

function TacBattleStatistics:onRelease()
	self.chessStatistics = nil
	self.totalStatistics = nil
	self.unitStatisticsList = nil
	self._unitStatisticsByGroupId = nil
	self._unitStatisticsByActorUid = nil

	TacBattleStatistics.super.onRelease(self)
end

function TacBattleStatistics:clear()
	self:removeEventCb(self.world, TacBattleEvent.OnRecordDamage_TacBattle, self._onRecordDamage, self)
	self:removeEventCb(self.world, TacBattleEvent.OnHealingApplied_TacBattle, self._onHealingApplied, self)

	self.chessStatistics = {}
	self.totalStatistics = nil
	self.unitStatisticsList = {}

	tabletool.clear(self._unitStatisticsByGroupId)
	tabletool.clear(self._unitStatisticsByActorUid)
end

function TacBattleStatistics:recordChess(chessActor)
	local data = chessActor.data
	local chessType = data.chessType
	local statistics = self.chessStatistics[chessType]

	if not statistics then
		statistics = {
			count = 0,
			kills = 0,
			damage = 0,
			damageTaken = 0,
			healing = 0,
			averageDamage = 0,
			chessType = chessType
		}
		self.chessStatistics[chessType] = statistics
	end

	statistics.count = statistics.count + 1

	local groupId = data.chessData and data.chessData.groupId

	if groupId then
		local unitStat = self._unitStatisticsByGroupId[groupId]

		if not unitStat then
			unitStat = {
				kills = 0,
				damage = 0,
				damageTaken = 0,
				healing = 0,
				groupId = groupId,
				chessType = chessType,
				star = data.level or 1
			}
			self._unitStatisticsByGroupId[groupId] = unitStat

			table.insert(self.unitStatisticsList, unitStat)
		end

		self._unitStatisticsByActorUid[data.uid] = unitStat
	end
end

function TacBattleStatistics:_onRecordDamage(damage, barrierAbsorbedDamage, shieldAbsorbedDamage, isKill, casterCampId, casterChessType, targetCampId, targetChessType, casterUid, targetUid)
	local playerCampId = TacBattleAssetEnum.CampId.Player

	if targetCampId == playerCampId then
		local totalTaken = damage + barrierAbsorbedDamage + shieldAbsorbedDamage
		local statistics = self.chessStatistics[targetChessType]

		if statistics then
			statistics.damageTaken = statistics.damageTaken + totalTaken
		end

		local unitStat = targetUid and self._unitStatisticsByActorUid[targetUid]

		if unitStat then
			unitStat.damageTaken = unitStat.damageTaken + totalTaken
		end
	end

	if casterCampId == playerCampId then
		local statistics = self.chessStatistics[casterChessType]

		if statistics then
			statistics.damage = statistics.damage + damage

			if isKill and targetCampId ~= playerCampId then
				statistics.kills = statistics.kills + 1
			end
		end

		local unitStat = casterUid and self._unitStatisticsByActorUid[casterUid]

		if unitStat then
			unitStat.damage = unitStat.damage + damage

			if isKill and targetCampId ~= playerCampId then
				unitStat.kills = unitStat.kills + 1
			end
		end
	end
end

function TacBattleStatistics:_onHealingApplied(casterCampId, casterChessType, healing, casterUid)
	if casterCampId == TacBattleAssetEnum.CampId.Player then
		local statistics = self.chessStatistics[casterChessType]

		if statistics then
			statistics.healing = statistics.healing + healing
		end

		local unitStat = casterUid and self._unitStatisticsByActorUid[casterUid]

		if unitStat then
			unitStat.healing = unitStat.healing + healing
		end
	end
end

return TacBattleStatistics
