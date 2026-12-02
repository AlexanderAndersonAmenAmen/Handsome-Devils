local function target_nonplaying_card(context)
    return context and (context.card or context.other_card)
end

local function is_joker_card(card)
    local center = card and card.config and card.config.center
    return center and center.set == "Joker"
end

function HNDS.formosana_is_protected(card)
    local center = card and card.config and card.config.center
    return center and center.key == "j_hnds_formosana"
end

SMODS.Joker({
    unlock_condition = { type = 'hnds_joker_unlock', key = 'formosana' },
    locked_loc_vars = function(self)
        return HNDS.joker_locked_loc_vars('formosana')
    end,
    check_for_unlock = function(self, args)
        return HNDS.joker_unlock_condition_met('formosana', args)
    end,
    key = "formosana",
    atlas = "Jokers",
    pos = { x = 0, y = 9 },
    rarity = 2,
    cost = 6,
    unlocked = false,
    discovered = false,
    blueprint_compat = true,
    eternal_compat = true,
    perishable_compat = true,
    config = { extra = { gain = 1, xmult = 1 } },
    loc_vars = function(self, info_queue, card)
        local extra = card and card.ability and card.ability.extra or self.config.extra
        return { vars = { extra.gain, extra.xmult } }
    end,
    calculate = function(self, card, context)
        if context.joker_type_destroyed then
            local target = target_nonplaying_card(context)
            if target and target.hnds_stressed_fading then return end
            local from_sell = context.trigger and context.trigger.from_sell
            if target == card and not from_sell and not context.blueprint then
                return { no_destroy = true }
            end
            if not context.blueprint and not from_sell and target ~= card and is_joker_card(target) then
                local protected = HNDS.formosana_is_protected(target)
                    or target.ability and target.ability.eternal
                if not protected then
                    card.ability.extra.xmult = card.ability.extra.xmult + card.ability.extra.gain
                    return { message = localize('k_hnds_quote_formosana'), colour = G.C.MULT }
                end
            end
        end
        if context.joker_main and card.ability.extra.xmult > 1 then return { xmult = card.ability.extra.xmult } end
    end,
    attributes = { "xmult", "destroy_card", "scaling" },
})
