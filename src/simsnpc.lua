-- sim_rpg/src/simsnpc.lua
-- Реестр всех NPC. Хранится в mod storage.
-- block_key = чанк, где NPC создан ("домашний" чанк). Транспортный слой
-- (nav/actions) позже ограничит перемещение этим чанком без явной команды.

sim_rpg.simsnpc = {
	by_id = {},   -- id -> { name, block_key }
}

local S = sim_rpg.simsnpc

local storage = core.get_mod_storage()

-- Имена для первого знакомства (латиница, locale потом)
local FIRST_NAMES = {
	"Anna", "Boris", "Clara", "Dima", "Elena",
	"Felix", "Greta", "Igor", "Nina", "Oleg",
}

function S.block_key(pos)
	return ("%d_%d_%d"):format(
		math.floor(pos.x / 16),
		math.floor(pos.y / 16),
		math.floor(pos.z / 16)
	)
end

function S.gen_id()
	return tostring(core.get_us_time()) .. math.random(1000, 9999)
end

function S.random_name()
	return FIRST_NAMES[math.random(#FIRST_NAMES)]
end

-- Регистрация нового NPC. Всегда успешна: ограничений на количество нет.
function S.register(pos, name)
	local id = S.gen_id()
	S.by_id[id] = {
		name      = name or S.random_name(),
		block_key = S.block_key(pos),
	}
	S.save()
	return id
end

function S.get(id)
	return S.by_id[id]
end

-- Rename an NPC and persist. Returns false if id is unknown.
function S.set_name(id, name)
	local rec = S.by_id[id]
	if not rec then return false end
	rec.name = name
	S.save()
	return true
end

-- Resettle an NPC into the block of `pos` and persist.
-- Returns false if id is unknown.
function S.set_block(id, pos)
	local rec = S.by_id[id]
	if not rec then return false end
	rec.block_key = S.block_key(pos)
	S.save()
	return true
end

function S.save()
	storage:set_string("npcs", core.write_json(S.by_id))
end

function S.load()
	local raw = storage:get_string("npcs")
	if raw == "" then return end
	local data = core.parse_json(raw)
	if type(data) ~= "table" then return end
	S.by_id = data
end

S.load()
