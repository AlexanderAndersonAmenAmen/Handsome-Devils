
SMODS.Tag:take_ownership('top_up', { min_ante = 3 }, true)

function HNDS.count_drawn_suit(cards, suit)
    if type(cards) ~= 'table' then return 0 end
    local count = 0
    for _, playing_card in ipairs(cards) do
        if playing_card and not playing_card.debuff and type(playing_card.is_suit) == 'function' and playing_card:is_suit(suit) then
            count = count + 1
        end
    end
    return count
end

function HNDS.threshold_gains(extra, amount)
    local threshold = math.max(1, tonumber(extra and extra.cards_per_gain) or 1)
    local before = tonumber(extra and extra.cards_drawn) or 0
    local after = before + math.max(0, tonumber(amount) or 0)
    extra.cards_drawn = after
    return math.floor(after / threshold) - math.floor(before / threshold)
end

function HNDS.threshold_remaining(extra)
    local threshold = math.max(1, tonumber(extra and extra.cards_per_gain) or 1)
    local progress = (tonumber(extra and extra.cards_drawn) or 0) % threshold
    return progress == 0 and threshold or threshold - progress
end




function HNDS.get_unique_suits(scoring_hand, bypass_debuff, flush_calc)

	local suits = {}

	for k, _ in pairs(SMODS.Suits) do
		suits[k] = 0
	end


	for _, card in ipairs(scoring_hand or {}) do
		if not (HNDS.safe_has_any_suit and HNDS.safe_has_any_suit(card) or false) then
			for suit, count in pairs(suits) do
				if card:is_suit(suit, bypass_debuff, flush_calc) and count == 0 then
					suits[suit] = count + 1
					break
				end
			end
		end
	end


	for _, card in ipairs(scoring_hand or {}) do
		if HNDS.safe_has_any_suit and HNDS.safe_has_any_suit(card) then
			for suit, count in pairs(suits) do
				if card:is_suit(suit, bypass_debuff, flush_calc) and count == 0 then
					suits[suit] = count + 1
					break
				end
			end
		end
	end


	local num_suits = 0

	for _, v in pairs(suits) do
		if v > 0 then
			num_suits = num_suits + 1
		end
	end

	return num_suits
end


-- The normal get_next_tag_key call builds blind-skip rewards. All other
-- calls to poll_tag/get_current_pool exclude Extinction, leaving Wait, What?'s
-- direct Tag constructor as the sole non-skip generation path.
if type(get_next_tag_key) == 'function' and not HNDS._extinction_skip_wrapped then
    HNDS._extinction_skip_wrapped = true
    local prior_next_tag = get_next_tag_key
    function get_next_tag_key(...)
        local previous = HNDS._extinction_native_skip_choice
        HNDS._extinction_native_skip_choice = true
        local result = { pcall(prior_next_tag, ...) }
        HNDS._extinction_native_skip_choice = previous
        if not result[1] then error(result[2], 0) end
        return unpack(result, 2)
    end
end

-- Challenge bans must apply to tags created by effects as well as the
-- ordinary skip rewards. Some generation paths bypass the game's pool checks.
function HNDS.is_tag_banned(key)
    if not key or key == 'UNAVAILABLE' then return true end
    if key == 'tag_hnds_extinction_tag' and not HNDS._extinction_native_skip_choice then return true end
    local game = G and G.GAME
    if not game then return false end
    local ante = game.round_resets and game.round_resets.ante
    if key == 'tag_top_up' and ante and ante < 3 then return true end
    if game.banned_keys and game.banned_keys[key] then return true end
    return game.challenge == 'c_hnds_dark_ritual'
        and HNDS.art_gallery_banned_tags
        and HNDS.art_gallery_banned_tags[key] == true or false
end

