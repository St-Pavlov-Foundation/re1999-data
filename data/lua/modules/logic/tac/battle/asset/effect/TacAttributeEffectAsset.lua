-- chunkname: @modules/logic/tac/battle/asset/effect/TacAttributeEffectAsset.lua

module("modules.logic.tac.battle.asset.effect.TacAttributeEffectAsset", package.seeall)

local TacAttributeEffectAsset = class("TacAttributeEffectAsset", TacEffectAsset)

function TacAttributeEffectAsset:onInit(modifiers, durationPolicy, stackingType, grantedTags)
	assert(modifiers and #modifiers > 0, "属性Effect必须配置Modifier")

	self.modifiers = modifiers

	if type(durationPolicy) == "table" then
		local options = durationPolicy

		self.durationPolicy = options.durationPolicy or TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
		self.duration = options.duration or self.duration
		self.stackingType = options.stackingType or self.stackingType
		self.stackLimit = options.stackLimit or self.stackLimit

		if options.resetDurationOnRefresh ~= nil then
			self.resetDurationOnRefresh = options.resetDurationOnRefresh
		end

		self.grantedTags = options.grantedTags or self.grantedTags
		self.cues = options.cues or self.cues

		return
	end

	self.durationPolicy = durationPolicy or TacGasAssetEnum.GameplayEffectDurationPolicy.Infinite
	self.stackingType = stackingType or self.stackingType
	self.grantedTags = grantedTags or self.grantedTags
end

return TacAttributeEffectAsset
