-- chunkname: @modules/logic/college/view/order/CollegeOrderFinishView.lua

module("modules.logic.college.view.order.CollegeOrderFinishView", package.seeall)

local CollegeOrderFinishView = class("CollegeOrderFinishView", BaseView)

function CollegeOrderFinishView:onInitView()
	self.goinfo = gohelper.findChild(self.viewGO, "info")
	self._infoComp = MonoHelper.addNoUpdateLuaComOnceToGo(self.goinfo, CollegeOrderInfoItem)
	self._anim = gohelper.findComponentAnim(self.viewGO)
end

function CollegeOrderFinishView:onOpen()
	self._curIndex = 0
	self.haveReward = false
	self.haveBuff = false
	self.viewParam = GameUtil.rpcInfosToList(self.viewParam, CollegeBuildingOrderMo)

	for i, v in ipairs(self.viewParam) do
		if not string.nilorempty(v.co.reward) then
			for _, vv in ipairs(string.split(v.co.reward, "|")) do
				local arr = string.split(vv, "#")

				if arr[1] == "skill" then
					self.haveBuff = true
				elseif arr[1] == "item" then
					self.haveReward = true
				end
			end
		end

		if self.haveBuff and self.haveReward then
			break
		end
	end

	self:showNextInfo(true)
end

function CollegeOrderFinishView:showNextInfo(isFirst)
	self._curIndex = self._curIndex + 1
	self._orderMo = self.viewParam[self._curIndex]

	if not self._orderMo then
		if self.haveReward then
			CollegeController.instance:showToast(luaLang("college_toast_order_reward"))
		end

		if self.haveBuff then
			CollegeController.instance:showToast(luaLang("college_toast_order_buff"))
			CollegeController.instance:dispatchEvent(CollegeEvent.OnFlyBuffEffect)
		end

		self:closeThis()
	else
		CollegeAudioHelper.instance:playAudio(CollegeAudioEnum.CompleteMarketOrder)
		self._infoComp:updateInfo(self._orderMo)

		if not isFirst then
			self._anim.enabled = true

			self._anim:Play("open", 0, 0)
		end
	end
end

function CollegeOrderFinishView:onClickModalMask()
	self:showNextInfo()
end

function CollegeOrderFinishView:onClose()
	CollegeModel.instance:setMsgLock(false)
end

return CollegeOrderFinishView
