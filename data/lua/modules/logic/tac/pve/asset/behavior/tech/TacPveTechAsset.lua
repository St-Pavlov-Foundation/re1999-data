-- chunkname: @modules/logic/tac/pve/asset/behavior/tech/TacPveTechAsset.lua

module("modules.logic.tac.pve.asset.behavior.tech.TacPveTechAsset", package.seeall)

local TacPveTechAsset = class("TacPveTechAsset")

function TacPveTechAsset:ctor(config)
	self.actions = {}

	if string.nilorempty(config.attrPara) then
		return
	end

	local modifiers = {}

	for _, attrPara in ipairs(string.split(config.attrPara, "|")) do
		local params = string.splitToNumber(attrPara, "#")
		local attribute, value, modifierType = params[1], params[2], params[3]

		assert(modifierType == TacGasAssetEnum.AttributeModifierType.Percent or modifierType == TacGasAssetEnum.AttributeModifierType.Fixed, "科技属性修正方式只支持Percent或Fixed，techId: " .. config.id .. "，attrPara: " .. attrPara)

		local attributeConfig = TacBattleConfig.instance:getAttributeConfig(attribute)

		if modifierType == TacGasAssetEnum.AttributeModifierType.Percent or attributeConfig.isFixed then
			value = value / 100
		end

		table.insert(modifiers, TacGameplayModifierInfo.New({
			attribute = attribute,
			modifierType = modifierType,
			value = value
		}))
	end

	local chessType = tonumber(config.armType)

	if chessType == 0 then
		chessType = nil
	end

	table.insert(self.actions, {
		TacActionEnum.Action.CreateAllianceEffects,
		param = {
			target = TacBattleAssetEnum.BridgeTarget.ChessType,
			chessType = chessType,
			effect = TacAttributeEffectAsset.New(modifiers)
		}
	})
end

return TacPveTechAsset
