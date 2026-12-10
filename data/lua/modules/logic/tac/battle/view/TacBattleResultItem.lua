-- chunkname: @modules/logic/tac/battle/view/TacBattleResultItem.lua

module("modules.logic.tac.battle.view.TacBattleResultItem", package.seeall)

local TacBattleResultItem = class("TacBattleResultItem", SimpleListItem)

function TacBattleResultItem:onInit(viewGO)
	local actorGroupGO = gohelper.findChild(viewGO, "HeadIcon/tac_actorgroupitem")

	self._actorGroupComp = MonoHelper.addNoUpdateLuaComOnceToGo(actorGroupGO, TacOuterActorGroupItemComp)
	self._goMvp = gohelper.findChild(viewGO, "bg_mvp")
	self._txtName = gohelper.findChildTextMesh(viewGO, "HeadIcon/#txt_name")
	self._txtCount = gohelper.findChildTextMesh(viewGO, "progressHarm1/txt_num")
	self._txtKills = gohelper.findChildTextMesh(viewGO, "progressHarm2/txt_num")
	self._txtAverageDamage = gohelper.findChildTextMesh(viewGO, "progressHarm3/txt_num")
	self._txtDamageTaken = gohelper.findChildTextMesh(viewGO, "progressHarm4/txt_num")
	self._txtHealing = gohelper.findChildTextMesh(viewGO, "progressHarm5/txt_num")
	self._imageCount = gohelper.findChildImage(viewGO, "progressHarm1/progress")
	self._imageKills = gohelper.findChildImage(viewGO, "progressHarm2/progress")
	self._imageAverageDamage = gohelper.findChildImage(viewGO, "progressHarm3/progress")
	self._imageDamageTaken = gohelper.findChildImage(viewGO, "progressHarm4/progress")
	self._imageHealing = gohelper.findChildImage(viewGO, "progressHarm5/progress")
end

function TacBattleResultItem:onItemShow(data)
	self._actorGroupComp:initItem({
		level = 1,
		id = data.chessType
	}, false, self.viewContainer._abLoader)
	self._actorGroupComp:setLimitHeight(90)
	gohelper.setActive(self._goMvp, self.isFirstItem)

	self._txtName.text = TacBattleConfig.instance:getUnitConfig(data.chessType).name
	self._txtCount.text = tostring(data.count)
	self._txtKills.text = tostring(data.kills)
	self._txtAverageDamage.text = tostring(data.averageDamage)
	self._txtDamageTaken.text = tostring(data.damageTaken)
	self._txtHealing.text = tostring(data.healing)
	self._imageCount.fillAmount = data.countRatio
	self._imageKills.fillAmount = data.killsRatio
	self._imageAverageDamage.fillAmount = data.averageDamageRatio
	self._imageDamageTaken.fillAmount = data.damageTakenRatio
	self._imageHealing.fillAmount = data.healingRatio
end

return TacBattleResultItem
