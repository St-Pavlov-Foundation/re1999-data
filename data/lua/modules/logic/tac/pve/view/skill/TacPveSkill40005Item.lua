-- chunkname: @modules/logic/tac/pve/view/skill/TacPveSkill40005Item.lua

module("modules.logic.tac.pve.view.skill.TacPveSkill40005Item", package.seeall)

local TacPveSkill40005Item = class("TacPveSkill40005Item", SimpleListItem)

function TacPveSkill40005Item:onInit(viewGO)
	self._btnClickItem = gohelper.findChildClickWithDefaultAudio(viewGO, "#btn_click")
	self._goEmpty = gohelper.findChild(viewGO, "empty")
	self._goHas = gohelper.findChild(viewGO, "has")
	self._goSelected = gohelper.findChild(viewGO, "#go_selected")
	self._actorGroupComp = MonoHelper.addNoUpdateLuaComOnceToGo(gohelper.findChild(self._goHas, "tac_actorgroupitem"), TacOuterActorGroupItemComp)
end

function TacPveSkill40005Item:onItemShow(chessId)
	local hasChess = chessId ~= 0

	gohelper.setActive(self._goEmpty, not hasChess)
	gohelper.setActive(self._goHas, hasChess)

	if not hasChess then
		return
	end

	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacPve)

	self._actorGroupComp:initItem({
		level = 1,
		id = chessId
	}, false, world.resMgr.resLoader)
	self._actorGroupComp:setLimitHeight(TacEnum.ActorHeight.LeaderSkill)
end

function TacPveSkill40005Item:onSelectChange(isSelect)
	gohelper.setActive(self._goSelected, isSelect)
end

return TacPveSkill40005Item
