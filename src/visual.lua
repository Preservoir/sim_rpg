-- sim_rpg/src/visual.lua
-- Действие -> анимация character.b3d (диапазоны кадров стоковой модели).

sim_rpg.visual = {}

local ANIM = {
	stand = { frames = { x = 0,   y = 79  }, speed = 30 },
	walk  = { frames = { x = 168, y = 187 }, speed = 30 },
	sit   = { frames = { x = 81,  y = 160 }, speed = 30 },
	lay   = { frames = { x = 162, y = 166 }, speed = 5  },
	mine  = { frames = { x = 189, y = 198 }, speed = 30 },
}

function sim_rpg.visual.set_action(self, action)
	self.action = action
	local a = ANIM[action]
	if a then
		self.object:set_animation(a.frames, a.speed)
	end
end

function sim_rpg.visual.lay(self, pos)
	self.object:set_pos(pos)
	sim_rpg.visual.set_action(self, "lay")
	self.lay_until = core.get_gametime() + 15  -- полежал 15 сек — встал
end