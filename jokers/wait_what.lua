local function hnds_wait_what_disguise_area(card)
	if not (card and card.area) then return false end
	if G and G.pack_cards and card.area == G.pack_cards then return true end
	return card.area.config and card.area.config.type == 'shop' or false
end

local function hnds_wait_what_replace_odds(card)
	local extra = card.ability.extra

	return extra.replace_chance or extra.tag_chance or 10
end

SMODS.Joker({
	key = "wait_what",
	atlas = "Jokers",
	pos = { x = 4, y = 4 },
	rarity = 1,
	cost = 2,
	unlocked = false,
	discovered = false,
	unlock_condition = { type = "hnds_joker_unlock", key = "wait_what", hidden = true },
	locked_loc_vars = function(self)
		return { vars = {} }
	end,
	check_for_unlock = function(self, args)
		return HNDS.joker_unlock_condition_met("wait_what", args)
	end,
	blueprint_compat = true,
	demicoloncompat = true,
	eternal_compat = true,
	perishable_compat = true,
	config = { extra = { xmult = 4, replace_chance = 10 } },
	loc_vars = function(self, info_queue, card)
		local numerator, denominator = SMODS.get_probability_vars(card, 1, hnds_wait_what_replace_odds(card), 'hnds_wait_what')
		return { vars = { card.ability.extra.xmult, numerator, denominator } }
	end,
	generate_ui = function(self, info_queue, card, desc_nodes, specific_vars, full_UI_table)
		local disguise_area = hnds_wait_what_disguise_area(card)
		local disguised = disguise_area and not (card.ability and card.ability.hnds_wait_what_revealed)
		local hidden_collection = not self.discovered and not disguise_area

		self.no_main_mod_badge = disguised or hidden_collection
		full_UI_table.name = localize { type = 'name', key = self.key, set = 'Joker' }

		if hidden_collection then
			localize { type = 'unlocks', key = self.key, set = 'Joker', nodes = desc_nodes, vars = {} }
			return
		end

		local key = disguised and 'j_joker' or self.key
		local vars = disguised and { G.P_CENTERS.j_joker.config.mult } or self:loc_vars(info_queue, card).vars
		if disguised then full_UI_table.name = localize { type = 'name', key = key, set = 'Joker' } end
		localize { type = 'descriptions', key = key, set = 'Joker', nodes = desc_nodes, vars = vars }
	end,
	set_card_type_badge = function(self, card, badges)
		badges[#badges + 1] = create_badge(localize('k_common'), G.C.CHIPS, G.C.WHITE, 1.2)
	end,
	update = function(self, card, dt)
		if card.area and card.area.config and card.area.config.collection then return end
		local revealed = card.ability and card.ability.hnds_wait_what_revealed
		local should_disguise = hnds_wait_what_disguise_area(card) and not revealed
		if card.ability and card.ability.hnds_wait_what_visual_disguised ~= should_disguise then
			card.ability.hnds_wait_what_visual_disguised = should_disguise
			card:set_sprites(should_disguise and G.P_CENTERS.j_joker or G.P_CENTERS.j_hnds_wait_what)
		end
	end,
	set_ability = function(self, card, initial, delay_sprites)
		if card.ability then card.ability.hnds_wait_what_visual_disguised = false end
		card:set_sprites(G.P_CENTERS.j_hnds_wait_what)
	end,
	add_to_deck = function(self, card, from_debuff)
		card.ability.hnds_wait_what_revealed = true
		card.ability.hnds_wait_what_visual_disguised = false
		card:set_sprites(G.P_CENTERS.j_hnds_wait_what)
	end,
	calculate = function(self, card, context)

		if context.joker_main then
			return { xmult = card.ability.extra.xmult }
		end

		if context.end_of_round and not context.individual and not context.repetition and not context.game_over then

			if SMODS.pseudorandom_probability(card, 'wait_what_replace', 1, hnds_wait_what_replace_odds(card), 'hnds_wait_what') then
				local game = G.GAME
				G.E_MANAGER:add_event(Event({
					func = function()
						if G.GAME ~= game or not G.jokers then return true end
						replace_jokers_keep_rarity(G.jokers.cards)
						play_sound('generic1')
						return true
					end
				}))
				return {
					message = localize('k_hnds_quote_wait_what'),
					colour = G.C.FILTER,
					card = card
                }
			end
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
				card.joker_display_values.x_mult = card.ability.extra.xmult
			end
		}
	end,
	attributes = { "xmult" }
})
