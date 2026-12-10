-- chunkname: @modules/logic/tac/pve/system/encounter/TacPveEncounterInfo.lua

module("modules.logic.tac.pve.system.encounter.TacPveEncounterInfo", package.seeall)

local TacPveEncounterInfo = pureTable("TacPveEncounterInfo")

function TacPveEncounterInfo:init(config)
	self.config = config
end

return TacPveEncounterInfo
