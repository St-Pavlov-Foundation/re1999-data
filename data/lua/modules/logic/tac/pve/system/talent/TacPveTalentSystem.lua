-- chunkname: @modules/logic/tac/pve/system/talent/TacPveTalentSystem.lua

module("modules.logic.tac.pve.system.talent.TacPveTalentSystem", package.seeall)

local TacPveTalentSystem = class("TacPveTalentSystem", QComponent)

function TacPveTalentSystem:onInitData(talentSnapshot)
	self.bridgeDataList = {}

	if not talentSnapshot then
		return
	end

	for _, talent in ipairs(talentSnapshot) do
		local bridgeData = TacBattleBridgeData.New()

		bridgeData:initTalent(TacBattleAssetEnum.CampId.Player, talent)

		if #bridgeData.effectSpecs > 0 then
			table.insert(self.bridgeDataList, bridgeData)
		end
	end
end

function TacPveTalentSystem:onInitialize()
	for _, bridgeData in ipairs(self.bridgeDataList) do
		self.world.actorSystem:addBridgeData(bridgeData)
	end
end

function TacPveTalentSystem:onRelease()
	self.bridgeDataList = nil
end

return TacPveTalentSystem
