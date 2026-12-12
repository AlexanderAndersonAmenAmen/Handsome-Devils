HNDS = HNDS or {}

local JEVIL_STICKER = 'hnds_jevil'

local function hnds_jevil_card_id(card)
    if not card then return nil end
    return tostring(card.playing_card or card.sort_id or card.ID or card)
end

local function hnds_jevil_is_target_suit(card)
    if not card then return false end

    local suit = card.base and card.base.suit
    return suit == 'Spades' or suit == 'Hearts'
end

local function hnds_jevil_is_stone(card)
    if not card then return false end
    local center = card.config and card.config.center
    if center and center.key == 'm_stone' then return true end

    if HNDS and HNDS.is_aberrant and HNDS.is_aberrant(card)
        and HNDS.aberrant_has_fusion and HNDS.aberrant_has_fusion(card, 'm_stone')
    then
        return true
    end
    return false
end

local function hnds_jevil_marked(card)
    if not card then return false end
    if card.ability and card.ability[JEVIL_STICKER] then return true end
    if not (G and G.GAME and type(G.GAME.hnds_jevil_round_cards) == 'table') then return false end
    local id = hnds_jevil_card_id(card)
    return id and G.GAME.hnds_jevil_round_cards[id] == true or false
end

local function hnds_jevil_apply_tooltip(card)
    if not card then return end
    card.ability = card.ability or {}

    if card.add_sticker then card:add_sticker(JEVIL_STICKER, true) end
    card.ability[JEVIL_STICKER] = true
    card.ability[JEVIL_STICKER .. '_applied'] = true
end

local function hnds_jevil_remove_tooltip(card)
    if not card then return end
    if card.remove_sticker and card.ability and card.ability[JEVIL_STICKER] then
        card:remove_sticker(JEVIL_STICKER)
    end
    if card.ability then
        card.ability[JEVIL_STICKER] = nil
        card.ability[JEVIL_STICKER .. '_applied'] = nil
    end
end

