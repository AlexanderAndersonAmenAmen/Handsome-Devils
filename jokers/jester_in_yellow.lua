SMODS.Joker({
	key = "jester_in_yellow",
	atlas = "Jokers",
	pos = { x = 2, y = 4 },
	rarity = 3,
	cost = 10,
	unlocked = false,
	discovered = false,
	unlock_condition = { type = "hnds_joker_unlock", key = "jester_in_yellow" },
	locked_loc_vars = function(self)
	    return HNDS.joker_locked_loc_vars("jester_in_yellow")
	end,
	check_for_unlock = function(self, args)
	    return HNDS.joker_unlock_condition_met("jester_in_yellow", args)
	end,
	blueprint_compat = true,
	demicoloncompat = false,
	eternal_compat = true,
	perishable_compat = true,
	config = { extra = { rounds = 3 } },
	loc_vars = function(self, info_queue, card)
		if info_queue and not (card and card.edition and (card.edition.negative or card.edition.key == 'e_negative')) then
			info_queue[#info_queue + 1] = G.P_CENTERS.e_negative
		end
		return { vars = { math.min(3, tonumber(card.ability.extra.rounds) or 3) } }
	end,
	calculate = function(self, card, context)

		if context.setting_blind and G.jokers and G.jokers.cards and #G.jokers.cards > 0 then
			local target = G.jokers.cards[1]

			if target and not target.ability.hnds_jester_negative_rounds and not (target.edition and target.edition.negative) then
				target:set_edition("e_negative")
				target:juice_up(0.3, 0.5)
				target.ability.hnds_jester_negative_rounds = math.min(3, tonumber(card.ability.extra.rounds) or 3)
				target:add_sticker('hnds_jester_temp_negative', true)
				if hnds_config and hnds_config.enableCustomSounds then

					local sound_key = pseudorandom('hnds_jiy_sfx') < (1 / 3)
						and 'hnds_jiy_superrare_sfx' or 'hnds_jiy_common_sfx'
					play_sound(sound_key, 1, 0.75)
				end
				return nil, true
			end
		end
	end,
	attributes = { "modify_card", "destroy_card", }
})

SMODS.Sticker {
	key = "jester_temp_negative",
	atlas = "Stickers",
	pos = { x = 0, y = 1 },
	badge_colour = HEX('545454'),
	rate = 0,
	sets = { Joker = true },
	should_apply = function(self, card, center, area, bypass_roll)
		if card.ability.hnds_cursed then return false end
		return SMODS.Sticker.should_apply(self, card, center, area, bypass_roll)
	end,
	apply = function(self, card, val)
		SMODS.Sticker.apply(self, card, val)
		if val then
			if SMODS and SMODS.Sticker and SMODS.Sticker.obj_buffer then
				for _, k in ipairs(SMODS.Sticker.obj_buffer) do
					if k ~= self.key and k ~= 'eternal' and k ~= 'hnds_cursed' and card.ability[k] then
						card:remove_sticker(k)
					end
				end
			end
			card.ability.hnds_jester_saved_sell_cost = card.sell_cost
			card.sell_cost = 0
			card.sell_cost_label = 0
		else
			if card.ability.hnds_jester_saved_sell_cost then
				card.sell_cost = card.ability.hnds_jester_saved_sell_cost
				card.sell_cost_label = card.ability.hnds_jester_saved_sell_cost
				card.ability.hnds_jester_saved_sell_cost = nil
			end
		end
	end,
	update = function(self, card, dt)

		if card.area and card.area.config and card.area.config.collection then return end
		if card.sell_cost ~= 0 then
			card.sell_cost = 0
			card.sell_cost_label = 0
		end
	end,
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.hnds_jester_negative_rounds or 0 } }
	end,
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval then
			card.ability.hnds_jester_negative_rounds =
				math.min(3, tonumber(card.ability.hnds_jester_negative_rounds) or 3) - 1
			if card.ability.hnds_jester_negative_rounds <= 0 then
				SMODS.calculate_effect({ message = localize("k_hnds_jester_fade") }, card)
				SMODS.destroy_cards(card, {immediate = true, bypass_eternal = true})
			else
				SMODS.calculate_effect({ message = localize{ type = "variable", key = "a_remaining", vars = { card.ability.hnds_jester_negative_rounds } } }, card)
			end
		end
	end,
}
