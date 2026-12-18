--!strict
-- Left Drawer Social Systems: 7-Day Login, Fortune Wheel, Mailbox & Combat Manual (IMG_4884)

local Types = require(script.Parent.Types)

local DrawerConfig = {}

export type LoginRewardDef = {
	day: number,
	title: string,
	summary: string,
	gems: number?,
	gold: number?,
	lanternCharges: number?,
	petTickets: number?,
	skillTickets: number?,
	hammers: number?,
	sealStones: number?,
	essence: number?,
}

export type WheelPrizeDef = {
	idx: number,
	label: string,
	hex: string,
	weight: number,
	gems: number?,
	gold: number?,
	lanternCharges: number?,
	petTickets: number?,
	skillTickets: number?,
	hammers: number?,
	sealStones: number?,
}

DrawerConfig.FREE_SPINS_PER_DAY = 2
DrawerConfig.GEM_SPIN_COST = 60

DrawerConfig.LOGIN_7_REWARDS = {
	{ day = 1, title = "Jour 1", summary = "+120 💎 & +10 Lampes", gems = 120, lanternCharges = 10 },
	{ day = 2, title = "Jour 2", summary = "+5 Tickets Acolyte", petTickets = 5 },
	{ day = 3, title = "Jour 3", summary = "+15 Marteaux Divins", hammers = 15 },
	{ day = 4, title = "Jour 4", summary = "+5 T.Sorts & +2 Pierres", skillTickets = 5, sealStones = 2 },
	{ day = 5, title = "Jour 5", summary = "+200 💎 & +150 Essence", gems = 200, essence = 150 },
	{ day = 6, title = "Jour 6", summary = "+8 T.Pets & +8 T.Sorts", petTickets = 8, skillTickets = 8 },
	{ day = 7, title = "Jour 7", summary = "+500 💎, +10 T.Pets & +4 Pierres", gems = 500, petTickets = 10, sealStones = 4 },
} :: { LoginRewardDef }

DrawerConfig.WHEEL_PRIZES = {
	{ idx = 1, label = "+100 💎", hex = "#38BDF8", weight = 18, gems = 100 },
	{ idx = 2, label = "+12 Lampes", hex = "#A855F7", weight = 18, lanternCharges = 12 },
	{ idx = 3, label = "+2 Pierres", hex = "#F59E0B", weight = 12, sealStones = 2 },
	{ idx = 4, label = "+4 T.Pets", hex = "#22C55E", weight = 16, petTickets = 4 },
	{ idx = 5, label = "+4 T.Sorts", hex = "#EC4899", weight = 16, skillTickets = 4 },
	{ idx = 6, label = "+10 Marteaux", hex = "#FB923C", weight = 12, hammers = 10 },
	{ idx = 7, label = "+650 Or", hex = "#FACC15", weight = 16, gold = 650 },
	{ idx = 8, label = "JACKPOT +350 💎", hex = "#EF4444", weight = 5, gems = 350 },
} :: { WheelPrizeDef }

function DrawerConfig.getTodayKey(): number
	return math.floor(os.time() / 86400)
end

function DrawerConfig.rollWheelPrize(): WheelPrizeDef
	local total = 0
	for _, p in DrawerConfig.WHEEL_PRIZES do
		total += p.weight
	end
	local roll = math.random() * total
	local acc = 0
	for _, p in DrawerConfig.WHEEL_PRIZES do
		acc += p.weight
		if roll <= acc then
			return p
		end
	end
	return DrawerConfig.WHEEL_PRIZES[1]
end

function DrawerConfig.createStarterSocial(): Types.SocialDrawerState
	return {
		mails = {
			{
				id = "mail_welcome",
				title = "Cadeau de Bienvenue Champignon",
				sender = "Conseil de Kinoko",
				body = "Bienvenue aventurier ! Voici un coffre de démarrage pour frotter votre Lanterne et invoquer vos premiers alliés.",
				gems = 180,
				lanternCharges = 12,
				petTickets = 3,
				claimed = false,
			},
			{
				id = "mail_cloud",
				title = "Bonus Serveur Cloud",
				sender = "Intendant Royal",
				body = "Compensation d'entretien et dotation d'Or & Marteaux pour forger votre premier Artéfact.",
				gold = 500,
				hammers = 10,
				skillTickets = 3,
				claimed = false,
			},
			{
				id = "mail_temple",
				title = "Offrande Temple des Flammes",
				sender = "Archimage Ignis",
				body = "Des Pierres de Sceau et de l'Essence pour enchanter la Roue dorée de votre Artéfact !",
				sealStones = 3,
				essence = 120,
				claimed = false,
			},
		},
		loginDaysClaimed = 0,
		lastLoginClaimDay = 0,
		wheelDay = 0,
		wheelSpinsUsed = 0,
		lastWheelPrizeIdx = nil,
	}
end

function DrawerConfig.reconcileSocial(raw: any): Types.SocialDrawerState
	local def = DrawerConfig.createStarterSocial()
	if typeof(raw) ~= "table" then
		return def
	end
	local mailsOut: { Types.MailItem } = {}
	if typeof(raw.mails) == "table" and #raw.mails > 0 then
		for _, m in raw.mails do
			if typeof(m) == "table" and typeof(m.id) == "string" and typeof(m.title) == "string" then
				table.insert(mailsOut, m :: Types.MailItem)
			end
		end
	end
	if #mailsOut == 0 then
		mailsOut = def.mails
	end
	return {
		mails = mailsOut,
		loginDaysClaimed = math.clamp(math.floor(raw.loginDaysClaimed or 0), 0, 7),
		lastLoginClaimDay = math.max(0, math.floor(raw.lastLoginClaimDay or 0)),
		wheelDay = math.max(0, math.floor(raw.wheelDay or 0)),
		wheelSpinsUsed = math.max(0, math.floor(raw.wheelSpinsUsed or 0)),
		lastWheelPrizeIdx = if typeof(raw.lastWheelPrizeIdx) == "number" then raw.lastWheelPrizeIdx else nil,
	}
end

function DrawerConfig.countNotifications(social: Types.SocialDrawerState?): { mail: number, login7: boolean, wheel: number, total: number }
	if not social then
		return { mail = 0, login7 = false, wheel = 0, total = 0 }
	end
	local mailN = 0
	for _, m in social.mails do
		if not m.claimed then
			mailN += 1
		end
	end
	local today = DrawerConfig.getTodayKey()
	local loginReady = social.loginDaysClaimed < 7 and social.lastLoginClaimDay ~= today
	local usedToday = if social.wheelDay == today then social.wheelSpinsUsed else 0
	local wheelLeft = math.max(0, DrawerConfig.FREE_SPINS_PER_DAY - usedToday)
	local total = mailN + (if loginReady then 1 else 0) + wheelLeft
	return {
		mail = mailN,
		login7 = loginReady,
		wheel = wheelLeft,
		total = total,
	}
end

return DrawerConfig