-- Art Gallery removes the normal tag availability gates (including
-- min_ante and in_pool restrictions), but never its challenge bans. Build
-- the pool from registered tags only for this challenge; other runs retain
-- Steamodded's original get_current_pool logic and restrictions.
if type(get_current_pool) == 'function' and not HNDS._art_gallery_tag_pool_wrapped then
    HNDS._art_gallery_tag_pool_wrapped = true
    local get_current_pool_ref = get_current_pool
    function get_current_pool(_type, ...)
        local pool, pool_key = get_current_pool_ref(_type, ...)
        if _type ~= 'Tag' or not (G and G.GAME
            and G.GAME.challenge == 'c_hnds_dark_ritual' and G.P_TAGS)
        then
            return pool, pool_key
        end

        local available, seen = {}, {}
        local function add_tag_key(key)
            if type(key) == 'string' and key ~= 'UNAVAILABLE'
                and G.P_TAGS[key] and not seen[key]
                and not HNDS.is_tag_banned(key)
            then
                seen[key] = true
                available[#available + 1] = key
            end
        end

        -- Retain native ordering for tags that are normally available.
        for _, key in ipairs(type(pool) == 'table' and pool or {}) do
            add_tag_key(key)
        end

        -- Append normally restricted tags in stable order. This deliberately
        -- ignores min_ante and in_pool solely while playing Art Gallery.
        local extra = {}
        for key, tag in pairs(G.P_TAGS) do
            if type(key) == 'string' and type(tag) == 'table'
                and not seen[key] and not HNDS.is_tag_banned(key)
            then
                extra[#extra + 1] = key
            end
        end
        table.sort(extra, function(a, b)
            local a_order = tonumber(G.P_TAGS[a].order) or math.huge
            local b_order = tonumber(G.P_TAGS[b].order) or math.huge
            return a_order == b_order and a < b or a_order < b_order
        end)
        for _, key in ipairs(extra) do add_tag_key(key) end
        return available, pool_key
    end
end

function HNDS.get_registered_tag_pool()
    local pool = {}
    local tags = G.P_TAGS or {}
    local remap = HNDS.conjuring_tag_key
    for key in pairs(tags) do
        local effective_key = remap and remap(key) or key
        if tags[effective_key] and not HNDS.is_tag_banned(key) and not HNDS.is_tag_banned(effective_key) then
            pool[#pool + 1] = key
        end
    end
    table.sort(pool)
    return pool
end

function HNDS.poll_registered_tag_key(seed)
    local pool = HNDS.get_registered_tag_pool()
    if #pool == 0 then return end
    local key = pseudorandom_element(pool, pseudoseed(seed))
    local remap = HNDS.conjuring_tag_key
    return remap and remap(key) or key
end

function HNDS.poll_allowed_tag(seed, exclusions, key_only)
    local pool, seen = {}, {}
    for _, key in ipairs(get_current_pool('Tag', nil, nil, seed) or {}) do
        local effective_key = HNDS.conjuring_tag_key and HNDS.conjuring_tag_key(key) or key
        if key ~= 'UNAVAILABLE' and G.P_TAGS[effective_key]
            and not HNDS.is_tag_banned(key) and not HNDS.is_tag_banned(effective_key)
            and not (exclusions and (exclusions[key] or exclusions[effective_key]))
            and not seen[effective_key]
        then
            pool[#pool + 1] = effective_key
            seen[effective_key] = true
        end
    end
    if #pool == 0 then return nil end

    local key = pseudorandom_element(pool, pseudoseed(seed))
    if key_only then return key end
    local tag = Tag(key)
    if key == 'tag_orbital' then
        local hands = {}
        for name, hand in pairs(G.GAME.hands or {}) do
            if hand.visible then hands[#hands + 1] = name end
        end
        table.sort(hands)
        if #hands > 0 then
            tag.ability.orbital_hand = pseudorandom_element(hands, pseudoseed(seed .. '_orbital'))
        end
    end
    return tag
end

function HNDS.poll_tag(seed, options, exclusions, key_only)
	if not exclusions and not options then exclusions = { 'tag_boss', 'tag_top_up', 'tag_speed' } end


	local source_pool = options or get_current_pool('Tag') or {}
	local excluded = {}
	for _, key in ipairs(exclusions or {}) do excluded[key] = true end
	local pool = {}
	for _, key in ipairs(type(source_pool) == 'table' and source_pool or {}) do
		if key ~= 'UNAVAILABLE' and not excluded[key]
            and not HNDS.is_tag_banned(key)
			and (not G or not G.P_TAGS or G.P_TAGS[key])
		then
			pool[#pool + 1] = key
		end
	end


	if #pool == 0 then
		local fallback = G and G.P_TAGS and (G.P_TAGS.tag_handy and 'tag_handy' or G.P_TAGS.tag_double and 'tag_double')


		-- A banned Handy Tag must not be used as a fallback in Art Gallery.
        if fallback and not HNDS.is_tag_banned(fallback) then
            if key_only then return fallback end
            return Tag(fallback)
        end
        return HNDS.poll_allowed_tag(seed .. '_fallback', nil, key_only)
	end

	local tag_key = pseudorandom_element(pool, pseudoseed(seed))
	if not tag_key then return nil end
	if key_only then return tag_key end
	local tag = Tag(tag_key)
	if not tag then return nil end


	if tag_key == 'tag_orbital' then
		local available_hands = {}
		for k, hand in pairs((G and G.GAME and G.GAME.hands) or {}) do
			if hand and hand.visible then available_hands[#available_hands + 1] = k end
		end
		if #available_hands > 0 and tag.ability then
			tag.ability.orbital_hand = pseudorandom_element(available_hands, pseudoseed(seed .. '_orbital'))
		end
	end

	return tag
end


-- A challenge/other mod can ban every candidate, including fallbacks.
-- Never pass nil to the engine's add_tag().
function HNDS.add_polled_tag(seed, options, exclusions)
    local tag = HNDS.poll_tag(seed, options, exclusions)
    if not tag then return false end
    add_tag(tag)
    return true
end

function HNDS.joker_slots_full_of_unmovables()
	if not (G and G.jokers and G.jokers.cards and G.jokers.config and G.jokers.config.card_limit) then return false end
	if #G.jokers.cards < G.jokers.config.card_limit then return false end
	for _, j in ipairs(G.jokers.cards) do
		if not j then return false end
		local is_eternal = j.ability and j.ability.eternal
		local is_negative = j.edition and j.edition.negative
		if not (is_eternal or is_negative) then return false end
	end
	return true
end


function HNDS.get_shop_joker_tags()
	local tag_list = {
		"tag_foil",
		"tag_holo",
		"tag_polychrome",
		"tag_negative",
		"tag_hnds_vintage_tag",
		"tag_rare",
		"tag_uncommon",
		"tag_buffoon",
		"tag_hnds_cursed_tag"
	}


	if HNDS.mod_loaded and HNDS.mod_loaded('paperback') then
		table.insert(tag_list, "tag_paperback_dichrome")
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('Pokermon') then
		table.insert(tag_list, "tag_poke_shiny_tag")
		table.insert(tag_list, "tag_poke_stage_one_tag")
		table.insert(tag_list, "tag_poke_safari_tag")
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('Cryptid') then
		table.insert(tag_list, "tag_cry_epic")
		table.insert(tag_list, "tag_cry_glitched")
		table.insert(tag_list, "tag_cry_mosaic")
		table.insert(tag_list, "tag_cry_oversat")
		table.insert(tag_list, "tag_cry_glass")
		table.insert(tag_list, "tag_cry_gold")
		table.insert(tag_list, "tag_cry_blur")
		table.insert(tag_list, "tag_cry_astral")
		table.insert(tag_list, "tag_cry_m")
		table.insert(tag_list, "tag_cry_double_m")
		table.insert(tag_list, "tag_cry_gambler")
		table.insert(tag_list, "tag_cry_bettertop_up")
		table.insert(tag_list, "tag_cry_gourmand")
		table.insert(tag_list, "tag_cry_schematic")
		table.insert(tag_list, "tag_cry_banana")
		table.insert(tag_list, "tag_cry_loss")
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('entr') then
		table.insert(tag_list, "tag_entr_sunny")
		table.insert(tag_list, "tag_entr_solar")
		table.insert(tag_list, "tag_entr_fractured")
		table.insert(tag_list, "tag_entr_freaky")
		table.insert(tag_list, "tag_entr_neon")
		table.insert(tag_list, "tag_entr_lowres")
		table.insert(tag_list, "tag_entr_kaleidoscopic")
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('GARBPACK') then
		table.insert(tag_list, "tag_garb_carnival")
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('ortalab') then
		table.insert(tag_list, "tag_ortalab_common")
		table.insert(tag_list, "tag_ortalab_anaglyphic")
		table.insert(tag_list, "tag_ortalab_fluorescent")
		table.insert(tag_list, "tag_ortalab_greyscale")
		table.insert(tag_list, "tag_ortalab_overexposed")
		table.insert(tag_list, "tag_ortalab_soul")
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('MoreFluff') then
		table.insert(tag_list, "tag_mf_moddedpack")
		if Entropy then
			table.insert(tag_list, "tag_mf_absolute")
		end
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('Bunco') then
		table.insert(tag_list, "tag_bunc_glitter")
		table.insert(tag_list, "tag_bunc_fuorescent")
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('JoyousSpring') then
		table.insert(tag_list, "tag_joy_monster")
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('allinjest') then
		table.insert(tag_list, "tag_aij_soulbound")
		table.insert(tag_list, "tag_aij_glimmer")
		table.insert(tag_list, "tag_aij_stellar")
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('Yahimod') then
		table.insert(tag_list, "tag_yahimod_tag_yahimodrare")
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('Bakery') then
		table.insert(tag_list, "tag_Bakery_RetriggerTag")
	end

	if HNDS.mod_loaded and HNDS.mod_loaded('RevosVault') then
		table.insert(tag_list, "tag_crv_pst")
		table.insert(tag_list, "tag_crv_reintag")
	end

	return tag_list
end


function reset_dark_idol()
	local ranks = {
		{ rank = '2', id = 2 }, { rank = '3', id = 3 }, { rank = '4', id = 4 },
		{ rank = '5', id = 5 }, { rank = '6', id = 6 }, { rank = '7', id = 7 },
		{ rank = '8', id = 8 }, { rank = '9', id = 9 }, { rank = '10', id = 10 },
		{ rank = 'Jack', id = 11 }, { rank = 'Queen', id = 12 }, { rank = 'King', id = 13 },
		{ rank = 'Ace', id = 14 },
	}
	local ante = G.GAME.round_resets and G.GAME.round_resets.ante or 0
	local round = G.GAME.round or 0
	local picked = pseudorandom_element(ranks, pseudoseed('dark_idol_' .. tostring(ante) .. ':' .. tostring(round))) or ranks[#ranks]
	G.GAME.current_round.dark_idol = { rank = picked.rank, id = picked.id, suit = 'Spades' }
end

HNDS.circus_joker_pool = {
	'j_hack',
	'j_juggler',
	'j_drunkard',
	'j_chaos',
	'j_sock_and_buskin',
	'j_smeared',
	'j_ring_master',
	'j_oops',
	'j_vagabond',
	'j_astronomer',
	'j_seance',
	'j_hanging_chad',
	'j_dusk',
	'j_hnds_trump_suit',
	'j_hnds_pot_of_greed'
}


SMODS.current_mod.reset_game_globals = function(run_start)
	if run_start then
		G.GAME.ante_stones_scored = 0
		G.GAME.art_queue = {}
	end


	for _, card in ipairs((G and G.playing_cards) or {}) do
		if card and card.ability and card.ability.hnds_void_draw then
			card.ability.hnds_void_draw = nil
			if not card.edition and card.set_edition then
				card:set_edition("e_negative", true, true)
			end
		end
	end


	if G.GAME.current_round then
		G.GAME.current_round.hnds_bound_cards_drawn = nil
		G.GAME.current_round.hnds_bound_cards_prepared = nil
	end


	reset_dark_idol()


	if HNDS.DeckOrSleeve('circus') then
		if (G.GAME and G.GAME.blind) or run_start then

			if #G.hnds_circus_joker.cards > 0 then
				G.hnds_circus_joker.cards[1]:start_dissolve()
				G.hnds_circus_joker.cards = {}
			end


			local poolcopy = SMODS.shallow_copy(HNDS.circus_joker_pool)
            if HNDS.mp_active and HNDS.mp_active() then
                for i = #poolcopy, 1, -1 do
                    if G.GAME.banned_keys[poolcopy[i]] then table.remove(poolcopy, i) end
                end
            end
			if G.GAME.hnds_circus_joker_key then
				local i = HNDS.get_key_for_value(poolcopy, G.GAME.hnds_circus_joker_key)
				if i then table.remove(poolcopy, i) end
			end

			local new_joker = pseudorandom_element(poolcopy, pseudoseed('circus'))
			G.GAME.hnds_circus_joker_key = new_joker

			local old_ban_state = G.GAME.banned_keys[new_joker]
			G.GAME.banned_keys[new_joker] = nil
			local ok_add, j = pcall(SMODS.add_card, { area = G.hnds_circus_joker, key = new_joker, set = "Joker", no_edition = true, key_append = "hnds_circus" })
			G.GAME.banned_keys[new_joker] = old_ban_state
			if not ok_add then error(j) end
			if j then
				j.ignore_base_shader = j.ignore_base_shader or {}
				j.ignore_base_shader.hnds_circus = true
				j.ignore_shadow = j.ignore_shadow or {}
				j.ignore_shadow.hnds_circus = true
				j.hnds_circus = true
			end
		end
	elseif G.hnds_circus_joker then
		G.hnds_circus_joker:remove()
	end
end

SMODS.current_mod.custom_card_areas = function (game)
	if HNDS.DeckOrSleeve("circus") then
		game.hnds_circus_joker = CardArea(
			17.5, 5.75, G.CARD_W, G.CARD_H,
			{ card_limit = 1, highlighted_limit = 0, type = 'title' }
		)
	end
end


function HNDS.get_key_for_value(t, value)
  for k,v in pairs(t) do
    if v==value then return k end
  end
  return nil
end


function HNDS.DeckOrSleeve(key)
	local num = 0
	if CardSleeves and G.GAME.selected_sleeve == ("sleeve_hnds_"..key.."_sleeve") then
		num = num + 1
	end
	for _, v in pairs(G.GAME.entr_bought_decks or {}) do
		if v == "b_hnds_"..key then num = num + 1 end
	end
	if G.GAME.selected_back and G.GAME.selected_back.effect.center.key == ("b_hnds_"..key) then
		num = num + 1
	end
	return num > 0 and num or nil
end


function HNDS.sleeve_loc(self, deck_key, vars)
	local key = self.key
	if self.get_current_deck_key() == deck_key then key = key .. "_alt" end
	return { key = key, vars = vars }
end


function HNDS.grant_vouchers(vouchers)
	for _, v in ipairs(vouchers) do
		if G.P_CENTERS[v] then
			G.GAME.used_vouchers[v] = true
			G.GAME.starting_voucher_count = (G.GAME.starting_voucher_count or 0) + 1
			G.E_MANAGER:add_event(Event({
				func = function()
					Card.apply_to_run(nil, G.P_CENTERS[v])
					return true
				end
			}))
		end
	end
end


function HNDS.ban_non_magic_boosters()
	for _, booster in pairs(G.P_CENTER_POOLS.Booster) do
		if booster.kind ~= "hnds_magic" then
			G.GAME.banned_keys[booster.key] = true
		end
	end
end


-- Remove both visible sticker flags and their hidden curse/copy state.
function HNDS.clear_rerolled_stickers(card)
    card.ability = card.ability or {}
    local keys = { eternal = true, perishable = true, rental = true, pinned = true }
    for key in pairs(SMODS.Stickers or {}) do keys[key] = true end
    for _, key in ipairs(SMODS.Sticker and SMODS.Sticker.obj_buffer or {}) do keys[key] = true end
    for key in pairs(card.stickers or {}) do keys[key] = true end
    for key in pairs(card.ability.stickers or {}) do keys[key] = true end
    for key in pairs(keys) do
        if card.remove_sticker and SMODS.Stickers and SMODS.Stickers[key] then
            card:remove_sticker(key)
        end
        card.ability[key] = nil
    end
    local clear = {}
    for key in pairs(card.ability) do
        if type(key) == 'string' and (key:match('^hnds_curse') or key:match('^hnds_soul')
            or key:match('^hnds_ancestor_') or key:match('^hnds_jester_')
            or key == 'hnds_eternal_copy_created' or key == 'hnds_bizarre_owner'
            or key == 'hnds_copies_to_create') then clear[#clear + 1] = key end
    end
    for _, key in ipairs(clear) do card.ability[key] = nil end
    card.ability.stickers, card.stickers, card.pinned = nil, nil, nil
    card.ability.perish_tally = nil
    card.hnds_curse_acquire_triggered, card.hnds_cursed_cost_current = nil, nil
    card.cursed_shake = nil
    if card.set_sticker_display then card:set_sticker_display() end
end

local function clean_reroll_center(center, original)
    if not center or center.key == original.key or center.rarity ~= original.rarity then return false end
    -- Ms. Fortune reapplies its intrinsic Curse every update: it cannot be a
    -- sticker-free result. Do not grant permanent immunity to future stickers.
    if center.key == 'j_hnds_ms_fortune' then return false end
    if G.GAME.banned_keys and G.GAME.banned_keys[center.key] then return false end
    if center.in_pool and not center:in_pool({source = 'hnds_clean_reroll'}) then return false end
    for _, key in ipairs({'eternal', 'perishable', 'rental', 'pinned'}) do
        if center.config and center.config[key] then return false end
    end
    for key in pairs(SMODS.Stickers or {}) do
        if center.config and center.config[key] then return false end
    end
    return true
end

function replace_jokers_keep_rarity(jokers)
    if not jokers or #jokers == 0 then return end
    local game, replacements = G.GAME, {}
    -- Snapshot first: acquisition/removal hooks may modify the Joker area.
    for i, card in ipairs(jokers) do
        local original = card.config.center
        local pool = {}
        local src = G.P_JOKER_RARITY_POOLS and G.P_JOKER_RARITY_POOLS[original.rarity]
            or G.P_CENTER_POOLS.Joker or {}
        for _, center in ipairs(src) do
            if clean_reroll_center(center, original) then pool[#pool + 1] = center end
        end
        replacements[#replacements + 1] = { card = card,
            center = #pool > 0 and pseudorandom_element(pool, pseudoseed('replace_joker' .. i)) or nil }
    end
    for i, rep in ipairs(replacements) do
        G.E_MANAGER:add_event(Event({ trigger = 'after', delay = i == 1 and 0.2 or 0.4,
            func = function()
                local card = rep.card
                if G.GAME ~= game or card.removed or card.REMOVED or card.getting_sliced then return true end
                local owned = card.added_to_deck
                if owned then card:remove_from_deck() end
                -- Remove passive curse bonuses before erasing their bookkeeping.
                if HNDS.sync_curse_bonuses then HNDS.sync_curse_bonuses(card, {remove_from_deck = true}) end
                local prior = card.hnds_clean_reroll
                card.hnds_clean_reroll = true
                local result = HNDS.pack(pcall(function()
                    HNDS.clear_rerolled_stickers(card)
                    if rep.center then card:set_ability(rep.center, true) end
                    HNDS.clear_rerolled_stickers(card)
                    if owned then card:add_to_deck() end
                    HNDS.clear_rerolled_stickers(card)
                end))
                card.hnds_clean_reroll = prior
                if not result[1] then error(result[2], 0) end
                if HNDS.refresh_curse_adjacency then HNDS.refresh_curse_adjacency() end
                if SMODS.recalc_debuff then SMODS.recalc_debuff(card) end
                if card.set_cost then card:set_cost() end
                card:start_materialize()
                card:juice_up(0.5, 0.3)
                play_sound('card1', 1 + (i - 1) * 0.05, 0.6)
                return true
            end,
        }))
    end
end
