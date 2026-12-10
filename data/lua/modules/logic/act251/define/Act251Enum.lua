-- chunkname: @modules/logic/act251/define/Act251Enum.lua

module("modules.logic.act251.define.Act251Enum", package.seeall)

local Act251Enum = _M

Act251Enum.TaskStatus = {
	Unlock = 3,
	Offline = 1,
	CanGet = 4,
	HasGet = 5,
	Expired = 6,
	Lock = 2,
	None = 0
}

return Act251Enum
