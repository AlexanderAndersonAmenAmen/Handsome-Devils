SMODS.Joker({
	key = "excommunicado",
	atlas = "Jokers",
	pos = { x = 3, y = 4 },
	rarity = 3,
	cost = 8,
	unlocked = false,
	discovered = false,
	unlock_condition = { type = "hnds_joker_unlock", key = "excommunicado" },
	locked_loc_vars = function(self)
	    return HNDS.joker_locked_loc_vars("excommunicado")
	end,
	check_for_unlock = function(self, args)
	    return HNDS.joker_unlock_condition_met("excommunicado", args)
	end,
	blueprint_compat = true,
	demicoloncompat = true,
	eternal_compat = true,
	perishable_compat = true,
	add_to_deck = function(self, card)
		HNDS.update_excom(card, true)
	end,
	remove_from_deck = function(self, card)
		HNDS.update_excom(card, false)
	end,
	calculate = function(self, card, context)
		if not (context.end_of_round and context.main_eval and not context.game_over) then return end
		if HNDS.mp_boss_reward_allowed and not HNDS.mp_boss_reward_allowed() then return end
		local game = G and G.GAME
		local blind = game and game.blind
		if not (context.beat_boss or (context.beat_boss == nil and type(blind) == 'table' and blind.boss)) then return end

        -- Boss rewards ignore skip-tag Ante limits but still respect bans and Conjuring.
        local pool, seen = {}, {}
        for _, raw in ipairs(HNDS.get_registered_tag_pool()) do
            local key = HNDS.conjuring_tag_key(raw)
            if HNDS.tag_opens_booster(key) and not seen[key] then
                seen[key] = true
                pool[#pool + 1] = key
                if key ~= 'tag_hnds_chaos_tag' and key ~= 'tag_hnds_cursed_tag' then
                    pool[#pool + 1] = key
                end
            end
        end
        if #pool == 0 then return end
        local selected = pseudorandom_element(pool, pseudoseed('hnds_excommunicado'))
        local tag = Tag(selected)
		if not (tag and tag.key and G.P_TAGS and G.P_TAGS[tag.key]) then return end

		add_tag(tag)
		card:juice_up()
		return { message = localize('k_hnds_plus_tag'), colour = G.C.GREEN }
	end,
	attributes = { "generation", "boss_blind" }
})
