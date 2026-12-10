-- chunkname: @modules/logic/tac/tac/view/outer/TacOuterTalentView.lua

module("modules.logic.tac.tac.view.outer.TacOuterTalentView", package.seeall)

local TacOuterTalentView = class("TacOuterTalentView", BaseView)

function TacOuterTalentView:onInitView()
	self._scrolllist = gohelper.findChildScrollRect(self.viewGO, "root/#scroll_list")
	self._gocontent = gohelper.findChild(self.viewGO, "root/#scroll_list/Viewport/#go_content")
	self._gotalentItem = gohelper.findChild(self.viewGO, "root/#scroll_list/Viewport/#go_content/#go_talentItem")
	self._goempty = gohelper.findChild(self.viewGO, "root/#go_empty")
	self._gotopleft = gohelper.findChild(self.viewGO, "root/#go_topleft")

	if self._editableInitView then
		self:_editableInitView()
	end
end

function TacOuterTalentView:addEvents()
	return
end

function TacOuterTalentView:removeEvents()
	return
end

function TacOuterTalentView:_editableInitView()
	self.talentItemMap = self:getUserDataTb_()

	gohelper.setActive(self._gotalentItem, false)

	self.talentItemPrefabUrl = self.viewContainer:getSetting().otherRes[1]

	local actorGroupItemUrl = self.viewContainer:getSetting().otherRes[2]

	self._goactorGroupItem = self.viewContainer:getResInst(actorGroupItemUrl, self._gocontent, "actorGroupItemUrl")

	gohelper.setActive(self._goactorGroupItem, false)
end

function TacOuterTalentView:onUpdateParam()
	return
end

function TacOuterTalentView:onOpen()
	self.actorIdList = self.viewParam.actorIdList
	self.displayOnly = self.viewParam.displayOnly
	self.isFlip = self.viewParam.isFlip
	self.userLineUpMo = self.viewParam.userLineUpMo

	self:refreshUI()
end

function TacOuterTalentView:refreshUI()
	local playMode = TacOuterModel.instance:getPlayMode()

	for index, actorId in ipairs(self.actorIdList) do
		local isSlotEmpty = self:checkTalentSlotEmpty(playMode, actorId)

		if not isSlotEmpty then
			local actorCo = TacBattleConfig.instance:getUnitConfig(actorId)

			if actorCo.type == TacEnum.ActorType.Actor then
				local talentItem = self.talentItemMap[actorId]

				if not talentItem then
					talentItem = {
						pos = gohelper.clone(self._gotalentItem, self._gocontent, "actorItemPos")
					}
					talentItem.go = self.viewContainer:getResInst(self.talentItemPrefabUrl, talentItem.pos, "talentItem" .. actorId)

					local paramData = {
						isEdit = false,
						actorId = actorId,
						actorGroupItem = self._goactorGroupItem,
						viewAbLoader = self.viewContainer._abLoader,
						displayOnly = self.displayOnly,
						scrollList = self._scrolllist
					}

					talentItem.comp = MonoHelper.addLuaComOnceToGo(talentItem.go, TacOuterTalentItem, paramData)
					self.talentItemMap[actorId] = talentItem
				end

				talentItem.comp:setUserLineUpMo(self.userLineUpMo)
				talentItem.comp:setIsEnemy(self.isFlip)
				talentItem.comp:setPlayMode(playMode)
				gohelper.setActive(talentItem.pos, true)
				talentItem.comp:refreshUI()
			end
		end
	end

	gohelper.setActive(self._scrolllist.gameObject, tabletool.len(self.talentItemMap) > 0)
	gohelper.setActive(self._goempty, tabletool.len(self.talentItemMap) == 0)
end

function TacOuterTalentView:checkTalentSlotEmpty(playMode, actorId)
	local talentInfoMo = TacOuterModel.instance:getTalentInfo(actorId)
	local isSlotEmpty = not talentInfoMo or TacOuterModel.instance:isTalentSlotEmpty(playMode, self.isFlip, actorId, self.userLineUpMo)

	return isSlotEmpty
end

function TacOuterTalentView:onClose()
	return
end

function TacOuterTalentView:onDestroyView()
	return
end

return TacOuterTalentView
