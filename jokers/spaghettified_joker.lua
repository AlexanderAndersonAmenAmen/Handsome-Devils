function HNDS.steal_spaghettified_level(card, hand)
    local data = G and G.GAME and G.GAME.hands and hand and G.GAME.hands[hand]
    if not (data and (data.level or 0) > 0) then return false end
    local extra = card.ability.extra
    local chips, mult = data.l_chips or 0, data.l_mult or 0
    level_up_hand(card, hand, nil, -1)
    extra.chips = (extra.chips or 0) + chips
    extra.mult = (extra.mult or 0) + mult
    return true
end

SMODS.Joker {
    key = 'spaghettified_joker',
    atlas = 'Jokers',
    pos = { x = 1, y = 7 },
    rarity = 2,
    cost = 5,
    unlocked = false,
    discovered = false,
    unlock_condition = { type = "hnds_joker_unlock", key = "spaghettified_joker" },
    locked_loc_vars = function(self)
        return HNDS.joker_locked_loc_vars("spaghettified_joker")
    end,
    check_for_unlock = function(self, args)
        return HNDS.joker_unlock_condition_met("spaghettified_joker", args)
    end,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,

    config = { extra = { chips = 0, mult = 0, last_hand = nil } },

    loc_vars = function(self, info_queue, card)
        local extra = card and card.ability and card.ability.extra or self.config.extra
        return { vars = { extra.chips or 0, extra.mult or 0 } }
    end,

    calculate = function(self, card, context)
        local extra = card.ability.extra

        if context.before and context.scoring_name and not context.blueprint then
            extra.last_hand = context.scoring_name
        end

        if context.joker_main then
            local ret = {}
            local chips, mult = extra.chips or 0, extra.mult or 0
            if chips > 0 or chips < 0 then ret.chips = chips end
            if mult > 0 or mult < 0 then ret.mult = mult end
            if next(ret) then return ret end
        end

        if context.end_of_round and context.main_eval and not context.game_over
            and not context.blueprint and not context.retrigger_joker
        then
            local hand = extra.last_hand
            extra.last_hand = nil
            if not HNDS.steal_spaghettified_level(card, hand) then return end

            return {
                message = localize('k_hnds_spaghettified'),
                colour = G.C.FILTER,
            }
        end
    end,

    joker_display_def = function(JokerDisplay)
        return {
            text = {
                { text = '+' },
                { ref_table = 'card.ability.extra', ref_value = 'chips', colour = G.C.CHIPS },
                { text = ' +' },
                { ref_table = 'card.ability.extra', ref_value = 'mult', colour = G.C.MULT },
            },
        }
    end,

    attributes = { 'chips', 'mult', 'hand_type' },
}
