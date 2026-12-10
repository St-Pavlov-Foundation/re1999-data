-- chunkname: @modules/logic/reserveschedule/controller/ReserveScheduleController.lua

module("modules.logic.reserveschedule.controller.ReserveScheduleController", package.seeall)

local ReserveScheduleController = class("ReserveScheduleController", BaseController)

function ReserveScheduleController:onInit()
	self._reserveId2stateDict = {}
	self._reserveId2DataDict = {}
	self._statOpDict = {
		Add = StatEnum.ReserveScheduleEnum.OpAdd,
		Cancel = StatEnum.ReserveScheduleEnum.OpCancel
	}
	self._isSysOpen = true
	self._sdkReserveIsOpen = true

	if VersionUtil.isVersionLess("4.2.0") then
		self._isSysOpen = false
	end
end

function ReserveScheduleController:reInit()
	return
end

function ReserveScheduleController:onInitFinish()
	self._isInitFinfish = true
end

function ReserveScheduleController:addConstEvents()
	if not VersionUtil.isVersionLess("4.2.0") then
		LoginController.instance:registerCallback(LoginEvent.OnSdkLoginReturn, self._onSdkLoginReturn, self)
	end
end

function ReserveScheduleController:isOpen()
	if self._isSysOpen and self._sdkReserveIsOpen then
		return true
	end

	return false
end

function ReserveScheduleController:isNotReserverById(reserveId)
	return self:getStateById(reserveId) == ReserveScheduleEnum.QueryCode.Normal
end

function ReserveScheduleController:isChangedById(reserveId)
	return self:getStateById(reserveId) == ReserveScheduleEnum.QueryCode.ReservedChanged
end

function ReserveScheduleController:getStateById(reserveId)
	if self._reserveId2stateDict then
		return self._reserveId2stateDict[reserveId] or ReserveScheduleEnum.QueryCode.Normal
	end

	return ReserveScheduleEnum.QueryCode.Normal
end

function ReserveScheduleController:_onSdkLoginReturn(success, msg)
	local sdkCfg = SDKMgr.instance:getGameSdkConfig()
	local calendarEnable = sdkCfg and sdkCfg.calendarEnable

	self._sdkReserveIsOpen = false

	if calendarEnable and (calendarEnable == true or calendarEnable == "true") then
		self._sdkReserveIsOpen = true
	end
end

function ReserveScheduleController:onCaulenderUpdateCalled(code, msg, dataJsonStr)
	logNormal(string.format("ReserveScheduleController onCaulenderUpdateCalled ==> code:%s data:%s  msg:%s", code, dataJsonStr, msg))

	local data = cjson.decode(dataJsonStr)

	if not data or string.nilorempty(data.action) or string.nilorempty(data.customEventId) then
		logError(string.format("sdk 预约返回 data参数解析异常：code:%s data:%s", code, dataJsonStr))

		return
	end

	local opAction = data.action
	local reserveId = data.customEventId

	if not self._opClallFuncDict then
		self._opClallFuncDict = {
			Query = self._opQueryCallback,
			Add = self._opAddCallback,
			Update = self._opUpdateCallback,
			Cancel = self._opCancelCallback
		}
	end

	if code == 5000 then
		self._sdkReserveIsOpen = false
	end

	local func = self._opClallFuncDict[opAction]

	if func then
		local isOK, toastId = func(self, code, data, msg)

		if toastId then
			GameFacade.showToast(toastId)
		end

		if not isOK and not string.nilorempty(msg) then
			GameFacade.showToast(ToastEnum.IconId, msg)
		end
	end

	if self._isInitFinfish then
		self:dispatchEvent(ReserveScheduleEvent.ReserveScheduleUpdate, reserveId)
	end

	if self._statOpDict[opAction] then
		self:_statOp(self._statOpDict[opAction], code, data.customEventId)
	end
end

function ReserveScheduleController:_opQueryCallback(code, data, msg)
	self._reserveId2stateDict[data.customEventId] = code

	return true
end

function ReserveScheduleController:_opAddCallback(code, data, msg)
	if code == 200 then
		self._reserveId2stateDict[data.customEventId] = ReserveScheduleEnum.QueryCode.Reserved

		return true, ToastEnum.ReserveScheduleOpAddSuccess
	end
end

function ReserveScheduleController:_opUpdateCallback(code, data, msg)
	if code == 200 then
		self._reserveId2stateDict[data.customEventId] = ReserveScheduleEnum.QueryCode.Reserved

		return true, ToastEnum.ReserveScheduleOpUpdateSuccess
	end
end

function ReserveScheduleController:_opCancelCallback(code, data, msg)
	if code == 200 then
		self._reserveId2stateDict[data.customEventId] = nil

		return true, ToastEnum.ReserveScheduleOpCancelSuccess
	end
end

function ReserveScheduleController:checkIsEndTime(reserveData)
	if reserveData then
		local endTime = reserveData.endTime
		local offlineTime = reserveData.offlineTime
		local serverTimeStamp = ServerTime.now() * 1000

		if offlineTime and offlineTime > 0 and offlineTime < serverTimeStamp then
			return true
		end

		if endTime < serverTimeStamp then
			return true
		end
	end

	return false
end

function ReserveScheduleController:updateReserveData(reserveData)
	if not self:isOpen() or not reserveData then
		return
	end

	local reserveId = reserveData.customEventId

	self._reserveId2DataDict[reserveId] = reserveData

	if self:checkIsEndTime(reserveData) then
		GameFacade.showToast(ToastEnum.ReserveScheduleEndTime)

		return
	end

	local state = self:getStateById(reserveId)

	if state == ReserveScheduleEnum.QueryCode.Normal then
		local jsonStr = cjson.encode(reserveData)

		logNormal("ReserveScheduleController addCalendarEvent ==> " .. jsonStr)
		SDKMgr.instance:addCalendarEvent(jsonStr)
	elseif state == ReserveScheduleEnum.QueryCode.ReservedChanged then
		local jsonStr = cjson.encode(reserveData)

		logNormal("ReserveScheduleController updateCalendarEvent ==> " .. jsonStr)
		SDKMgr.instance:updateCalendarEvent(jsonStr)
	end
end

function ReserveScheduleController:queryReserveData(reserveData)
	if not self:isOpen() or not reserveData then
		return
	end

	self._reserveId2DataDict[reserveData.customEventId] = reserveData

	local jsonStr = cjson.encode(reserveData)

	logNormal("ReserveScheduleController queryCalendarEvent ==> " .. jsonStr)
	SDKMgr.instance:queryCalendarEvent(jsonStr)
end

function ReserveScheduleController:cancelReserveById(reserveId)
	if not self:isOpen() or not reserveId then
		return
	end

	local jsonStr = cjson.encode({
		customEventId = reserveId
	})

	logNormal("ReserveScheduleController cancelCalendarEvent ==> " .. jsonStr)
	SDKMgr.instance:cancelCalendarEvent(jsonStr)
end

function ReserveScheduleController:_statOp(opName, code, reserveId)
	local reserveData = self._reserveId2DataDict and self._reserveId2DataDict[reserveId]

	StatController.instance:track(StatEnum.EventName.CalendarOperation, {
		[StatEnum.EventProperties.OperationType] = opName,
		[StatEnum.EventProperties.Result] = tostring(code),
		[StatEnum.EventProperties.NoticeTitle] = reserveData and reserveData.title or "",
		[StatEnum.EventProperties.CalendarId] = reserveId
	})
end

ReserveScheduleController.instance = ReserveScheduleController.New()

return ReserveScheduleController
