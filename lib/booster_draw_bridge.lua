HNDS = HNDS or {}

function HNDS.progress_drawn_cards(context)
    if type(context) ~= 'table' then return nil end
    if type(context.hand_drawn) == 'table' then return context.hand_drawn end
    if type(context.other_drawn) ~= 'table' then return nil end
    local game = G and G.GAME
    if not game then return nil end
    if game.PACK_INTERRUPT then return context.other_drawn end
    local states = G.STATES or {}
    for _, name in ipairs({'TAROT_PACK', 'SPECTRAL_PACK', 'STANDARD_PACK',
        'PLANET_PACK', 'BUFFOON_PACK', 'SMODS_BOOSTER_OPENED'}) do
        if states[name] ~= nil and G.STATE == states[name] then return context.other_drawn end
    end
    return nil
end

local pack_sessions = setmetatable({}, { __mode = 'k' })

local function is_booster_playing_card(card)
    if not card or card.removed or card.REMOVED then return false end

    if card.playing_card then return true end
    return card.base and card.base.suit and type(card.get_id) == 'function'
        and type(card.is_suit) == 'function'
end

local function flush_booster_draws(area, game)
    local session = pack_sessions[area]
    if not session or session.game ~= game then return true end
    session.scheduled = false
    local batch = session.pending
    session.pending = {}
    if not (G and G.GAME == game and G.pack_cards == area
        and SMODS and type(SMODS.calculate_context) == 'function') then
        return true
    end
    local drawn = {}
    for _, card in ipairs(batch) do
        if card and card.area == area and is_booster_playing_card(card) then
            drawn[#drawn + 1] = card
        end
    end
    if #drawn > 0 then
        SMODS.calculate_context({
            hand_drawn = drawn,
            hnds_booster_pack_drawn = true,
            hnds_booster_drawn_cards = drawn,
            cardarea = G.jokers,
        })
    end
    return true
end

function HNDS.note_booster_playing_card(card, area)
    if not (G and G.GAME and area and area == G.pack_cards
        and card and card.area == area and is_booster_playing_card(card)) then
        return
    end
    local session = pack_sessions[area]
    if not session or session.game ~= G.GAME then
        session = { game = G.GAME, seen = setmetatable({}, { __mode = 'k' }), pending = {}, scheduled = false }
        pack_sessions[area] = session
    end
    if session.seen[card] then return end
    session.seen[card] = true
    session.pending[#session.pending + 1] = card
    if session.scheduled then return end
    session.scheduled = true

    local game = G.GAME
    if G.E_MANAGER and Event then
        G.E_MANAGER:add_event(Event({
            trigger = 'after', delay = 0, blockable = false, blocking = false,
            func = function() return flush_booster_draws(area, game) end,
        }))
    else
        flush_booster_draws(area, game)
    end
end

function HNDS.install_booster_draw_bridge()
    if not (CardArea and type(CardArea.emplace) == 'function') then return false end
    if CardArea._hnds_booster_draw_bridge then return true end
    CardArea._hnds_booster_draw_bridge = true
    local emplace_ref = CardArea.emplace
    function CardArea:emplace(card, ...)
        local results = HNDS.pack(emplace_ref(self, card, ...))
        if G and self == G.pack_cards and HNDS.note_booster_playing_card then
            HNDS.note_booster_playing_card(card, self)
        end
        return ((table and table.unpack) or unpack)(results, 1, results.n)
    end
    return true
end

HNDS.install_booster_draw_bridge()
