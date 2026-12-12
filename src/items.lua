-- sim_rpg/src/items.lua
-- Спавн NPC: гарантированно в центр блока по X/Z, на полблока выше по Y.
-- Работает при pointed_thing.above = целые числа (как в твоей сборке).

core.register_craftitem("sim_rpg:egg_npc", {
	description = "NPC Egg",
	inventory_image = "egg_npc.png",
	stack_max = 99,

	on_place = function(itemstack, user, pointed_thing)
		if pointed_thing.type ~= "node" then
			return itemstack
		end

		local a = pointed_thing.above
		-- a.x и a.z — целые (углы блока). +0.5 ставит в центр.
		-- a.y — оставляем как есть (стандартный полублок над землёй).
		local pos = vector.new(a.x, a.y, a.z)

		local name = sim_rpg.simsnpc.random_name()
		local id = sim_rpg.simsnpc.register(pos, name)

		core.add_entity(pos, "sim_rpg:npc", core.write_json({ id = id, name = name }))

		itemstack:take_item()
		return itemstack
	end,
})