function HNDS.jevil_mark_starting_hand(cards)
    if not (G and G.GAME) then return false end
    local owned = SMODS and SMODS.find_card and SMODS.find_card('j_hnds_jevil') or {}
    if type(owned) ~= 'table' or #owned == 0 then return false end

    local drawn = type(cards) == 'table' and cards or ((G.hand and G.hand.cards) or {})
    if #drawn == 0 then return false end

    local marked = G.GAME.hnds_jevil_round_cards or {}
    local visible_cards = {}
    for _, playing_card in ipairs(drawn) do
        if playing_card and not playing_card.removed
            and hnds_jevil_is_target_suit(playing_card)
            and not hnds_jevil_is_stone(playing_card)
        then
            local id = hnds_jevil_card_id(playing_card)
            if id and not marked[id] then
                marked[id] = true
                visible_cards[#visible_cards + 1] = playing_card
                hnds_jevil_apply_tooltip(playing_card)
            end
        end
    end
    if #visible_cards == 0 then return false end

    G.GAME.hnds_jevil_round_cards = marked

    for _, playing_card in ipairs(visible_cards) do
        if playing_card and not playing_card.removed and playing_card.juice_up then
            playing_card:juice_up(0.55, 0.45)
        end
    end

    for _, jevil in ipairs(owned) do
        if jevil and not jevil.removed then
            if jevil.juice_up then jevil:juice_up(0.3, 0.3) end
            if type(card_eval_status_text) == 'function' then
                card_eval_status_text(jevil, 'extra', nil, nil, nil, {
                    message = localize('k_hnds_jevil_chaos'),
                    colour = G.C.PURPLE,
                })
            end
        end
    end

    return true
end

-- Resolve before any Joker receives the draw, regardless of Joker order.
local calculate_context_ref = SMODS.calculate_context
function SMODS.calculate_context(context, ...)
    local game = G and G.GAME
    if game and context and not context.hnds_booster_pack_drawn and not game.PACK_INTERRUPT then
        if context.setting_blind then
            game.hnds_jevil_opening = true
        elseif context.first_hand_drawn or (game.hnds_jevil_opening and type(context.hand_drawn) == 'table') then
            game.hnds_jevil_opening = nil
            HNDS.jevil_mark_starting_hand(context.hand_drawn)
        end
    end
    return calculate_context_ref(context, ...)
end

function HNDS.jevil_clear_round()
    if G and G.playing_cards then
        for _, playing_card in ipairs(G.playing_cards) do
            hnds_jevil_remove_tooltip(playing_card)
        end
    end
    if G and G.GAME then
        G.GAME.hnds_jevil_round_cards = nil
        G.GAME.hnds_jevil_cards = nil
        G.GAME.hnds_jevil_opening = nil
    end
end

SMODS.Sticker {
    key = 'jevil',
    atlas = 'Stickers',
    pos = { x = 3, y = 4 },
    badge_colour = G.C.PURPLE,
    rate = 0,
    no_collection = true,
    default_compat = true,
    sets = { Default = true, Enhanced = true },
    hide_badge = true,
    draw = function(self, card, layer)
        if HNDS.draw_flat_sticker then
            HNDS.draw_flat_sticker(self, card, layer)
        end
    end,
    apply = function(self, card, val)
        SMODS.Sticker.apply(self, card, val)
        card.ability = card.ability or {}
        if val then
            card.ability[JEVIL_STICKER] = true
            card.ability[JEVIL_STICKER .. '_applied'] = true
        else
            card.ability[JEVIL_STICKER] = nil
            card.ability[JEVIL_STICKER .. '_applied'] = nil
        end
    end,

    calculate = function(self, card, context)
        if HNDS.vanilla_tweak_enabled and HNDS.vanilla_tweak_enabled('m_wild')
            and context and context.stay_flipped
            and context.other_card == card
            and hnds_jevil_marked(card)
        then
            return { prevent_stay_flipped = true }
        end
    end,
}

function HNDS.jevil_rehydrate_round()
    if not (G and G.GAME and type(G.GAME.hnds_jevil_round_cards) == 'table'
        and type(G.playing_cards) == 'table')
    then
        return false
    end

    local restored = false
    for _, playing_card in ipairs(G.playing_cards) do
        local id = hnds_jevil_card_id(playing_card)
        if id and G.GAME.hnds_jevil_round_cards[id] then
            if hnds_jevil_is_stone(playing_card) or not hnds_jevil_is_target_suit(playing_card) then

                G.GAME.hnds_jevil_round_cards[id] = nil
                hnds_jevil_remove_tooltip(playing_card)
            else
                hnds_jevil_apply_tooltip(playing_card)
                restored = true
            end
        end
    end
    return restored
end

if Game and type(Game.start_run) == 'function' and not HNDS._jevil_start_run_restore_hook then
    HNDS._jevil_start_run_restore_hook = true
    local hnds_jevil_start_run_ref = Game.start_run
    function Game:start_run(...)
        local pack = HNDS.pack
        local unpack_values = table.unpack or unpack
        local result = pack(hnds_jevil_start_run_ref(self, ...))
        if G and G.GAME and type(G.GAME.hnds_jevil_round_cards) == 'table' then
            if G.E_MANAGER and Event then
                local rehydrate_waits = 0
                G.E_MANAGER:add_event(Event({
                    trigger = 'after',
                    delay = 0.05,
                    blocking = false,
                    blockable = true,
                    func = function()
                        if not (G and type(G.playing_cards) == 'table') then
                            rehydrate_waits = rehydrate_waits + 1
                            if rehydrate_waits < 240 then return false end
                            return true
                        end
                        HNDS.jevil_rehydrate_round()
                        return true
                    end,
                }))
            else
                HNDS.jevil_rehydrate_round()
            end
        end
        return unpack_values(result, 1, result.n)
    end
end

SMODS.Joker {
    key = 'jevil',
    atlas = 'Jokers',
    pos = { x = 3, y = 7 },
    rarity = 1,
    cost = 4,
    unlocked = false,
    discovered = false,
    unlock_condition = { type = "hnds_joker_unlock", key = "jevil" },
    locked_loc_vars = function(self)
        return HNDS.joker_locked_loc_vars("jevil")
    end,
    check_for_unlock = function(self, args)
        return HNDS.joker_unlock_condition_met("jevil", args)
    end,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    calculate = function(self, card, context) end,
    attributes = { 'suit', 'modify_card' },
}

if Card and Card.generate_UIBox_ability_table and not HNDS._jevil_card_tooltip_hook then
    local hnds_jevil_generate_ui_ref = Card.generate_UIBox_ability_table
    function Card:generate_UIBox_ability_table(...)
        local full_UI_table = hnds_jevil_generate_ui_ref(self, ...)
        if full_UI_table and HNDS.is_jevil and HNDS.is_jevil(self)
            and not full_UI_table.hnds_jevil_info_added
            and type(generate_card_ui) == 'function'
        then
            full_UI_table.hnds_jevil_info_added = true
            generate_card_ui({ set = 'Other', key = 'hnds_jevil', vars = {} }, full_UI_table)
        end
        return full_UI_table
    end
    HNDS._jevil_card_tooltip_hook = true
end
