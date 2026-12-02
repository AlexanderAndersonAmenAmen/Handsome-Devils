local drawing = setmetatable({}, {__mode = 'k'})

local function jokestone_candidates(deck)
    local cards = {}
    for _, candidate in ipairs(deck.cards or {}) do
        if candidate.area == deck and candidate.ability and candidate.ability.set == 'Enhanced'
            and not drawing[candidate] and not candidate.ability.hnds_drawing
            and not (candidate.removed or candidate.REMOVED or candidate.destroyed or candidate.getting_sliced) then
            cards[#cards + 1] = candidate
        end
    end
    return cards
end

local function jokestone_draw(self, card, context)
    if not (G and G.E_MANAGER and G.deck and G.deck.cards and G.hand) then return end
    local game, deck, hand = G.GAME, G.deck, G.hand
    local candidates = jokestone_candidates(deck)
    local count = math.max(0, math.floor(tonumber(card.ability.extra.draw) or 0))
    count = math.min(count, #candidates)
    if count == 0 then return end
    local cards = {}
    for i = 1, count do cards[i] = candidates[i]; drawing[cards[i]] = true end
    local ticket = HNDS.defer_joker_retrigger(card, context)
    local forced = context and context.forcetrigger
    local function finish(success)
        for _, selected in ipairs(cards) do drawing[selected] = nil end
        HNDS.finish_joker_retrigger(ticket, success)
    end
    G.E_MANAGER:add_event(Event({
        trigger = 'before',
        func = function()
            if G.GAME ~= game or G.deck ~= deck or G.hand ~= hand
                or card.removed or card.REMOVED or card.getting_sliced then
                finish(false)
                return true
            end
            local attempted = {}
            for _, selected in ipairs(cards) do
                if selected.area == deck and not (selected.removed or selected.REMOVED
                    or selected.destroyed or selected.getting_sliced) then
                    attempted[#attempted + 1] = selected
                    draw_card(deck, hand, nil, 'up', true, selected)
                end
            end
            if #attempted > 0 then
                if hnds_config.enableCustomSounds then play_sound('hnds_jokestone', 1, 0.45) end
                card_eval_status_text(context.blueprint_card or card, 'extra', nil, nil, nil,
                    {message = localize('k_hnds_goldfish'), colour = G.C.PURPLE, instant = true})
            end
            G.E_MANAGER:add_event(Event({trigger = 'before', delay = 0.1, func = function()
                local success = false
                if G.GAME == game and G.hand == hand then
                    for _, selected in ipairs(attempted) do
                        if selected.area == hand then success = true; break end
                    end
                end
                finish(success)
                if success and not forced and type(save_run) == 'function' then save_run() end
                return true
            end}))
            return true
        end,
    }))
    local per_draw = math.max(1, tonumber(card.ability.extra.draw) or 1)
    return {hnds_retrigger_limit = math.ceil((#candidates - count) / per_draw)}
end

SMODS.Joker({
	key = "jokestone",
	atlas = "Jokers",
	pos = { x = 6, y = 1 },
	rarity = 1,
	cost = 5,
	unlocked = false,
	discovered = false,
	blueprint_compat = true,
	demicoloncompat = true,
	eternal_compat = true,
	perishable_compat = true,
	config = { extra = {
		draw = 3,
	} },
	unlock_condition = { type = 'hand_contents', extra = 3 },
	loc_vars = function(self, info_queue, card)
		return { vars = { card.ability.extra.draw } }
	end,
	check_for_unlock = function(self, args)
		if args.type == 'hand_contents' and args.cards then
			local seen = {}
			local count = 0
			for _, v in ipairs(args.cards) do
				if v and v.ability and v.ability.set == "Enhanced" then
					local key = v.ability.name or v.ability.effect
					if key and not seen[key] then
						seen[key] = true
						count = count + 1
						if count >= self.unlock_condition.extra then
							return true
						end
					end
				end
			end
		end
	end,
	calculate = function(self, card, context)
        if not SMODS.no_resolve and (context.first_hand_drawn or context.forcetrigger)
            and G and G.deck and G.deck.cards and #G.deck.cards > 0 then
            return jokestone_draw(self, card, context)
        end
	end,
	attributes = { "enhancements" }
})
