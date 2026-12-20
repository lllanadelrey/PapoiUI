-- PapoiUI • ModuleScript / cliente
-- Controles derivados do painel papoi.lol, incluindo adaptações da LinoriaLib.
--[[
MIT License

Copyright (c) 2021 violin-suzutsuki

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is
furnished to do so, subject to the following conditions:

The above copyright notice and this permission notice shall be included in all
copies or substantial portions of the Software.

THE SOFTWARE IS PROVIDED "AS IS", WITHOUT WARRANTY OF ANY KIND, EXPRESS OR
IMPLIED, INCLUDING BUT NOT LIMITED TO THE WARRANTIES OF MERCHANTABILITY,
FITNESS FOR A PARTICULAR PURPOSE AND NONINFRINGEMENT. IN NO EVENT SHALL THE
AUTHORS OR COPYRIGHT HOLDERS BE LIABLE FOR ANY CLAIM, DAMAGES OR OTHER
LIABILITY, WHETHER IN AN ACTION OF CONTRACT, TORT OR OTHERWISE, ARISING FROM,
OUT OF OR IN CONNECTION WITH THE SOFTWARE OR THE USE OR OTHER DEALINGS IN THE
SOFTWARE.
]]
local Papoi = {}
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local C = Color3.fromRGB
local FONT, FONT_MED, FONT_BOLD = Enum.Font.BuilderSans, Enum.Font.BuilderSansMedium, Enum.Font.BuilderSansBold
local THEMES = {
    Papoi = { Background=C(16,16,18), Sidebar=C(21,21,24), Panel=C(33,33,37), Hover=C(55,55,61), Stroke=C(53,53,59), Text=C(248,248,249), Muted=C(179,179,189), Accent=C(125,229,186) },
    Claro = { Background = C(240, 240, 235), Sidebar = C(231, 232, 227), Panel = C(249, 249, 245), Hover = C(221, 225, 220), Stroke = C(203, 207, 203), Text = C(32, 37, 34), Muted = C(92, 100, 94), Accent = C(176, 108, 36) },
    Carvao = { Background = C(20, 20, 21), Sidebar = C(16, 16, 17), Panel = C(28, 28, 30), Hover = C(38, 38, 41), Stroke = C(48, 48, 52), Text = C(230, 230, 232), Muted = C(146, 147, 152), Accent = C(214, 106, 74) },
    Mar = { Background = C(16, 22, 25), Sidebar = C(13, 18, 21), Panel = C(23, 31, 35), Hover = C(32, 43, 48), Stroke = C(42, 55, 61), Text = C(224, 236, 238), Muted = C(134, 155, 161), Accent = C(127, 166, 201) },
    Areia = { Background = C(26, 23, 20), Sidebar = C(21, 18, 16), Panel = C(35, 31, 27), Hover = C(46, 41, 35), Stroke = C(56, 49, 42), Text = C(238, 229, 216), Muted = C(160, 145, 128), Accent = C(201, 140, 96) },
    Sakura = { Background = C(28, 23, 26), Sidebar = C(23, 19, 21), Panel = C(38, 31, 36), Hover = C(50, 42, 48), Stroke = C(60, 49, 56), Text = C(245, 230, 238), Muted = C(167, 141, 156), Accent = C(214, 140, 166) },
}


local function accentInk(color)
    local function linear(v)
        return v <= 0.04045 and v / 12.92 or ((v + 0.055) / 1.055) ^ 2.4
    end
    local light = 0.2126 * linear(color.R) + 0.7152 * linear(color.G) + 0.0722 * linear(color.B)
    return 1.05 / (light + 0.05) >= 4.5 and C(255, 255, 255) or C(10, 14, 20)
end

for _, t in pairs(THEMES) do
    t.Online = C(63, 195, 132)
    t.Warn = C(240, 174, 86)
    t.Err = C(228, 86, 92)
    t.AccentText = accentInk(t.Accent)
end


-- As medidas recebidas já descontam os recortes e a barra do Roblox.
function Papoi.layout(x,y,preference)
    local margin = math.min(x,y)<500 and 8 or 24
    local availableX,availableY=math.max(1,x-margin*2),math.max(1,y-margin*2)
    local auto=math.clamp(math.min(x/1400,y/820),1,1.38)
    local requested=auto*math.clamp(tonumber(preference) or 1,.7,1.4)
    local touch=UserInputService.TouchEnabled
    local z=math.min(math.max(touch and 1 or .7,requested),availableX/304,availableY/226)
    local w=math.min(912,math.floor(availableX/z+.0001))
    local h=math.min(584,math.floor(availableY/z+.0001))
    local compact=w<740 or h<398 or (touch and (x<740 or y<398))
    local single=w-(compact and 16 or 196)<648
    return margin,w,h,z,compact,single
end

