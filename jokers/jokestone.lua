local function draw_enhanced(c)
    return c and (c.ability.set == 'Enhanced' or next(SMODS.get_enhancements(c)) ~= nil
        or (HNDS.is_jevil and HNDS.is_jevil(c))
        or (HNDS.wild_order_matches and HNDS.wild_order_matches(c)))
end

-- Move only enough enhanced cards for the opener. Bound cards use the
-- existing priority pass, and the remaining deck keeps its shuffled order.
function HNDS.prioritize_enhanced(deck)
    if not next(SMODS.find_card('j_hnds_jokestone')) then return end
    local slots = G.hand.config.card_limit - #G.hand.cards
    for _, c in ipairs(deck) do
        if HNDS.is_bound_card(c) then slots = slots - 1 end
    end
    slots = math.min(slots, 3)
    local top = {}
    for i = #deck, 1, -1 do
        if slots <= 0 then break end
        if not HNDS.is_bound_card(deck[i]) and draw_enhanced(deck[i]) then
            top[#top+1] = table.remove(deck, i)
            slots = slots - 1
        end
    end
    for i = #top, 1, -1 do deck[#deck+1] = top[i] end
end

SMODS.Joker({
	key = "jokestone",
	atlas = "Jokers",
	pos = { x = 6, y = 1 },
	rarity = 1,
	cost = 5,
	unlocked = false,
	discovered = false,
	blueprint_compat = false,
	eternal_compat = true,
	perishable_compat = true,
	unlock_condition = { type = 'hand_contents', extra = 3 },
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
    attributes = {'enhancement', 'passive'}
})
