local localization = {
	descriptions = {
		Joker = {
            j_hanging_chad = {
                name = "Hanging Chad",
                text = {
                    "Retrigger {C:attention}first{} and",
                    "{C:attention}second{} played card",
                    "used in scoring {C:attention}#1#{}",
                    "additional time",
                },
            },
            j_hnds_dallas = {
				name = "Dallas",
				text = {
					"Gains {X:mult,C:white}X#1#{} Mult",
					"every {C:attention}#2#{} {C:inactive}[#4#]{} cards",
					"with {C:hearts}Heart{} suit drawn,",
					"reset Mult every round",
					"{C:inactive}(Currently {X:mult,C:white}X#3#{C:inactive} Mult)",
				},
			unlock = {
			    "Score a total",
			    "of {C:attention}1000{} cards",
			    "with {C:hearts}Heart{} suit",
				"{C:inactive}(#1#){}",
			},
			},
            j_hnds_wolf = {
			    name = "Wolf",
			    text = {
			    	"Gains {C:mult}+#1#{} Mult",
			    	"every {C:attention}#2#{} {C:inactive}[#4#]{} cards",
					"with {C:clubs}Club{} suit drawn",
			    	"{C:inactive}(Currently {C:mult}+#3#{C:inactive} Mult)",
			    },
			unlock = {
			    "Score a total",
			    "of {C:attention}1000{} {C:clubs}Club{} cards",
			    "with Club suit",
				"{C:inactive}(#1#){}",
			},
			},
            j_hnds_chains = {
			    name = "Chains",
			    text = {
			    	"Gains {C:chips}+#1#{} Chips",
			    	"every {C:attention}#2#{} {C:inactive}[#4#]{} cards",
					"with {C:spades}Spade{} suit drawn",
			    	"{C:inactive}(Currently {C:chips}+#3#{C:inactive} Chips)",
			    },
			unlock = {
			    "Score a total",
			    "of {C:attention}1000{} {C:spades}Spade{} cards",
			    "with Spade suit",
				"{C:inactive}(#1#){}",
			},
			},
            j_hnds_hoxton = {
			    name = "Hoxton",
			    text = {
			    	"Joker to the right",
			    	"gains {C:money}$#1#{} of {C:money}sell value{}",
			    	"every {C:attention}#2#{} {C:inactive}[#3#]{} cards with",
			    	"{C:diamonds}Diamond{} suit drawn",
			    },
			unlock = {
			    "Score a total",
			    "of {C:attention}1000{} {C:diamonds}Diamond{} cards",
			    "with Diamond suit",
				"{C:inactive}(#1#){}",
			},
			},
            j_hnds_jester_in_yellow = {
                unlock = {
                    "Draw {C:attention}20{} cards with",
                    "{C:diamonds}Diamond{} suit during",
                    "a single {C:attention}Blind{}",
                    "{C:inactive}(#1#/#2#){}",
                },
                name = "Jester in Yellow",
                text = {
                    "Retrigger {C:attention}first{} played card",
                    "used in scoring for every",
                    "{C:attention}#1#{} {C:inactive}[#2#]{} cards with {C:diamonds}Diamond{}",
                    "suit drawn this round",
                    "{C:inactive}({C:attention}#3#{} {C:inactive}extra retriggers)",
                },
            },
			j_hnds_head_of_medusa = {
				name = "Head of Medusa",
				text = {
					"Gains {X:mult,C:white}X#2#{} Mult for each",
					"held in hand {C:attention}face{} card ",
					"at end of round and",
					"turns them to {C:attention}Stone{}",
					"{C:inactive}(Currently {X:mult,C:white}X#1#{C:inactive} Mult)",
				},
				unlock = {
					"Have a at least {C:attention}10",
					"{C:attention}Stone Cards{}",
					"in your deck",
				},
			},
			j_hnds_angry_mob = {
				name = "Angry Mob",
				text = {
					"{X:mult,C:white}X#1#{} Mult",
					"Jokers don't",
					"appear in shop"
				},
				unlock = {
					"Don't buy Jokers",
					"{C:attention}10{} rounds in a row",
					"{C:inactive}(#1#)",
				},
			},
            j_hnds_pluck_of_the_draw = {
                unlock = {
                    "Discard {C:attention}15 Enhanced{}",
                    "cards in a single run",
                    "{C:inactive}(#1#/#2#){}",
                },
                name = "Pluck of the Draw",
                text = {
                    "Each discarded {C:attention}Enhanced{}",
                    "card, draws {C:attention}2{} extra cards",
                },
            },
            j_hnds_cup_of_joe = {
                unlock = {
                    "Skip both the {C:attention}Small{}",
                    "and {C:attention}Big Blind{}",
                    "in {C:attention}Ante 8{}",
                    "{C:inactive}(#1#/#2#){}",
                },
                name = "Cup of Joe",
                text = {
                    "Retrigger {C:attention}Joker{} to",
                    "the right and take",
                    "one sip of Coffee",
                    "{C:inactive}({C:attention}#1#{}{C:inactive}/#2# sips left)",
                },
            },
            j_hnds_sunny_side = {
                unlock = {
                    "Play {C:attention}5 face cards{}",
                    "in a single hand",
                },
                name = "Sunny Side",
                text = {
                    "{C:mult}+#1#{} Mult",
                    "Each played {C:attention}face card{}",
                    "steals {C:mult}+#2#{} Mult from this",
                    "Joker when scored",
                },
            },
            j_hnds_blueberries = {
                unlock = {
                    "Play {C:attention}5 High Card{} hands",
                    "in a single run",
                    "{C:inactive}(#1#/#2#){}",
                },
                name = "Blueberries",
                text = {
                    "If this is {C:attention}leftmost{}",
                    "Joker, add {C:chips}+#1#{} Chips",
                    "to played hand's score",
                    "and eat one Blueberry",
                    "{C:inactive}({C:attention}#2#{}{C:inactive}/#3# Blueberries left){}",
                },
            },
            j_hnds_loaded_die = {
                unlock = {
                    "Score {C:attention}7 sevens{}",
                    "in a single run",
                    "{C:inactive}(#1#/#2#){}",
                },
                name = "Loaded Die",
                text = {
                    "Each scoring {C:attention}7{}",
                    "increases all {C:attention}listed{}",
                    "{C:green}probabilities{} by {C:attention}1{}",
                    "for played hand",
                },
            },
            j_hnds_miner = {
                unlock = {
                    "Score {C:attention}3 Stone cards{}",
                    "in a single run",
                    "{C:inactive}(#1#/#2#){}",
                },
                name = "Miner",
                text = {
                    "Each played {C:attention}Stone card{}",
                    "gets destroyed and creates",
                    "a {C:attention}Joker{} with random {C:dark_edition}Edition{}",
                    "{C:inactive}(Must have room)",
                },
            },
            j_hnds_formosana = {
                unlock = {
                    "Defeat a {C:attention}Boss Blind{}",
                    "in {C:attention}Ante 4{} or higher",
                    "with only {C:attention}1 Joker{}",
                },
                name = "Formosana",
                text = {
                    "This Joker gains {X:mult,C:white}X#1#{} Mult",
                    "per {C:attention}Joker{} card destroyed",
                    "{C:inactive}(This can't be destroyed)",
                    "{C:inactive}(Currently {X:mult,C:white}X#2#{C:inactive} Mult)",
                },
            },
            j_hnds_wild_order = {
                unlock = {
                    "Have {C:attention}7 Wild cards{}",
                    "in your full deck",
                    "{C:inactive}(#1#/#2#){}",
                },
                name = "Wild Order",
                text = {
                    "Cards with {V:1}#1#{}",
                    "suit count as {C:attention}Wild{}",
                    "{s:0.8}Suit changes every round",
                },
            },
            j_hnds_supersuit = {
                unlock = {
                    "Play {C:attention}Flushes{} of",
                    "{C:attention}4 different suits{}",
                    "in a single run",
                    "{C:inactive}(#1#/#2#){}",
                },
                name = "Supersuit",
                text = {
                    "Retrigger all cards",
                    "with {V:1}#1#{} suit",
                    "{s:0.8}Suit changes every round",
                },
            },
            j_hnds_artistic_joker = {
                unlock = {
                    "Play a hand containing",
                    "{C:attention}4 different suits{}",
                },
                name = "Artistic Joker",
                text = {
                    "{C:green}#1# in #2#{} chance to",
                    "create a random {C:attention}Tag{}",
                    "if poker hand contains",
                    "{C:attention}4{} different suits",
                },
            },
            j_hnds_cursed_doll = {
                unlock = {
                    "Destroy {C:attention}13 playing cards{}",
                    "in a single run",
                    "{C:inactive}(#1#/#2#){}",
                },
                name = "Cursed Doll",
                text = {
                    "Destroy a random card",
                    "in hand when you use",
                    "a {C:attention}consumable card{}",
                },
            },
            j_hnds_joke_recycler = {
                unlock = {
                    "Sell {C:attention}5 Jokers{}",
                    "during active {C:attention}Blinds{}",
                    "in a single run",
                    "{C:inactive}(#1#/#2#){}",
                },
                name = "Joke Recycler",
                text = {
                    "When you sell a {C:attention}Joker{}",
                    "card while in {C:attention}Blind{}, gain",
                    "{C:attention}+1{} Hand and discard",
                },
            },
            j_hnds_laugh_preserver = {
                unlock = {
                    "Hold {C:attention}5 Enhanced{} cards",
                    "in hand at the same time",
                    "{C:inactive}(#1#/#2#){}",
                },
                name = "Laugh Preserver",
                text = {
                    "Each {C:attention}Enhanced{}",
                    "card held in hand",
                    "gives {C:attention}+1{} hand size",
                },
            },

			j_matador = {
				name = "Matador",
				text = {
                    'Gain {C:money}$#1#{} per hand',
                    'played vs {C:attention}Boss Blind{}',
				},
			},
			j_idol = {
				name = "The Idol",
				text = {
					"This Joker gains {X:mult,C:white}X#1#{}",
					"Mult when each played",
					"{C:attention}#2#{} of {V:1}#3#{} is scored",
					"{s:0.8}Card changes every round",
					"{C:inactive}(Currently {X:mult,C:white}X#4#{C:inactive} Mult)",
				},
			},
			j_superposition = {
				name = "Superposition",
				text = {
                    'Create a {C:tarot}Fool{} card',
                    'if poker hand contains',
                    'an {C:attention}Ace{} and a {C:attention}Straight{}',
                    '{C:inactive}(Must have room)',
				},
			},
			j_splash = {
                name = 'Splash',
                text = {
					'Played cards',
				    '{C:attention}always{} score'
				},
			},
			j_flower_pot = {
				name = "Flower Pot",
				text = {
                    '{X:mult,C:white}X1{} Mult for each unique',
                    '{C:attention}suit{} in played poker hand',
                    '{C:inactive}(Currently {X:mult,C:white}X#1#{C:inactive} Mult)',
				},
			},
			j_hnds_flower_pot_none = {
				name = "Flower Pot",
				text = {
                    '{X:mult,C:white}X1{} Mult for each unique',
                    '{C:attention}suit{} in played poker hand',
					"{C:inactive}(Currently none)",
				},
			},
			j_mail = {
				name = "Mail-In Rebate",
				text = {
                    'Earn {C:money}$#1#{} for each',
                    'discarded {C:attention}#2#{}, rank',
                    'changes every round',
				},
			},
			j_stone = {
				name = "Stone Joker",
				text = {
					"Gives {C:chips}+#1#{} Chips for",
					"each {C:attention}Stone Card{}",
					"in your full deck",
					"{C:inactive}(Currently {C:chips}+#2#{C:inactive} Chips)",
				},
			},
			j_greedy_joker = {
				name = "Greedy Joker",
				text = {
					"Played cards with",
					"{C:diamonds}Diamond{} suit give",
					"{C:mult}+#1#{} Mult when scored",
				},
			},
			j_lusty_joker = {
				name = "Lusty Joker",
				text = {
					"Played cards with",
					"{C:hearts}Heart{} suit give",
					"{C:mult}+#1#{} Mult when scored",
				},
			},
			j_wrathful_joker = {
				name = "Wrathful Joker",
				text = {
					"Played cards with",
					"{C:spades}Spade{} suit give",
					"{C:mult}+#1#{} Mult when scored",
				},
			},
			j_gluttenous_joker = {
				name = "Gluttonous Joker",
				text = {
					"Played cards with",
					"{C:clubs}Club{} suit give",
					"{C:mult}+#1#{} Mult when scored",
				},
			},
			j_throwback = {
				name = "Throwback",
				text = {
					"{X:mult,C:white}X#1#{} Mult for each",
					"{C:attention}Blind{} skipped this run",
					"{C:inactive}(Currently {X:mult,C:white}X#2#{C:inactive} Mult)",
				},
			},
			j_ring_master = {
				name = "Showman",
				text = {
                    '{C:attention}Joker{}, {C:tarot}Tarot{}, {C:planet}Planet{}',
                    'and {C:spectral}Spectral{} cards may',
                    'appear multiple times',
				},
			},
			j_hiker = {
				name = "Hiker",
				text = {
					'Every played {C:attention}card{}',
                    'permanently gains',
                    '{C:chips}+#1#{} Chips when scoring',
				},
			},
			j_hnds_color_of_madness = {
				name = "Color of Madness",
				text = {
					"Enhances {C:attention}first two{} scored",
					"cards into {C:attention}Wild Cards{} if",
					"poker hand contains",
					"{C:attention}4{} different suits",
				},
				unlock = {
					"Have a at least {C:attention}10",
					"{C:attention}Wild Cards{}",
					"in your deck",
				},
			},
			j_hnds_false_idol = {
				name = "False Idol",
				text = {
					"When you draw",
					"#1# {C:attention}#2#{}, gain {C:mult}+#3#{} Mult",
					"{s:0.8}Rank changes every round{}",
					"{C:inactive}(Currently {C:mult}+#4#{C:inactive} Mult)",
				},
				unlock = {
					"Destroy a total",
					"of {C:attention}50{} cards",
					"{C:inactive}(#1#){}",
				},
			},
			j_hnds_survey = {
			    unlock = {
			        "Draw {C:attention}20 face cards{}",
			        "in a single run",
			        "{C:inactive}(#1#/#2#){}",
			    },
				name = "Survey",
				text = {
					"When you draw a",
					"{C:attention}face{} card, gain {C:money}$1{}",
				},
			},
			j_hnds_deep_pockets = {
				name = "Deep Pockets",
				text = {
					"{C:attention}+#1#{} consumable slots",
					"Each card in your",
					"{C:attention}consumable area{}",
					"gives {C:mult}+#2#{} Mult",
				},
				unlock = {
					"Create {C:attention}5{} consumable",
					"cards in a single round",
				},
			},
			j_hnds_digital_circus = {
				name = "Digital Circus",
				text = {
					"Sell this card to create",
					"a random {V:1}#1#{} Joker",
					"with a random {C:dark_edition}Edition",
					"{s:0.8}Upgrades every {C:attention,s:0.8}#3#{} {s:0.8}rounds",
					"{C:inactive}(Currently {C:attention}#2#{C:inactive}/#3#)",
				},
				unlock = {
					"Have {C:attention}4{} Jokers",
					"with different",
					"rarities",
				},
			},
			j_hnds_pot_of_greed = {
				name = "Pot of Greed",
				text = {
					"When you use a",
					"{C:attention}consumable card{},",
					"draw {C:attention}#1#{} cards",
				},
				unlock = {
					"Draw your",
					"entire deck",
					"in one round",
				},
			},
			j_hnds_seismic_activity = {
				name = "Seismic Activity",
				text = {
					"Retrigger all",
					"{C:attention}Stone cards",
				},
				unlock = {
					"Score {C:attention}30 Stone",
					"{C:attention}cards{} in one run",
					"{C:inactive}(#1#)",
				},
			},
			j_hnds_stone_mask = {
			    name = "Stone Mask",
			    text = {
			        "{C:mult}+#1#{} Mult per unique",
			        "{C:attention}Enhancement{}, {C:attention}Seal{} or",
			        "{C:dark_edition}Edition{} in {C:attention}full deck{}",
			        "{C:inactive}(Currently {C:mult}+#2#{C:inactive} Mult)",
			    },
			    unlock = {
			        "Reach {X:mult,C:white}X5{} Mult",
			        "with {C:attention}Vampire{}",
			    },
			},
			j_hnds_jokestone = {
				name = "Jokestone",
				text = {
					"At the start of round,",
					"draw up to {C:attention}#1#{} Enhanced",
					"cards from your deck",
				},
				unlock = {
					"Play a hand with {C:attention}3{}",
					"different Enhancements",
				},
			},
			j_hnds_meme = {
				name = "Meme",
				text = {
					"This Joker gains",
					"{C:chips}+4{} Chips per unique",
					"{C:attention}suit{} in scored hand",
					"{C:inactive}(Currently {C:chips}+#1#{C:inactive} Chips)",
				},
				unlock = {
					"Play a {C:attention}poker",
					"{C:attention}hand{} with {C:attention}5{}",
					"{C:red}Debuffed{} cards",
				},
			},
			j_hnds_balloons = {
				name = "Balloons",
				text = {
					"If {C:attention}Blind{} is defeated in",
					"{C:attention}one hand{}, pop a Balloon",
					"to create a random {C:attention}Tag",
					"{C:inactive}({C:attention}#1#{C:inactive}/#2# Balloons left)",
				},
				unlock = {
					"Create a total",
					"of {C:attention}50 Tags{}",
					"{C:inactive}(#1#)",
				},
			},
			j_hnds_jokes_aside = {
				name = "Jokes Aside!",
				text = {
					"Gains {X:mult,C:white}X#2#{} Mult",
					"when you sell a {C:attention}Joker",
					"card while in {C:attention}Blind",
					"{C:inactive}(Currently {X:mult,C:white}X#1#{C:inactive} Mult)",
				},
				unlock = {
					"Sell a total of",
					"{C:attention}15{} Jokers in",
					"one run {C:inactive}(#1#)",
				},
			},
			j_hnds_ms_fortune = {
				name = "Ms. Fortune",
				text = {
					"{C:red}Cursed{}",
					"When obtained,",
					"gains {C:money}$#1#{} of base",
					"{C:attention}sell value{} this run",
				},
				unlock = {
					"Fail a {C:green}probability{}",
					"check {C:attention}100{} times",
					"{C:inactive}(#1#)",
				},
			},
			j_hnds_dark_humor = {
				name = "Dark Humor",
				text = {
					"When card obtains",
					"edition, it becomes",
					"{C:dark_edition}Negative{} instead",
				},
				unlock = {
					"Have a deck",
					"with {C:attention}25{} cards",
					"or less",
				},
			},
			j_hnds_clown_krusty = {
			    unlock = { "?????" },
				name = "Clown Krusty",
				text = {
					"{C:hnds_chaos_abilities}+9{} base card suits",
					"Convert scored cards",
					"to {V:1}#1#{} if played",
					"hand contains a {C:attention}Flush{}",
					"{s:0.8}Suit changes every round",
				}
			},
			j_hnds_energized = {
				name = "Energized",
				text = {
				    "{C:attention}Highest{} ranked",
				    "cards held in hand",
				    "count in scoring",
				},
				unlock = {
					"Destroy a total",
					"of {C:attention}100{} cards",
					"{C:inactive}(#1#)",
				},
			},
			j_hnds_joker_mld = {
			    unlock = {
			        "Use {C:spectral}Ankh{} {C:attention}2 times{}",
			        "in a single run",
			        "{C:inactive}(#1#/#2#){}",
			    },
				name = "Joker.mld",
				text = {
					"When you",
					"obtain a {C:attention}Joker{}",
					"{C:green}#1# in #2#{} chance to",
					"become its copy",
				},
			},
			j_hnds_fun_pilled = {
			    unlock = {
			        "Have {C:attention}3 Jokers{} with",
			        "{C:attention}different{} {C:dark_edition}Editions{}",
			        "at the same time",
			        "{C:inactive}(#1#/#2#){}",
			    },
				name = "Fun Pilled",
				text = {
					"After {C:attention}#2#{} rounds,",
					"sell this card to",
					"give adjacent Jokers",
					"random {C:dark_edition}Editions{}",
					"{C:inactive}(Currently #1#/#2#){}",
				},
			},
			j_dark_pact = {
			    unlock = {
			        "Play {C:attention}three 6s{} together",
			        "in {C:attention}3 different hands{}",
			        "during a single run",
			        "{C:inactive}(#1#/#2#){}",
			    },
				name = "Dark Pact",
				text = {
					"Create a {C:spectral}Spectral{} card",
					"that cannot be sold if",
					"played hand contains a",
					"{C:attention}Three of a Kind 6s{}",
				},
			},
			j_hnds_handicap_placard = {
			    unlock = {
			        "Win {C:attention}3 rounds{} with",
			        "a {C:attention}debuffed Joker{}",
			        "in a single run",
			        "{C:inactive}(#1#/#2#){}",
			    },
				name = "Handicap Placard",
				text = {
					"Debuffs Jokers to",
					"the right and gives",
					"{C:chips}+#1#{} Chips for each",
					"{C:inactive}(Currently {C:chips}+#2#{C:inactive} Chips){}",
				},
			},
			j_hnds_the_ancestor = {
				name = "The Ancestor",
				text = {
				    "Every shop has a",
				    "free {C:red}Cursed Pack{}",
				    "{C:green}#1# in #2#{} chance it",
				    "can't be skipped",
				},
				unlock = {
					"Discover every",
					"{C:spectral}Spectral{} card",
				},
			},
			j_hnds_pennywise = {
			    unlock = { "?????" },
				name = "Pennywise",
				text = {
					"If {C:attention}Boss Blind{} is defeated",
					"in {C:attention}one hand{}, gain its {C:legendary}Soul{}",
					"as a {C:dark_edition}Negative{} Joker"
				}
			},
			j_hnds_most_wanted = {
				name = "Most Wanted",
				text = {
					"{C:attention}#1#{}",
					"appears {C:attention}#2#X{} more often",
					"It becomes free when",
					"you sell this card"
				},
				unlock = {
					"Have {C:attention}5 Rare{}",
					"Jokers at the",
					"same time",
				},
			},
			j_hnds_the_clown_devil = {
				name = "The Clown Devil",
				text = {
					"When {C:attention}Blind{} is selected,",
					"eats all held {C:attention}consumables{}",
					"Create a random {C:attention}Tag{} for",
					"every {C:attention}2{} {C:inactive}[#1#]{} cards eaten",
				},
				unlock = {
					"Create a total",
					"of {C:attention}100 Tags{}",
					"{C:inactive}(#1#)",
				},
			},
			j_hnds_grim_jester = {
				name = "Grim Jester",
				text = {
					"When {C:attention}Blind{} is selected,",
					"your {C:attention}leftmost Joker{}",
					"becomes {C:attention}Stressed{}"
				},
				unlock = {
					"Make a total",
					"of {C:attention}10{} Jokers",
					"{C:dark_edition}Negative{} {C:inactive}(#1#)",
				},
			},
			j_hnds_conquest = {
				name = "Conquest",
				text = {
					"Gains {X:mult,C:white}X#1#{} Mult for each",
					"{C:attention}Boss Blind{} defeated this run",
					"{C:inactive}(Currently {X:mult,C:white}X#2#{C:inactive} Mult)",
				},
			unlock = {
				"Beat a total of",
				"{C:attention}50 Boss Blinds{}",
				"{C:inactive}(#1#){}",
			},
		},
			j_hnds_plague = {
				name = "Plague",
				text = {
					"{C:green}#1# in #2#{} chance for",
					"scored card to spread",
					"its {C:attention}Enhancement{} to the",
					"next scoring card",
				},
			unlock = {
				"Have {C:attention}10{} cards in",
				"your deck with the",
				"same {C:attention}Enhancement{}",
				"{C:inactive}(#1#){}",
			},
		},
			j_hnds_war = {
				name = "War",
				text = {
					"If {C:attention}first hand{} of",
					"round is a {C:attention}#1#{},",
					"destroy all scored cards",
					"and change poker hand",
				},
			unlock = {
				"Destroy a total",
				"of {C:attention}25{} cards",
				"{C:inactive}(#1#){}",
			},
		},
			j_hnds_famine = {
				name = "Famine",
				text = {
					"{X:mult,C:white}X#1#{} Mult",
					"Gives {X:mult,C:white}X#2#{} Mult",
					"less per card in",
					"played hand",
				},
			unlock = {
				"Win {C:attention}3{} rounds in a row",
				"while only playing",
				"a {C:attention}High Card{}",
				"{C:inactive}(#1#){}",
			},
		},
			j_hnds_death = {
				name = "Death",
				text = {
					"{C:attention}Rightmost{} card",
					"held in hand converts",
					"{C:attention}leftmost{} card into its",
					"copy at end of round",
				},
			unlock = {
				"Win a round with all",
				"held in hand cards",
				"being of the same",
				"{C:attention}Rank and Suit{}"
			},
		},
            j_hnds_spaghettified_joker = {
                name = "Spaghettified Joker",
                text = {
                    "Steals {C:attention}1{} level from final",
                    "{C:attention}poker hand{} of round to",
                    "gain its {C:chips}Chips{} and {C:mult}Mult{}",
                    "{C:inactive}(Currently {C:chips}+#1#{} {C:inactive}Chips, {C:mult}+#2#{} {C:inactive}Mult)",
                },
            unlock = {
                "Reach level {C:attention}25{} on",
                "any poker hand",
            },
            },
            j_hnds_ecg = {
                name = "ECG",
                text = {
                    "{C:mult}+#1#{} Mult if played hand",
                    "scores at least {C:attention}2{} {C:hearts}Heart{}",
                    "cards, otherwise, {C:mult}-#2#{} Mult",
                    "{C:inactive}(Currently {C:mult}#3#{} {C:inactive}Mult)",
                },

			unlock = {
				"Play {C:attention}10{} consecutive",
				"hands with a scoring",
				"{C:hearts}Heart{} card {C:inactive}(#1#){}",
			},
		},
            j_hnds_jevil = {
                name = "Jevil",
                text = {
                    "{C:spades}Spade{} and {C:clubs}Club{} cards",
                    "drawn to starting hand",
                    "count as {C:attention}Wild cards{}",
                },
            unlock = {
                "Play a hand of",
                "{C:attention}5 Wild{} cards with",
                "the same suit",
            },
            },
            j_hnds_headless_joker = {
                name = "Headless Joker",
                text = {
                    "When obtained, add",
                    "{C:attention}Jack of Lanterns{}",
                    "to your deck",
                },
            unlock = {
                "Destroy a total",
                "of {C:attention}30{} face cards",
                "{C:inactive}(#1#){}",
            },
            },

            j_hnds_water_slide = {
                name = "Water Slide",
                text = {
                    "{C:green}#1# in #2#{} chance",
                    "to gain {C:red}+#3#{} discard",
                    "this round when you",
                    "discard an {C:attention}8{}",
                },
			unlock = {
				"Discard a total",
				"of {C:attention}88 8s{}",
				"{C:inactive}(#1#){}",
			},
		},

			j_hnds_time_fcked_joker = {
				name = "Time Fc@!ked Joker",
				text = {
					"{C:green}#1# in #2#{} chance",
					"to replay {C:attention}Blind{}",
					"{C:inactive}(Once per Blind)",
					"{C:inactive,s:0.8}~Déjà vu?~",
				},
			unlock = {
			    "Restart run",
			    "{C:attention}10{} times",
			    "{C:inactive}(#1#){}",
			},
			},
			j_hnds_wait_what = {
				name = "Wait, what?",
				text = {
					"{X:mult,C:white}X#1#{} Mult?",
					"At end of round, {C:green}#2# in #3#{}",
					"chance to replace all your {C:attention}Jokers{}",
					"with new ones of the {C:attention}same rarity{}",
				},
				unlock = {
					"?????",
				},
			},
			j_hnds_excommunicado = {
				name = "Excommunicado",
				text = {
					"All {C:attention}Blinds{} are {C:attention}Boss Blinds{}",
					"When {C:attention}Boss Blind{} is defeated",
					"Create a {C:attention}Booster Pack Tag{}",

				},
				unlock = {
					"Beat a total of",
					"{C:attention}100 Boss Blinds{}",
					"{C:inactive}(#1#)",
				},
			},
			j_hnds_handsome_devil = {
				name = "Handsome Devil",
				text = {
					"Retrigger all",
					"cards with {C:dark_edition}Editions",
					"{C:inactive}(Except Handsome Devil)"
				},
				unlock = {
					"Have {C:attention}4{} Jokers",
					"with different",
					"{C:dark_edition}Editions{}",
				},
			},
			j_hnds_art_the_clown = {
			    unlock = { "?????" },
				name = "Art the Clown",
				text = {
					"Sell or skip this card",
					"to add a copy of it to the",
					"next {C:attention}Booster Pack{} you open",
					"Create #2# {C:dark_edition,E:1}#1#{} if sold",
				}
			},
			j_hnds_public_nuisance = {
				name = "Public Nuisance",
				text = {
					"Keep playing {C:blue}Hands{} after",
					"{C:attention}Blind{} score was met and",
					"gain {C:money}$#1#{} for each played"
				},
				unlock = {
					"Use all {C:blue}hands{}",
					"to defeat a",
					"{C:attention}Boss Blind{}",
				},
			},
			j_hnds_bad_time = {
			    unlock = {
			        "Defeat a {C:attention}Boss Blind{}",
			        "in {C:attention}one hand{} with",
			        "a scoring {C:attention}9{}",
			    },
				name = "Bad Time",
				text = {
					"Retrigger all {C:attention}9s{}",
					"After a scoring {C:attention}9{}",
					"defeats a {C:attention}Boss Blind{},",
					"add a {C:red}Red Seal{} to it",
				},
			},
			j_hnds_big_d = {
			    unlock = {
			        "Sell a {C:dark_edition}Negative{}",
			        "{C:attention}Joker{}",
			    },
				name = "Big D",
				text = {
					"When {C:attention}Blind{} is selected,",
					"steals {C:money}sell value{} and",
					"{C:dark_edition}Edition{} from {C:attention}Joker",
					"to the left",
				},
			},
			j_hnds_bizarre_joker = {
				name = "Bizarre Joker",
				text = {
					"When obtained,",
					"create a {C:red}Rare Joker{}",
					"Destroy it when you",
					"lose {C:attention}Bizarre Joker{}",
				},
				unlock = {
					"Have all cards",
					"in your deck be",
					"of the {C:attention}same suit{}",
				}
			},
			j_hnds_one_punchline_man = {
			    name = "One Punchline Man",
			    text = {
			        "After hand is played,",
			        "put {C:attention}first{} scored card",
			        "on top of your deck",
			    },
			    unlock = {
			        "Beat {C:attention}3{} Boss Blinds",
			        "in a row in {C:attention}one hand{}",
			    },
			},
			hnds_jigsaw_progress_empty = {
				name = "Played Poker Hands",
				text = {
					"Currently {C:attention}#1#{}",
					"{C:inactive}(#2#/#3# unique hands){}",
				},
			},
			hnds_jigsaw_progress_1 = {
				name = "Played Poker Hands",
				text = {
					"{C:attention}#1#{}",
					"{C:inactive}(#2#/#3# unique hands){}",
				},
			},
			hnds_jigsaw_progress_2 = {
				name = "Played Poker Hands",
				text = {
					"{C:attention}#1#{}",
					"{C:attention}#2#{}",
					"{C:inactive}(#3#/#4# unique hands){}",
				},
			},
			hnds_jigsaw_progress_3 = {
				name = "Played Poker Hands",
				text = {
					"{C:attention}#1#{}",
					"{C:attention}#2#{}",
					"{C:attention}#3#{}",
					"{C:inactive}(#4#/#5# unique hands){}",
				},
			},
			hnds_jigsaw_progress_4 = {
				name = "Played Poker Hands",
				text = {
					"{C:attention}#1#{}",
					"{C:attention}#2#{}",
					"{C:attention}#3#{}",
					"{C:attention}#4#{}",
					"{C:inactive}(#5#/#6# unique hands){}",
				},
			},
			hnds_jigsaw_progress_5 = {
				name = "Played Poker Hands",
				text = {
					"{C:attention}#1#{}",
					"{C:attention}#2#{}",
					"{C:attention}#3#{}",
					"{C:attention}#4#{}",
					"{C:attention}#5#{}",
					"{C:inactive}(#6#/#7# unique hands){}",
				},
			},
			hnds_jigsaw_progress_6 = {
				name = "Played Poker Hands",
				text = {
					"{C:attention}#1#{}",
					"{C:attention}#2#{}",
					"{C:attention}#3#{}",
					"{C:attention}#4#{}",
					"{C:attention}#5#{}",
					"{C:attention}#6#{}",
					"{C:inactive}(#7#/#8# unique hands){}",
				},
			},
			hnds_jigsaw_progress_7 = {
				name = "Played Poker Hands",
				text = {
					"{C:attention}#1#{}",
					"{C:attention}#2#{}",
					"{C:attention}#3#{}",
					"{C:attention}#4#{}",
					"{C:attention}#5#{}",
					"{C:attention}#6#{}",
					"{C:attention}#7#{}",
					"{C:inactive}(#8#/#9# unique hands){}",
				},
			},
			hnds_jigsaw_progress_8 = {
				name = "Played Poker Hands",
				text = {
					"{C:attention}#1#{}",
					"{C:attention}#2#{}",
					"{C:attention}#3#{}",
					"{C:attention}#4#{}",
					"{C:attention}#5#{}",
					"{C:attention}#6#{}",
					"{C:attention}#7#{}",
					"{C:attention}#8#{}",
					"{C:inactive}(#9#/#10# unique hands){}",
				},
			},
			j_hnds_dynamic_duos = {
				name = "Dynamic Duos",
				text = {
					"If played hand is a",
					"{C:attention}Two Pair{} of {C:attention}odd{} and {C:attention}even{}",
					"rank cards, retrigger them",
					"{C:inactive}(ex: 6, 6, 9, 9)"
				},
				unlock = {
					"Play a {C:attention}Two Pair{}",
					"of {C:attention}even{} and {C:attention}odd{}",
					"{C:attention}rank{} cards",
				},
			},
			j_hnds_imposter = {
				name = "Imposter",
				text = {
					"{C:attention}Face{} cards",
					"count as any rank",
					"for Joker effects",
				},
				unlock = {
					"Win {C:attention}3{} rounds",
					"in a row with a",
					"Joker that didn't",
					"trigger once",
				},
			},
			j_hnds_contagion = {
				name = "Contagion",
				text = {
					"{C:attention}Consumable cards{} allow",
					"to select {C:attention}1{} extra card",
				},
				unlock = {
					"Have a deck full",
					"of {C:attention}Enhanced{} cards",
				},
			},
			j_hnds_last_laugh = {
				name = "Last Laugh",
				text = {
					"Sell this card to draw {C:attention}#1#{}",
					"#3# from your deck, then",
					"destroy all cards in hand",
					"{s:0.8}Upgrades at end of round",
				},
				unlock = {
					"Destroy a total",
					"of {C:attention}150{} cards",
					"{C:inactive}(#1#){}",
				},
			},
			j_hnds_fregoli = {
				name = "Fregoli",
				text = {
					"Copies the ability of the",
					"last {C:attention}Joker{} you bought",
				},
				unlock = {
					"Buy the same",
					"Joker {C:attention}3{} times",
					"in one run",
				},
			},
			j_hnds_walking_joke = {
				name = "Walking Joke",
				text = {
					"Retrigger adjacent",
					"{C:blue}Common{} Jokers and",
					"{C:attention}Bizarre Joker{}",
				},
				unlock = {
					"Own only {C:blue}Common{}",
					"Jokers during a run",
				}
			},
			j_hnds_demented_joker = {
				name = "Demented Joker",
				text = {
					"After you play your {C:attention}first{}",
					"hand of round, randomize",
					"{C:attention}properties{} of scored cards",
					"{C:inactive}(ex: Ranks, Suits, Seals, etc.)",
				},
				unlock = {
					"Change {C:attention}Ranks{} or",
					"{C:attention}Suits{} of {C:attention}100{} cards",
					"{C:inactive}(#1#){}",
				},
			},
			j_hnds_superstition = {
			    unlock = {
			        "Play every rank",
			        "from {C:attention}2{} through {C:attention}Ace{}",
			        "during a single {C:attention}Blind{}",
			        "{C:inactive}(#1#/#2#){}",
			    },
				name = "Superstition",
				text = {
					"{C:attention}6s{} count as {C:attention}Wild{}",
					"{C:attention}7s{} count as {C:attention}Lucky{}",
					"{C:attention}8s{} retrigger cards",
					"adjacent to them",
				},
			},
			j_hnds_fun_police = {
			    unlock = {
			        "Have {C:attention}8 Jokers{}",
			        "at the same time",
			        "{C:inactive}(#1#/#2#){}",
			    },
				name = "Fun Police",
				text = {
				    "{C:attention}+#1#{} Debuffed Joker slots",
				    "Destroy Jokers in them",
				    "when you lose this",
				    "{C:inactive}(Can't be debuffed){}",
				},
			},
			j_billy = {
			    unlock = { "?????" },
				name = "Billy",
				text = {
					"Jokers may appear",
					"as {C:attention}puzzle pieces{} in shop",
					"Remove this card after",
					"you complete a {C:attention}puzzle{}",
				}
			},
			j_hnds_arthur = {
			    unlock = { "?????" },
				name = "Arthur",
				text = {
					"Every {C:attention}#2#{} {C:inactive}[#3#]{} {V:1}#1#{} cards",
					"you draw, store a joke {C:inactive}({C:attention}#4#{}{C:inactive}){}",
					"Spends each to retrigger",
					"{C:attention}Joker{} to the left",
					"{s:0.8}Suit changes every round",
				},
			},
			j_hnds_creepy_joker = {
				name = "Creepy Joker",
				text = {
					"{C:green}#1# in #2#{} chance to steal",
					"face from a {C:attention}face card{}",
					"when it gets flipped",
				},
				unlock = {
					"Have {C:attention}3{} copies of",
					"the same Joker",
				},
			},

			j_hnds_jack_in_the_box = {
				name = "Jack-in-the-Box",
				text = {
					"Every other round",
					"gains an ability of a",
					"random {C:red}Rare Joker{}",
					"{C:inactive}(Currently {C:attention}#1#{C:inactive}){}",
				},
			unlock = {
			    "Win a run with",
			    "{C:attention}5{} {C:red}Rare Jokers{}",
			},
			},
			j_hnds_trinity = {
				name = "Trinity",
				text = {
					"If played hand contains",
					"a {C:attention}Three of a Kind{}, every",
					"card permanently gains",
					"{C:mult}+#1#{} Mult when scoring",
				},
			unlock = {
				"Play a {C:attention}Three of a Kind{}",
				"hand that contains {C:attention}3{}",
				"{C:attention}enhanced Aces{}",
			},
		},
			j_jodiac = {
				name = "Jodiac",
				text = {
					"After playing {C:attention}#2#{} unique",
					"poker hands, sell this",
					"card to upgrade every",
					"{C:attention}poker hand{} by {C:attention}#3#{} levels",
					"{C:inactive}(Currently {C:attention}#1#{C:inactive}/#2#){}",
				},
			unlock = {
			    "Score a card of",
			    "each {C:attention}rank{} during",
			    "the same Ante",
			},
			},
},
		Back = {
			b_hnds_chaos = {
				name = "Chaos Deck",
				text = {
					"Start the run with",
					"{C:attention}9{} extra suits, each",
					"has {C:hnds_chaos_abilities}unique abilities{}",
					"{C:attention}4{} cards per suit",
				},
				unlock = {
					"Unlock everything else",
					"in Handsome Devils!",
				},
			},
			b_hnds_premium_deck = {
				name = "Premium Deck",
				text = {
					"Start run with",
					"{C:green,T:v_hnds_premium}Premium{} and {C:red,T:v_hnds_top_shelf}Top Shelf{}",
					"Jokers cost extra {C:money}${}",
					"equal to your {C:attention}Ante{}",
				},
				unlock = {
					"Discover at least",
					"{C:attention}150{} items from",
					"your collection",
				},
			},
            b_hnds_crystal_mp = {
                name = "Crystal Deck",
                text = {
                    "{C:attention}3rd PvP Blind{} gains",
                    "{C:attention}Showdown Boss{} effect",
                    "After it resolves, open",
                    "an {C:legendary,T:p_hnds_ultra_spectral_pack}Ultra Spectral Pack{}"
                }
            },
			b_hnds_crystal = {
				name = "Crystal Deck",
				text = {
					"On Ante {C:attention}4{}, face",
					"the {C:attention}Showdown Blind{}",
					"Defeat it to open an",
					"{C:legendary,T:p_hnds_ultra_spectral_pack}Ultra Spectral Pack{}",
				},
				unlock = {
					"Win a run with any",
					"deck on at least",
					"{C:attention}Gold Stake{} difficulty",
				},
			},
			b_hnds_conjuring = {
				name = "Conjuring Deck",
				text = {
					"All {C:attention}Booster Packs{}",
					"are replaced by",
					"{C:attention,T:p_hnds_magic_1}Magic Packs{}"
				},
				unlock = {
					"Discover every",
					"{C:attention}Booster Pack{}",
				},
			},
			b_hnds_circus = {
				name = "Circus Deck",
				text = {
					"Has an ability",
					"of a random {C:attention}Joker",
					"After defeating each",
					"{C:attention}Blind{}, ability changes",
				},
				unlock = {
					"Discover every",
					"{C:attention}Joker card{}",
				},
			},
			b_hnds_ol_reliable = {
				name = "Ol' Reliable Deck",
				text = {
					"Triples all {C:attention}listed",
					"{C:green}probabilities{} during",
					"{C:attention}shop{} and {C:attention}Boss Blinds",
					"{C:inactive}(ex: {C:green}1 in 3{C:inactive} -> {C:green}3 in 3{C:inactive}){}"
				},
				unlock = {
					"Successfully trigger",
					"{C:attention}Lucky cards'{} {C:green}probability{}",
					"{C:green}effects{} {C:attention}77{} times {C:inactive}(#1#)",
				},
			},
			b_hnds_cursed = {
				name = "Cursed Deck",
				text = {
					"Every {C:attention}2{} Antes",
					"open a {C:red,T:p_hnds_cursed_pack}Cursed Pack{}",
					"{C:attention}Booster Packs{} are",
					"{C:red}unskippable{}",
				},
				unlock = {
					"Win a run with any",
					"deck on at least",
					"{C:dark_edition}Platinum Stake{} difficulty",
				},
			},
		},
		Sleeve = {
			sleeve_hnds_premium_sleeve = {
				name = "Premium Sleeve",
				text = {
					"Start run with",
					"{C:green,T:v_hnds_premium}Premium{} and {C:red,T:v_hnds_top_shelf}Top Shelf{}",
					"Jokers cost extra {C:money}${}",
					"equal to your {C:attention}Ante{}",
				}
			},
			sleeve_hnds_premium_sleeve_alt = {
				name = "Premium Sleeve",
				text = {
					"{C:blue}Common{} Jokers appear",
					"{C:blue}X#3#{} less often",
				}
			},
			sleeve_hnds_circus_sleeve = {
				name = "Circus Sleeve",
				text = {
					"Has an ability",
					"of a random {C:attention}Joker",
					"After defeating each",
					"{C:attention}Blind{}, ability changes",
					"{C:inactive}(Currently: {V:1}#1#{C:inactive})",
				}
			},
			sleeve_hnds_circus_sleeve_alt = {
				name = "Circus Sleeve",
				text = {
					"Creates a {C:dark_edition}Copy{} of the",
					"first {C:attention}Joker{} chosen after defeating",
					"the first {C:attention}Boss Blind{}"
				}
			},
			sleeve_hnds_cursed_sleeve = {
				name = "Cursed Sleeve",
				text = {
					"Defeat the {C:attention}first",
					"{C:attention}Boss Blind{} to open",
					"an {C:red}unskippable{}",
					"{C:red,T:p_hnds_cursed_pack}Cursed Pack{}"
				}
			},
			sleeve_hnds_cursed_sleeve_alt = {
				name = "Cursed Sleeve",
				text = {
					"The first {C:red,T:p_hnds_cursed_pack}Cursed Pack{}",
					"opened only offers {C:red}Rare Jokers{}"
				}
			},
            sleeve_hnds_crystal_sleeve_mp = {
                name = "Crystal Sleeve",
                text = {
                    "{C:attention}3rd PvP Blind{} gains",
                    "{C:attention}Showdown Boss{} effect",
                    "After it resolves, open",
                    "an {C:legendary,T:p_hnds_ultra_spectral_pack}Ultra Spectral Pack{}"
                }
            },
			sleeve_hnds_crystal_sleeve = {
				name = "Crystal Sleeve",
				text = {
					"On Ante {C:attention}4{}, face",
					"the {C:attention}Showdown Blind{}",
					"Defeat it to open an",
					"{C:legendary,T:p_hnds_ultra_spectral_pack}Ultra Spectral Pack{}"
				}
			},
            sleeve_hnds_crystal_sleeve_alt_mp = {
                name = "Crystal Sleeve",
                text = {
                    "{C:attention}3rd PvP Blind{} gains",
                    "{C:attention}Showdown Boss{} effect",
                    "After it resolves, open",
                    "an {C:legendary,T:p_hnds_ultra_spectral_pack}Ultra Spectral Pack{}"
                }
            },
			sleeve_hnds_crystal_sleeve_alt = {
				name = "Crystal Sleeve",
				text = {
					"Also Face a Showdown Blind",
					"in Antes {C:attention}2{} and {C:attention}6{}",
					"Defeat them to open an",
					"{C:legendary,T:p_hnds_ultra_spectral_pack}Ultra Spectral Pack{}",
				}
			},
			sleeve_hnds_conjuring_sleeve = {
				name = "Conjuring Sleeve",
				text = {
					"All {C:attention}Booster Packs{}",
					"are replaced by",
					"{C:attention,T:p_hnds_magic_1}Magic Packs{}"
				}
			},
			sleeve_hnds_conjuring_sleeve_alt = {
				name = "Conjuring Sleeve",
				text = {
					"Start with {C:attention,T:v_hnds_stuffed}Stuffed{}",
					"and {C:attention,T:v_hnds_wholesale}Wholesale{}"
				}
			},
			sleeve_hnds_ol_sleeve = {
				name = "Ol' Sleeve",
				text = {
					"Triples all {C:attention}listed",
					"{C:green}probabilities{} during",
					"{C:attention}shop{} and {C:attention}Boss Blinds",
					"{C:inactive}(ex: {C:green}1 in 3{C:inactive} -> {C:green}3 in 3{C:inactive}){}"
				}
			},
			sleeve_hnds_ol_sleeve_alt = {
				name = "Ol' Sleeve",
				text = {
					"Doubles all {C:attention}listed{} {C:green}probabilities{},",
					"and Cuadruples all {C:attention}listed{} {C:green}probabilities{}",
					"during boss blinds and the shop",
					"{C:inactive}(replaces deck effect){}",
					"{C:inactive}(ex: {C:green}1 in 3{C:inactive} -> {C:green}4 in 3{C:inactive}){}"
				}
			},
		},
		Tarot = {
			c_hnds_contagion_death = {
				name = "Death",
				text = {
					"Select {C:attention}3{} cards,",
					"convert them all",
					"into copies of the",
					"{C:attention}rightmost card{}",
				},
			},
			c_hnds_chaos_pack_sun = {
				name = "The Sun",
				text = {
					"Converts {C:attention}all{}",
					"cards in hand",
					"to {V:1}#1#{}",
				}
			},
			c_hnds_chaos_pack_moon = {
				name = "The Moon",
				text = {
					"Converts {C:attention}all{}",
					"cards in hand",
					"to {V:1}#1#{}",
				}
			},
			c_hnds_chaos_pack_star = {
				name = "The Star",
				text = {
					"Converts {C:attention}all{}",
					"cards in hand",
					"to {V:1}#1#{}",
				}
			},
			c_hnds_chaos_pack_world = {
				name = "The World",
				text = {
					"Converts {C:attention}all{}",
					"cards in hand",
					"to {V:1}#1#{}",
				}
			},
		},
		Spectral = {

			c_black_hole = {
				name = "Black Hole",
				text = {
					"Double the",
					"level of all",
					"{C:legendary,E:1}poker hands{}",
				},
			},
            c_hnds_contagion_talisman = {
                name = "Talisman",
                text = {
                    "Add a {C:attention}Gold Seal{}",
                    "to {C:attention}#1#{} selected",
                    "cards in your hand",
                },
            },
            c_hnds_contagion_deja_vu = {
                name = "Deja Vu",
                text = {
                    "Add a {C:red}Red Seal{}",
                    "to {C:attention}#1#{} selected",
                    "cards in your hand",
                },
            },
            c_hnds_contagion_trance = {
                name = "Trance",
                text = {
                    "Add a {C:blue}Blue Seal{}",
                    "to {C:attention}#1#{} selected",
                    "cards in your hand",
                },
            },
            c_hnds_contagion_medium = {
                name = "Medium",
                text = {
                    "Add a {C:purple}Purple Seal{}",
                    "to {C:attention}#1#{} selected",
                    "cards in your hand",
                },
            },
            c_hnds_contagion_aura = {
                name = "Aura",
                text = {
                    "Add {C:dark_edition}Foil{}, {C:dark_edition}Holographic{},",
                    "or {C:dark_edition}Polychrome{} effect to",
                    "{C:attention}#1#{} selected cards in hand",
                },
            },
            c_hnds_contagion_cryptid = {
                name = "Cryptid",
                text = {
                    "Create {C:attention}#1#{} copies of",
                    "each of {C:attention}#2#{} selected",
                    "cards in your hand",
                },
            },
			c_hnds_abyss = {
				name = "Abyss",
				text = {
					"Add a {C:dark_edition}Black Seal{}",
					"to {C:attention}#1#{} selected",
					"card in your hand",
				},
			},
			c_hnds_cycle_plural = {
                name = "Cycle",
                text = {
                    "Add a {V:1}Green Seal{}",
                    "to up to {C:attention}#1#{} selected",
                    "cards in your hand",
                },
            },
            c_hnds_cycle = {
                name = "Cycle",
                text = {
                    "Add a {V:1}Green Seal{}",
                    "to {C:attention}#1#{} selected",
                    "card in your hand",
                },
            },
			c_hnds_gaze = {
				name = "Gaze",
				text = {
					"Enhances all {C:attention}face{} cards",
					"in hand to {C:attention}Stone Cards{},",
					"gain {C:money}$#1#{} for each",
					"petrified card"
				},
			},
				c_hnds_void_plural = {
                name = "Void",
                text = {
                    "Add {C:dark_edition}Negative{} effect to",
                    "up to {C:attention}#1#{} selected cards,",
                    "destroy all other cards",
                },
            },
            c_hnds_void = {
                name = "Void",
                text = {
                    "Add {C:dark_edition}Negative{} effect",
                    "to {C:attention}#1#{} selected card,",
                    "destroy all other cards",
                },
            },
			c_hnds_rebirth = {
				name = "Rebirth",
				text = {
					"Replace your {C:attention}Jokers{}",
					"with new ones of",
					"the {C:attention}same rarity{}",
                },
			},
			c_hnds_dream = {
				name = "Dream",
				text = {
					"Creates",
					"{C:attention}10{} random",
					"{E:1,C:legendary}Joker Tags{} or",
					"{C:purple}Chaos Tags{}",
				},
			},
			c_hnds_collision = {
				name = "Collision",
				text = {
					"Enhances {C:attention}#1#{}",
					"selected cards to",
					"{C:dark_edition}#2#s",
				},
			},
				c_hnds_gateway_plural = {
                name = "Gateway",
                text = {
                    "Add {C:dark_edition}Bound{}",
                    "to up to {C:attention}#1#{} selected",
                    "cards in your hand",
                },
            },
            c_hnds_gateway = {
                name = "Gateway",
                text = {
                    "Add {C:dark_edition}Bound{}",
                    "to {C:attention}#1#{} selected",
                    "card in your hand",
                },
            },
			c_hnds_spectrum = {
				name = "Spectrum",
				text = {
					"Gives each card in",
					"your hand a random",
					"{E:1,C:legendary}Enhancement{} and {E:1,C:legendary}Seal"
				}
			}
		},
		Edition = {
			e_hnds_big_d_foil = {
				name = "Foil",
				text = {
					"{C:chips}+#2#{} Chips",
				},
			},
			e_hnds_big_d_holo = {
				name = "Holographic",
				text = {
					"{C:mult}+#2#{} Mult",
				},
			},
			e_hnds_big_d_polychrome = {
				name = "Polychrome",
				text = {
					"{X:mult,C:white} X#2# {} Mult",
				},
			},
			e_hnds_big_d_negative = {
				name = "Negative",
				text = {
					"{C:attention}+#2#{} Joker slots",
				},
			},
			e_hnds_big_d_vintage = {
				name = "Vintage",
				text = {
					"{C:money}+$#2#{} sell value",
					"every round",
				},
			},
			e_hnds_vintage = {
				name = "Vintage",
				text = {
					"{C:money}+$2{} {C:attention}sell value{}",
					"every round",
				},
			},
			e_hnds_vintage_playing_card = {
				name = "Vintage",
				text = {
					"Earn {C:money}$3{} when this",
					"card is played",
					"and scores",
				},
			},
			e_negative_playing_card = {
				name = "Negative",
				text = {
					"{C:attention}+1{} hand size",
				},
			},
		},

        Other = {

            hnds_green_seal = {
                name = "Green Seal",
                text = {
                    "After played or",
                    "discarded, draw",
                    "{C:attention}3{} extra cards",
                },
            },

            hnds_suit_smiles = {
                name = "Smiles",
                text = {
                    "{C:mult}+1{} Mult per",
                    "{C:attention}face{} card in",
                    "played hand",
                },
            },

            hnds_suit_wraiths = {
                name = "Wraiths",
                text = {
                    "Retrigger {C:attention}1{} time",
                    "Debuffs {C:attention}adjacent{}",
                    "cards with a",
					"different suit"
                },
            },

            hnds_suit_dice = {
                name = "Dice",
                text = {
                    "Increases all",
					"{C:green}probabilities{} for",
                    "played hand by {C:attention}1{}",
                },
            },

            hnds_suit_flowers = {
                name = "Flowers",
                text = {
                    "Permanently gains",
                    "{C:chips}+#1#{} Chips per unique",
                    "{C:attention}suit{} in played hand",
                },
            },

            hnds_suit_rubies = {
                name = "Rubies",
                text = {
                    "If selected for a hand,",
                    "{C:hearts}Hearts{}/{C:diamonds}Diamonds{}/{C:hnds_rubies}Rubies{}",
                    "count as the same suit",
                },
            },

            hnds_suit_leaves = {
                name = "Leaves",
                text = {
                    "If selected for a hand,",
                    "{C:spades}Spades{}/{C:clubs}Clubs{}/{C:hnds_leaves}Leaves{}",
                    "count as the same suit",
                },
            },

            hnds_suit_magic_balls = {
                name = "Magic Balls",
                text = {
                    "{C:green}#1# in #2#{} chance",
                    "to create a",
                    "{C:tarot}Tarot{} card",
                },
            },

            hnds_suit_beans = {
                name = "Beans",
                text = {
                    "{C:attention}+1{} hand size",
                },
            },

            hnds_suit_parking_spots = {
                name = "Parking Spots",
                text = {
                    "{C:green}#1# in #2#{} chance for",
                    "{C:money}$1{} per hand played",
                    "while this card",
					"stays in hand"
                },
            },

            hnds_jack_of_lanterns_headless = {
                name = "Jack of Lanterns",
                text = {
                    "{X:mult,C:white}X4{} Mult",
                    "Destroyed when you",
                    "lose {C:attention}Headless Joker{}",
                },
            },

			hnds_jack_of_lanterns = {
                name = "Jack of Lanterns",
                text = {
                    "{X:mult,C:white}X4{} Mult",
                    "Destroyed when you",
                    "lose {C:attention}Headless Joker{}",
                },
            },

            hnds_jack_of_lanterns_card = {
                name = "Jack of Lanterns",
                text = {
                    "{X:mult,C:white}X#1#{} Mult",
                    "Destroyed when you",
                    "lose {C:attention}Headless Joker{}",
                },
            },

            hnds_jack_of_lanterns_removed_only = {
                name = "Jack of Lanterns",
                text = {
                    "Destroyed when you",
                    "lose {C:attention}Headless Joker{}",
                },
            },

            hnds_faceless = {
                name = "Faceless",
                text = {
                    "Copies abilities of",
                    "{C:attention}card{} to the right",
                },
            },

            hnds_faceless_card = {
                name = "Faceless",
                text = {
                    "Copies abilities of",
                    "{C:attention}card{} to the right",
                },
            },

            hnds_fighting_spirit = {
                name = "Fighting Spirit",
                text = {
                    "Destroyed when you",
                    "lose {C:attention}Bizarre Joker{}",
                },
            },

            hnds_puzzle_piece = {
                name = "Puzzle Piece",
                text = {
                    "Debuffed in {C:attention}2{} {C:inactive}[#1#]{}",
                    "rounds if incomplete,",
                    "reset timer when you",
                    "add another piece",
                },
            },

            hnds_jevil = {
                name = "Chaos! Chaos!",
                text = {
                    "Counts as a {C:attention}Wild card{}",
                    "until end of round",
                },
            },

            hnds_jack_drivers_license = {
                name = "Driver's License",
                text = {
                    "{X:mult,C:white}X#1#{} Mult if you have",
                    "at least {C:attention}#2#{} Enhanced",
                    "cards in your full deck",
                    "{C:inactive}(Currently {C:attention}#3#{C:inactive})",
                },
            },

            hnds_jodiac_checklist = {
                name = "Poker Hands",
                text = {},
            },

            hnds_jigsaw_progress_empty = {
                name = "Played Poker Hands",
                text = {
                    "Currently: {C:attention}#1#{}",
                    "{C:inactive}(#2#/#3# unique hands){}",
                },
            },
            hnds_jigsaw_progress_1 = {
                name = "Played Poker Hands",
                text = {
                    "{C:attention}#1#{}",
                    "{C:inactive}(#2#/#3# unique hands){}",
                },
            },
            hnds_jigsaw_progress_2 = {
                name = "Played Poker Hands",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:inactive}(#3#/#4# unique hands){}",
                },
            },
            hnds_jigsaw_progress_3 = {
                name = "Played Poker Hands",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:inactive}(#4#/#5# unique hands){}",
                },
            },
            hnds_jigsaw_progress_4 = {
                name = "Played Poker Hands",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:inactive}(#5#/#6# unique hands){}",
                },
            },
            hnds_jigsaw_progress_5 = {
                name = "Played Poker Hands",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:inactive}(#6#/#7# unique hands){}",
                },
            },
            hnds_jigsaw_progress_6 = {
                name = "Played Poker Hands",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:attention}#6#{}",
                    "{C:inactive}(#7#/#8# unique hands){}",
                },
            },
            hnds_jigsaw_progress_7 = {
                name = "Played Poker Hands",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:attention}#6#{}",
                    "{C:attention}#7#{}",
                    "{C:inactive}(#8#/#9# unique hands){}",
                },
            },
            hnds_jigsaw_progress_8 = {
                name = "Played Poker Hands",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:attention}#6#{}",
                    "{C:attention}#7#{}",
                    "{C:attention}#8#{}",
                    "{C:inactive}(#9#/#10# unique hands){}",
                },
            },
			hnds_void_draw = {
				name = "Bound",
				text = {
					"Always drawn at the",
					"start of each round",
				},
			},
			hnds_bound = {
				name = "Bound",
				text = {
					"Always drawn at the",
					"start of each round",
				},
			},
			hnds_shadow = {
				name = "Shadow",
				text = {
					"Destroyed after",
					"{C:attention}1{} round",
				},
			},
			hnds_negative_playing_card = {
				name = "Negative",
				text = {
					"{C:attention}+1{} hand size",
				},
			},
			hnds_stressed = {
				name = "Stressed",
				text = {
					"{C:dark_edition}Negative{}",
					"Pinned to the {C:attention}right{}",
					"Removed in {C:attention}#1#{}",
					"rounds",
				}
			},
				hnds_black_seal = {
					name = "Black Seal",
					text = {
						"Creates a {C:dark_edition}Negative{} {C:attention}Joker",
						"for this round only after",
						"drawing {C:attention}#1#{} {C:inactive}[#2#]{} cards",
						"if {C:attention}held{} in hand",
					},
				},
			p_hnds_ultra_spectral_pack = {
				name = "Ultra Spectral Pack",
				text = {
					"Choose {C:attention}#2#{} of up to",
					"{C:attention}#1# {C:spectral}Spectral{} cards to",
					"be used immediately",
					"Contains at least one",
					"{E:1,C:legendary}Ultra Rare consumable"
				}
			},
			hnds_joker_tag_example = {
				name = "Joker Tags",
				text = {
					"{C:dark_edition}Foil{}, {C:dark_edition}Holographic{},",
					"{C:dark_edition}Polychrome{}, {C:dark_edition}Negative{},",
					"{C:dark_edition}Vintage{}, {C:green}Uncommon{}, {C:red}Rare{},",
					"{C:attention}Buffoon, Cursed{} {C:attention}Tag{} etc.",
				}
			},
			hnds_soul = {
				name = "Soul",
				text = {
					"No {C:attention}sell value",
					"Destroy this when",
				    "you lose {C:legendary,E:1}Pennywise",
			 }
			},
			p_hnds_chaos_pack = {
				name = "Chaos Pack",
				text = {
					"Choose {C:attention}#2#{} of up to",
					"{C:attention}#1# {C:hnds_chaos_abilities}Chaos{} {C:tarot}Tarot{} cards to",
					"be used immediately",
				}
			},
			p_hnds_magic = {
				name = "Magic Pack",
				text = {
					"Choose {C:attention}#2#{} of up to",
					"{C:attention}#1# {C:dark_edition,E:1}random{} cards to",
					"be used immediately or",
					"to add to your deck",
				}
			},
			p_hnds_magic_1 = {
				name = "Magic Pack",
				text = {
					"Choose {C:attention}#2#{} of up to",
					"{C:attention}#1# {C:dark_edition,E:1}random{} cards to",
					"be used immediately or",
					"to add to your deck",
				}
			},
			dna_tag_tooltip_singular = {
				name = "DNA Tag",
				text = {
					"When you buy this Joker,",
					"create a copy of it",
					"{C:inactive}(Must have room){}",
				}
			},
			dna_tag_tooltip_plural = {
				name = "DNA Tag",
				text = {
					"When you buy this Joker,",
					"create {C:attention}#1#{} copies of it",
					"{C:inactive}(Must have room){}",
				}
			},
			hnds_platinum_sticker = {
				name = "Platinum Sticker",
				text = {
					"Used this Joker",
					"to win on {C:attention}Platinum",
					"{C:attention}Stake{} difficulty",
				}
			},
			hnds_blood_stake_sticker = {
				name = "Blood Sticker",
				text = {
					"Used this Joker",
					"to win on {C:attention}Blood",
					"{C:attention}Stake{} difficulty",
				}
			},
			p_hnds_cursed_pack = {
				name = "Cursed Pack",
				text = {
					"Choose {C:attention}#1#{} of up to {C:attention}#2#{}",
					"{C:red}Cursed{} Joker cards"
				}
			},

			hnds_cursed_offer_title = {
				text = {
					"{C:green}Offer{}:",
				},
			},
			hnds_cursed_price_title = {
				text = {
					"{C:red}Price{}:",
				},
			},
			hnds_cursed = {
				name = "Cursed",
				text = {
					"Extra {C:green}power{}",
					"for a {C:red}price{}",
				}
			},

			offer_copy_random_tarot = {
				text = {
					"Creates a {C:tarot}Tarot{}",
					"card each round",
				},
			},
			offer_copy_random_planet = {
				text = {
					"Creates {C:attention}2{} {C:planet}Planet{}",
					"cards each round",
				},
			},
			offer_random_enhancement = {
				text = {
					"Randomly enhance",
					"{C:attention}8{} cards in deck",
				},
			},
			offer_self_negative = {
				text = {
					"Add {C:dark_edition}Negative{}",
					"to this Joker",
				},
			},
			offer_retrigger = {
				text = {
					"Retriggers an",
					"additional time",
				},
			},
			offer_interest_cap = {
				text = {
					"Creates {C:attention}2{} {C:spectral}Spectral{}",
					"cards each Ante",
				},
			},
			offer_free_rerolls = {
				text = {
					"Gives {C:attention}1{} free",
					"{C:green}Reroll{} per shop",
				},
			},
			offer_joker_copy = {
				text = {
					"Create a copy",
					"of this {C:attention}Joker{}",
				},
			},

            offer_extra_hand = {
                text = {
                    "{C:blue}+1{} hand",
                    "each round",
                },
            },
            offer_consumable_slots = {
                text = {
                    "{C:attention}+2{} consumable slots",
                },
            },

			price_destroy_jokers = {
				text = {
					"Destroy your",
					"other Jokers"
				},
			},
			price_destroy_cards = {
				text = {
					"Destroy {C:attention}8{} random",
					"cards in deck",
				},
			},
			price_bankrupt = {
				text = {
					"Set money to {C:red}$0{}",
				},
			},
			price_inflation = {
				text = {
					"{C:green}Rerolls{} cost {C:red}$1{}",
					"more permanently",
				},
			},
			price_lose_hand = {
				text = {
					"Lose {C:red}1{} hand",
					"permanently",
				},
			},
			price_lose_discard = {
				text = {
					"Lose {C:red}1{} discard",
					"permanently",
				},
			},
			price_lose_hand_size = {
				text = {
					"{C:red}-1{} hand size",
					"permanently",
				},
			},
			price_ante_scaling = {
				text = {
					"{C:red}+50%{} base Blind",
					"size permanently",
				},
			},

            price_debuff_voucher = {
                text = {
                    "Permanently debuff",
                    "a random {C:attention}Voucher{}",
                },
            },
            price_debuff_adjacent = {
                text = {
                    "Debuffs Jokers",
                    "{C:attention}adjacent{} to this",
                },
            },

            hnds_jodiac_ranks_empty = {
                name = "Scored Ranks",
                text = {
					"No ranks scored",
				    "this Ante",
			},
            },
            hnds_jodiac_ranks_1 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                },
            },
            hnds_jodiac_ranks_2 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                },
            },
            hnds_jodiac_ranks_3 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                },
            },
            hnds_jodiac_ranks_4 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                },
            },
            hnds_jodiac_ranks_5 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                },
            },
            hnds_jodiac_ranks_6 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:attention}#6#{}",
                },
            },
            hnds_jodiac_ranks_7 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:attention}#6#{}",
                    "{C:attention}#7#{}",
                },
            },
            hnds_jodiac_ranks_8 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:attention}#6#{}",
                    "{C:attention}#7#{}",
                    "{C:attention}#8#{}",
                },
            },
            hnds_jodiac_ranks_9 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:attention}#6#{}",
                    "{C:attention}#7#{}",
                    "{C:attention}#8#{}",
                    "{C:attention}#9#{}",
                },
            },
            hnds_jodiac_ranks_10 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:attention}#6#{}",
                    "{C:attention}#7#{}",
                    "{C:attention}#8#{}",
                    "{C:attention}#9#{}",
                    "{C:attention}#10#{}",
                },
            },
            hnds_jodiac_ranks_11 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:attention}#6#{}",
                    "{C:attention}#7#{}",
                    "{C:attention}#8#{}",
                    "{C:attention}#9#{}",
                    "{C:attention}#10#{}",
                    "{C:attention}#11#{}",
                },
            },
            hnds_jodiac_ranks_12 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:attention}#6#{}",
                    "{C:attention}#7#{}",
                    "{C:attention}#8#{}",
                    "{C:attention}#9#{}",
                    "{C:attention}#10#{}",
                    "{C:attention}#11#{}",
                    "{C:attention}#12#{}",
                },
            },
            hnds_jodiac_ranks_13 = {
                name = "Scored Ranks",
                text = {
                    "{C:attention}#1#{}",
                    "{C:attention}#2#{}",
                    "{C:attention}#3#{}",
                    "{C:attention}#4#{}",
                    "{C:attention}#5#{}",
                    "{C:attention}#6#{}",
                    "{C:attention}#7#{}",
                    "{C:attention}#8#{}",
                    "{C:attention}#9#{}",
                    "{C:attention}#10#{}",
                    "{C:attention}#11#{}",
                    "{C:attention}#12#{}",
                    "{C:attention}#13#{}",
                },
            },
},
		Voucher = {
			v_magic_trick = {
				name = "Magic Trick",
				text = {
					"{C:attention}Enhanced{}",
					"{C:attention}playing cards{}",
					"can be purchased",
					"from the shop",
				},
			},
			v_illusion = {
				name = "Illusion",
				text = {
					"{C:attention}Playing cards{} in",
					"shop may have an",
					"{C:dark_edition}Edition{} and/or {C:attention}Seal{}",
				},
			},
			v_planet_merchant = {
				name = "Planet Merchant",
				text = {
					"When you buy a",
					"{C:planet}Planet{} card, create",
					"an extra copy of it",
					"{C:inactive}(Must have room)",
				},
			},
			v_planet_tycoon = {
				name = "Planet Tycoon",
				text = {
					"When you buy a",
					"{C:planet}Planet{} card, create",
					"a {C:dark_edition}Negative{} copy of it",
				},
			},
			v_hnds_tag_hunter = {
				name = "Tag Hunter",
				text = {
					"Create a random {C:attention}Tag{}",
					"when {C:attention}Boss Blind{}",
					"is defeated",
				},
			},
			v_hnds_hashtag_skip = {
				name = "#2#skip",
				text = {
					"{C:attention}-1{} Ante for",
					"every {C:attention}#1#{} skips",
				},
				unlock = {
					"Skip a total of",
					"{C:attention}50 Blinds{} {C:inactive}(#1#)",
				},
			},
			v_hnds_premium = {
				name = "Premium",
				text = {
					"{C:uncommon}Uncommon Jokers",
					"appear {C:attention}#1#X{} as often",
				},
			},
			v_hnds_top_shelf = {
				name = "Top Shelf",
				text = {
					"{C:rare}Rare Jokers{}",
					"appear {C:attention}#1#X{} as often",
				},
				unlock = {
					"Buy a total of {C:attention}50{}",
					"{C:rare}Rare Joker{} cards",
					"from the shop {C:inactive}(#1#)",
				},
			},
			v_hnds_stuffed = {
				name = "Stuffed",
				text = {
					"{C:attention}+1{} extra card in",
					"all {C:attention}Booster Packs{}",
				},
			},
			v_hnds_wholesale = {
				name = "Wholesale",
				text = {
					"{C:attention}+1{} Booster Pack slot",
					"available in shop",
				},
				unlock = {
					"Buy at least {C:attention}40{}",
					"{C:attention}Booster Packs{}",
					"in one run {C:inactive}(#1#)",
				},
			},
			v_hnds_soaked_and_wet = {
				name = "Soaked and Wet",
				text = {
					"{C:attention}Leftmost{} card",
					"held in hand",
					"counts in scoring"
				}
			},
			v_hnds_go_beyond = {
				name = "Go Beyond",
				text = {
					"{C:attention}Rightmost{} card",
					"held in hand",
					"counts in scoring"
				},
				unlock = {
					"Trigger a total of {C:attention}100{}",
					"{C:attention}held in hand{} effects {C:inactive}(#1#)",
				},
			}
		},
		Planet = {
			c_hnds_makemake = {
				name = "Makemake",
				text = {
					"{S:0.8}({S:0.8,V:1}lvl.#1#{S:0.8}){} Level up",
					"{C:attention}#2#",
					"{C:chips}+#3#{} chips, {C:chips}+#4#{} extra",
					"for each {C:attention}Stone Card{}",
					"scored this Ante {C:inactive}[#5#]",
				},
			},
		},
		Enhanced = {

			m_wild = {
				name = "Wild Card",
				text = {
					"Can't be flipped",
					"or debuffed",
					"Can be used",
					"as any suit",
				},
			},
			m_hnds_aberrant = {
				name = "Aberrant Card",
				text = {
					"Can be fused with {C:attention}2{}",
					"other Enhancements",
					"{C:red}3rd destroys card{}",
					"{C:inactive}#1#{}",
				},
			},
			m_hnds_aberrant_collection = {
				name = "Aberrant Card",
				text = {
					"Can be fused with {C:attention}2{}",
					"other Enhancements",
					"{C:red}3rd destroys card{}",
				},
			},
		},
		Tag = {
            tag_boss = {
                name = "Boss Tag",
                text = {"Gain {C:attention}1{} free", "{C:attention}Boss{} {C:green}Reroll{}"},
            },
            tag_ethereal = {
                name = "Ethereal Tag",
                text = {"Gives a free", "{C:spectral}Jumbo Spectral Pack"},
            },

			tag_juggle = {
				name = "Juggle Tag",
				text = {
					"{C:attention}+#1#{} hand size,",
					"reduces by {C:red}1{}",
					"every round",
				},
			},
			tag_investment = {
				name = "Investment Tag",
				text = {
					"After defeating",
					"the {C:attention}Boss Blind{} of",
					"the Ante, gain {C:money}$#1#{}",
				},
			},
			tag_hnds_vintage_tag = {
				name = "Vintage Tag",
				text = {
					"Next base edition shop",
					"Joker is free and",
					"becomes {C:dark_edition}Vintage"
				}
			},
			tag_hnds_mystery_tag = {
				name = "Mystery Tag",
				text = {
					"Create {C:attention}2{} random {C:attention}Tags",
				}
			},
			tag_hnds_magic_tag = {
				name = "Magic Tag",
				text = {
					"Gives a free",
					"{C:dark_edition,E:1}Magic Pack",
				},
			},
			tag_hnds_dna_tag = {
				name = "DNA Tag",
				text = {
					"Next shop Joker",
					"is free and creates",
					"a {C:attention}copy{} when bought",
					"{C:inactive}(Must have room){}"
				},
			},
			tag_hnds_cursed_tag = {
				name = "Cursed Tag",
				text = {
					"Gives a free",
					"{C:red,T:p_hnds_cursed_pack}Cursed Pack{}",
				},
			},
			tag_hnds_chaos_tag = {
				name = "Chaos Tag",
				text = {
					"Gives a free",
					"{C:purple,T:p_hnds_chaos_pack}Chaos Pack{}",
                },
			},
		},
		Stake = {
            stake_hnds_platinum_mp = {
                name = "Platinum Stake",
                text = {"Both players start with {C:attention}5{} lives", "{s:0.8}Applies all previous Stakes"}
            },
			stake_hnds_platinum = {
				name = "Platinum Stake",
				text = {
					"Defeat {C:attention}10{} Antes to win",
					"{s:0.8}Applies all previous Stakes",
				}
			},
			stake_hnds_blood_stake = {
				name = "Blood Stake",
				text = {
					"Shop can have {C:red}Cursed{} Jokers",
					"{C:inactive,s:0.8}(Extra {C:green,s:0.8}power{} {C:inactive,s:0.8}for a {C:red,s:0.8}price{}{C:inactive,s:0.8})",
					"{s:0.8}Applies all previous Stakes",
				},
				unlock = {
					'Win with this',
					'deck on Platinum Stake',
				}
			},
			stake_hnds_nightmare = {
				name = "Nightmare Stake",
				text = {
					"Leaving {C:red}Cursed{} Joker in",
					"shop upgrades next {C:attention}Blind",
					"{s:0.8}Applies all previous Stakes",
				},
				unlock = {
					'Win with this',
					'deck on Blood Stake',
				}
			}
		},
		Blind = {
			bl_serpent = {
				name = "The Serpent",
				text = {
					"After Play or Discard,",
					"draw up to 3 cards",
				},
			},
			bl_hnds_the_devil = {
				name = "The Devil",
				text = {
					"Summons #1#,",
					"#2#, #3#",
				},
			},
			bl_hnds_forbidden_fruit = {
				name = "Forbidden Fruit",
				text = {
					"Debuff 6 cards in deck",
					"per Tag used this run",
				},
			},
			bl_hnds_perilous_pact = {
				name = "Perilous Pact",
				text = {
					"Caps each hand at",
					"50% of required score",
				},
			},
			bl_hnds_perilous_pact_active = {
				name = "Perilous Pact",
				text = {
					"Caps each hand at",
					"{C:attention}#1#%{} of required score",
				},
			},
			bl_hnds_sinful_soul = {
				name = "Sinful Soul",
				text = {
					"+20% Blind size per $1",
					"of Jokers' sell value",
				},
			},
			bl_hnds_wasted_wish = {
				name = "Wasted Wish",
				text = {
					"Vouchers are",
					"disabled this Ante",
				},
			},
		},
	},
	misc = {
        v_dictionary = {
            hnds_boss_reroll_left = "(#1# Reroll left)",
            hnds_boss_rerolls_left = "(#1# Rerolls left)",
            a_hnds_jokes = "+#1# Joke(s)",
        },
		dictionary = {
			k_hnds_quote_art_the_clown = "Work of Art!",
			k_hnds_quote_arthur = "Bang!",
			k_hnds_quote_artistic_joker = "Masterpiece!",
			k_hnds_quote_bad_time_seal = "-99999",
			k_hnds_quote_bad_time_retrigger = "Stab!",
			k_hnds_quote_bizarre_joker = "November Rain!",
			k_hnds_quote_blueberries = "Yum!",
			k_hnds_quote_clown_krusty = "Hey, hey, kids!",
			k_hnds_quote_conquest = "Conquered!",
			k_hnds_quote_creepy_joker = "O",
			k_hnds_quote_cup_of_joe = "I need more!",
			k_hnds_quote_death = "Converted!",
			k_hnds_quote_demented_joker = "?",
			k_hnds_quote_energized = "Zap!",
			k_hnds_quote_formosana = "Safe!",
			k_hnds_quote_joker_mld = "mld found!",
			k_hnds_quote_grim_jester = "Heart stroke!",
			k_hnds_quote_wait_what = "404",
			k_hnds_art_the_clown_random_tag = "random Tag",
			k_hnds_art_the_clown_article = "a",
			k_hnds_art_the_clown_article_vowel = "an",
            hnds_mp_sync_timeout = "Handsome Devils sync timed out. All players need the same build.",
            k_hnds_consumed = "Eaten!",
            k_hnds_destroyed = "Eaten!",
            k_hnds_tag = "+1 Tag",

			k_hnds_red_seal = "Red Seal!",
			k_hnds_converted = "Converted!",
			k_hnds_big_d_stolen = "Stolen!",
			k_hnds_trinity = "Holy trinity!",
			k_hnds_spaghettified = "Spaghettified!",
		k_hnds_spread = "Spread!",
		k_hnds_war = "Fight!",
		k_hnds_war_changed = "Rally!",
		k_hnds_copied = "Copied!",
		k_hnds_head_added = "Head ahead!",
		k_hnds_recycle = "Recycled!",
			k_hnds_clown_krusty_voucher_tag = "Voucher Tag",
			k_hnds_clown_krusty_voucher_tags = "Voucher Tags",
			hnds_upgrade_blind = "Upgrade Blind",
			hnds_walking_joke_left = "left",
			hnds_walking_joke_right = "right",
			k_hnds_petrified = "Petrified!",
			k_hnds_goldfish = "Goldfish!",
			k_hnds_jevil_chaos = "Chaos! Chaos!",
			k_hnds_grim_jester_negative = "Joker Negatived!",
			k_hnds_grim_jester_fade = "Faded...",
			k_hnds_clown_eat = "Consumed!",
			k_hnds_ritual_complete = "Ritual complete",
			k_hnds_cursed_offers = "Cursed Offers",
			k_hnds_chaos_suits = "Chaos Suits",
            k_hnds_cursed_prices = "Cursed Prices",
			k_hnds_boom_timer = "!!!",
			k_hnds_boom = "BOOM!",
			k_hnds_green = "Draw!",
			k_hnds_jackpot = "Jackpot!",
			k_hnds_probinc = "Increased!",
			k_hnds_coffee = "Cold!",
			k_hnds_seismic = "Tremor!",
			k_hnds_awaken = "Awaken!",
			k_hnds_IPLAYPOTOFGREED = "I PLAY!...",
			k_hnds_extint = "Extinct!",
			k_hnds_balloons = "All gone!",
			k_hnds_sunny_side = "Sunny!",
			k_hnds_color_of_madness = "Madness!",
			k_hnds_occultist = "Study!",
			k_hnds_splashed = "Splashed!",
			hnds_plus_q = "+1 ???",
			k_hnds_plus_tag = "+Tag",
			k_hnds_magic_pack = "Magic Pack",
			k_hnds_chaos_pack = "Chaos Pack",
			k_hnds_jokers_replaced = "Replaced!",
			k_hnds_cursed_pack = "Cursed Pack",
			hnds_cursed_pack = "Cursed Pack",
			k_hnds_billy_active = "active",
			k_hnds_billy_inactive = "inactive",
			k_hnds_billy_enhanced = "Enhanced!",
			k_hnds_free_reroll = "+1 Free Reroll",
			k_hnds_arthurs_suit = " ",
			k_hnds_enhancements = "Enhancements",
			k_hnds_creepy_joker_1 = "It was the Plant...",
			k_hnds_creepy_joker_2 = "...it dragged us",
			k_hnds_creepy_joker_3 = "into the abyss...",
			k_hnds_creepy_joker_4 = "now only...",
			k_hnds_creepy_joker_5 = "...we can only pray",
			k_hnds_creepy_joker_6 = "to see again...",
			k_hnds_creepy_joker_7 = "the Baron...",
			k_hnds_creepy_joker_8 = "...who betrayed us",
			k_hnds_wanted = "[Joker name]",

			hnds_devil_name_default = "The Devil",
			hnds_devil_name_legion = "Legion",
			hnds_devil_name_old_nick = "Old Nick",
			hnds_devil_name_deceiver = "The Deceiver",
			hnds_devil_name_tempter = "The Tempter",
			hnds_devil_name_adversary = "The Adversary",
			hnds_devil_name_prince_of_darkness = "Prince of Darkness",
			hnds_devil_name_belial = "Belial",
			hnds_devil_name_apollyon = "Apollyon",
			hnds_devil_name_lucifer = "Lucifer",
			hnds_devil_name_abaddon = "Abaddon",
			hnds_devil_name_leviathan = "Leviathan",

			hnds_require_restart = "Requires restart",
			hnds_config_StoneOcean = "Enable Stone Ocean hand",
			hnds_config_vintage = "Enable Vintage edition",
			hnds_config_UltraSpec = "Enable Ultra Spectral packs spawning",
			hnds_config_MagicPack = "Enable Magic packs spawning",
			hnds_config_ChaosPack = "Enable Chaos packs spawning",
			hnds_config_CursedPack = "Enable Cursed packs spawning",
			hnds_config_CustomSounds = "Enable custom joker sounds",
			hnds_config_VanillaTweaks = "Enable vanilla tweaks",
			hnds_config_BlindUpgradeButton = "Enable Blind Upgrade Mechanic",
			hnds_config_CustomMenu = "Enable custom main menu",
			hnds_config_PeakMainMenuOST = "Peak Main Menu OST",
			hnds_config_ChaosSuits = "Chaos suits",
			k_hnds_rank_up = "Rank Up!",
			k_hnds_water_slide_discard = "+1 Discard",
		},
		labels = {
			hnds_jevil = "Jevil",
			hnds_fighting_spirit = "Fighting Spirit",
			hnds_void_draw = "Bound",
			hnds_bound = "Bound",
			hnds_vintage = "Vintage",
			hnds_black_seal = "Black Seal",
			hnds_green_seal = "Green Seal",
			hnds_shadow = "Shadow",
			hnds_stressed = "Stressed",
			hnds_soul = "Soul",
			hnds_cursed = "Cursed",
			hnds_offer = "Offer",
			hnds_price = "Price",
		},
		challenge_names = {
			c_hnds_devils_round = "Devil's Round",
			c_hnds_draw_2_cards = "DRAW 2 CARDS",
			c_hnds_baba_yaga = "Baba Yaga",
			c_hnds_the_circus = "The Circus",
		},
		v_text = {
			ch_c_hnds_devils_round = {  "All Jokers are {C:red,E:2}Cursed{}", },
			ch_c_hnds_draw_2_cards = { "Start with 5 {C:attention}hand size{}", },
			ch_c_hnds_baba_yaga = { "You can't visit the {C:money}Shop{}", },
			ch_c_hnds_the_circus = {  "", },
		},
		ranks = {
			hnds_jack_of_lanterns = "Jack",
		},
		suits_singular = {
			hnds_lanterns = "Lanterns",
			hnds_smiles = "Smiles",
			hnds_magic_balls = "Magic Balls",
			hnds_dice = "Dice",
			hnds_rubies = "Rubies",
			hnds_flowers = "Flowers",
			hnds_leaves = "Leaves",
			hnds_parking_spots = "Parking Spots",
			hnds_wraiths = "Wraiths",
			hnds_beans = "Beans",
		},
		suits_plural = {
			hnds_lanterns = "Lanterns",
			hnds_smiles = "Smiles",
			hnds_magic_balls = "Magic Balls",
			hnds_dice = "Dice",
			hnds_rubies = "Rubies",
			hnds_flowers = "Flowers",
			hnds_leaves = "Leaves",
			hnds_parking_spots = "Parking Spots",
			hnds_wraiths = "Wraiths",
			hnds_beans = "Beans",
		},
		poker_hands = {
			hnds_stone_ocean = "Stone Ocean",
		},
		poker_hand_descriptions = {
			hnds_stone_ocean = { "A hand consisting of 5 Stone cards" },
		},
	},
}

