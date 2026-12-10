-- chunkname: @modules/logic/tac/pve/system/tech/TacPveTechData.lua

module("modules.logic.tac.pve.system.tech.TacPveTechData", package.seeall)

local TacPveTechData = pureTable("TacPveTechData")

function TacPveTechData:init(config)
	self.config = config
end

return TacPveTechData
