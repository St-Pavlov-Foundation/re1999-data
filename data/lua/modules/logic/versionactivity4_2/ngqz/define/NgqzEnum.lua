-- chunkname: @modules/logic/versionactivity4_2/ngqz/define/NgqzEnum.lua

module("modules.logic.versionactivity4_2.ngqz.define.NgqzEnum", package.seeall)

local NgqzEnum = _M

NgqzEnum.SmallGridSize = 5
NgqzEnum.BoardPixelSize = {
	x = 840,
	y = 840
}
NgqzEnum.UnitBaseBoardSize = {
	x = 3,
	y = 3
}
NgqzEnum.CharacterMoveDuration = 0.1
NgqzEnum.CellMoveSpeed = 1800
NgqzEnum.Direction = {
	Down = 2,
	Up = 1,
	Left = 3,
	Right = 4
}
NgqzEnum.DirectionOffset = {
	[NgqzEnum.Direction.Up] = {
		x = 0,
		y = -1
	},
	[NgqzEnum.Direction.Down] = {
		x = 0,
		y = 1
	},
	[NgqzEnum.Direction.Left] = {
		x = -1,
		y = 0
	},
	[NgqzEnum.Direction.Right] = {
		x = 1,
		y = 0
	}
}
NgqzEnum.Directions = {
	NgqzEnum.Direction.Up,
	NgqzEnum.Direction.Down,
	NgqzEnum.Direction.Left,
	NgqzEnum.Direction.Right
}
NgqzEnum.ElementType = {
	Monster = 2,
	Key = 1,
	Door = 3,
	Obstacle = 5,
	Start = 4
}
NgqzEnum.TaskState = {
	Completed = 2,
	Failed = 3,
	InProgress = 1
}
NgqzEnum.ActionType = {
	Defeat = "defeat",
	Drag = "drag",
	Unlock = "unlock",
	Move = "move"
}
NgqzEnum.AvailableActionType = {
	Defeat = "defeat",
	Pickup = "pickup"
}
NgqzEnum.AvailableActionTypes = {
	NgqzEnum.AvailableActionType.Pickup,
	NgqzEnum.AvailableActionType.Defeat
}
NgqzEnum.MoveCheckType = {
	Bounds = "bounds",
	Lock = "lock",
	Exit = "exit",
	Passable = "passable",
	Monster = "monster"
}
NgqzEnum.MoveCheckTypes = {
	NgqzEnum.MoveCheckType.Bounds,
	NgqzEnum.MoveCheckType.Lock,
	NgqzEnum.MoveCheckType.Monster,
	NgqzEnum.MoveCheckType.Passable,
	NgqzEnum.MoveCheckType.Exit
}
NgqzEnum.MoveRepeatInterval = 0.15
NgqzEnum.JoystickDeadZone = 0.3
NgqzEnum.MaxHistoryCount = 100
NgqzEnum.MonsterHitDuration = 0.5
NgqzEnum.ExitLeaveDuration = 2
NgqzEnum.CharacterBornDuration = 1

return NgqzEnum
