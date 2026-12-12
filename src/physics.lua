-- sim_rpg/src/physics.lua
-- Гравитация и посадка на землю.
-- Коллизии считает движок (entity physical=true), нам остаётся скорость.
-- Упрощено из mobkit (MIT), https://github.com/terminalstatic/mobkit

sim_rpg.physics = {}

local GRAVITY      = 9.8   -- как у игроков
local TERMINAL_VEL = 40    -- предельная скорость падения
local FRICTION     = 0.8   -- гашение горизонтального скольжения на земле

function sim_rpg.physics.step(self, dtime, moveresult)
	local vel = self.object:get_velocity()

	-- гравитация
	vel.y = vel.y - GRAVITY * dtime
	if vel.y < -TERMINAL_VEL then
		vel.y = -TERMINAL_VEL
	end

	-- на земле: гасим падение и скольжение
	if moveresult and moveresult.touching_ground then
		if vel.y < 0 then
			vel.y = 0
		end
		vel.x = vel.x * FRICTION
		vel.z = vel.z * FRICTION
	end

	self.object:set_velocity(vel)
end
