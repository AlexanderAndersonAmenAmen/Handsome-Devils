SMODS.Voucher({
	key = "tag_hunter",
	atlas = "Vouchers",
	pos = { x = 3, y = 0 },
	discovered = false,
	requires = {},
	calculate = function(self, card, context)
		if context.end_of_round and context.main_eval and (not HNDS.mp_boss_reward_allowed or HNDS.mp_boss_reward_allowed()) and G.GAME.blind.boss then
			HNDS.add_polled_tag("tag_hunter_hnds", nil, {

				"tag_top_up",
				"tag_juggle",
				not HNDS.vanilla_tweak_enabled('tag_boss') and "tag_boss" or nil,
			})
		end
	end,
})