local big_d_alias_names = {
	default = "The Devil",
	legion = "Legion",
	old_nick = "Old Nick",
	deceiver = "The Deceiver",
	tempter = "The Tempter",
	adversary = "The Adversary",
	prince_of_darkness = "Prince of Darkness",
	belial = "Belial",
	apollyon = "Apollyon",
	lucifer = "Lucifer",
	abaddon = "Abaddon",
	leviathan = "Leviathan",
}
local big_d_base = localization.descriptions.Joker.j_hnds_big_d
for suffix, name in pairs(big_d_alias_names) do
	local text = {}
	for index, line in ipairs(big_d_base.text) do text[index] = line end
	localization.descriptions.Joker["j_hnds_big_d_" .. suffix] = {
		name = name,
		text = text,
	}
end

local vanilla_tweaks_config = hnds_config
	or (SMODS and SMODS.Mods and SMODS.Mods.HandsomeDevils and SMODS.Mods.HandsomeDevils.config)
	or (SMODS and SMODS.current_mod and SMODS.current_mod.config)
if HNDS and HNDS.vanilla_tweaks_loaded == false then
	local joker_keys = {
		"j_matador", "j_superposition", "j_splash", "j_flower_pot",
		"j_mail", "j_stone", "j_greedy_joker", "j_lusty_joker",
		"j_wrathful_joker", "j_gluttenous_joker", "j_throwback",
		"j_ring_master", "j_hiker", "j_hanging_chad",
	}
	for _, key in ipairs(joker_keys) do
		localization.descriptions.Joker[key] = nil
	end
	localization.descriptions.Spectral.c_black_hole = nil
	localization.descriptions.Enhanced.m_wild = nil
	localization.descriptions.Tag.tag_juggle = nil
	localization.descriptions.Tag.tag_boss = nil
	localization.descriptions.Tag.tag_ethereal = nil
end

return HNDS and HNDS.filter_vanilla_tweak_localization and HNDS.filter_vanilla_tweak_localization(localization) or localization
