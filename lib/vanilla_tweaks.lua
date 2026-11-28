


HNDS = HNDS or {}
local MOD = SMODS.current_mod
local enabled = HNDS.vanilla_tweak_enabled


local function take_vanilla_ownership(class, key, definition)
    local prefixes = {
        [SMODS.Stake] = 'stake_', [SMODS.Back] = 'b_', [SMODS.Tag] = 'tag_',
        [SMODS.Voucher] = 'v_', [SMODS.Enhancement] = 'm_', [SMODS.Joker] = 'j_',
        [SMODS.Blind] = 'bl_', [SMODS.Consumable] = 'c_', [SMODS.PokerHand] = '',
    }
    if not enabled((prefixes[class] or '') .. key) then return end
    return class:take_ownership(key, definition, true)
end

local function adjust_discard_limit(delta)
    local params = G.GAME.starting_params
    params.discard_limit = (params.discard_limit or 5) + delta
end

take_vanilla_ownership(SMODS.Stake, 'blue', {
    modifiers = function()
        adjust_discard_limit(-1)
    end,
    process_loc_text = function(self)
    SMODS.Stake.process_loc_text(self)
    local text = G.localization.descriptions.Stake[self.key].text
    text[#text] = '{s:0.8}'
end,
    loc_txt = {
        name = 'Blue Stake',
        text = {
            '{C:red}-1{} card per discard',
            '{s:0.8}Applies all previous Stakes',
        },
    },
})

local red_deck = G.P_CENTERS.b_red
local red_deck_apply = red_deck and red_deck.apply
take_vanilla_ownership(SMODS.Back, 'red', {
    apply = function(self, ...)
        if red_deck_apply then red_deck_apply(self, ...) end
        adjust_discard_limit(1)
    end,
    loc_txt = {
        name = 'Red Deck',
        text = {
            '{C:red}+1{} discard',
            'every round',
            '{C:attention}+1{} card per discard',
        },
    },
})

local function selection_limits()
    local game = G.GAME
    local params = game and game.starting_params
    if not params or not G.hand then return end
    return params.play_limit or 5, params.discard_limit or 5
end

local function discard_selection_active()
    return G.STATE == G.STATES.SELECTING_HAND and not G.OVERLAY_MENU
end

local add_to_highlighted_ref = CardArea.add_to_highlighted
function CardArea:add_to_highlighted(card, ...)
    if self == G.hand and discard_selection_active() then
        local play, discard = selection_limits()
        if play and play ~= discard then
            local limit = math.max(play, discard)
            if #self.highlighted >= limit then return end
            local previous = self.config.highlighted_limit
            self.config.highlighted_limit = limit
            local result = add_to_highlighted_ref(self, card, ...)
            self.config.highlighted_limit = previous
            return result
        end
    end
    return add_to_highlighted_ref(self, card, ...)
end

local function action_exceeds_selection_limit(action)
    local play, discard = selection_limits()
    if not play or play == discard or not discard_selection_active() then return false end
    return #G.hand.highlighted > (action == 'play' and play or discard)
end

local function guard_hand_button(callback, action)
    local original = G.FUNCS[callback]
    if type(original) ~= 'function' then return end
    G.FUNCS[callback] = function(e, ...)
        if action_exceeds_selection_limit(action) then
            e.config.button = nil
            e.config.colour = G.C.UI.BACKGROUND_INACTIVE
            return
        end
        return original(e, ...)
    end
end

guard_hand_button('can_play', 'play')
guard_hand_button('can_discard', 'discard')

local play_highlighted_ref = G.FUNCS.play_cards_from_highlighted
G.FUNCS.play_cards_from_highlighted = function(...)
    if action_exceeds_selection_limit('play') then return end
    return play_highlighted_ref(...)
end

local discard_highlighted_ref = G.FUNCS.discard_cards_from_highlighted
G.FUNCS.discard_cards_from_highlighted = function(e, hook, ...)
    if not hook and action_exceeds_selection_limit('discard') then return end
    return discard_highlighted_ref(e, hook, ...)
end

local function is_playing_card(card)
    local set = card and card.ability and card.ability.set
    return set == 'Default' or set == 'Enhanced'
end

local function extra_value(card, key, fallback)
    local extra = card and card.ability and card.ability.extra
    if type(extra) == 'table' and extra[key] ~= nil then return extra[key] end
    if type(extra) == 'number' then return extra end
    return fallback
end

local wild_query = setmetatable({}, { __mode = 'k' })
local function is_wild(card)
    if not card then return false end
    -- Use the enhancement API, not only the printed center: Superstition,
    -- Wild Order and other providers can grant Wild without replacing it.
    if SMODS.has_enhancement and not wild_query[card] then
        wild_query[card] = true
        local ok, result = pcall(SMODS.has_enhancement, card, 'm_wild')
        wild_query[card] = nil
        if ok and result then return true end
    end
    if HNDS.is_faceless and HNDS.is_faceless(card) and HNDS.faceless_copy_target then
        local target = HNDS.faceless_copy_target(card)
        if target then return is_wild(target) end
    end
    local center = card.config and card.config.center
    if center and center.key == 'm_wild' then return true end
    if HNDS.aberrant_has_fusion then
        local ok, result = pcall(HNDS.aberrant_has_fusion, card, 'm_wild')
        if ok and result then return true end
    end
    return HNDS.is_jevil_wild and HNDS.is_jevil_wild(card) or false
end

local function active_splash()
    if not SMODS.find_card then return false end
    return next(SMODS.find_card('j_splash') or {}) ~= nil
end

local old_set_debuff = MOD.set_debuff
MOD.set_debuff = function(card)
    if old_set_debuff then
        local result = old_set_debuff(card)
        if result ~= nil then return result end
    end
    if is_playing_card(card) and ((enabled('m_wild') and is_wild(card))
        or (enabled('j_splash') and active_splash())) then
        return 'prevent_debuff'
    end
end

local function boss_blind_active()
    return G and G.GAME and G.GAME.blind and G.GAME.blind.get_type
        and G.GAME.blind:get_type() == 'Boss'
end

local function add_dollars(amount)
    if not (G and G.GAME) then return end
    G.GAME.dollar_buffer = (G.GAME.dollar_buffer or 0) + amount
    return {
        dollars = amount,
        func = function()
            G.E_MANAGER:add_event(Event({
                func = function()
                    G.GAME.dollar_buffer = 0
                    return true
                end,
            }))
        end,
    }
end

local function flower_pot_suit_cap()


    local registered = 0
    for suit_key, _ in pairs((SMODS and SMODS.Suits) or {}) do
        if suit_key ~= 'hnds_lanterns' then registered = registered + 1 end
    end
    return math.max(4, registered)
end

local function count_unique_suits(cards)
    if type(cards) ~= 'table' then return 0 end


    local cap = flower_pot_suit_cap()
    if HNDS and type(HNDS.get_unique_suits) == 'function' then
        return math.min(cap, HNDS.get_unique_suits(cards))
    end


    local suits, wilds = {}, 0
    for _, playing_card in ipairs(cards) do
        if playing_card and not playing_card.debuff
            and not (HNDS.safe_has_no_suit and HNDS.safe_has_no_suit(playing_card) or false)
        then
            if is_wild(playing_card) then
                wilds = wilds + 1
            elseif playing_card.base and playing_card.base.suit
                and playing_card.base.suit ~= 'hnds_lanterns'
            then
                suits[playing_card.base.suit] = true
            end
        end
    end
    local count = 0
    for _ in pairs(suits) do count = count + 1 end
    return math.min(cap, count + wilds)
end

local function highlighted_scoring_hand()
    if not (G and G.hand and G.hand.highlighted and #G.hand.highlighted > 0) then return {} end

    if active_splash() then return G.hand.highlighted end
    if not (G.FUNCS and type(G.FUNCS.get_poker_hand_info) == 'function') then return {} end
    local ok, _, _, _, scoring_hand = pcall(G.FUNCS.get_poker_hand_info, G.hand.highlighted)
    if ok and type(scoring_hand) == 'table' then return scoring_hand end
    return {}
end

local function selected_flower_pot_mult()
    return count_unique_suits(highlighted_scoring_hand())
end

local function stone_card_tally()
    local tally = 0
    for _, playing_card in ipairs((G and G.playing_cards) or {}) do
        if HNDS.card_has_stone and HNDS.card_has_stone(playing_card) then
            tally = tally + 1
        end
    end
    return tally
end

local vanilla_rank_ids = {
    ['2'] = 2, ['3'] = 3, ['4'] = 4, ['5'] = 5, ['6'] = 6, ['7'] = 7,
    ['8'] = 8, ['9'] = 9, ['10'] = 10, Jack = 11, Queen = 12, King = 13, Ace = 14,
}

local function current_mail_rank()
    local state = G and G.GAME and G.GAME.current_round and G.GAME.current_round.mail_card
    local rank = state and state.rank or 'Ace'
    local rank_obj = SMODS.Ranks and SMODS.Ranks[rank]
    return { rank = rank, id = (rank_obj and rank_obj.id) or vanilla_rank_ids[rank] or 14 }
end


take_vanilla_ownership(SMODS.Tag, 'handy', {
    min_ante = 4,
})

take_vanilla_ownership(SMODS.Tag, 'garbage', {
    min_ante = 4,
    config = { type = 'immediate', dollars_per_discard = 2 },
    loc_txt = {
        name = 'Garbage Tag',
        text = {
            'Gives {C:money}$#1#{} per unused',
            '{C:red}discard{} this run',
            '{C:inactive}(Will give {C:money}$#2#{C:inactive})',
        },
    },
    loc_vars = function()
        return { vars = { 2, 2 * (G and G.GAME and G.GAME.unused_discards or 0) } }
    end,
    apply = function(self, tag, context)
        if context.type ~= 'immediate' or tag.triggered then return end
        -- Use the new rate even for an untriggered tag loaded from an older save.
        local payout, game = 2 * (G.GAME.unused_discards or 0), G.GAME
        tag.triggered = true
        tag:yep('+$' .. tostring(payout), G.C.MONEY, function()
            if G.GAME == game then ease_dollars(payout) end
            return true
        end)
        return true
    end,
})

take_vanilla_ownership(SMODS.Tag, 'top_up', {
    config = { type = 'immediate' },
    loc_txt = {
        name = 'Top-up Tag',
        text = {
            'Fill Joker Slots with',
            'random {C:blue}Common{} Jokers',
            '{C:inactive}(Must have room)',
        },
    },
    loc_vars = function() return { vars = {} } end,
    apply = function(self, tag, context)
        if context.type ~= 'immediate' or tag.triggered then return end
        local game, area = G.GAME, G.jokers
        if area.handle_card_limit then area:handle_card_limit() end
        -- Snapshot capacity: Negative editions must not produce an unbounded
        -- generation loop. Other queued generators already own their slots.
        local slots = math.max(0, math.floor(area.config.card_limit - #area.cards - (game.joker_buffer or 0)))
        tag.triggered = true
        game.joker_buffer = (game.joker_buffer or 0) + slots
        tag:yep('+', G.C.BLUE, function()
            game.joker_buffer = math.max(0, (game.joker_buffer or 0) - slots)
            if G.GAME ~= game or G.jokers ~= area then return true end
            for _ = 1, slots do
                if area.handle_card_limit then area:handle_card_limit() end
                if #area.cards + (game.joker_buffer or 0) >= area.config.card_limit then break end
                local prior = HNDS.creating_stickerless_joker
                HNDS.creating_stickerless_joker = true
                local result = HNDS.pack(pcall(function()
                    -- Rarity 0 is vanilla create_card's guaranteed Common roll.
                    -- Do not set no_edition: normal edition rolls remain enabled.
                    local card = SMODS.create_card({set = 'Joker', area = area, rarity = 0,
                        key_append = 'hnds_top_up'})
                    if not card then return end
                    card.hnds_clean_reroll = true
                    HNDS.clear_rerolled_stickers(card)
                    card:add_to_deck()
                    area:emplace(card)
                    HNDS.clear_rerolled_stickers(card)
                    card.hnds_clean_reroll = nil
                    if card.set_cost then card:set_cost() end
                    card:start_materialize()
                end))
                HNDS.creating_stickerless_joker = prior
                if not result[1] then error(result[2], 0) end
            end
            return true
        end)
        return true
    end,
})

local function speed_tag_payments()
    return 1 + math.max(0, math.floor(tonumber(G and G.GAME and G.GAME.skips) or 0))
end

take_vanilla_ownership(SMODS.Tag, 'skip', {
    config = { type = 'immediate', skip_bonus = 5 },
    loc_txt = {
        name = 'Speed Tag',
        text = {
            'Gives {C:money}$#1#{}, plus {C:money}$#1#{} per',
            'skipped {C:attention}Blind{} this run',
            '{C:inactive}(Will give {C:money}$#2#{C:inactive})',
        },
    },
    loc_vars = function(self, info_queue, tag)
        return { vars = { 5, 5 * speed_tag_payments() } }
    end,
    apply = function(self, tag, context)
        if context.type ~= 'immediate' or tag.triggered then return end
        local payments, game = speed_tag_payments(), G.GAME
        tag.triggered = true
        tag:yep('+$5', G.C.MONEY, function()
            if G.GAME ~= game then return true end
            for _ = 1, payments do ease_dollars(5) end
            return true
        end)
        return true
    end,
})

take_vanilla_ownership(SMODS.Tag, 'juggle', {
    config = { type = 'round_start_bonus', h_size = 3 },
    apply = function(self, tag, context)
        if context.type == 'round_start_bonus' and not tag.triggered then
            G.GAME.hnds_juggle_bonuses = G.GAME.hnds_juggle_bonuses or {}
            G.GAME.hnds_juggle_bonuses[#G.GAME.hnds_juggle_bonuses + 1] = 3
            -- Apply gameplay state now, not inside a delayed pop animation.
            -- PvP can finish/reset a round before an animation callback runs.
            if G.hand and G.hand.change_size then G.hand:change_size(3) end
            local lock = tag.ID
            if G.CONTROLLER and G.CONTROLLER.locks then G.CONTROLLER.locks[lock] = true end
            tag:yep('+3', G.C.BLUE, function()
                if G.CONTROLLER and G.CONTROLLER.locks then G.CONTROLLER.locks[lock] = nil end
                return true
            end)
            tag.triggered = true
            return true
        end
    end,
})


function HNDS.migrate_boss_reroll_state()
    if not (G and G.GAME) then return end

    if G.GAME.hnds_virtual_directors_cut
        and G.GAME.used_vouchers
    then
        G.GAME.used_vouchers.v_directors_cut = nil
    end

    if G.GAME.round_resets
        and G.GAME.hnds_boss_reroll_saved_paid_state ~= nil
        and tonumber(G.GAME.hnds_boss_reroll_saved_ante) == tonumber(G.GAME.round_resets.ante)
    then
        G.GAME.round_resets.boss_rerolled =
            G.GAME.hnds_boss_reroll_saved_paid_state == true
    end

    -- Stored rerolls now have their own control; never erase them on load.
    G.GAME.hnds_virtual_directors_cut = nil
    G.GAME.hnds_boss_reroll_saved_ante = nil
    G.GAME.hnds_boss_reroll_saved_paid_state = nil
    G.GAME.hnds_boss_reroll_ui_refresh_pending = nil
    G.GAME.hnds_boss_reroll_ui_refresh_delay = nil
end

HNDS.migrate_boss_reroll_state()

function HNDS.decay_juggle_tags(context)
    if not (((context.end_of_round and context.main_eval) or context.mp_end_of_pvp) and not context.individual
        and not context.repetition and not context.retrigger_joker and not context.blueprint) then return end
    if not (G and G.GAME and G.GAME.hnds_juggle_bonuses) then return end

    local token = HNDS.round_effect_token()
    if G.GAME.hnds_juggle_decay_token == token then return end
    G.GAME.hnds_juggle_decay_token = token

    local active = G.GAME.hnds_juggle_bonuses
    local shrink = 0
    for i = #active, 1, -1 do
        active[i] = (tonumber(active[i]) or 0) - 1
        shrink = shrink + 1
        if active[i] <= 0 then table.remove(active, i) end
    end
    if shrink > 0 and G.hand and G.hand.change_size then
        G.hand:change_size(-shrink)
    end
end

local function used_voucher(key)
    return G and G.GAME and G.GAME.used_vouchers and G.GAME.used_vouchers[key]
end


if SMODS and type(SMODS.poll_object) == 'function'
    and not SMODS._hnds_enhanced_shop_poll_guard
then
    SMODS._hnds_enhanced_shop_poll_guard = true
    local poll_object_ref = SMODS.poll_object
    SMODS.poll_object = function(args, ...)
        if type(args) == 'table'
            and not (args.type or args.types or args.attributes or args.pool)
            and args.guaranteed
        then
            local enhanced_shop_call = HNDS
                and HNDS._creating_smods_card_type == 'Enhanced'
            if enhanced_shop_call then
                local fixed = {}
                for key, value in pairs(args) do fixed[key] = value end
                fixed.type = 'Enhanced'
                args = fixed
            end
        end
        return poll_object_ref(args, ...)
    end
end

local ILLUSION_EDITION_WEIGHTS = {
    { key = 'e_foil', weight = 25 },
    { key = 'e_holo', weight = 25 },
    { key = 'e_hnds_vintage', weight = 20 },
    { key = 'e_polychrome', weight = 15 },
    { key = 'e_negative', weight = 15 },
}

local function poll_illusion_edition()
    local available = {}
    local total_weight = 0
    for _, entry in ipairs(ILLUSION_EDITION_WEIGHTS) do
        if G and G.P_CENTERS and G.P_CENTERS[entry.key] then
            available[#available + 1] = entry
            total_weight = total_weight + entry.weight
        end
    end
    if total_weight <= 0 then return nil end

    local roll = pseudorandom('hnds_illusion_edition_type') * total_weight
    local cumulative = 0
    for _, entry in ipairs(available) do
        cumulative = cumulative + entry.weight
        if roll < cumulative then return entry.key end
    end
    return available[#available] and available[#available].key or nil
end

local function repair_shop_playing_card_ui(card, has_illusion)
    if not (card and G and G.E_MANAGER and Event) then return end
    G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 0,
        blockable = false,
        func = function()
            if not (card.area == G.shop_jokers and is_playing_card(card)) then return true end


            if has_illusion and not card.hnds_illusion_edition_repolled then
                card.hnds_illusion_edition_repolled = true
                card:set_edition(nil, true, true)
                if SMODS and type(SMODS.pseudorandom_probability) == 'function'
                    and SMODS.pseudorandom_probability(card, 'hnds_illusion_edition', 2, 5)
                then
                    local edition = poll_illusion_edition()
                    if edition then card:set_edition(edition, true, true) end
                end
            end

            if card.set_cost then card:set_cost() end


            if card.children and not card.children.buy_button
                and type(create_shop_card_ui) == 'function'
            then
                if card.children.price and card.children.price.remove then
                    card.children.price:remove()
                    card.children.price = nil
                end
                local shop_type = card.ability and card.ability.set == 'Enhanced'
                    and 'Enhanced' or 'Base'
                create_shop_card_ui(card, shop_type, G.shop_jokers)
            end
            return true
        end,
    }))
end

local function modify_voucher_shop_playing_card(card)
    if not card or card.hnds_voucher_shop_processed or not is_playing_card(card) then return end
    if not used_voucher('v_magic_trick') then return end
    local magic = enabled('v_magic_trick')
    local has_illusion = enabled('v_illusion') and used_voucher('v_illusion')
    if not magic and not has_illusion then return end
    card.hnds_voucher_shop_processed = true

    if magic and card.config and card.config.center
        and card.config.center.key == 'c_base'
    then
        local enhancement = SMODS.poll_enhancement({
            key = 'hnds_magic_trick_enhancement',
            guaranteed = true,
        })
        if enhancement then
            local center = type(enhancement) == 'string'
                and G.P_CENTERS and G.P_CENTERS[enhancement]
                or enhancement
            if center then card:set_ability(center, nil, false) end
        end
    end

    if has_illusion and not card.seal
        and SMODS and type(SMODS.pseudorandom_probability) == 'function'
        and SMODS.pseudorandom_probability(card, 'hnds_illusion_seal', 2, 5)
    then
        local seal = SMODS.poll_seal({
            key = 'hnds_illusion_seal_type',
            guaranteed = true,
        })
        if seal then card:set_seal(seal, true, true) end
    end

    repair_shop_playing_card_ui(card, has_illusion)
end

local function consumable_room_available()
    if not (G and G.GAME and G.consumeables and G.consumeables.config) then return false end
    return #G.consumeables.cards + (G.GAME.consumeable_buffer or 0)
        < (G.consumeables.config.card_limit or 0)
end

local function create_planet_copy(source, negative, must_have_room)
    if not (source and source.config and source.config.center and G and G.consumeables) then return false end
    local key = source.config.center.key
    if not key then return false end
    if must_have_room and not consumable_room_available() then return false end

    G.GAME.consumeable_buffer = (G.GAME.consumeable_buffer or 0) + 1
    G.E_MANAGER:add_event(Event({
        trigger = 'after',
        delay = 0.1,
        func = function()


            local can_create = not must_have_room
                or #G.consumeables.cards < (G.consumeables.config.card_limit or 0)
            if can_create then
                SMODS.add_card({
                    set = 'Planet',
                    key = key,
                    area = G.consumeables,
                    edition = negative and 'e_negative' or nil,
                    key_append = negative and 'hnds_planet_tycoon' or 'hnds_planet_merchant',
                })
            end
            G.GAME.consumeable_buffer = math.max(0, (G.GAME.consumeable_buffer or 1) - 1)
            return true
        end,
    }))
    return true
end

local function planet_voucher_purchase(context)
    if not (context.buying_card and context.card and context.card.ability
        and context.card.ability.set == 'Planet')
    then
        return
    end


    if context.card.hnds_planet_voucher_purchase_processed then return end
    context.card.hnds_planet_voucher_purchase_processed = true

    if enabled('v_planet_merchant') and used_voucher('v_planet_merchant') then
        create_planet_copy(context.card, false, true)
    end
    if enabled('v_planet_tycoon') and used_voucher('v_planet_tycoon') then
        create_planet_copy(context.card, true, false)
    end
end

local function migrate_old_planet_voucher_rate()
    if not (G and G.GAME and G.GAME.used_vouchers)
        or G.GAME.hnds_planet_voucher_rework_seen
    then
        return
    end
    -- The legacy migration assumes both vouchers use the replacement effect.
    -- Do not undo the vanilla shop rate of an individually disabled voucher.
    if not enabled('v_planet_merchant') or not enabled('v_planet_tycoon') then return end
    if not used_voucher('v_planet_merchant') and not used_voucher('v_planet_tycoon') then return end

    local factor = 1
    if used_voucher('v_planet_merchant') then
        local center = G.P_CENTERS and G.P_CENTERS.v_planet_merchant
        factor = factor * (tonumber(center and center.config and center.config.extra) or 4)
    end
    if used_voucher('v_planet_tycoon') then
        local center = G.P_CENTERS and G.P_CENTERS.v_planet_tycoon
        factor = factor * (tonumber(center and center.config and center.config.extra) or 4)
    end
    G.GAME.planet_rate = (tonumber(G.GAME.planet_rate) or 4) * factor
    G.GAME.hnds_planet_voucher_rework_seen = true
end

HNDS.calculate_vanilla_tweaks = function(context)
    -- Virtual enhancements do not necessarily run the center's calculate
    -- callback. Apply Wild's protection at mod level as well.
    if enabled('m_wild') and context.stay_flipped
        and is_playing_card(context.other_card) and is_wild(context.other_card) then
        return { prevent_stay_flipped = true }
    end
    HNDS.decay_juggle_tags(context)
    migrate_old_planet_voucher_rate()
    if context.modify_shop_card and context.card then
        modify_voucher_shop_playing_card(context.card)
    end
    planet_voucher_purchase(context)
end


take_vanilla_ownership(SMODS.Voucher, 'planet_merchant', {
    redeem = function(self, voucher)
        G.GAME.hnds_planet_voucher_rework_seen = true
    end,
    unredeem = function(self, voucher) end,
})

take_vanilla_ownership(SMODS.Voucher, 'planet_tycoon', {
    redeem = function(self, voucher)
        G.GAME.hnds_planet_voucher_rework_seen = true
    end,
    unredeem = function(self, voucher) end,
})


-- Keep the standard Glass scoring/destruction callbacks (including all
-- probability modifiers); only change their base values.
take_vanilla_ownership(SMODS.Enhancement, 'glass', {
    config = { Xmult = 1.5, extra = 5 },
})

if enabled('m_glass') and Card and type(Card.load) == 'function' then
    local load_ref = Card.load
    function Card:load(...)
        local results = HNDS.pack(load_ref(self, ...))
        if self.config and self.config.center and self.config.center.key == 'm_glass' and self.ability then
            if self.ability.x_mult == 2 then self.ability.x_mult = 1.5 end
            if self.ability.extra == 4 then self.ability.extra = 5 end
        end
        return ((table and table.unpack) or unpack)(results, 1, results.n)
    end
end

take_vanilla_ownership(SMODS.Enhancement, 'wild', {
    any_suit = true,
    calculate = function(self, card, context)
        if context.stay_flipped and context.other_card == card then
            return { prevent_stay_flipped = true }
        end
    end,
})


take_vanilla_ownership(SMODS.Joker, 'hanging_chad', {
    config = { extra = 1 },
    loc_vars = function(self, info_queue, card)
        return { vars = { 1 } }
    end,
    calculate = function(self, card, context)
        local scoring_hand = context.scoring_hand
        if context.repetition and context.cardarea == G.play
            and context.other_card and type(scoring_hand) == 'table'
            and (context.other_card == scoring_hand[1] or context.other_card == scoring_hand[2])
        then
            return { message = localize('k_again_ex'), repetitions = 1, card = card }
        end
    end,
})

-- Old saves may contain the removed Photograph tweak's X1.5 value.
-- Restore only that legacy value; never take ownership of Photograph or
-- overwrite a different mod's configuration.
if Card and type(Card.load) == 'function' then
    local photograph_load_ref = Card.load
    function Card:load(...)
        local results = HNDS.pack(photograph_load_ref(self, ...))
        local center = self.config and self.config.center
        if center and center.key == 'j_photograph' and center.config
            and center.config.extra == 2 and self.ability and self.ability.extra == 1.5
        then
            self.ability.extra = 2
        end
        return (table.unpack or unpack)(results, 1, results.n)
    end
end

take_vanilla_ownership(SMODS.Joker, 'matador', {
    blueprint_compat = true,
    config = { extra = 8 },
    loc_vars = function(self, info_queue, card)
        return { vars = { extra_value(card, 'dollars', 8) } }
    end,
    calculate = function(self, card, context)
        if context.before and boss_blind_active() then
            return add_dollars(extra_value(card, 'dollars', 8))
        end
    end,
})


local function hnds_idol_extra(card)
    local extra = card and card.ability and card.ability.extra
    if type(extra) ~= 'table' then
        extra = { gain = 0.25, xmult = 1 }
        if card and card.ability then card.ability.extra = extra end
    end
    extra.gain = 0.25
    extra.xmult = tonumber(extra.xmult) or 1
    return extra
end

take_vanilla_ownership(SMODS.Joker, 'idol', {
    blueprint_compat = true,
    config = { extra = { gain = 0.25, xmult = 1 } },
    loc_vars = function(self, info_queue, card)
        local idol = G and G.GAME and G.GAME.current_round and G.GAME.current_round.idol_card
            or { rank = 'Ace', suit = 'Spades', id = 14 }
        local extra = hnds_idol_extra(card)
        local colour = G and G.C and G.C.SUITS and G.C.SUITS[idol.suit]
        return { vars = { extra.gain, localize(idol.rank, 'ranks'), localize(idol.suit, 'suits_plural'), extra.xmult, colours = { colour } } }
    end,
    calculate = function(self, card, context)
        local extra = hnds_idol_extra(card)
        local idol = G and G.GAME and G.GAME.current_round and G.GAME.current_round.idol_card
        if context.individual and context.cardarea == G.play and not context.blueprint and idol and context.other_card then
            local other = context.other_card
            local id = idol.id or vanilla_rank_ids[idol.rank]
            if type(other.get_id) == 'function' and type(other.is_suit) == 'function'
                and other:get_id() == id and other:is_suit(idol.suit)
            then
                extra.xmult = extra.xmult + extra.gain
                return { message = localize('k_upgrade_ex'), colour = G.C.MULT }
            end
        end
        if context.joker_main and extra.xmult > 1 then return { xmult = extra.xmult } end
    end,
})

function HNDS.serpent_hand_space(requested)
    if not enabled('bl_serpent') then return requested end
    local amount = math.max(0, tonumber(requested) or 0)
    if not (G and G.hand and G.hand.config) then return amount end
    local hand_limit = tonumber(G.hand.config.card_limit) or 0
    local cards_in_hand = G.hand.cards and #G.hand.cards or 0
    return math.min(amount, math.max(0, hand_limit - cards_in_hand))
end

take_vanilla_ownership(SMODS.Blind, 'serpent', {
    modifies_draw = true,
    calculate = function(self, blind, context)
        if context.drawing_cards and G and G.GAME and G.GAME.current_round and G.hand and G.hand.config
            and ((G.GAME.current_round.hands_played or 0) ~= 0 or (G.GAME.current_round.discards_used or 0) ~= 0)
        then
            return { cards_to_draw = HNDS.serpent_hand_space(math.min(3, tonumber(context.amount) or 3)) }
        end
    end,
})

local function hnds_is_glass_card(card)
    if not card then return false end
    if card.config and card.config.center and card.config.center.key == 'm_glass' then return true end
    if SMODS and type(SMODS.has_enhancement) == 'function' then
        local ok, result = pcall(SMODS.has_enhancement, card, 'm_glass')
        if ok and result then return true end
    end
    return false
end

function HNDS.glass_joker_removed_card_counts(card)
    return enabled('j_glass') and hnds_is_glass_card(card)
end

if enabled('j_glass') and Card and type(Card.calculate_joker) == 'function' and not HNDS._glass_joker_removal_hooked then
    HNDS._glass_joker_removal_hooked = true
    local hnds_calculate_joker_ref = Card.calculate_joker
    Card.calculate_joker = function(self, context, ...)
        local temporarily_shattered = {}
        local center = self and self.config and self.config.center
        if center and center.key == 'j_glass' and context and context.remove_playing_cards and type(context.removed) == 'table' then
            for _, removed in ipairs(context.removed) do
                if hnds_is_glass_card(removed) and not removed.shattered then
                    temporarily_shattered[#temporarily_shattered + 1] = { card = removed, value = removed.shattered }
                    removed.shattered = true
                end
            end
        end
        local results = HNDS.pack(hnds_calculate_joker_ref(self, context, ...))
        for _, entry in ipairs(temporarily_shattered) do entry.card.shattered = entry.value end
        return ((table and table.unpack) or unpack)(results, 1, results.n)
    end
end

take_vanilla_ownership(SMODS.Joker, 'superposition', {
    blueprint_compat = true,
    calculate = function(self, card, context)
        if context.joker_main and context.poker_hands and next(context.poker_hands['Straight'] or {})
            and G.consumeables and #G.consumeables.cards + G.GAME.consumeable_buffer < G.consumeables.config.card_limit
        then
            local has_ace = false
            for _, scoring_card in ipairs(context.scoring_hand or {}) do
                if HNDS.imposter_rank_match(scoring_card, 14, context) then has_ace = true break end
            end
            if has_ace then
                G.GAME.consumeable_buffer = G.GAME.consumeable_buffer + 1
                G.E_MANAGER:add_event(Event({
                    func = function()
                        SMODS.add_card({ set = 'Tarot', key = 'c_fool', key_append = 'hnds_superposition' })
                        G.GAME.consumeable_buffer = math.max(0, G.GAME.consumeable_buffer - 1)
                        return true
                    end,
                }))
                return { message = localize('k_plus_tarot'), colour = G.C.SECONDARY_SET.Tarot }
            end
        end
    end,
})

take_vanilla_ownership(SMODS.Joker, 'splash', {
    blueprint_compat = false,
    calculate = function(self, card, context)
        if context.modify_scoring_hand and not context.blueprint then
            return { add_to_hand = true }
        end
    end,
})

take_vanilla_ownership(SMODS.Joker, 'erosion', { rarity = 1, cost = 4 })

take_vanilla_ownership(SMODS.Joker, 'flower_pot', {
    blueprint_compat = true,
    loc_vars = function(self, info_queue, card)
        local current = selected_flower_pot_mult()
        return {
            key = current > 0 and 'j_flower_pot' or 'j_hnds_flower_pot_none',
            vars = { current },
        }
    end,
    calculate = function(self, card, context)
        if context.joker_main then
            local unique = count_unique_suits(context.scoring_hand)
            if unique > 0 then return { xmult = unique } end
        end
    end,
})

take_vanilla_ownership(SMODS.Joker, 'baron', { rarity = 2 })
take_vanilla_ownership(SMODS.Joker, 'mime', { rarity = 3 })

take_vanilla_ownership(SMODS.Joker, 'mail', {
    rarity = 1,
    blueprint_compat = true,
    config = { extra = 3 },
    loc_vars = function(self, info_queue, card)
        local mail = current_mail_rank()
        return { vars = { extra_value(card, 'dollars', 3), localize(mail.rank, 'ranks') } }
    end,
    calculate = function(self, card, context)
        local mail = current_mail_rank()
        if context.discard and context.other_card and not context.other_card.debuff
            and context.other_card:get_id() == mail.id
        then
            return add_dollars(extra_value(card, 'dollars', 3))
        end
    end,
})

take_vanilla_ownership(SMODS.Joker, 'stone', {
    blueprint_compat = true,
    in_pool = function(self, args)
        if HNDS.stone_joker_in_pool then return HNDS.stone_joker_in_pool(args) end
		return true
    end,
    config = { extra = 30 },
    loc_vars = function(self, info_queue, card)
        if G and G.P_CENTERS and G.P_CENTERS.m_stone then
            info_queue[#info_queue + 1] = G.P_CENTERS.m_stone
        end
        local chips = extra_value(card, 'chips', 30)
        local tally = stone_card_tally()
        return { vars = { chips, chips * tally } }
    end,
    calculate = function(self, card, context)
        if context.joker_main then
            return { chips = extra_value(card, 'chips', 30) * stone_card_tally() }
        end
    end,
})

local suit_jokers = {
    greedy_joker = 'Diamonds',
    lusty_joker = 'Hearts',
    wrathful_joker = 'Spades',
    gluttenous_joker = 'Clubs',
}

local suit_joker_center_suits = {
    j_greedy_joker = 'Diamonds',
    j_lusty_joker = 'Hearts',
    j_wrathful_joker = 'Spades',
    j_gluttenous_joker = 'Clubs',
}

local function normalize_suit_joker_extra(card)
    local center_key = card and card.config and card.config.center and card.config.center.key
    local suit = suit_joker_center_suits[center_key]
    if not suit or not card.ability or not enabled(center_key) then return end

    if type(card.ability.extra) ~= 'table' then
        card.ability.extra = {
            s_mult = tonumber(card.ability.extra) or 4,
            suit = suit,
        }
    else
        card.ability.extra.s_mult = tonumber(card.ability.extra.s_mult) or 4
        card.ability.extra.suit = card.ability.extra.suit or suit
    end
end


if Card and Card.generate_UIBox_ability_table and not HNDS._suit_joker_tooltip_fix then
    local hnds_generate_UIBox_ability_table = Card.generate_UIBox_ability_table
    function Card:generate_UIBox_ability_table(...)
        normalize_suit_joker_extra(self)
        local full_UI_table = hnds_generate_UIBox_ability_table(self, ...)

        return full_UI_table
    end
    HNDS._suit_joker_tooltip_fix = true
end
for key, suit in pairs(suit_jokers) do
    local owned_suit = suit
    take_vanilla_ownership(SMODS.Joker, key, {
        blueprint_compat = true,


        config = { extra = { s_mult = 4, suit = owned_suit } },
        loc_vars = function(self, info_queue, card)
            return { vars = { extra_value(card, 's_mult', 4) } }
        end,
        calculate = function(self, card, context)
            if context.individual and context.cardarea == G.play and context.other_card
                and context.other_card:is_suit(owned_suit)
            then
                return { mult = extra_value(card, 's_mult', 4) }
            end
        end,
    })
end

take_vanilla_ownership(SMODS.Joker, 'throwback', {
    blueprint_compat = true,
    config = { extra = 0.5, x_mult = 1 },
    loc_vars = function(self, info_queue, card)
        local skips = G and G.GAME and G.GAME.skips or 0
        local gain = extra_value(card, 'xmult', 0.5)
        return { vars = { gain, 1 + skips * gain } }
    end,
    calculate = function(self, card, context)
        local gain = extra_value(card, 'xmult', 0.5)
        if context.skip_blind and not context.blueprint then
            return { message = localize({ type = 'variable', key = 'a_xmult', vars = { 1 + G.GAME.skips * gain } }) }
        end
        if context.joker_main then return { xmult = 1 + G.GAME.skips * gain } end
    end,
})

take_vanilla_ownership(SMODS.Joker, 'ring_master', {
    blueprint_compat = false,
    calculate = function(self, card, context)
        if context.modify_weights and context.pool then
            local owned = {}
            for _, area in ipairs({ G.jokers, G.consumeables }) do
                for _, owned_card in ipairs((area and area.cards) or {}) do
                    local key = owned_card.config and owned_card.config.center and owned_card.config.center.key
                    if key then owned[key] = true end
                end
            end
            for key in pairs(owned) do
                local entry = context.pool[key]
                if entry and entry.weight then entry.weight = entry.weight * 2 end
            end
        end
    end,
})

take_vanilla_ownership(SMODS.Joker, 'hiker', {
    blueprint_compat = true,
    config = { extra = 5 },


    attributes = { 'modify_card', 'chips', 'perma_bonus' },
    loc_vars = function(self, info_queue, card)
        return { vars = { 5 } }
    end,
    calculate = function(self, card, context)


        if context.individual and context.cardarea == G.play
            and context.other_card and not context.other_card.debuff
        then
            local amount = tonumber(card.ability.extra) or 5
            context.other_card.ability = context.other_card.ability or {}
            context.other_card.ability.perma_bonus =
                (tonumber(context.other_card.ability.perma_bonus) or 0) + amount
            return {
                chips = amount,
                remove_default_message = true,
                message = localize('k_upgrade_ex'),
                colour = G.C.CHIPS,
            }
        end
    end,
})


function HNDS.use_double_black_hole(self, card, area, copier)
    local source = copier or card
    -- Include hidden/modded hands and freeze every starting level so level-up
    -- callbacks on an earlier hand cannot change a later hand's increment.
    local levels, order = {}, {}
    for hand, data in pairs(G.GAME.hands or {}) do
        if data.level ~= nil then levels[hand] = data.level; order[#order + 1] = hand end
    end
    table.sort(order)
    update_hand_text({sound = 'button', volume = 0.7, pitch = 0.8, delay = 0.3},
        {handname = localize('k_all_hands'), chips = '...', mult = '...', level = ''})
    G.E_MANAGER:add_event(Event({trigger = 'after', delay = 0.2, func = function()
        play_sound('tarot1')
        if source and source.juice_up then source:juice_up(0.8, 0.5) end
        return true
    end}))
    update_hand_text({delay = 0}, {level = 'X2', StatusText = true})
    for _, hand in ipairs(order) do
        if levels[hand] > 0 then
            SMODS.smart_level_up_hand(source, hand, true, levels[hand])
        end
    end
    update_hand_text({sound = 'button', volume = 0.7, pitch = 1.1, delay = 0},
        {mult = 0, chips = 0, handname = '', level = ''})
end

take_vanilla_ownership(SMODS.Consumable, 'black_hole', {
    use = HNDS.use_double_black_hole,
    can_use = function() return true end,
})

-- Rebind on actual use as well: a stale center or a later ownership pass must
-- not fall through to vanilla's hardcoded +1 branch. Keep the ordinary use
-- pipeline (statistics, copying, etc.) rather than bypassing it.
local black_hole_use_ref = Card.use_consumeable
function Card:use_consumeable(area, copier, ...)
    local center = self.config and self.config.center
    if enabled('c_black_hole') and center and center.key == 'c_black_hole' then
        center.use = HNDS.use_double_black_hole
    end
    return black_hole_use_ref(self, area, copier, ...)
end

take_vanilla_ownership(SMODS.PokerHand, 'Full House', { l_mult = 3, l_chips = 25 })
take_vanilla_ownership(SMODS.PokerHand, 'Four of a Kind', { l_mult = 3, l_chips = 30 })
take_vanilla_ownership(SMODS.PokerHand, 'Flush House', { l_mult = 5, l_chips = 50 })
take_vanilla_ownership(SMODS.PokerHand, 'Straight Flush', { l_mult = 6, l_chips = 60 })
