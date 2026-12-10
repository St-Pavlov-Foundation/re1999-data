-- chunkname: @modules/logic/mail/view/MailReserveScheduleView.lua

module("modules.logic.mail.view.MailReserveScheduleView", package.seeall)

local MailReserveScheduleView = class("MailReserveScheduleView", BaseView)

function MailReserveScheduleView:onInitView()
	self._goreservation = gohelper.findChild(self.viewGO, "mailtipview/#go_right/#go_reservation1")
	self._btnreservation = gohelper.findChildButtonWithAudio(self.viewGO, "mailtipview/#go_right/#go_reservation1/#btn_reservation")
	self._btnreservationCanel = gohelper.findChildButtonWithAudio(self.viewGO, "mailtipview/#go_right/#go_reservation1/#btn_cancel")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function MailReserveScheduleView:addEvents()
	self._btnreservation:AddClickListener(self._btnreservationOnClick, self)
	self._btnreservationCanel:AddClickListener(self._btnreservationCanelOnClick, self)
end

function MailReserveScheduleView:removeEvents()
	self._btnreservation:RemoveClickListener()
	self._btnreservationCanel:RemoveClickListener()
end

function MailReserveScheduleView:_btnreservationOnClick()
	if self._reserveData and not self:_isOpLock() then
		self:_updateOpLockTime()
		ReserveScheduleController.instance:updateReserveData(self._reserveData)
	end
end

function MailReserveScheduleView:_btnreservationCanelOnClick()
	if self._reserveData and not self:_isOpLock() then
		if ReserveScheduleController.instance:checkIsEndTime(self._reserveData) then
			GameFacade.showToast(ToastEnum.ReserveScheduleEndTime)

			return
		end

		self:_updateOpLockTime()
		ReserveScheduleController.instance:cancelReserveById(self._reserveData.customEventId)
	end
end

function MailReserveScheduleView:_editableInitView()
	self:addEventCb(self.viewContainer, MailEvent.UpdateSelectMail, self._updateSelectMail, self)

	self._txtreservation = gohelper.findChildText(self.viewGO, "mailtipview/#go_right/#go_reservation1/#btn_reservation/Text")
	self._txtreservationEn = gohelper.findChildText(self.viewGO, "mailtipview/#go_right/#go_reservation1/#btn_reservation/Text/txtEn")
	self._txtcancelEn = gohelper.findChildText(self.viewGO, "mailtipview/#go_right/#go_reservation1/#btn_cancel/Text/txtEn")
	self._gobtnreservation = self._btnreservation.gameObject
	self._gobtnreservationCanel = self._btnreservationCanel.gameObject
	self._txtcancelEn.text = "CANCEL REMINDER"
end

function MailReserveScheduleView:_updateOpLockTime()
	self._opLockTime = Time.time + 1
end

function MailReserveScheduleView:_isOpLock()
	if self._opLockTime and self._opLockTime > Time.time then
		return true
	end

	return false
end

function MailReserveScheduleView:_updateSelectMail(mo)
	if not ReserveScheduleController.instance:isOpen() then
		gohelper.setActive(self._goreservation, false)

		return
	end

	local update = self._selectMO and self._selectMO.id == mo.id

	self._selectMO = mo
	self._reserveData = mo and mo:getJumpParamObjByKey(MailEnum.JumpKey.ReserveSchedule)

	gohelper.setActive(self._goreservation, self._reserveData and true or false)
	self:_onReserveScheduleUpdate()
	self:_queryReserveData(self._reserveData)
end

function MailReserveScheduleView:_queryReserveData(reserveData)
	if reserveData then
		local reserveId = self._reserveData.customEventId

		if not self._queryReserveFlagDic or not self._queryReserveFlagDic[reserveId] then
			ReserveScheduleController.instance:queryReserveData(reserveData)
		end
	end
end

function MailReserveScheduleView:_onReserveScheduleUpdate()
	if self._reserveData and ReserveScheduleController.instance:isOpen() then
		local reserveId = self._reserveData.customEventId
		local state = ReserveScheduleController.instance:getStateById(reserveId)
		local isCanel = state == ReserveScheduleEnum.QueryCode.Reserved
		local isReserve = state == ReserveScheduleEnum.QueryCode.Normal
		local isChanged = state == ReserveScheduleEnum.QueryCode.ReservedChanged

		gohelper.setActive(self._btnreservation, isReserve or isChanged)
		gohelper.setActive(self._btnreservationCanel, isCanel)

		self._txtreservation.text = luaLang(isChanged and "v4a2_mailview_reservedchanged" or "p_mailview_Text")
		self._txtreservationEn.text = isChanged and "UPDATE REMINDER" or "SET REMINDER"

		local isGray = ReserveScheduleController.instance:checkIsEndTime(self._reserveData)

		ZProj.UGUIHelper.SetGrayscale(self._gobtnreservation, isGray)
		ZProj.UGUIHelper.SetGrayscale(self._gobtnreservationCanel, isGray)
	end
end

function MailReserveScheduleView:onUpdateParam()
	return
end

function MailReserveScheduleView:onDestroyView()
	return
end

function MailReserveScheduleView:onOpen()
	self:addEventCb(ReserveScheduleController.instance, ReserveScheduleEvent.ReserveScheduleUpdate, self._onReserveScheduleUpdate, self)
end

function MailReserveScheduleView:onClose()
	return
end

return MailReserveScheduleView
