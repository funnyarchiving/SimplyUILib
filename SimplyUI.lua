--[[SimplyUI v1.0

   local UI = loadstring(game:HttpGet(url))()
   local ui = UI.new{ Theme = { accent = Color3.fromRGB(126,92,214) } }
   local win = ui:Window{ Title = "Tool", Centered = true }
   win:Header{ Text = "Settings" }
   win:Slider{ Label = "Speed", Maximum = 5, Flag = "Speed" }
   ui.Flags.Changed:Connect(function(n,v) print(n,v) end)

]]
local Players = game:GetService("Players")
local Lighting = game:GetService("Lighting")
local UIS = game:GetService("UserInputService")
local TS = game:GetService("TweenService")
local HS = game:GetService("HttpService")

local E = Enum
local UIT = E.UserInputType
local TA = E.TextXAlignment
local AS = E.AutomaticSize
local FD = E.FillDirection
local UI2 = UDim2.new
local FS = UDim2.fromScale
local UD = UDim.new
local V2 = Vector2.new
local C3 = Color3.fromRGB

local UI = {}
UI.__index = UI
UI.Version = "1.0.0"
UI.Build = "complete-01"

-- misc

local function sp(o, k, v) o[k] = v end

local function mk(c, p)
    local o = Instance.new(c)
    local par
    if p then
        for k, v in pairs(p) do
            if k == "Parent" then par = v else pcall(sp, o, k, v) end
        end
    end
    if par then o.Parent = par end
    return o
end

local function fr(p) return mk("Frame", p) end
local function tx(p) return mk("TextLabel", p) end
local function bt(p) p.Text = p.Text or "" p.AutoButtonColor = false return mk("TextButton", p) end

local function rnd(v) return math.floor(v + 0.5) end

local function cl(v, a, b)
    if a and v < a then return a end
    if b and v > b then return b end
    return v
end

local function rd(v, st)
    if not st or st <= 0 then return v end
    return math.floor(v / st + 0.5) * st
end

local function cal(f, ...)
    if type(f) ~= "function" then return end
    local ok, err = pcall(f, ...)
    if not ok then warn("[SimplyUI] " .. tostring(err)) end
end

local function bnd(s, sig, f)
    local c = sig:Connect(f)
    if s then table.insert(s, c) end
    return c
end

local function ubd(s)
    for _, c in ipairs(table.clone(s or {})) do pcall(function() c:Disconnect() end) end
    table.clear(s or {})
end

local function pad(o, s)
    local p = mk("UIPadding", { Parent = o })
    local function u(v) return typeof(v) == "number" and UD(0, v) or v end
    if type(s) == "table" then
        p.PaddingTop = u(s.Top or 0)
        p.PaddingBottom = u(s.Bottom or 0)
        p.PaddingLeft = u(s.Left or 0)
        p.PaddingRight = u(s.Right or 0)
    elseif s then
        local v = u(s)
        p.PaddingTop, p.PaddingBottom, p.PaddingLeft, p.PaddingRight = v, v, v, v
    end
    return p
end

local function crn(o, r) return mk("UICorner", { CornerRadius = r or UD(0, 5), Parent = o }) end

local function strk(o, c, t, tr)
    return mk("UIStroke", {
        Color = c or Color3.new(1, 1, 1),
        Thickness = t or 1,
        Transparency = tr or 0,
        ApplyStrokeMode = E.ApplyStrokeMode.Border,
        LineJoinMode = E.LineJoinMode.Round,
        Parent = o,
    })
end

local function stk(o, f, sp2, al, hor)
    local l = mk("UIListLayout", {
        Parent = o,
        SortOrder = E.SortOrder.LayoutOrder,
        FillDirection = f or FD.Vertical,
        Padding = UD(0, sp2 or 0),
        VerticalAlignment = al or E.VerticalAlignment.Top,
    })
    if hor then l.HorizontalAlignment = hor end
    return l
end

local function ap(o, p, an, t)
    local anim = { Color3 = 1, UDim2 = 1, number = 1, Vector2 = 1 }
    local dir, sm = {}, {}
    for k, v in pairs(p) do
        if an and anim[typeof(v)] then sm[k] = v else dir[k] = v end
    end
    for k, v in pairs(dir) do pcall(sp, o, k, v) end
    if next(sm) then
        pcall(function()
            TS:Create(o, TweenInfo.new(t or 0.09, E.EasingStyle.Quad, E.EasingDirection.Out), sm):Play()
        end)
    end
end

local PRESS = { [UIT.MouseButton1] = 1, [UIT.MouseButton2] = 1, [UIT.Touch] = 1 }
local MOVE = { [UIT.MouseMovement] = 1, [UIT.Touch] = 1 }
local function prs(i) return PRESS[i.UserInputType] == 1 end
local function mve(i) return MOVE[i.UserInputType] == 1 end

local function esc(s)
    return (s:gsub("[<>&]", function(c)
        if c == "<" then return "<" elseif c == ">" then return ">" end
        return "&"
    end))
end

-- frame drawn icon, no asset ids

local function ico(par, name, color, size)
    local h = fr({
        BackgroundTransparency = 1,
        AnchorPoint = V2(0.5, 0.5),
        Position = FS(0.5, 0.5),
        Size = UDim2.fromOffset(size, size),
        Parent = par,
    })
    local function line(len, th, rot, at)
        fr({
            BackgroundColor3 = color, BorderSizePixel = 0,
            AnchorPoint = V2(0.5, 0.5),
            Position = at or FS(0.5, 0.5),
            Size = UDim2.fromOffset(len, th), Rotation = rot, Parent = h,
        })
    end
    local function ring(d, th)
        local c = fr({ BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = UDim2.fromScale(d, d), Parent = h })
        crn(c, UD(1, 0))
        strk(c, color, th, 0)
    end
    local function blk(w, ht, at)
        local s = fr({ BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = at or FS(0.5, 0.5), Size = UDim2.fromScale(w, ht), Parent = h })
        crn(s, UD(0, 1))
        return s
    end
    if name == "record" then
        blk(0.55, 0.55)
        crn(h:FindFirstChildOfClass("Frame"), UD(1, 0))
    elseif name == "play" then
        line(size * 0.34, size * 0.34, 45, FS(0.44, 0.5))
        line(size * 0.34, size * 0.34, -45, FS(0.44, 0.5))
    elseif name == "ring" then
        ring(0.66, 1.6)
    elseif name == "gear" or name == "settings" then
        ring(0.54, 1.5) blk(0.18, 0.18)
    elseif name == "spark" then
        line(size * 0.55, 1.6, 0) line(size * 0.55, 1.6, 90)
        line(size * 0.34, 1.3, 45) line(size * 0.34, 1.3, -45)
    elseif name == "film" then
        local o = fr({ BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = UDim2.fromScale(0.72, 0.56), Parent = h })
        crn(o, UD(0, 2)) strk(o, color, 1.4, 0)
        for i = 1, 2 do
            fr({ BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, i == 1 and 0.29 or 0.71), Size = UI2(0.6, 0, 0, 1), Parent = o })
        end
    elseif name == "grid" then
        for i = 1, 4 do
            local col = (i - 1) % 2 local row = math.floor((i - 1) / 2)
            fr({ BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = FS(0.26 + col * 0.48, 0.26 + row * 0.48), Size = UDim2.fromScale(0.3, 0.3), Parent = h })
        end
    elseif name == "chart" then
        for i, ht in ipairs({ 0.3, 0.55, 0.42, 0.72 }) do
            fr({ BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = V2(0.5, 1), Position = FS(0.16 + (i - 1) * 0.23, 0.82), Size = UDim2.fromScale(0.14, ht), Parent = h })
        end
    elseif name == "bars" then
        for i = 1, 3 do
            fr({ BackgroundColor3 = color, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.22 + (i - 1) * 0.28), Size = UI2(0.66, 0, 0, 1.5), Parent = h })
        end
    elseif name == "close" then
        line(size * 0.6, 1.5, 45) line(size * 0.6, 1.5, -45)
    elseif name == "arrow" then
        line(size * 0.5, 1.5, 45, FS(0.42, 0.5))
        line(size * 0.5, 1.5, -45, FS(0.42, 0.5))
    else
        blk(0.44, 0.44)
        crn(h:FindFirstChildOfClass("Frame"), UD(1, 0))
    end
    return h
end

-- signal

local Sig = {}
Sig.__index = Sig
function Sig.new() return setmetatable({ _l = {} }, Sig) end
function Sig:Connect(f)
    local e = { f = f, on = true }
    table.insert(self._l, e)
    local l = self._l
    return { Disconnect = function()
        if not e.on then return end
        e.on = false
        local i = table.find(l, e)
        if i then table.remove(l, i) end
    end }
end
function Sig:Fire(...)
    for _, e in ipairs(table.clone(self._l)) do
        if e.on then cal(e.f, ...) end
    end
end

-- theme

local DEFAULT = {
    bg = C3(24, 24, 30), panel = C3(33, 33, 41), raised = C3(44, 44, 55),
    hover = C3(56, 56, 70), line = C3(58, 58, 72),
    accent = C3(104, 122, 255), accentHover = C3(126, 142, 255), accentSoft = C3(52, 58, 106),
    text = C3(238, 238, 245), dim = C3(158, 158, 176), faint = C3(112, 112, 130),
    danger = C3(238, 96, 96), ok = C3(104, 208, 132), shadow = C3(6, 6, 10),
}

local Themes = {}
local function resolve(spec)
    if spec == nil then return DEFAULT end
    if type(spec) == "string" then return Themes[spec] or DEFAULT end
    if type(spec) ~= "table" or spec == DEFAULT then return spec or DEFAULT end
    local m = {}
    for k, v in pairs(DEFAULT) do m[k] = v end
    for k, v in pairs(spec) do m[k] = v end
    return m
end

local FT = Font.new("rbxasset://fonts/families/Montserrat.json", E.FontWeight.Medium)
local FB = Font.new("rbxasset://fonts/families/Montserrat.json", E.FontWeight.SemiBold)
local FM = Font.new("rbxasset://fonts/families/RobotoMono.json")
local SZ = { xs = 11, sm = 12, md = 13, lg = 15 }
local RD = { sm = UD(0, 4), md = UD(0, 6), lg = UD(0, 9), pill = UD(1, 0) }

-- flags

local Fl = {}
Fl.__index = Fl
function Fl.new() return setmetatable({ _m = {}, _v = {}, Changed = Sig.new() }, Fl) end
function Fl:Bind(n, w)
    self._m[n] = w
    local ok, v = pcall(function() return w:Get() end)
    if ok then self._v[n] = v end
    return w
end
function Fl:Get(n)
    local w = self._m[n]
    if w then
        local ok, v = pcall(function() return w:Get() end)
        if ok then return v end
    end
    return self._v[n]
end
function Fl:Set(n, v)
    local w = self._m[n]
    if w and w.Set then w:Set(v) else self._v[n] = v self.Changed:Fire(n, v) end
end
function Fl:Push(n, v) self._v[n] = v self.Changed:Fire(n, v) end
function Fl:Snapshot()
    local o = {}
    for n in pairs(self._m) do
        local ok, v = pcall(function() return self:Get(n) end)
        if ok then o[n] = v end
    end
    return o
end
function Fl:Serialize()
    local ok, s = pcall(function() return HS:JSONEncode(self:Snapshot()) end)
    return ok and s or nil
end
function Fl:Load(d)
    if type(d) == "string" then
        local ok, dec = pcall(function() return HS:JSONDecode(d) end)
        if not ok then return false end
        d = dec
    end
    for n, v in pairs(d or {}) do if self._m[n] then self:Set(n, v) end end
    return true
end

-- handle

local HMS = {}
function HMS:Get() return rawget(self, "Value") end
function HMS:OnChanged(f)
    if not rawget(self, "_sig") then rawset(self, "_sig", Sig.new()) end
    return rawget(self, "_sig"):Connect(f)
end
function HMS:_emit(v)
    local s = rawget(self, "_sig")
    if s then s:Fire(v, self) end
    local fl, fs = rawget(self, "_flag"), rawget(self, "_flags")
    if fl and fs then fs:Push(fl, v) end
    return self
end
function HMS:SetVisible(v)
    v = v ~= false
    rawset(self, "Visible", v)
    if self.Object then self.Object.Visible = v end
    return self
end
function HMS:ToggleVisible() return self:SetVisible(not rawget(self, "Visible")) end
function HMS:SetEnabled(v)
    v = v ~= false
    rawset(self, "Enabled", v)
    pcall(sp, self.Object, "Interactable", v)
    return self
end
function HMS:Destroy()
    if rawget(self, "_dead") then return end
    rawset(self, "_dead", true)
    ubd(rawget(self, "_conns"))
    if self.Object then self.Object:Destroy() end
end

local HMT = {}
HMT.__index = function(t, k)
    local v = rawget(t, k)
    if v ~= nil then return v end
    local o = rawget(t, "Object")
    if o then
        local ok, r = pcall(function() return o[k] end)
        if ok then return r end
    end
end
HMT.__newindex = function(t, k, v)
    if type(v) == "function" then rawset(t, k, v) return end
    local ks = rawget(t, "_keys")
    if ks and ks[k] then rawset(t, k, v) return end
    local o = rawget(t, "Object")
    if o then
        local ok = pcall(sp, o, k, v)
        if ok then return end
    end
    rawset(t, k, v)
end
HMT.__tostring = function(t) return "SimplyUI<" .. tostring(rawget(t, "Type")) .. ">" end

local function HN(obj, ty, state, methods, conns)
    local t = {}
    for k, v in pairs(HMS) do t[k] = v end
    if methods then for k, v in pairs(methods) do t[k] = v end end
    local keys = {}
    if state then
        for k, v in pairs(state) do t[k] = v keys[k] = true end
    end
    t.Object = obj t.Type = ty t._keys = keys t._conns = conns or {}
    if not t.Set then
        t.Set = function(me, v) rawset(me, "Value", v) return me:_emit(v) end
    end
    return setmetatable(t, HMT)
end

-- widgets + container

local W = {}
local CN = {}

CN.__index = function(t, k)
    local m = rawget(CN, k)
    if m then return m end
    if W[k] then return function(self, p) return self:Spawn(k, p) end end
end

function CN.new(o, ui, kind)
    return setmetatable({ Object = o, _ui = ui, _kind = kind or "page", _kids = {}, _rows = {}, _n = 0 }, CN)
end
function CN:Next(p)
    if p and p.LayoutOrder then
        self._n = math.max(self._n, p.LayoutOrder)
        return p.LayoutOrder
    end
    self._n = self._n + 1
    return self._n
end
function CN:Bind(o, m) return self._ui:_paint(o, m) end
function CN:Theme() return self._ui.theme end

