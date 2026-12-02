local targets = {
    artistic_joker = 1, bad_time = 1, big_d = 1, blueberries = 5,
    cup_of_joe = 2, cursed_doll = 13, dark_pact = 3, joker_mld = 2,
    formosana = 1, fun_pilled = 3, fun_police = 8, handicap_placard = 3,
    jester_in_yellow = 20, joke_recycler = 5, laugh_preserver = 5, loaded_die = 7,
    miner = 3, pluck_of_the_draw = 15, sunny_side = 5, superstition = 13,
    survey = 20, supersuit = 4, wild_order = 7,
}

local function in_run()
    return G and G.GAME and not (G.STAGES and G.STAGE and G.STAGE ~= G.STAGES.RUN)
end

local function state_for_run(create)
    if not in_run() then return nil end
    local state = G.GAME.hnds_remaining_joker_progress
    if not state then
        if not create then return nil end
        state = {}
        G.GAME.hnds_remaining_joker_progress = state
    end
    local schema = tonumber(state.schema) or 0
    if schema < 2 then
        state.artistic_joker = nil
        state.bad_time = nil
        state.big_d = nil
        state.dark_pact = nil
        state.formosana = nil
        state.jester_in_yellow = nil
        state.superstition = nil
    end
    if schema < 3 then
        state.dark_pact = nil
        state.dark_pact_spectrals = nil
        state.superstition = nil
        state.superstition_ranks = nil
        state.schema = 3
    end
    return state
end

local function playing_card(card)
    return card and card.base and card.base.suit and not (card.removed or card.REMOVED)
end

local function enhanced(card)
    if not playing_card(card) then return false end
    local center = card.config and card.config.center
    if center and center.set == 'Enhanced' then return true end
    return SMODS.get_enhancements and next(SMODS.get_enhancements(card)) ~= nil or false
end

local function rank(card)
    if not playing_card(card) or HNDS.safe_has_no_rank(card) then return nil end
    return card.get_id and card:get_id() or card.base.id
end

local function face(card)
    return playing_card(card) and card.is_face and card:is_face(true)
end

local function joker_count()
    if not in_run() then return 0 end
    local count = 0
    for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
        if not (card.removed or card.REMOVED) then
            count = count + 1
        end
    end
    return count
end

local function distinct_joker_editions()
    if not in_run() then return 0 end
    local found, count = {}, 0
    for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
        local edition = card.edition
        if not (card.removed or card.REMOVED) and type(edition) == 'table' then
            local key = edition.key
            if not key then
                for name, value in pairs(edition) do
                    if value == true then
                        key = string.sub(name, 1, 2) == 'e_' and name or 'e_' .. name
                        break
                    end
                end
            end
            if key and not found[key] then found[key], count = true, count + 1 end
        end
    end
    return count
end

local function enhanced_held_count()
    if not in_run() then return 0 end
    local count = 0
    for _, card in ipairs(G.hand and G.hand.cards or {}) do
        if enhanced(card) then count = count + 1 end
    end
    return count
end

local function wild_deck_count()
    if not in_run() then return 0 end
    local count = 0
    for _, card in ipairs(G.playing_cards or {}) do
        if playing_card(card) and SMODS.has_enhancement(card, 'm_wild') then
            count = count + 1
        end
    end
    return count
end

local function distinct_hand_suits(cards)
    local matched = {}
    local function assign(card, seen)
        if not playing_card(card) or card.debuff or not card.is_suit then return false end
        for suit in pairs(SMODS.Suits) do
            if not seen[suit] and card:is_suit(suit) then
                seen[suit] = true
                if not matched[suit] or assign(matched[suit], seen) then
                    matched[suit] = card
                    return true
                end
            end
        end
        return false
    end
    local count = 0
    for _, card in ipairs(cards or {}) do
        if assign(card, {}) then
            count = count + 1
            if count == 4 then break end
        end
    end
    return count
end

local progress_ref = HNDS.joker_unlock_progress
function HNDS.joker_unlock_progress(key)
    local target = targets[key]
    if not target then return progress_ref(key) end
    local state = state_for_run() or {}
    if key == 'cup_of_joe' then
        local old_state = in_run() and G.GAME.hnds_unlock_run
        local skips = old_state and old_state.cup_of_joe_skips or {}
        return (skips['8:Small'] and 1 or 0) + (skips['8:Big'] and 1 or 0), target
    elseif key == 'fun_pilled' then return distinct_joker_editions(), target
    elseif key == 'fun_police' then return joker_count(), target
    elseif key == 'laugh_preserver' then return enhanced_held_count(), target
    elseif key == 'wild_order' then return wild_deck_count(), target
    end
    return tonumber(state[key]) or 0, target
