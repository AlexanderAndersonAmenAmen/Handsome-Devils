SMODS.Joker({
    key = 'dark_humor',
    rarity = 3,
    atlas = 'Jokers',
    pos = { x = 0, y = 0 },
    cost = 10,
    unlocked = false,
    discovered = false,
    unlock_condition = { type = 'hnds_joker_unlock', key = 'dark_humor' },
    locked_loc_vars = function(self)
        return HNDS.joker_locked_loc_vars('dark_humor')
    end,
    check_for_unlock = function(self, args)
        return HNDS.joker_unlock_condition_met('dark_humor', args)
    end,
    blueprint_compat = false,
    perishable_compat = false,
    loc_vars = function(self, info_queue, card)
        if info_queue and G and G.P_CENTERS and G.P_CENTERS.e_negative
            and not (card and card.edition and (card.edition.negative or card.edition.key == 'e_negative'))
        then
            info_queue[#info_queue + 1] = G.P_CENTERS.e_negative
        end
        return { vars = {} }
    end,
    attributes = { 'editions', 'passive' },
})
