-- chunkname: @modules/logic/character/defines/CharacterSwitchEnum.lua

module("modules.logic.character.defines.CharacterSwitchEnum", package.seeall)

local CharacterSwitchEnum = _M

CharacterSwitchEnum.SowHeroPlanType = {
	Plan = 2,
	Normal = 1
}
CharacterSwitchEnum.MaxPlanCount = 2
CharacterSwitchEnum.PlanItemHeroCount = 8
CharacterSwitchEnum.PlanItemHeroSwitchTime = 3
CharacterSwitchEnum.PlanHeroLineOverCount = 5

return CharacterSwitchEnum
