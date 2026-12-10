-- chunkname: @modules/logic/tac/battle/view/TacBattleInfoComp.lua

module("modules.logic.tac.battle.view.TacBattleInfoComp", package.seeall)

local TacBattleInfoComp = class("TacBattleInfoComp", LuaCompBase)

function TacBattleInfoComp:init(viewGO)
	self._animator = gohelper.findComponentAnim(viewGO)
	self._txtHit = gohelper.findChildTextMesh(viewGO, "#hit/#num")
	self._goLifeHp = gohelper.findChild(viewGO, "#go_Hp")
	self._txtLifeHp = gohelper.findChildTextMesh(self._goLifeHp, "#txt_Hp")
	self._goHpBar = gohelper.findChild(viewGO, "#go_hpBar")
	self._imageHeadIcon = gohelper.findChildImage(viewGO, "head/#image_headicon")

	local headGO = gohelper.findChild(viewGO, "head")

	if gohelper.findChild(headGO, "#go_SkillTip") then
		self._leaderSkillTipComp = MonoHelper.addNoUpdateLuaComOnceToGo(headGO, TacLeaderSkillTipComp)
	end

	self._imageHp = gohelper.findChildImage(viewGO, "#go_hpBar/#image_hpfg/hpfg_normal")
	self._imageHpHit = gohelper.findChildImage(viewGO, "#go_hpBar/#image_hpfg/hpfg_hitcolor")
	self._txtHp = gohelper.findChildTextMesh(viewGO, "#go_hpBar/#image_hpfg/#txt_Hp")
	self._hpHitTweenId = nil
	self._hpHitTweenDuration = 0.5

	gohelper.setActive(self._imageHpHit.gameObject, true)
end

function TacBattleInfoComp:onOpen(campId)
	self._animator.enabled = true

	self._animator:Play("idle", 0, 0)

	local world = QGameplayController.instance:getWorld(QGameplayEnum.WorldType.TacBattle)

	self._battleData = world.battleData
	self._campId = campId
	self._lastHpInt = nil
	self._lastMaxHpInt = nil

	self:addEventCb(self._battleData, TacBattleEvent.OnCampHpChange_TacBattle, self._onCampHpChange, self)
	gohelper.setActive(self._goHpBar, true)
	self:_refreshHp()

	local camp = world:getCamp(campId)
	local leaderConfig = camp.leader and camp.leader.config
	local headIcon = leaderConfig and leaderConfig.headIcon or camp.displayUnitId and TacBattleConfig.instance:getUnitConfig(camp.displayUnitId).icon

	gohelper.setActive(self._imageHeadIcon.gameObject, headIcon ~= nil)

	if headIcon then
		UISpriteSetMgr.instance:setTacIconSprite(self._imageHeadIcon, headIcon)
	end

	if self._leaderSkillTipComp then
		self._leaderSkillTipComp:setLeaderConfig(leaderConfig)
	end
end

function TacBattleInfoComp:onClose()
	if self._leaderSkillTipComp then
		self._leaderSkillTipComp:close()
	end

	self:removeEventCb(self._battleData, TacBattleEvent.OnCampHpChange_TacBattle, self._onCampHpChange, self)
	self:_stopHpHitTween()

	self._lastHpInt = nil
	self._lastMaxHpInt = nil
	self._battleData = nil
end

function TacBattleInfoComp:onDestroy()
	self:_stopHpHitTween()
end

function TacBattleInfoComp:setLifeHp(hp, showDamage)
	self._txtHit.text = showDamage and tostring(hp - self.lifeHp) or ""
	self.lifeHp = hp

	gohelper.setActive(self._goLifeHp, hp ~= nil)

	if hp ~= nil then
		self._txtLifeHp.text = hp
	end
end

function TacBattleInfoComp:_onCampHpChange(campId)
	if campId == self._campId then
		self:_refreshHp(true)
	end
end

function TacBattleInfoComp:_refreshHp(animate)
	local campHp = self._battleData.campHp[self._campId]
	local hpFillAmount = campHp.maxHp > 0 and math.max(0, math.min(campHp.hp / campHp.maxHp, 1)) or 0

	self:_stopHpHitTween()

	if animate and hpFillAmount < self._imageHp.fillAmount then
		self._hpHitTweenId = ZProj.TweenHelper.DOFillAmount(self._imageHpHit, hpFillAmount, self._hpHitTweenDuration, self._onHpHitTweenComplete, self, nil, EaseType.Linear)
	else
		self._imageHpHit.fillAmount = hpFillAmount
	end

	self._imageHp.fillAmount = hpFillAmount

	local hp = math.max(0, math.min(campHp.hp, campHp.maxHp))
	local tolerance = TacBattleEnum.CampHpTolerance
	local hpInt = math.floor(hp + tolerance)
	local maxHpInt = math.floor(campHp.maxHp + tolerance)

	if self._lastHpInt ~= hpInt or self._lastMaxHpInt ~= maxHpInt then
		self._lastHpInt = hpInt
		self._lastMaxHpInt = maxHpInt
		self._txtHp.text = string.format("%d/%d", hpInt, maxHpInt)
	end
end

function TacBattleInfoComp:_onHpHitTweenComplete()
	self._hpHitTweenId = nil
end

function TacBattleInfoComp:_stopHpHitTween()
	if self._hpHitTweenId then
		ZProj.TweenHelper.KillById(self._hpHitTweenId, false)

		self._hpHitTweenId = nil
	end
end

return TacBattleInfoComp
