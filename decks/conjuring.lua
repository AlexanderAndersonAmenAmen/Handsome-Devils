SMODS.Back({
    name = "Conjuring Deck",
    key = "conjuring",
    order = 18,
    unlocked = false,
    check_for_unlock = function(self, args)
        return HNDS.unlock_condition_met("conjuring", args)
    end,
    pos = { x = 0, y = 2 },
    atlas = "Extras",
    apply = function(self,card)
        HNDS.ban_non_magic_boosters()
        HNDS.enable_conjuring_replacements()
    end,
    pools = { RedeemableBacks = true }
})

local magic_diha_compat = {
    colour = G.C.FILTER,
    loc_key = "k_plus_q",
    create = function ()
        local pool = pseudorandom_element({"Joker", "Playing Card", "Consumeables"})
        local area
        if pool == "Consumeables" then area = G.consumeables end
        SMODS.add_card({
            set = pool,
            area = area,
            edition = "e_negative",
            key_append = "diha"
        })
    end
}


local magic_pack_positions = {
    { x = 4, y = 0 }, { x = 5, y = 0 },
    { x = 4, y = 1 }, { x = 5, y = 1 },
    { x = 4, y = 2 }, { x = 5, y = 2 },
}

for pack_index, pack_pos in ipairs(magic_pack_positions) do
    local chaos_pack = pack_index == 3
    SMODS.Booster {
        key = "magic_" .. pack_index,
        weight = HNDS.vanilla_spectral_pack_weight / (chaos_pack and 1 or (#magic_pack_positions - 1)),
        kind = chaos_pack and "hnds_chaos" or "hnds_magic",
        cost = chaos_pack and 6 or 8,
        atlas = "Extras",
        pos = chaos_pack and { x = 5, y = 3 } or pack_pos,
        config = chaos_pack and { extra = 4, choose = 1 } or { extra = 5, choose = 2 },
        draw_hand = true,
        group_key = chaos_pack and "k_hnds_chaos_pack" or "k_hnds_magic_pack",
        get_weight = function(self)
            if chaos_pack then
                local game = G and G.GAME
                local chaos_deck = game and game.modifiers and game.modifiers.hnds_abstract_deck
                if chaos_deck or hnds_config.enableChaosSuits then return self.weight * 2 end
            end
            return self.weight
        end,
        loc_vars = function (self, info_queue, card)
            local cfg = (card and card.ability) or self.config or {}
            local size, choose = cfg.extra, cfg.choose
            if chaos_pack then
                -- Match the live counts used when opening the pack, including
                -- Stuffed and other size/choice modifiers, without mutating it.
                local modifiers = G and G.GAME and G.GAME.modifiers or {}
                size = math.max(1, (size or self.config.extra) + (modifiers.booster_size_mod or 0))
                choose = math.min((choose or self.config.choose) + (modifiers.booster_choice_mod or 0), size)
            end
            return {
                vars = { size, choose },
                key = chaos_pack and 'p_hnds_chaos_pack' or self.key:sub(1, -3)
            }
        end,
        ease_background_colour = function (self)
            ease_colour(G.C.DYN_UI.MAIN, chaos_pack and G.C.PURPLE or G.C.DARK_EDITION)
            ease_background_colour({ new_colour = chaos_pack and G.C.PURPLE or G.C.FILTER, special_colour = G.C.BLACK, contrast = 2 })
        end,
        particles = function (self)
            G.booster_pack_sparkles = Particles(1, 1, 0, 0, {
                timer = 0.015,
                scale = 0.2,
                initialize = true,
                lifespan = 1,
                speed = 1.1,
                padding = -1,
                attach = G.ROOM_ATTACH,
                colours = { G.C.BLACK, G.C.RED, G.C.SECONDARY_SET.Joker, G.C.SECONDARY_SET.Planet, G.C.SECONDARY_SET.Tarot, G.C.SECONDARY_SET.Spectral },
                fill = true
            })
            G.booster_pack_sparkles.fade_alpha = 1
            G.booster_pack_sparkles:fade(1, 0)
        end,
        create_card = function (self, card, i)
            if chaos_pack then return HNDS.create_chaos_pack_tarot(card, i) end
            local pool = pseudorandom_element({"Joker", "Playing Card", "Consumeables"}, "hnds_magic_set")
            return {
                set = pool,
                area = G.pack_cards,
                skip_materialize = true,
                soulable = true,
                key_append = "hnds_magic_card",
                seal = pool == "Playing Card" and SMODS.poll_seal({ key = "magic_seal" }),
                edition = pool == "Playing Card" and HNDS.poll_non_vintage_edition({ key = "magic_edition" })
            }
        end,
        cry_digital_hallucinations = not chaos_pack and magic_diha_compat or nil,
        in_pool = function (self, args)
            local game = G and G.GAME
            if chaos_pack then
                local ante = game and game.round_resets and tonumber(game.round_resets.ante) or 0
                return ante >= 2 and (hnds_config.enableChaosPackSpawning
                    or (HNDS.is_abstract_run_active and HNDS.is_abstract_run_active())) or false
            end
            local hasConjuringDeck = game and game.selected_back
                and game.selected_back.effect and game.selected_back.effect.center
                and game.selected_back.effect.center.key == "b_hnds_conjuring"
            local hasConjuringSleeve = CardSleeves and game
                and game.selected_sleeve == "sleeve_hnds_conjuring_sleeve"
            local ante = game and game.round_resets and tonumber(game.round_resets.ante) or 0


            return hasConjuringDeck or hasConjuringSleeve
                or (hnds_config.enableMagicPackSpawning and ante >= 2)
        end
    }
end
