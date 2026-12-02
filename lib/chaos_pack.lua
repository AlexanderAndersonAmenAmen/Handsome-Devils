local tarot_keys = { 'c_sun', 'c_moon', 'c_star', 'c_world' }
local booster_keys = {
    'p_hnds_spectral_ultra', 'p_hnds_cursed_pack', 'p_hnds_magic_3',
    'p_hnds_magic_6', 'p_hnds_magic_2', 'p_hnds_magic_4', 'p_hnds_magic_5', 'p_hnds_magic_1',
}
local booster_order = {}
for i, key in ipairs(booster_keys) do booster_order[key] = i end

local collection_pool_ref = SMODS.collection_pool
function SMODS.collection_pool(base, ...)
    local pool = collection_pool_ref(base, ...)
    if not (G and G.P_CENTER_POOLS and base == G.P_CENTER_POOLS.Booster) then return pool end
    local own = {}
    for _, center in ipairs(pool) do
        if booster_order[center.key] then own[#own + 1] = center end
    end
    table.sort(own, function(a, b) return booster_order[a.key] < booster_order[b.key] end)
    local index = 1
    for i, center in ipairs(pool) do
        if booster_order[center.key] then
            pool[i] = own[index]
            index = index + 1
        end
    end
    return pool
end

function HNDS.is_chaos_pack_tarot(card)
    local key = card and card.config and card.config.center and card.config.center.key
    return card and card.ability and card.ability.hnds_chaos_pack_tarot == true
        and HNDS.CHAOS_TAROTS and HNDS.CHAOS_TAROTS[key] ~= nil or false
end

local function chaos_pack_suits(booster, count)
    local ability = booster and booster.ability
    local chosen = ability and ability.hnds_chaos_pack_suits or {}
    local available, seen = {}, {}
    for _, suit in pairs(HNDS.ABSTRACT_SUITS or {}) do
        if SMODS.Suits[suit] and not seen[suit] then
            available[#available + 1] = suit
            seen[suit] = true
        end
    end
    table.sort(available)
    local pool = {}
    for i = 1, math.max(#tarot_keys, count or 1) do
        if #pool == 0 then
            -- Only repeat suits after every available Chaos suit has been used.
            for _, suit in ipairs(available) do pool[#pool + 1] = suit end
        end
        if #pool == 0 then break end
        -- Extend the saved sequence without rerolling already-created choices.
        local target = chosen[i] or pseudorandom_element(pool, pseudoseed('hnds_chaos_pack_suit_' .. i))
        chosen[i] = target
        for index, suit in ipairs(pool) do
            if suit == target then table.remove(pool, index); break end
        end
    end
    if ability then ability.hnds_chaos_pack_suits = chosen end
    return chosen
end

function HNDS.create_chaos_pack_tarot(booster, index)
    local choice = index or 1
    local slot = (choice - 1) % #tarot_keys + 1
    local suits = chaos_pack_suits(booster, choice)
    -- Tarot artwork cycles after four, but each choice has its own target suit.
    local target = suits[choice]
    local previous = HNDS.creating_chaos_pack_tarot
    HNDS.creating_chaos_pack_tarot = target
    local result = HNDS.pack(pcall(SMODS.create_card, {
        key = tarot_keys[slot],
        set = 'Tarot',
        area = G.pack_cards,
        skip_materialize = true,
        soulable = false,
        key_append = 'hnds_chaos_pack_tarot',
    }))
    HNDS.creating_chaos_pack_tarot = previous
    if not result[1] then error(result[2], 0) end
    local card = result[2]
    if not card then return end
    card.ability.hnds_chaos_pack_tarot = true
    card.ability.hnds_chaos_tarot_suit = target
    card.hnds_chaos_tarot_suit = target
    HNDS.refresh_chaos_tarot(card, false)
    card:set_sprites(card.config.center)
    return card
end

function HNDS.can_use_chaos_pack_tarot(card)
    return HNDS.is_chaos_pack_tarot(card) and G and G.hand and #G.hand.cards > 0 or false
end

function HNDS.use_chaos_pack_tarot(card, copier)
    if not HNDS.can_use_chaos_pack_tarot(card) then return end
    local game, hand = G.GAME, G.hand
    local target = card.ability.hnds_chaos_tarot_suit
    local source, states = copier or card, {}
    for _, playing_card in ipairs(hand.cards) do
        if not (playing_card.removed or playing_card.REMOVED) then
            states[#states + 1] = { card = playing_card }
        end
    end
    local function live(state)
        local playing_card = state.card
        return G.GAME == game and G.hand == hand and playing_card.area == hand
            and not (playing_card.removed or playing_card.REMOVED or playing_card.getting_sliced)
    end
    G.E_MANAGER:add_event(Event({
        trigger = 'after', delay = 0.4,
        func = function()
            if G.GAME == game then
                play_sound('tarot1')
                if not (source.removed or source.REMOVED) then source:juice_up(0.3, 0.5) end
            end
            return true
        end,
    }))
    for i, state in ipairs(states) do
        local pitch = 1.15 - (i - 0.999) / (#states - 0.998) * 0.3
        G.E_MANAGER:add_event(Event({
            trigger = 'after', delay = 0.15,
            func = function()
                if live(state) and state.card.facing == 'front' then
                    state.card:flip()
                    state.turned = true
                    play_sound('card1', pitch)
                    state.card:juice_up(0.3, 0.3)
                end
                return true
            end,
        }))
    end
    for _, state in ipairs(states) do
        G.E_MANAGER:add_event(Event({
            func = function()
                if live(state) then
                    local playing_card = state.card
                    playing_card:change_suit(target)
                    playing_card:set_sprites(playing_card.config.center, playing_card.config.card)
                end
                return true
            end,
        }))
    end
    for i, state in ipairs(states) do
        local pitch = 0.85 + (i - 0.999) / (#states - 0.998) * 0.3
        G.E_MANAGER:add_event(Event({
            trigger = 'after', delay = 0.15,
            func = function()
                if live(state) and state.turned and state.card.facing == 'back' then
                    state.card:flip()
                    play_sound('tarot2', pitch, 0.6)
                    state.card:juice_up(0.3, 0.3)
                end
                if i == #states and G.GAME == game and G.hand == hand then
                    hand:unhighlight_all()
                end
                return true
            end,
        }))
    end
    delay(0.5)
end
