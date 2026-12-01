--[[
    MochiUI - local UI library (dark sidebar hub style)
    local Library = loadstring(readfile("MochiUI.lua"))()
]]

local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local RunService = game:GetService("RunService")

local Library = { Flags = {}, Windows = {}, AutoLoadIcons = true }
local C = Color3.fromRGB

local Theme = {
	Background = C(13, 13, 15), Sidebar = C(17, 17, 19), Element = C(26, 26, 29), Field = C(21, 21, 24),
	Hover = C(38, 38, 43), Stroke = C(46, 46, 52),
	Text = C(240, 240, 245), SubText = C(138, 138, 150),
	Accent = C(168, 85, 247), Green = C(34, 197, 94), Gold = C(250, 204, 21),
	WindowAlpha = 0.04, ElementAlpha = 0.25,
}
Library.Theme = Theme

-- font: ganti lewat Library.FontFamily sebelum CreateWindow kalau mau yang lain
local FAM = Library.FontFamily or "rbxasset://fonts/families/BuilderSans.json"
local REG = Font.new(FAM, Enum.FontWeight.Regular)
local SEMI = Font.new(FAM, Enum.FontWeight.SemiBold)
local BOLD = Font.new(FAM, Enum.FontWeight.Bold)

-- helpers -------------------------------------------------------------
local function New(class, props, children)
	local o = Instance.new(class)
	for k, v in pairs(props or {}) do o[k] = v end
	for _, c in ipairs(children or {}) do c.Parent = o end
	return o
end
local function Corner(r) return New("UICorner", { CornerRadius = UDim.new(0, r) }) end
local function Stroke(c, t) return New("UIStroke", { Color = c or Theme.Stroke, Thickness = t or 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }) end
local function Pad(l, t, r, b)
	return New("UIPadding", { PaddingLeft = UDim.new(0, l), PaddingTop = UDim.new(0, t), PaddingRight = UDim.new(0, r), PaddingBottom = UDim.new(0, b) })
end
local function Tween(o, props, t)
	TweenService:Create(o, TweenInfo.new(t or 0.15, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), props):Play()
end
local function Label(props)
	local o = New("TextLabel", { BackgroundTransparency = 1, FontFace = SEMI, TextSize = 13, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, BorderSizePixel = 0 })
	for k, v in pairs(props) do o[k] = v end
	return o
end
local function GetParent()
	if gethui then local ok, h = pcall(gethui); if ok and h then return h end end
	local ok, cg = pcall(function() return game:GetService("CoreGui") end)
	if ok and cg then return cg end
	return Players.LocalPlayer:WaitForChild("PlayerGui")
end
local function MakeDraggable(handle, target)
	local dragging, startPos, startMouse
	handle.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			dragging, startMouse, startPos = true, i.Position, target.Position
			i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then dragging = false end end)
		end
	end)
	UserInputService.InputChanged:Connect(function(i)
		if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
			local d = i.Position - startMouse
			target.Position = UDim2.new(startPos.X.Scale, startPos.X.Offset + d.X, startPos.Y.Scale, startPos.Y.Offset + d.Y)
		end
	end)
end

-- icon gambar (tanpa glyph font, jadi gak jadi kotak) ----------------------
local function Line(p, x, y, len, rot, color, th)
	return New("Frame", { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(len, th or 1.6), Rotation = rot, BackgroundColor3 = color, BorderSizePixel = 0, Parent = p }, { Corner(1) })
end
local function Ring(p, x, y, w, h, color, th)
	return New("Frame", { Position = UDim2.fromOffset(x, y), Size = UDim2.fromOffset(w, h), BackgroundTransparency = 1, Parent = p },
		{ New("UICorner", { CornerRadius = UDim.new(0.5, 0) }), New("UIStroke", { Color = color, Thickness = th or 1.5 }) })
end
local Draw = {}
function Draw.chevron(p, color, up, cy, len)
	cy, len = cy or 8, len or 6
	local s = up and -1 or 1
	Line(p, 5.9, cy, len, 45 * s, color); Line(p, 10.1, cy, len, -45 * s, color)
end
function Draw.down(p, color) Draw.chevron(p, color, false) end
function Draw.up(p, color) Draw.chevron(p, color, true) end
function Draw.updown(p, color) Draw.chevron(p, color, true, 5, 5); Draw.chevron(p, color, false, 11, 5) end
function Draw.right(p, color) Line(p, 7.75, 5.75, 6.3, 45, color); Line(p, 7.75, 10.25, 6.3, -45, color) end
function Draw.check(p, color) Line(p, 5.2, 9.2, 4.5, 45, color, 1.8); Line(p, 9.7, 7.6, 9, -48, color, 1.8) end
function Draw.x(p, color) Line(p, 8, 8, 12, 45, color); Line(p, 8, 8, 12, -45, color) end
function Draw.minus(p, color) Line(p, 8, 8, 11, 0, color) end
function Draw.search(p, color) Ring(p, 1.5, 1.5, 10, 10, color); Line(p, 12.2, 12.2, 5, 45, color) end
function Draw.globe(p, color) Ring(p, 1, 1, 14, 14, color); Ring(p, 5, 1, 6, 14, color, 1.2); Line(p, 8, 8, 14, 0, color, 1.2) end
function Draw.bell(p, color)
	Ring(p, 3.5, 2, 9, 9, color)
	Line(p, 8, 12.2, 12, 0, color)
	New("Frame", { Position = UDim2.fromOffset(6.5, 13.5), Size = UDim2.fromOffset(3, 2), BackgroundColor3 = color, BorderSizePixel = 0, Parent = p }, { Corner(1) })
end
local function Seg(p, x1, y1, x2, y2, color, th)
	local dx, dy = x2 - x1, y2 - y1
	return Line(p, (x1 + x2) / 2, (y1 + y2) / 2, math.sqrt(dx * dx + dy * dy), math.deg(math.atan2(dy, dx)), color, th)
end
function Draw.pulse(p, color)
	local pts = { { 1, 8 }, { 4.5, 8 }, { 6.5, 3 }, { 9.5, 13 }, { 11.5, 8 }, { 15, 8 } }
	for i = 1, #pts - 1 do Seg(p, pts[i][1], pts[i][2], pts[i + 1][1], pts[i + 1][2], color, 1.5) end
end
function Draw.house(p, c)
	Seg(p, 1.5, 8, 8, 2.5, c, 1.5); Seg(p, 8, 2.5, 14.5, 8, c, 1.5)
	Seg(p, 3.5, 7, 3.5, 13.5, c, 1.5); Seg(p, 12.5, 7, 12.5, 13.5, c, 1.5); Seg(p, 3.5, 13.5, 12.5, 13.5, c, 1.5)
	Seg(p, 6.5, 13.5, 6.5, 9.5, c, 1.4); Seg(p, 9.5, 13.5, 9.5, 9.5, c, 1.4); Seg(p, 6.5, 9.5, 9.5, 9.5, c, 1.4)
