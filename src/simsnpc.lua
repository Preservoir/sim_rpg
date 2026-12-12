-- sim_rpg/src/simsnpc.lua
-- Реестр всех NPC. Хранится в mod storage.
-- chunk_key = чанк, где NPC создан ("домашний" чанк). Транспортный слой
-- (nav/actions) позже ограничит перемещение этим чанком без явной команды.

sim_rpg.simsnpc = {
	by_id = {},   -- id -> { name, chunk_key }
}

local storage = core.get_mod_storage()

-- Имена для первого знакомства (латиница, locale потом)
local FIRST_NAMES = {
	"Anna", "Boris", "Clara", "Dima", "Elena",
	"Felix", "Greta", "Igor", "Nina", "Oleg",
}

function sim_rpg.simsnpc.chunk_key(pos)
	return ("%d_%d_%d"):format(
		math.floor(pos.x / 16),
		math.floor(pos.y / 16),
		math.floor(pos.z / 16)
	)
end

function sim_rpg.simsnpc.gen_id()
	return tostring(core.get_us_time()) .. math.random(1000, 9999)
end

function sim_rpg.simsnpc.random_name()
	return FIRST_NAMES[math.random(#FIRST_NAMES)]
end

-- Регистрация нового NPC. Всегда успешна: ограничений на количество нет.
function sim_rpg.simsnpc.register(pos, name)
	local id = sim_rpg.simsnpc.gen_id()
	sim_rpg.simsnpc.by_id[id] = {
		name      = name,
		chunk_key = sim_rpg.simsnpc.chunk_key(pos),
	}
	sim_rpg.simsnpc.save()
	return id
end

function sim_rpg.simsnpc.get(id)
	return sim_rpg.simsnpc.by_id[id]
end

function sim_rpg.simsnpc.save()
	storage:set_string("npcs", core.write_json(sim_rpg.simsnpc.by_id))
end

function sim_rpg.simsnpc.load()
	local raw = storage:get_string("npcs")
	if raw == "" then return end
	local data = core.parse_json(raw)
	if type(data) ~= "table" then return end
	sim_rpg.simsnpc.by_id = data
end

sim_rpg.simsnpc.load()