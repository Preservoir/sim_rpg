-- sim_rpg/src/visual.lua
-- Действие -> анимация character.b3d (диапазоны кадров стоковой модели).
-- Приёмники прибытия (sleep_in / work_in / stand_in) живут здесь:
-- nav.step по достижении точки вызывает их по имени из sim_rpg.visual.

sim_rpg.visual = {}

local ANIM = {
	stand = { frames = { x = 0,   y = 79  }, speed = 30 },
	walk  = { frames = { x = 168, y = 187 }, speed = 30 },
	sit   = { frames = { x = 81,  y = 160 }, speed = 30 },
	lay   = { frames = { x = 162, y = 166 }, speed = 5  },
	mine  = { frames = { x = 189, y = 198 }, speed = 30 },
	work  = { frames = { x = 189, y = 198 }, speed = 30 }, -- те же кадры, что у mine: пока не нарисуем свою
}

function sim_rpg.visual.set_action(self, action)
	self.action = action
	local a = ANIM[action]
	if a then
		self.object:set_animation(a.frames, a.speed)
	end
end

-- Прибытие = играть анимацию бесконечно, до новой команды.
-- Таймер «полежал 15 сек — встал» отменён: lay_until больше не ставится,
-- entity.lua увидит nil и не потревожит спящего.

function sim_rpg.visual.lay(self, pos)
	self.object:set_pos(pos)
	sim_rpg.visual.set_action(self, "lay")
end

function sim_rpg.visual.sleep_in(self, pos)
	sim_rpg.visual.lay(self, pos)
end

function sim_rpg.visual.work_in(self, pos)
	sim_rpg.visual.set_action(self, "work")
end

function sim_rpg.visual.stand_in(self, pos)
	sim_rpg.visual.set_action(self, "stand")
end