function CN:Spawn(name, props)
    local s = W[name]
    if not s then error("[SimplyUI] unknown widget " .. tostring(name), 2) end
    local p = {}
    for k, v in pairs(s.D or {}) do p[k] = v end
    for k, v in pairs(props or {}) do p[k] = v end
    if p.Parent == nil then p.Parent = self.Object end
    if p.LayoutOrder == nil then p.LayoutOrder = self._n + 1 end
    if p.Label ~= nil and s.F and not p.NoField then return self:_field(s, p) end
    if p.Size == nil and p.Width and not s.FULL then p.Size = UDim2.fromOffset(p.Width, p.Height or 26) end
    self._n = math.max(self._n, p.LayoutOrder)
    local r = s.B(self, p)
    if type(r) == "table" and getmetatable(r) == CN then
        table.insert(self._kids, r)
        return r
    end
    self:_attach(r, p, s)
    return r
end

function CN:_attach(h, p)
    rawset(h, "_container", self)
    if p.Flag then
        local fs = self._ui.Flags
        fs:Bind(p.Flag, h)
        rawset(h, "_flag", p.Flag)
        rawset(h, "_flags", fs)
    end
    if p.Enabled == false and type(h.SetDisabled) == "function" then h:SetDisabled(true) end
    if p.Visible == false then h:SetVisible(false) end
    table.insert(self._kids, h)
    return h
end

function CN:_field(s, p)
    local ui = self._ui
    local th = ui.theme
    local w = p.Width or s.FW or 150
    local ht = p.Height or s.FH or 28
    local row = fr({
        Name = "Field", BackgroundTransparency = 1,
        Size = UI2(1, 0, 0, ht),
        LayoutOrder = p.LayoutOrder, Parent = p.Parent,
    })
    self._n = math.max(self._n, p.LayoutOrder)
    local lb = tx({
        BackgroundTransparency = 1, Text = tostring(p.Label), FontFace = FT, TextSize = SZ.md,
        TextXAlignment = TA.Left, Size = UI2(1, -(w + 10), 1, 0), Parent = row,
    })
    self:Bind(lb, { TextColor3 = "text" })
    local slot = fr({
        Name = "Control", BackgroundTransparency = 1,
        AnchorPoint = V2(1, 0.5), Position = UI2(1, 0, 0.5, 0),
        Size = UDim2.fromOffset(w, ht), Parent = row,
    })
    local ip = {}
    for k, v in pairs(p) do ip[k] = v end
    ip.Label = nil ip.NoField = true ip.Width = nil ip.Parent = slot
    ip.Size = ip.Size or UDim2.fromScale(1, 1)
    local h = s.B(self, ip)
    rawset(h, "_container", self)
    rawset(h, "_fieldLabel", lb)
    if p.Flag then
        local fs = ui.Flags
        fs:Bind(p.Flag, h)
        rawset(h, "_flag", p.Flag)
        rawset(h, "_flags", fs)
    end
    if p.Enabled == false and type(h.SetDisabled) == "function" then h:SetDisabled(true) end
    table.insert(self._kids, h)
    table.insert(self._rows, row)
    return h
end

function CN:Clear()
    for _, k in ipairs(table.clone(self._kids)) do
        if getmetatable(k) == CN then pcall(function() k:Clear() end)
        else pcall(function() k:Destroy() end) end
    end
    table.clear(self._kids)
    for _, r in ipairs(table.clone(self._rows)) do r:Destroy() end
    table.clear(self._rows)
    self._n = 0
    return self
end
function CN:Destroy() self:Clear() self.Object:Destroy() end

-- text + layout widgets

local function simpleLabel(c, p)
    local t = tx({
        Name = "Label", BackgroundTransparency = 1, Text = tostring(p.Text),
        FontFace = p.Bold and FB or FT, TextSize = p.TextSize or SZ.md,
        TextWrapped = p.Wrap == true,
        TextXAlignment = p.Align == "Center" and TA.Center or p.Align == "Right" and TA.Right or TA.Left,
        TextTruncate = p.Wrap and E.TextTruncate.None or E.TextTruncate.AtEnd,
        Size = p.Size or (p.Wrap and UI2(1, 0, 0, 0) or UI2(1, 0, 0, p.Height or 18)),
        AutomaticSize = p.Wrap and AS.Y or AS.None,
        LayoutOrder = p.LayoutOrder, Parent = p.Parent,
    })
    c:Bind(t, { TextColor3 = p.Tone or "text" })
    return HN(t, "Label", { Value = p.Text, Visible = true, Enabled = true }, {
        Set = function(me, v) rawset(me, "Value", v) t.Text = tostring(v) return me end,
    })
end
W.Label = { D = { Text = "", Wrap = false, Align = "Left", Height = 18 }, B = simpleLabel }

W.Separator = { D = { Text = nil }, B = function(c, p)
    local h = fr({
        Name = "Separator", BackgroundTransparency = p.Text and 1 or 0.55, BorderSizePixel = 0,
        Size = UI2(1, 0, 0, p.Text and 18 or 1), LayoutOrder = p.LayoutOrder, Parent = p.Parent,
    })
    if not p.Text then
        c:Bind(h, { BackgroundColor3 = "line" })
        return HN(h, "Separator", { Visible = true })
    end
    local cap = tx({ BackgroundTransparency = 1, Text = tostring(p.Text), FontFace = FB, TextSize = SZ.xs, TextXAlignment = TA.Center, Size = UDim2.fromScale(1, 1), Parent = h })
    c:Bind(cap, { TextColor3 = "faint" })
    for side = 0, 1 do
        local ln = fr({ BackgroundTransparency = 0.5, BorderSizePixel = 0, Size = UI2(0.5, -28, 0, 1), Position = FS(side, 0.5), AnchorPoint = V2(side, 0.5), Parent = h })
        c:Bind(ln, { BackgroundColor3 = "line" })
    end
    return HN(h, "Separator", { Visible = true })
end }

