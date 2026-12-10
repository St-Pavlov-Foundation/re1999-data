-- chunkname: @modules/logic/reserveschedule/defines/ReserveScheduleEnum.lua

module("modules.logic.reserveschedule.defines.ReserveScheduleEnum", package.seeall)

local ReserveScheduleEnum = _M

ReserveScheduleEnum.QueryCode = {
	ReservedChanged = 2,
	Reserved = 1,
	Normal = 0
}
ReserveScheduleEnum.OpCode = {
	AddFail = 5004,
	NoAccount = 5003,
	UpdataFail = 5006,
	NoPermission = 5002,
	PermissionDenied = 5008,
	NoFindReserve = 5007,
	CalendarEnableClose = 5000,
	Success = 200,
	ErrorParam = 5004,
	NoActivityContext = 5001
}
ReserveScheduleEnum.JumpKey = {
	JumpUrl = "jump",
	ReserveSchedule = "reserveSchedule"
}

return ReserveScheduleEnum
