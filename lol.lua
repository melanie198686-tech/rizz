-- CHAT HAXXXXX (client-sided fake chat)
local Players = game:GetService("Players")
local TextChatService = game:GetService("TextChatService")
local StarterGui = game:GetService("StarterGui")
local UIS = game:GetService("UserInputService")
local CoreGui = game:GetService("CoreGui")
local lp = Players.LocalPlayer

pcall(function()
	for _, p in ipairs({CoreGui, lp:WaitForChild("PlayerGui")}) do
		local old = p:FindFirstChild("CHAT_HAXXXXX")
		if old then old:Destroy() end
	end
end)

local sg = Instance.new("ScreenGui")
sg.Name = "CHAT_HAXXXXX"
sg.ResetOnSpawn = false
sg.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
local ok = pcall(function()
	sg.Parent = (gethui and gethui()) or CoreGui
end)
if not ok or not sg.Parent then sg.Parent = lp:WaitForChild("PlayerGui") end

local BG = Color3.fromRGB(30, 30, 32)
local FIELD = Color3.fromRGB(37, 37, 39)
local BLUE = Color3.fromRGB(0, 51, 160)
local WHITE = Color3.fromRGB(255, 255, 255)

local main = Instance.new("Frame")
main.Name = "Main"
main.Size = UDim2.new(0, 480, 0, 146)
main.Position = UDim2.new(0.5, -240, 0.5, -73)
main.BackgroundColor3 = BG
main.BorderSizePixel = 0
main.Active = true
main.Parent = sg

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, 0, 0, 27)
title.BackgroundTransparency = 1
title.Text = "CHAT HAXXXXX"
title.TextColor3 = WHITE
title.Font = Enum.Font.SourceSans
title.TextSize = 24
title.Parent = main

local line = Instance.new("Frame")
line.Size = UDim2.new(1, 0, 0, 9)
line.Position = UDim2.new(0, 0, 0, 27)
line.BackgroundColor3 = BLUE
line.BorderSizePixel = 0
line.Parent = main

local close = Instance.new("TextButton")
close.Name = "Close"
close.Size = UDim2.new(0, 27, 0, 27)
close.Position = UDim2.new(1, -27, 0, 0)
close.BackgroundColor3 = Color3.fromRGB(110, 10, 14)
close.BorderSizePixel = 0
close.Text = "X"
close.TextColor3 = WHITE
close.Font = Enum.Font.SourceSansBold
close.TextSize = 20
close.AutoButtonColor = true
close.ZIndex = 3
close.Parent = main

local function label(text, y)
	local l = Instance.new("TextLabel")
	l.Size = UDim2.new(0, 92, 0, 30)
	l.Position = UDim2.new(0, 0, 0, y)
	l.BackgroundTransparency = 1
	l.Text = text
	l.TextColor3 = WHITE
	l.Font = Enum.Font.SourceSans
	l.TextSize = 22
	l.TextXAlignment = Enum.TextXAlignment.Left
	l.Parent = main
	return l
end

local function box(y)
	local t = Instance.new("TextBox")
	t.Size = UDim2.new(0, 247, 0, 30)
	t.Position = UDim2.new(0, 93, 0, y)
	t.BackgroundColor3 = FIELD
	t.BorderSizePixel = 0
	t.Text = ""
	t.PlaceholderText = ""
	t.TextColor3 = WHITE
	t.Font = Enum.Font.SourceSans
	t.TextSize = 24
	t.TextXAlignment = Enum.TextXAlignment.Left
	t.ClearTextOnFocus = false
	t.Parent = main
	return t
end

local l1 = label("Username:", 54)
local l2 = label("ChatHaxx:", 92)
l1.Position = UDim2.new(0, 0, 0, 54)
local userBox = box(54)
local msgBox = box(92)