end

local destroyed_ref = HNDS.count_destroyed_playing_card
function HNDS.count_destroyed_playing_card(card)
    local counted = destroyed_ref(card)
    if counted and not SMODS.no_resolve then
        local state = state_for_run(true)
        if state then
            state.cursed_doll = math.min(targets.cursed_doll, (tonumber(state.cursed_doll) or 0) + 1)
            HNDS.request_unlock_check('hnds_cursed_doll_progress')
        end
    end
    return counted
end

local condition_ref = HNDS.joker_unlock_condition_met
function HNDS.joker_unlock_condition_met(key, args)
    if not targets[key] or key == 'cup_of_joe' then return condition_ref(key, args) end
    local current, target = HNDS.joker_unlock_progress(key)
    return current >= target
end

local track_ref = HNDS.track_unlock_context
function HNDS.track_unlock_context(context)
    track_ref(context)
    if not context or SMODS.no_resolve or context.blueprint or context.retrigger_joker
        or context.retrigger_joker_check or context.repetition or context.repetition_only
        or context.check_enhancement or context.check or context.post_trigger then return end
    local relevant = context.before or context.discard or context.using_consumeable
        or context.selling_card or context.hand_drawn or context.other_drawn
        or context.card_added or context.buying_card or context.playing_card_added
        or context.setting_blind or context.end_of_round or context.mp_end_of_pvp
    if not relevant then return end
    local state = state_for_run(true)
    if not state then return end
    local changed = false
    local function record(key, value, additive)
        local old = tonumber(state[key]) or 0
        local new = math.min(targets[key], additive and old + value or math.max(old, value))
        if new ~= old then state[key], changed = new, true end
    end

    if context.setting_blind then
        state.boss_nine_hand = false
        state.round_serial = (tonumber(state.round_serial) or 0) + 1
        state.jester_in_yellow = 0
        state.superstition = 0
        state.superstition_ranks = {}
    end
    if context.before then
        local played, scoring = context.full_hand or {}, context.scoring_hand or {}
        local faces, sixes, sevens, stones = 0, 0, 0, 0
        local round_play = G.GAME.blind and G.GAME.blind.in_blind and not G.GAME.PACK_INTERRUPT
        state.superstition_ranks = state.superstition_ranks or {}
        for _, card in ipairs(played) do
            if face(card) then faces = faces + 1 end
            local id = rank(card)
            if id == 6 then sixes = sixes + 1 end
            if round_play and type(id) == 'number' and id >= 2 and id <= 14 and id % 1 == 0 then
                state.superstition_ranks[id] = true
            end
        end
        state.boss_nine_hand = false
        for _, card in ipairs(scoring) do
            if not card.debuff then
                local id = rank(card)
                if id == 9 then state.boss_nine_hand = true end
                if id == 7 then sevens = sevens + 1 end
                if HNDS.card_has_stone(card, true) then stones = stones + 1 end
            end
        end
        if distinct_hand_suits(played) >= 4 then record('artistic_joker', 1) end
        record('sunny_side', faces)
        if sixes >= 3 then record('dark_pact', 1, true) end
        local ranks = 0
        for _ in pairs(state.superstition_ranks) do ranks = ranks + 1 end
        record('superstition', ranks)
        record('loaded_die', sevens, true)
        record('miner', stones, true)
        if context.scoring_name == 'High Card' then record('blueberries', 1, true) end
        local flushes = context.poker_hands and context.poker_hands.Flush or {}
        state.flush_suits = state.flush_suits or {}
        for _, flush in ipairs(flushes) do
            if #flush > 0 then
                for suit in pairs(SMODS.Suits) do
                    local valid = true
                    for _, card in ipairs(flush) do
                        if not playing_card(card) or card.debuff or not card.is_suit or not card:is_suit(suit) then
                            valid = false
                            break
                        end
                    end
                    if valid then
                        state.flush_suits[suit] = true
                    end
                end
            end
        end
        local suits = 0
        for _ in pairs(state.flush_suits) do suits = suits + 1 end
        record('supersuit', suits)
    end

    if context.discard and enhanced(context.other_card) then record('pluck_of_the_draw', 1, true) end
    local drawn = HNDS.progress_drawn_cards and HNDS.progress_drawn_cards(context) or context.hand_drawn
    if type(drawn) == 'table' then
        local seen = {}
        local round_draw = G.GAME.blind and G.GAME.blind.in_blind
            and not G.GAME.PACK_INTERRUPT and not context.hnds_booster_pack_drawn
            and type(context.hand_drawn) == 'table'
        for _, card in ipairs(drawn) do
            if not seen[card] then
                if face(card) then record('survey', 1, true) end
                if round_draw and playing_card(card) and not card.debuff
                    and card.is_suit and card:is_suit('Diamonds') then
                    record('jester_in_yellow', 1, true)
                end
            end
            seen[card] = true
        end
    end
    if context.using_consumeable then
        local center = context.consumeable and context.consumeable.config and context.consumeable.config.center
        if center and center.key == 'c_ankh' then record('joker_mld', 1, true) end
    end
    if context.selling_card then
        local card = context.card
        if card and card.config and card.config.center and card.config.center.set == 'Joker' then
            if type(card.edition) == 'table' and (card.edition.negative or card.edition.key == 'e_negative') then
                record('big_d', 1)
            end
            if G.GAME.blind and G.GAME.blind.in_blind then record('joke_recycler', 1, true) end
        end
    end
    if (context.end_of_round and context.main_eval and not context.individual) or context.mp_end_of_pvp then
        local blind = G.GAME.blind
        local pvp = HNDS.mp_is_pvp and HNDS.mp_is_pvp()
        local won = context.game_over ~= true and blind
            and (pvp and HNDS.mp_boss_reward_allowed()
                or not pvp and G.GAME.chips ~= nil and blind.chips ~= nil and G.GAME.chips >= blind.chips)
        local serial = tonumber(state.round_serial) or 0
        if won and state.round_win_counted ~= serial then
            state.round_win_counted = serial
            for _, card in ipairs(G.jokers and G.jokers.cards or {}) do
                if card.debuff then record('handicap_placard', 1, true); break end
            end
            local boss = not blind.hnds_platinum_replacement_slot
                and (pvp or context.beat_boss or blind.boss)
            if boss then
                if joker_count() == 1 and (tonumber(G.GAME.round_resets and G.GAME.round_resets.ante) or 0) >= 4 then
                    record('formosana', 1)
                end
                if state.boss_nine_hand and G.GAME.current_round
                    and G.GAME.current_round.hands_played == 1 then record('bad_time', 1) end
            end
        end
    end
    if changed or context.hand_drawn or context.other_drawn or context.card_added
        or context.buying_card or context.playing_card_added then
        HNDS.request_unlock_check('hnds_remaining_joker_progress')
    end
