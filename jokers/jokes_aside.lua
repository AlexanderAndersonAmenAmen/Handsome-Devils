SMODS.Joker({
	key = "jokes_aside",
	config = { extra = { x_mult = 1, scaling = 0.25, }, },
	rarity = 2,
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.x_mult, card.ability.extra.scaling } }
	end,
	atlas = "Jokers",
	pos = { x = 9, y = 0 },
	cost = 6,
	unlocked = false,
	discovered = false,
	unlock_condition = { type = "hnds_joker_unlock", key = "jokes_aside" },
	locked_loc_vars = function(self)
	    return HNDS.joker_locked_loc_vars("jokes_aside")
	end,
	check_for_unlock = function(self, args)
	    return HNDS.joker_unlock_condition_met("jokes_aside", args)
	end,
	blueprint_compat = true,
	demicoloncompat = true,
	eternal_compat = true,
	perishable_compat = false,
	calculate = function(self, card, context)
		if
			not context.blueprint
			and (
				(
					context.selling_card
					and context.card ~= card
					and G.GAME.blind.in_blind
					and context.card.ability.set == "Joker"
				) or context.forcetrigger
			)
		then
			SMODS.scale_card(card, {
				ref_table = card.ability.extra,
				ref_value = "x_mult",
				scalar_value = "scaling",
			})
			return nil, true
		end

		if context.joker_main or context.forcetrigger then
			return {
				xmult = card.ability.extra.x_mult,
			}
		end
	end,
	joker_display_def = function(JokerDisplay)
		return {
			text = {
				{
					border_nodes = {
						{ text = "X" },
						{ ref_table = "card.joker_display_values", ref_value = "x_mult", retrigger_type = "exp" }
					}
				}
			},
			calc_function = function(card)
				card.joker_display_values.x_mult = card.ability.extra.x_mult
			end
		}
	end,
	attributes = { "joker", "xmult", "scaling" }
})
