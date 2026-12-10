-- chunkname: @modules/logic/tac/tac/model/outer/TacPvpDuelMo.lua

module("modules.logic.tac.tac.model.outer.TacPvpDuelMo", package.seeall)

local TacPvpDuelMo = pureTable("TacPvpDuelMo")

function TacPvpDuelMo:init(duelId)
	self.duelId = duelId
	self.curLineUpMo = nil
	self.enemyLineUpMo = nil
	self.playerData = {}
end

function TacPvpDuelMo:updateInfo(info)
	self.duelId = tonumber(info.duelId)
	self.slotId = info.slotId
	self.hp = info.hp
	self.pvpCount = info.pvpCount

	TacOuterModel.instance:setPvpCount(self.pvpCount)

	if not self.curLineUpMo then
		self.curLineUpMo = TacLineUpMo.New()

		self.curLineUpMo:init()
	end

	self.curLineUpMo:updateInfo(info.snapshot)

	if not self.enemyLineUpMo then
		self.enemyLineUpMo = TacLineUpMo.New()

		self.enemyLineUpMo:init()
	end

	self.enemyLineUpMo:updateInfo(info.enermySnapshot)

	self.playerData.userId = info.simplePlayer.userId
	self.playerData.playerName = info.simplePlayer.playerName
	self.playerData.portrait = info.simplePlayer.portrait
end

function TacPvpDuelMo:getCurLineUpMo()
	return self.curLineUpMo
end

function TacPvpDuelMo:getEnemyLineUpMo()
	return self.enemyLineUpMo
end

function TacPvpDuelMo:getPlayerData()
	return self.playerData
end

return TacPvpDuelMo
