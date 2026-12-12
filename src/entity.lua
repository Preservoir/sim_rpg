-- sim_rpg/src/entity.lua (ревизия 4 — исправленная)
-- Entity + физика + навигация + действия.

-- Живой индекс: id -> entity. Наполняется on_activate, чистится on_deactivate.
sim_rpg.actors = {}

core.register_entity("sim_rpg:npc", {
	initial_properties = {
		physical             = true,
		collide_with_objects = false,
		collisionbox         = { -0.3, 0.0, -0.3, 0.3, 1.7, 0.3 },
		selectionbox         = { -0.35, 0.0, -0.35, 0.35, 1.8, 0.35 },
		visual               = "mesh",
		mesh                 = "character.b3d",
		textures             = { "character.png" },
		visual_size          = { x = 1, y = 1 },
		nametag              = "?",
		nametag_color        = "#ffffff",
		static_save          = true
	},

	on_activate = function(self, staticdata, dtime_s)
		if not staticdata or staticdata == "" then
			self.object:remove()
			return
		end

		local data = core.parse_json(staticdata)
		if type(data) ~= "table" or not data.id then
			self.object:remove()
			return
		end

		local record = sim_rpg.simsnpc.get(data.id)
		if not record then
			self.object:remove()
			return
		end

		self.id = data.id
		sim_rpg.actors[data.id] = self
		self.action = "stand"
		self.target_pos = nil
		self.move_speed = 2.0

		self.object:set_nametag_attributes({
			text  = record.name,
			color = "#ffffff"
		})

		-- Бессмертие: нельзя убить ударом
		self.object:set_armor_groups({ immortal = 1 })
	end,

		on_step = function(self, dtime, moveresult)
print(dump(self.object:get_acceleration()))
		sim_rpg.physics.step(self, dtime, moveresult)
		sim_rpg.nav.step(self, dtime)

		if self.lay_until and core.get_gametime() > self.lay_until then
			self.lay_until = nil
			sim_rpg.visual.set_action(self, "stand")
		end
	end,

	on_deactivate = function(self, removal)
		if self.id then
			sim_rpg.actors[self.id] = nil
		end
	end,

	on_rightclick = function(self, clicker)
		local item = clicker:get_wielded_item()
		if item and item:get_name() == "sim_rpg:sim_scepter" then
			sim_rpg.scepter.show_menu(clicker, self)
		end
	end,

	get_staticdata = function(self)
		return core.write_json({ id = self.id })
	end
})
