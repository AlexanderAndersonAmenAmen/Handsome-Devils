local STRESSED_KEY = 'hnds_stressed'

function HNDS.prepare_stressed_pins(area)
	if not (G and G.GAME and area and area == G.jokers and area.cards)
		or (area.config and area.config.collection) then return end
	local serial = tonumber(G.GAME.hnds_stressed_pin_serial) or 0
	for _, joker in ipairs(area.cards) do
		local ability = joker.ability
		if ability and ability[STRESSED_KEY] then
			serial = math.max(serial, tonumber(ability.hnds_stressed_pin_order) or 0)
		end
	end
	for _, joker in ipairs(area.cards) do
		local ability = joker.ability
		if ability and ability[STRESSED_KEY] and not tonumber(ability.hnds_stressed_pin_order) then
			serial = serial + 1
			ability.hnds_stressed_pin_order = serial
		end
	end
	G.GAME.hnds_stressed_pin_serial = serial
end

function HNDS.compare_stressed_pins(area, a, b)
	if not (G and area == G.jokers) or (area.config and area.config.collection) then return end
	local a_right = a.ability and a.ability[STRESSED_KEY] and not a.ignore_pinned or false
	local b_right = b.ability and b.ability[STRESSED_KEY] and not b.ignore_pinned or false
	if a_right ~= b_right then return b_right end
	if a_right then
		local a_order = tonumber(a.ability.hnds_stressed_pin_order) or a.sort_id or 0
		local b_order = tonumber(b.ability.hnds_stressed_pin_order) or b.sort_id or 0
		if a_order ~= b_order then return a_order < b_order end
	end
end

local function stressed_rounds(rounds)
	return math.max(1, math.min(3, math.floor(tonumber(rounds) or 3)))
end

function HNDS.apply_stressed(target, rounds)
	if not (target and target.ability and target.add_sticker)
		or target.ability[STRESSED_KEY] or target.getting_sliced or target.removed or target.REMOVED
		or (HNDS.is_billy_piece and HNDS.is_billy_piece(target)) then return false end
	target:add_sticker(STRESSED_KEY, true)
	if not target.ability[STRESSED_KEY] then return false end
	target.ability.hnds_stressed_rounds = stressed_rounds(rounds)
	target:juice_up(0.3, 0.5)
	if hnds_config and hnds_config.enableCustomSounds then
		play_sound('hnds_stressed', 1, 0.75)
	end
	return true
end

function HNDS.process_stressed_round(context)
	if not (context.end_of_round and context.main_eval and G and G.jokers and G.jokers.cards) then return end
	local sticker = SMODS.Stickers[STRESSED_KEY]
	if not sticker then return end
	for i = #G.jokers.cards, 1, -1 do
		local joker = G.jokers.cards[i]
		if joker.ability and joker.ability[STRESSED_KEY] then sticker:calculate(joker, context) end
	end
end

local stressed_copy_ref = copy_card
function copy_card(...)
	local card = stressed_copy_ref(...)
	if card and card.ability and card.ability[STRESSED_KEY] then
		card.ability.hnds_stressed_pin_order = nil
	end
	return card
end

