SMODS.Joker {
    key = "handsome_devil",
    atlas = "Jokers",
    pos = { x = 5, y = 0 },
    rarity = 3,
    cost = 8,
    unlocked = false,
    discovered = false,
    unlock_condition = { type = "hnds_joker_unlock", key = "handsome_devil" },
    locked_loc_vars = function(self)
        return HNDS.joker_locked_loc_vars("handsome_devil")
    end,
    check_for_unlock = function(self, args)
        return HNDS.joker_unlock_condition_met("handsome_devil", args)
    end,
    blueprint_compat = false,
    perishable_compat = true,
    in_pool = function(self, args)

        local jokers = G and G.jokers and G.jokers.cards or {}
        local playing_cards = G and G.playing_cards or {}

        for _, c in ipairs(jokers) do
            if c.edition and c.edition.negative == nil and next(c.edition) then return true end
        end
        for _, c in ipairs(playing_cards) do
            if c.edition and c.edition.negative == nil and next(c.edition) then return true end
        end
        return false
    end,
    calculate = function (self, card, context)
        if type(context) ~= "table" or context.blueprint or context.blueprint_card
            or context.retrigger_joker
        then
            return
        end
        local other = context.other_card
        if (context.repetition or context.retrigger_joker_check)
            and other and other ~= card and other.edition then
            return { repetitions = 1, no_retrigger = true }
        end
    end,
    attributes = { "retrigger", "edition" }
}
