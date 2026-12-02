
SMODS.Tag {
    -- Keep the saved tag key; this is now the Chaos Tag.
    key = "extinction_tag",
    atlas = "HDtags",
    pos = { x = 4, y = 0 },
    discovered = false,
    config = { type = 'new_blind_choice', pack_key = 'p_hnds_magic_3', hnds_opens_booster = true },
    loc_vars = function(self, info_queue, tag)
        info_queue[#info_queue + 1] = G.P_CENTERS.p_hnds_magic_3
    end,
    apply = function(self, tag, context)
        if context.type == 'new_blind_choice' and not tag.triggered then
            local center = G.P_CENTERS.p_hnds_magic_3
            if not center then return end
            local lock = tag.ID
            G.CONTROLLER.locks[lock] = true
            tag.triggered = true
            tag:yep('+', G.C.PURPLE, function()
                local booster = Card(G.play.T.x + G.play.T.w/2 - G.CARD_W*1.27/2,
                    G.play.T.y + G.play.T.h/2 - G.CARD_H*1.27/2,
                    G.CARD_W*1.27, G.CARD_H*1.27, G.P_CARDS.empty, center,
                    {bypass_discovery_center = true, bypass_discovery_ui = true})
                booster.cost = 0
                booster.from_tag = true
                G.FUNCS.use_card({config = {ref_table = booster}})
                booster:start_materialize()
                G.CONTROLLER.locks[lock] = nil
                return true
            end)
            return true
        end
    end,
}
