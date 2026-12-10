-- chunkname: @modules/logic/versionactivity2_7/act191/view/v4a0/Act191BallEquipView.lua

module("modules.logic.versionactivity2_7.act191.view.v4a0.Act191BallEquipView", package.seeall)

local Act191BallEquipView = class("Act191BallEquipView", BaseView)

function Act191BallEquipView:onInitView()
	self._scrollBall = gohelper.findChildScrollRect(self.viewGO, "#scroll_Ball")
	self._txtEquipCnt = gohelper.findChildText(self.viewGO, "#scroll_Ball/Viewport/Content/#txt_EquipCnt")
	self._goBallItem = gohelper.findChild(self.viewGO, "#scroll_Ball/Viewport/Content/#go_BallItem")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function Act191BallEquipView:onClickModalMask()
	self:closeThis()
end

function Act191BallEquipView:_editableInitView()
	self.actId = Activity191Model.instance:getActId()

	local gameInfo = Activity191Model.instance:getActInfo():getGameInfo()

	self.rouletteInfo = gameInfo and gameInfo.rouletteInfo
	self.ballCntMax = tonumber(Activity191Config.instance:getRouletteConstValue(Activity191Enum.RouletteConst.BallCntMax))
	self.ballTbls = {}
end

function Act191BallEquipView:onOpen()
	recthelper.setAnchor(self.viewGO.transform, -475, 80)
	self:addEventCb(Activity191Controller.instance, Activity191Event.RefreshRouletteWheel, self.refreshUI, self)
	self:addEventCb(Activity191Controller.instance, Activity191Event.RefreshRouletteWarehouse, self.refreshUI, self)
	self:refreshUI()
	gohelper.setActive(self._goBallItem, false)
end

function Act191BallEquipView:refreshUI()
	if not self.rouletteInfo then
		return
	end

	self.balls = {}
	self.equipBalls = self.rouletteInfo.roulette.balls
	self.equipCnt = #self.equipBalls

	for k, v in ipairs(self.equipBalls) do
		self.balls[k] = v.parts
	end

	local warehouseBalls = self.rouletteInfo:getBallsInWarehouse()

	tabletool.addValues(self.balls, warehouseBalls)

	self._txtEquipCnt.text = GameUtil.getSubPlaceholderLuaLangTwoParam(luaLang("act191ballequipcount"), self.equipCnt, self.ballCntMax)

	for k, v in ipairs(self.balls) do
		local tbl = self.ballTbls[k]

		if not tbl then
			tbl = self:getUserDataTb_()
			tbl.go = gohelper.cloneInPlace(self._goBallItem)

			local goProp = gohelper.findChild(tbl.go, "go_Prop")

			tbl.propItem = MonoHelper.addNoUpdateLuaComOnceToGo(goProp, Act191WheelPropItem)

			tbl.propItem:setCostFontSize(45)

			tbl.btnClick = gohelper.findChildButtonWithAudio(tbl.go, "btn_Click")

			self:addClickCb(tbl.btnClick, self._btnOnClick, self, k)

			tbl.btnSelect = gohelper.findChildButtonWithAudio(tbl.go, "btn_Select")

			self:addClickCb(tbl.btnSelect, self._btnOnSelect, self, k)

			tbl.goSelected = gohelper.findChild(tbl.go, "btn_Select/go_Selected")
			self.ballTbls[k] = tbl
		end

		tbl.propItem:setData(v)

		local isEquip = self:isBallEquip(v.uid)

		gohelper.setActive(tbl.goSelected, isEquip)
	end

	for i = #self.balls + 1, #self.ballTbls do
		gohelper.setActive(self.ballTbls[i].go, false)
	end
end

function Act191BallEquipView:_btnOnClick(index)
	local partsMo = self.balls[index]
	local isEquip = self:isBallEquip(partsMo.uid)
	local type = isEquip and Act191WheelTipView.OpenType.Wheel or Act191WheelTipView.OpenType.Warehouse
	local param = {
		openType = type,
		partsMo = partsMo,
		position = isEquip and self.equipBalls[index].position
	}

	ViewMgr.instance:openView(ViewName.Act191WheelTipView, param)
end

function Act191BallEquipView:_btnOnSelect(index)
	local partsMo = self.balls[index]
	local isEquip = self:isBallEquip(partsMo.uid)

	if isEquip then
		local isWarehouseFull = self.rouletteInfo:isWarehouseFull()

		if isWarehouseFull then
			GameFacade.showToast(ToastEnum.Act191UnequipWarehouseFull)
		else
			local sets = self.rouletteInfo.roulette:getBallUnequipSets(self.equipBalls[index].position)

			if sets then
				AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_common)
				Activity191Rpc.instance:sendSet191RoulettePartsRequest(self.actId, Activity191Enum.WheelPartType.Ball, sets)
			end
		end
	else
		local roulette = self.rouletteInfo.roulette
		local sets = roulette:getBallEquipSets(partsMo)

		if sets then
			if roulette:isLockBall(partsMo) and roulette.region.beginPos == 0 then
				self:closeThis()

				local container = ViewMgr.instance:getContainer(ViewName.Act191WheelView)
				local wheelView = container and container._views and container._views[1]

				if wheelView then
					wheelView:beginLockRegionSelect(sets)
				end
			else
				AudioMgr.instance:trigger(AudioEnum4_2.Act191.play_ui_xianjing_dqq_assemble)
				Activity191Rpc.instance:sendSet191RoulettePartsRequest(self.actId, Activity191Enum.WheelPartType.Ball, sets)
			end
		end
	end
end

function Act191BallEquipView:isBallEquip(uid)
	for _, v in ipairs(self.equipBalls) do
		if v.parts.uid == uid then
			return true, v.position
		end
	end

	return false
end

return Act191BallEquipView
