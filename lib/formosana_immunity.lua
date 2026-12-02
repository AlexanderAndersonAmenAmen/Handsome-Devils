if HNDS._formosana_immunity_installed then return end
HNDS._formosana_immunity_installed = true

local pack = HNDS.pack
local unpack_values = table.unpack or unpack
local selling = setmetatable({}, { __mode = 'k' })
local protected_ref = HNDS.formosana_is_protected

function HNDS.formosana_is_protected(card)
    if protected_ref(card) then return true end
    if not card then return false end
    local puzzle = card.ability and card.ability.hnds_billy_puzzle
    if type(puzzle) ~= 'table' then return false end
    if puzzle.primary_center_key == 'j_hnds_formosana' then return true end
    for _, component in ipairs(puzzle.components or {}) do
        if component.center_key == 'j_hnds_formosana' then return true end
    end
    return false
end

local function protected_owned_card(card)
    if not (G and G.jokers and G.jokers.cards) or G.in_delete_run
        or (G.STAGES and G.STAGE and G.STAGE ~= G.STAGES.RUN)
        or not HNDS.formosana_is_protected(card)
        or selling[card] or card.hnds_billy_removed then return false end
    for _, owned in ipairs(G.jokers.cards) do
        if owned == card then return true end
    end
    return false
end

local function cancel_destruction(card)
    card.getting_sliced = nil
    card.destroyed = nil
    card.shattered = nil
    card.skip_destroy_animation = nil
    card.hnds_bizarre_destroying = nil
    card.removed = nil
    card.REMOVED = nil
end

if type(SMODS.is_eternal) == 'function' then
    local is_eternal_ref = SMODS.is_eternal
    function SMODS.is_eternal(card, trigger, ...)
        if protected_owned_card(card) and not (type(trigger) == 'table' and trigger.from_sell) then
            return true
        end
        return is_eternal_ref(card, trigger, ...)
    end
end

if type(SMODS.destroy_cards) == 'function' then
    local destroy_ref = SMODS.destroy_cards
    function SMODS.destroy_cards(cards, ...)
        if protected_owned_card(cards) then cancel_destruction(cards); return end
        if type(cards) == 'table' and cards[1] ~= nil then
            local allowed, blocked = {}, false
            for _, card in ipairs(cards) do
                if protected_owned_card(card) then
                    cancel_destruction(card)
                    blocked = true
                else
                    allowed[#allowed + 1] = card
                end
            end
            if blocked then
                if #allowed == 0 then return end
                return destroy_ref(allowed, ...)
            end
        end
        return destroy_ref(cards, ...)
    end
end

if type(SMODS.pinch_and_remove) == 'function' then
    local pinch_ref = SMODS.pinch_and_remove
    function SMODS.pinch_and_remove(card, ...)
        if protected_owned_card(card) then cancel_destruction(card); return false end
        return pinch_ref(card, ...)
    end
end

for _, name in ipairs({ 'start_dissolve', 'shatter', 'remove' }) do
    local method, ref = name, Card[name]
    if type(ref) == 'function' then
        Card[method] = function(self, ...)
            if protected_owned_card(self) then
                cancel_destruction(self)
                if method == 'remove' then
                    self.dissolve = 0
                    local center = self.children and self.children.center
                    if center and center.pinch then center.pinch.x, center.pinch.y = false, false end
                end
                return false
            end
            local result = pack(ref(self, ...))
            if method == 'remove' then selling[self] = nil end
            return unpack_values(result, 1, result.n)
        end
    end
end

if type(Card.sell_card) == 'function' then
    local sell_ref = Card.sell_card
    function Card:sell_card(...)
        if not protected_owned_card(self) then return sell_ref(self, ...) end
        local previous = selling[self]
        selling[self] = true
        local result = pack(pcall(sell_ref, self, ...))
        if not result[1] or result[2] == false then selling[self] = previous end
        if not result[1] then error(result[2], 0) end
        return unpack_values(result, 2, result.n)
    end
end
