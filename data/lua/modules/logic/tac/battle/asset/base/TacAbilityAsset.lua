-- chunkname: @modules/logic/tac/battle/asset/base/TacAbilityAsset.lua

module("modules.logic.tac.battle.asset.base.TacAbilityAsset", package.seeall)

local TacAbilityAsset = class("TacAbilityAsset")

function TacAbilityAsset:ctor()
	self.activationEffectSpecs = nil
	self.blueprint = nil
	self.timeline = nil
	self.effectDefines = nil
	self.autoActivate = false
	self.isProactive = false
	self.startOnCooldown = false
	self.autoActivateOnCooldownEnd = false
	self.cooldownOnEnd = false
	self.isMoveStop = false
	self.requiresMovement = false
	self.includeTargetRadius = false
	self.targetSelection = nil
	self.assetTags = nil
	self._tagSet = nil
	self.activationOwnedTags = nil
	self.activationBlockedTags = nil
	self.levelAsset = nil
end

function TacAbilityAsset:onCreateEffectSpecs(level, caster)
	return self.activationEffectSpecs
end

function TacAbilityAsset:getLevelAsset(level)
	return self.levelAsset and self.levelAsset[level]
end

function TacAbilityAsset:getCooldown(level, caster)
	local levelAsset = self:getLevelAsset(level)

	return levelAsset and levelAsset.cdS
end

function TacAbilityAsset:getRange(level, caster)
	local levelAsset = self:getLevelAsset(level)

	return levelAsset and levelAsset.range
end

function TacAbilityAsset:findTarget(caster, range)
	return caster.world.targetQuery:findBest(caster, self.targetSelection, range, self.includeTargetRadius)
end

function TacAbilityAsset:hasTag(tag)
	local tagSet = self._tagSet

	if tagSet == nil then
		tagSet = TacTagComponent.buildStaticTagSet(self.assetTags)
		self._tagSet = tagSet
	end

	return tagSet and tagSet[tag] == true or false
end

return TacAbilityAsset