SMODS.Joker({
	key = "grim_jester",
	atlas = "Jokers",
	pos = { x = 2, y = 4 },
	rarity = 3,
	cost = 10,
	unlocked = false,
	discovered = false,
	unlock_condition = { type = "hnds_joker_unlock", key = "grim_jester" },
	locked_loc_vars = function(self)
	    return HNDS.joker_locked_loc_vars("grim_jester")
	end,
	check_for_unlock = function(self, args)
	    return HNDS.joker_unlock_condition_met("grim_jester", args)
	end,
	blueprint_compat = true,
	demicoloncompat = false,
	eternal_compat = true,
	perishable_compat = true,
	config = { extra = { rounds = 3 } },
	loc_vars = function(self, info_queue, card)
		local extra = card and card.ability and card.ability.extra or self.config.extra
		local rounds = stressed_rounds(extra.rounds)
		if info_queue then
			info_queue[#info_queue + 1] = { key = STRESSED_KEY, set = 'Other', vars = { rounds } }
		end
		return { vars = { rounds } }
	end,
	calculate = function(self, card, context)

		if context.setting_blind and G.jokers and G.jokers.cards and #G.jokers.cards > 0 then
			local target = G.jokers.cards[1]

			if HNDS.apply_stressed(target, card.ability.extra.rounds) then
				return nil, true
			end
		end
	end,
	attributes = { "modify_card", "destroy_card", }
})

SMODS.Sticker {
	key = "stressed",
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
		local applied = card.ability[self.key]
		if val and not applied then HNDS.prepare_stressed_pins(G and G.jokers) end
		SMODS.Sticker.apply(self, card, val)
		if val then
			if not applied then
				local game = G and G.GAME
				local serial = (game and tonumber(game.hnds_stressed_pin_serial) or 0) + 1
				if game then game.hnds_stressed_pin_serial = serial end
				card.ability.hnds_stressed_pin_order = serial
				card.ability.hnds_stressed_rounds = stressed_rounds(card.ability.hnds_stressed_rounds)
				card.ability.hnds_stressed_round_token = nil
				card.ability.hnds_stressed_expired = nil
			end
			if not (card.edition and (card.edition.negative or card.edition.key == 'e_negative')) then
				card:set_edition('e_negative')
			end
			if SMODS and SMODS.Sticker and SMODS.Sticker.obj_buffer then
				for _, k in ipairs(SMODS.Sticker.obj_buffer) do
					if k ~= self.key and k ~= 'eternal' and k ~= 'hnds_cursed' and card.ability[k] then
						card:remove_sticker(k)
					end
				end
			end
			if not applied then card.ability.hnds_stressed_saved_sell_cost = card.sell_cost end
			card.sell_cost = 0
			card.sell_cost_label = 0
		else
			if card.ability.hnds_stressed_saved_sell_cost then
				card.sell_cost = card.ability.hnds_stressed_saved_sell_cost
				card.sell_cost_label = card.ability.hnds_stressed_saved_sell_cost
				card.ability.hnds_stressed_saved_sell_cost = nil
			end
			card.ability.hnds_stressed_rounds = nil
			card.ability.hnds_stressed_pin_order = nil
			card.ability.hnds_stressed_round_token = nil
			card.ability.hnds_stressed_expired = nil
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
		local rounds = card and card.ability and card.ability.hnds_stressed_rounds
		return { vars = { rounds == nil and 3 or math.max(0, math.min(3, tonumber(rounds) or 3)) } }
	end,
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and not context.blueprint and not context.retrigger_joker
			and not context.individual and not context.repetition
			and card.area == G.jokers and not (card.getting_sliced or card.removed or card.REMOVED)
			and not card.ability.hnds_stressed_expired then
			local token = HNDS.round_effect_token()
			if card.ability.hnds_stressed_round_token == token then return end
			card.ability.hnds_stressed_round_token = token
			card.ability.hnds_stressed_rounds =
				math.max(0, math.min(3, tonumber(card.ability.hnds_stressed_rounds) or 3) - 1)
			if card.ability.hnds_stressed_rounds <= 0 then
				card.ability.hnds_stressed_expired = true
				if HNDS.formosana_is_protected and HNDS.formosana_is_protected(card) then return end
				SMODS.calculate_effect({ message = localize('k_hnds_quote_grim_jester') }, card)
				card.hnds_stressed_fading = true
				if card:start_dissolve() ~= false then card.getting_sliced = true end
			else
				SMODS.calculate_effect({ message = localize{ type = "variable", key = "a_remaining", vars = { card.ability.hnds_stressed_rounds } } }, card)
			end
		end
	end,
}