end

local migrate_ref = HNDS.apply_unlock_state_migration
function HNDS.apply_unlock_state_migration()
    migrate_ref()
    local profile = G and G.PROFILES and G.SETTINGS and G.PROFILES[G.SETTINGS.profile]
    if not profile or profile.hnds_remaining_joker_unlock_schema == 1 or not G.P_LOCKED then return end
    for key in pairs(targets) do
        local center_key = key == 'dark_pact' and 'j_dark_pact' or 'j_hnds_' .. key
        if not (G.P_CENTERS and G.P_CENTERS[center_key]) then return end
    end
    local locked, migrated = {}, {}
    for _, center in ipairs(G.P_LOCKED) do locked[center] = true end
    for key in pairs(targets) do
        local center = G.P_CENTERS[key == 'dark_pact' and 'j_dark_pact' or 'j_hnds_' .. key]
        migrated[center] = true
        center.unlocked = profile.all_unlocked == true or center.discovered == true
        if not center.unlocked and not locked[center] then
            G.P_LOCKED[#G.P_LOCKED + 1] = center
        end
    end
    for i = #G.P_LOCKED, 1, -1 do
        local center = G.P_LOCKED[i]
        if migrated[center] and center.unlocked then table.remove(G.P_LOCKED, i) end
    end
    profile.hnds_remaining_joker_unlock_schema = 1
    if type(G.save_progress) == 'function' then G:save_progress() end
    HNDS.request_unlock_check('hnds_remaining_joker_migration')
end
