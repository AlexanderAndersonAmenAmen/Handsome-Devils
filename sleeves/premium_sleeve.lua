CardSleeves.Sleeve({
    key = "premium_sleeve",
    atlas = "hnds_sleeves",
    pos = {x = 0, y = 0},
    unlocked = false,
    unlock_condition = {deck = "b_hnds_premium_deck", stake = "stake_green"},
    loc_vars = function(self)
        return HNDS.sleeve_loc(self, "b_hnds_premium_deck", {
            localize { type = 'name_text', key = 'v_hnds_premium', set = 'Voucher' },
            localize { type = 'name_text', key = 'v_hnds_top_shelf', set = 'Voucher' },
            0.5
        })
    end,
    apply = function(self)

        HNDS.grant_vouchers({'v_hnds_premium', 'v_hnds_top_shelf'})

        if self.get_current_deck_key() == "b_hnds_premium_deck" then
            G.GAME.modifiers.premium_sleeve_active = true
            G.GAME.common_mod = (G.GAME.common_mod or 1) * 0.5
        end
    end,
    calculate = function(self, sleeve, context)
        if context.joker_main and G.GAME.modifiers.premium_sleeve_active then
            return {
                dollars = G.GAME.round_resets.ante
            }
        end
    end,
})
