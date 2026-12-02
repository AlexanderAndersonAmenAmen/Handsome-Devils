local function jester_extra(card)
    local extra = card and card.ability and card.ability.extra
    if type(extra) ~= 'table' then
        extra = {}
        if card and card.ability then card.ability.extra = extra end
    end
    extra.cards_per_retrigger = 4
    extra.diamonds_drawn = math.max(0, math.floor(tonumber(extra.diamonds_drawn) or 0))
    extra.parity, extra.scored, extra.xmult, extra.hand_finished = nil, nil, nil, nil
    local token = HNDS.round_effect_token()
    if extra.round_token and extra.round_token ~= token then extra.diamonds_drawn = 0 end
    extra.round_token = token
    return extra
end

local function first_played_scoring_card(context)
    for _, played in ipairs(context.full_hand or G.play.cards or {}) do
        for _, scored in ipairs(context.scoring_hand or {}) do
            if played == scored then return played end
        end
    end
end

SMODS.Joker {
    unlock_condition = { type = 'hnds_joker_unlock', key = 'jester_in_yellow' },
    locked_loc_vars = function(self)
        return HNDS.joker_locked_loc_vars('jester_in_yellow')
    end,
    check_for_unlock = function(self, args)
        return HNDS.joker_unlock_condition_met('jester_in_yellow', args)
    end,
    key = 'jester_in_yellow',
    atlas = 'Jokers',
    pos = { x = 8, y = 9 },
    rarity = 2,
    cost = 6,
    unlocked = false,
    discovered = false,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = { extra = { cards_per_retrigger = 4, diamonds_drawn = 0 } },
    loc_vars = function(self, info_queue, card)
        local extra = jester_extra(card)
        return { vars = { extra.cards_per_retrigger,
            extra.cards_per_retrigger - extra.diamonds_drawn % extra.cards_per_retrigger,
            math.floor(extra.diamonds_drawn / extra.cards_per_retrigger) } }
    end,
    calculate = function(self, card, context)
        if SMODS.no_resolve or card.debuff or context.check or context.retrigger_joker_check then return end
        local extra = jester_extra(card)
        if context.repetition and context.cardarea == G.play then
            local repetitions = math.floor(extra.diamonds_drawn / extra.cards_per_retrigger)
            if repetitions > 0 and context.other_card
                and context.other_card == first_played_scoring_card(context)
            then
                return { repetitions = repetitions, message = localize('k_again_ex'), card = card }
            end
        elseif not context.blueprint and not context.retrigger_joker then
            if context.setting_blind then
                extra.diamonds_drawn = 0
            else
                local drawn_cards = HNDS.progress_drawn_cards(context)
                if drawn_cards then
                    local before = math.floor(extra.diamonds_drawn / extra.cards_per_retrigger)
                    extra.diamonds_drawn = extra.diamonds_drawn + HNDS.count_drawn_suit(drawn_cards, 'Diamonds')
                    if math.floor(extra.diamonds_drawn / extra.cards_per_retrigger) > before then
                        return { message = localize('k_upgrade_ex'), colour = G.C.FILTER, no_retrigger = true }
                    end
                end
            end
        end
    end,
    attributes = { 'suit', 'retrigger' },
}
