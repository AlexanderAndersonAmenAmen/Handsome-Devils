local function held_enhanced()
    local count = 0
    for _, held in ipairs((G and G.hand and G.hand.cards) or {}) do
        if not (held.removed or held.REMOVED or held.getting_sliced or held.destroyed or held.shattered)
            and next(SMODS.get_enhancements(held))
        then
            count = count + 1
        end
    end
    return count
end

local function update_hand_size(card, desired)
    if not (card and card.ability and type(card.ability.extra) == 'table'
        and G and G.hand and G.hand.change_size)
    then
        return
    end

    local extra = card.ability.extra
    local previous = tonumber(extra.hand_size_bonus) or 0
    local difference = desired - previous
    if difference ~= 0 then
        G.hand:change_size(difference)
        extra.hand_size_bonus = desired
    end
end

SMODS.Joker({
    unlock_condition = { type = 'hnds_joker_unlock', key = 'laugh_preserver' },
    locked_loc_vars = function(self)
        return HNDS.joker_locked_loc_vars('laugh_preserver')
    end,
    check_for_unlock = function(self, args)
        return HNDS.joker_unlock_condition_met('laugh_preserver', args)
    end,
    key = 'laugh_preserver',
    atlas = 'Jokers',
    pos = { x = 0, y = 2 },
    rarity = 2,
    cost = 7,
    unlocked = false,
    discovered = false,
    blueprint_compat = false,
    eternal_compat = true,
    perishable_compat = true,
    config = { extra = { hand_size_bonus = 0 } },

    add_to_deck = function(self, card, from_debuff)
        card.ability.extra.hand_size_bonus = 0
        update_hand_size(card, card.debuff and 0 or held_enhanced())
    end,

    update = function(self, card, dt)
        if not (G and G.hand and G.hand.change_size) then return end
        if card.area ~= G.jokers and not card.added_to_deck then return end
        local active = G.jokers and card.area == G.jokers
            and not card.debuff and not card.REMOVED and not card.removed
        update_hand_size(card, active and held_enhanced() or 0)
    end,

    remove_from_deck = function(self, card, from_debuff)
        update_hand_size(card, 0)
    end,

    attributes = { 'hand_size', 'passive', 'enhancement' },
})
