-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30021.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30021", package.seeall)

local TacAbilityBlueprint_30021 = class("TacAbilityBlueprint_30021", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30021:ctor(abilityDefine)
	TacAbilityBlueprint_30021.super.ctor(self, abilityDefine)

	self._effectSpecs = {}
	self._spawnParams = {
		effectSpecs = self._effectSpecs
	}
end

function TacAbilityBlueprint_30021:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Main] = self._spawnArea
	})
end

function TacAbilityBlueprint_30021:_spawnArea(context)
	local abilityContext = context.context
	local caster = abilityContext.caster
	local targetActor = caster.world.targetQuery:getAliveActor(abilityContext.targetUid)

	if not targetActor then
		return
	end

	local abilityDefine = self.abilityDefine
	local levelAsset = abilityDefine:getLevelAsset(abilityContext.spec.level)
	local x, y, z = targetActor.data:getPosition()
	local attack = caster.attr:getValue(TacGasAssetEnum.Attribute.Attack)
	local effectSpec = caster.effect:createEffectSpec(40005, abilityDefine)

	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.NightmareSourceValue, attack)
	effectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.NightmarePower, levelAsset.hpLossRate)

	local maxHpEffectSpec = caster.effect:createEffectSpec(42008, abilityDefine)

	maxHpEffectSpec:setSetByCallerMagnitude(TacGasAssetEnum.SetByCallerTag.IntimidationMaxHpRate, levelAsset.maxHpLossRate)
	maxHpEffectSpec:captureSourceAttributes(caster.world)

	local effectSpecs = self._effectSpecs

	effectSpecs[1] = effectSpec
	effectSpecs[2] = maxHpEffectSpec

	if caster.tag:hasTag(TacGasAssetEnum.Tag.WarlockIntimidationTraining) then
		local silenceSpec = caster.effect:createEffectSpec(42011, abilityDefine)

		silenceSpec:setDuration(abilityDefine.areaIntervalS)

		effectSpecs[3] = silenceSpec
	else
		effectSpecs[3] = nil
	end

	local spawnParams = self._spawnParams

	spawnParams.x, spawnParams.y, spawnParams.z = x, y, z
	spawnParams.radius = levelAsset.areaRadius
	spawnParams.durationS = levelAsset.areaDurationS
	spawnParams.intervalS = abilityDefine.areaIntervalS
	spawnParams.cueTypes = abilityDefine.areaCueTypes

	caster.world.actorMgr:spawnIntimidationAreaActor(spawnParams)

	effectSpecs[1], effectSpecs[2], effectSpecs[3] = nil
end

return TacAbilityBlueprint_30021
