local function has_demented_joker_edition(card)
    local edition = card.edition
    if type(edition) == 'string' then return edition ~= 'e_base' end
    if type(edition) ~= 'table' then return false end
    if edition.key then return edition.key ~= 'e_base' end
    if edition.type then return edition.type ~= 'base' end
    for key, value in pairs(edition) do
        if value and key ~= 'base' then return true end
    end
    return false
end

local function live_demented_joker_state(state, game)
    local card = state.card
    return card.hnds_demented_joker_flip == state and G.GAME == game
        and not (card.removed or card.REMOVED or card.destroyed or card.getting_sliced)
        and card.area == state.area
end

local function apply_demented_joker_changes(card, changes)
    for _, change in ipairs(changes) do
        if change.enhancement then card:set_ability(change.enhancement, nil, true) end
        if change.front then SMODS.change_base(card, change.front.suit, change.front.value, true) end
        if change.seal then card:set_seal(change.seal, true, true) end
        if change.edition then card:set_edition(change.edition, true, true) end
    end
    card:set_sprites(card.config.center, card.config.card)
end

local function animate_demented_joker_cards(cards, game, joker)
    G.E_MANAGER:add_event(Event({
        trigger = 'after', delay = 0.4,
        func = function()
            if G.GAME == game and not (joker.removed or joker.REMOVED) then
                play_sound('tarot1')
                joker:juice_up(0.3, 0.5)
            end
            return true
        end,
    }))
    for i, state in ipairs(cards) do
        local pitch = 1.15 - (i - 0.999) / (#cards - 0.998) * 0.3
        G.E_MANAGER:add_event(Event({
            trigger = 'after', delay = 0.15,
            func = function()
                local card = state.card
                if live_demented_joker_state(state, game) and card.facing == 'front' then
                    card:flip()
                    card:juice_up(0.3, 0.3)
                    play_sound('card1', pitch)
                    state.turned = true
                end
                return true
            end,
        }))
    end
    delay(0.2)
    G.E_MANAGER:add_event(Event({
        func = function()
            for _, state in ipairs(cards) do
                if live_demented_joker_state(state, game) and state.card.facing == 'back'
                    and state.card.sprite_facing ~= 'back' then return false end
            end
            for _, state in ipairs(cards) do
                local card = state.card
                if live_demented_joker_state(state, game) and card.facing == 'back' then
                    apply_demented_joker_changes(card, state.changes)
                elseif card.hnds_demented_joker_flip == state then
                    card.hnds_demented_joker_flip = nil
                end
            end
            return true
        end,
    }))
    for i, state in ipairs(cards) do
        local pitch = 0.85 + (i - 0.999) / (#cards - 0.998) * 0.3
        G.E_MANAGER:add_event(Event({
            trigger = 'after', delay = 0.15,
            func = function()
                local card = state.card
                if card.hnds_demented_joker_flip == state then
                    if live_demented_joker_state(state, game) and state.turned and card.facing == 'back' then
                        card:flip()
                        card:juice_up(0.3, 0.3)
                        play_sound('tarot2', pitch, 0.6)
                    end
                    card.hnds_demented_joker_flip = nil
                end
                return true
            end,
        }))
    end
    delay(0.5)
end

SMODS.Joker {
    key = 'demented_joker',
    rarity = 2,
    cost = 6,
    blueprint_compat = false,
    atlas = 'Jokers',
    pos = { x = 6, y = 3 },
    unlocked = false,
    discovered = false,
    unlock_condition = { type = 'hnds_joker_unlock', key = 'demented_joker' },
    locked_loc_vars = function(self)
        return HNDS.joker_locked_loc_vars('demented_joker')
    end,
    check_for_unlock = function(self, args)
        return HNDS.joker_unlock_condition_met('demented_joker', args)
    end,
    calculate = function(self, card, context)
        local scoring_hand = context.scoring_hand
        if not (context.after and context.cardarea == G.jokers
            and G.STATE == G.STATES.HAND_PLAYED and type(scoring_hand) == 'table' and #scoring_hand > 0
            and G.play and #G.play.cards > 0 and context.full_hand == G.play.cards
            and G.GAME.current_round.hands_played == 0 and not SMODS.no_resolve
            and not context.blueprint and not context.retrigger_joker)
        then
            return
        end

        local fronts = {}
        for _, suit in ipairs(HNDS.get_pollable_suit_keys('hnds_demented_joker')) do
            for _, key in ipairs(SMODS.Rank.obj_buffer) do
                local rank = SMODS.Ranks[key]
                local front = HNDS.get_front_for_suit_rank(suit, rank.card_key)
                if front and SMODS.add_to_pool(rank, { suit = suit, source = 'hnds_demented_joker' }) then
                    fronts[#fronts + 1] = front
                end
            end
        end
        local targets, seen = {}, {}
        for _, playing_card in ipairs(scoring_hand) do
            if playing_card and not seen[playing_card] and playing_card.base
                and not (playing_card.removed or playing_card.REMOVED or playing_card.destroyed or playing_card.getting_sliced)
                and playing_card.area then
                targets[#targets + 1] = playing_card
                seen[playing_card] = true
            end
        end
        local changed, animated = false, {}
        for _, playing_card in ipairs(targets) do
            local has_rank = not HNDS.safe_has_no_rank(playing_card)
            local has_suit = not HNDS.safe_has_no_suit(playing_card)
            local has_enhancement = playing_card.config.center and playing_card.config.center.set == 'Enhanced'
            local has_seal = playing_card.seal ~= nil and playing_card.seal ~= false
            local has_edition = has_demented_joker_edition(playing_card)
            local candidates = fronts
            if not has_rank or not has_suit then
                candidates = {}
                for _, front in ipairs(fronts) do
                    if (has_rank or front.value == playing_card.base.value)
                        and (has_suit or front.suit == playing_card.base.suit)
                    then
                        candidates[#candidates + 1] = front
                    end
                end
            end
            local front = (has_rank or has_suit) and #candidates > 0
                and pseudorandom_element(candidates, pseudoseed('hnds_demented_joker'))
            local change = {front = front or nil}
            if has_enhancement then
                local enhancement = SMODS.poll_enhancement({key = 'hnds_demented_joker_enhancement', guaranteed = true})
                local center = type(enhancement) == 'string' and G.P_CENTERS[enhancement] or enhancement
                if center and center.set == 'Enhanced' then change.enhancement = center end
            end
            if has_seal then change.seal = SMODS.poll_seal({key = 'hnds_demented_joker_seal', guaranteed = true}) end
            if has_edition then change.edition = SMODS.poll_edition({key = 'hnds_demented_joker_edition', guaranteed = true}) end
            if next(change) then
                changed = true
                if G.E_MANAGER then
                    local state = playing_card.hnds_demented_joker_flip
                    if not state then
                        state = {card = playing_card, area = playing_card.area, changes = {}}
                        playing_card.hnds_demented_joker_flip = state
                        animated[#animated + 1] = state
                    end
                    state.changes[#state.changes + 1] = change
                else
                    apply_demented_joker_changes(playing_card, {change})
                end
            end
        end
        if #animated > 0 then animate_demented_joker_cards(animated, G.GAME, card) end
        if changed then
            return { message = localize('k_hnds_quote_demented_joker'), colour = G.C.FILTER }
        end
    end,
    attributes = { 'rank', 'suit', 'enhancements', 'seals', 'editions', 'modify_card' },
}