end
function Draw.hand(p, c)
	Ring(p, 3.5, 6.5, 9, 8, c, 1.5)
	Seg(p, 5.2, 7, 5.2, 3, c, 1.5); Seg(p, 7.5, 6.5, 7.5, 1.8, c, 1.5); Seg(p, 9.8, 6.5, 9.8, 2.5, c, 1.5); Seg(p, 12, 7.5, 12, 4.5, c, 1.5)
end
function Draw.coins(p, c)
	Ring(p, 1, 6, 9, 9, c, 1.5); Ring(p, 6, 1.5, 9, 9, c, 1.5)
	Line(p, 5.5, 10.5, 3, 0, c, 1.4)
end
function Draw.trend(p, c)
	Seg(p, 1.5, 12, 6, 7.5, c, 1.6); Seg(p, 6, 7.5, 9, 10.5, c, 1.6); Seg(p, 9, 10.5, 14.5, 4.5, c, 1.6)
	Seg(p, 14.5, 4.5, 10.8, 4.5, c, 1.5); Seg(p, 14.5, 4.5, 14.5, 8.2, c, 1.5)
end
function Draw.message(p, c)
	Ring(p, 1.5, 1.5, 13, 11.5, c, 1.5)
	Seg(p, 3.2, 11.2, 2, 14.5, c, 1.5); Seg(p, 2, 14.5, 6, 12.6, c, 1.5)
end
function Draw.gear(p, c)
	Ring(p, 4.5, 4.5, 7, 7, c, 1.5)
	for k = 0, 7 do
		local a = math.rad(k * 45)
		Seg(p, 8 + math.cos(a) * 5.2, 8 + math.sin(a) * 5.2, 8 + math.cos(a) * 7.4, 8 + math.sin(a) * 7.4, c, 2)
	end
end
function Draw.crown(p, c)
	Seg(p, 2, 12, 2, 5, c, 1.5); Seg(p, 2, 5, 5.5, 8.5, c, 1.5); Seg(p, 5.5, 8.5, 8, 3, c, 1.5)
	Seg(p, 8, 3, 10.5, 8.5, c, 1.5); Seg(p, 10.5, 8.5, 14, 5, c, 1.5); Seg(p, 14, 5, 14, 12, c, 1.5)
	Seg(p, 2, 12, 14, 12, c, 1.5); Seg(p, 2.8, 14.2, 13.2, 14.2, c, 1.4)
end
function Draw.list(p, c)
	for k = 0, 2 do
		local y = 3.5 + k * 4.5
		Line(p, 2.5, y, 2, 0, c, 2); Line(p, 9.5, y, 8, 0, c, 1.6)
	end
end
local function DrawIcon(name, color)
	local f = New("Frame", { Size = UDim2.fromOffset(16, 16), BackgroundTransparency = 1 })
	Draw[name](f, color)
	return f
end
local function Recolor(f, c)
	for _, d in ipairs(f:GetDescendants()) do
		if d:IsA("UIStroke") then Tween(d, { Color = c })
		elseif d:IsA("Frame") and d.BackgroundTransparency < 1 then Tween(d, { BackgroundColor3 = c }) end
	end
