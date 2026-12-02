SMODS.Consumable({
	object_type = "Consumable",
	set = "Spectral",
	name = "Abyss",
	key = "abyss",
	discovered = false,
	order = 1,
	cost = 4,
	atlas = "Consumables",
	pos = { x = 0, y = 0 },
	config = { max_highlighted = 1 },
	loc_vars = function(self, info_queue, card)

		info_queue[#info_queue + 1] = G.P_SEALS["hnds_black"]
		return {
			vars = { card.ability.max_highlighted },
		}
	end,
	use = function(self, card, area, copier)
		for i = 1, #G.hand.highlighted do
			local highlighted = G.hand.highlighted[i]
			G.E_MANAGER:add_event(Event({
				func = function()
					play_sound("tarot1")
					highlighted:juice_up(0.3, 0.5)
					return true
				end,
			}))
			G.E_MANAGER:add_event(Event({
				trigger = "after",
				delay = 0.1,
				func = function()
					if highlighted then
						highlighted:set_seal("hnds_black", nil, true)
					end
					return true
				end,
			}))
		end
		delay(0.5)
		G.E_MANAGER:add_event(Event({
			trigger = "after",
			delay = 0.2,
			func = function()
				G.hand:unhighlight_all()
				return true
			end,
		}))
	end,
	force_use = function(self, card, area)
		local cards = Cryptid and Cryptid.get_highlighted_cards({ G.hand }, {}, 1, card.ability.max_highlighted)
		for i = 1, #cards do
			local highlighted = cards[i]
			G.E_MANAGER:add_event(Event({
				func = function()
					play_sound("tarot1")
					highlighted:juice_up(0.3, 0.5)
					return true
				end,
			}))
			G.E_MANAGER:add_event(Event({
				trigger = "after",
				delay = 0.1,
				func = function()
					if highlighted then
						highlighted:set_seal("hnds_black")
					end
					return true
				end,
			}))
		end
		delay(0.5)
		G.E_MANAGER:add_event(Event({
			trigger = "after",
			delay = 0.2,
			func = function()
				G.hand:unhighlight_all()
				return true
			end,
		}))
	end,
	demicoloncompat = true,
})