function Papoi.new(options)
    local config=table.clone(options or {})
    local UI={ReducedMotion=config.reducedMotion==true}
    local function num(v, decimals)
        local s = string.format("%." .. tostring(decimals or 2) .. "f", tonumber(v) or 0)
        return (s:gsub("%.", ","))
    end

    local sinuca=config.name=="SinucaHub"
    local function hiddenStatus(value)
        return sinuca and (value=="fora de mesa" or value=="Fora de mesa" or value=="sua vez" or value=="Sua vez")
    end
    local function clamp(v, a, b)
        return math.max(a, math.min(b, v))
    end

    local function roundTo(v, step)
        return math.floor(v / step + 0.5) * step
    end

    local function make(class, props, parent)
        local obj = type(class) == "string" and Instance.new(class) or class
        for key, value in next, props or {} do obj[key] = value end
        obj.Parent = parent
        return obj
    end

    local function corner(obj, radius)
        return make("UICorner", { CornerRadius = UDim.new(0, radius or 8) }, obj)
    end

    local function pad(obj, x, y)
        return make("UIPadding", {
            PaddingLeft = UDim.new(0, x),
            PaddingRight = UDim.new(0, x),
            PaddingTop = UDim.new(0, y or x),
            PaddingBottom = UDim.new(0, y or x),
        }, obj)
    end

    local function listLayout(obj, gap, horizontal)
        return make("UIListLayout", {
            Padding = UDim.new(0, gap or 8),
            SortOrder = Enum.SortOrder.LayoutOrder,
            FillDirection = horizontal and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical,
        }, obj)
    end

    local activeTweens = setmetatable({}, { __mode = "k" })

    local function cancelTween(obj)
        local old = activeTweens[obj]
        if old then
            activeTweens[obj] = nil
            pcall(function() old:Cancel() end)
        end
    end

    UI.Visible = true
    UI.Connections = {}
    UI.Bindings = {}
    UI.Controls = {}
    UI.Dynamic = {}
    UI.Toasts = {}
    UI.ThemeName = (THEMES[config.theme] and config.theme or "Papoi")
    UI.Theme = table.clone(THEMES[UI.ThemeName])
    UI.Destroyed = false

    local ROW = UserInputService.TouchEnabled and 46 or 36
    local T_ENTER = TweenInfo.new(0.32, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)
    local T_FAST = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
    local T_SOFT = TweenInfo.new(0.16, Enum.EasingStyle.Quint, Enum.EasingDirection.Out)

    local function anim(obj, props, info)
        cancelTween(obj)
        local changed=false
        for k,v in pairs(props) do
            if obj[k]~=v then changed=true break end
        end
        if not changed then return end
        if UI.ReducedMotion then
            for k,v in pairs(props) do obj[k]=v end
            return
        end
        local t = TweenService:Create(obj, info or T_FAST, props)
        activeTweens[obj] = t
        t:Play()
        return t
    end

    function UI:Connect(signal, fn)
        local conn = signal:Connect(fn)
        self.Connections[#self.Connections + 1] = conn
        return conn
    end

    function UI:Disconnect(conn)
        if not conn then return end
        pcall(function() conn:Disconnect() end)
        for i, c in ipairs(self.Connections) do
            if c == conn then
                table.remove(self.Connections, i)
                break
            end
        end
    end

    function UI:RegisterControl(rec, dynamic)
        self.Controls[#self.Controls + 1] = rec
        if dynamic then self.Dynamic[#self.Dynamic + 1] = rec end
        return rec
    end

    function UI:PruneBindings()
        local live = {}
        for _, b in ipairs(self.Bindings) do
            if b[1].Parent then live[#live + 1] = b end
        end
        self.Bindings = live
    end

    function UI:Bind(obj, prop, token)
        obj[prop] = type(token) == "function" and token() or self.Theme[token]
        self.Bindings[#self.Bindings + 1] = { obj, prop, token }
        return obj
    end

    function UI:Frame(parent, props, token)
        local f = make("Frame", props, parent)
        f.BorderSizePixel = 0
        if token then
            self:Bind(f, "BackgroundColor3", token)
        elseif props and props.BackgroundTransparency == nil then
            f.BackgroundTransparency = 1
        end
        return f
    end

    function UI:Text(parent, text, props, token)
        local p = {
            Text = tostring(text or ""),
            BackgroundTransparency = 1,
            BorderSizePixel = 0,
            Font = FONT,
            TextSize = 14,
            TextTruncate = Enum.TextTruncate.AtEnd,
            TextXAlignment = Enum.TextXAlignment.Left,
        }
        for k, v in pairs(props or {}) do p[k] = v end
        return self:Bind(make("TextLabel", p, parent), "TextColor3", token or "Text")
    end

    function UI:Button(parent, props, token, enabledFn)
        local p = { Text = "", BorderSizePixel = 0, AutoButtonColor = false }
        for k, v in pairs(props or {}) do p[k] = v end
        local b = make("TextButton", p, parent)
        local function base() return self.Theme[token] end
        if token then
            self:Bind(b, "BackgroundColor3", token)
        elseif p.BackgroundTransparency == nil then
            b.BackgroundTransparency = 1
        end
        if token then
            self:Connect(b.MouseEnter, function()
                if enabledFn and not enabledFn() then return end
                anim(b, { BackgroundColor3 = token == "Accent" and base():Lerp(self.Theme.Text, 0.12) or self.Theme.Hover })
            end)
            self:Connect(b.MouseLeave, function()
                local off = enabledFn and not enabledFn()
                anim(b, { BackgroundColor3 = off and self.Theme.Hover or base() })
            end)
        end
        if token then
            self:Connect(b.Activated, function()
                if enabledFn and not enabledFn() then return end
                b.BackgroundColor3 = base():Lerp(self.Theme.Text, 0.18)
                task.delay(0.08, function()
                    if b.Parent then anim(b, { BackgroundColor3 = enabledFn and not enabledFn() and self.Theme.Hover or base() }) end
                end)
            end)
        end
        return b
    end

    function UI:Stroke(obj)
        return self:Bind(make("UIStroke", { Thickness = 1, ApplyStrokeMode = Enum.ApplyStrokeMode.Border }, obj), "Color", "Stroke")
    end

    function UI:ApplyTheme()
        local live = {}
        for _, b in ipairs(self.Bindings) do
            if b[1].Parent then
                -- Trocar as cores não deve interromper o movimento de uma página ou aviso.
                if not b[1]:IsA("CanvasGroup") and not b[1]:IsA("ScrollingFrame") then cancelTween(b[1]) end
                local key = b[3]
                b[1][b[2]] = type(key) == "function" and key() or self.Theme[key]
                live[#live + 1] = b
            end
        end
        self.Bindings = live
    end

    local chime, lastSound = nil, -math.huge
    local exitInfo = TweenInfo.new(.16,Enum.EasingStyle.Quad,Enum.EasingDirection.In)
    local function playChime(kind)
        local now=os.clock()
        if config.toastSound==false or now-lastSound<.45 then return end
        lastSound=now
        if not chime then
            chime=make("Sound",{
                Name="PapoiChime",SoundId=config.toastSound or "rbxassetid://12221990",
                Volume=math.clamp(tonumber(config.toastVolume) or .16,0,1),
            },UI.Gui)
        end
        chime.PlaybackSpeed=kind=="err" and .86 or kind=="warn" and .96 or 1.15
        chime:Stop()
        chime:Play()
    end

    function UI:LayoutToasts()
        local y=12
        for i=#self.Toasts,1,-1 do
            local rec=self.Toasts[i]
            anim(rec.view,{Position=UDim2.new(1,-12,1,-y),GroupTransparency=0},T_ENTER)
            y+=rec.height+8
        end
    end

    local function dismiss(rec,instant)
        local index=table.find(UI.Toasts,rec)
        if not index or UI.Destroyed then return end
        table.remove(UI.Toasts,index)
        local view=rec.view
        local function dispose()
            cancelTween(view)
            view:Destroy()
            if not UI.Destroyed then UI:PruneBindings() end
        end
        if instant or UI.ReducedMotion then
            dispose()
        else
            anim(view,{Position=UDim2.new(1,8,1,view.Position.Y.Offset),GroupTransparency=1},exitInfo)
            task.delay(.17,dispose)
        end
        UI:LayoutToasts()
    end

    local function trimToasts(height,incoming)
        local available=height-(UI.Visible and 24 or 72)
        local total=incoming or 0
        for _,rec in ipairs(UI.Toasts) do total+=rec.height+8 end
        local maximum=incoming and 2 or 3
        while #UI.Toasts>maximum or (#UI.Toasts>(incoming and 0 or 1) and total>available+8) do
            total-=UI.Toasts[1].height+8
            dismiss(UI.Toasts[1],true)
        end
    end

    function UI:Notify(title,message,kind)
        if self.Destroyed or not self.Gui or self.Gui.Parent==nil then return end
        title,message=tostring(title or ""),tostring(message or "")
        local previous=self.Toasts[#self.Toasts]
        if previous and previous.title==title and previous.message==message and previous.kind==kind
            and os.clock()-previous.created<.8 then return end
        local bounds=self.Gui.AbsoluteSize
        local height=message=="" and 48 or 72
        trimToasts(bounds.Y,height+8)
        local view=make("CanvasGroup",{
            Name="Toast",AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,16,1,-4),
            Size=UDim2.new(1,-24,0,height),GroupTransparency=1,BorderSizePixel=0,ZIndex=950,
        },self.Gui)
        make("UISizeConstraint",{MaxSize=Vector2.new(328,height)},view)
        self:Bind(view,"BackgroundColor3","Panel")
        corner(view,14)
        self:Stroke(view)
        local tone=kind=="ok" and "Online" or kind=="warn" and "Warn" or kind=="err" and "Err" or "Accent"
        local badge=self:Frame(view,{Position=UDim2.fromOffset(12,12),Size=UDim2.fromOffset(24,24)},tone)
        corner(badge,12)
        local glyph=kind=="ok" and "✓" or (kind=="warn" or kind=="err") and "!" or "i"
        local symbol=make("TextLabel",{Text=glyph,TextSize=16,Font=FONT_BOLD,BackgroundTransparency=1,
            Size=UDim2.fromScale(1,1),TextColor3=accentInk(self.Theme[tone])},badge)
        self:Bind(symbol,"TextColor3",function() return accentInk(self.Theme[tone]) end)
        self:Text(view,title,{Position=UDim2.fromOffset(46,message=="" and 13 or 9),
            Size=UDim2.new(1,-86,0,22),Font=FONT_BOLD,TextSize=15,TextTruncate=Enum.TextTruncate.AtEnd},"Text")
        if message~="" then
            self:Text(view,message,{Position=UDim2.fromOffset(46,30),Size=UDim2.new(1,-90,0,34),
                TextSize=13,TextWrapped=true,TextYAlignment=Enum.TextYAlignment.Top,TextTruncate=Enum.TextTruncate.AtEnd},"Muted")
        end
        local close=make("TextButton",{Name="Fechar",Text="×",TextSize=19,Font=FONT,BackgroundTransparency=1,
            Position=UDim2.new(1,-44,0,0),Size=UDim2.fromOffset(44,44)},view)
        self:Bind(close,"TextColor3","Muted")
        local rec={view=view,height=height,title=title,message=message,kind=kind,created=os.clock()}
        table.insert(self.Toasts,rec)
        close.Activated:Connect(function() dismiss(rec) end)
        self:LayoutToasts()
        task.delay(message=="" and 2.5 or 3.6,function() dismiss(rec) end)
        pcall(playChime,kind)
    end

    local drag
    local function invoke(callback,...)
        if not callback then return true end
        local ok,reason=pcall(callback,...)
        if not ok then warn("PapoiUI: "..tostring(reason)) end
        return ok
    end

    local function cancelHold()
        if UI.stopHold then UI.stopHold() end
    end

    function UI:Destroy(external)
        if self.Destroyed then return end
        self.Destroyed=true
        self.Visible=false
        drag=nil
        cancelHold()
        invoke(self.releaseSlider)
        invoke(self.CancelCapture)
        for _, c in ipairs(self.Connections) do pcall(function() c:Disconnect() end) end
        self.Connections = {}
        for obj in pairs(activeTweens) do cancelTween(obj) end
        if self.Gui and not external then pcall(function() self.Gui:Destroy() end) end
        self.Gui, self.Root, self.Restore = nil, nil, nil
        self.Toasts = {}
        self.Controls = {}
        self.Dynamic = {}
        self.Bindings = {}
        self.ActiveTab = nil
        table.clear(self.tabs)
        self.GuiParent=nil
        chime=nil
        self.statusDot,self.statusText,self.ScaleObj=nil,nil,nil
        self.releaseSlider,self.dragSlider,self.endSlider,self.CancelCapture=nil,nil,nil,nil
    end

    UI.Unload = UI.Destroy

    -- ---------------------------------------------------------------------------
    -- groups and rows
    -- ---------------------------------------------------------------------------

    local Group = {}
    Group.__index = Group

    function Group:nextRow(h)
        self.searchLabels=nil
        self.order = self.order + 1
        return UI:Frame(self.body, { Size = UDim2.new(1, 0, 0, h or ROW), LayoutOrder = self.order })
    end

    function Group:toggle(label, get, set)
        local row = self:nextRow(ROW)
        UI:Text(row, label, { Size = UDim2.new(1, -48, 1, 0), TextWrapped = true, TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd }, "Text")
        local hit = UI:Button(row, { Name = "Hit", Size = UDim2.fromScale(1, 1) })
        UI:Bind(hit, "BackgroundColor3", "Hover")
        hit.BackgroundTransparency = 1
        UI:Connect(hit.MouseEnter, function() anim(hit, { BackgroundTransparency = 0.92 }) end)
        UI:Connect(hit.MouseLeave, function() anim(hit, { BackgroundTransparency = 1 }) end)
        local track = UI:Frame(row, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(38, 22),
            BackgroundTransparency = 0,
        }, "Hover")
        corner(track, 11)
        UI:Bind(make("UIStroke",{Thickness=1,Transparency=.4},track),"Color","Muted")
        local knob = UI:Frame(track, { Position = UDim2.fromOffset(2, 2), Size = UDim2.fromOffset(18, 18) }, "Muted")
        corner(knob, 9)
        local lastOn, lastTheme = nil, nil
        local function sync()
            local on = get() and true or false
            if on == lastOn and UI.Theme == lastTheme then return end
            lastOn, lastTheme = on, UI.Theme
            anim(track, { BackgroundColor3 = on and UI.Theme.Accent or UI.Theme.Hover }, T_SOFT)
            anim(knob, {
                Position = UDim2.fromOffset(on and 18 or 2, 2),
                BackgroundColor3 = on and UI.Theme.AccentText or UI.Theme.Muted,
            }, T_SOFT)
        end
        UI:Connect(hit.Activated, function()
            if invoke(set,not get()) then invoke(sync) end
        end)
        UI:RegisterControl({ sync = sync })
        sync()
        return { sync = sync }
    end

    -- LinoriaLib, com proteção para intervalos vazios.
    function UI:MapValue(value, low, high, start, finish)
        if low == high then return start end
        local ratio = (value - low) / (high - low)
        return (1 - ratio) * start + ratio * finish
    end

    function Group:slider(label, minv, maxv, step, get, set, opts)
        assert(type(step)=="number" and step>0 and step<math.huge and maxv>=minv,"Intervalo ou passo inválido")
        opts = opts or {}
        local row = self:nextRow(62)
        UI:Text(row, label, { Size = UDim2.new(1, -60, 0, 14), TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd }, "Text")
        local valueText = UI:Text(row, "", {
            AnchorPoint = Vector2.new(1, 0),
            Position = UDim2.new(1, 0, 0, 0),
            Size = UDim2.fromOffset(56, 14),
            TextSize = 13,
            Font = Enum.Font.Code,
            TextXAlignment = Enum.TextXAlignment.Right,
        }, "Muted")
        local track = UI:Frame(row, { Position = UDim2.fromOffset(0, 38), Size = UDim2.new(1, 0, 0, 4), BackgroundTransparency = 0 }, "Hover")
        corner(track, 2)
        local fill = UI:Frame(track, { Size = UDim2.fromScale(0, 1), BackgroundTransparency = 0 }, "Accent")
        corner(fill, 2)
        local knob = UI:Frame(track, { AnchorPoint = Vector2.new(0.5, 0.5), Position = UDim2.fromScale(0, 0.5), Size = UDim2.fromOffset(6, 6) }, "Text")
        corner(knob, 999)
        local hit = UI:Button(row, { Name = "SliderHit", Position = UDim2.fromOffset(0, 18), Size = UDim2.new(1, 0, 0, 44) })
        UI:Connect(hit.MouseEnter, function() anim(knob, { Size = UDim2.fromOffset(8, 8) }) end)
        UI:Connect(hit.MouseLeave, function() anim(knob, { Size = UDim2.fromOffset(6, 6) }) end)

        local function fmt(v)
            if opts.format then return opts.format(v) end
            return string.format("%.2f", v) .. (opts.suffix or "")
        end
        local function sync()
            local v = clamp(tonumber(get()) or minv, minv, maxv)
            local a = UI:MapValue(v, minv, maxv, 0, 1)
            fill.Size = UDim2.fromScale(a, 1)
            knob.Position = UDim2.fromScale(a, 0.5)
            local t = fmt(v)
            if valueText.Text ~= t then valueText.Text = t end
        end

        local touch, scrollLock, wasEnabled, startX, startY, adjusting
        local function release()
            if not touch then return end
            touch=nil
            UI.dragSlider,UI.endSlider,UI.releaseSlider=nil,nil,nil
            if scrollLock then scrollLock.ScrollingEnabled=wasEnabled end
            scrollLock=nil
            local commit=adjusting
            adjusting=false
            if commit then invoke(opts.onRelease) end
        end
        local function setFromX(x)
            local a = clamp((x - track.AbsolutePosition.X) / math.max(1, track.AbsoluteSize.X), 0, 1)
            local snapped = a>=1 and maxv or clamp(minv + roundTo(a * (maxv - minv), step), minv, maxv)
            local current=tonumber(get())
            if not current or math.abs(snapped-current)>1e-7 then
                set(snapped)
                sync()
            end
        end
        local function fromX(x)
            if not invoke(setFromX,x) then release() end
        end
        local function beginAdjust()
            adjusting=true
            scrollLock=hit:FindFirstAncestorWhichIsA("ScrollingFrame")
            if scrollLock then
                wasEnabled=scrollLock.ScrollingEnabled
                scrollLock.ScrollingEnabled=false
            end
        end
        local function move(input)
            if input~=touch and not (touch.UserInputType==Enum.UserInputType.MouseButton1
                and input.UserInputType==Enum.UserInputType.MouseMovement) then return end
            if not adjusting then
                local dx=math.abs(input.Position.X-startX)
                local dy=math.abs((input.Position.Y or 0)-startY)
                if math.max(dx,dy)<6 then return end
                if dy>=dx then release() return end
                beginAdjust()
            end
            fromX(input.Position.X)
        end
        local function finish(input)
            if input~=touch and not (touch.UserInputType==Enum.UserInputType.MouseButton1
                and input.UserInputType==Enum.UserInputType.MouseButton1) then return end
            if not adjusting and input.UserInputState~=Enum.UserInputState.Cancel then
                local dx=math.abs(input.Position.X-startX)
                local dy=math.abs((input.Position.Y or 0)-startY)
                if dy<6 or dx>dy then
                    adjusting=true
                    fromX(input.Position.X)
                end
            end
            release()
        end
        UI:Connect(hit.InputBegan,function(input)
            if drag or UI.stopHold or UI.releaseSlider or not UI.Visible then return end
            if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
            touch=input
            startX,startY=input.Position.X,input.Position.Y or 0
            adjusting=false
            UI.dragSlider,UI.endSlider,UI.releaseSlider=move,finish,release
            if input.UserInputType==Enum.UserInputType.MouseButton1 then
                beginAdjust()
                fromX(startX)
            end
        end)
        UI:RegisterControl({ sync = sync })
        sync()
        return { sync = sync }
    end

    function Group:segment(label, options, get, set)
        local row = self:nextRow(ROW)
        local n = #options
        local bw, gap = 51, 3
        local total = n * bw + (n - 1) * gap
        local rowLabel = UI:Text(row, label, { Size = UDim2.new(1, -(total + 6), 1, 0), TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd }, "Text")
        local box = UI:Frame(row, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(total, ROW - 2),
        })
        local layout = listLayout(box, gap, true)
        layout.VerticalAlignment = Enum.VerticalAlignment.Center
        local buttons = {}
        for i, opt in ipairs(options) do
            local b = UI:Button(box, {
                Name = "Seg_" .. opt[1],
                Size = UDim2.fromOffset(bw, ROW - 2),
                BackgroundTransparency = 1,
                LayoutOrder = i,
            })
            corner(b, 9)
            local t = UI:Text(b, opt[2], { Size = UDim2.fromScale(1, 1), TextSize = 13, TextXAlignment = Enum.TextXAlignment.Center, Font = FONT_MED }, "Muted")
            local entry = { key = opt[1], btn = b, label = t, active = false }
            UI:Connect(b.Activated, function()
                if invoke(set,opt[1]) then UI:Refresh() end
            end)
            UI:Connect(b.MouseEnter, function()
                if not entry.active then
                    b.BackgroundColor3 = UI.Theme.Hover
                    anim(b, { BackgroundTransparency = 0 })
                end
            end)
            UI:Connect(b.MouseLeave, function()
                if not entry.active then anim(b, { BackgroundTransparency = 1 }) end
            end)
            buttons[i] = entry
        end
        local function sync()
            local cur = get()
            local matched = false
            for _, p in ipairs(buttons) do
                local on = cur == p.key
                p.active = on
                if on then matched = true end
                p.btn.BackgroundTransparency = on and 0 or 1
                if on then p.btn.BackgroundColor3 = UI.Theme.Accent end
                p.label.TextColor3 = on and UI.Theme.AccentText or UI.Theme.Muted
            end
            rowLabel.Text = matched and label or "Manual"
        end
        UI:RegisterControl({ sync = sync })
        sync()
        return { sync = sync }
    end

    function Group:stepper(label, getLo, getHi, setPair, limits)
        local limit,increment = (limits and limits.max or 8), (limits and limits.step or 0.05)
        local row = self:nextRow(2 * ROW + 28)
        UI:Text(row, label, { Size = UDim2.new(1, 0, 0, 18), TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd }, "Text")
        local values = {}
        local box = UI:Frame(row, { Position = UDim2.fromOffset(0, 20), Size = UDim2.new(1, 0, 0, ROW * 2 + 4) })
        listLayout(box, 4)
        local function half(index, name, which)
            local f = UI:Frame(box, { Size = UDim2.new(1, 0, 0, ROW), LayoutOrder = index }, "Panel")
            UI:Text(f, name, { Position = UDim2.fromOffset(10, 0), Size = UDim2.fromOffset(72, ROW), TextSize = 14 }, "Muted")
            local minus = UI:Button(f, { Position = UDim2.new(1, -164, 0, 0), Size = UDim2.fromOffset(44, ROW) }, "Panel")
            corner(minus, 2)
            UI:Text(minus, "−", { Size = UDim2.fromScale(1, 1), TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center }, "Text")
            local plus = UI:Button(f, { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(44, ROW) }, "Panel")
            corner(plus, 2)
            UI:Text(plus, "+", { Size = UDim2.fromScale(1, 1), TextSize = 14, TextXAlignment = Enum.TextXAlignment.Center }, "Text")
            local value = UI:Text(f, "", {
                Position = UDim2.new(1, -120, 0, 0),
                Size = UDim2.fromOffset(76, ROW),
                TextSize = 13,
                Font = Enum.Font.Code,
                TextXAlignment = Enum.TextXAlignment.Center,
            }, "Text")
            values[which] = value

            local holding, holdGen = false, 0
            local function step(direction)
                local lo, hi = getLo(), getHi()
                local delta = direction * increment
                if which == "min" then
                    setPair(clamp(lo + delta, 0, math.max(0, hi - increment)), hi)
                else
                    setPair(lo, clamp(hi + delta, math.min(limit, lo + increment), limit))
                end
                UI:Refresh()
            end
            local owner
            local function release()
                holding=false
                holdGen+=1
                if UI.holdInput==owner and owner then
                    UI.stopHold,UI.holdInput=nil,nil
                end
                owner=nil
            end
            local function press(direction,input)
                if drag or holding or UI.stopHold or UI.releaseSlider or not UI.Visible then return end
                owner=input
                UI.stopHold,UI.holdInput=release,input
                holding = true
                holdGen = holdGen + 1
                local gen = holdGen
                if not invoke(step,direction) then release() return end
                task.spawn(function()
                    task.wait(0.35)
                    local reps = 0
                    while holding and gen == holdGen and reps < 60
                        and not UI.Destroyed and UI.Visible do
                        if not invoke(step,direction) then release() return end
                        reps = reps + 1
                        task.wait(0.05)
                    end
                    if gen == holdGen then release() end
                end)
            end
            local function down(input, direction)
                if input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch then
                    press(direction,input)
                end
            end
            local function up(input)
                if input==owner then release() end
            end
            UI:Connect(minus.InputBegan, function(input) down(input, -1) end)
            UI:Connect(plus.InputBegan, function(input) down(input, 1) end)
            UI:Connect(minus.InputEnded, up)
            UI:Connect(plus.InputEnded, up)
            UI:Connect(minus.MouseLeave, release)
            UI:Connect(plus.MouseLeave, release)
        end

        half(1, "Mínimo", "min")
        half(2, "Máximo", "max")

        local function sync()
            values.min.Text = num(getLo()) .. "s"
            values.max.Text = num(getHi()) .. "s"
        end
        UI:RegisterControl({ sync = sync })
        sync()
        return { sync = sync }
    end

    function Group:buttonRow(items)
        local row = self:nextRow(ROW + 4)
        local n = #items
        local box = UI:Frame(row, { Size = UDim2.fromScale(1, 1) })
        local layout = listLayout(box, 4, true)
        layout.VerticalAlignment = Enum.VerticalAlignment.Center
        local out = {}
        for i, item in ipairs(items) do
            local b = UI:Button(box, {
                Name = "Btn_" .. tostring(item.label or i),
                Size = UDim2.new(1 / n, -((n - 1) * 4) / n, 0, ROW),
                LayoutOrder = i,
            }, item.primary and "Accent" or "Hover", item.getEnabled)
            corner(b, 9)
            local t = UI:Text(b, item.label or "", {
                Position = UDim2.fromOffset(4, 0), Size = UDim2.new(1, -8, 1, 0), TextWrapped = true,
                TextSize = 13,
                Font = FONT_MED,
                TextXAlignment = Enum.TextXAlignment.Center,
            }, item.primary and "AccentText" or "Text")
            UI:Connect(b.Activated, function()
                if item.getEnabled and not item.getEnabled() then return end
                local ok, err = pcall(item.onClick)
                if not ok then warn("click: " .. tostring(err)) end
            end)
            out[i] = { label = t, btn = b, item = item }
        end
        local function sync()
            for _, entry in ipairs(out) do
                local item = entry.item
                if item.getText then
                    local txt = item.getText()
                    if entry.label.Text ~= txt then entry.label.Text = txt end
                end
                if item.getEnabled then
                    local on = item.getEnabled() and true or false
                    local bg = on and item.primary and UI.Theme.Accent or UI.Theme.Hover
                    if entry.btn.BackgroundColor3 ~= bg then entry.btn.BackgroundColor3 = bg end
                    local fg = on and (item.primary and UI.Theme.AccentText or UI.Theme.Text) or UI.Theme.Muted
                    if entry.label.TextColor3 ~= fg then entry.label.TextColor3 = fg end
                end
            end
        end
        UI:RegisterControl({ sync = sync, tab = self.tab }, true)
        sync()
        return { sync = sync }
    end

    function Group:label(getText, opts)
        self.searchLabels=nil
        opts = opts or {}
        self.order = self.order + 1
        local row = UI:Frame(self.body, { Size = UDim2.new(1, 0, 0, 0), AutomaticSize = Enum.AutomaticSize.Y, LayoutOrder = self.order })
        local label = UI:Text(row, "", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            TextWrapped = true,
            TextTruncate = Enum.TextTruncate.None,
            TextSize = math.max(13, opts.size or 13),
            Font = opts.mono and Enum.Font.Code or FONT,
            TextYAlignment = Enum.TextYAlignment.Top,
        }, opts.muted and "Muted" or "Text")
        local function sync()
            local t = tostring(getText and getText() or "")
            if hiddenStatus(t) then t="" end
            if UI.legacyMenu and self.title=="Atalhos" then t="F1   Abrir ou ocultar o menu" end
            if UI.legacyMenu and t:find("F1 sempre abre o painel",1,true)==1 then t="" end
            row.Visible=t~=""
            if label.Text ~= t then label.Text = t end
        end
        UI:RegisterControl({ sync = sync, tab = self.tab }, true)
        sync()
        return { sync = sync, label = label }
    end

    function Group:legend(items)
        local row = self:nextRow(24 * #items)
        local layout = listLayout(row, 0)
        layout.VerticalAlignment = Enum.VerticalAlignment.Center
        for i, item in ipairs(items) do
            local cell = UI:Frame(row, { Size = UDim2.new(1, 0, 0, 24), LayoutOrder = i })
            local dot = UI:Frame(cell, { Position = UDim2.fromOffset(0, 7), Size = UDim2.fromOffset(6, 6), BackgroundTransparency = 0 })
            dot.BackgroundColor3 = item[1]
            corner(dot, 999)
            UI:Bind(make("UIStroke",{Thickness=1,Transparency=.3},dot),"Color","Muted")
            UI:Text(cell, item[2], { Position = UDim2.fromOffset(10, 0), Size = UDim2.new(1, -10, 1, 0), TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd }, "Muted")
        end
    end

    function Group:themes(keys, getTheme, setTheme)
        for i = 1, #keys, 2 do
            local items = {}
            for j = i, math.min(i + 1, #keys) do
                local key = keys[j]
                local title = key == "Carvao" and "Carvão" or key
                table.insert(items, {
                    label = title,
                    getText = function() return getTheme() == key and "✓ " .. title or title end,
                    onClick = function() setTheme(key) end,
                })
            end
            self:buttonRow(items)
        end
    end

    function Group:suggestions(getRows, getMeta)
        self.searchLabels=nil
        local names, details, pcts, dots = {}, {}, {}, {}
        for i = 1, 3 do
            local row = self:nextRow(20)
            local dot = UI:Frame(row, { Position = UDim2.fromOffset(0, 7), Size = UDim2.fromOffset(5, 5), BackgroundTransparency = 0 })
            corner(dot, 999)
            names[i] = UI:Text(row, "", { Position = UDim2.fromOffset(12, 0), Size = UDim2.fromOffset(54, 20), TextSize = 13, Font = FONT_MED, TextTruncate = Enum.TextTruncate.AtEnd }, "Text")
            details[i] = UI:Text(row, "", { Position = UDim2.fromOffset(70, 0), Size = UDim2.new(1, -108, 0, 20), TextSize = 13, TextTruncate = Enum.TextTruncate.AtEnd }, "Muted")
            pcts[i] = UI:Text(row, "", { AnchorPoint = Vector2.new(1, 0), Position = UDim2.new(1, 0, 0, 0), Size = UDim2.fromOffset(34, 20), TextSize = 13, Font = Enum.Font.Code, TextXAlignment = Enum.TextXAlignment.Right }, "Muted")
            dots[i] = dot
        end
        self.order = self.order + 1
        local meta = UI:Text(self.body, "", {
            Size = UDim2.new(1, 0, 0, 0),
            AutomaticSize = Enum.AutomaticSize.Y,
            TextWrapped = true,
            TextSize = 13,
            TextTruncate = Enum.TextTruncate.None,
            LayoutOrder = self.order,
        }, "Muted")
        local function sync()
            local rows, placeholder = getRows()
            rows = rows or {}
            for i = 1, 3 do
                local r = rows[i]
                if r then
                    names[i].Size = UDim2.fromOffset(54, 20)
                    dots[i].Visible = true
                    dots[i].BackgroundColor3 = i == 1 and UI.Theme.Accent
                        or UI.Theme.Accent:Lerp(UI.Theme.Muted, i == 2 and 0.45 or 0.7)
                    names[i].Text = r.name or ""
                    details[i].Text = r.detail or ""
                    pcts[i].Text = r.pct or ""
                    names[i].TextColor3 = UI.Theme.Text
                elseif i == 1 and #rows == 0 then
                    dots[i].Visible = false
                    names[i].Size = UDim2.new(1, -12, 0, 20)
                    names[i].Text = placeholder or "sem leitura"
                    names[i].TextColor3 = UI.Theme.Muted
                    details[i].Text = ""
                    pcts[i].Text = ""
                else
                    dots[i].Visible = false
                    names[i].Text = ""
                    details[i].Text = ""
                    pcts[i].Text = ""
                end
            end
            local m = tostring(getMeta and getMeta() or "")
            if meta.Text ~= m then meta.Text = m end
        end
        UI:RegisterControl({ sync = sync, tab = self.tab }, true)
        sync()
        return { sync = sync }
    end

    function Group:keybind(label, get, set, opts)
        -- Clientes antigos consultam CapturingKey antes de processar os atalhos.
        -- Assumimos somente o menu, sem consumir teclas de outros aplicativos.
        if sinuca and label=="Atalho adicional" then
            if not UI.legacyMenu then
                UI.legacyMenu=true
                UI.CapturingKey=true
                UI:Connect(UserInputService.InputBegan,function(input,processed)
                    if processed or UI.CancelCapture or input.KeyCode~=Enum.KeyCode.F1 or UserInputService:GetFocusedTextBox() then return end
                    UI:SetVisible(not UI.Visible)
                end)
            end
            return {sync=function() end}
        end
        opts = opts or {}
        local row = self:nextRow(ROW)
        UI:Text(row, label, { Size = UDim2.new(1, -118, 1, 0), TextSize = 14, TextTruncate = Enum.TextTruncate.AtEnd }, "Text")
        local chip = UI:Button(row, {
            AnchorPoint = Vector2.new(1, 0.5),
            Position = UDim2.new(1, 0, 0.5, 0),
            Size = UDim2.fromOffset(110, ROW - 2),
            BackgroundTransparency = 0,
        }, "Hover")
        corner(chip, 9)
        local stroke = UI:Stroke(chip)
        local chipText = UI:Text(chip, "", {
            Size = UDim2.fromScale(1, 1),
            TextSize = 13,
            Font = Enum.Font.Code,
            TextXAlignment = Enum.TextXAlignment.Center,
            TextTruncate = Enum.TextTruncate.AtEnd,
        }, "Text")

        local capturing = false
        local captureConn, focusConn = nil, nil
        local function stopCapture()
            capturing = false
            UI.CapturingKey = UI.legacyMenu==true
            UI.CancelCapture = nil
            if captureConn then
                UI:Disconnect(captureConn)
                captureConn = nil
            end
            if focusConn then
                UI:Disconnect(focusConn)
                focusConn = nil
            end
            stroke.Color = UI.Theme.Stroke
            chipText.TextColor3 = UI.Theme.Text
        end
        local function sync()
            if capturing then return end
            local k = get()
            local t = (k and k ~= "") and tostring(k) or "—"
            if chipText.Text ~= t then chipText.Text = t end
        end
        local function reject(name)
            UI:Notify("Tecla reservada", name .. " já está em uso", "warn")
            stopCapture()
            sync()
        end
        UI:Connect(chip.Activated, function()
            if capturing then
                stopCapture()
                sync()
                return
            end
            if UI.CancelCapture then UI.CancelCapture() end
            capturing = true
            UI.CapturingKey = true
            UI.CancelCapture = function()
                stopCapture()
                sync()
            end
            chipText.Text = "Pressione..."
            stroke.Color = UI.Theme.Accent
            chipText.TextColor3 = UI.Theme.Accent
            captureConn = UI:Connect(UserInputService.InputBegan, function(input)
                local chosen
                if input.UserInputType == Enum.UserInputType.MouseButton1
                    or input.UserInputType == Enum.UserInputType.MouseButton2
                    or input.UserInputType == Enum.UserInputType.Touch then
                    local p = input.Position
                    local ap, as = chip.AbsolutePosition, chip.AbsoluteSize
                    local inside = p.X >= ap.X and p.X <= ap.X + as.X and p.Y >= ap.Y and p.Y <= ap.Y + as.Y
                    if not inside then
                        stopCapture()
                        sync()
                        return
                    end
                    if not opts.allowMouse then return end
                    chosen=input.UserInputType.Name
                elseif input.KeyCode ~= Enum.KeyCode.Unknown then
                    local name = input.KeyCode.Name
                    if input.KeyCode == Enum.KeyCode.Backspace then
                        chosen=""
                    elseif input.KeyCode == Enum.KeyCode.Escape then
                        stopCapture()
                        sync()
                        return
                    elseif name ~= get() and ((opts.reserved and opts.reserved[name]) or (opts.blocked and opts.blocked[name])) then
                        reject(name)
                        return
                    else
                        chosen=name
                    end
                else
                    return
                end
                stopCapture()
                invoke(set,chosen)
                UI:Refresh()
            end)
            focusConn = UI:Connect(UserInputService.WindowFocusReleased, function()
                stopCapture()
                sync()
            end)
        end)
        UI:RegisterControl({ sync = sync })
        sync()
        return { sync = sync }
    end

    local gui = make("ScreenGui", {
        Name = config.name or "PapoiUI", ResetOnSpawn = false,
        DisplayOrder = config.order or 40, ZIndexBehavior = Enum.ZIndexBehavior.Sibling,
    }, config.parent or game:GetService("Players").LocalPlayer:WaitForChild("PlayerGui"))
    pcall(function() gui.ScreenInsets=Enum.ScreenInsets.CoreUISafeInsets end)
    UI.Gui, UI.GuiParent = gui, gui.Parent
    local safe = UI:Frame(gui, {Size = UDim2.fromScale(1,1)})
    local root = UI:Frame(safe, {Name="Window", Active=true, ClipsDescendants=true}, "Background")
    corner(root,18)
    UI:Stroke(root)
    local scale = make("UIScale",{Scale=1},root)
    UI.Root, UI.ScaleObj = root, scale
    local size = UDim2.fromOffset
    local pos = UDim2.new
    local center = Enum.TextXAlignment.Center
    local function text(parent, value, x, y, width, h, fontSize, token, bold)
        return UI:Text(parent, value, {
            Position=size(x,y), Size=width and size(width,h) or pos(1,-x-12,0,h),
            Font=bold and FONT_BOLD or FONT, TextSize=fontSize,
            TextTruncate=Enum.TextTruncate.AtEnd,
        },token)
    end
    -- A mesma marca acompanha a janela e o botão de retorno.
    local function mascot(parent)
        if config.mascotImage then
            return make("ImageLabel",{Name="Mascot",Image=config.mascotImage,
                BackgroundTransparency=1,ScaleType=Enum.ScaleType.Fit},parent)
        end
        local logo=UI:Frame(parent,{Name="Mascot"})
        local ink,lime,white=C(46,47,105),C(255,255,133),C(255,255,255)
        -- Coordenadas da cabeça na referência, sem corpo ou fundo.
        local function part(x,y,w,h,r,color,angle)
            local f=make("Frame",{
                BorderSizePixel=0,BackgroundColor3=color,Rotation=angle or 0,
                Position=UDim2.fromScale((x-348)/556,(y-162)/556),
                Size=UDim2.fromScale(w/556,h/556),
            },logo)
            make("UICorner",{CornerRadius=UDim.new(r,0)},f)
        end
        local function arc(x,y,x2,y2)
            local dx,dy=x2-x,y2-y
            local length=math.sqrt(dx*dx+dy*dy)+38
            part((x+x2-length)/2,(y+y2)/2-19,length,38,.5,ink,math.deg(math.atan2(dy,dx)))
        end
        arc(581,284,588,246)
        arc(588,246,608,211)
        arc(608,211,638,191)
        arc(651,285,671,252)
        arc(671,252,697,232)
        arc(697,232,728,222)
        part(365,271,523,427,.5,ink)
        part(365,465,523,236,.29,ink)
        part(397,303,459,360,.5,lime)
        part(397,485,459,184,.2,lime)
        part(349,465,554,84,.33,ink)
        part(472,361,307,307,.5,ink)
        part(504,396,243,237,.5,white)
        part(587,452,124,124,.5,ink)
        part(651,476,36,36,.5,white)
        return logo
    end

    local function line(parent,x,y,w,h,angle,token)
        local f=UI:Frame(parent,{Position=size(x,y),Size=size(w,h),Rotation=angle},token)
        corner(f,3)
        return f
    end
    local function icon(parent,kind)
        local box=UI:Frame(parent,{Position=pos(0,12,.5,-10),Size=size(20,20)})
        local function stroke(x,y,w,r) line(box,x,y,w,2,r,"Text") end
        local function ring(x,y,d)
            local circle=UI:Frame(box,{Position=size(x,y),Size=size(d,d)})
            corner(circle,d)
            UI:Bind(make("UIStroke",{Thickness=1.6},circle),"Color","Text")
        end
        if kind=="home" then
            stroke(0,5,12,-39) stroke(8,5,12,39)
            stroke(0,12,10,90) stroke(10,12,10,90) stroke(5,17,10,0)
        elseif kind=="aim" then
            ring(3,3,14) ring(8,8,4)
            stroke(7,0,6,90) stroke(7,18,6,90)
        elseif kind=="balls" then
            ring(6,1,8) ring(1,10,8) ring(11,10,8)
        elseif kind=="settings" then
            for i=0,2 do
                stroke(1,3+6*i,18,0)
                line(box,i==1 and 12 or 4,1+6*i,4,6,0,"Text")
            end
        elseif kind=="play" then
            stroke(0,9,19,-45) ring(12,11,7)
        else
            for i=0,2 do stroke(2,3+6*i,16,0) end
        end
        return box
    end
    local header=UI:Frame(root,{Name="Header",Active=true,Size=pos(1,0,0,60)})
    local logo=mascot(header)
    local brand=text(header,config.title or "papoi.lol",55,0,126,60,20,"Text",true)
    local status=UI:Frame(header,{Position=size(202,0),Size=pos(1,-260,1,0)})
    UI.statusDot=line(status,0,27,7,7,0,"Online")
    UI.statusText=text(status,config.status or "",15,0,nil,60,14,"Muted")
    UI:Connect(UI.statusText:GetPropertyChangedSignal("Text"),function()
        status.Visible=not UI.Compact and UI.statusText.Text~="" and not hiddenStatus(UI.statusText.Text)
    end)
    local close=UI:Button(root,{Name="Minimizar",Position=pos(1,-52,0,7),Size=size(44,44)})
    line(close,14,21,16,2,0,"Text")
    local restore=UI:Button(safe,{Name="Restaurar",Position=pos(1,-122,0,8),Size=size(114,46),Visible=false},"Panel")
    corner(restore,23)
    UI:Stroke(restore)

    text(restore,config.title or "papoi.lol",40,0,nil,46,15,"Text",true)
    UI.Restore=restore
    local side=UI:Frame(root,{Name="Menu"})
    local nav=make("ScrollingFrame",{Name="Abas",BackgroundTransparency=1,BorderSizePixel=0,CanvasSize=pos(),
        ScrollBarThickness=0,ClipsDescendants=true},side)
    local navLayout=listLayout(nav,4)
    local content=UI:Frame(root,{Name="Conteúdo",ClipsDescendants=true},"Sidebar")
    corner(content,14)
    UI:Stroke(content)
    local searchWrap=UI:Frame(side,{Name="Busca"},"Panel")
    corner(searchWrap,11)
    local lens=UI:Frame(searchWrap,{Position=size(13,14),Size=size(11,11)})
    corner(lens,10)
    UI:Bind(make("UIStroke",{Thickness=1.5},lens),"Color","Muted")
    line(searchWrap,21,25,7,2,45,"Muted")
    local search=make("TextBox",{PlaceholderText="Buscar na aba",ClearTextOnFocus=false,
        Text="",Font=FONT,TextSize=14,TextXAlignment=Enum.TextXAlignment.Left,BackgroundTransparency=1,
        Position=size(34,0),Size=pos(1,-40,1,0),ClipsDescendants=true},searchWrap)
    UI:Bind(search,"TextColor3","Text")
    UI:Bind(search,"PlaceholderColor3","Muted")
    local clear=UI:Button(searchWrap,{Position=pos(1,-44,0,0),Size=size(44,44),Visible=false})
    text(clear,"×",0,0,44,44,20,"Muted").TextXAlignment=center
    local empty=text(content,"Nada encontrado nesta aba",0,18,nil,42,15,"Muted")
    empty.TextXAlignment=center
    empty.Visible=false
    local Tab={}
    Tab.__index=Tab
    local tabs={}
    UI.tabs=tabs
    local width,height,zoom=0,0,1
    local compact,single=false,false
    local xy=config.position
    local accents={{"á","a"},{"à","a"},{"ã","a"},{"â","a"},{"é","e"},{"ê","e"},{"í","i"},{"ó","o"},{"ô","o"},{"õ","o"},{"ú","u"},{"ç","c"}}
    local function normalize(s)
        local a=string.lower(s)
        if not a:find("[\128-\255]") then return a end
        a=a:gsub("Á","a"):gsub("À","a"):gsub("Ã","a"):gsub("Â","a"):gsub("É","e"):gsub("Ê","e")
            :gsub("Í","i"):gsub("Ó","o"):gsub("Ô","o"):gsub("Õ","o"):gsub("Ú","u"):gsub("Ç","c")
        for _,pair in ipairs(accents) do
            a=string.gsub(a,pair[1],pair[2])
        end
        return a
    end
    local function filter()
        cancelHold()
        local tab=UI.ActiveTab
        if not tab then return end
        local query=normalize(search.Text):match("^%s*(.-)%s*$")
        clear.Visible=query~=""
        search.Size=pos(1,clear.Visible and -78 or -40,1,0)
        local found=false
        for _,g in ipairs(tab.groups) do
            local match=query=="" or string.find(normalize(g.title),query,1,true)~=nil
            if not match then
                if not g.searchLabels then
                    g.searchLabels={}
                    for _,v in ipairs(g.view:GetDescendants()) do
                        if v:IsA("TextLabel") then table.insert(g.searchLabels,v) end
                    end
                end
                for _,v in ipairs(g.searchLabels) do
                    if v.Parent and string.find(normalize(v.Text),query,1,true) then
                        match=true
                        break
                    end
                end
            end
            g.view.Visible=match
            found=found or match
        end
        empty.Visible=not found and query~=""
        tab.page.CanvasPosition=Vector2.new(0,0)
    end
    UI:Connect(search:GetPropertyChangedSignal("Text"),filter)
    UI:Connect(clear.Activated,function() search.Text="" end)
    local function arrange(tab)
        tab.icon.Visible=not compact
        tab.btn.Size=compact and size(math.max(52,math.floor((width-24-4*(#tabs-1))/#tabs)),44) or pos(1,0,0,46)
        tab.caption.TextSize=compact and width<340 and 13 or 14
        tab.caption.Position=size(compact and 0 or 42,0)
        tab.caption.Size=pos(1,compact and 0 or -48,1,0)
        tab.caption.TextXAlignment=compact and center or Enum.TextXAlignment.Left
        -- Margens, barra e vão são descontados uma única vez em unidades locais.
        local inset=width<316 and 6 or 12
        tab.left.Position=size(inset,0)
        local available=width-(compact and 16 or 196)-2*inset-4
        local columnWidth=single and available or math.floor((available-12)/2)
        tab.left.Size=size(columnWidth,0)
        tab.right.Position=size(inset+columnWidth+12,0)
        tab.right.Size=size(columnWidth,0)
        tab.right.Visible=not single
        for _,g in ipairs(tab.groups) do
            if g.resize then g.resize(columnWidth-26) end
            local dest=single and tab.left or g.column
            if g.view.Parent~=dest then g.view.Parent=dest end
        end
    end
    local function reposition(x,y)
        cancelTween(root)
        local vp=safe.AbsoluteSize
        local px=math.clamp(x,0,math.max(0,vp.X-width*zoom))
        local py=math.clamp(y,0,math.max(0,vp.Y-height*zoom))
        root.Position=size(px,py)
        return {x=px,y=py}
    end
    local function place()
        cancelTween(root)
        local vp=safe.AbsoluteSize
        local dx,dy=vp.X-width*zoom,vp.Y-height*zoom
        if xy then reposition(xy.x,xy.y)
        elseif config.align=="right" then reposition(dx-8,math.min(48,dy/2))
        else reposition(dx/2,dy/2) end
    end
    function UI:Fit()
        local vp=safe.AbsoluteSize
        if self.Destroyed or vp.X<32 or vp.Y<32 then return end
        trimToasts(vp.Y)
        local _,w,h,z,mobile,one=Papoi.layout(vp.X,vp.Y,config.scale)
        local changed=compact~=mobile or single~=one
        width,height,zoom,compact,single=w,h,z,mobile,one
        self.Compact,self.Single=compact,single
        scale.Scale=zoom
        root.Size=size(width,height)
        local rail=compact and 0 or 186
        side.Position=compact and size(12,56) or size(12,64)
        side.Size=compact and pos(1,-24,0,46) or pos(0,162,1,-76)
        searchWrap.Parent=compact and header or side
        searchWrap.Position=compact and size(125,7) or size(0,0)
        searchWrap.Size=compact and pos(1,-177,0,44) or pos(1,0,0,44)
        search.PlaceholderText=compact and "Buscar" or "Buscar na aba"
        brand.Size=size(compact and 70 or 126,60)
        status.Visible=not compact and UI.statusText.Text~="" and not hiddenStatus(UI.statusText.Text)
        nav.Position=size(0,compact and 0 or 56)
        nav.Size=pos(1,0,1,compact and 0 or -56)
        navLayout.FillDirection=compact and Enum.FillDirection.Horizontal or Enum.FillDirection.Vertical
        nav.AutomaticCanvasSize=compact and Enum.AutomaticSize.X or Enum.AutomaticSize.Y
        nav.ScrollingDirection=compact and Enum.ScrollingDirection.X or Enum.ScrollingDirection.Y
        if changed then nav.CanvasPosition=Vector2.new() end
        local top=compact and 106 or 64
        content.Position=size(compact and 8 or rail,top)
        content.Size=pos(1,compact and -16 or -rail-10,1,-top-10)
        for _,tab in ipairs(tabs) do arrange(tab) end
        if changed and self.ActiveTab then
            local stride=compact and (self.ActiveTab.btn.Size.X.Offset+4) or 50
            local edge=self.ActiveTab.index*stride
            nav.CanvasPosition=compact and Vector2.new(math.max(0,edge-width+24),0) or Vector2.new(0,math.max(0,edge-height+132))
        end
        place()
    end
    function UI:SetScale(value)
        config.scale=math.clamp(value,.7,1.4)
        self:Fit()
    end
    function UI:Move(x,y)
        xy=reposition(x,y)
        if config.onMove then invoke(config.onMove,xy) end
    end
    function UI:Align(mode)
        config.align=mode
        xy=nil
        place()
        if config.onMove then invoke(config.onMove,nil,mode) end
    end
    function UI:SetReducedMotion(value)
        self.ReducedMotion=value==true
    end
    function UI:SetVisible(show)
        if self.Destroyed then return end
        if not show then
            cancelHold()
            if drag and xy and config.onMove then invoke(config.onMove,xy) end
            drag=nil
        end
        self.Visible=show
        self.epoch=(self.epoch or 0)+1
        local id=self.epoch
        logo.Parent=show and header or restore
        logo.Size=show and size(30,30) or size(24,24)
        logo.Position=show and size(16,15) or size(10,11)
        restore.Visible=not show
        trimToasts(safe.AbsoluteSize.Y)
        if self.ActiveTab and self.ActiveTab.monitor then self.ActiveTab.monitor(show) end
        if not show and self.releaseSlider then self.releaseSlider() end
        if self.CancelCapture then self.CancelCapture() end
        if not show then search:ReleaseFocus() end
        invoke(config.onVisible,show)
        if self.Destroyed or self.epoch~=id then return end
        if show then
            root.Visible=true
            place()
            local target=root.Position
            root.Position=size(target.X.Offset,target.Y.Offset+12)
            anim(root,{Position=target},T_ENTER)
        else
            local p=root.Position
            anim(root,{Position=size(p.X.Offset,p.Y.Offset+14)},T_FAST)
            task.delay(self.ReducedMotion and 0 or .13,function()
                if self.epoch==id and not self.Destroyed then root.Visible=false end
            end)
        end
    end
    UI:Connect(close.Activated,function() UI:SetVisible(false) end)
    UI:Connect(restore.Activated,function() UI:SetVisible(true) end)
    UI:Connect(header.InputBegan,function(input)
        if drag or UI.releaseSlider or UI.stopHold or not UI.Visible then return end
        if input.UserInputType~=Enum.UserInputType.MouseButton1 and input.UserInputType~=Enum.UserInputType.Touch then return end
        if compact and input.Position.X>=searchWrap.AbsolutePosition.X then return end
        cancelTween(root)
        drag={event=input,from=input.Position,origin=root.Position}
    end)
    UI:Connect(UserInputService.InputChanged,function(input)
        if UI.dragSlider then UI.dragSlider(input) end
        if not drag or not UI.Visible then return end
        if input~=drag.event and not (input.UserInputType==Enum.UserInputType.MouseMovement and drag.event.UserInputType==Enum.UserInputType.MouseButton1) then return end
        local delta=input.Position-drag.from
        xy=reposition(drag.origin.X.Offset+delta.X,drag.origin.Y.Offset+delta.Y)
    end)
    local function drop()
        cancelHold()
        if UI.releaseSlider then UI.releaseSlider() end
        if drag and xy and config.onMove then invoke(config.onMove,xy) end
        drag=nil
    end
    UI:Connect(UserInputService.InputEnded,function(input)
        if input==UI.holdInput then cancelHold() end
        if UI.endSlider then UI.endSlider(input) end
        if drag and input==drag.event then drop() end
    end)
    UI:Connect(UserInputService.WindowFocusReleased,drop)
    UI:Connect(safe:GetPropertyChangedSignal("AbsoluteSize"),function()
        cancelTween(root)
        drop()
        UI:Fit()
    end)
    function Tab:select()
        if UI.Destroyed then return end
        if UI.CancelCapture then UI.CancelCapture() end
        if UI.ActiveTab==self then return end
        cancelHold()
        local previous=UI.ActiveTab
        if UI.releaseSlider then UI.releaseSlider() end
        if previous then
            previous.page.Visible=false
            if previous.monitor then previous.monitor(false) end
        end
        UI.ActiveTab=self
        if self.monitor then self.monitor(UI.Visible) end
        local stride=compact and (self.btn.Size.X.Offset+4) or 50
        local offset=(self.index-1)*stride
        nav.CanvasPosition=compact and Vector2.new(math.max(0,offset+stride-width+24),0) or Vector2.new(0,math.max(0,offset+stride-height+132))
        search.Text=""
        empty.Visible=false
        for _,t in ipairs(tabs) do
            local active=t==self
            anim(t.btn,{BackgroundTransparency=active and 0 or 1},T_SOFT)
            anim(t.caption,{TextColor3=active and UI.Theme.Text or UI.Theme.Muted},T_SOFT)
            t.caption.Font=active and FONT_BOLD or FONT
            t.mark.Visible=active
        end
        for _,g in ipairs(self.groups) do g.view.Visible=true end
        self.page.Visible=true
        self.page.Position=size(previous and previous.index>self.index and -14 or 14,0)
        anim(self.page,{Position=size(0,0)},T_ENTER)
        if not config.onTab or not invoke(config.onTab,self) then UI:Refresh(true) end
    end
    function Tab:group(title,sideName)
        local index=#self.groups+1
        local right=sideName=="right" or (not sideName and index%2==0)
        local col=right and self.right or self.left
        local card=UI:Frame(single and self.left or col,{
            Name=title,LayoutOrder=index,AutomaticSize=Enum.AutomaticSize.Y,Size=pos(1,0,0,0)
        },"Panel")
        corner(card,12)
        pad(card,0,11)
        local inner=UI:Frame(card,{Position=size(13,0),Size=pos(1,-26,0,0),AutomaticSize=Enum.AutomaticSize.Y})
        listLayout(inner,5)
        local heading=text(inner,title,0,0,nil,24,16,"Text",true)
        heading.LayoutOrder=1
        local body=UI:Frame(inner,{Name="Body",LayoutOrder=2,Size=pos(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y})
        listLayout(body,5)
        local g=setmetatable({title=title,column=col,body=body,view=card,order=0,tab=self},Group)
        table.insert(self.groups,g)
        return g
    end
    function UI:Tab(title,symbol)
        local btn=self:Button(nav,{Name=title,LayoutOrder=#tabs+1,BackgroundTransparency=1})
        self:Bind(btn,"BackgroundColor3","Hover")
        corner(btn,11)
        local mark=self:Frame(btn,{Position=pos(.5,-9,1,-4),Size=size(18,2),Visible=false},"Accent")
        corner(mark,2)
        local caption=text(btn,title,42,0,nil,44,14,"Muted")
        local page=make("ScrollingFrame",{
            BackgroundTransparency=1,BorderSizePixel=0,Name=title,Visible=false,Size=UDim2.fromScale(1,1),
            ScrollBarThickness=4,CanvasSize=pos(),AutomaticCanvasSize=Enum.AutomaticSize.Y,
            VerticalScrollBarInset=Enum.ScrollBarInset.Always,ScrollingDirection=Enum.ScrollingDirection.Y,
        },content)
        self:Bind(page,"ScrollBarImageColor3","Muted")
        pad(page,0,12)
        local function column()
            local frame=self:Frame(page,{Size=size(0,0),Position=size(12,0),AutomaticSize=Enum.AutomaticSize.Y})
            listLayout(frame,12)
            return frame
        end
        local tab=setmetatable({index=#tabs+1,title=title,btn=btn,caption=caption,mark=mark,
            icon=icon(btn,symbol),page=page,groups={},left=column(),right=column()},Tab)
        table.insert(tabs,tab)
        for _,t in ipairs(tabs) do arrange(t) end
        self:Connect(btn.Activated,function() tab:select() end)
        self:Connect(btn.MouseEnter,function() if self.ActiveTab~=tab then anim(btn,{BackgroundTransparency=.52}) end end)
        self:Connect(btn.MouseLeave,function() if self.ActiveTab~=tab then anim(btn,{BackgroundTransparency=1}) end end)
        if not self.ActiveTab then tab:select() end
        return tab
    end
    -- Duas amostras por segundo. Os mesmos segmentos são reutilizados a cada leitura.
    function Tab:performance()
        if self.performanceAdded then return end
        self.performanceAdded=true
        local player=game:GetService("Players").LocalPlayer
        local service=game:GetService("RunService")
        local ok,render=pcall(function() return service.PreRender end)
        if not ok or not render then render=service.RenderStepped end
        local count,interval=30,0.5
        local linear=TweenInfo.new(interval,Enum.EasingStyle.Linear)
        local function series(title,isPing)
            local group=self:group(title)
            local token=isPing and "Text" or "Accent"
            local unit=isPing and " ms" or " FPS"
            local row=group:nextRow(86)
            local value=text(row,"—"..unit,0,0,108,30,22,"Text",true)
            value.Name=isPing and "PingValue" or "FPSValue"
            local summary=text(row,"",116,0,nil,30,12,"Muted")
            summary.Size=pos(1,-116,0,30)
            summary.TextXAlignment=Enum.TextXAlignment.Right
            local plot=UI:Frame(row,{Position=size(0,34),Size=pos(1,0,0,52),ClipsDescendants=true})
            group.resize=function(innerWidth)
                local narrow=innerWidth<260
                value.Size=size(narrow and innerWidth or 108,30)
                summary.Position=size(narrow and 0 or 116,narrow and 29 or 0)
                summary.Size=pos(1,narrow and 0 or -116,0,narrow and 18 or 30)
                summary.TextXAlignment=narrow and Enum.TextXAlignment.Left or Enum.TextXAlignment.Right
                plot.Position=size(0,narrow and 50 or 34)
                row.Size=pos(1,0,0,narrow and 102 or 86)
            end
            group.resize(math.max(0,self.left.Size.X.Offset-26))
            local strip=UI:Frame(plot,{Size=UDim2.fromScale(1,1)})
            local segments,bars,history={},{},{}
            local previous,previousWidth
            local fade=NumberSequence.new(0,1)
            local function addSegment(j)
                local bar=UI:Frame(strip,{Visible=false,AnchorPoint=Vector2.new(.5,1),BackgroundTransparency=.78},token)
                make("UIGradient",{Rotation=90,Transparency=fade},bar)
                bars[j]=bar
                segments[j]=UI:Frame(strip,{Visible=false,AnchorPoint=Vector2.new(.5,.5)},token)
            end
            return function(n)
                if not n or n<=0 then
                    value.Text="—"..unit
                    summary.Text=""
                    previous=nil
                    table.clear(history)
                    strip.Visible=false
                    return
                end
                table.insert(history,n)
                if #history>count+2 then table.remove(history,1) end
                local lo,hi,sum=n,n,0
                local first=math.max(1,#history-count)
                for i=first,#history do
                    local x=history[i]
                    lo,hi,sum=math.min(lo,x),math.max(hi,x),sum+x
                end
                value.Text=tostring(n)..unit
                summary.Text=string.format("Méd. %d · %s %d",math.round(sum/(#history-first+1)),isPing and "Máx." or "Mín.",isPing and hi or lo)
                local w=plot.AbsoluteSize.X/math.max(scale.Scale,.01)
                if #history==count+2 and #segments==count+1 and history[1]==n and lo==hi and previous==n and previousWidth==w then return end
                previous,previousWidth=lo==hi and n or nil,w
                local span=math.max(hi-lo,isPing and 24 or 14)
                local function y(x) return 25+((lo+hi)*.5-math.clamp(x,lo,hi))*38/span end
                local step=w/count
                strip.Visible=true
                local needed=#history-1
                if needed>#segments then addSegment(needed) end
                for j,seg in ipairs(segments) do
                    local i=#history-j
                    local bar=bars[j]
                    seg.Visible=i>0
                    bar.Visible=i>0
                    if i>0 then
                        local a,b=y(history[i]),y(history[i+1])
                        local mid=(a+b)*.5
                        local x=1-(j-.5)/count
                        seg.Position=pos(x,0,0,mid)
                        seg.Size=size(math.sqrt(step*step+(b-a)^2)+1,2)
                        seg.Rotation=math.deg(math.atan2(b-a,step))
                        bar.Position=pos(x,0,1,0)
                        bar.Size=pos(1/count,-1,0,52-mid)
                    end
                end
                cancelTween(strip)
                strip.Position=pos(UI.ReducedMotion and 0 or 1/count,0,0,0)
                if not UI.ReducedMotion then anim(strip,{Position=size(0,0)},linear) end
            end
        end
        local fps,ping=series("Taxa de quadros",false),series("Ping",true)
        local elapsed,frames=0,0
        local connection
        local pausedAt
        local function sample(dt)
            if dt>2 then
                elapsed,frames=0,0
                fps(nil)
                ping(nil)
                return
            end
            elapsed+=dt
            frames+=1
            if elapsed<interval then return end
            fps(math.round(frames/elapsed))
            local ok,seconds=pcall(function() return player:GetNetworkPing() end)
            ping(ok and type(seconds)=="number" and math.round(seconds*1000) or nil)
            elapsed,frames=0,0
        end
        self.monitor=function(on)
            if on and not connection then
                if pausedAt and os.clock()-pausedAt>=interval then
                    fps(nil)
                    ping(nil)
                end
                pausedAt=nil
                connection=UI:Connect(render,sample)
            elseif not on and connection then
                pausedAt=os.clock()
                UI:Disconnect(connection)
                connection=nil
                elapsed,frames=0,0
            end
        end
        self.monitor(UI.Visible and UI.ActiveTab==self)
    end

    function Group:profile(name,subtitle,userId)
        local row=self:nextRow(66)
        local avatar=make("ImageLabel",{
            Image="rbxthumb://type=AvatarHeadShot&id="..tostring(userId).."&w=150&h=150",
            Size=size(54,54),Position=size(0,6),BorderSizePixel=0,
        },row)
        UI:Bind(avatar,"BackgroundColor3","Hover")
        corner(avatar,27)
        UI:Stroke(avatar)
        text(row,name,66,9,nil,25,18,"Text",true)
        text(row,subtitle,66,34,nil,21,14,"Muted")
    end
    function Group:metric(label,get)
        local row=self:nextRow(40)
        text(row,label,0,0,nil,40,14,"Muted").Size=pos(.6,0,1,0)
        local field=text(row,"",0,0,nil,40,19,"Text",true)
        field.Size=pos(.4,0,1,0)
        field.Position=pos(.6,0,0,0)
        field.TextXAlignment=Enum.TextXAlignment.Right
        local function update()
            local value=tostring(get())
            if field.Text~=value then field.Text=value end
        end
        UI:RegisterControl({sync=update,tab=self.tab},true)
        update()
    end
    function UI:Refresh(dynamic)
        for _,rec in ipairs(dynamic and self.Dynamic or self.Controls) do
            if dynamic and rec.tab and rec.tab~=self.ActiveTab then continue end
            local ok,err=pcall(rec.sync)
            if not ok then warn(err) end
        end
    end
    function UI:SetTheme(name)
        if self.Destroyed then return false end
        if not THEMES[name] then return false end
        if name==self.ThemeName then return true end
        self.ThemeName=name
        self.Theme=table.clone(THEMES[name])
        self:ApplyTheme()
        if self.Visible then place() end
        for _,tab in ipairs(tabs) do
            tab.btn.BackgroundTransparency=tab==self.ActiveTab and 0 or 1
            tab.caption.TextColor3=tab==self.ActiveTab and self.Theme.Text or self.Theme.Muted
        end
        invoke(config.onTheme,name)
        self:Refresh()
        self:LayoutToasts()
        return true
    end
    UI:Connect(gui.Destroying,function() if not UI.Destroyed then UI:Destroy(true) end end)
    UI:Fit()
    root.Visible=false
    UI:SetVisible(config.visible~=false)
    return UI

end

return Papoi