W.Header = { D = { Text = "Header", Subtext = nil }, B = function(c, p)
    local h = fr({ Name = "Header", BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    stk(h, nil, 2)
    local t = tx({ BackgroundTransparency = 1, Text = tostring(p.Text), FontFace = FB, TextSize = SZ.lg, TextXAlignment = TA.Left, Size = UI2(1, 0, 0, 18), LayoutOrder = 1, Parent = h })
    c:Bind(t, { TextColor3 = "text" })
    local sb
    if p.Subtext then
        sb = tx({ BackgroundTransparency = 1, Text = tostring(p.Subtext), FontFace = FT, TextSize = SZ.sm, TextWrapped = true, TextXAlignment = TA.Left, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, LayoutOrder = 2, Parent = h })
        c:Bind(sb, { TextColor3 = "dim" })
    end
    return HN(h, "Header", { Visible = true, Enabled = true }, {
        Set = function(me, v) t.Text = tostring(v) return me end,
        SetSubtext = function(me, v) if sb then sb.Text = tostring(v) end return me end,
    })
end }

W.Badge = { D = { Text = "BETA", Tone = "accent" }, B = function(c, p)
    local th = c:Theme()
    local col = p.Tone == "danger" and th.danger or p.Tone == "ok" and th.ok or th.accent
    local ch = fr({ Name = "Badge", BackgroundColor3 = col, BackgroundTransparency = 0.78, BorderSizePixel = 0, Size = UDim2.fromOffset(0, 17), AutomaticSize = AS.X, LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(ch, RD.pill)
    pad(ch, { Left = 7, Right = 7 })
    local lb = tx({ BackgroundTransparency = 1, Text = tostring(p.Text), FontFace = FB, TextSize = SZ.xs, TextColor3 = th.text, Size = UDim2.fromOffset(0, 13), AutomaticSize = AS.X, Parent = ch })
    return HN(ch, "Badge", { Value = p.Text, Visible = true }, {
        Set = function(me, v) lb.Text = tostring(v) return me end,
    })
end }

W.Spacer = { D = { Height = 8 }, B = function(c, p)
    local h = fr({ Name = "Spacer", BackgroundTransparency = 1, Size = UI2(1, 0, 0, p.Height), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    return HN(h, "Spacer", { Visible = true })
end }

W.Group = { D = { Title = nil, Padding = 10, Gap = 6, Card = true }, B = function(c, p)
    local card = fr({ Name = "Group", BackgroundTransparency = p.Card and 0 or 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(card, RD.md)
    if p.Card then
        c:Bind(card, { BackgroundColor3 = "panel" })
        strk(card, c:Theme().line, 1, 0.55)
    end
    pad(card, p.Padding)
    local body = fr({ Name = "Body", BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, Parent = card })
    stk(body, nil, p.Gap)
    local n = CN.new(body, c._ui, "group")
    if p.Title then
        local t = tx({ BackgroundTransparency = 1, Text = tostring(p.Title), FontFace = FB, TextSize = SZ.xs, TextXAlignment = TA.Left, Size = UI2(1, 0, 0, 14), LayoutOrder = 0, Parent = body })
        c:Bind(t, { TextColor3 = "dim" })
    end
    return n
end }

W.Row = { D = { Spacing = 6, Height = 26, Fill = false }, B = function(c, p)
    local h = fr({ Name = "Row", BackgroundTransparency = 1, Size = UI2(1, 0, 0, p.Height), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    local l = stk(h, FD.Horizontal, p.Spacing, E.VerticalAlignment.Center)
    if p.Fill then l.HorizontalFlex = E.UIFlexAlignment.Fill end
    return CN.new(h, c._ui, "row")
end }

W.Indent = { D = { Offset = 15, Padding = nil }, B = function(c, p)
    local h = fr({ Name = "Indent", BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    pad(h, { Left = p.Offset })
    local n = CN.new(h, c._ui, "indent")
    return n
end }

W.Bullet = { D = { Padding = 3, Text = nil }, B = function(c, p)
    local th = c:Theme()
    local h = fr({ Name = "Bullet", BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    local dot = fr({ BackgroundColor3 = th.dim, BorderSizePixel = 0, Size = UDim2.fromOffset(5, 5), Position = UI2(0, 2, 0, 7), Parent = h })
    crn(dot, RD.pill)
    local inner = fr({ BackgroundTransparency = 1, Position = UI2(0, 12, 0, 0), Size = UI2(1, -12, 0, 0), AutomaticSize = AS.Y, Parent = h })
    stk(inner, nil, p.Padding)
    return CN.new(inner, c._ui, "bullet")
end }

W.BulletText = { D = {}, B = function(c, p)
    local rows = p.Rows or {}
    for _, r in ipairs(rows) do
        local b = c:Spawn("Bullet", { LayoutOrder = c:Next(nil) })
        b:Spawn("Label", { Text = tostring(r), Wrap = true })
    end
    return HN(c.Object, "BulletText", { Visible = true })
end }

-- buttons

local VAR = {
    primary = { tone = "accent", tr = 0.05, txt = "text", hov = "accentHover" },
    muted = { tone = "raised", tr = 0, txt = "text", hov = "hover" },
    ghost = { tone = "panel", tr = 1, txt = "dim", hov = "hover" },
    danger = { tone = "danger", tr = 0.1, txt = "text", hov = "danger" },
}

W.Button = { D = { Text = "Button", Variant = "primary", Height = 26, Callback = nil }, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local v = VAR[p.Variant] or VAR.primary
    local base, hov, txt = th[v.tone], th[v.hov], th[v.txt]
    local b = bt({ Name = "Button", BackgroundColor3 = base, BackgroundTransparency = v.tr, BorderSizePixel = 0, AutoButtonColor = false, Size = p.Size or UI2(1, 0, 0, p.Height), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(b, RD.sm)
    local lb = tx({ BackgroundTransparency = 1, Text = tostring(p.Text), FontFace = FB, TextSize = SZ.md, TextColor3 = txt, TextXAlignment = TA.Center, TextTruncate = E.TextTruncate.AtEnd, Size = UI2(1, -12, 1, 0), Position = UDim2.fromOffset(6, 0), Parent = b })
    local h = HN(b, "Button", { Value = p.Text, Visible = true, Enabled = true }, {
        Set = function(me, x) rawset(me, "Value", x) lb.Text = tostring(x) return me end,
        SetDisabled = function(me, d)
            d = d == true
            rawset(me, "Enabled", not d) b.Interactable = not d b.Active = not d
            ap(b, { BackgroundTransparency = d and 0.6 or v.tr }, true, 0.09)
            lb.TextColor3 = d and th.faint or txt
            return me
        end,
    }, cs)
    bnd(cs, b.MouseEnter, function() if b.Interactable then ap(b, { BackgroundColor3 = hov, BackgroundTransparency = 0 }, true, 0.09) end end)
    bnd(cs, b.MouseLeave, function() ap(b, { BackgroundColor3 = base, BackgroundTransparency = v.tr }, true, 0.09) end)
    bnd(cs, b.Activated, function() if b.Interactable then cal(p.Callback, h) end end)
    return h
end }

W.SmallButton = { D = { Variant = "muted", Height = 20, Padding = nil }, B = function(c, p)
    local q = {}
    for k, v in pairs(p) do q[k] = v end
    q.Height = p.Height
    if not q.Size and p.Width then q.Size = UDim2.fromOffset(p.Width, p.Height) end
    local b = c:Spawn("Button", q)
    local lb = b.Object:FindFirstChildOfClass("TextLabel")
    if lb then lb.TextSize = SZ.xs end
    return b
end }

W.IconButton = { D = { Icon = "grid", Size2 = 26, Callback = nil }, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local sz = p.Size2 or 26
    local b = bt({ Name = "IconButton", Size = UDim2.fromOffset(sz, sz), BackgroundTransparency = 1, LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(b, RD.sm)
    local hold = fr({ BackgroundTransparency = 1, AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = UDim2.fromScale(0.6, 0.6), Parent = b })
    ico(hold, p.Icon, th.dim, 14)
    local h = HN(b, "IconButton", { Visible = true, Enabled = true }, {}, cs)
    bnd(cs, b.MouseEnter, function() ap(b, { BackgroundTransparency = 0.86, BackgroundColor3 = th.hover }, true, 0.09) end)
    bnd(cs, b.MouseLeave, function() ap(b, { BackgroundTransparency = 1 }, true, 0.09) end)
    bnd(cs, b.Activated, function() cal(p.Callback, h) end)
    return h
end }

W.Image = { D = { Image = "", Callback = nil, Height = 60 }, B = function(c, p)
    local cs = {}
    local b = bt({ Name = "Image", BackgroundTransparency = 1, Text = "", Size = p.Size or UI2(1, 0, 0, p.Height), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    local im = mk("ImageLabel", { BackgroundTransparency = 1, Image = p.Image, Size = UDim2.fromScale(1, 1), ScaleType = E.ScaleType.Fit, Parent = b })
    local h = HN(b, "Image", { Visible = true, Enabled = true }, {
        SetImage = function(me, v) im.Image = v return me end,
    }, cs)
    bnd(cs, b.Activated, function() cal(p.Callback, h) end)
    return h
end }

W.ImageButton = { D = { Image = "", ElementStyle = "Button", Width = 26, Height = 26 }, B = function(c, p)
    local b = c:Spawn("Button", { Text = "", Width = p.Width, Height = p.Height, Variant = "ghost", LayoutOrder = p.LayoutOrder })
    local im = mk("ImageLabel", { BackgroundTransparency = 1, Image = p.Image, Size = UDim2.fromScale(0.6, 0.6), AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Parent = b.Object })
    return b
end }

-- inputs

local function toggleCore(c, p, radio)
    local th = c:Theme()
    local cs = {}
    local size = radio and UDim2.fromOffset(16, 16) or UDim2.fromOffset(16, 16)
    local b = bt({
        Name = radio and "Radiobox" or "Checkbox", BackgroundColor3 = th.panel, BorderSizePixel = 0,
        AutoButtonColor = false, AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5),
        Size = size, LayoutOrder = p.LayoutOrder, Parent = p.Parent,
    })
    crn(b, radio and RD.pill or RD.sm)
    local ol = strk(b, th.line, 1, 0.2)
    local mark = fr({ BackgroundColor3 = th.bg, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = UDim2.fromScale(0.45, 0.45), Visible = false, Parent = b })
    crn(mark, radio and RD.pill or RD.sm)
    local function paint(on)
        mark.Visible = on
        b.BackgroundColor3 = on and th.accent or th.panel
        ol.Color = on and th.accent or th.line
        ol.Transparency = on and 0 or 0.2
    end
    local h = HN(b, radio and "Radiobox" or "Checkbox", { Value = p.Value == true, Visible = true, Enabled = true }, {
        Set = function(me, v)
            v = v == true
            rawset(me, "Value", v) paint(v) me:_emit(v) cal(p.Callback, v, me)
            return me
        end,
        Toggle = function(me) return me:Set(not rawget(me, "Value")) end,
        SetDisabled = function(me, d)
            d = d == true
            rawset(me, "Enabled", not d)
            b.Interactable = not d b.BackgroundTransparency = d and 0.5 or 0
            return me
        end,
    }, cs)
    bnd(cs, b.Activated, function() h:Toggle() end)
    paint(rawget(h, "Value"))
    return h
end
W.Checkbox = { D = { Value = false, Callback = nil }, F = true, FW = 18, FH = 24, B = function(c, p) return toggleCore(c, p, false) end }
W.Radiobox = { D = { Value = false, Callback = nil }, F = true, FW = 18, FH = 24, B = function(c, p) return toggleCore(c, p, true) end }
W.RadioButton = W.Radiobox

W.Switch = { D = { Value = false, Callback = nil }, F = true, FW = 34, FH = 24, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local t = bt({ Name = "Switch", BackgroundColor3 = p.Value and th.accent or th.raised, BorderSizePixel = 0, AutoButtonColor = false, AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = UDim2.fromOffset(34, 18), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(t, RD.pill)
    local kn = fr({ BackgroundColor3 = th.text, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = UI2(p.Value and 1 or 0, p.Value and -9 or 9, 0.5, 0), Size = UDim2.fromOffset(12, 12), Parent = t })
    crn(kn, RD.pill)
    local h = HN(t, "Switch", { Value = p.Value == true, Visible = true, Enabled = true }, {
        Set = function(me, v)
            v = v == true
            if rawget(me, "Value") == v then return me end
            rawset(me, "Value", v)
            ap(t, { BackgroundColor3 = v and th.accent or th.raised }, true, 0.1)
            ap(kn, { Position = UI2(v and 1 or 0, v and -9 or 9, 0.5, 0) }, true, 0.1)
            me:_emit(v) cal(p.Callback, v, me)
            return me
        end,
        Toggle = function(me) return me:Set(not rawget(me, "Value")) end,
        SetDisabled = function(me, d)
            d = d == true
            rawset(me, "Enabled", not d) t.Interactable = not d t.BackgroundTransparency = d and 0.5 or 0
            return me
        end,
    }, cs)
    bnd(cs, t.Activated, function() h:Toggle() end)
    return h
end }

W.Radio = { D = { Options = {}, Value = nil, Callback = nil, Height = 22 }, B = function(c, p)
    local th = c:Theme()
    local holder = fr({ Name = "Radio", BackgroundTransparency = 1, Size = UI2(1, 0, 0, p.Height), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    stk(holder, FD.Horizontal, 12, E.VerticalAlignment.Center)
    local ents = {}
    local cs = {}
    local h = HN(holder, "Radio", { Value = p.Value, Visible = true, Enabled = true }, {
        Set = function(me, v)
            rawset(me, "Value", v)
            for _, e in ipairs(ents) do
                local on = e.v == v
                e.dot.Visible = on
                e.ring.BackgroundColor3 = on and th.accent or th.panel
                e.lb.TextColor3 = on and th.text or th.dim
            end
            me:_emit(v) cal(p.Callback, v, me)
            return me
        end,
        SetDisabled = function(me, d)
            for _, e in ipairs(ents) do e.btn.Interactable = d ~= true end
            return me
        end,
    }, cs)
    local opts = p.Options
    if #opts == 0 then opts = { "Option A", "Option B" } end
    for i, o in ipairs(opts) do
        local v, s = o, tostring(o)
        if type(o) == "table" then v = o.Value s = o.Label or tostring(v) end
        local it = bt({ BackgroundTransparency = 1, AutoButtonColor = false, Size = UDim2.fromOffset(0, p.Height), AutomaticSize = AS.X, LayoutOrder = i, Parent = holder })
        stk(it, FD.Horizontal, 6, E.VerticalAlignment.Center)
        local ring = fr({ BackgroundColor3 = th.panel, BorderSizePixel = 0, Size = UDim2.fromOffset(12, 12), LayoutOrder = 1, Parent = it })
        crn(ring, RD.pill) strk(ring, th.line, 1, 0.1)
        local dot = fr({ BackgroundColor3 = th.bg, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = FS(0.5, 0.5), Size = UDim2.fromScale(0.45, 0.45), Visible = false, Parent = ring })
        crn(dot, RD.pill)
        local lb = tx({ BackgroundTransparency = 1, Text = s, FontFace = FT, TextSize = SZ.sm, Size = UDim2.fromOffset(0, 14), AutomaticSize = AS.X, LayoutOrder = 2, Parent = it })
        c:Bind(lb, { TextColor3 = "dim" })
        table.insert(ents, { btn = it, ring = ring, dot = dot, lb = lb, v = v })
        bnd(cs, it.Activated, function() h:Set(v) end)
    end
    local init = p.Value
    if init == nil and #opts > 0 then
        local f = opts[1]
        init = type(f) == "table" and f.Value or f
    end
    h:Set(init)
    return h
end }

W.Input = { D = { Value = "", Placeholder = "", Callback = nil, Height = 26 }, F = true, FW = 150, FH = 26, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local sh = fr({ Name = "Input", BackgroundColor3 = th.panel, Size = p.Size or UI2(1, 0, 0, p.Height), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(sh, RD.sm)
    local ol = strk(sh, th.line, 1, 0.3)
    pad(sh, { Left = 8, Right = 8 })
    local b = mk("TextBox", {
        BackgroundTransparency = 1, BorderSizePixel = 0, ClearTextOnFocus = false,
        FontFace = FT, PlaceholderText = tostring(p.Placeholder or ""), PlaceholderColor3 = th.faint,
        Text = tostring(p.Value or ""), TextColor3 = th.text, TextSize = SZ.sm,
        TextXAlignment = TA.Left, TextTruncate = E.TextTruncate.AtEnd,
        Size = UDim2.fromScale(1, 1), Parent = sh,
    })
    local h = HN(sh, "Input", { Value = tostring(p.Value or ""), Visible = true, Enabled = true }, {
        Set = function(me, v)
            v = tostring(v or "")
            rawset(me, "Value", v)
            if b.Text ~= v then b.Text = v end
            me:_emit(v)
            return me
        end,
        Clear = function(me) return me:Set("") end,
        SetDisabled = function(me, d)
            d = d == true
            rawset(me, "Enabled", not d) b.TextEditable = not d sh.BackgroundTransparency = d and 0.4 or 0
            return me
        end,
    }, cs)
    bnd(cs, b:GetPropertyChangedSignal("Text"), function()
        rawset(h, "Value", b.Text) h:_emit(b.Text) cal(p.Callback, b.Text, h)
    end)
    bnd(cs, b.Focused, function() ol.Color = th.accent ol.Transparency = 0 end)
    bnd(cs, b.FocusLost, function() ol.Color = th.line ol.Transparency = 0.3 end)
    return h
end }

W.TextArea = { D = { Value = "", Placeholder = "", Callback = nil, Height = 72 }, F = true, FW = 150, FH = 72, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local sh = fr({ Name = "TextArea", BackgroundColor3 = th.panel, Size = p.Size or UI2(1, 0, 0, p.Height), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(sh, RD.sm)
    local ol = strk(sh, th.line, 1, 0.3)
    pad(sh, 7)
    local b = mk("TextBox", {
        BackgroundTransparency = 1, BorderSizePixel = 0, ClearTextOnFocus = false, MultiLine = true,
        TextWrapped = true, TextYAlignment = E.TextYAlignment.Top, FontFace = FM,
        PlaceholderText = tostring(p.Placeholder or ""), PlaceholderColor3 = th.faint,
        Text = tostring(p.Value or ""), TextColor3 = th.text, TextSize = SZ.sm,
        TextXAlignment = TA.Left, Size = UDim2.fromScale(1, 1), Parent = sh,
    })
    local h = HN(sh, "TextArea", { Value = tostring(p.Value or ""), Visible = true, Enabled = true }, {
        Set = function(me, v)
            v = tostring(v or "")
            rawset(me, "Value", v)
            if b.Text ~= v then b.Text = v end
            me:_emit(v)
            return me
        end,
        Clear = function(me) return me:Set("") end,
        SetDisabled = function(me, d) b.TextEditable = d ~= true sh.BackgroundTransparency = d and 0.4 or 0 return me end,
    }, cs)
    bnd(cs, b:GetPropertyChangedSignal("Text"), function()
        rawset(h, "Value", b.Text) h:_emit(b.Text) cal(p.Callback, b.Text, h)
    end)
    bnd(cs, b.Focused, function() ol.Color = th.accent ol.Transparency = 0 end)
    bnd(cs, b.FocusLost, function() ol.Color = th.line ol.Transparency = 0.3 end)
    return h
end }

W.NumberInput = { D = { Value = 0, Minimum = nil, Maximum = nil, Step = 1, Callback = nil }, F = true, FW = 150, FH = 26, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local sh = fr({ Name = "NumberInput", BackgroundColor3 = th.panel, Size = p.Size or UI2(1, 0, 0, 26), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(sh, RD.sm)
    local ol = strk(sh, th.line, 1, 0.3)
    local b = mk("TextBox", {
        BackgroundTransparency = 1, BorderSizePixel = 0, ClearTextOnFocus = false, FontFace = FT,
        Text = tostring(p.Value or 0), TextColor3 = th.text, TextSize = SZ.sm,
        TextXAlignment = TA.Center, Size = UI2(1, -44, 1, 0), Position = UDim2.fromOffset(22, 0), Parent = sh,
    })
    local h = HN(sh, "NumberInput", { Value = tonumber(p.Value) or 0, Visible = true, Enabled = true }, {
        Set = function(me, v)
            v = tonumber(v)
            if v == nil then return me end
            if p.Minimum then v = math.max(v, p.Minimum) end
            if p.Maximum then v = math.min(v, p.Maximum) end
            rawset(me, "Value", v) b.Text = tostring(v) me:_emit(v) cal(p.Callback, v, me)
            return me
        end,
        Step = function(me, dir)
            local inc = tonumber(p.Step) or 1
            return me:Set((tonumber(rawget(me, "Value")) or 0) + inc * dir)
        end,
        SetDisabled = function(me, d) b.TextEditable = d ~= true return me end,
    }, cs)
    local function stepper(txt2, order, dir)
        local sb = bt({ BackgroundTransparency = 1, Text = txt2, FontFace = FB, TextSize = SZ.sm, TextColor3 = th.dim, Size = UDim2.fromOffset(20, 18), AnchorPoint = V2(order == 1 and 0 or 1, 0.5), Position = UI2(order == 1 and 0 or 1, order == 1 and 3 or -3, 0.5, 0), Parent = sh })
        crn(sb, RD.sm)
        bnd(cs, sb.Activated, function() h:Step(dir) end)
        bnd(cs, sb.MouseEnter, function() sb.BackgroundTransparency = 0.85 sb.BackgroundColor3 = th.hover end)
        bnd(cs, sb.MouseLeave, function() sb.BackgroundTransparency = 1 end)
    end
    stepper("-", 1, -1) stepper("+", 2, 1)
    bnd(cs, b.Focused, function() ol.Color = th.accent ol.Transparency = 0 end)
    bnd(cs, b.FocusLost, function() h:Set(b.Text) ol.Color = th.line ol.Transparency = 0.3 end)
    return h
end }

-- sliders

local function sliderCore(c, p, kind)
    local th = c:Theme()
    local cs = {}
    local mn = tonumber(p.Minimum) or 0
    local mx = tonumber(p.Maximum) or (mn + 100)
    if mx <= mn then mx = mn + 1 end
    local step = tonumber(p.Step)
    local v = tonumber(p.Value)
    if v == nil then v = mn + (mx - mn) / 2 end
    v = cl(rd(v, step), mn, mx)
    local root = fr({ Name = "Slider", BackgroundTransparency = 1, Size = p.Size or UI2(1, 0, 0, 30), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    local out = tx({ BackgroundTransparency = 1, Text = "", FontFace = FB, TextSize = SZ.sm, TextXAlignment = TA.Right, Size = UI2(1, 0, 0, 13), Parent = root })
    c:Bind(out, { TextColor3 = "dim" })
    local track = fr({ BackgroundColor3 = th.raised, BorderSizePixel = 0, Position = UDim2.fromOffset(0, 21), Size = UI2(1, 0, 0, 4), Parent = root })
    crn(track, RD.pill)
    local fill = fr({ BackgroundColor3 = th.accent, BorderSizePixel = 0, Size = UI2(0, 0, 1, 0), Parent = track })
    crn(fill, RD.pill)
    local grip
    if kind == "slider" then
        grip = fr({ BackgroundColor3 = th.text, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = FS(0, 0.5), Size = UDim2.fromOffset(11, 11), Parent = track })
        crn(grip, RD.pill)
    end
    local hit = bt({ BackgroundTransparency = 1, Text = "", Size = UI2(1, 0, 0, 18), Position = UDim2.fromOffset(0, 14), Parent = root })
    local h = HN(hit, "Slider", { Value = v, Visible = true, Enabled = true }, {
        Set = function(me, nv, drag)
            nv = cl(rd(tonumber(nv) or tonumber(rawget(me, "Value")) or mn, step), mn, mx)
            if nv == rawget(me, "Value") and not drag then return me end
            rawset(me, "Value", nv)
            local ratio = mx > mn and (nv - mn) / (mx - mn) or 0
            ratio = cl(ratio, 0, 1)
            ap(fill, { Size = UDim2.fromScale(ratio, 1) }, not drag, 0.08)
            if grip then ap(grip, { Position = UDim2.fromScale(ratio, 0.5) }, not drag, 0.08) end
            out.Text = string.format(p.Format or "%.0f", nv, mx)
            me:_emit(nv)
            if not drag then cal(p.Callback, nv, me) end
            return me
        end,
        SetDisabled = function(me, d)
            d = d == true
            rawset(me, "Enabled", not d) hit.Interactable = not d hit.Active = not d
            track.BackgroundTransparency = d and 0.5 or 0 fill.BackgroundTransparency = d and 0.5 or 0
            return me
        end,
    }, cs)
    local drag = false
    local function at(x)
        local w = track.AbsoluteSize.X
        if w <= 0 then return end
        h:Set(mn + (mx - mn) * cl((x - track.AbsolutePosition.X) / w, 0, 1), true)
    end
    bnd(cs, hit.InputBegan, function(i) if prs(i) then drag = true at(i.Position.X) end end)
    bnd(cs, UIS.InputChanged, function(i) if drag and mve(i) then at(i.Position.X) end end)
    bnd(cs, UIS.InputEnded, function(i) if drag and prs(i) then drag = false cal(p.Callback, rawget(h, "Value"), h) end end)
    h:Set(v, true)
    return h
end

W.Slider = { D = { Minimum = 0, Maximum = 100, Value = nil, Step = nil, Format = "%.0f", Callback = nil }, F = true, FW = 150, FH = 30, B = function(c, p) return sliderCore(c, p, "slider") end }
W.ProgressSlider = { D = { Minimum = 0, Maximum = 100, Value = nil, Step = nil, Format = "%.0f", Callback = nil }, F = true, FW = 150, FH = 30, B = function(c, p) return sliderCore(c, p, "progress") end }
W.SliderInt = { D = { Minimum = 0, Maximum = 100, Value = nil, Step = 1, Format = "%.0f", Callback = nil }, F = true, FW = 150, FH = 30, B = function(c, p) return sliderCore(c, p, "progress") end }
W.SliderFloat = { D = { Minimum = 0, Maximum = 1, Value = nil, Step = nil, Format = "%.2f", Callback = nil }, F = true, FW = 150, FH = 30, B = function(c, p) return sliderCore(c, p, "progress") end }

-- drag inputs

local function dragCore(c, p, float)
    local th = c:Theme()
    local cs = {}
    local mn = tonumber(p.Minimum) or 0
    local mx = tonumber(p.Maximum) or (float and 1 or 100)
    if mx <= mn then mx = mn + 1 end
    local v = cl(tonumber(p.Value) or mn, mn, mx)
    local fmt = p.Format or (float and "%.2f" or "%.0f")
    local h = fr({ Name = "Drag", BackgroundColor3 = th.panel, Size = p.Size or UI2(1, 0, 0, 26), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(h, RD.sm)
    strk(h, th.line, 1, 0.3)
    pad(h, { Left = 9, Right = 9 })
    local lb = tx({ BackgroundTransparency = 1, Text = string.format(fmt, v), FontFace = FT, TextSize = SZ.sm, TextXAlignment = TA.Right, TextColor3 = th.text, Size = UDim2.fromScale(1, 1), Parent = h })
    local drag = false
    local startX, startV
    local handle = HN(h, "Drag", { Value = v, Visible = true, Enabled = true }, {
        Set = function(me, nv)
            nv = cl(tonumber(nv) or rawget(me, "Value"), mn, mx)
            if p.Step then nv = rd(nv, p.Step) end
            rawset(me, "Value", nv) lb.Text = string.format(fmt, nv) me:_emit(nv) cal(p.Callback, nv, me)
            return me
        end,
        SetDisabled = function(me, d) h.Interactable = d ~= true h.BackgroundTransparency = d and 0.4 or 0 return me end,
    }, cs)
    bnd(cs, h.InputBegan, function(i)
        if not prs(i) then return end
        drag = true startX = i.Position.X startV = rawget(handle, "Value")
    end)
    bnd(cs, UIS.InputChanged, function(i)
        if not drag or not mve(i) then return end
        local delta = (i.Position.X - startX) * ((mx - mn) / 200)
        handle:Set(startV + delta)
    end)
    bnd(cs, UIS.InputEnded, function(i) if drag and prs(i) then drag = false end end)
    bnd(cs, h.MouseEnter, function() ap(h, { BackgroundColor3 = th.raised }, true, 0.08) end)
    bnd(cs, h.MouseLeave, function() ap(h, { BackgroundColor3 = th.panel }, true, 0.08) end)
    return handle
end
W.DragInt = { D = { Minimum = 0, Maximum = 100, Value = nil, Format = "%.0f", Callback = nil }, F = true, FW = 150, FH = 26, B = function(c, p) return dragCore(c, p, false) end }
W.DragFloat = { D = { Minimum = 0, Maximum = 1, Value = nil, Format = "%.2f", Callback = nil }, F = true, FW = 150, FH = 26, B = function(c, p) return dragCore(c, p, true) end }

W.Progress = { D = { Minimum = 0, Maximum = 100, Value = 0, Text = nil }, B = function(c, p)
    local th = c:Theme()
    local root = fr({ Name = "Progress", BackgroundTransparency = 1, Size = UI2(1, 0, 0, p.Text and 30 or 8), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    local cap
    if p.Text then
        cap = tx({ BackgroundTransparency = 1, Text = tostring(p.Text), FontFace = FB, TextSize = SZ.sm, TextXAlignment = TA.Right, Size = UI2(1, 0, 0, 13), Parent = root })
        c:Bind(cap, { TextColor3 = "dim" })
    end
    local track = fr({ BackgroundColor3 = th.raised, BorderSizePixel = 0, Position = UDim2.fromOffset(0, p.Text and 19 or 2), Size = UI2(1, 0, 0, 6), Parent = root })
    crn(track, RD.pill)
    local fill = fr({ BackgroundColor3 = th.accent, BorderSizePixel = 0, Size = UDim2.fromScale(0, 1), Parent = track })
    crn(fill, RD.pill)
    local h = HN(root, "Progress", { Value = p.Value, Visible = true, Enabled = true }, {
        Set = function(me, v)
            local lo = tonumber(p.Minimum) or 0
            local hi = tonumber(p.Maximum) or 100
            if hi <= lo then hi = lo + 1 end
            v = cl(tonumber(v) or lo, lo, hi)
            rawset(me, "Value", v)
            local ratio = (v - lo) / (hi - lo)
            ratio = cl(ratio, 0, 1)
            ap(fill, { Size = UDim2.fromScale(ratio, 1) }, true, 0.1)
            if cap then cap.Text = string.format("%.0f%%", ratio * 100) end
            return me
        end,
        SetText = function(me, s) if cap then cap.Text = tostring(s) end return me end,
    })
    h:Set(p.Value)
    return h
end }

-- dropdowns

local function dropdownCore(c, p)
    local ui = c._ui
    local th = ui.theme
    local cs = {}
    local sh = bt({ Name = "Dropdown", BackgroundColor3 = th.panel, BorderSizePixel = 0, AutoButtonColor = false, Size = p.Size or UI2(1, 0, 0, 26), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(sh, RD.sm)
    local ol = strk(sh, th.line, 1, 0.3)
    local vt = tx({ BackgroundTransparency = 1, Text = "", FontFace = FT, TextSize = SZ.sm, TextXAlignment = TA.Left, TextTruncate = E.TextTruncate.AtEnd, Size = UI2(1, -26, 1, 0), Position = UDim2.fromOffset(9, 0), Parent = sh })
    local caret = tx({ BackgroundTransparency = 1, Text = "v", FontFace = FB, TextSize = SZ.xs, TextColor3 = th.dim, TextXAlignment = TA.Center, AnchorPoint = V2(1, 0.5), Position = UI2(1, -8, 0.5, 0), Size = UDim2.fromOffset(10, 10), Parent = sh })
    local handle
    local function labelFor(v)
        local items = rawget(handle, "Items") or {}
        if type(v) == "number" then
            local o = items[v]
            if o == nil then return tostring(v) end
            return type(o) == "table" and (o.Label or tostring(o.Value)) or tostring(o)
        end
        for _, o in pairs(items) do
            if type(o) == "table" and o.Value == v then return o.Label or tostring(v) end
        end
        return v ~= nil and tostring(v) or nil
    end
    handle = HN(sh, "Dropdown", { Value = p.Value, Items = p.Items, Visible = true, Enabled = true }, {
        Set = function(me, v)
            rawset(me, "Value", v)
            local s = labelFor(v)
            vt.Text = s or tostring(p.Placeholder)
            vt.TextColor3 = s and th.text or th.faint
            me:_emit(v) cal(p.Callback, v, me)
            return me
        end,
        SetItems = function(me, items) rawset(me, "Items", items) return me:Set(rawget(me, "Value")) end,
        SetDisabled = function(me, d)
            d = d == true
            rawset(me, "Enabled", not d) sh.Interactable = not d sh.BackgroundTransparency = d and 0.4 or 0
            return me
        end,
    }, cs)
    local pop
    local function close()
        if pop then pop:Close() pop = nil end
        caret.Text = "v" ol.Color = th.line ol.Transparency = 0.3
    end
    local function open()
        if pop then return end
        local items = rawget(handle, "Items") or {}
        pop = ui:_popup({
            Anchor = sh, MaxHeight = p.MaxHeight,
            OnClosed = function() pop = nil caret.Text = "v" ol.Color = th.line ol.Transparency = 0.3 end,
        })
        pop:Content(function(node)
            for _, o in ipairs(items) do
                local v, s = o, tostring(o)
                if type(o) == "table" then v = o.Value s = o.Label or tostring(v) end
                node:Spawn("Selectable", {
                    Text = s, Selected = v == rawget(handle, "Value"),
                    OnSelect = function() handle:Set(v) close() end,
                })
            end
        end)
        caret.Text = "^" ol.Color = th.accent ol.Transparency = 0
    end
    bnd(cs, sh.Activated, function() if pop then close() else open() end end)
    bnd(cs, sh.MouseEnter, function() ap(sh, { BackgroundColor3 = th.raised }, true, 0.08) end)
    bnd(cs, sh.MouseLeave, function() ap(sh, { BackgroundColor3 = th.panel }, true, 0.08) end)
    handle:Set(p.Value)
    return handle
end
W.Dropdown = { D = { Items = {}, Value = nil, Placeholder = "Select", Callback = nil, MaxHeight = 150 }, F = true, FW = 150, FH = 26, B = dropdownCore }
W.Combo = { D = { Items = {}, Value = nil, Placeholder = "Select", Callback = nil, MaxHeight = 150 }, F = true, FW = 150, FH = 26, B = dropdownCore }

W.Selectable = { D = { Text = "Item", Selected = false, OnSelect = nil }, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local row = bt({
        Name = "Selectable", BackgroundColor3 = p.Selected and th.accentSoft or th.panel,
        BackgroundTransparency = p.Selected and 0 or 1, BorderSizePixel = 0, AutoButtonColor = false,
        Size = UI2(1, 0, 0, 24), LayoutOrder = p.LayoutOrder, Parent = p.Parent,
    })
    crn(row, RD.sm)
    pad(row, { Left = 8, Right = 8 })
    local lb = tx({ BackgroundTransparency = 1, Text = tostring(p.Text), FontFace = p.Selected and FB or FT, TextSize = SZ.sm, TextXAlignment = TA.Left, TextTruncate = E.TextTruncate.AtEnd, Size = UDim2.fromScale(1, 1), Parent = row })
    c:Bind(lb, { TextColor3 = p.Selected and "text" or "dim" })
    bnd(cs, row.MouseEnter, function() row.BackgroundColor3 = th.hover row.BackgroundTransparency = 0.1 end)
    bnd(cs, row.MouseLeave, function() row.BackgroundColor3 = p.Selected and th.accentSoft or th.panel row.BackgroundTransparency = p.Selected and 0 or 1 end)
    bnd(cs, row.Activated, function() cal(p.OnSelect, tostring(p.Text)) end)
    return HN(row, "Selectable", { Value = p.Text, Visible = true, Enabled = true }, {}, cs)
end }

W.Keybind = { D = { Value = nil, Callback = nil, Block = {} }, F = true, FW = 110, FH = 26, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local sh = bt({ Name = "Keybind", BackgroundColor3 = th.panel, BorderSizePixel = 0, AutoButtonColor = false, Size = p.Size or UI2(1, 0, 0, 26), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(sh, RD.sm) strk(sh, th.line, 1, 0.3)
    local t = tx({ BackgroundTransparency = 1, Text = "", FontFace = FT, TextSize = SZ.sm, TextXAlignment = TA.Center, Size = UDim2.fromScale(1, 1), Parent = sh })
    c:Bind(t, { TextColor3 = "dim" })
    local listening = false
    local listener
    local h = HN(sh, "Keybind", { Value = p.Value, Visible = true, Enabled = true }, {
        Set = function(me, v)
            rawset(me, "Value", v)
            t.Text = v and v.Name or "None"
            t.TextColor3 = v and th.text or th.faint
            me:_emit(v) cal(p.Callback, v, me)
            return me
        end,
    }, cs)
    local function stop()
        if listener then listener:Disconnect() listener = nil end
        listening = false
        local v = rawget(h, "Value")
        t.Text = v and v.Name or "None"
        t.TextColor3 = v and th.text or th.faint
    end
    local function start()
        if listening then return end
        listening = true
        t.Text = "Press key" t.TextColor3 = th.accent
        listener = UIS.InputBegan:Connect(function(i)
            local kind = i.UserInputType
            if kind ~= UIT.Keyboard and kind ~= UIT.MouseButton1 and kind ~= UIT.MouseButton2 then return end
            for _, b in ipairs(p.Block or {}) do if i.KeyCode == b or kind == b then return end end
            stop()
            if i.KeyCode == E.KeyCode.Backspace then h:Set(nil) return end
            h:Set(i.KeyCode ~= E.KeyCode.Unknown and i.KeyCode or kind)
        end)
        table.insert(cs, listener)
    end
    bnd(cs, sh.Activated, function() if listening then stop() else start() end end)
    bnd(cs, sh.Destroying, stop)
    h:Set(p.Value)
    return h
end }

W.ColorPicker = { D = { Value = Color3.new(1, 1, 1), Callback = nil }, F = true, FW = 150, FH = 26, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local sh = bt({ Name = "ColorPicker", BackgroundColor3 = th.panel, BorderSizePixel = 0, AutoButtonColor = false, Size = p.Size or UI2(1, 0, 0, 26), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(sh, RD.sm) strk(sh, th.line, 1, 0.3)
    pad(sh, { Left = 4, Right = 8 })
    local sw = fr({ BackgroundColor3 = p.Value, BorderSizePixel = 0, Size = UDim2.fromOffset(18, 18), AnchorPoint = V2(0, 0.5), Position = UI2(0, 0, 0.5, 0), Parent = sh })
    crn(sw, RD.sm)
    local txt2 = tx({ BackgroundTransparency = 1, Text = "Pick", FontFace = FT, TextSize = SZ.sm, TextXAlignment = TA.Left, Position = UDim2.fromOffset(26, 0), Size = UI2(1, -28, 1, 0), TextColor3 = th.dim, Parent = sh })
    local h = HN(sh, "ColorPicker", { Value = p.Value, Visible = true, Enabled = true }, {}, cs)
    local pop
    local channels = {}
    local function apply(fromSliders)
        local col = Color3.fromRGB(channels[1] or 0, channels[2] or 0, channels[3] or 0)
        sw.BackgroundColor3 = col
        rawset(h, "Value", col)
        txt2.Text = string.format("%d,%d,%d", col.R * 255, col.G * 255, col.B * 255)
        if fromSliders then h:_emit(col) cal(p.Callback, col, h) end
    end
    bnd(cs, sh.Activated, function()
        if pop then pop:Close() pop = nil return end
        pop = c._ui:_popup({ Anchor = sh, MaxHeight = 250, MinWidth = 180, OnClosed = function() pop = nil end })
        pop:Content(function(node)
            local r, g, b = p.Value.R * 255, p.Value.G * 255, p.Value.B * 255
            channels = { r, g, b }
            for i, name in ipairs({ "R", "G", "B" }) do
                local sl = node:Spawn("Slider", {
                    Label = name, Minimum = 0, Maximum = 255, Value = channels[i],
                    Format = "%.0f", Width = 110, LayoutOrder = i,
                })
                sl:OnChanged(function(v)
                    channels[i] = math.floor(v)
                    apply(true)
                end)
            end
        end)
    end)
    apply(false)
    return h
end }

-- collapsible, tree, tabs, rail

W.Collapsible = { D = { Title = "Section", Open = false, NoArrow = false, Icon = nil }, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local root = fr({ Name = "Collapsible", BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    local head = bt({ BackgroundColor3 = th.panel, BorderSizePixel = 0, AutoButtonColor = false, Size = UI2(1, 0, 0, 24), Parent = root })
    crn(head, RD.sm)
    local arrow
    if not p.NoArrow then
        arrow = tx({ BackgroundTransparency = 1, Text = ">", FontFace = FB, TextSize = SZ.xs, TextColor3 = th.dim, TextXAlignment = TA.Center, AnchorPoint = V2(0, 0.5), Position = UI2(0, 7, 0.5, 0), Size = UDim2.fromOffset(10, 10), Rotation = p.Open and 90 or 0, Parent = head })
    end
    local xOff = p.NoArrow and 10 or 22
    if p.Icon then
        local ih = fr({ BackgroundTransparency = 1, AnchorPoint = V2(0, 0.5), Position = UI2(0, xOff - 2, 0.5, 0), Size = UDim2.fromOffset(12, 12), Parent = head })
        ico(ih, p.Icon, th.dim, 12)
        xOff = xOff + 16
    end
    local cap = tx({ BackgroundTransparency = 1, Text = tostring(p.Title), FontFace = FB, TextSize = SZ.sm, TextXAlignment = TA.Left, Position = UDim2.fromOffset(xOff, 0), Size = UI2(1, -xOff - 6, 1, 0), Parent = head })
    c:Bind(cap, { TextColor3 = "text" })
    local body = fr({ BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 28), Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, Visible = p.Open == true, Parent = root })
    stk(body, nil, 5)
    pad(body, { Left = 10 })
    local node = CN.new(body, c._ui, "collapsible")
    local h = HN(root, "Collapsible", { Value = p.Open == true, Visible = true, Enabled = true }, {
        Set = function(me, open)
            open = open == true
            rawset(me, "Value", open) body.Visible = open
            if arrow then arrow.Rotation = open and 90 or 0 end
            return me
        end,
        Toggle = function(me) return me:Set(not rawget(me, "Value")) end,
        Page = function() return node end,
        SetTitle = function(me, v) cap.Text = tostring(v) return me end,
    }, cs)
    bnd(cs, head.Activated, function() h:Toggle() end)
    bnd(cs, head.MouseEnter, function() head.BackgroundColor3 = th.raised end)
    bnd(cs, head.MouseLeave, function() head.BackgroundColor3 = th.panel end)
    return h
end }

W.TreeNode = { D = { Title = "Node", Open = false, Icon = nil }, B = function(c, p)
    local q = {}
    for k, v in pairs(p) do q[k] = v end
    q.Title = p.Title
    q.Open = p.Open
    q.Icon = p.Icon
    return W.Collapsible.B(c, q)
end }

W.Tabs = { D = { Names = {}, Index = 1, Gap = 6 }, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local root = fr({ Name = "Tabs", BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    local bar = fr({ BackgroundTransparency = 1, Size = UI2(1, 0, 0, 26), Parent = root })
    stk(bar, FD.Horizontal, 4, E.VerticalAlignment.Center)
    local body = fr({ BackgroundTransparency = 1, Position = UDim2.fromOffset(0, 30), Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, Parent = root })
    local ents = {}
    local function show(e)
        for _, t in ipairs(ents) do
            local on = t == e
            t.page.Visible = on
            t.btn.BackgroundColor3 = on and th.raised or th.panel
            t.btn.BackgroundTransparency = on and 0 or 1
            t.lb.TextColor3 = on and th.text or th.dim
            t.lb.FontFace = on and FB or FT
        end
    end
    local h = HN(root, "Tabs", { Visible = true, Enabled = true }, {
        Select = function(me, i) if ents[i] then show(ents[i]) end return me end,
        Page = function(me, i) local e = ents[i] return e and e.node end,
        Pages = ents,
    }, cs)
    local names = p.Names
    if #names == 0 then names = { "Tab 1", "Tab 2" } end
    for i, n in ipairs(names) do
        local b = bt({ BackgroundColor3 = th.panel, BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Size = UDim2.fromOffset(0, 24), AutomaticSize = AS.X, LayoutOrder = i, Parent = bar })
        crn(b, RD.sm)
        pad(b, { Left = 12, Right = 12 })
        local lb = tx({ BackgroundTransparency = 1, Text = tostring(n), FontFace = FT, TextSize = SZ.sm, TextXAlignment = TA.Center, Size = UDim2.fromScale(1, 1), Parent = b })
        c:Bind(lb, { TextColor3 = "dim" })
        local pg = fr({ BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, Visible = false, Parent = body })
        stk(pg, nil, p.Gap)
        local e = { btn = b, lb = lb, page = pg, node = CN.new(pg, c._ui, "tab") }
        table.insert(ents, e)
        bnd(cs, b.Activated, function() show(e) end)
    end
    show(ents[p.Index] or ents[1])
    return h
end }

W.Rail = { FULL = true, D = { Brand = nil, BrandIcon = "ring", Items = {}, Width = 104, Gap = 3, PageParent = nil }, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local w = p.Width
    local root = fr({ Name = "Rail", BackgroundTransparency = 1, Size = UI2(0, w, 1, 0), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    fr({ BackgroundColor3 = th.line, BackgroundTransparency = 0.4, BorderSizePixel = 0, Size = UI2(0, 1, 1, 0), Position = UDim2.fromScale(1, 0), Parent = root })
    if p.Brand then
        local brand = fr({ Name = "Brand", BackgroundTransparency = 1, Size = UI2(1, 0, 0, 50), Parent = root })
        pad(brand, { Left = 14, Right = 4, Top = 17 })
        local em = fr({ BackgroundTransparency = 1, Size = UDim2.fromOffset(17, 17), Parent = brand })
        ico(em, p.BrandIcon, th.text, 17)
        local wm = tx({ BackgroundTransparency = 1, Text = tostring(p.Brand), FontFace = FB, TextSize = SZ.sm, TextXAlignment = TA.Left, TextTruncate = E.TextTruncate.AtEnd, Position = UDim2.fromOffset(23, 1), Size = UI2(1, -25, 1, 0), Parent = brand })
        c:Bind(wm, { TextColor3 = "text" })
    end
    local lst = fr({ Name = "Items", BackgroundTransparency = 1, Position = UDim2.fromOffset(10, p.Brand and 52 or 10), Size = UI2(1, -20, 1, -62), Parent = root })
    stk(lst, nil, p.Gap)
    local ents = {}
    local h
    h = HN(root, "Rail", { Visible = true, Enabled = true, Value = nil }, {
        Add = function(me, spec)
            spec = spec or {}
            local nm = spec.Name or ("Item " .. (#ents + 1))
            local active = false
            local b = bt({ Name = nm, BackgroundColor3 = th.raised, BackgroundTransparency = 1, BorderSizePixel = 0, AutoButtonColor = false, Size = UI2(1, 0, 0, 32), LayoutOrder = #ents + 1, Parent = lst })
            crn(b, RD.md)
            local ih = fr({ BackgroundTransparency = 1, AnchorPoint = V2(0, 0.5), Position = UI2(0, 12, 0.5, 0), Size = UDim2.fromOffset(15, 15), Parent = b })
            ico(ih, spec.Icon or "grid", th.dim, 15)
            local lb = tx({ BackgroundTransparency = 1, Text = nm, FontFace = FT, TextSize = SZ.md, TextXAlignment = TA.Left, TextTruncate = E.TextTruncate.AtEnd, Position = UDim2.fromOffset(36, 0), Size = UI2(1, -42, 1, 0), Parent = b })
            c:Bind(lb, { TextColor3 = "dim" })
            local pg = mk("ScrollingFrame", {
                Name = nm .. "Page", BackgroundTransparency = 1, BorderSizePixel = 0,
                Size = UDim2.fromScale(1, 1), Visible = false, CanvasSize = UI2(),
                AutomaticCanvasSize = AS.Y, ScrollBarThickness = 3, ScrollBarImageTransparency = 0.7,
                ScrollingDirection = E.ScrollingDirection.Y, Parent = p.PageParent,
            })
            pad(pg, { Right = 4 })
            stk(pg, nil, p.Gap)
            local e = { Name = nm, Button = b, IconHolder = ih, IconName = spec.Icon or "grid", Label = lb, Page = pg, Container = CN.new(pg, c._ui, "page") }
            table.insert(ents, e)
            local function paint(st)
                local on, hv = st == "active", st == "hover"
                active = on
                if on then b.BackgroundColor3 = th.raised b.BackgroundTransparency = 0
                elseif hv then b.BackgroundColor3 = th.hover b.BackgroundTransparency = 0.72
                else b.BackgroundTransparency = 1 end
                local lift = on or hv
                lb.TextColor3 = lift and th.text or th.dim
                lb.FontFace = on and FB or FT
                ih:ClearAllChildren()
                ico(ih, e.IconName, lift and th.text or th.dim, 15)
            end
            e.Paint = paint
            bnd(cs, b.MouseEnter, function() if not active then paint("hover") end end)
            bnd(cs, b.MouseLeave, function() if not active then paint("idle") end end)
            bnd(cs, b.Activated, function() h:Select(e) end)
            paint("idle")
            return e.Container, e
        end,
        Select = function(me, target)
            local found = false
            for _, e in ipairs(ents) do
                local on = e == target or e.Name == target
                e.Page.Visible = on
                if on then found = true rawset(me, "Value", e) end
                e.Paint(on and "active" or "idle")
            end
            if not found and #ents > 0 then
                ents[1].Page.Visible = true ents[1].Paint("active")
                rawset(me, "Value", ents[1])
            end
            return me
        end,
        Get = function(me) return rawget(me, "Value") end,
    }, cs)
    for _, it in ipairs(p.Items) do h:Add(it) end
    h.Items = ents
    if #ents > 0 then h:Select(ents[1]) end
    return h
end }

-- tables

W.Table = { D = { MaxColumns = 3, RowBackground = false, RowBgTransparency = 0.87, Border = false, Spacing = 4, Gap = 4 }, B = function(c, p)
    local th = c:Theme()
    local root = fr({ Name = "Table", BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    stk(root, nil, p.Spacing)
    local rowN = 0
    local function mkRow(isHeader)
        local row = fr({ Name = "Row", BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, LayoutOrder = rowN + 1, Parent = root })
        stk(row, FD.Horizontal, p.Gap, E.VerticalAlignment.Top)
        if p.RowBackground and not isHeader then
            rowN = rowN + 1
            row.BackgroundTransparency = rowN % 2 == 1 and p.RowBgTransparency or 1
            row.BackgroundColor3 = th.raised
        end
        pad(row, { Left = 4, Right = 4, Top = 2, Bottom = 2 })
        local cols = 0
        local hrow = HN(row, "Row", { Visible = true }, {
            Column = function(me)
                cols = cols + 1
                local col = fr({ Name = "Column", BackgroundTransparency = 1, Size = UI2(0, 0, 0, 0), AutomaticSize = AS.XY, LayoutOrder = cols, Parent = row })
                stk(col, nil, 2)
                return CN.new(col, c._ui, "column")
            end,
            NextColumn = function(me, i) return me:Column() end,
        })
        return hrow
    end
    local h = HN(root, "Table", { Visible = true }, {
        Row = function() return mkRow(false) end,
        NextRow = function() return mkRow(false) end,
        HeaderRow = function() return mkRow(true) end,
    })
    return h
end }

W.Grid = { D = { Columns = 3, Gap = 6, CellHeight = 26 }, B = function(c, p)
    local cols = math.max(1, tonumber(p.Columns) or 3)
    local gap = tonumber(p.Gap) or 6
    local cellH = tonumber(p.CellHeight) or 26
    local root = fr({ Name = "Grid", BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    mk("UIGridLayout", {
        Parent = root, SortOrder = E.SortOrder.LayoutOrder,
        CellPadding = UDim2.fromOffset(gap, gap),
        CellSize = UDim2.new(1 / cols, -(gap * (cols - 1) / cols), 0, cellH),
        FillDirection = FD.Horizontal,
    })
    return CN.new(root, c._ui, "grid")
end }

-- chart

W.Chart = { D = { Values = {}, Height = 90, Label = nil, Bars = true, Min = nil, Max = nil }, B = function(c, p)
    local th = c:Theme()
    local height = tonumber(p.Height) or 90
    local root = fr({ Name = "Chart", BackgroundTransparency = 1, Size = UI2(1, 0, 0, height + (p.Label and 16 or 0)), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    if p.Label then
        local lb = tx({ BackgroundTransparency = 1, Text = tostring(p.Label), FontFace = FB, TextSize = SZ.sm, TextXAlignment = TA.Right, Size = UI2(1, 0, 0, 14), Parent = root })
        c:Bind(lb, { TextColor3 = "dim" })
    end
    local plot = fr({ BackgroundColor3 = th.panel, BorderSizePixel = 0, Position = UDim2.fromOffset(0, p.Label and 18 or 0), Size = UI2(1, 0, 0, height), Parent = root })
    crn(plot, RD.sm)
    strk(plot, th.line, 1, 0.55)
    local bars = {}
    local h
    local function render(vals)
        plot:ClearAllChildren()
        crn(plot, RD.sm)
        strk(plot, th.line, 1, 0.55)
        local mn, mx = p.Min, p.Max
        if not mn or not mx then
            mn, mx = math.huge, -math.huge
            for _, v in ipairs(vals) do
                if v < mn then mn = v end
                if v > mx then mx = v end
            end
            if mn == math.huge then mn, mx = 0, 1 end
        end
        local span = mx - mn
        if span <= 0 then span = 1 end
        local n = math.max(1, #vals)
        local gap = 2
        local w = (plot.AbsoluteSize.X - gap * (n - 1)) / n
        if w <= 0 then w = 10 end
        bars = {}
        for i, v in ipairs(vals) do
            local ratio = cl((v - mn) / span, 0.02, 1)
            local bar = fr({
                BackgroundColor3 = th.accent, BorderSizePixel = 0,
                AnchorPoint = V2(0, 1),
                Position = UDim2.fromOffset((i - 1) * (w + gap), 0) + UDim2.new(0, 0, 1, -4),
                Size = UDim2.fromOffset(w, math.max(1, (height - 8) * ratio)),
                Parent = plot,
            })
            crn(bar, UD(0, 2))
            table.insert(bars, bar)
        end
    end
    h = HN(plot, "Chart", { Visible = true }, {
        Set = function(me, vals)
            rawset(me, "Value", vals)
            render(vals)
            return me
        end,
        Plot = function(me, vals) return me:Set(vals) end,
    })
    plot:GetPropertyChangedSignal("AbsoluteSize"):Connect(function() render(rawget(h, "Value") or p.Values) end)
    h:Set(p.Values)
    return h
end }
W.PlotHistogram = W.Chart

-- console

W.Console = { D = { Value = "", ReadOnly = false, AutoScroll = true, MaxLines = 200, LineNumbers = false, RichText = false, Height = 140 }, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local height = tonumber(p.Height) or 140
    local maxLines = tonumber(p.MaxLines) or 200
    local sh = fr({ Name = "Console", BackgroundColor3 = th.panel, Size = p.Size or UI2(1, 0, 0, height), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(sh, RD.sm)
    strk(sh, th.line, 1, 0.4)
    local numW = p.LineNumbers and 34 or 0
    local nums
    if p.LineNumbers then
        nums = tx({ BackgroundTransparency = 1, Text = "", FontFace = FM, TextSize = SZ.sm, TextColor3 = th.faint, TextXAlignment = TA.Right, TextYAlignment = E.TextYAlignment.Top, Position = UDim2.fromOffset(0, 6), Size = UI2(0, numW - 6, 1, -12), Parent = sh })
    end
    local scroll = mk("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0,
        Position = UDim2.fromOffset(numW, 0), Size = UI2(1, -numW, 1, 0),
        CanvasSize = UI2(), AutomaticCanvasSize = AS.Y, ScrollBarThickness = 3,
        ScrollBarImageTransparency = 0.7, ScrollingDirection = E.ScrollingDirection.Y, Parent = sh,
    })
    local lab = tx({
        Name = "Lines", BackgroundTransparency = 1, Text = "", FontFace = FM, TextSize = SZ.sm,
        TextColor3 = th.text, TextXAlignment = TA.Left, TextYAlignment = E.TextYAlignment.Top,
        TextWrapped = true, RichText = p.RichText, Size = UI2(1, -6, 0, 0),
        AutomaticSize = AS.Y, Parent = scroll,
    })
    local input = mk("TextBox", {
        Name = "Input", BackgroundTransparency = 1, BorderSizePixel = 0, ClearTextOnFocus = false,
        FontFace = FM, TextSize = SZ.sm, Text = "", TextColor3 = th.text,
        PlaceholderText = p.ReadOnly and "" or "type and press enter",
        PlaceholderColor3 = th.faint, Size = UI2(1, -6, 0, 18),
        Position = UI2(0, 0, 1, -20), Visible = not p.ReadOnly, Parent = sh,
    })
    local lines = {}
    local h = HN(sh, "Console", { Value = p.Value, Visible = true, Enabled = true }, {
        Set = function(me, v)
            v = tostring(v or "")
            rawset(me, "Value", v)
            lines = {}
            for ln in (v .. "\n"):gmatch("([^\n]*)\n") do
                table.insert(lines, ln)
                if #lines > maxLines then table.remove(lines, 1) end
            end
            lab.Text = table.concat(lines, "\n")
            if nums then
                local ns = {}
                for i = 1, #lines do ns[i] = tostring(i) end
                nums.Text = table.concat(ns, "\n")
            end
            if p.AutoScroll then
                task.defer(function()
                    if scroll.Parent then scroll.CanvasPosition = V2(0, math.huge) end
                end)
            end
            return me
        end,
        Append = function(me, ...)
            local parts = {}
            for i = 1, select("#", ...) do parts[i] = tostring(select(i, ...)) end
            local add = table.concat(parts, " ")
            local cur = rawget(me, "Value")
            return me:Set(cur == "" and add or (cur .. "\n" .. add))
        end,
        Clear = function(me) return me:Set("") end,
    }, cs)
    bnd(cs, input.FocusLost, function(enter)
        if enter or not p.ReadOnly then
            local v = input.Text
            if v ~= "" then
                h:Append(v)
                input.Text = ""
                cal(p.Callback, v)
            end
        end
    end)
    h:Set(p.Value)
    return h
end }
W.InputTextMultiline = W.Console

-- code editor

local KW = {}
for _, k in ipairs({ "and", "break", "do", "else", "elseif", "end", "for", "function", "if", "in", "local", "not", "or", "repeat", "return", "then", "until", "while", "continue" }) do KW[k] = 1 end
local BI = {}
for _, k in ipairs({ "print", "warn", "error", "pcall", "xpcall", "pairs", "ipairs", "next", "type", "typeof", "tostring", "tonumber", "table", "string", "math", "os", "coroutine", "task", "game", "workspace", "Instance", "Enum", "Color3", "UDim2", "UDim", "Vector2", "Vector3", "CFrame", "TweenInfo", "loadstring", "require", "select", "setmetatable", "getmetatable", "rawget", "rawset", "unpack", "tick", "wait", "spawn", "delay", "assert", "self" }) do BI[k] = 1 end

local function highlight(line, th)
    local out = {}
    local i = 1
    local n = #line
    while i <= n do
        local c = line:sub(i, i)
        if line:sub(i, i + 1) == "--" then
            table.insert(out, '<font color="#6b7280">' .. esc(line:sub(i)) .. "</font>")
            break
        elseif c == '"' or c == "'" then
            local j = i + 1
            while j <= n do
                local d = line:sub(j, j)
                if d == "\\" then j = j + 2
                elseif d == c then j = j + 1 break
                else j = j + 1 end
            end
            table.insert(out, '<font color="#a7f3a0">' .. esc(line:sub(i, j - 1)) .. "</font>")
            i = j
        elseif c:match("%d") then
            local j = i
            while j <= n and line:sub(j, j):match("[%d%.xXa-fA-F]") do j = j + 1 end
            table.insert(out, '<font color="#ffc600">' .. esc(line:sub(i, j - 1)) .. "</font>")
            i = j
        elseif c:match("[%a_]") then
            local j = i
            while j <= n and line:sub(j, j):match("[%w_]") do j = j + 1 end
            local w = line:sub(i, j - 1)
            if KW[w] then
                table.insert(out, '<font color="#f87290"><b>' .. esc(w) .. "</b></font>")
            elseif BI[w] then
                table.insert(out, '<font color="#84d6f7">' .. esc(w) .. "</font>")
            else
                table.insert(out, esc(w))
            end
            i = j
        else
            table.insert(out, esc(c))
            i = i + 1
        end
    end
    return table.concat(out)
end

W.CodeEditor = { D = { Value = "", Height = 200, LineNumbers = true, Editable = true, Callback = nil }, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local height = tonumber(p.Height) or 200
    local sh = fr({ Name = "CodeEditor", BackgroundColor3 = th.panel, Size = p.Size or UI2(1, 0, 0, height), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(sh, RD.sm)
    strk(sh, th.line, 1, 0.4)
    local gutter = fr({ BackgroundColor3 = th.bg, BackgroundTransparency = 0.4, BorderSizePixel = 0, Size = UI2(0, 34, 1, 0), Parent = sh })
    local nums = tx({ BackgroundTransparency = 1, Text = "", FontFace = FM, TextSize = SZ.sm, TextColor3 = th.faint, TextXAlignment = TA.Right, TextYAlignment = E.TextYAlignment.Top, Position = UDim2.fromOffset(0, 6), Size = UI2(1, -6, 1, -12), Parent = gutter })
    local view = mk("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0, Position = UDim2.fromOffset(34, 0),
        Size = UI2(1, -34, 1, 0), CanvasSize = UI2(), AutomaticCanvasSize = AS.Y,
        ScrollBarThickness = 3, ScrollBarImageTransparency = 0.7,
        ScrollingDirection = E.ScrollingDirection.Y, Parent = sh,
    })
    local rich = tx({ BackgroundTransparency = 1, Text = "", FontFace = FM, TextSize = SZ.sm, RichText = true, TextColor3 = th.text, TextXAlignment = TA.Left, TextYAlignment = E.TextYAlignment.Top, Size = UI2(1, -6, 0, 0), AutomaticSize = AS.Y, Parent = view })
    local box = mk("TextBox", {
        BackgroundTransparency = 1, BorderSizePixel = 0, ClearTextOnFocus = false, MultiLine = true,
        TextWrapped = false, TextXAlignment = TA.Left, TextYAlignment = E.TextYAlignment.Top,
        FontFace = FM, TextSize = SZ.sm, Text = "", TextColor3 = th.text, Visible = false, Parent = sh,
    })
    local editing = false
    local function paint()
        local src = rawget(box, "Text") or ""
        local outl, numl = {}, {}
        local idx = 1
        for ln in (src .. "\n"):gmatch("([^\n]*)\n") do
            outl[idx] = highlight(ln, th)
            numl[idx] = tostring(idx)
            idx = idx + 1
        end
        if idx > 1 and outl[idx - 1] == "" and src:sub(-1) ~= "\n" then
            outl[idx - 1] = nil
            numl[idx - 1] = nil
        end
        rich.Text = table.concat(outl, "\n")
        nums.Text = table.concat(numl, "\n")
    end
    local h = HN(sh, "CodeEditor", { Value = p.Value or "", Visible = true, Enabled = true }, {
        Set = function(me, v)
            v = tostring(v or "")
            rawset(me, "Value", v)
            box.Text = v
            paint()
            return me
        end,
        GetText = function(me) return box.Text end,
        Compile = function(me)
            local f, err = loadstring(box.Text)
            if not f then return false, err end
            local ok, e = pcall(f)
            return ok, e
        end,
    }, cs)
    bnd(cs, box:GetPropertyChangedSignal("Text"), function()
        rawset(h, "Value", box.Text)
        paint()
        cal(p.Callback, box.Text)
    end)
    bnd(cs, view.InputBegan, function(i)
        if not prs(i) or not p.Editable then return end
        editing = true
        box.Visible = true
        box.Size = view.AbsoluteSize
        box.Position = view.AbsolutePosition
        box:CaptureFocus()
    end)
    bnd(cs, box.Focused, function() rich.TextTransparency = 0.55 end)
    bnd(cs, box.FocusLost, function()
        editing = false
        box.Visible = false
        rich.TextTransparency = 0
        paint()
    end)
    h:Set(p.Value)
    return h
end }

-- viewport

W.Viewport = { D = { Model = nil, Height = 160, Rotate = false, Speed = 30 }, B = function(c, p)
    local height = tonumber(p.Height) or 160
    local sh = fr({ Name = "Viewport", BackgroundColor3 = Color3.new(0, 0, 0), Size = p.Size or UI2(1, 0, 0, height), LayoutOrder = p.LayoutOrder, Parent = p.Parent, ClipsDescendants = true })
    crn(sh, RD.sm)
    local vp = mk("ViewportFrame", { BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Ambient = Color3.fromRGB(120, 120, 130), LightColor = Color3.new(1, 1, 1), Parent = sh })
    local cam = mk("Camera", { CFrame = CFrame.new(0, 0, -8), Parent = vp })
    vp.CurrentCamera = cam
    local world = fr({ BackgroundTransparency = 1, Size = UDim2.fromScale(1, 1), Parent = vp })
    local h = HN(sh, "Viewport", { Visible = true }, {
        SetModel = function(me, model)
            world:ClearAllChildren()
            if not model then return me end
            local copy = model:Clone()
            copy.Parent = world
            if model:IsA("Model") then
                pcall(function() copy:PivotTo(CFrame.new(0, -1, -8)) end)
            end
            return me
        end,
        SetCamera = function(me, c2) vp.CurrentCamera = c2 return me end,
    })
    if p.Model then h:SetModel(p.Model) end
    if p.Rotate then
        local conn
        local t = 0
        conn = E.RunService and game:GetService("RunService").RenderStepped:Connect(function(dt)
            if not sh.Parent then conn:Disconnect() return end
            t = t + dt
            local model = world:FindFirstChildOfClass("Model")
            if model then
                pcall(function()
                    model:PivotTo(CFrame.new(0, -1, -8) * CFrame.Angles(0, math.rad(p.Speed) * t, 0))
                end)
            end
        end)
        table.insert(h._conns, conn)
    end
    return h
end }

-- tooltip, modal, menubar

W.Tooltip = { D = { Target = nil, Text = "" }, B = function(c, p)
    local ui = c._ui
    local th = ui.theme
    local cs = {}
    local sh = fr({ Name = "Tooltip", BackgroundColor3 = th.panel, BorderSizePixel = 0, Size = UDim2.fromOffset(0, 18), AutomaticSize = AS.X, Visible = false, ZIndex = 700, Parent = ui.Layers.Overlays })
    crn(sh, RD.sm) strk(sh, th.line, 1, 0.2)
    pad(sh, { Left = 7, Right = 7 })
    local lb = tx({ BackgroundTransparency = 1, Text = tostring(p.Text), FontFace = FT, TextSize = SZ.xs, TextColor3 = th.text, TextXAlignment = TA.Left, Size = UDim2.fromOffset(0, 14), AutomaticSize = AS.X, Parent = sh })
    local target = p.Target and p.Target.Object or p.Target
    if target then
        bnd(cs, target.MouseEnter, function() sh.Visible = true end)
        bnd(cs, target.MouseLeave, function() sh.Visible = false end)
        bnd(cs, target.Destroying, function() ubd(cs) sh:Destroy() end)
    end
    bnd(cs, UIS.InputChanged, function(i)
        if not sh.Visible then return end
        if i.UserInputType == UIT.MouseMovement or i.UserInputType == UIT.Touch then
            sh.Position = UDim2.fromOffset(i.Position.X + 12, i.Position.Y + 16)
        end
    end)
    return HN(sh, "Tooltip", { Visible = false, Enabled = true }, {
        Set = function(me, v) lb.Text = tostring(v) return me end,
        Show = function(me) sh.Visible = true return me end,
        Hide = function(me) sh.Visible = false return me end,
    }, cs)
end }

W.Modal = { D = { Title = "Modal", Size = UDim2.fromOffset(320, 0) }, B = function(c, p)
    local ui = c._ui
    local th = ui.theme
    local dim = fr({ Name = "Modal", BackgroundColor3 = Color3.new(0, 0, 0), BackgroundTransparency = 0.45, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 800, Parent = ui.Layers.Overlays })
    local card = fr({ Name = "Card", BackgroundColor3 = th.bg, BorderSizePixel = 0, AnchorPoint = V2(0.5, 0.5), Position = UDim2.fromScale(0.5, 0.5), Size = p.Size, AutomaticSize = AS.Y, ZIndex = 801, Parent = dim })
    crn(card, RD.lg)
    strk(card, th.line, 1, 0.5)
    pad(card, 14)
    local inner = fr({ BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, Parent = card })
    stk(inner, nil, 8)
    local cap = tx({ BackgroundTransparency = 1, Text = tostring(p.Title), FontFace = FB, TextSize = SZ.lg, TextXAlignment = TA.Left, Size = UI2(1, 0, 0, 18), LayoutOrder = 0, Parent = inner })
    ui:_paint(cap, { TextColor3 = "text" })
    local body = fr({ BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, LayoutOrder = 1, Parent = inner })
    stk(body, nil, 6)
    local node = CN.new(body, ui, "modal")
    return HN(dim, "Modal", { Visible = true, Enabled = true }, {
        Close = function(me) dim:Destroy() return me end,
        Content = function(me, f) f(node) return me end,
        Page = function() return node end,
    })
end }

W.MenuBar = { D = { Items = {}, Height = 22 }, B = function(c, p)
    local ui = c._ui
    local th = ui.theme
    local cs = {}
    local bar = fr({ Name = "MenuBar", BackgroundColor3 = th.raised, BorderSizePixel = 0, Size = UI2(1, 0, 0, p.Height), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    stk(bar, FD.Horizontal, 2, E.VerticalAlignment.Center)
    pad(bar, { Left = 4, Right = 4 })
    local handling = { Engaged = false }
    local function closeAll()
        for _, m in ipairs(handling.Menus or {}) do m.Popup:Close() end
        handling.Engaged = false
    end
    handling.Menus = {}
    local h = HN(bar, "MenuBar", { Visible = true }, {
        Menu = function(me, name, items)
            local b = bt({ BackgroundTransparency = 1, Text = tostring(name), FontFace = FT, TextSize = SZ.sm, TextColor3 = th.dim, Size = UDim2.fromOffset(0, p.Height - 4), AutomaticSize = AS.X, Parent = bar })
            crn(b, RD.sm)
            pad(b, { Left = 8, Right = 8 })
            local pop
            bnd(cs, b.Activated, function()
                if pop then pop:Close() pop = nil return end
                pop = ui:_popup({ Anchor = b, MaxHeight = 220, MinWidth = 150, OnClosed = function() pop = nil end })
                pop:Content(function(node)
                    for _, it in ipairs(items or {}) do
                        if it.Separator then
                            node:Spawn("Separator", {})
                        else
                            node:Spawn("Selectable", {
                                Text = it.Text, OnSelect = function()
                                    if pop then pop:Close() pop = nil end
                                    cal(it.Callback)
                                end,
                            })
                        end
                    end
                end)
            end)
            bnd(cs, b.MouseEnter, function() b.TextColor3 = th.text b.BackgroundTransparency = 0.85 b.BackgroundColor3 = th.hover end)
            bnd(cs, b.MouseLeave, function() b.TextColor3 = th.dim b.BackgroundTransparency = 1 end)
            return b
        end,
        Close = closeAll,
    }, cs)
    for _, it in ipairs(p.Items or {}) do
        if type(it) == "table" and it.Text then h:Menu(it.Text, it.Items) end
    end
    return h
end }

-- multi element generated variants

local function multiBuild(base, count, baseCfg)
    return function(c, p)
        local row = c:Spawn("Row", { Spacing = 4, LayoutOrder = p.LayoutOrder })
        local inputs = {}
        local h = HN(row.Object, "Multi", { Visible = true, Value = p.Value }, {
            Set = function(me, vals)
                rawset(me, "Value", vals)
                for i = 1, count do
                    if inputs[i] and vals[i] ~= nil then inputs[i]:Set(vals[i]) end
                end
                me:_emit(vals) cal(p.Callback, vals, me)
                return me
            end,
        })
        for i = 1, count do
            local cfg = {}
            for k, v in pairs(baseCfg or {}) do cfg[k] = v end
            cfg.Width = nil
            cfg.Parent = nil
            cfg.Label = nil
            cfg.Callback = function(v)
                rawget(h, "Value")[i] = v
                h:_emit(rawget(h, "Value"))
                cal(p.Callback, rawget(h, "Value"), h)
            end
            if p.Minimum and p.Minimum[i] then cfg.Minimum = p.Minimum[i] end
            if p.Maximum and p.Maximum[i] then cfg.Maximum = p.Maximum[i] end
            local inp = row:Spawn(base, cfg)
            table.insert(inputs, inp)
        end
        return h
    end
end

W.InputInt = { D = { Value = 0, Minimum = nil, Maximum = nil, Callback = nil }, F = true, FW = 150, FH = 26, B = function(c, p)
    local th = c:Theme()
    local cs = {}
    local sh = fr({ Name = "InputInt", BackgroundColor3 = th.panel, Size = p.Size or UI2(1, 0, 0, 26), LayoutOrder = p.LayoutOrder, Parent = p.Parent })
    crn(sh, RD.sm)
    local ol = strk(sh, th.line, 1, 0.3)
    local b = mk("TextBox", {
        BackgroundTransparency = 1, BorderSizePixel = 0, ClearTextOnFocus = false, FontFace = FT,
        Text = tostring(p.Value or 0), TextColor3 = th.text, TextSize = SZ.sm,
        TextXAlignment = TA.Center, Size = UDim2.fromScale(1, 1), Parent = sh,
    })
    local h = HN(sh, "InputInt", { Value = tonumber(p.Value) or 0, Visible = true, Enabled = true }, {
        Set = function(me, v)
            v = math.floor(tonumber(v) or 0)
            if p.Minimum then v = math.max(v, p.Minimum) end
            if p.Maximum then v = math.min(v, p.Maximum) end
            rawset(me, "Value", v) b.Text = tostring(v) me:_emit(v) cal(p.Callback, v, me)
            return me
        end,
        SetDisabled = function(me, d) b.TextEditable = d ~= true return me end,
    }, cs)
    bnd(cs, b.Focused, function() ol.Color = th.accent ol.Transparency = 0 end)
    bnd(cs, b.FocusLost, function() h:Set(b.Text) ol.Color = th.line ol.Transparency = 0.3 end)
    return h
end }

for _, n in ipairs({ 2, 3, 4 }) do
    W["InputInt" .. n] = { D = { Value = {}, Minimum = {}, Maximum = {}, Callback = nil }, B = multiBuild("InputInt", n, {}) }
    W["SliderInt" .. n] = { D = { Value = {}, Minimum = {}, Maximum = {}, Callback = nil }, B = multiBuild("SliderInt", n, {}) }
    W["SliderFloat" .. n] = { D = { Value = {}, Minimum = {}, Maximum = {}, Callback = nil }, B = multiBuild("SliderFloat", n, {}) }
    W["DragInt" .. n] = { D = { Value = {}, Minimum = {}, Maximum = {}, Callback = nil }, B = multiBuild("DragInt", n, {}) }
    W["DragFloat" .. n] = { D = { Value = {}, Minimum = {}, Maximum = {}, Callback = nil }, B = multiBuild("DragFloat", n, {}) }
end

local function colorBuild(inputName)
    return function(c, p)
        local start = p.Value or Color3.new(1, 1, 1)
        local row = c:Spawn("Row", { Spacing = 4, LayoutOrder = p.LayoutOrder })
        local swatch = fr({
            BackgroundColor3 = start, BorderSizePixel = 0,
            Size = UDim2.fromOffset(20, 20), LayoutOrder = 0, Parent = row.Object,
        })
        crn(swatch, RD.sm)
        local syncing = false
        local h
        local slider = row:Spawn(inputName, {
            Value = { rnd(start.R * 255), rnd(start.G * 255), rnd(start.B * 255) },
            LayoutOrder = 1,
            Callback = function(vals)
                if syncing then return end
                local col = Color3.fromRGB(vals[1] or 0, vals[2] or 0, vals[3] or 0)
                rawset(h, "Value", col)
                swatch.BackgroundColor3 = col
                h:_emit(col) cal(p.Callback, col, h)
            end,
        })
        h = HN(swatch, "Color", { Value = start, Visible = true }, {
            Set = function(me, col)
                rawset(me, "Value", col)
                swatch.BackgroundColor3 = col
                syncing = true
                pcall(function()
                    slider:Set({ rnd(col.R * 255), rnd(col.G * 255), rnd(col.B * 255) })
                end)
                syncing = false
                me:_emit(col) cal(p.Callback, col, me)
                return me
            end,
        })
        return h
    end
end
W.InputColor3 = { D = { Value = Color3.new(1, 1, 1), Callback = nil }, F = true, FW = 170, FH = 26, B = colorBuild("InputInt3") }
W.SliderColor3 = { D = { Value = Color3.new(1, 1, 1), Callback = nil }, F = true, FW = 170, FH = 30, B = colorBuild("SliderInt3") }
W.DragColor3 = { D = { Value = Color3.new(1, 1, 1), Callback = nil }, F = true, FW = 170, FH = 26, B = colorBuild("DragInt3") }

local function cframeBuild(inputName)
    return function(c, p)
        local start = p.Value or CFrame.new(0, 0, 0)
        local h
        local inner = c:Spawn(inputName, {
            Value = { start.X, start.Y, start.Z },
            LayoutOrder = p.LayoutOrder,
            Callback = function(vals)
                if rawget(h, "_syncing") then return end
                local cf = CFrame.new(vals[1] or 0, vals[2] or 0, vals[3] or 0)
                rawset(h, "Value", cf)
                h:_emit(cf) cal(p.Callback, cf, h)
            end,
        })
        h = HN(inner.Object, "CFrame", { Value = start, Visible = true }, {
            Set = function(me, cf)
                rawset(me, "Value", cf)
                rawset(me, "_syncing", true)
                pcall(function() inner:Set({ cf.X, cf.Y, cf.Z }) end)
                rawset(me, "_syncing", false)
                me:_emit(cf) cal(p.Callback, cf, me)
                return me
            end,
        })
        return h
    end
end
W.InputCFrame = { D = { Value = CFrame.new(0, 0, 0), Callback = nil }, F = true, FW = 170, FH = 26, B = cframeBuild("InputInt3") }
W.SliderCFrame = { D = { Value = CFrame.new(0, 0, 0), Callback = nil }, F = true, FW = 170, FH = 30, B = cframeBuild("SliderInt3") }
W.DragCFrame = { D = { Value = CFrame.new(0, 0, 0), Callback = nil }, F = true, FW = 170, FH = 26, B = cframeBuild("DragInt3") }

-- list

W.List = { D = { Gap = 1, Height = nil }, B = function(c, p)
    local lst = mk("ScrollingFrame", {
        Name = "List", BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UI2(1, 0, 0, p.Height or 0),
        AutomaticSize = p.Height and AS.None or AS.Y,
        CanvasSize = UI2(), AutomaticCanvasSize = AS.Y, ScrollBarThickness = 3,
        ScrollBarImageTransparency = 0.4, ScrollingDirection = E.ScrollingDirection.Y,
        LayoutOrder = p.LayoutOrder, Parent = p.Parent,
    })
    stk(lst, nil, p.Gap)
    return CN.new(lst, c._ui, "list")
end }

-- window

local WIN = {}
local TITLE_H = 34

local function resizable(w)
    local grip = fr({ Name = "Resize", BackgroundTransparency = 1, AnchorPoint = V2(1, 1), Position = UDim2.fromScale(1, 1), Size = UDim2.fromOffset(14, 14), Parent = w.Object })
    local start, origin
    bnd(w._conns, grip.InputBegan, function(i)
        if not prs(i) then return end
        start = V2(i.Position.X, i.Position.Y) origin = w.Object.AbsoluteSize
    end)
    bnd(w._conns, UIS.InputChanged, function(i)
        if not start or not mve(i) then return end
        local d = V2(i.Position.X, i.Position.Y) - start
        w.Object.Size = UDim2.fromOffset(cl(origin.X + d.X, 280, 1400), cl(origin.Y + d.Y, 180, 1000))
    end)
    bnd(w._conns, UIS.InputEnded, function(i) if start and prs(i) then start = nil end end)
end

local function draggable(w)
    local grab = w._bar
    local start, origin
    bnd(w._conns, grab.InputBegan, function(i)
        if not prs(i) then return end
        start = V2(i.Position.X, i.Position.Y) origin = w.Object.AbsolutePosition
        w:Focus()
    end)
    bnd(w._conns, UIS.InputChanged, function(i)
        if not start or not mve(i) then return end
        local d = V2(i.Position.X, i.Position.Y) - start
        w.Object.Position = UDim2.fromOffset(origin.X + d.X, origin.Y + d.Y)
    end)
    bnd(w._conns, UIS.InputEnded, function(i) if start and prs(i) then start = nil end end)
end

function WIN:_bind(o, m) return self._ui:_paint(o, m) end
function WIN:Theme() return self._ui.theme end
function WIN:_repaint()
    local th = self._ui.theme
    self.Object.BackgroundColor3 = th.bg
    self.Shadow.BackgroundColor3 = th.shadow
    self.Title.TextColor3 = th.text
end
function WIN:SetTitle(t) self.Title.Text = tostring(t) return self end
function WIN:Center()
    local s = self.Object.Size
    self.Object.Position = UI2(0.5, -s.X.Offset / 2, 0.5, -s.Y.Offset / 2)
    return self
end
function WIN:SetPosition(p) self.Object.Position = p return self end
function WIN:SetVisible(v)
    v = v ~= false
    self.Visible = v
    self.Object.Visible = v
    self.Shadow.Visible = v
    return self
end
function WIN:ToggleVisible() return self:SetVisible(not self.Object.Visible) end
function WIN:Focus() self._ui:_focus(self) return self end
function WIN:Collapse(st)
    st = st == true
    if self._collapsed == st then return self end
    self._collapsed = st
    self.Body.Visible = not st
    if self._arrow then self._arrow.Rotation = st and 180 or 0 end
    return self
end
function WIN:Close()
    if self._props.OnClose then
        local ok, keep = pcall(self._props.OnClose, self)
        if ok and keep == false then return self end
    end
    self:Destroy()
    return self
end
function WIN:Destroy()
    if self._dead then return end
    self._dead = true
    self._ui:_drop(self)
    ubd(self._conns)
    for _, pg in ipairs(self._pages) do pcall(function() pg.Container:Destroy() end) end
    if self._blur and self._blur.Parent then pcall(function() self._blur:Destroy() end) end
    self.Shadow:Destroy()
    self.Object:Destroy()
end
function WIN:Page(name)
    local frame = mk("ScrollingFrame", {
        Name = name or ("Page " .. (#self._pages + 1)), BackgroundTransparency = 1, BorderSizePixel = 0,
        Size = UDim2.fromScale(1, 1), Visible = false, CanvasSize = UI2(),
        AutomaticCanvasSize = AS.Y, ScrollBarThickness = 3, ScrollBarImageTransparency = 0.7,
        ScrollingDirection = E.ScrollingDirection.Y, Parent = self.ContentHost,
    })
    pad(frame, { Top = 2, Bottom = 10, Left = 0, Right = 4 })
    local body = fr({ BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, Parent = frame })
    stk(body, nil, self._gap)
    local cn = CN.new(body, self._ui, "page")
    table.insert(self._pages, { Frame = frame, Container = cn, Name = name })
    return cn
end
function WIN:Select(i)
    if not self._pages[i] then return self end
    self._active = i
    local th = self._ui.theme
    for pos, pg in ipairs(self._pages) do pg.Frame.Visible = pos == i end
    for pos, tb in ipairs(self._tabs or {}) do
        local on = pos == i
        tb.Button.BackgroundColor3 = on and th.raised or th.panel
        tb.Button.BackgroundTransparency = on and 0 or 1
        tb.Label.TextColor3 = on and th.text or th.dim
    end
    return self
end
function WIN:GetPage(i)
    local pg = self._pages[i or self._active or 1]
    return pg and pg.Container
end
function WIN:Rail(props)
    if not self._railSlot then
        warn("[SimplyUI] no sidebar column, pass Sidebar = true to the window")
        return nil
    end
    props = props or {}
    props.Parent = self._railSlot
    props.PageParent = props.PageParent or self.ContentHost
    props.Width = props.Width or self._props.Sidebar
    if type(props.Width) ~= "number" then props.Width = 104 end
    props.LayoutOrder = props.LayoutOrder or 0
    for _, pg in ipairs(self._pages) do pg.Frame.Visible = false end
    local slot = CN.new(self._railSlot, self._ui, "rail")
    slot._n = 0
    return slot:Spawn("Rail", props)
end

WIN.__index = function(t, k)
    local m = rawget(WIN, k)
    if m then return m end
    if W[k] then
        return function(me, p)
            local pg = me._pages[me._active or 1]
            return pg.Container:Spawn(k, p)
        end
    end
    local pages = rawget(t, "_pages")
    local pg = pages and pages[rawget(t, "_active") or 1]
    if pg then
        local f = pg.Container[k]
        if f ~= nil then return f end
    end
    local o = rawget(t, "Object")
    if o then
        local ok, v = pcall(function() return o[k] end)
        if ok then return v end
    end
end

-- ui root

function UI.new(options)
    options = options or {}
    local screen = mk("ScreenGui", { Name = "SimplyUI", ResetOnSpawn = false, IgnoreGuiInset = false, ZIndexBehavior = E.ZIndexBehavior.Sibling })
    local parent = options.Parent
    if not parent then
        local ok, hidden = pcall(function() return gethui() end)
        if ok then parent = hidden end
    end
    if not parent then
        local ok = pcall(function() screen.Parent = game:GetService("CoreGui") end)
        if ok and screen.Parent then parent = screen.Parent end
    end
    if not parent then
        local ok, pg = pcall(function() return Players.LocalPlayer:WaitForChild("PlayerGui", 5) end)
        if ok then parent = pg end
    end
    if not parent then parent = workspace.CurrentCamera end
    screen.Parent = parent

    local root = fr({ BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = screen })
    local wins = fr({ BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), Parent = root })
    local ov = fr({ BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 500, Parent = root })

    local themeSpec = options.Theme
    local th = resolve(themeSpec)
    local self = setmetatable({
        Gui = screen,
        Theme = type(themeSpec) == "string" and themeSpec or th,
        theme = th,
        Layers = { Root = root, Windows = wins, Overlays = ov },
        Windows = {},
        Flags = Fl.new(),
        _jobs = {},
        _conns = {},
        _focused = nil,
    }, UI)

    if options.ToggleKey then
        bnd(self._conns, UIS.InputBegan, function(i)
            if i.KeyCode == options.ToggleKey and i.UserInputType == UIT.Keyboard then
                root.Visible = not root.Visible
            end
        end)
    end
    return self
end

function UI.DefineTheme(name, values)
    assert(type(name) == "string", "theme name must be a string")
    Themes[name] = resolve(values or {})
    return Themes[name]
end
function UI.GetTheme(name) return Themes[name] end
function UI.SetDefaultTheme(values)
    for k, v in pairs(values or {}) do DEFAULT[k] = v end
    return DEFAULT
end

function UI:_paint(o, m)
    table.insert(self._jobs, { o, m })
    for prop, key in pairs(m) do
        local v = self.theme[key]
        if v ~= nil then pcall(sp, o, prop, v) end
    end
    return o
end

function UI:SetTheme(spec)
    if type(spec) ~= "string" and type(spec) ~= "table" then return self end
    local th = resolve(spec)
    self.theme = th
    self.Theme = type(spec) == "string" and spec or th
    for _, job in ipairs(self._jobs) do
        if job[1].Parent then
            for prop, key in pairs(job[2]) do
                local v = th[key]
                if v ~= nil then pcall(sp, job[1], prop, v) end
            end
        end
    end
    for _, w in ipairs(self.Windows) do w:_repaint() end
    return self
end

function UI:_focus(w)
    if not w or self._focused == w then return end
    self._focused = w
    local i = table.find(self.Windows, w)
    if i and i ~= #self.Windows then
        table.remove(self.Windows, i)
        table.insert(self.Windows, w)
    end
    for pos, e in ipairs(self.Windows) do
        e.Object.ZIndex = 10 + pos
        if e.Shadow then e.Shadow.ZIndex = 9 + pos end
    end
end
function UI:_drop(w)
    local i = table.find(self.Windows, w)
    if i then table.remove(self.Windows, i) end
    if self._focused == w then self._focused = self.Windows[#self.Windows] end
end
function UI:Destroy()
    ubd(self._conns)
    for _, w in ipairs(table.clone(self.Windows)) do pcall(function() w:Destroy() end) end
    self.Gui:Destroy()
end

function UI:_popup(props)
    props = props or {}
    local th = self.theme
    local anchor = props.Anchor
    local sh = fr({ Name = "Popup", BackgroundColor3 = th.panel, BorderSizePixel = 0, ZIndex = 600, Parent = self.Layers.Overlays })
    crn(sh, RD.md)
    strk(sh, th.line, 1, 0.1)
    pad(sh, 4)
    local scroll = mk("ScrollingFrame", {
        BackgroundTransparency = 1, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1),
        CanvasSize = UI2(), AutomaticCanvasSize = AS.Y, ScrollBarThickness = 3,
        ScrollBarImageTransparency = 0.6, ScrollingDirection = E.ScrollingDirection.Y, Parent = sh,
    })
    local inner = fr({ BackgroundTransparency = 1, Size = UI2(1, 0, 0, 0), AutomaticSize = AS.Y, Parent = scroll })
    stk(inner, nil, 2)
    local conns = {}
    local maxH = props.MaxHeight or 150
    local pop = { Object = sh, _closed = false }
    pop._node = CN.new(inner, self, "popup")
    local function layout()
        if not sh.Parent then return end
        local w = math.max(anchor and anchor.AbsoluteSize.X or 120, props.MinWidth or 120)
        local ht = cl(inner.AbsoluteSize.Y + 10, 20, maxH)
        sh.Size = UDim2.fromOffset(w, ht)
        local x = anchor and anchor.AbsolutePosition.X or 0
        local y = anchor and (anchor.AbsolutePosition.Y + anchor.AbsoluteSize.Y + 4) or 0
        local cam = workspace.CurrentCamera
        local vp = cam and cam.ViewportSize or V2(1280, 720)
        x = cl(x, 4, math.max(4, vp.X - w - 4))
        if y + ht > vp.Y then y = (anchor and anchor.AbsolutePosition.Y or vp.Y) - ht - 4 end
        sh.Position = UDim2.fromOffset(x, y)
    end
    bnd(conns, inner:GetPropertyChangedSignal("AbsoluteSize"), layout)
    layout()
    bnd(conns, UIS.InputBegan, function(i)
        if not prs(i) then return end
        local pt = V2(i.Position.X, i.Position.Y)
        local function inside(inst)
            if not inst then return false end
            local o, s = inst.AbsolutePosition, inst.AbsoluteSize
            return pt.X >= o.X and pt.X <= o.X + s.X and pt.Y >= o.Y and pt.Y <= o.Y + s.Y
        end
        if inside(sh) or inside(anchor) then return end
        pop:Close()
    end)
    function pop:Content(f) f(self._node) return self end
    function pop:Close()
        if self._closed then return end
        self._closed = true
        ubd(conns)
        pcall(function() self._node:Destroy() end)
        sh:Destroy()
        cal(props.OnClosed)
    end
    return pop
end

function UI:Window(props)
    props = props or {}
    local ui = self
    local th = ui.theme
    local size = props.Size or UDim2.fromOffset(420, 320)
    local pos = props.Position or UDim2.fromOffset(40, 40)

    local shadow = fr({ Name = "Shadow", BackgroundColor3 = th.shadow, BackgroundTransparency = 0.65, BorderSizePixel = 0, Size = size, Position = pos + UDim2.fromOffset(6, 8), ZIndex = 1, Parent = ui.Layers.Windows })
    crn(shadow, RD.lg)
    local root = fr({
        Name = props.Name or "Window", BackgroundColor3 = th.bg,
        BackgroundTransparency = props.Transparency or 0, BorderSizePixel = 0, Size = size,
        Position = pos, ClipsDescendants = true, Visible = props.Visible ~= false, ZIndex = 2,
        Parent = ui.Layers.Windows,
    })
    crn(root, RD.lg)
    strk(root, props.StrokeColor or th.line, props.StrokeThickness or 1, props.StrokeTransparency or 0.55)

    if props.Gradient then
        local g = mk("UIGradient", { Parent = root, Rotation = 90 })
        g.Transparency = NumberSequence.new({ NumberSequenceKeypoint.new(0, 0), NumberSequenceKeypoint.new(1, 0.55) })
        g.Color = ColorSequence.new({ ColorSequenceKeypoint.new(0, th.raised), ColorSequenceKeypoint.new(1, th.panel) })
    end
    if props.Frost then
        local f = fr({ BackgroundColor3 = th.text, BackgroundTransparency = 0.94, BorderSizePixel = 0, Size = UDim2.fromScale(1, 1), ZIndex = 0, Parent = root })
        crn(f, RD.lg)
    end
    local blur
    if props.Blur then
        blur = Lighting:FindFirstChild("SimplyUIBlur")
        if not blur then
            blur = mk("BlurEffect", { Name = "SimplyUIBlur", Size = props.BlurSize or 16, Enabled = true, Parent = Lighting })
        else
            blur.Size = props.BlurSize or 16
        end
        blur.Enabled = root.Visible
    end

    local bar = fr({ Name = "TitleBar", BackgroundTransparency = 1, Size = UI2(1, 0, 0, TITLE_H), Parent = root })
    pad(bar, { Left = 16, Right = 8 })
    local title = tx({ BackgroundTransparency = 1, Text = tostring(props.Title or ""), FontFace = FB, TextSize = SZ.md, TextXAlignment = TA.Left, TextTruncate = E.TextTruncate.AtEnd, Size = UI2(1, -56, 1, 0), Parent = bar })
    ui:_paint(title, { TextColor3 = "text" })

    local actions = fr({ Name = "Actions", BackgroundTransparency = 1, AnchorPoint = V2(1, 0.5), Position = UI2(1, 0, 0.5, 0), Size = UDim2.fromOffset(48, 16), Parent = bar })
    local al = stk(actions, FD.Horizontal, 6, E.VerticalAlignment.Center)
    al.HorizontalAlignment = E.HorizontalAlignment.Right

    local body = fr({ Name = "Body", BackgroundTransparency = 1, Size = UI2(1, 0, 1, -TITLE_H), Position = UDim2.fromOffset(0, TITLE_H), ZIndex = 1, Parent = root })

    local sw = props.Sidebar
    if sw == true then sw = 104 elseif type(sw) ~= "number" then sw = 0 end
    local railSlot
    if sw > 0 then
        railSlot = fr({ Name = "Rail", BackgroundTransparency = 1, Size = UI2(0, sw, 1, 0), Parent = body })
    end
    local host = fr({ Name = "Pages", BackgroundTransparency = 1, Size = UI2(1, -sw, 1, 0), Position = UDim2.fromOffset(sw, 0), Parent = body })
    pad(host, props.ContentPadding or { Top = 2, Bottom = 14, Left = 16, Right = 16 })

    local w = setmetatable({
        Object = root, Visible = props.Visible ~= false,
        Shadow = shadow, TitleBar = bar, Body = body, ContentHost = host, Title = title,
        _shadow = shadow, _bar = bar, _body = body, _host = host, _title = title,
        _railSlot = railSlot, _blur = blur,
        _ui = ui, _props = props, _pages = {}, _tabs = {}, _conns = {},
        _collapsed = false, _active = 1, _gap = props.Gap or 6, _dead = false,
    }, WIN)

    if props.Collapsible then
        local col = bt({ BackgroundTransparency = 1, Text = "v", FontFace = FB, TextSize = SZ.xs, TextColor3 = th.dim, AnchorPoint = V2(0.5, 0.5), Size = UDim2.fromOffset(14, 14), Parent = actions })
        w._arrow = col
        bnd(w._conns, col.Activated, function() w:Collapse(not w._collapsed) end)
    end
    if props.Closeable ~= false then
        local clo = bt({ BackgroundTransparency = 1, Text = "x", FontFace = FB, TextSize = SZ.sm, TextColor3 = th.dim, Size = UDim2.fromOffset(14, 14), Parent = actions })
        bnd(w._conns, clo.Activated, function() w:Close() end)
    end
    if props.Resizable ~= false then resizable(w) end
    if props.Movable ~= false then draggable(w) end
    bnd(w._conns, root.InputBegan, function() w:Focus() end)
    local function sync()
        shadow.Position = root.Position + UDim2.fromOffset(6, 8)
        shadow.Size = root.Size
    end
    bnd(w._conns, root:GetPropertyChangedSignal("Position"), sync)
    bnd(w._conns, root:GetPropertyChangedSignal("Size"), sync)
    bnd(w._conns, root:GetPropertyChangedSignal("Visible"), function()
        shadow.Visible = root.Visible
        if blur then blur.Enabled = root.Visible end
    end)
    if blur then
        bnd(w._conns, root:GetPropertyChangedSignal("Visible"), function() blur.Enabled = root.Visible end)
    end

    w:Page(props.Page or "Main")
    w:Select(1)
    table.insert(ui.Windows, w)
    ui:_focus(w)
    if props.Centered then w:Center() end
    if props.Collapsed then w:Collapse(true) end
    return w
end

-- primitives exposed for custom chrome

UI.Prim = {
    make = mk, pad = pad, corner = crn, stroke = strk, stack = stk, icon = ico,
    apply = ap, esc = esc, text = FT, bold = FB, mono = FM, size = SZ, radius = RD,
    press = prs, move = mve, bind = bnd, unbind = ubd, call = cal, clamp = cl, round = rd,
}

return UI
