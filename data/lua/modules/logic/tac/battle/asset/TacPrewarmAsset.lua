-- chunkname: @modules/logic/tac/battle/asset/TacPrewarmAsset.lua

module("modules.logic.tac.battle.asset.TacPrewarmAsset", package.seeall)

local ChessType = TacBattleAssetEnum.ChessType
local CueType = TacBattleAssetEnum.CueType
local ProjectileType = TacBattleAssetEnum.ProjectileType
local AreaType = TacBattleEnum.AreaActorType
local TacPrewarmAsset = {
	frameBudgetS = 0.0015,
	maxCueActorCount = 32,
	maxAreaCounts = {
		[AreaType.Barrier] = 16,
		[AreaType.Intimidation] = 16,
		[AreaType.MultiHit] = 32
	},
	common = {
		hpBar = {
			perUnit = 1,
			max = 400
		},
		timelinePlayer = {
			perUnit = 1,
			max = 400
		},
		cues = {
			[CueType.HitEffect] = {
				perUnit = 0.6,
				max = 64
			},
			[CueType.Stun] = {
				perUnit = 0.5,
				max = 2
			}
		}
	},
	chess = {
		[ChessType.Infantry] = {
			cues = {
				[CueType.MwmjSkill1] = {
					perUnit = 1,
					max = 16
				}
			}
		},
		[ChessType.Cavalry] = {
			cues = {
				[CueType.GsqsSkill1] = {
					perUnit = 1,
					max = 16
				},
				[CueType.GsqsHit] = {
					perUnit = 1,
					max = 16
				}
			}
		},
		[ChessType.Assassin] = {
			cues = {
				[CueType.ChargingUp] = {
					perUnit = 1,
					max = 30
				},
				[CueType.TjmjSkill1] = {
					perUnit = 1,
					max = 30
				},
				[CueType.TjmjSkill2] = {
					perUnit = 1,
					max = 16
				}
			}
		},
		[ChessType.Priest] = {
			projectiles = {
				[ProjectileType.JjmjAttack] = {
					perUnit = 1.5,
					max = 32
				},
				[ProjectileType.JjmjHeal] = {
					perUnit = 1,
					max = 16
				}
			},
			cues = {
				[CueType.JjmjHeal] = {
					perUnit = 1.5,
					max = 32
				},
				[CueType.JjmjSkill2] = {
					perUnit = 1.5,
					max = 24
				},
				[CueType.Inspired] = {
					perUnit = 2,
					max = 16
				}
			},
			cueActor = {
				perUnit = 1.5,
				max = 24
			}
		},
		[ChessType.Engineer] = {
			cues = {
				[CueType.ChargingUp] = {
					perUnit = 1,
					max = 30
				},
				[CueType.PwmjSkill1] = {
					perUnit = 1,
					max = 30
				}
			},
			coinText = {
				perUnit = 1,
				max = 32
			}
		},
		[ChessType.Archer] = {
			projectiles = {
				[ProjectileType.FbmjAttack] = {
					perUnit = 1.5,
					max = 32
				},
				[ProjectileType.FbmjPiercing] = {
					perUnit = 1,
					max = 16
				}
			}
		},
		[ChessType.Mage] = {
			projectiles = {
				[ProjectileType.TxmjAttack] = {
					perUnit = 1.5,
					max = 32
				}
			},
			cues = {
				[CueType.TxmjSkill1] = {
					perUnit = 1.5,
					max = 24
				},
				[CueType.TxmjFireHit] = {
					perUnit = 2,
					max = 48
				},
				[CueType.TxmjBurn] = {
					perUnit = 2.5,
					max = 48
				},
				[CueType.TxmjSkill2] = {
					perUnit = 1.5,
					max = 24
				},
				[CueType.TxmjIceHit] = {
					perUnit = 2,
					max = 48
				},
				[CueType.TxmjCold] = {
					perUnit = 2.5,
					max = 48
				}
			},
			areas = {
				[AreaType.MultiHit] = {
					perUnit = 2,
					max = 24
				}
			}
		},
		[ChessType.Warlock] = {
			projectiles = {
				[ProjectileType.JhmjAttack] = {
					perUnit = 1.5,
					max = 32
				},
				[ProjectileType.JhmjPiercing] = {
					perUnit = 1,
					max = 16
				}
			},
			cues = {
				[CueType.JhmjSkill1] = {
					perUnit = 1,
					max = 12
				},
				[CueType.JhmjSkill2Hit] = {
					perUnit = 1,
					max = 16
				},
				[CueType.JhmjNightmareHit] = {
					perUnit = 1,
					max = 16
				},
				[CueType.StatusDebuff] = {
					perUnit = 2,
					max = 16
				}
			},
			areas = {
				[AreaType.Intimidation] = {
					perUnit = 1,
					max = 12
				}
			}
		},
		[ChessType.HeroCommander] = {
			cues = {
				[CueType.WpyyAttack] = {
					perUnit = 1,
					max = 8
				},
				[CueType.WpyySkill1] = {
					perUnit = 1,
					max = 8
				},
				[CueType.WpyySlamHit] = {
					perUnit = 2,
					max = 16
				}
			},
			areas = {
				[AreaType.MultiHit] = {
					perUnit = 1,
					max = 8
				}
			}
		},
		[ChessType.MeleeBoss] = {
			cues = {
				[CueType.ZcahzSkill1] = {
					perUnit = 1,
					max = 8
				},
				[CueType.ZcahzSkill1Ground] = {
					perUnit = 1,
					max = 8
				},
				[CueType.ZcahzSkill2] = {
					perUnit = 1,
					max = 8
				}
			},
			areas = {
				[AreaType.Barrier] = {
					perUnit = 1,
					max = 8
				}
			}
		},
		[ChessType.RangedBoss] = {
			projectiles = {
				[ProjectileType.TpdsAttack] = {
					perUnit = 1.5,
					max = 16
				}
			},
			cues = {
				[CueType.TpdsSkill1] = {
					perUnit = 1,
					max = 8
				},
				[CueType.TpdsRoot] = {
					perUnit = 2,
					max = 16
				},
				[CueType.TpdsSkill2] = {
					perUnit = 1,
					max = 8
				}
			},
			cueActor = {
				perUnit = 2,
				max = 12
			}
		}
	}
}

return TacPrewarmAsset
