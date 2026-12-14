-- Реплики перед ходами, переписаны дословно с записи 1080p (Gerson_The_Hammer_of_Justice...).
-- Время = когда страница дописана в ролике. "G" = Герсон, "S" = Сьюзи. Переносы строк как в пузыре.
return {
    intro = {
        {"S", "So you got moves,\nso what?"},
        {"S", "You're facing a hero.\nThere isn't anything\nthat's gonna stand\nin our way."},
        {"G", "So the story goes,\nso the story goes."},
        {"G", "But ain't every story\nbetter with a little\ntwist?"},
    },
    shield_lesson = {
        {"S", "H... huh?\nSomething\nfeels... off..."},
        {"G", "You won't\nlearn anything\nrunnin' away,\ny'know!"},
        {"G", "If you've got\nguts, let's see\nhow you deal\nfacing everything\nhead-on!!"},
        {"S", "(Kris, help\nme out!)"},
    },
    green_rules = {
        {"G", "As long as you're GREEN,\nyou can't run away!"},
        {"G", "Unless you FACE DANGER\nHEAD ON... These bullets\nwill do you in!"},
    },
    -- по одной сцене перед каждым следующим ходом, по порядку
    story = {
        { -- 151.6-154.7
            {"G", "Did you ever hear\nthat old tale?"},
            {"G", "Yes, the old tale,\nbased upon the\nprophecy..."},
            {"G", "Lord of the Hammer."},
            {"S", "Think I heard about it.\nWhat happens?"},
        },
        { -- 167.5-169.2
            {"G", "Chapter 1\nThe March of\nthe Dark King."},
            {"G", "The heroes defeat\nthe king and\nstop the dragon."},
        },
        { -- 185.6-187.6
            {"G", "Chapter 2\nThe City of\nthe Shining."},
            {"G", "The heroes do\nbattle in chariots\nto save the Queen."},
        },
        { -- 204.0-206.1
            {"G", "Chapter 3, The\nIsles of\nNorthernlight."},
            {"G", "The heroes travel\namong the islands\nand catch a glimpse\nof a lost land."},
        },
        { -- 226.9-228.7
            {"G", "Chapter 4, The\nTrials of the\nHoly Hammer."},
            {"G", "A great smith gives\nthe heroes a\nterrible weapon."},
        },
        { -- 248.6-249.9
            {"G", "Chapter 5, The\nField of Pink\nand Gold."},
            {"G", "The vast garden is\ncharred in an inferno\nof jealousy."},
        },
        { -- 263.5-269.2
            {"G", "...What happens next?"}, -- 263.7-264.1: хвост пузыря к Герсону, отдельного "..." нет
            {"G", "Geheheh! Who knows?"},
            {"G", "There was only one more\nchapter... After that,"},
            {"G", "It all stopped."},
        },
        { -- 285.3-290.4
            {"G", "That next book, it\nnever did get written."},
            {"G", "The story, it became so\ngrand, so overwhelming,"},
            {"G", "Some say it swallowed up\nthe author himself."},
        },
        { -- 307.6-311.3
            {"G", "The ones who could write\nthe next, the youth,\nthe pen was lying\nthere for them to\npick up."},
            {"G", "...they never did."},
        },
        { -- 327.3-332.6
            {"G", "But you, my dear?\nI see a story lit\nup in your eyes..."},
            {"G", "Burnin' bright...\nBurnin' black.\nBurnin' up\neverything."},
        },
        { -- 350.6-354.7
            {"G", "The bell's ringin' now.\nSeems we've reached\nthe final rounds."},
            {"G", "No, how do you want\nit to end?"},
        },
        { -- 372.7-378.8
            {"S", "An ending, huh..."},
            {"S", "I wouldn't have an\nending!"},
            {"S", "It's just better if\nstuff just...\ngoes on forever, right?"},
        },
        { -- 398.6-403.4
            {"G", "Gah ha ha ha\nha ha ha!!! Well\nain't that somethin'."},
            {"G", "At this late hour,\nwith the bells ringing\nout their justice."},
            {"G", "You choose eternity."},
        },
    },
    -- перед последней атакой (422.1-433.1)
    finale = {
        {"G", "But... there is one\nthing that can\noverwrite the dark."},
        {"G", "A white pen,\nknown as hope."},
        {"G", "Miss! I believe...\nthis is what you hold."},
        {"S", "Me? Nah, Kris\nhas the pen."},
        {"S", "My weapon's like a\nhairbrush or something."}, -- 428.4-429.6
        {"G", "Geh-hahahahaha!\nIs that so?\nIs that SO???"},      -- 430.0-431.2
        {"S", "Yep.\nNow shut up\nand give me\nthat axe!"},
    },
    -- после последней атаки (455.7-465.8)
    ending = {
        {"S", "..."},
        {"S", "... Alright,\nI figured it out."},
        {"S", "You wanna see what\nI got, then..."},
        {"S", "Take THIS!!!"},
    },
    ending_gerson = "Ha, ya missed.",
}
