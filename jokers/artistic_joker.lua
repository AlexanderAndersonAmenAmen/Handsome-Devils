local ARTISTIC_TAG_EXCLUSIONS = {
    tag_boss = not HNDS.vanilla_tweak_enabled('tag_boss'),
    tag_juggle = true,
    tag_handy = true,
    tag_garbage = true,
    tag_speed = true,
}

local function four_hand_suits(cards)
    local suits = {}
    for key in pairs(SMODS.Suits) do suits[#suits + 1] = key end
    table.sort(suits)
    local used = {}
    local function match(index, count)
        if count >= 4 then return true end
        if index > #(cards or {}) or #(cards or {}) - index + 1 < 4 - count then return false end
        local card = cards[index]
        if not card.debuff then
            for _, suit in ipairs(suits) do
                if not used[suit] and card:is_suit(suit) then
                    used[suit] = true
                    if match(index + 1, count + 1) then return true end
                    used[suit] = nil
                end
            end
        end
        return match(index + 1, count)
    end
    return match(1, 0)
end

SMODS.Joker({
    unlock_condition = { type = 'hnds_joker_unlock', key = 'artistic_joker' },
    locked_loc_vars = function(self)
        return HNDS.joker_locked_loc_vars('artistic_joker')
    end,
    check_for_unlock = function(self, args)
        return HNDS.joker_unlock_condition_met('artistic_joker', args)
    end,
    key = "artistic_joker",
    atlas = "Jokers", pos = { x = 4, y = 1 },
    rarity = 3, cost = 8, unlocked = false, discovered = false,
    blueprint_compat = true, eternal_compat = true, perishable_compat = true,
    loc_vars = function(self, info_queue, card)
        local numerator, denominator = SMODS.get_probability_vars(card, 1, 2, 'hnds_artistic')
        return {vars = {numerator, denominator}}
    end,
    calculate = function(self, card, context)
        if context.after and not SMODS.no_resolve and four_hand_suits(context.full_hand)
            and SMODS.pseudorandom_probability(card, 'hnds_artistic', 1, 2, 'hnds_artistic') then
            local tag = HNDS.poll_allowed_tag('hnds_artistic_tag', ARTISTIC_TAG_EXCLUSIONS)
            if not tag then return end
            local game = G.GAME
            G.E_MANAGER:add_event(Event({func = function()
                if G.GAME == game then
                    add_tag(tag)
                    play_sound('generic1', 0.9, 0.8)
                end
                return true
            end}))
            return {message = localize('k_hnds_quote_artistic_joker'), colour = G.C.FILTER}
        end
    end,
    attributes = { "tag", "suits" },
})
