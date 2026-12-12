local function stones_at(cards, i)
    local sources = {}
    for j = i-1, i+1, 2 do
        local c = cards[j]
        if c and not c.debuff and not c.removed and not c.REMOVED
            and SMODS.has_enhancement(c, 'm_stone') then
            sources[#sources+1] = c
        end
    end
    return sources
end

local function adjacent(cards, target)
    for i, c in ipairs(cards or {}) do
        if c == target then return stones_at(cards, i) end
    end
    return {}
end

-- Standard scoring already displays the returned repetition message.
-- Seal callbacks outside scoring need their own popup.
local function tremor(joker, sources, popup)
    if #sources == 0 or SMODS.no_resolve then return end
    local game = G.GAME
    local function pulse()
        if game ~= G.GAME then return true end
        for _, source in ipairs(sources) do
            if source.juice_up and not source.removed and not source.REMOVED then
                source:juice_up(0.55, 0.4)
            end
        end
        return true
    end
    if G.E_MANAGER and Event then
        G.E_MANAGER:add_event(Event({trigger = 'immediate', func = pulse}))
    else
        pulse()
    end
    if popup then
        card_eval_status_text(joker, 'extra', nil, nil, nil,
            {message = localize('k_hnds_seismic'), colour = G.C.CHIPS})
    end
end

-- Preserve the actual neighbors before played or discarded cards move.
local discarded, played = {}, {}
local function snapshot()
    local counts = setmetatable({}, {__mode = 'k'})
    local cards = G.hand and G.hand.cards or {}
    for i, c in ipairs(cards) do
        if c.seal == 'Purple' or c.seal == 'hnds_green' then
            counts[c] = stones_at(cards, i)
        end
    end
    return counts
end

function HNDS.snapshot_seismic_discard()
    discarded = snapshot()
end

local play = G.FUNCS.play_cards_from_highlighted
if play then
    G.FUNCS.play_cards_from_highlighted = function(...)
        played = snapshot()
        return play(...)
    end
end

local function discard_sources(c)
    return discarded[c] or adjacent(G.hand.cards, c)
end

-- Green and Black seals are processed outside the scoring repetition pass.
function HNDS.seal_repeats(c, action, cards)
    local jokers = SMODS.find_card('j_hnds_seismic_activity')
    if #jokers == 0 then return 0 end
    local sources
    if action == 'discard' then
        sources = discard_sources(c)
    elseif action == 'play' then
        sources = adjacent(cards, c)
        if played[c] and #played[c] >= #sources then sources = played[c] end
    else
        sources = adjacent(G.hand.cards, c)
    end
    for _, joker in ipairs(jokers) do tremor(joker, sources, true) end
    return #jokers * #sources
end

SMODS.Joker({
	key = "seismic_activity",
	atlas = "Jokers",
	pos = { x = 7, y = 0 },
	rarity = 2,
	cost = 4,
	unlocked = false,
	discovered = false,
	unlock_condition = { type = "hnds_joker_unlock", key = "seismic_activity" },
	locked_loc_vars = function(self)
	    return HNDS.joker_locked_loc_vars("seismic_activity")
	end,
	check_for_unlock = function(self, args)
	    return HNDS.joker_unlock_condition_met("seismic_activity", args)
	end,
	blueprint_compat = true,
	eternal_compat = true,
	perishable_compat = true,
    calculate = function(self, card, context)
        local area, other = context.cardarea, context.other_card
        if not other or other.debuff or SMODS.no_resolve or context.check then return end
        if context.discard and other.seal == 'Purple' then
            local sources = discard_sources(other)
            tremor(context.blueprint_card or card, sources, true)
            for i = 1, #sources do
                local effect = other:calculate_seal(context)
                if type(effect) == 'table' then SMODS.calculate_effect(effect, other) end
            end
        elseif context.repetition and (area == G.play or area == G.hand) then
            -- Includes Blue seals during end-of-round held-card evaluation.
            local cards = area == G.play and context.full_hand or area.cards
            local sources = adjacent(cards, other)
            if #sources > 0 then
                local owner = context.blueprint_card or card
                if area == G.hand then tremor(owner, sources, false) end
                return {message = localize('k_hnds_seismic'), repetitions = #sources,
                    card = owner, message_card = owner}
            end
        end
    end,
	in_pool = function(self, args)
		if HNDS.stone_joker_in_pool then return HNDS.stone_joker_in_pool(args) end
		return true
	end,
	attributes = { "enhancements", "retrigger" }
})