local send = Instance.new("TextButton")
send.Size = UDim2.new(0, 90, 0, 44)
send.Position = UDim2.new(0, 362, 0, 72)
send.BackgroundColor3 = FIELD
send.BorderSizePixel = 0
send.Text = "Send"
send.TextColor3 = Color3.fromRGB(8, 8, 8)
send.Font = Enum.Font.Oswald
send.TextSize = 26
send.AutoButtonColor = false
send.Parent = main

-- drag
local dragConn
do
	local dragging, start, startPos
	main.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, start, startPos = true, i.Position, main.Position
			i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then dragging = false end
			end)
		end
	end)
	dragConn = UIS.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - start
			main.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

-- helpers
local nameColors = {
	Color3.fromRGB(253, 41, 67), Color3.fromRGB(1, 162, 255), Color3.fromRGB(2, 184, 87),
	BrickColor.new("Bright violet").Color, BrickColor.new("Bright orange").Color,
	BrickColor.new("Bright yellow").Color, BrickColor.new("Light reddish violet").Color,
	BrickColor.new("Brick yellow").Color,
}
local function nameColor(name)
	local v = 0
	for i = 1, #name do
		local c = name:byte(i)
		local f = (#name - i) % 4
		v = v + (((#name % 2) == 1) and c or -c) * (2 ^ f)
	end
	return nameColors[(math.floor(v) % #nameColors) + 1]
end

local function findPlayer(text)
	text = text:lower()
	if text == "" then return nil end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Name:lower() == text or p.DisplayName:lower() == text then return p end
	end
	for _, p in ipairs(Players:GetPlayers()) do
		if p.Name:lower():find(text, 1, true) or p.DisplayName:lower():find(text, 1, true) then return p end
	end
end

local function esc(s)
	return (s:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
end

local function fakeChat(target, message)
	local shownName = target.DisplayName
	local col = nameColor(target.Name)

	if TextChatService.ChatVersion == Enum.ChatVersion.TextChatService then
		local ch = TextChatService:FindFirstChild("TextChannels")
		ch = ch and (ch:FindFirstChild("RBXGeneral") or ch:FindFirstChildWhichIsA("TextChannel"))
		if ch then
			ch:DisplaySystemMessage(string.format(
				'<font color="#%s"><b>%s:</b></font> %s',
				col:ToHex(), esc(shownName), esc(message)
			))
		end
	else
		StarterGui:SetCore("ChatMakeSystemMessage", {
			Text = shownName .. ": " .. message,
			Color = col,
			Font = Enum.Font.SourceSansBold,
			TextSize = 18,
		})
	end

	if target.Character and target.Character:FindFirstChild("Head") then
		pcall(function()
			game:GetService("Chat"):Chat(target.Character.Head, message, Enum.ChatColor.White)
		end)
	end
end

-- #### censor: the whole word gets replaced, like Roblox's filter (EN + DE)
local badWords = {
	-- english
	"fuck", "shit", "bitch", "asshole", "dick", "cock", "pussy", "cunt",
	"bastard", "slut", "whore", "nigg", "fag", "retard", "damn", "crap", "piss",
	"stfu", "dumbass",
	-- deutsch
	"scheiß", "scheiss", "arschloch", "fotze", "hurensohn", "hure", "wichser",
	"schlampe", "fick", "verpiss", "kacke", "mistkerl", "spast", "behindert",
	"missgeburt", "drecksau", "vollidiot", "wixer",
}
local exactOnly = { ass = true, wtf = true, tf = true, arsch = true, fresse = true, mist = true }

local WORD = "[%w'\128-\255]+" -- keeps umlauts / ß inside one word

local function isBad(word)
	local w = word:lower()
	if exactOnly[w] then return true end
	for _, b in ipairs(badWords) do
		if w:find(b, 1, true) then return true end
	end
	return false
end

local function censor(text)
	local hit = false
	local out = text:gsub(WORD, function(word)
		if isBad(word) then
			hit = true
			return string.rep("#", utf8.len(word) or #word)
		end
	end)
	return out, hit
end

-- language detection (German / English only)
local function toSet(str)
	local t = {}
	for w in str:gmatch("%S+") do t[w] = true end
	return t
end
local deWords = toSet([[ich du er wir ihr nicht und der die das ist ein eine einen warum wieso wie wo wer bist
bin sind habe hast mein meine meinen dein deine freunde freund hass hasse hasst aber doch mal ja nein ey alter
digga halt kein keine mit von zu auf für bitte danke dumm dumme dummer dummes du's was's gar auch noch schon
nur jetzt heute morgen hallo moin sehr echt ganz bruder krass geil ]])
local enWords = toSet([[i you the is are am my your and to a of it that this what why how hate friends friend
not dont don't im i'm u ur with for lol was have has be do just like so but he she we they in on at me him her
yes no stop shut up omg bro dude man hey hi]])

local function detectLang(text)
	local l = text:lower()
	local de, en = 0, 0
	for _, c in ipairs({ "ä", "ö", "ü", "ß" }) do
		if l:find(c, 1, true) then de = de + 2 end
	end
	for w in l:gmatch(WORD) do
		if deWords[w] then de = de + 1 elseif enWords[w] then en = en + 1 end
	end
	return de > en and "de" or "en"
end

-- random other player reacts (one at a time, no repeating lines)
local function makeBag(lines)
	local order, idx, last = {}, 1, nil
	local function shuffle()
		order = {}
		for _, l in ipairs(lines) do table.insert(order, l) end
		for i = #order, 2, -1 do
			local j = math.random(i)
			order[i], order[j] = order[j], order[i]
		end
		if last and order[1] == last and #order > 1 then
			order[1], order[2] = order[2], order[1]
		end
		idx = 1
	end
	shuffle()
	return function()
		if idx > #order then shuffle() end
		local l = order[idx]
		idx = idx + 1
		last = l
		return l
	end
end

local bags = {
	en = {
		censor = makeBag({
			"sorry i dont speak censor", "all i see is ####", "bro said ####",
			"i cant read that lol", "what did you even say", "OK NOPE IM REPORTING YOU FOR SWEARING",
			"mods are gonna get you", "bro really just said that", "language!!",
			"reporting you rn", "watch your mouth", "yo chill with the swearing",
			"ur getting banned for that", "imagine getting filtered", "lmao the filter got you",
			"nah that was crazy", "i saw that", "censor moment",
		}),
		hate = makeBag({
			"why do u hate them?", "wait why do you hate them", "what?", "bro what happened",
			"what did they do", "damn what did they do to you", "u ok?", "why u hate her?", "why do u hate him",
		}),
		generic = makeBag({
			"what?", "wait what", "bro what", "huh?", "lol", "??", "ok...", "fr?",
			"why", "bruh", "lmaooo", "wdym", "no way", "ok and?",
		}),
	},
	de = {
		censor = makeBag({
			"sorry ich spreche kein zensur", "ich seh nur ####", "alter hast du das echt gerade gesagt",
			"OK NEIN ICH MELDE DICH FÜR BELEIDIGUNG", "achte auf deine wortwahl", "ey chill mal mit den schimpfwörtern",
			"gleich wirst du gebannt", "lmao der filter hat dich erwischt", "ich melde dich jetzt",
			"sprache!!", "digga was sagst du da", "das hab ich gesehen", "so ein ton hier",
			"ich kann das nicht lesen lol", "krass wie du redest", "zensur moment",
		}),
		hate = makeBag({
			"warum hasst du sie?", "warte warum hasst du die?", "was?", "alter was ist passiert",
			"was haben die dir getan", "alles ok bei dir?", "warum hasst du sie so?", "warum hasst du ihn?",
		}),
		generic = makeBag({
			"was?", "warte was", "alter was", "hä?", "lol", "??", "ok...", "echt?",
			"warum", "digga", "lmaooo", "wie meinst du das", "krass", "ok und?",
		}),
	},
}

bags.en.deny = makeBag({
	"WHAT THAT WASNT ME", "bro i didnt say that", "WHAT?? i never typed that",
	"that wasnt me!!", "guys that wasnt me i swear", "WHO SAID THAT",
})
bags.en.ignore = makeBag({
	"just ignore the hacker", "ignore him hes chat hacking", "its a chat hacker dont listen",
	"lol someone is hacking the chat", "js ignore the hacker",
})
bags.de.deny = makeBag({
	"WAS DAS WAR ICH NICHT", "alter ich hab das nicht gesagt", "WAS?? das hab ich nie geschrieben",
	"das war ich nicht!!", "leute das war ich nicht ehrlich", "WER HAT DAS GESCHRIEBEN",
})
bags.de.ignore = makeBag({
	"ignorier den hacker einfach", "ignoriert ihn das ist ein hacker", "das ist nur ein chat hacker",
	"jemand hackt den chat lol", "einfach den hacker ignorieren",
})

local censorDelays = { 5, 7, 10 }
local busy = false -- only one person talks at a time

local function pickReplier(target)
	local pool = {}
	for _, p in ipairs(Players:GetPlayers()) do
		if p ~= lp and p ~= target then table.insert(pool, p) end
	end
	if #pool == 0 then return nil end
	return pool[math.random(#pool)]
end

-- rare typos on fake messages (swap / drop a letter)
local function typo(text)
	if math.random() > 0.12 then return text end
	local words = {}
	for st, w, en in text:gmatch("()([%a]+)()") do
		if #w >= 3 then table.insert(words, { st, w, en }) end
	end
	if #words == 0 then return text end
	local pick = words[math.random(#words)]
	local st, w, en = pick[1], pick[2], pick[3]
	local i = math.random(1, #w - 1)
	local new
	if math.random() < 0.6 then
		new = w:sub(1, i - 1) .. w:sub(i + 1, i + 1) .. w:sub(i, i) .. w:sub(i + 2) -- swap: the -> hte
	else
		new = w:sub(1, i - 1) .. w:sub(i + 1) -- drop a letter
	end
	return text:sub(1, st - 1) .. new .. text:sub(en)
end

local function say(player, line)
	if sg.Parent and player and player.Parent then
		fakeChat(player, typo(line))
	end
end

local function maybeReply(target, msg, wasCensored)
	if busy then return end
	local lang = bags[detectLang(msg)]
	local bag, chance, delay
	if wasCensored then
		bag, chance = lang.censor, 0.7
		delay = censorDelays[math.random(#censorDelays)] + math.random() * 0.5
	else
		local l = msg:lower()
		local hates = l:find("hate", 1, true) or l:find("hasse", 1, true) or l:find("hasst", 1, true)
		bag = hates and lang.hate or lang.generic
		chance, delay = 0.35, 2 + math.random() * 0.5
	end
	if math.random() > chance then return end
	local replier = pickReplier(target)
	if not replier then return end
	busy = true
	task.spawn(function()
		task.wait(delay)
		say(replier, bag())
		-- sometimes the named player answers: "that wasnt me"
		if target ~= lp and math.random() < 0.4 then
			task.wait(2 + math.random() * 1.5)
			say(target, lang.deny())
			-- and sometimes someone says to ignore the hacker
			if math.random() < 0.4 then
				task.wait(2 + math.random() * 1.5)
				say(pickReplier(target) or replier, lang.ignore())
			end
		end
		busy = false
	end)
end

send.MouseButton1Click:Connect(function()
	local msg = msgBox.Text
	if msg == "" then return end
	local target = findPlayer(userBox.Text)
	if not target then return end -- unknown name: do nothing
	local shown, hit = censor(msg)
	fakeChat(target, shown) -- text stays in the box
	maybeReply(target, msg, hit)
end)

close.MouseButton1Click:Connect(function()
	if dragConn then dragConn:Disconnect() end
	sg:Destroy()
end)
