SMODS.Joker({
	key = "last_laugh",
	atlas = "Jokers",
	pos = { x = 9, y = 3 },
	rarity = 3,
	cost = 8,
	unlocked = false,
	discovered = false,
	unlock_condition = { type = "hnds_joker_unlock", key = "last_laugh" },
	locked_loc_vars = function(self)
	    return HNDS.joker_locked_loc_vars("last_laugh")
	end,
	check_for_unlock = function(self, args)
	    return HNDS.joker_unlock_condition_met("last_laugh", args)
	end,
	blueprint_compat = false,
	demicoloncompat = true,
	eternal_compat = false,
	perishable_compat = true,
	config = { extra = { draw = 1, draw_scaling = 1, destroy = 9999, } },
	loc_vars = function(self, info_queue, card)
		local extra = card and card.ability and card.ability.extra or self.config.extra
		local draw = tonumber(extra.draw) or 1
		return { vars = { draw, tonumber(extra.destroy) or 9999, draw == 1 and "card" or "cards" } }
	end,
	calculate = function(self, card, context)
		if (context.selling_self or context.forcetrigger) and G.hand and G.hand.cards and #G.hand.cards > 0 then
			local game, hand = G.GAME, G.hand
			local destroy = tonumber(card.ability.extra.destroy) or 9999
			if destroy ~= destroy then destroy = 9999 end
			SMODS.draw_cards(card.ability.extra.draw)
			G.E_MANAGER:add_event(Event({
				func = function()

					if G.GAME ~= game or G.hand ~= hand or not hand.cards then return true end
					local destroyed_cards = {}
					local temp_hand = {}
					local hand_order = {}
					for i, playing_card in ipairs(hand.cards) do
						temp_hand[#temp_hand + 1] = playing_card
						hand_order[playing_card] = i
					end
					table.sort(temp_hand,
						function(a, b)
							local a_id, b_id = tonumber(a.playing_card), tonumber(b.playing_card)
							if not a_id or a_id ~= a_id then a_id = math.huge end
							if not b_id or b_id ~= b_id then b_id = math.huge end
							if a_id ~= b_id then return a_id < b_id end
							return hand_order[a] < hand_order[b]
						end
					)
					pseudoshuffle(temp_hand, 'lastlaugh')
					local count = math.max(0, math.min(#temp_hand, math.floor(destroy)))
					for i = 1, count do destroyed_cards[#destroyed_cards + 1] = temp_hand[i] end
					SMODS.destroy_cards(destroyed_cards)
					if not (card.REMOVED or card.removed) then card:juice_up() end
					return true
				end,
			}))
			return { message = localize("k_hnds_boom"), colour = G.C.RED, }
		end
		if (context.end_of_round and context.main_eval) or context.forcetrigger then
			card.ability.extra.draw = card.ability.extra.draw + card.ability.extra.draw_scaling
			return { colour = G.C.RED, card = card, message = localize("k_hnds_boom_timer"), }
		end
	end,
	joker_display_def = function(JokerDisplay)
		return {
			text = {
				{ ref_table = "card.joker_display_values", ref_value = "destroy_count" }
			},
			text_config = { colour = G.C.UI.TEXT_LIGHT },
			calc_function = function(card)
				card.joker_display_values.destroy_count = math.min(card.ability.extra.destroy, (G.hand and G.hand.cards and #G.hand.cards) or 0)
			end
		}
	end,
	attributes = { "destroy_card" }
})
