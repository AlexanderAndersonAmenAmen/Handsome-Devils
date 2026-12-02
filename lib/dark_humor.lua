local unpack_values = table.unpack or unpack
local loading = setmetatable({}, {__mode = 'k'})
local creating_args
local presenting = 0

local function carries_effect(key, ability)
    if key == 'j_hnds_dark_humor' then return true end
    local extra = ability and ability.extra
    return key == 'j_hnds_jack_in_the_box' and type(extra) == 'table'
        and extra.active and extra.rare_key == 'j_hnds_dark_humor'
end

function HNDS.dark_humor_active()
    if not (G and G.GAME and G.jokers) then return false end
    if G.STAGE and G.STAGES and G.STAGE ~= G.STAGES.RUN then return false end
    local areas = SMODS.get_card_areas and SMODS.get_card_areas('jokers') or {G.jokers}
    for _, area in ipairs(areas) do
        for _, card in ipairs(area.cards or {}) do
            if not (card.debuff or card.removed or card.REMOVED or card.destroyed or card.getting_sliced) then
                local ability = card.ability
                local key = card.config and card.config.center and card.config.center.key
                if carries_effect(key, ability) then return true end
                local puzzle = ability and ability.hnds_billy_puzzle
                if type(puzzle) == 'table' then
                    if carries_effect(puzzle.primary_center_key, ability) then return true end
                    for _, component in ipairs(puzzle.components or {}) do
                        if carries_effect(component.center_key, component.ability) then return true end
                    end
                end
            end
        end
    end
    return false
end

local function edition_requested(edition)
    if type(edition) == 'string' then return edition ~= 'e_base' end
    if type(edition) ~= 'table' then return false end
    if edition.type then return edition.type ~= 'base' end
    for key, value in pairs(edition) do
        if value and key ~= 'base' then return true end
    end
    return false
end

local function display_card(card)
    if card.params and card.params.hnds_title_display then return true end
    local area = card.area
    if area and area.config and area.config.collection then return true end
    local center = card.config and card.config.center
    if center and (center.set == 'Edition' or center.set == 'Back') then return true end
    local source = creating_args or HNDS._creating_card_source
    if not area and source then
        return source.area and source.area.config and source.area.config.collection == true
    end
    return not area and not card.added_to_deck and (G.OVERLAY_MENU or G.view_deck) and true or false
end

local set_edition_ref = Card.set_edition
function Card:set_edition(edition, ...)
    if presenting == 0 and not loading[self] and edition_requested(edition)
        and HNDS.dark_humor_active() and not display_card(self) then
        edition = 'e_negative'
    end
    return set_edition_ref(self, edition, ...)
end

local load_ref = Card.load
function Card:load(...)
    local previous = loading[self]
    loading[self] = true
    local results = HNDS.pack(pcall(load_ref, self, ...))
    loading[self] = previous
    if not results[1] then error(results[2], 0) end
    return unpack_values(results, 2, results.n)
end

local add_to_deck_ref = Card.add_to_deck
function Card:add_to_deck(from_debuff, ...)
    local edition = self.edition
    local negative = edition == 'e_negative' or type(edition) == 'table'
        and (edition.negative or edition.type == 'negative' or edition.key == 'e_negative')
    if presenting == 0 and not from_debuff and not self.added_to_deck and not loading[self]
        and not negative and edition_requested(edition) and HNDS.dark_humor_active() then
        self:set_edition('e_negative', true, true)
    end
    return add_to_deck_ref(self, from_debuff, ...)
end

local create_card_ref = SMODS.create_card
function SMODS.create_card(args, ...)
    local previous = creating_args
    creating_args = args
    local results = HNDS.pack(pcall(create_card_ref, args, ...))
    creating_args = previous
    if not results[1] then error(results[2], 0) end
    return unpack_values(results, 2, results.n)
end

local function preserve_display_editions(builder)
    return function(...)
        local previous = presenting
        presenting = presenting + 1
        local results = HNDS.pack(pcall(builder, ...))
        presenting = previous
        if not results[1] then error(results[2], 0) end
        return unpack_values(results, 2, results.n)
    end
end

if G and G.UIDEF and type(G.UIDEF.view_deck) == 'function' then
    G.UIDEF.view_deck = preserve_display_editions(G.UIDEF.view_deck)
end
if type(SMODS.card_collection_UIBox) == 'function' then
    SMODS.card_collection_UIBox = preserve_display_editions(SMODS.card_collection_UIBox)
end
