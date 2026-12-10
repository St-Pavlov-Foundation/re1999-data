-- chunkname: @modules/logic/tac/battle/asset/abilityblueprint/TacAbilityBlueprint_30026.lua

module("modules.logic.tac.battle.asset.abilityblueprint.TacAbilityBlueprint_30026", package.seeall)

local TacAbilityBlueprint_30026 = class("TacAbilityBlueprint_30026", TacAbilityBlueprintAsset)

function TacAbilityBlueprint_30026:ctor(abilityDefine)
	TacAbilityBlueprint_30026.super.ctor(self, abilityDefine)

	self._spawnParams = {}
end

function TacAbilityBlueprint_30026:createBlueprint()
	return self:createTimelineBlueprint({
		[TacBattleAssetEnum.TimelineNotify.Main] = self._spawnBarrier
	})
end

function TacAbilityBlueprint_30026:_spawnBarrier(context)
	local caster = context.context.caster
	local levelAsset = self.abilityDefine:getLevelAsset(context.context.spec.level)
	local x, y, z = caster.data:getPosition()
	local spawnParams = self._spawnParams

	spawnParams.x = x
	spawnParams.y = y
	spawnParams.z = z
	spawnParams.radius = levelAsset.areaRadius
	spawnParams.durationS = levelAsset.areaDurationS
	spawnParams.campId = caster.data.campId
	spawnParams.barrierCapacity = levelAsset.barrierCapacity
	spawnParams.cueTypes = self.abilityDefine.areaCueTypes

	caster.world.actorMgr:spawnBarrierAreaActor(spawnParams)
end

return TacAbilityBlueprint_30026
