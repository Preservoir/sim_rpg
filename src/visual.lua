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

-- Укладывание. Кровать не «запрыгивается», а занимается телепортом —
-- как у игрока: подошёл к кровати и оказался лежащим сверху. Если клетка
-- цели занята (матрас), NPC ставится на ярус выше и гравитация мягко
-- опускает его на поверхность. На пустой земле просто ложится на месте.
function sim_rpg.visual.lay(self, pos)
	local cell = vector.new(
		math.floor(pos.x), math.floor(pos.y + 0.5), math.floor(pos.z))
	local def = core.registered_nodes[core.get_node(cell).name]

	if def and def.walkable then
		local up = core.registered_nodes[core.get_node(
			vector.new(cell.x, cell.y + 1, cell.z)).name]
		if not (up and up.walkable) then
			self.object:set_pos(vector.new(pos.x, pos.y + 1, pos.z))
		end
		-- если и ярус выше занят (стена) — лежим там, где стоим
	else
		self.object:set_pos(pos)
	end

	self.object:set_velocity(vector.zero())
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
