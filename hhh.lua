-- vyro dns lagger · neon + hard lag + fast recover
-- full combined · stronger lag · snappy deactivate

local Players           = game:GetService("Players")
local UserInputService  = game:GetService("UserInputService")
local RunService        = game:GetService("RunService")
local HttpService       = game:GetService("HttpService")
local Workspace         = game:GetService("Workspace")
local CoreGuiService    = game:GetService("CoreGui")

local function integrityCheck()
	local isfh = isfunctionhooked
	if type(isfh) ~= "function" and type(syn) == "table" then isfh = syn.isfunctionhooked end
	local isCC = iscclosure
	local watched = {}
	local function add(fn) if type(fn) == "function" then watched[#watched + 1] = fn end end
	add(loadstring) add(Instance.new) add(game.GetService) add(game.FindFirstChild)
	local okRe, re = pcall(Instance.new, "RemoteEvent")
	if okRe and typeof(re) == "Instance" then add(re.FireServer) pcall(function() re:Destroy() end) end
	if type(isfh) == "function" then
		for _, fn in ipairs(watched) do
			local ok, hooked = pcall(isfh, fn)
			if ok and hooked == true then return false end
		end
	end
	if type(isCC) == "function" then
		local natives = { Instance.new, game.GetService, game.FindFirstChild }
		local okRe2, re2 = pcall(Instance.new, "RemoteEvent")
		if okRe2 and typeof(re2) == "Instance" then natives[#natives + 1] = re2.FireServer pcall(function() re2:Destroy() end) end
		for _, fn in ipairs(natives) do
			if type(fn) == "function" then
				local ok, isC = pcall(isCC, fn)
				if ok and isC == false then return false end
			end
		end
	end
	if type(getrawmetatable) == "function" and type(isCC) == "function" then
		local okMt, mt = pcall(getrawmetatable, game)
		if okMt and type(mt) == "table" then
			local nc = rawget(mt, "__namecall")
			if type(nc) == "function" then
				local okC, isC = pcall(isCC, nc)
				if okC and isC == false then return false end
			end
		end
	end
	return true
end
if not integrityCheck() then return end

local function randName()
	local alpha = "abcdefghijklmnopqrstuvwxyzABCDEFGHIJKLMNOPQRSTUVWXYZ0123456789"
	local t = {}
	for i = 1, 12 do local k = math.random(1, #alpha) t[i] = string.sub(alpha, k, k) end
	return table.concat(t)
end

local LocalPlayer = Players.LocalPlayer
local playerGui   = LocalPlayer:WaitForChild("PlayerGui")
local function hostGui()
	local ok, h = pcall(function() return gethui() end)
	if ok and typeof(h) == "Instance" then return h end
	return playerGui
end

local ENV = (type(getgenv) == "function") and getgenv() or _G
do
	local prev = ENV.__vyro_gui
	if typeof(prev) == "Instance" then pcall(function() prev:Destroy() end) end
	local prevBar = ENV.__vyro_grab_bar
	if typeof(prevBar) == "Instance" then pcall(function() prevBar:Destroy() end) end
end

-- ============================================================
-- HARD LAG ENGINE + FAST RECOVER
-- ============================================================
local Engine = {}
Engine.running   = false
Engine.thread    = nil
Engine.remote    = nil
Engine.fires     = 0
Engine.lastError = nil
Engine.power     = 4200000
Engine.delay     = 0.09
Engine.custom    = 0.08
Engine.customPower = 4200000
Engine.carryDelay  = 0.055
Engine.carryPower  = 5200000
Engine.method    = 2
Engine.autoCarry = false
Engine.carry     = false
Engine.streamer  = false
Engine.autoGrab  = false
Engine.cframeWalk= false
Engine.selfProtect = true
Engine.maxPing   = 240
Engine.protectPower = 2200000
Engine.protectDelay = 0.22
Engine._protectUntil = 0
Engine.cache     = nil
Engine.cacheKey  = nil
Engine.burst     = 3
Engine.recoverUntil = 0

local DELAY_MIN, DELAY_MAX = 0.01, 10
local POWER_MIN, POWER_MAX = 100000, 50000000

local function getRemote()
	local NAME = "c6425381-a7ec-4433-aaf9-4992e641a82c"
	local KIND = "auto"
	local IDENTITY = 8
	local MEMORY_CATEGORY = "Packages.Net"
	local TIMEOUT = 13
	local ORDER = { "RemoteEvent", "RemoteFunction", "UnreliableRemoteEvent" }
	local store = getgenv and select(2, pcall(getgenv)) or nil
	local cacheKey = NAME .. "/" .. KIND
	if type(store) == "table" then
		local hit = rawget(store, "__getRemoteCache")
		if type(hit) == "table" and hit[cacheKey] then return hit[cacheKey].name, hit[cacheKey].remote end
	end
	local setIdentity = setthreadidentity or setidentity or set_thread_identity
	local getIdentity = getthreadidentity or getidentity or get_thread_identity
	local BLOCK = {"cloneref","getrenv","getgenv","getreg","getgc","getupvalues","getupvalue","setupvalue","getconstants","getproto","getnamecallmethod","setnamecallmethod","superflow_bytecode","hookfunction","hookmetamethod","newcclosure","clonefunction","getrawmetatable","setrawmetatable","setreadonly","isreadonly","getsenv","getcallingscript","getscriptclosure","getinstances","getnilinstances","getloadedmodules","getconnections","firesignal","checkcaller","islclosure","iscclosure","setthreadidentity","getthreadidentity","request","http_request","setclipboard","writefile","readfile","listfiles","loadstring","decompile","saveinstance","gethui","identifyexecutor","syn"}
	local STANDARD = {"assert","error","pcall","xpcall","select","type","typeof","tostring","tonumber","ipairs","pairs","next","rawget","rawset","rawequal","setmetatable","getmetatable","unpack","print","warn","require","getfenv","setfenv","string","table","math","os","coroutine","debug","bit32","buffer","utf8","task","game","workspace","Instance","Enum","Vector2","Vector3","CFrame","Color3","UDim","UDim2","Ray","TweenInfo","NumberRange","Random","DateTime","tick","time","wait","spawn"}
	local function dirtyNames(env)
		local found = {}
		for _, key in ipairs(BLOCK) do
			local ok, value = pcall(function() return env[key] end)
			if ok and value ~= nil then table.insert(found, key) end
		end
		return found
	end
	local cleanEnv
	do
		local renv
		if getrenv then local ok, env = pcall(getrenv) if ok and type(env) == "table" then renv = env end end
		if renv and #dirtyNames(renv) == 0 then cleanEnv = renv
		else
			local source = renv or (getgenv and getgenv()) or _G
			local env = {}
			pcall(function() for key, value in pairs(source) do env[key] = value end end)
			for _, key in ipairs(STANDARD) do if env[key] == nil then local ok, value = pcall(function() return source[key] end) if ok then env[key] = value end end end
			for _, key in ipairs(BLOCK) do env[key] = nil end
			env._G = env env.shared = {} env.script = nil
			for _, key in ipairs({"pcall","getfenv","type","typeof","table","string"}) do if env[key] == nil then env = nil break end end
			cleanEnv = env
		end
	end
	if not cleanEnv then return nil, "no usable clean environment" end
	local function scrub(fn) if setfenv then pcall(setfenv, fn, cleanEnv) end return fn end
	local function onCleanThread(fn)
		local out, failure, finished
		local callerIdentity
		if getIdentity then local ok, value = pcall(getIdentity) if ok and type(value) == "number" then callerIdentity = value end end
		local function restore() if setIdentity and callerIdentity then pcall(setIdentity, callerIdentity) end end
		local body = function()
			if setIdentity then pcall(setIdentity, IDENTITY) end
			if setfenv then pcall(setfenv, 0, cleanEnv) end
			if debug and debug.setmemorycategory then pcall(debug.setmemorycategory, MEMORY_CATEGORY) end
			local ok, result = pcall(fn)
			if ok then out = result else failure = result end
			finished = true
		end
		scrub(body)
		local thread = coroutine.create(body)
		local resumed, err = coroutine.resume(thread)
		restore()
		if not resumed then return nil, tostring(err) end
		local waited = 0
		while not finished and waited < TIMEOUT do task.wait(0.05) waited += 0.05 restore() end
		restore()
		if not finished then return nil, "no answer after " .. TIMEOUT .. "s" end
		return out, failure
	end
	local function looksLikeNet(value)
		if type(value) ~= "table" then return false end
		local ok, result = pcall(function() return type(rawget(value, "RemoteEvent")) == "function" and type(rawget(value, "RemoteFunction")) == "function" end)
		return ok and result == true
	end
	local Net
	if getgc then
		local ok, objects = pcall(getgc, true)
		if ok and type(objects) == "table" then for _, obj in ipairs(objects) do if looksLikeNet(obj) then Net = obj break end end end
	end
	if not Net then
		local packages = game:GetService("ReplicatedStorage"):FindFirstChild("Packages")
		local module = packages and packages:FindFirstChild("Net")
		if not module then return nil, "ReplicatedStorage.Packages.Net is not here" end
		local require1 = function() return require(module) end
		scrub(require1)
		local result = onCleanThread(require1)
		if not looksLikeNet(result) then return nil, "could not get a working Net table" end
		Net = result
	end
	local kinds = KIND == "auto" and ORDER or {KIND}
	local reasons = {}
	for _, kind in ipairs(kinds) do
		local getter = rawget(Net, kind)
		if type(getter) ~= "function" then table.insert(reasons, kind .. ": no such getter")
		else
			local call = function() return getter(Net, NAME) end
			scrub(call)
			local remote, failure = onCleanThread(call)
			if remote ~= nil then
				local full = tostring(remote)
				pcall(function() full = remote.Name end)
				if type(store) == "table" then
					local cache = rawget(store, "__getRemoteCache")
					if type(cache) ~= "table" then cache = {} pcall(function() store.__getRemoteCache = cache end) end
					cache[cacheKey] = { name = full, remote = remote }
				end
				return full, remote
			end
			table.insert(reasons, kind .. ": " .. tostring(failure))
		end
	end
	return nil, "no remote named " .. NAME .. " -- " .. table.concat(reasons, " | ")
end
if getgenv then getgenv().getRemote = getRemote end

local function resolveLegacy()
	local ok, r = pcall(function() return game.ReplicatedStorage.Packages.Net:GetChildren()[6] end)
	if ok and typeof(r) == "Instance" then return r end
	return nil
end
local function resolveHashed()
	local ok, _, remote = pcall(getRemote)
	if ok and typeof(remote) == "Instance" then return remote end
	return nil
end
local function resolveRemote() return resolveLegacy() or resolveHashed() end

Engine.resolving = false
local function tryResolveAsync()
	if Engine.resolving then return end
	Engine.resolving = true
	task.spawn(function()
		local r = resolveRemote()
		if r then Engine.remote = r end
		Engine.resolving = false
	end)
end

local function buildBuffer(n)
	local ok, b = pcall(function() return buffer.create(n) end)
	if ok and b then return b end
	return string.rep("\0", n)
end

function Engine.buildCurrent()
	local n = Engine.power
	local key = tostring(n)
	if Engine.cache ~= nil and Engine.cacheKey == key then return Engine.cache end
	Engine.cache = buildBuffer(n)
	Engine.cacheKey = key
	return Engine.cache
end

function Engine.fireOnce()
	if not Engine.remote then Engine.lastError = "no remote" return false end
	if os.clock() < (Engine.recoverUntil or 0) then return false end
	local effectivePower = Engine.power
	local skip = false
	if Engine.selfProtect then
		local pingMs = 0
		pcall(function() pingMs = math.floor((LocalPlayer:GetNetworkPing() or 0) * 1000 + 0.5) end)
		local now = os.clock()
		if pingMs >= Engine.maxPing then Engine._protectUntil = now + 1.2 end
		if now < Engine._protectUntil then
			if pingMs >= (Engine.maxPing + 90) then skip = true
			else effectivePower = math.min(effectivePower, Engine.protectPower) end
		end
	end
	if skip then return false end
	local payload = (effectivePower == Engine.power) and Engine.buildCurrent() or buildBuffer(effectivePower)
	if payload == nil then Engine.lastError = "no payload" return false end
	local shots = math.max(1, math.floor(Engine.burst or 1))
	local ok, err = pcall(function()
		for _ = 1, shots do Engine.remote:FireServer(payload) end
	end)
	if ok then Engine.fires += shots Engine.lastError = nil return true
	else Engine.lastError = tostring(err) return false end
end

function Engine.start()
	if Engine.running then return end
	Engine.recoverUntil = 0
	Engine.running = true
	tryResolveAsync()
	Engine.thread = task.spawn(function()
		while Engine.running do
			if Engine.remote then
				pcall(Engine.fireOnce)
				local waitTime = Engine.delay
				if Engine.selfProtect and os.clock() < (Engine._protectUntil or 0) then
					waitTime = math.max(waitTime, Engine.protectDelay)
				end
				if waitTime > 0 then task.wait(waitTime) else RunService.Heartbeat:Wait() end
			else
				tryResolveAsync()
				task.wait(0.18)
			end
		end
	end)
end

function Engine.stop()
	Engine.running = false
	if Engine.thread then pcall(task.cancel, Engine.thread) end
	Engine.thread = nil
	Engine.recoverUntil = os.clock() + 0.85
	Engine._protectUntil = 0
	Engine.cache = nil
	Engine.cacheKey = nil
end

-- ============================================================
-- NEON UI (compact + functional)
-- ============================================================
local L = {
	bg = Color3.fromRGB(8,9,13), panel = Color3.fromRGB(16,18,26), panel2 = Color3.fromRGB(20,22,32),
	stroke = Color3.fromRGB(36,40,56), field = Color3.fromRGB(10,11,16), fieldStroke = Color3.fromRGB(42,48,68),
	track = Color3.fromRGB(28,31,44), accent = Color3.fromRGB(0,220,255), accent2 = Color3.fromRGB(255,45,145),
	accentDeep = Color3.fromRGB(0,155,195), text = Color3.fromRGB(238,240,248), textDim = Color3.fromRGB(125,132,150),
	textMuted = Color3.fromRGB(85,92,112), off = Color3.fromRGB(50,54,68), good = Color3.fromRGB(45,235,145),
	bad = Color3.fromRGB(255,55,85), white = Color3.new(1,1,1), black = Color3.new(0,0,0),
	knobOff = Color3.fromRGB(130,136,155), knobOn = Color3.fromRGB(6,8,12)
}

local CARD_W, PADDING, HEADER_H = 292, 15, 58
local ROW_H, TOGGLE_H, SW_W, SW_H = 32, 44, 38, 20
local KNOB_D = SW_H - 6
local R_CARD, R_CTRL, R_FIELD = 13, 8, 6

local function make(class, props)
	local o = Instance.new(class)
	if o:IsA("GuiObject") then o.BorderSizePixel = 0 end
	if o:IsA("TextButton") then o.AutoButtonColor = false end
	local parent = nil
	for k,v in pairs(props) do if k == "Parent" then parent = v else o[k] = v end end
	if parent then o.Parent = parent end
	return o
end
local function corner(p, r) return make("UICorner", {CornerRadius = UDim.new(0, r or R_CTRL), Parent = p}) end
local function stroke(p, col, tr, th) return make("UIStroke", {Color = col, Transparency = tr or 0, Thickness = th or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border, Parent = p}) end

local screenGui = make("ScreenGui", {Name = randName(), ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, IgnoreGuiInset = true, DisplayOrder = 9999, Parent = hostGui()})
ENV.__vyro_gui = screenGui
task.spawn(function()
	while screenGui and screenGui.Parent do
		pcall(function() screenGui.Name = randName() for _,d in ipairs(screenGui:GetDescendants()) do d.Name = randName() end end)
		task.wait(0.05)
	end
end)

local card = make("Frame", {AnchorPoint = Vector2.new(0.5,0.5), Position = UDim2.new(0.5,0,0.5,0), Size = UDim2.new(0,CARD_W,0,380), BackgroundColor3 = L.panel, ClipsDescendants = true, Parent = screenGui})
corner(card, R_CARD)
stroke(card, L.stroke, 0.12, 1.1)
local topLine = make("Frame", {Size = UDim2.new(1,0,0,2), BackgroundColor3 = L.accent, Parent = card})
make("UIGradient", {Color = ColorSequence.new(L.accent, L.accent2), Rotation = 0, Parent = topLine})

local header = make("Frame", {Size = UDim2.new(1,0,0,HEADER_H), BackgroundTransparency = 1, Parent = card})
make("TextLabel", {Position = UDim2.new(0,0,0,8), Size = UDim2.new(1,0,0,22), BackgroundTransparency = 1, Text = "VYRO", TextColor3 = L.text, TextSize = 20, Font = Enum.Font.GothamBlack, TextXAlignment = Enum.TextXAlignment.Center, Parent = header})
make("TextLabel", {Position = UDim2.new(0,0,0,30), Size = UDim2.new(1,0,0,13), BackgroundTransparency = 1, Text = "dns lagger · hard", TextColor3 = L.accent, TextSize = 10, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Center, Parent = header})

local body = make("Frame", {Position = UDim2.new(0,0,0,HEADER_H), Size = UDim2.new(1,0,1,-HEADER_H), BackgroundTransparency = 1, Parent = card})
make("UIPadding", {PaddingTop = UDim.new(0,4), PaddingBottom = UDim.new(0,PADDING), PaddingLeft = UDim.new(0,PADDING), PaddingRight = UDim.new(0,PADDING), Parent = body})
local layout = make("UIListLayout", {FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder, Padding = UDim.new(0,8), Parent = body})

local function section(text, order)
	return make("TextLabel", {Size = UDim2.new(1,0,0,12), BackgroundTransparency = 1, Text = text, TextColor3 = L.textDim, TextSize = 10, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Left, LayoutOrder = order, Parent = body})
end

local function field(parent, size, pos, placeholder, unit)
	local w = make("Frame", {BackgroundColor3 = L.field, Size = size, Position = pos, Parent = parent})
	corner(w, R_FIELD)
	local st = stroke(w, L.fieldStroke, 0, 1)
	local box = make("TextBox", {Position = UDim2.new(0,9,0,0), Size = UDim2.new(1,-(15+(unit and 13 or 0)),1,0), BackgroundTransparency = 1, Text = "", PlaceholderText = placeholder or "", TextColor3 = L.text, PlaceholderColor3 = L.textMuted, TextSize = 12, Font = Enum.Font.Code, ClearTextOnFocus = false, Parent = w})
	if unit then make("TextLabel", {AnchorPoint = Vector2.new(1,0), Position = UDim2.new(1,-7,0,0), Size = UDim2.new(0,13,1,0), BackgroundTransparency = 1, Text = unit, TextColor3 = L.accent, TextSize = 10, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Right, Parent = w}) end
	box.Focused:Connect(function() st.Color = L.accent end)
	box.FocusLost:Connect(function() st.Color = L.fieldStroke end)
	return box
end

section("POWER  /  DELAY", 1)
local verRow = make("Frame", {Size = UDim2.new(1,0,0,ROW_H), BackgroundTransparency = 1, LayoutOrder = 2, Parent = body})
local powerBox = field(verRow, UDim2.new(0.5,-3,1,0), UDim2.new(0,0,0,0), "power", "M")
local delayBox = field(verRow, UDim2.new(0.5,-3,1,0), UDim2.new(0.5,3,0,0), "delay", "S")

section("ACTIVATE KEYBIND", 3)
local keyRow = make("TextButton", {Size = UDim2.new(1,0,0,ROW_H), BackgroundColor3 = L.field, Text = "", LayoutOrder = 4, Parent = body})
corner(keyRow, R_FIELD) stroke(keyRow, L.fieldStroke, 0, 1)
local keyVal = make("TextLabel", {Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Text = "RightShift", TextColor3 = L.text, TextSize = 12, Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Center, Parent = keyRow})

section("AUTOMATION", 5)
local autoBox = make("Frame", {Size = UDim2.new(1,0,0,100), BackgroundColor3 = L.bg, BackgroundTransparency = 0.2, LayoutOrder = 6, Parent = body})
corner(autoBox, R_FIELD) stroke(autoBox, L.stroke, 0.4, 1)
make("UIPadding", {PaddingLeft = UDim.new(0,8), PaddingRight = UDim.new(0,8), Parent = autoBox})

local function switch(parent, y, label, initial, cb)
	local row = make("Frame", {Position = UDim2.new(0,0,0,y), Size = UDim2.new(1,0,0,28), BackgroundTransparency = 1, Parent = parent})
	local lbl = make("TextLabel", {Position = UDim2.new(0,2,0,0), Size = UDim2.new(1,-(SW_W+10),1,0), BackgroundTransparency = 1, Text = label, TextColor3 = L.text, TextSize = 12, Font = Enum.Font.Gotham, TextXAlignment = Enum.TextXAlignment.Left, Parent = row})
	local sw = make("TextButton", {AnchorPoint = Vector2.new(1,0.5), Position = UDim2.new(1,-1,0.5,0), Size = UDim2.fromOffset(SW_W,SW_H), BackgroundColor3 = L.track, Text = "", Parent = row})
	corner(sw, UDim.new(1,0))
	local knob = make("Frame", {AnchorPoint = Vector2.new(0,0.5), Position = UDim2.new(0,3,0.5,0), Size = UDim2.fromOffset(KNOB_D,KNOB_D), BackgroundColor3 = L.knobOff, Parent = sw})
	corner(knob, UDim.new(1,0))
	local state = initial == true
	local function render()
		sw.BackgroundColor3 = state and L.accent or L.track
		knob.Position = state and UDim2.new(1,-(KNOB_D+3),0.5,0) or UDim2.new(0,3,0.5,0)
		knob.BackgroundColor3 = state and L.knobOn or L.knobOff
		lbl.TextColor3 = state and L.text or L.textDim
	end
	render()
	local function flip() state = not state render() if cb then cb(state) end end
	sw.MouseButton1Click:Connect(flip)
	row.InputBegan:Connect(function(i) if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then flip() end end)
	return {set = function(on) state = on == true render() end}
end

local grabToggle = switch(autoBox, 4, "Auto grab", Engine.autoGrab, function(on) Engine.autoGrab = on end)
local walkToggle = switch(autoBox, 36, "CFrame walk", Engine.cframeWalk, function(on) Engine.cframeWalk = on end)
local protectToggle = switch(autoBox, 68, "Anti self-lag", Engine.selfProtect, function(on) Engine.selfProtect = on end)

local actGroup = make("Frame", {Size = UDim2.new(1,0,0,TOGGLE_H), BackgroundTransparency = 1, LayoutOrder = 10, Parent = body})
local toggle = make("TextButton", {Size = UDim2.new(1,0,1,0), BackgroundColor3 = L.panel2, Text = "", Parent = actGroup})
corner(toggle, R_CTRL) stroke(toggle, L.stroke, 0.28, 1.15)
local toggleLabel = make("TextLabel", {Size = UDim2.fromScale(1,1), BackgroundTransparency = 1, Text = "ACTIVATE", TextColor3 = L.text, TextSize = 14, Font = Enum.Font.GothamBold, TextXAlignment = Enum.TextXAlignment.Center, Parent = toggle})

local keybinds = {activate = Enum.KeyCode.RightShift}
local capturing = nil
local function paint()
	local label = Engine.running and "DEACTIVATE" or "ACTIVATE"
	toggleLabel.Text = label
	if Engine.running then
		toggle.BackgroundColor3 = L.accent
		toggleLabel.TextColor3 = L.knobOn
	else
		toggle.BackgroundColor3 = L.panel2
		toggleLabel.TextColor3 = L.text
	end
end
local function setEnabled(on)
	if on == Engine.running then return end
	if on then Engine.start() else Engine.stop() end
	paint()
end
toggle.MouseButton1Click:Connect(function() setEnabled(not Engine.running) end)

local function parseDelay(s, fb) local v = tonumber(s) if not v then return fb, false end return math.clamp(v, DELAY_MIN, DELAY_MAX), true end
local function parsePowerM(s, fb)
	local m = tonumber((tostring(s):gsub("%s*[Mm]$","")))
	if not m or m <= 0 then return fb, false end
	return math.clamp(math.floor(m * 1000000 + 0.5), POWER_MIN, POWER_MAX), true
end
local function applyActive()
	if Engine.carry then Engine.delay, Engine.power = Engine.carryDelay, Engine.carryPower
	else Engine.delay, Engine.power = Engine.custom, Engine.customPower end
end
local function refreshBoxes()
	powerBox.Text = string.format("%g", Engine.customPower / 1000000)
	delayBox.Text = string.format("%g", Engine.custom)
end
powerBox.FocusLost:Connect(function()
	local v, ok = parsePowerM(powerBox.Text, Engine.customPower)
	Engine.customPower = v powerBox.Text = string.format("%g", Engine.customPower / 1000000) applyActive()
end)
delayBox.FocusLost:Connect(function()
	local v, ok = parseDelay(delayBox.Text, Engine.custom)
	Engine.custom = v delayBox.Text = string.format("%g", Engine.custom) applyActive()
end)

keyRow.MouseButton1Click:Connect(function()
	capturing = "activate"
	keyVal.Text = "PRESS KEY"
	keyVal.TextColor3 = L.accent
end)
UserInputService.InputBegan:Connect(function(input, processed)
	if capturing then
		if input.KeyCode == Enum.KeyCode.Escape then capturing = nil keyVal.Text = keybinds.activate.Name keyVal.TextColor3 = L.text return end
		if input.KeyCode ~= Enum.KeyCode.Unknown then
			keybinds.activate = input.KeyCode
			capturing = nil
			keyVal.Text = keybinds.activate.Name
			keyVal.TextColor3 = L.text
		end
		return
	end
	if processed then return end
	if input.KeyCode == keybinds.activate then setEnabled(not Engine.running) end
end)

-- simple drag
do
	local dragging, dragStart, startPos = false, nil, nil
	header.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, dragStart, startPos = true, i.Position, card.Position
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - dragStart
			card.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
	UserInputService.InputEnded:Connect(function(i)
		if (i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch) then dragging = false end
	end)
end

-- CFrame walk
task.spawn(function()
	while screenGui and screenGui.Parent do
		if Engine.cframeWalk and Engine.running then
			local ch = LocalPlayer.Character
			local hum = ch and ch:FindFirstChildOfClass("Humanoid")
			local root = ch and (ch:FindFirstChild("HumanoidRootPart") or ch:FindFirstChild("UpperTorso") or ch:FindFirstChild("Torso"))
			if hum and root and hum.MoveDirection.Magnitude > 0.1 then
				pcall(function() root.CFrame = root.CFrame + hum.MoveDirection.Unit * (Engine.carry and 5 or 7) end)
			end
		end
		task.wait(0.1)
	end
end)

refreshBoxes()
applyActive()
paint()
print("[vyro] full combined · hard lag + neon · ready")

