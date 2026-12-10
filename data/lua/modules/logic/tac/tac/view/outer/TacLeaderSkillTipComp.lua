-- chunkname: @modules/logic/tac/tac/view/outer/TacLeaderSkillTipComp.lua

module("modules.logic.tac.tac.view.outer.TacLeaderSkillTipComp", package.seeall)

local TacLeaderSkillTipComp = class("TacLeaderSkillTipComp", LuaCompBase)

function TacLeaderSkillTipComp:init(viewGO)
	self._click = gohelper.getClickWithDefaultAudio(gohelper.findChild(viewGO, "#image_headicon"))
	self._goTip = gohelper.findChild(viewGO, "#go_SkillTip")
	self._animatorPlayer = SLFramework.AnimatorPlayer.Get(self._goTip)
	self._btnClose = gohelper.findChildButtonWithAudio(self._goTip, "#btn_close")
	self._scrollSkillTip = gohelper.findChildScrollRect(self._goTip, "#scroll_skillTip")
	self._txtName = gohelper.findChildTextMesh(self._goTip, "#scroll_skillTip/Viewport/SkillTip/#txt_SkillName")
	self._txtDesc = gohelper.findChildTextMesh(self._goTip, "#scroll_skillTip/Viewport/SkillTip/#txt_SkillTip")
	self._fixSkillTipBreakLine = MonoHelper.addNoUpdateLuaComOnceToGo(self._txtDesc.gameObject, FixTmpBreakLine)

	self:close()
end

function TacLeaderSkillTipComp:addEventListeners()
	self:addClickCb(self._click, self._onClick, self)
	self:addClickCb(self._btnClose, self._onClickClose, self)
end

function TacLeaderSkillTipComp:onDisable()
	self:close()
end

function TacLeaderSkillTipComp:setLeaderConfig(config)
	local skillConfig = config and TacBattleConfig.instance:getAbilityConfig(tonumber(config.abilityId))

	self._hasSkillConfig = skillConfig ~= nil

	if skillConfig then
		self._txtName.text = skillConfig.name
		self._txtDesc.text = TacController.instance:changeDescColor(skillConfig.skill_desc, TacEnum.LightColorList, TacEnum.DarkColorList)
		self._scrollSkillTip.verticalNormalizedPosition = 1

		self._fixSkillTipBreakLine:refreshTmpContent(self._txtDesc)
	end

	self:close()
end

function TacLeaderSkillTipComp:close()
	self._animatorPlayer:Stop()
	gohelper.setActive(self._goTip, false)
end

function TacLeaderSkillTipComp:_onClick()
	if not self._hasSkillConfig then
		return
	end

	if self._goTip.activeSelf then
		self:_onClickClose()
	else
		gohelper.setActive(self._goTip, true)
		self._animatorPlayer:Play("open", nil, nil)
	end
end

function TacLeaderSkillTipComp:_onClickClose()
	if self._goTip.activeSelf then
		self._animatorPlayer:Play("close", self.close, self)
	end
end

return TacLeaderSkillTipComp
