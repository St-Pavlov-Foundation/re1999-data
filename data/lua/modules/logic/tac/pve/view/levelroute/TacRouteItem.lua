-- chunkname: @modules/logic/tac/pve/view/levelroute/TacRouteItem.lua

module("modules.logic.tac.pve.view.levelroute.TacRouteItem", package.seeall)

local TacRouteItem = class("TacRouteItem", SimpleListItem)

function TacRouteItem:ctor(param)
	TacRouteItem.super.ctor(self, param)

	self._levelTypeIconNames = {
		"tac_cutscene_icon_3",
		"tac_cutscene_icon_2",
		"tac_cutscene_icon_4",
		"tac_cutscene_icon_1"
	}
end

function TacRouteItem:onInit(viewGO)
	self._state = nil
	self._goNormal = gohelper.findChild(viewGO, "normal")
	self._goCurrent = gohelper.findChild(viewGO, "current")
	self._goFinish = gohelper.findChild(viewGO, "finish")
	self._goFail = gohelper.findChild(viewGO, "fail")
	self._icons = {
		gohelper.findChildImage(self._goNormal, "#image_icon"),
		gohelper.findChildImage(self._goCurrent, "#image_icon"),
		gohelper.findChildImage(self._goFinish, "#image_icon"),
		gohelper.findChildImage(self._goFail, "#image_icon")
	}
end

function TacRouteItem:onItemShow(data)
	local currentRound = data.currentRound
	local nodeRound = data.nodeConfig.node

	if currentRound < nodeRound then
		self._state = "normal"
	elseif currentRound == nodeRound then
		self._state = "current"
	elseif data.result == TacEnum.PveNodeResult.Win or data.result == TacEnum.PveNodeResult.EncounterComplete then
		self._state = "finish"
	elseif data.result == TacEnum.PveNodeResult.Lose then
		self._state = "fail"
	else
		self._state = nil
	end

	self:_showState(data.isLoading and "normal" or self._state)

	if data.isLoading == false and self._state then
		local animator = self:getRootAnimator()

		animator.enabled = true

		animator:Play("to_" .. self._state, 0, 1)
		animator:Update(0)

		animator.enabled = false
	end

	local iconName = self._levelTypeIconNames[data.nodeConfig.levelType]

	for index = 1, #self._icons do
		UISpriteSetMgr.instance:setTacIconSprite(self._icons[index], iconName)
	end
end

function TacRouteItem:_showState(state)
	gohelper.setActive(self._goNormal, state == "normal")
	gohelper.setActive(self._goCurrent, state == "current")
	gohelper.setActive(self._goFinish, state == "finish")
	gohelper.setActive(self._goFail, state == "fail")
end

function TacRouteItem:playStateAnimation(callback, callbackObj)
	self:_showState(self._state)

	if self._state == nil or self._state == "normal" then
		callback(callbackObj)
	else
		AudioMgr.instance:trigger(AudioEnum4_2.TacOuter.play_ui_wulu_lucky_bag_gain)
		self:getRootAnimatorPlayer():Play("to_" .. self._state, callback, callbackObj)
	end
end

return TacRouteItem
