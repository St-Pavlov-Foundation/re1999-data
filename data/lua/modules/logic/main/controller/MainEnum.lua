-- chunkname: @modules/logic/main/controller/MainEnum.lua

module("modules.logic.main.controller.MainEnum", package.seeall)

local MainEnum = _M

MainEnum.SwitchType = {
	FightUI = 3,
	Scene = 2,
	Character = 1,
	VertinUI = 4
}
MainEnum.CategoryCellSize = {
	Compact = {
		width = 450,
		height = 90
	},
	Narrow = {
		width = 600,
		height = 90
	},
	Wide = {
		width = 780,
		height = 90
	}
}
MainEnum.MaxLockCount = 10

return MainEnum
