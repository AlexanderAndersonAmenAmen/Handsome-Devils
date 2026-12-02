local soul_rewards = setmetatable({}, {__mode = 'k'})

local function pennywise_souls(card, context, records, repeated)
    if #records == 0 then return end
    local game, area = G.GAME, G.jokers
    local source = context.blueprint_card or card
    local ticket = HNDS.defer_joker_retrigger(card, context)
    local remaining, created = #records, 0
    for _, record in ipairs(records) do
        G.E_MANAGER:add_event(Event({func = function()
            if G.GAME == game and G.jokers == area and source.area == area
                and not (source.removed or source.REMOVED or source.getting_sliced)
                and not (card.removed or card.REMOVED or card.getting_sliced) then
                local soul
                if repeated then
                    local original = record.card
                    if original and original.area == area and HNDS.can_copy_joker(original)
                        and not (original.removed or original.REMOVED or original.getting_sliced or original.destroyed) then
                        soul = copy_card(original)
                        if soul then
                            soul:add_to_deck()
                            area:emplace(soul)
                            if soul.start_materialize then soul:start_materialize() end
                        end
                    end
                else
                    soul = SMODS.add_card(record.args)
                    record.card = soul
                end
                if soul then
                    soul.ability = soul.ability or {}
                    if soul.add_sticker then soul:add_sticker('hnds_soul', true)
                    else soul.ability.hnds_soul = true; soul.sell_cost = 0 end
                    soul.ability.hnds_soul_owner = card.sort_id
                    created = created + 1
                end
            end
            remaining = remaining - 1
            if remaining == 0 then HNDS.finish_joker_retrigger(ticket, created > 0) end
            return true
        end}))
    end
    return {}
end

SMODS.Joker {
    key = "pennywise",
    unlocked = false,
    unlock_condition = { type = "", extra = "", hidden = true },
    locked_loc_vars = function(self)
        return { not_hidden = true, vars = {} }
    end,
    discovered = false,
    blueprint_compat = true,
    demicoloncompat = true,
    rarity = 4,
    cost = 20,
    atlas = "Jokers",
    pos = { x = 5, y = 2 },
    soul_pos = { x = 0, y = 3 },
    loc_vars = function(self, info_queue, card)

        info_queue[#info_queue + 1] = { set = "Other", key = "hnds_soul", vars = {} }

        if G and G.P_CENTERS and G.P_CENTERS.e_negative then
            info_queue[#info_queue + 1] = G.P_CENTERS.e_negative
        end
        return { vars = {} }
    end,
    remove_from_deck = function(self, card, from_debuff)
        if from_debuff or not (G and G.jokers and G.jokers.cards) then return end
        local souls = {}
        for _, joker in ipairs(G.jokers.cards) do
            if joker ~= card and joker.ability and joker.ability.hnds_soul then
                souls[#souls + 1] = joker
            end
        end
        if #souls == 0 then return end
        local game = G.GAME
        G.E_MANAGER:add_event(Event({
            trigger = 'after',
            delay = 0.05,
            func = function()
                if G.GAME ~= game then return true end
                local targets = {}
                for _, soul in ipairs(souls) do
                    if soul.area == G.jokers and not (soul.removed or soul.REMOVED or soul.getting_sliced or soul.destroyed) then
                        targets[#targets + 1] = soul
                    end
                end
                if #targets > 0 then SMODS.destroy_cards(targets, {immediate = true}) end
                return true
            end,
        }))
    end,
    calculate = function(self, card, context)
        if SMODS.no_resolve then return end
        local source = context.blueprint_card or card
        if context.retrigger_joker then
            local batch = soul_rewards[context]
            local records = batch and batch[source]
            if records then return pennywise_souls(card, context, records, true) end
            return
        end
        local pvp_reward = context.hnds_pvp_soul_reward
        if pvp_reward and (G.GAME.hnds_mp_result ~= 'win' or pvp_reward.hands > 1) then return end
        if pvp_reward or (context.end_of_round and context.beat_boss and context.main_eval
            and not context.game_over and G.GAME.current_round.hands_played == 1)
            or (context.forcetrigger and G.GAME.blind) then
            if not pvp_reward and HNDS.mp_is_pvp and HNDS.mp_is_pvp() then return end
            local souls = pvp_reward and {HNDS.pvp_soul_reward(pvp_reward,
                'hnds_pennywise_pvp_' .. tostring(card.sort_id or 0))}
                or HNDS.get_blind_souls(G.GAME.blind, 'hnds_pennywise') or {}
            local records = {}
            for i, soul_args in ipairs(souls) do
                local args = {}
                for key, value in pairs(soul_args) do args[key] = value end
                args.edition = 'e_negative'
                args.key_append = 'hnds_pennywise_card_' .. tostring(i)
                args.set = 'Joker'
                records[#records + 1] = {args = args}
            end
            local batch = soul_rewards[context] or {}
            soul_rewards[context] = batch
            batch[source] = records
            return pennywise_souls(card, context, records, false)
        end
    end,
    attributes = { "joker", "generation", }
}

SMODS.Sticker {
    key = "hnds_soul",
    badge_colour = G.C.RARITY[4],
    atlas = "Stickers",
    pos = { x = 1, y = 1 },
    rate = 0,
    sets = { Joker = true },
    should_apply = function(self, card, center, area, bypass_roll)
        local ability = card and card.ability or {}
        if ability.eternal or ability.hnds_cursed then return false end
        return SMODS.Sticker.should_apply(self, card, center, area, bypass_roll)
    end,
    loc_vars = function(self, info_queue, card)
        return { vars = {} }
    end,
    apply = function(self, card, val)
        card.ability[self.key] = val
        if val then card.sell_cost = 0 end
    end,
}