end
local function Dot(p, color)
	return New("Frame", { Size = UDim2.fromOffset(6, 6), BackgroundColor3 = color, BorderSizePixel = 0, Parent = p }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
end

-- icon sidebar: rbxassetid / nama lucide (opsional) -------------------------
local iconProvider, lucideTried
function Library:SetIconProvider(fn) iconProvider = fn end
local function ResolveIcon(name)
	if type(name) == "table" then return name end
	if type(name) ~= "string" or name == "" then return nil end
	if string.find(name, "^%d+$") then return { Image = "rbxassetid://" .. name } end
	if string.find(name, "rbxasset") or string.find(name, "^https?://") then return { Image = name } end
	if not iconProvider and Library.AutoLoadIcons and not lucideTried then
		lucideTried = true
		pcall(function()
			local lib = loadstring(game:HttpGet("https://raw.githubusercontent.com/Footagesus/Icons/main/Main.lua"))()
			pcall(function() lib.SetIconsType("lucide") end)
			iconProvider = function(n)
				local d = lib.Icon(n)
				if d then return { Image = d[1], RectOffset = d[2].ImageRectPosition, RectSize = d[2].ImageRectSize } end
			end
		end)
	end
	if iconProvider then
		local ok, r = pcall(iconProvider, name)
		if ok and type(r) == "table" then return r end
	end
end

-- notify --------------------------------------------------------------
local notifyHolder
function Library:Notify(o)
	o = o or {}
	if not notifyHolder or not notifyHolder.Parent then return end
	local card = New("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundColor3 = Theme.Element, BackgroundTransparency = 1, Parent = notifyHolder }, { Corner(10), Stroke(), Pad(12, 9, 12, 8) })
	Label({ Text = o.Title or "Notice", FontFace = BOLD, Size = UDim2.new(1, 0, 0, 16), Parent = card })
	Label({ Text = o.Content or "", FontFace = REG, TextColor3 = Theme.SubText, TextSize = 12, Position = UDim2.fromOffset(0, 19), Size = UDim2.new(1, 0, 0, 16), Parent = card })
	Tween(card, { BackgroundTransparency = 0 }, 0.2)
	task.delay(o.Duration or 3, function()
		Tween(card, { BackgroundTransparency = 1 }, 0.2)
		task.wait(0.2)
		card:Destroy()
	end)
end

-- window --------------------------------------------------------------
-- logo default (gambar K, di-embed base64 -> writefile -> getcustomasset) ----
local LOGO_B64 = [=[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]=]
local B64CHARS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/"
local B64LUT = {}
for i = 1, #B64CHARS do B64LUT[string.byte(B64CHARS, i)] = i - 1 end
local function b64decode(s)
	local out, n, buf, bits = {}, 0, 0, 0
	for i = 1, #s do
		local v = B64LUT[string.byte(s, i)]
		if v then
			buf = buf * 64 + v; bits += 6
			if bits >= 8 then
				bits -= 8
				local p = 2 ^ bits
				local byte = math.floor(buf / p)
				buf = buf % p
				n += 1; out[n] = string.char(byte)
			end
		end
	end
	return table.concat(out)
end
function Library._loadDefaultLogo()
	local gca = getcustomasset or getsynasset
	if not (writefile and gca) then return nil end
	local ok, res = pcall(function()
		writefile("MochiUI_logo.png", b64decode(LOGO_B64))
		return gca("MochiUI_logo.png")
	end)
	if ok and res and res ~= "" then return res end
	return nil -- fallback: huruf pertama Title
end

function Library:CreateWindow(opt)
	opt = opt or {}
	local Window = { Tabs = {}, Active = nil }
	local lp = Players.LocalPlayer

	local gui = New("ScreenGui", { Name = opt.Name or "MochiUI", ResetOnSpawn = false, ZIndexBehavior = Enum.ZIndexBehavior.Sibling, DisplayOrder = 999 })
	pcall(function() if syn and syn.protect_gui then syn.protect_gui(gui) end end)
	gui.Parent = GetParent()
	Window.Gui = gui

	notifyHolder = New("Frame", { Size = UDim2.new(0, 260, 1, -20), Position = UDim2.new(1, -270, 0, 10), BackgroundTransparency = 1, Parent = gui }, {
		New("UIListLayout", { VerticalAlignment = Enum.VerticalAlignment.Bottom, Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }),
	})

	local size = opt.Size or UDim2.fromOffset(800, 520)
	local main = New("Frame", {
		Size = size, Position = UDim2.new(0.5, -size.X.Offset / 2, 0.5, -size.Y.Offset / 2),
		BackgroundColor3 = Theme.Background, BackgroundTransparency = opt.Transparency or Theme.WindowAlpha, ClipsDescendants = true, Parent = gui,
	}, { Corner(12), Stroke() })
	Window.Main = main
	if opt.Background then
		New("ImageLabel", { Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Image = opt.Background, ImageTransparency = opt.BackgroundImageTransparency or 0.75, ScaleType = Enum.ScaleType.Crop, Parent = main }, { Corner(12) })
	end

	-- sidebar
	local sbAlpha = opt.SidebarTransparency or 0
	local sidebar = New("Frame", { Size = UDim2.new(0, 158, 1, 0), BackgroundColor3 = Theme.Sidebar, BackgroundTransparency = sbAlpha, BorderSizePixel = 0, Parent = main }, { Corner(12) })
	New("Frame", { Size = UDim2.new(0, 20, 1, 0), Position = UDim2.new(1, -20, 0, 0), BackgroundColor3 = Theme.Sidebar, BackgroundTransparency = sbAlpha, BorderSizePixel = 0, Parent = sidebar })
	New("Frame", { Size = UDim2.new(0, 1, 1, 0), Position = UDim2.new(1, -1, 0, 0), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = sidebar })

	local head = New("Frame", { Size = UDim2.new(1, 0, 0, 56), BackgroundTransparency = 1, Parent = sidebar })
	local logoSrc = opt.Logo
	if logoSrc == nil then logoSrc = Library._loadDefaultLogo() end -- opt.Logo = false -> pakai huruf
	local logo = New(logoSrc and "ImageLabel" or "Frame", { Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(12, 14), BackgroundColor3 = Theme.Hover, Parent = head }, { Corner(8) })
	if logoSrc then logo.Image = logoSrc; logo.ScaleType = Enum.ScaleType.Fit else
		Label({ Text = string.upper(string.sub(opt.Title or "M", 1, 1)), FontFace = BOLD, TextSize = 15, TextXAlignment = Enum.TextXAlignment.Center, Size = UDim2.fromScale(1, 1), Parent = logo })
	end
	Label({ Text = opt.Title or "MochiUI", FontFace = BOLD, TextSize = 13, Position = UDim2.fromOffset(48, 10), Size = UDim2.new(1, -56, 0, 18), Parent = head })
	Label({ Text = opt.Subtitle or "", FontFace = REG, TextColor3 = Theme.SubText, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(48, 28), Size = UDim2.new(1, -56, 0, 14), Parent = head })

	local nav = New("ScrollingFrame", {
		Position = UDim2.fromOffset(0, 58), Size = UDim2.new(1, 0, 1, -116), BackgroundTransparency = 1, BorderSizePixel = 0,
		ScrollBarThickness = 0, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = sidebar,
	}, { New("UIListLayout", { Padding = UDim.new(0, 2), SortOrder = Enum.SortOrder.LayoutOrder }), Pad(8, 0, 8, 0) })

	-- footer (headshot + nama + role + fps)
	local foot = New("Frame", { Size = UDim2.new(1, 0, 0, 56), Position = UDim2.new(0, 0, 1, -56), BackgroundTransparency = 1, Parent = sidebar })
	New("Frame", { Size = UDim2.new(1, -16, 0, 1), Position = UDim2.fromOffset(8, 0), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = foot })
	local fav = New("ImageLabel", { Size = UDim2.fromOffset(28, 28), Position = UDim2.fromOffset(12, 14), BackgroundColor3 = Theme.Hover, Parent = foot }, { New("UICorner", { CornerRadius = UDim.new(1, 0) }) })
	if lp then
		task.spawn(function()
			local ok, img = pcall(function() return Players:GetUserThumbnailAsync(lp.UserId, Enum.ThumbnailType.HeadShot, Enum.ThumbnailSize.Size48x48) end)
			if ok and img then fav.Image = img end
		end)
	end
	Label({ Text = opt.FooterName or (lp and lp.Name) or "Player", TextSize = 12, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(48, 14), Size = UDim2.new(1, -56, 0, 15), Parent = foot })
	local fps = Label({ RichText = true, FontFace = REG, TextColor3 = Theme.SubText, TextSize = 11, Position = UDim2.fromOffset(48, 30), Size = UDim2.new(1, -56, 0, 14), Parent = foot })
	local function setFps(n)
		local role = opt.Footer or "Member"
		local col = (opt.RoleColor or Theme.Gold):ToHex()
		fps.Text = string.format('<font color="#%s"><b>%s</b></font>  ·  %d FPS', col, role, n)
	end
	setFps(60)
	do
		local frames, last = 0, os.clock()
		RunService.RenderStepped:Connect(function()
			frames += 1
			if os.clock() - last >= 1 then setFps(frames); if Window._overlayUpdate then Window._overlayUpdate(frames) end; frames, last = 0, os.clock() end
		end)
	end

	-- content / topbar
	local content = New("Frame", { Position = UDim2.fromOffset(158, 0), Size = UDim2.new(1, -158, 1, 0), BackgroundTransparency = 1, Parent = main })
	local top = New("Frame", { Size = UDim2.new(1, 0, 0, 50), BackgroundTransparency = 1, Parent = content })
	New("Frame", { Size = UDim2.new(1, 0, 0, 1), Position = UDim2.new(0, 0, 1, -1), BackgroundColor3 = Theme.Stroke, BorderSizePixel = 0, Parent = top })
	MakeDraggable(top, main)

	-- resize manual: tarik pojok kanan-bawah (atau pinggir kanan / bawah) -----
	local minSize = opt.MinSize or Vector2.new(520, 320)
	local maxSize = opt.MaxSize or Vector2.new(1200, 800)
	local function MakeResizer(handle, fx, fy)
		local rs, startMouse, startSize
		handle.InputBegan:Connect(function(i)
			if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
				rs, startMouse, startSize = true, i.Position, main.AbsoluteSize
				i.Changed:Connect(function() if i.UserInputState == Enum.UserInputState.End then rs = false end end)
			end
		end)
		UserInputService.InputChanged:Connect(function(i)
			if rs and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then
				local d = i.Position - startMouse
				local screen = gui.AbsoluteSize
				local w = math.clamp(startSize.X + d.X * fx, minSize.X, math.min(maxSize.X, screen.X))
				local h = math.clamp(startSize.Y + d.Y * fy, minSize.Y, math.min(maxSize.Y, screen.Y))
				main.Size = UDim2.fromOffset(w, h)
			end
		end)
	end
	local gripCorner = New("Frame", { Size = UDim2.fromOffset(20, 20), AnchorPoint = Vector2.new(1, 1), Position = UDim2.fromScale(1, 1), BackgroundTransparency = 1, Active = true, ZIndex = 50, Parent = main })
	Line(gripCorner, 13, 13, 9, -45, Theme.SubText, 1.4)
	Line(gripCorner, 13, 9, 5, -45, Theme.SubText, 1.4)
	MakeResizer(gripCorner, 1, 1)
	local edgeR = New("Frame", { Size = UDim2.new(0, 6, 1, -28), AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 14), BackgroundTransparency = 1, Active = true, ZIndex = 49, Parent = main })
	MakeResizer(edgeR, 1, 0)
	local edgeB = New("Frame", { Size = UDim2.new(1, -28, 0, 6), AnchorPoint = Vector2.new(0, 1), Position = UDim2.new(0, 14, 1, 0), BackgroundTransparency = 1, Active = true, ZIndex = 49, Parent = main })
	MakeResizer(edgeB, 0, 1)

	local pageTitle = Label({ Text = "Home", FontFace = BOLD, TextSize = 15, Position = UDim2.fromOffset(16, 0), Size = UDim2.new(0, 140, 1, 0), Parent = top })

	local function iconBtn(name, xOff, cb)
		local b = New("TextButton", { Text = "", BackgroundTransparency = 1, Size = UDim2.fromOffset(24, 24), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, xOff, 0.5, 0), Parent = top })
		local ic = DrawIcon(name, Theme.SubText); ic.AnchorPoint = Vector2.new(0.5, 0.5); ic.Position = UDim2.fromScale(0.5, 0.5); ic.Parent = b
		b.MouseEnter:Connect(function() Recolor(ic, Theme.Text) end)
		b.MouseLeave:Connect(function() Recolor(ic, Theme.SubText) end)
		b.MouseButton1Click:Connect(cb)
	end
	iconBtn("x", -23, function() gui:Destroy() end)
	iconBtn("minus", -56, function() Window._setMain(false) end)
	iconBtn("bell", -91, function() Library:Notify({ Title = "Notifications", Content = "Tidak ada notifikasi baru." }) end)

	local sbox = New("Frame", { Size = UDim2.fromOffset(152, 30), AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -110, 0.5, 0), BackgroundColor3 = Theme.Element, BackgroundTransparency = 0.2, Parent = top }, { Corner(8), Stroke() })
	local sic = DrawIcon("search", Theme.SubText); sic.Position = UDim2.fromOffset(10, 7); sic.Parent = sbox
	local searchBox = New("TextBox", {
		PlaceholderText = opt.SearchText or "Search", PlaceholderColor3 = Theme.SubText, Text = "", ClearTextOnFocus = false, FontFace = SEMI, TextSize = 12,
		TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, BackgroundTransparency = 1, Position = UDim2.fromOffset(32, 0), Size = UDim2.new(1, -38, 1, 0), Parent = sbox,
	})

	local cluster = New("Frame", { Size = UDim2.new(0, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = Vector2.new(1, 0.5), Position = UDim2.new(1, -272, 0.5, 0), BackgroundTransparency = 1, Parent = top },
		{ New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local function pill(order, bg, stroke)
		local f = New("Frame", { Size = UDim2.new(0, 0, 0, 28), AutomaticSize = Enum.AutomaticSize.X, BackgroundColor3 = bg, BackgroundTransparency = stroke and 0.2 or 0, LayoutOrder = order, Parent = cluster },
			{ Corner(8), New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, HorizontalAlignment = Enum.HorizontalAlignment.Center, Padding = UDim.new(0, 6), SortOrder = Enum.SortOrder.LayoutOrder }), Pad(10, 0, 10, 0) })
		if stroke then Stroke().Parent = f end
		return f
	end
	local statusPill = pill(1, Theme.Element, true)
	local sd = Dot(statusPill, Theme.Green); sd.LayoutOrder = 1
	local statusLbl = Label({ Text = opt.Status or "online", TextColor3 = Theme.Green, TextSize = 12, Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Parent = statusPill })
	local lang = pill(2, Theme.Accent)
	local gl = DrawIcon("globe", C(255, 255, 255)); gl.LayoutOrder = 1; gl.Parent = lang
	Label({ Text = opt.Lang or "EN", FontFace = BOLD, TextSize = 12, TextColor3 = C(255, 255, 255), Size = UDim2.new(0, 0, 1, 0), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Parent = lang })

	local pages = New("Frame", { Position = UDim2.fromOffset(0, 51), Size = UDim2.new(1, 0, 1, -51), BackgroundTransparency = 1, Parent = content })

	function Window:SetStatus(t) statusLbl.Text = t end
	function Window:SetFooter(t) opt.Footer = t end
	function Window:Toggle() Window._setMain(not main.Visible) end
	function Window:Destroy() gui:Destroy() end

	-- overlay HUD (FPS / ping / teks) : tetap tampil walau menu di-hide
	local Stats = game:GetService("Stats")
	local hud = New("Frame", { Size = UDim2.new(0, 0, 0, 40), AutomaticSize = Enum.AutomaticSize.X, AnchorPoint = Vector2.new(0.5, 0), Position = UDim2.new(0.5, 0, 0, 8), BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.1, Visible = false, Parent = gui },
		{ Corner(10), Stroke(), Pad(12, 0, 14, 0), New("UIListLayout", { FillDirection = Enum.FillDirection.Horizontal, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 10), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local hcol = New("Frame", { Size = UDim2.new(0, 0, 0, 30), AutomaticSize = Enum.AutomaticSize.X, BackgroundTransparency = 1, LayoutOrder = 2, Parent = hud },
		{ New("UIListLayout", { FillDirection = Enum.FillDirection.Vertical, VerticalAlignment = Enum.VerticalAlignment.Center, Padding = UDim.new(0, 1), SortOrder = Enum.SortOrder.LayoutOrder }) })
	local hudStat = Label({ RichText = true, TextSize = 11, Size = UDim2.new(0, 0, 0, 14), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 1, Parent = hcol })
	local hudText = Label({ RichText = true, Text = "", FontFace = REG, TextSize = 10, TextColor3 = Theme.SubText, Size = UDim2.new(0, 0, 0, 12), AutomaticSize = Enum.AutomaticSize.X, LayoutOrder = 2, Visible = (opt.OverlayText or "") ~= "", Parent = hcol })
	MakeDraggable(hud, hud)
	-- klik HUD (tanpa geser) -> buka menu lagi
	hud.InputBegan:Connect(function(i)
		if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then
			local startPos = UserInputService:GetMouseLocation()
			local moved = false
			local mv = UserInputService.InputChanged:Connect(function(m)
				if m.UserInputType == Enum.UserInputType.MouseMovement or m.UserInputType == Enum.UserInputType.Touch then
					if (UserInputService:GetMouseLocation() - startPos).Magnitude > 6 then moved = true end
				end
			end)
			local conn
			conn = i.Changed:Connect(function()
				if i.UserInputState == Enum.UserInputState.End then
					conn:Disconnect(); mv:Disconnect()
					if not moved and Window._setMain then Window._setMain(true) end
				end
			end)
		end
	end)
	local function getPing()
		local ok, v = pcall(function() return Stats.Network.ServerStatsItem["Data Ping"]:GetValue() end)
		if ok and v then return math.floor(v + 0.5) end
		if lp then
			local ok2, pg = pcall(function() return lp:GetNetworkPing() * 1000 end)
			if ok2 and pg then return math.floor(pg + 0.5) end
		end
		return 0
	end
	local function hex(c) return "#" .. c:ToHex() end
	Window._overlayUpdate = function(fpsN)
		local fc = fpsN >= 55 and Theme.Green or (fpsN >= 30 and Theme.Gold or C(239, 68, 68))
		local gray = hex(Theme.SubText)
		local pc = getPing(); local pcol = pc <= 80 and Theme.Green or (pc <= 150 and Theme.Gold or C(239, 68, 68))
		hudStat.Text = string.format('<b><font color="%s">%d</font></b> <font color="%s">FPS</font>  <font color="%s">·</font>  <b><font color="%s">%d</font></b> <font color="%s">ms</font>', hex(fc), fpsN, gray, gray, hex(pcol), pc, gray)
	end
	Window._overlayUpdate(60)
	local overlayEnabled = opt.Overlay ~= false
	Window._setMain = function(v)
		main.Visible = v
		hud.Visible = overlayEnabled and not v -- HUD cuma muncul pas menu di-minimize
	end
	function Window:SetOverlay(v) overlayEnabled = v; hud.Visible = v and not main.Visible end
	if opt.StartMinimized ~= false then Window._setMain(false) end -- default: menu ketutup dulu pas awal execute
	local function fmtOverlay(t)
		local a, b = string.match(t or "", "^(.*/)([^/]+)$")
		if a then return string.format('%s<font color="%s">%s</font>', a, hex(Theme.Text), b) end
		return t or ""
	end
	function Window:SetOverlayText(t) hudText.Text = fmtOverlay(t); hudText.Visible = (t or "") ~= "" end
	Window:SetOverlayText(opt.OverlayText or "")

	local toggleKey = opt.ToggleKey or Enum.KeyCode.RightShift
	UserInputService.InputBegan:Connect(function(i, gp)
		if not gp and i.KeyCode == toggleKey then Window:Toggle() end
	end)

	searchBox:GetPropertyChangedSignal("Text"):Connect(function()
		if not Window.Active then return end
		local q = string.lower(searchBox.Text)
		for _, d in ipairs(Window.Active.Page:GetDescendants()) do
			local s = d:GetAttribute("Search")
			if s then d.Visible = (q == "" or string.find(s, q, 1, true) ~= nil) end
		end
	end)

	-- tabs ------------------------------------------------------------
	local lastSection, order = nil, 0
	function Window:AddTab(t)
		t = type(t) == "string" and { Name = t } or t
		if t.Section and t.Section ~= lastSection then
			lastSection = t.Section; order += 1
			if opt.ShowSections then
				Label({ Text = string.upper(t.Section), TextColor3 = Theme.SubText, FontFace = BOLD, TextSize = 10, Size = UDim2.new(1, 0, 0, 26), LayoutOrder = order, Parent = nav }, { Pad(10, 8, 0, 0) })
			end
		end
		order += 1

		local Tab = { Count = 0, Name = t.Name }
		local btn = New("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.new(1, 0, 0, 34), BackgroundColor3 = Theme.Hover, BackgroundTransparency = 1, LayoutOrder = order, Parent = nav }, { Corner(8) })
		local bar = New("Frame", { Size = UDim2.fromOffset(3, 18), Position = UDim2.new(0, -5, 0.5, -9), BackgroundColor3 = Theme.Accent, BackgroundTransparency = 1, BorderSizePixel = 0, Parent = btn }, { Corner(2) })
		local NativeIcons = { donate = "crown", home = "house", steal = "hand", economy = "coins", base = "trend", ["egg checker"] = "search", ["live chat"] = "message", chat = "message", settings = "gear", pengaturan = "gear", config = "gear", tasks = "list", ["task order"] = "list" }
		local Alias = { ["trending-up"] = "trend", ["message-circle"] = "message", settings = "gear", ["list-ordered"] = "list", user = "house" }
		local want = t.Icon or NativeIcons[string.lower(t.Name or "")]
		local icon
		local nativeName = type(want) == "string" and (Draw[Alias[want] or want] and (Alias[want] or want))
		if nativeName then
			icon = DrawIcon(nativeName, Theme.SubText); icon.Position = UDim2.fromOffset(12, 9); icon.Parent = btn
		else
			local ico = ResolveIcon(want)
			if ico then
				icon = New("ImageLabel", { BackgroundTransparency = 1, Image = ico.Image or "", ImageRectOffset = ico.RectOffset or Vector2.zero, ImageRectSize = ico.RectSize or Vector2.zero, ImageColor3 = Theme.SubText, Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(12, 8), Parent = btn })
			end
		end
		local function tint(ic, col)
			if not ic then return end
			if ic:IsA("ImageLabel") then Tween(ic, { ImageColor3 = col }) else Recolor(ic, col) end
		end
		local name = Label({ Text = t.Name, FontFace = BOLD, TextColor3 = Theme.SubText, Position = UDim2.fromOffset(icon and 40 or 14, 0), Size = UDim2.new(1, icon and -68 or -44, 1, 0), Parent = btn })
		local badge = Label({ Visible = opt.ShowBadges == true, Text = "", TextColor3 = Theme.SubText, FontFace = REG, TextSize = 10, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -30, 0, 0), Size = UDim2.new(0, 22, 1, 0), Parent = btn })

		local page = New("ScrollingFrame", {
			Size = UDim2.fromScale(1, 1), BackgroundTransparency = 1, BorderSizePixel = 0, ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Stroke,
			AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Visible = false, Parent = pages,
		}, { New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }), Pad(14, 12, 14, 12) })
		Tab.Page, Tab.Button = page, btn

		local function bump() Tab.Count += 1; badge.Text = tostring(Tab.Count) end

		local function select()
			for _, o in ipairs(Window.Tabs) do
				o.Page.Visible = false
				Tween(o.Button, { BackgroundTransparency = 1 })
				Tween(o._name, { TextColor3 = Theme.SubText })
				tint(o._icon, Theme.SubText)
				o._bar.BackgroundTransparency = 1
			end
			page.Visible = true
			Window.Active = Tab
			pageTitle.Text = t.Name
			Tween(btn, { BackgroundTransparency = 0.25 })
			Tween(name, { TextColor3 = Theme.Text })
			tint(icon, Theme.Text)
			bar.BackgroundTransparency = 0
			searchBox.Text = ""
		end
		Tab._name, Tab._icon, Tab._bar, Tab.Select = name, icon, bar, select
		btn.MouseButton1Click:Connect(select)
		btn.MouseEnter:Connect(function() if Window.Active ~= Tab then Tween(btn, { BackgroundTransparency = 0.7 }) end end)
		btn.MouseLeave:Connect(function() if Window.Active ~= Tab then Tween(btn, { BackgroundTransparency = 1 }) end end)

		-- elemen (dipakai Tab dan Group) --------------------------------
		local function attach(T, parent, bumpFn, onChange)
			local n = 0
			T._toggles = {}
			local function nextOrder() n += 1; return n end
			local function Row(h, label)
				local r = New("Frame", { Size = UDim2.new(1, 0, 0, h), BackgroundColor3 = Theme.Element, BackgroundTransparency = Theme.ElementAlpha, LayoutOrder = nextOrder(), Parent = parent }, { Corner(10), Stroke() })
				r:SetAttribute("Search", string.lower(label or ""))
				bumpFn()
				return r
			end
			local function HeadH(o) return o.Description and 58 or 44 end
			local function Titles(r, o, h, rightW)
				Label({ Text = o.Name, Position = UDim2.fromOffset(14, o.Description and 10 or 0), Size = UDim2.new(1, -(rightW + 28), 0, o.Description and 18 or h), TextTruncate = Enum.TextTruncate.AtEnd, Parent = r })
				if o.Description then
					Label({ Text = o.Description, FontFace = REG, TextColor3 = Theme.SubText, TextSize = 11, TextTruncate = Enum.TextTruncate.AtEnd, Position = UDim2.fromOffset(14, 30), Size = UDim2.new(1, -(rightW + 28), 0, 16), Parent = r })
				end
			end

			function T:AddSection(text)
				Label({ Text = string.upper(text), TextColor3 = Theme.SubText, FontFace = BOLD, TextSize = 10, Size = UDim2.new(1, 0, 0, 18), LayoutOrder = nextOrder(), Parent = parent })
			end

			function T:AddLabel(text)
				local r = Row(38, text)
				local l = Label({ Text = text, TextColor3 = Theme.SubText, Position = UDim2.fromOffset(14, 0), Size = UDim2.new(1, -28, 1, 0), TextWrapped = true, Parent = r })
				return { Set = function(_, v) l.Text = v end }
			end

			function T:AddButton(o)
				local h = HeadH(o)
				local r = Row(h, o.Name)
				Titles(r, o, h, 20)
				local b = New("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = r })
				local ic = DrawIcon("right", Theme.SubText); ic.Position = UDim2.new(1, -28, 0.5, -8); ic.Parent = r
				b.MouseEnter:Connect(function() Tween(r, { BackgroundColor3 = Theme.Hover }) end)
				b.MouseLeave:Connect(function() Tween(r, { BackgroundColor3 = Theme.Element }) end)
				b.MouseButton1Click:Connect(function() if o.Callback then task.spawn(o.Callback) end end)
			end

			function T:AddToggle(o)
				local h = HeadH(o)
				local r = Row(h, o.Name)
				local box = (o.Style or "Checkbox") ~= "Switch"
				Titles(r, o, h, 46)
				local state = o.Default or false
				local OFF = C(72, 72, 82)
				local hit = New("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), ZIndex = 2, Parent = r })
				local sw, knob, ck, st
				if box then
					sw = New("Frame", { Size = UDim2.fromOffset(22, 22), Position = UDim2.new(1, -36, 0.5, -11), BackgroundColor3 = Theme.Text, BackgroundTransparency = 1, Parent = r }, { Corner(6) })
					st = Stroke(OFF, 1.5); st.Parent = sw
					ck = New("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3), BackgroundTransparency = 1, Visible = false, Parent = sw })
					Draw.check(ck, Theme.Background)
				else
					sw = New("Frame", { Size = UDim2.fromOffset(38, 22), Position = UDim2.new(1, -52, 0.5, -11), BackgroundColor3 = Theme.Hover, Parent = r }, { Corner(11) })
					knob = New("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.fromOffset(3, 3), BackgroundColor3 = Theme.Text, Parent = sw }, { Corner(8) })
				end
				local Tg = {}
				local function apply(fire)
					if box then
						Tween(sw, { BackgroundTransparency = state and 0 or 1 })
						Tween(st, { Color = state and Theme.Text or OFF })
						ck.Visible = state
					else
						Tween(sw, { BackgroundColor3 = state and Theme.Accent or Theme.Hover })
						Tween(knob, { Position = state and UDim2.fromOffset(19, 3) or UDim2.fromOffset(3, 3) })
					end
					if o.Flag then Library.Flags[o.Flag] = state end
					if onChange then onChange() end
					if fire and o.Callback then task.spawn(o.Callback, state) end
				end
				function Tg:Set(v) state = v; apply(true) end
				function Tg:Get() return state end
				function Tg:IsOn() return state end
				hit.MouseEnter:Connect(function() Tween(r, { BackgroundColor3 = Theme.Hover }) end)
				hit.MouseLeave:Connect(function() Tween(r, { BackgroundColor3 = Theme.Element }) end)
				hit.MouseButton1Click:Connect(function() state = not state; apply(true) end)
				table.insert(T._toggles, Tg)
				apply(false)
				if o.Default and o.Callback then task.spawn(o.Callback, state) end
				return Tg
			end

			function T:AddSlider(o)
				local min, max, step = o.Min or 0, o.Max or 100, o.Step or 1
				local val = o.Default or min
				local h = o.Description and 74 or 56
				local r = Row(h, o.Name)
				Titles(r, o, h, 70)
				local vl = Label({ Text = tostring(val), TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Right, Position = UDim2.new(1, -74, 0, o.Description and 10 or 8), Size = UDim2.new(0, 60, 0, 18), Parent = r })
				if not o.Description then
					for _, c in ipairs(r:GetChildren()) do
						if c:IsA("TextLabel") and c ~= vl then c.Size = UDim2.new(1, -98, 0, 18); c.Position = UDim2.fromOffset(14, 8) end
					end
				end
				local track = New("TextButton", { Text = "", AutoButtonColor = false, Position = UDim2.new(0, 14, 1, -18), Size = UDim2.new(1, -28, 0, 6), BackgroundColor3 = Theme.Hover, Parent = r }, { Corner(3) })
				local fill = New("Frame", { Size = UDim2.fromScale(0, 1), BackgroundColor3 = Theme.Accent, Parent = track }, { Corner(3) })
				local S = {}
				local function set(v, fire)
					v = math.clamp(math.round(v / step) * step, min, max)
					val = v
					fill.Size = UDim2.fromScale((v - min) / (max - min), 1)
					vl.Text = tostring(v)
					if o.Flag then Library.Flags[o.Flag] = v end
					if fire and o.Callback then task.spawn(o.Callback, v) end
				end
				function S:Set(v) set(v, true) end
				function S:Get() return val end
				local dragging = false
				local function upd(x) set(min + (max - min) * math.clamp((x - track.AbsolutePosition.X) / track.AbsoluteSize.X, 0, 1), true) end
				track.InputBegan:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = true; upd(i.Position.X) end
				end)
				UserInputService.InputEnded:Connect(function(i)
					if i.UserInputType == Enum.UserInputType.MouseButton1 or i.UserInputType == Enum.UserInputType.Touch then dragging = false end
				end)
				UserInputService.InputChanged:Connect(function(i)
					if dragging and (i.UserInputType == Enum.UserInputType.MouseMovement or i.UserInputType == Enum.UserInputType.Touch) then upd(i.Position.X) end
				end)
				set(val, false)
				return S
			end

			function T:AddInput(o)
				local h = HeadH(o)
				local r = Row(h, o.Name)
				Titles(r, o, h, 230)
				local tb = New("TextBox", {
					Text = o.Default or "", PlaceholderText = o.Placeholder or "...", PlaceholderColor3 = Theme.SubText, ClearTextOnFocus = false,
					FontFace = SEMI, TextSize = 12, TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = Theme.Field,
					Size = UDim2.fromOffset(220, 34), Position = UDim2.new(1, -234, 0.5, -17), Parent = r,
				}, { Corner(8), Stroke(), Pad(12, 0, 12, 0) })
				tb.FocusLost:Connect(function()
					if o.Flag then Library.Flags[o.Flag] = tb.Text end
					if o.Callback then task.spawn(o.Callback, tb.Text) end
				end)
				return { Set = function(_, v) tb.Text = v end, Get = function() return tb.Text end }
			end

			function T:AddDropdown(o)
				local items = o.Options or {}
				local multi = o.Multi or false
				local headH = HeadH(o)
				local r = Row(headH, o.Name); r.ClipsDescendants = true
				Titles(r, o, headH, 230)

				local btn = New("TextButton", { Text = "", AutoButtonColor = false, Size = UDim2.fromOffset(220, 34), Position = UDim2.new(1, -234, 0, (headH - 34) / 2), BackgroundColor3 = Theme.Field, Parent = r }, { Corner(8), Stroke() })
				local btnText = Label({ Text = "None", TextSize = 12, Position = UDim2.fromOffset(12, 0), Size = UDim2.new(1, -38, 1, 0), TextTruncate = Enum.TextTruncate.AtEnd, Parent = btn })
				local iconBox = New("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -26, 0.5, -8), BackgroundTransparency = 1, Parent = btn })
				Draw.updown(iconBox, Theme.SubText)

				local panel = New("Frame", { Position = UDim2.fromOffset(10, headH + 2), Size = UDim2.new(1, -20, 0, 100), BackgroundColor3 = Theme.Background, BackgroundTransparency = 0.1, Parent = r }, { Corner(8), Stroke() })
				local search = New("TextBox", {
					PlaceholderText = "Search", PlaceholderColor3 = Theme.SubText, Text = "", ClearTextOnFocus = false, FontFace = SEMI, TextSize = 12,
					TextColor3 = Theme.Text, TextXAlignment = Enum.TextXAlignment.Left, BackgroundColor3 = Theme.Element,
					Position = UDim2.fromOffset(8, 8), Size = UDim2.new(1, -16, 0, 30), Parent = panel,
				}, { Corner(6), Pad(10, 0, 8, 0) })
				local list = New("ScrollingFrame", {
					Position = UDim2.fromOffset(8, 44), Size = UDim2.new(1, -16, 1, -52), BackgroundTransparency = 1, BorderSizePixel = 0,
					ScrollBarThickness = 3, ScrollBarImageColor3 = Theme.Stroke, AutomaticCanvasSize = Enum.AutomaticSize.Y, CanvasSize = UDim2.new(), Parent = panel,
				}, { New("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }) })

				local selected, entries, open = {}, {}, false
				if multi then for _, v in ipairs(o.Default or {}) do selected[v] = true end
				elseif o.Default ~= nil then selected[o.Default] = true end

				local function value()
					if multi then
						local out = {}
						for _, it in ipairs(items) do if selected[it] then table.insert(out, it) end end
						return out
					end
					for _, it in ipairs(items) do if selected[it] then return it end end
				end
				local function summary()
					local names = {}
					for _, it in ipairs(items) do if selected[it] then table.insert(names, tostring(it)) end end
					if #names == 0 then return "None" end
					if #names <= 2 then return table.concat(names, ", ") end
					return #names .. " selected"
				end
				local function height()
					local vis = 0
					for _, e in ipairs(entries) do if e.Btn.Visible then vis += 1 end end
					local panelH = 52 + math.clamp(vis, 1, 5) * 32
					panel.Size = UDim2.new(1, -20, 0, panelH)
					return headH + panelH + 12
				end
				local function refreshUI()
					btnText.Text = summary()
					for _, e in ipairs(entries) do
						local on = selected[e.Item] == true
						e.Check.Visible = on
						e.Text.TextColor3 = on and Theme.Text or Theme.SubText
						e.Btn.BackgroundTransparency = on and 0.15 or 1
					end
					if o.Flag then Library.Flags[o.Flag] = value() end
				end
				local function fire()
					refreshUI()
					if o.Callback then task.spawn(o.Callback, value()) end
				end
				local function setOpen(s)
					open = s
					iconBox:ClearAllChildren()
					if s then Draw.up(iconBox, Theme.Text) else Draw.updown(iconBox, Theme.SubText) end
					if s then search.Text = "" end
					Tween(r, { Size = UDim2.new(1, 0, 0, s and height() or headH) })
				end
				local function build()
					for _, e in ipairs(entries) do e.Btn:Destroy() end
					entries = {}
					for i, it in ipairs(items) do
						local b = New("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, BackgroundColor3 = Theme.Hover, Size = UDim2.new(1, -6, 0, 32), LayoutOrder = i, Parent = list }, { Corner(6) })
						local tx = Label({ Text = tostring(it), TextColor3 = Theme.SubText, TextSize = 12, Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -40, 1, 0), Parent = b })
						local ck = New("Frame", { Size = UDim2.fromOffset(16, 16), Position = UDim2.new(1, -28, 0.5, -8), BackgroundTransparency = 1, Visible = false, Parent = b })
						Draw.check(ck, Theme.Text)
						local e = { Item = it, Btn = b, Text = tx, Check = ck, Key = string.lower(tostring(it)) }
						b.MouseEnter:Connect(function() if not selected[it] then Tween(b, { BackgroundTransparency = 0.5 }) end end)
						b.MouseLeave:Connect(function() if not selected[it] then Tween(b, { BackgroundTransparency = 1 }) end end)
						b.MouseButton1Click:Connect(function()
							if multi then selected[it] = not selected[it] or nil else selected = { [it] = true } end
							fire()
							if not multi then setOpen(false) end
						end)
						entries[#entries + 1] = e
					end
					refreshUI()
				end

				search:GetPropertyChangedSignal("Text"):Connect(function()
					local q = string.lower(search.Text)
					for _, e in ipairs(entries) do e.Btn.Visible = (q == "" or string.find(e.Key, q, 1, true) ~= nil) end
					if open then Tween(r, { Size = UDim2.new(1, 0, 0, height()) }, 0.1) end
				end)
				btn.MouseButton1Click:Connect(function() setOpen(not open) end)

				build()
				if o.Callback and next(selected) then task.spawn(o.Callback, value()) end

				local D = {}
				function D:Get() return value() end
				function D:Set(v)
					selected = {}
					if multi then for _, x in ipairs(v or {}) do selected[x] = true end elseif v ~= nil then selected[v] = true end
					fire()
				end
				function D:Refresh(newItems)
					items = newItems or {}
					local keep = {}
					for _, it in ipairs(items) do if selected[it] then keep[it] = true end end
					selected = keep
					build()
					if open then Tween(r, { Size = UDim2.new(1, 0, 0, height()) }, 0.1) end
				end
				return D
			end

			-- group collapsible: "Auto Steal  ● 1 on  v"
			function T:AddGroup(o)
				o = type(o) == "string" and { Name = o } or o
				bumpFn()
				local G = {}
				local holder = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = nextOrder(), Parent = parent },
					{ New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })
				local gh = New("TextButton", { Text = "", AutoButtonColor = false, BackgroundTransparency = 1, Size = UDim2.new(1, 0, 0, 40), LayoutOrder = 0, Parent = holder })
				local gi = ResolveIcon(o.Icon)
				if gi then
					New("ImageLabel", { BackgroundTransparency = 1, Image = gi.Image or "", ImageRectOffset = gi.RectOffset or Vector2.zero, ImageRectSize = gi.RectSize or Vector2.zero, ImageColor3 = Theme.Text, Size = UDim2.fromOffset(18, 18), Position = UDim2.fromOffset(4, 11), Parent = gh })
				end
				Label({ Text = o.Name, TextSize = 13, Position = UDim2.fromOffset(gi and 34 or 4, 0), Size = UDim2.new(1, -120, 1, 0), Parent = gh })
				local chev = New("Frame", { Size = UDim2.fromOffset(16, 16), AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.new(1, -16, 0.5, 0), BackgroundTransparency = 1, Parent = gh })
				Draw.down(chev, Theme.SubText)
				local cnt = Label({ Text = "0 on", TextSize = 11, TextColor3 = Theme.SubText, TextXAlignment = Enum.TextXAlignment.Right, Size = UDim2.fromOffset(60, 40), Position = UDim2.new(1, -92, 0, 0), Parent = gh })
				local dot = Dot(gh, Theme.SubText)
				local body = New("Frame", { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, BackgroundTransparency = 1, LayoutOrder = 1, Parent = holder },
					{ New("UIListLayout", { Padding = UDim.new(0, 8), SortOrder = Enum.SortOrder.LayoutOrder }) })

				local function update()
					local on = 0
					for _, tg in ipairs(G._toggles) do if tg:IsOn() then on += 1 end end
					cnt.Text = on .. " on"
					local col = on > 0 and Theme.Green or Theme.SubText
					cnt.TextColor3 = col; dot.BackgroundColor3 = col
					if onChange then onChange() end
				end
				local function placeDot() dot.Position = UDim2.new(1, -44 - cnt.TextBounds.X, 0.5, -3) end
				cnt:GetPropertyChangedSignal("TextBounds"):Connect(placeDot)
				placeDot()
				attach(G, body, function() end, update)

				local open = o.Open == true -- default: group ketutup pas awal
				body.Visible = open
				chev.Rotation = open and 0 or -90
				gh.MouseButton1Click:Connect(function()
					open = not open
					body.Visible = open
					Tween(chev, { Rotation = open and 0 or -90 })
				end)
				task.defer(update)
				return G
			end
		end

		attach(Tab, page, bump)

		table.insert(Window.Tabs, Tab)
		if #Window.Tabs == 1 then select() end
		return Tab
	end

	table.insert(Library.Windows, Window)
	return Window
end

return Library
