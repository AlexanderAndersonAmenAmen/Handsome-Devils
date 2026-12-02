SMODS.Joker({
	key = "deep_pockets",
	config = {
		extra = {
			slots = 2,
			consumeable_mult = 5,
		},
	},
	rarity = 2,
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.slots, card.ability.extra.consumeable_mult } }
	end,
	atlas = "Jokers",
	pos = { x = 1, y = 0 },
	cost = 6,
	unlocked = false,
	discovered = false,
	unlock_condition = { type = "hnds_joker_unlock", key = "deep_pockets" },
	locked_loc_vars = function(self)
	    return HNDS.joker_locked_loc_vars("deep_pockets")
	end,
	check_for_unlock = function(self, args)
	    return HNDS.joker_unlock_condition_met("deep_pockets", args)
	end,
	blueprint_compat = true,
	demicoloncompat = true,
	eternal_compat = true,
	perishable_compat = false,
	calculate = function(self, card, context)
		if context.other_consumeable and not context.other_consumeable.debuff then
			local mult = 1
			if HNDS.mod_loaded and HNDS.mod_loaded("Overflow") and context.other_consumeable.ability and context.other_consumeable.ability.immutable then
				mult = context.other_consumeable.ability.immutable.overflow_amount or mult
			end
			local target_consumeable = context.other_consumeable
			G.E_MANAGER:add_event(Event({
				func = function()
					if target_consumeable and not target_consumeable.removed and target_consumeable.juice_up then
						target_consumeable:juice_up(0.5, 0.5)
					end
					return true
				end,
			}))
			return { mult = card.ability.extra.consumeable_mult * mult }
		end
		if context.forcetrigger then
			return { mult = card.ability.extra.consumeable_mult }
		end
	end,
	add_to_deck = function(self, card, from_debuff)
		HNDS.change_consumable_slots(card.ability.extra.slots)
	end,
	remove_from_deck = function(self, card, from_debuff)
		HNDS.change_consumable_slots(-card.ability.extra.slots)
	end,
	joker_display_def = function(JokerDisplay)
		return {
			text = {
				{ text = "+" },
				{ ref_table = "card.joker_display_values", ref_value = "mult" }
			},
			text_config = { colour = G.C.UI.TEXT_LIGHT },
			calc_function = function(card)
				local mult = 0
				if G.consumeables and G.consumeables.cards then
					for _, c in ipairs(G.consumeables.cards) do
						if not c.debuff then
							local c_mult = 1
							if HNDS.mod_loaded and HNDS.mod_loaded("Overflow") then
								c_mult = c.ability.immutable and c.ability.immutable.overflow_amount or c_mult
							end
							mult = mult + card.ability.extra.consumeable_mult * c_mult
						end
					end
				end
				card.joker_display_values.mult = mult
			end
		}
	end,
	attributes = {"mult"}
})
