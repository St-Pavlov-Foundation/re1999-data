-- chunkname: @modules/logic/tac/pve/asset/TacBattleLevels.lua

module("modules.logic.tac.pve.asset.TacBattleLevels", package.seeall)

local c = {
	[1001] = {
		displayUnitId = 10000,
		chess = {
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10006,
				level = 1,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			}
		}
	},
	[1002] = {
		displayUnitId = 10001,
		chess = {
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10005,
				level = 1,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					19
				}
			}
		}
	},
	[1003] = {
		displayUnitId = 10006,
		chess = {
			{
				id = 10006,
				level = 1,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10007,
				level = 2,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 1,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[1004] = {
		displayUnitId = 10010,
		chess = {
			{
				id = 10010,
				level = 1,
				attr = {},
				gridId = {
					7,
					8,
					12,
					13
				}
			},
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 2,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10005,
				level = 2,
				attr = {},
				gridId = {
					23
				}
			},
			{
				id = 10007,
				level = 1,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[2001] = {
		displayUnitId = 10000,
		chess = {
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			}
		}
	},
	[2002] = {
		displayUnitId = 10001,
		chess = {
			{
				id = 10001,
				level = 1,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10005,
				level = 1,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10001,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			}
		}
	},
	[2003] = {
		displayUnitId = 10006,
		chess = {
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			}
		}
	},
	[2004] = {
		displayUnitId = 10002,
		chess = {
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[2005] = {
		displayUnitId = 10006,
		chess = {
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10007,
				level = 2,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[2006] = {
		displayUnitId = 10001,
		chess = {
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 2,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10004,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			}
		}
	},
	[2007] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[2008] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[2009] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10003,
				level = 2,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[2010] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10007,
				level = 2,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			}
		}
	},
	[2011] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 2,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[2012] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10003,
				level = 2,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[2013] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10004,
				level = 4,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[2014] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[2015] = {
		displayUnitId = 10009,
		chess = {
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10004,
				level = 3,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10004,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10009,
				level = 2,
				attr = {},
				gridId = {
					16,
					17,
					21,
					22
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					23
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[2016] = {
		displayUnitId = 10010,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					2
				}
			},
			{
				id = 10010,
				level = 2,
				attr = {},
				gridId = {
					3,
					4,
					8,
					9
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					7
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					15
				}
			}
		}
	},
	[3001] = {
		displayUnitId = 10000,
		chess = {
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					18
				}
			}
		}
	},
	[3002] = {
		displayUnitId = 10001,
		chess = {
			{
				id = 10001,
				level = 1,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10005,
				level = 1,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10001,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 1,
				attr = {},
				gridId = {
					18
				}
			}
		}
	},
	[3003] = {
		displayUnitId = 10006,
		chess = {
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			}
		}
	},
	[3004] = {
		displayUnitId = 10002,
		chess = {
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[3005] = {
		displayUnitId = 10006,
		chess = {
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10007,
				level = 2,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[3006] = {
		displayUnitId = 10001,
		chess = {
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 2,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10004,
				level = 2,
				attr = {},
				gridId = {
					19
				}
			}
		}
	},
	[3007] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[3008] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[3009] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[3010] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			}
		}
	},
	[3011] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[3012] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10004,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[3013] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					7
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10004,
				level = 4,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					17
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			}
		}
	},
	[3014] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[3015] = {
		displayUnitId = 10009,
		chess = {
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10004,
				level = 4,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10004,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10009,
				level = 3,
				attr = {},
				gridId = {
					16,
					17,
					21,
					22
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					23
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[3016] = {
		displayUnitId = 10010,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					2
				}
			},
			{
				id = 10010,
				level = 3,
				attr = {},
				gridId = {
					3,
					4,
					8,
					9
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					7
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					15
				}
			}
		}
	},
	[4001] = {
		displayUnitId = 10000,
		chess = {
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					18
				}
			}
		}
	},
	[4002] = {
		displayUnitId = 10001,
		chess = {
			{
				id = 10001,
				level = 1,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10005,
				level = 1,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10001,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 1,
				attr = {},
				gridId = {
					18
				}
			}
		}
	},
	[4003] = {
		displayUnitId = 10006,
		chess = {
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					19
				}
			}
		}
	},
	[4004] = {
		displayUnitId = 10002,
		chess = {
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[4005] = {
		displayUnitId = 10006,
		chess = {
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[4006] = {
		displayUnitId = 10001,
		chess = {
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10004,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			}
		}
	},
	[4007] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10002,
				level = 1,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[4008] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10001,
				level = 1,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[4009] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[4010] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			}
		}
	},
	[4011] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10002,
				level = 4,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[4012] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[4013] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 5,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10004,
				level = 4,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[4014] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10005,
				level = 5,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10006,
				level = 5,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[4015] = {
		displayUnitId = 10009,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10004,
				level = 4,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10004,
				level = 4,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10009,
				level = 4,
				attr = {},
				gridId = {
					16,
					17,
					21,
					22
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					23
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[4016] = {
		displayUnitId = 10010,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					2
				}
			},
			{
				id = 10010,
				level = 4,
				attr = {},
				gridId = {
					3,
					4,
					8,
					9
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					7
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					15
				}
			}
		}
	},
	[5001] = {
		displayUnitId = 10000,
		chess = {
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10005,
				level = 1,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 1,
				attr = {},
				gridId = {
					18
				}
			}
		}
	},
	[5002] = {
		displayUnitId = 10001,
		chess = {
			{
				id = 10001,
				level = 1,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10001,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 1,
				attr = {},
				gridId = {
					18
				}
			}
		}
	},
	[5003] = {
		displayUnitId = 10006,
		chess = {
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					19
				}
			}
		}
	},
	[5004] = {
		displayUnitId = 10002,
		chess = {
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					20
				}
			}
		}
	},
	[5005] = {
		displayUnitId = 10006,
		chess = {
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[5006] = {
		displayUnitId = 10001,
		chess = {
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10004,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			}
		}
	},
	[5007] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					3
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					15
				}
			}
		}
	},
	[5008] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					23
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[5009] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10009,
				level = 4,
				attr = {},
				gridId = {
					2,
					3,
					7,
					8
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					15
				}
			}
		}
	},
	[5010] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10010,
				level = 4,
				attr = {},
				gridId = {
					12,
					13,
					17,
					18
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[5011] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10002,
				level = 4,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10002,
				level = 4,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					15
				}
			}
		}
	},
	[5012] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					23
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[5013] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10002,
				level = 5,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 5,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10004,
				level = 4,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10005,
				level = 5,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10005,
				level = 5,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10002,
				level = 5,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[5014] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10006,
				level = 5,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10007,
				level = 5,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10005,
				level = 5,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10007,
				level = 5,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10006,
				level = 5,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[5015] = {
		displayUnitId = 10009,
		chess = {
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10005,
				level = 5,
				attr = {},
				gridId = {
					3
				}
			},
			{
				id = 10006,
				level = 5,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10007,
				level = 5,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 5,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10003,
				level = 5,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10004,
				level = 5,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10005,
				level = 5,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10006,
				level = 5,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10007,
				level = 5,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10009,
				level = 5,
				attr = {},
				gridId = {
					16,
					17,
					21,
					22
				}
			},
			{
				id = 10010,
				level = 3,
				attr = {},
				gridId = {
					18,
					19,
					23,
					24
				}
			}
		}
	},
	[5016] = {
		displayUnitId = 10010,
		chess = {
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10003,
				level = 5,
				attr = {},
				gridId = {
					2
				}
			},
			{
				id = 10006,
				level = 5,
				attr = {},
				gridId = {
					3
				}
			},
			{
				id = 10010,
				level = 5,
				attr = {},
				gridId = {
					4,
					5,
					9,
					10
				}
			},
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 5,
				attr = {},
				gridId = {
					7
				}
			},
			{
				id = 10007,
				level = 5,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 5,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10006,
				level = 5,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10004,
				level = 5,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10009,
				level = 3,
				attr = {},
				gridId = {
					16,
					17,
					21,
					22
				}
			},
			{
				id = 10005,
				level = 5,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10005,
				level = 5,
				attr = {},
				gridId = {
					23
				}
			}
		}
	},
	[6001] = {
		displayUnitId = 10000,
		chess = {
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10005,
				level = 1,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10000,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 1,
				attr = {},
				gridId = {
					18
				}
			}
		}
	},
	[6002] = {
		displayUnitId = 10001,
		chess = {
			{
				id = 10001,
				level = 1,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10005,
				level = 1,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10006,
				level = 1,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10001,
				level = 1,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10005,
				level = 1,
				attr = {},
				gridId = {
					18
				}
			}
		}
	},
	[6003] = {
		displayUnitId = 10006,
		chess = {
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					3
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					7
				}
			},
			{
				id = 10006,
				level = 2,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10006,
				level = 1,
				attr = {},
				gridId = {
					15
				}
			}
		}
	},
	[6004] = {
		displayUnitId = 10002,
		chess = {
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					7
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					17
				}
			},
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[6005] = {
		displayUnitId = 10006,
		chess = {
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10007,
				level = 2,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 2,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10002,
				level = 2,
				attr = {},
				gridId = {
					19
				}
			}
		}
	},
	[6006] = {
		displayUnitId = 10001,
		chess = {
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10003,
				level = 2,
				attr = {},
				gridId = {
					3
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10004,
				level = 2,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10001,
				level = 2,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 2,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10004,
				level = 2,
				attr = {},
				gridId = {
					15
				}
			}
		}
	},
	[6007] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					2
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					3
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 3,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					7
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10005,
				level = 3,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					15
				}
			}
		}
	},
	[6008] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10004,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 3,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					17
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10004,
				level = 3,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					22
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					23
				}
			},
			{
				id = 10004,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[6009] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10009,
				level = 5,
				attr = {},
				gridId = {
					2,
					3,
					7,
					8
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 3,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10002,
				level = 3,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					15
				}
			}
		}
	},
	[6010] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10010,
				level = 5,
				attr = {},
				gridId = {
					17,
					18,
					22,
					23
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10007,
				level = 3,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10006,
				level = 3,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[6011] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					3
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10002,
				level = 5,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 5,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10005,
				level = 4,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10002,
				level = 5,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 4,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					15
				}
			}
		}
	},
	[6012] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10006,
				level = 5,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10007,
				level = 4,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10003,
				level = 4,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10006,
				level = 5,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10000,
				level = 4,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10006,
				level = 4,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[6013] = {
		displayUnitId = 10003,
		chess = {
			{
				id = 10001,
				level = 5,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10002,
				level = 5,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10002,
				level = 5,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 5,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 5,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10005,
				level = 6,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10004,
				level = 5,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10001,
				level = 5,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 5,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10005,
				level = 6,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10004,
				level = 5,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10001,
				level = 5,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10003,
				level = 5,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10005,
				level = 6,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10004,
				level = 5,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10001,
				level = 5,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10002,
				level = 5,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10002,
				level = 5,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[6014] = {
		displayUnitId = 10007,
		chess = {
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10003,
				level = 5,
				attr = {},
				gridId = {
					2
				}
			},
			{
				id = 10006,
				level = 5,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10007,
				level = 6,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10005,
				level = 5,
				attr = {},
				gridId = {
					9
				}
			},
			{
				id = 10004,
				level = 5,
				attr = {},
				gridId = {
					10
				}
			},
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 5,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10007,
				level = 6,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10005,
				level = 5,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10007,
				level = 6,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10005,
				level = 5,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10004,
				level = 5,
				attr = {},
				gridId = {
					20
				}
			},
			{
				id = 10000,
				level = 5,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10003,
				level = 5,
				attr = {},
				gridId = {
					22
				}
			},
			{
				id = 10006,
				level = 5,
				attr = {},
				gridId = {
					24
				}
			}
		}
	},
	[6015] = {
		displayUnitId = 10009,
		chess = {
			{
				id = 10009,
				level = 5,
				attr = {},
				gridId = {
					1,
					2,
					6,
					7
				}
			},
			{
				id = 10003,
				level = 6,
				attr = {},
				gridId = {
					3
				}
			},
			{
				id = 10010,
				level = 5,
				attr = {},
				gridId = {
					4,
					5,
					9,
					10
				}
			},
			{
				id = 10007,
				level = 6,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10000,
				level = 6,
				attr = {},
				gridId = {
					11
				}
			},
			{
				id = 10003,
				level = 6,
				attr = {},
				gridId = {
					12
				}
			},
			{
				id = 10006,
				level = 6,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10004,
				level = 6,
				attr = {},
				gridId = {
					14
				}
			},
			{
				id = 10002,
				level = 6,
				attr = {},
				gridId = {
					15
				}
			},
			{
				id = 10000,
				level = 6,
				attr = {},
				gridId = {
					16
				}
			},
			{
				id = 10007,
				level = 6,
				attr = {},
				gridId = {
					17
				}
			},
			{
				id = 10006,
				level = 6,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10005,
				level = 6,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10000,
				level = 6,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10007,
				level = 6,
				attr = {},
				gridId = {
					22
				}
			},
			{
				id = 10003,
				level = 6,
				attr = {},
				gridId = {
					23
				}
			},
			{
				id = 10004,
				level = 6,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10002,
				level = 6,
				attr = {},
				gridId = {
					25
				}
			}
		}
	},
	[6016] = {
		displayUnitId = 10010,
		chess = {
			{
				id = 10001,
				level = 6,
				attr = {},
				gridId = {
					1
				}
			},
			{
				id = 10003,
				level = 6,
				attr = {},
				gridId = {
					2
				}
			},
			{
				id = 10007,
				level = 6,
				attr = {},
				gridId = {
					3
				}
			},
			{
				id = 10005,
				level = 6,
				attr = {},
				gridId = {
					4
				}
			},
			{
				id = 10004,
				level = 6,
				attr = {},
				gridId = {
					5
				}
			},
			{
				id = 10001,
				level = 6,
				attr = {},
				gridId = {
					6
				}
			},
			{
				id = 10003,
				level = 6,
				attr = {},
				gridId = {
					7
				}
			},
			{
				id = 10005,
				level = 6,
				attr = {},
				gridId = {
					8
				}
			},
			{
				id = 10010,
				level = 5,
				attr = {},
				gridId = {
					9,
					10,
					14,
					15
				}
			},
			{
				id = 10009,
				level = 5,
				attr = {},
				gridId = {
					11,
					12,
					16,
					17
				}
			},
			{
				id = 10007,
				level = 6,
				attr = {},
				gridId = {
					13
				}
			},
			{
				id = 10005,
				level = 6,
				attr = {},
				gridId = {
					18
				}
			},
			{
				id = 10006,
				level = 6,
				attr = {},
				gridId = {
					19
				}
			},
			{
				id = 10001,
				level = 6,
				attr = {},
				gridId = {
					21
				}
			},
			{
				id = 10003,
				level = 6,
				attr = {},
				gridId = {
					22
				}
			},
			{
				id = 10007,
				level = 6,
				attr = {},
				gridId = {
					23
				}
			},
			{
				id = 10004,
				level = 6,
				attr = {},
				gridId = {
					24
				}
			},
			{
				id = 10002,
				level = 6,
				attr = {},
				gridId = {
					25
				}
			}
		}
	}
}

return c
