-- Older saves also store the stolen Chips as a negative permanent bonus.
-- Fold it into the displayed values while building the tooltip only.
local tooltip = Card.generate_UIBox_ability_table
function Card:generate_UIBox_ability_table(...)
    local a, base = self.ability, self.base
    if not (a and base and (a.perma_bonus or 0) < 0
        and (self.playing_card or a.set == 'Default' or a.set == 'Enhanced')) then
        return tooltip(self, ...)
    end
    local nominal, bonus, permanent = base.nominal, a.bonus, a.perma_bonus
    local remaining = (bonus or 0) + permanent
    base.nominal = math.max(0, (nominal or 0) + math.min(0, remaining))
    a.bonus, a.perma_bonus = math.max(0, remaining), 0
    local result = HNDS.pack(pcall(tooltip, self, ...))
    base.nominal, a.bonus, a.perma_bonus = nominal, bonus, permanent
    if not result[1] then error(result[2], 0) end
    return (table.unpack or unpack)(result, 2, result.n)
end

-- Deck index 1 is the bottom. Capture the position before each removal,
-- including draws crossing the halfway point in a single batch.
local positions = setmetatable({}, {__mode = 'k'})
local remove = CardArea.remove_card
function CardArea:remove_card(card, ...)
    if not G or self ~= G.deck or not G.playing_cards then return remove(self, card, ...) end
    local i = #self.cards
    if card and i <= #G.playing_cards / 2 then
        -- Every remaining card is already in the bottom half.
        i = 1
    elseif card then
        while i > 0 and self.cards[i] ~= card do i = i - 1 end
    end
    local results = HNDS.pack(remove(self, card, ...))
    local drawn = results[1] or card
    if drawn then positions[drawn] = i > 0 and 2 * i <= #G.playing_cards end
    return (table.unpack or unpack)(results, 1, results.n)
end

local emplace = CardArea.emplace
function CardArea:emplace(c, ...)
    local bottom = c and positions[c]
    if c then positions[c] = nil end
    local results = HNDS.pack(emplace(self, c, ...))
    if bottom and self == G.hand and c.area == self and G.jokers
        and G.GAME and not G.GAME.PACK_INTERRUPT and c.playing_card then
        for _, miner in ipairs(SMODS.find_card('j_hnds_miner')) do
            if not miner.debuff and not miner.getting_sliced then
                local chips = 3
                miner.ability.hnds_mined = (miner.ability.hnds_mined or 0) + chips
                card_eval_status_text(miner, 'extra', nil, nil, nil,
                    {message = '+' .. number_format(chips), colour = G.C.CHIPS})
            end
        end
    end
    return (table.unpack or unpack)(results, 1, results.n)
end

SMODS.Joker({
    unlock_condition = { type = 'hnds_joker_unlock', key = 'miner' },
    locked_loc_vars = function(self)
        return HNDS.joker_locked_loc_vars('miner')
    end,
    check_for_unlock = function(self, args)
        return HNDS.joker_unlock_condition_met('miner', args)
    end,
    key = "miner",
    atlas = "Jokers",
    pos = { x = 3, y = 0 },
    rarity = 1,
    cost = 6,
    unlocked = false,
    discovered = false,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    loc_vars = function(self, queue, card)
        return {vars = {card.ability.hnds_mined or 0}}
    end,
    calculate = function(self, card, context)
        if context.joker_main then return {chips = card.ability.hnds_mined or 0} end
    end,
    attributes = {'chips', 'scaling'},
})
