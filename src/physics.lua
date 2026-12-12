sim_rpg.physics = {}

local TERMINAL_VEL = 40    -- предельная скорость падения (как у игроков)
local GROUND_FRICTION = 0.1  -- доля горизонтальной скорости, остающаяся за 1 секунду на земле

function sim_rpg.physics.step(self, dtime, moveresult)
	local vel = self.object:get_velocity()

	-- Терминальная скорость падения. Гравитацию применяет движок,
	-- мы только не даём вертикальной скорости уйти ниже предела.
	if vel.y < -TERMINAL_VEL then
		vel.y = -TERMINAL_VEL
	end

	-- Гашение горизонтального скольжения на земле.
	-- Формула с ^ dtime, чтобы торможение не зависело от частоты тиков.
	if moveresult and moveresult.touching_ground then
		local damp = GROUND_FRICTION ^ dtime
		vel.x = vel.x * damp
		vel.z = vel.z * damp
	end

	self.object:set_velocity(vel)
end
