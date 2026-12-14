-- TrustHub | client dashboard
local Tween = game:GetService("TweenService")
local Input = game:GetService("UserInputService")
local UI = {}
local rgb, size, pos = Color3.fromRGB, UDim2.new, UDim2.fromOffset
local ink, dim, edge = rgb(248,250,252), rgb(164,170,193), rgb(54,58,74)
local bg, rail, tile = rgb(16,17,22), rgb(23,25,32), rgb(29,32,41)
local colors = {rgb(139,92,246),rgb(16,170,154),rgb(64,134,245),rgb(220,84,134)}
local tabs = {
    {"Aimbot","◎"}, {"Murderer","◇"}, {"Fling","↗"}, {"Visuals","◉"},
    {"Movement","»"}, {"Animation","♫"}, {"Settings","⚙"}
}

local function make(class,parent,props,radius)
    local obj = Instance.new(class)
    for k,v in pairs(props) do obj[k] = v end
    if radius then
        make("UICorner",obj,{CornerRadius=UDim.new(0,radius)})
    end
    obj.Parent = parent
    return obj
end

local function box(parent,p,s,c,r,class)
    return make(class or "Frame",parent,{
        Position=p, Size=s, BorderSizePixel=0, BackgroundColor3=c
    },r)
end

local function label(parent,str,p,s,fontSize,color,bold)
    return make("TextLabel",parent,{
        Text=str,Position=p,Size=s,TextSize=fontSize,TextColor3=color,
        BackgroundTransparency=1,TextXAlignment=Enum.TextXAlignment.Left,
        TextTruncate=Enum.TextTruncate.AtEnd,
        Font=bold and Enum.Font.GothamBold or Enum.Font.GothamMedium
    })
end

function UI:init(features,catalog)
    local playerGui = game.Players.LocalPlayer:WaitForChild("PlayerGui")
    local old = playerGui:FindFirstChild("TrustHubUI")
    if old then old:Destroy() end
    local screen = make("ScreenGui",playerGui,{
        Name="TrustHubUI",ResetOnSpawn=false,DisplayOrder=30,
        ZIndexBehavior=Enum.ZIndexBehavior.Sibling
    })
    self.ScreenGui = screen
    local shutdown = {}
    local links, paints, surfaces, cards, nav = {}, {}, {}, {}, {}
    local accent, motion, opacity, zoom = colors[1], true, 8, 100
    local current, opened, dead = "Visuals", true, false
    local function connect(signal,fn)
        table.insert(links,signal:Connect(fn))
    end
    local function clean()
        if dead then return end
        dead = true
        for _,link in ipairs(links) do link:Disconnect() end
        for _,stop in ipairs(shutdown) do stop() end
        table.clear(shutdown)
        table.clear(links)
        table.clear(paints)
    end
    function self:destroy()
        if dead then return end
        clean()
        screen:Destroy()
    end
    connect(screen.Destroying,clean)

    local function animate(obj,props,duration)
        if dead then return end
        local t = Tween:Create(obj,TweenInfo.new(motion and (duration or .14) or 0,
            Enum.EasingStyle.Quart,Enum.EasingDirection.Out),props)
        t:Play()
        return t
    end
    local function bind(fn)
        table.insert(paints,fn)
        fn()
    end
    local function repaint()
        for _,fn in ipairs(paints) do fn() end
    end
    local function glass(obj)
        table.insert(surfaces,obj)
        obj.BackgroundTransparency = opacity/100
        return obj
    end
    local function button(parent,str,p,s,fn,selected)
        local b = box(parent,p,s,edge,9,"TextButton")
        b.Text,b.TextSize,b.TextColor3,b.Font = str,13,ink,Enum.Font.GothamBold
        b.AutoButtonColor = false
        local hover = false
        local function paint()
            local base = selected and selected() and accent or edge
            animate(b,{BackgroundColor3=hover and base:Lerp(rgb(167,139,250),.55) or base})
        end
        bind(paint)
        b.MouseEnter:Connect(function() hover=true paint() end)
        b.MouseLeave:Connect(function() hover=false paint() end)
        b.Activated:Connect(fn)
        return b
    end

    local root = box(screen,pos(0,0),size(1,0,1,0),bg)
    root.BackgroundTransparency=1
    local host = box(root,size(.5,0,.5,0),pos(806,528),bg)
    host.AnchorPoint=Vector2.new(.5,.5)
    host.BackgroundTransparency=1
    local scale = make("UIScale",host,{Scale=1})
    local main = box(host,pos(0,0),size(1,0,1,0),bg,20,"CanvasGroup")
    main.GroupTransparency=1
    for i=1,3 do
        local shadow=box(host,pos(-i*3,2),size(1,i*6,1,i*4),Color3.new(),20+i*2)
        shadow.BackgroundTransparency=1
        shadow.Name="Shadow"
        shadow.ZIndex=1
    end
    main.ZIndex=2
    glass(main)
    make("UIStroke",main,{Color=edge,Transparency=.3})
    local side=glass(box(main,pos(0,0),pos(202,528),rail))
    box(main,pos(201,0),pos(1,528),edge)
    local stripe=box(side,pos(19,25),pos(5,24),accent,3)
    bind(function() stripe.BackgroundColor3=accent end)
    label(side,"TRUSTHUB",pos(33,23),pos(161,28),21,ink,true)
    label(side,"Premium Roblox Utility",pos(20,54),pos(178,20),12,dim)
    label(side,"WORKSPACE",pos(20,99),pos(170,18),10,dim,true)
    label(side,"F4   /   Toggle menu",pos(22,477),pos(170,25),12,dim)
    local drag=box(main,pos(0,0),pos(730,78),bg)
    drag.BackgroundTransparency=1
    drag.Active=true
    local title=label(drag,current,pos(230,18),pos(225,37),25,ink,true)
    local count=label(drag,"",pos(231,55),pos(225,19),12,dim)
    local search=box(main,pos(459,24),pos(258,40),tile,12,"TextBox")
    search.Text,search.PlaceholderText="","Search all features..."
    search.TextColor3,search.PlaceholderColor3=ink,dim
    search.TextSize,search.Font,search.ClearTextOnFocus=14,Enum.Font.GothamMedium,false
    search.TextXAlignment=Enum.TextXAlignment.Left
    make("UIPadding",search,{PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,12)})
    local list=box(main,pos(225,90),pos(563,418),bg,nil,"ScrollingFrame")
    list.BackgroundTransparency=1
    list.CanvasSize=pos(0,0)
    list.AutomaticCanvasSize=Enum.AutomaticSize.Y
    list.ScrollBarThickness=3
    list.ScrollingDirection=Enum.ScrollingDirection.Y
    bind(function() list.ScrollBarImageColor3=accent end)
    make("UIListLayout",list,{Padding=UDim.new(0,10),SortOrder=Enum.SortOrder.LayoutOrder})
    make("UIPadding",list,{PaddingTop=UDim.new(0,2),PaddingLeft=UDim.new(0,2),PaddingBottom=UDim.new(0,6)})
    local empty=label(main,"No matches. Try another name.",pos(231,112),pos(530,32),15,dim)
    local function filter()
        local q=search.Text:lower():match("^%s*(.-)%s*$")
        local n=0
        title.Text=q=="" and current or "Search results"
        for _,item in ipairs(cards) do
            local show=(q=="" and item.tab==current) or (q~="" and item.key:find(q,1,true)~=nil)
            item.frame.Visible=show
            if show then
                n=n+1
                if motion and n<=6 then
                    item.body.Position=pos(0,8)
                    animate(item.body,{Position=pos(0,0)},.14+n*.018)
                end
            end
        end
        empty.Visible=n==0
        count.Text=n.." item"..(n==1 and "" or "s").."   /   "..(q=="" and "TrustHub" or "All tabs")
        list.CanvasPosition=Vector2.zero
    end
    for i,t in ipairs(tabs) do
        local name=t[1]
        local b=button(side,"",pos(13,126+(i-1)*47),pos(176,40),function()
            current=name
            if search.Text=="" then filter() else search.Text="" end
            repaint()
            list.Position=pos(235,90)
            animate(list,{Position=pos(225,90)},.19)
        end,function() return current==name end)
        local icon=label(b,t[2],pos(10,0),pos(26,40),19,ink,true)
        icon.TextXAlignment=Enum.TextXAlignment.Center
        local caption=label(b,name,pos(46,0),pos(125,40),14,ink,true)
        bind(function()
            local active=current==name
            b.BackgroundTransparency=active and .15 or .75
            caption.TextColor3=active and ink or dim
        end)
        nav[name]=b
    end
    self.Tabs=nav

    local function card(tab,name,desc,key,height)
        local frame=glass(box(list,pos(0,0),size(1,-13,0,height or 80),tile,14))
        frame.LayoutOrder=#cards+1
        frame.Name=name
        local line=make("UIStroke",frame,{Color=edge,Transparency=.48})
        frame.MouseEnter:Connect(function() animate(line,{Color=accent,Transparency=.2}) end)
        frame.MouseLeave:Connect(function() animate(line,{Color=edge,Transparency=.48}) end)
        local body=box(frame,pos(0,0),size(1,0,1,0),tile)
        body.BackgroundTransparency=1
        local badge=box(body,pos(16,20),pos(40,40),accent,12)
        badge.BackgroundTransparency=.82
        local mark=label(badge,key:sub(1,2):upper(),pos(0,0),pos(40,40),14,ink,true)
        mark.TextXAlignment=Enum.TextXAlignment.Center
        bind(function()
            badge.BackgroundColor3=accent
            mark.TextColor3=accent:Lerp(ink,.45)
        end)
        local heading=label(body,name,pos(71,9),pos(325,36),15,ink,true)
        heading.TextWrapped=true
        local sub=label(body,desc,pos(71,45),pos(332,23),12,dim)
        table.insert(cards,{tab=tab,key=(name.." "..key.." "..tab):lower(),frame=frame,body=body})
        return body,sub
    end
    local function toggle(parent,get,set)
        local track=box(parent,pos(476,26),pos(52,28),edge,14,"TextButton")
        track.Text,track.AutoButtonColor="",false
        local knob=box(track,pos(4,4),pos(20,20),ink,10)
        local function paint()
            local on=get()
            animate(track,{BackgroundColor3=on and accent or edge})
            animate(knob,{Position=pos(on and 28 or 4,4)},.17)
        end
        bind(paint)
        track.Activated:Connect(function() set(not get()) paint() end)
    end
    local sliding, moving
    local function slider(body,caption,min,max,get,set)
        label(body,caption,pos(19,76),pos(144,28),12,dim,true)
        local value=label(body,"",pos(477,76),pos(51,28),13,ink,true)
        value.TextXAlignment=Enum.TextXAlignment.Right
        local hit=box(body,pos(167,74),pos(300,32),edge,nil,"TextButton")
        hit.BackgroundTransparency,hit.Text,hit.AutoButtonColor=1,"",false
        local bar=box(hit,pos(0,13),pos(300,6),edge,3)
        local fill=box(bar,pos(0,0),pos(0,6),accent,3)
        box(fill,size(1,-7,0,-4),pos(14,14),ink,7)
        local function paint()
            value.Text=tostring(get())
            fill.BackgroundColor3=accent
            fill.Size=size(math.clamp((get()-min)/(max-min),0,1),0,1,0)
        end
        bind(paint)
        hit.InputBegan:Connect(function(input)
            local kind=input.UserInputType
            if kind~=Enum.UserInputType.MouseButton1 and kind~=Enum.UserInputType.Touch then return end
            local function update(x)
                local ratio=math.clamp((x-hit.AbsolutePosition.X)/math.max(1,hit.AbsoluteSize.X),0,1)
                local v=math.floor(min+ratio*(max-min)+.5)
                if get()~=v then set(v) paint() end
            end
            sliding={input,update}
            update(input.Position.X)
        end)
    end
    local function layout(x,y)
        local view=root.AbsoluteSize
        if view.X<1 or view.Y<1 then return end
        scale.Scale=math.min(zoom/100,view.X*.96/806,view.Y*.96/528)
        local w,h=403*scale.Scale,264*scale.Scale
        local p=host.Position
        x=x or p.X.Scale*view.X+p.X.Offset
        y=y or p.Y.Scale*view.Y+p.Y.Offset
        host.Position=pos(math.clamp(x,w,view.X-w),math.clamp(y,h,view.Y-h))
    end
    connect(root:GetPropertyChangedSignal("AbsoluteSize"),function() layout() end)
    drag.InputBegan:Connect(function(input)
        if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then
            moving={input,input.Position,host.Position}
        end
    end)
    connect(Input.InputChanged,function(input)
        local active=sliding or moving
        if not active then return end
        if active[1]~=input and not (active[1].UserInputType==Enum.UserInputType.MouseButton1
            and input.UserInputType==Enum.UserInputType.MouseMovement) then return end
        if sliding then sliding[2](input.Position.X) else
            local d=input.Position-moving[2]
            layout(moving[3].X.Offset+d.X,moving[3].Y.Offset+d.Y)
        end
    end)
    connect(Input.InputEnded,function(input)
        if sliding and sliding[1]==input then sliding=nil end
        if moving and moving[1]==input then moving=nil end
    end)

    for _,item in ipairs(catalog) do
        local key,tab,name,desc,opt=table.unpack(item)
        local mod=features[key]
        local packs=key=="Animation"
        local ready=mod and (packs and mod.getAnimationList and mod.playAnimationSet and mod.reset
            or not packs and mod.setEnabled)
        if opt==false or not ready then
            local body=card(tab,name,opt==false and "Player attacks are disabled" or "Module unavailable",key)
            label(body,"OFFLINE",pos(455,20),pos(88,40),12,dim,true)
        elseif packs then
            local header,status=card(tab,name,desc,key)
            local function run(method,arg)
                local ok,result=pcall(method,mod,arg)
                status.Text=ok and result~=false and (arg or "Default animations") or "Animation unavailable"
                if not ok then warn(result) end
            end
            button(header,"Reset",pos(437,23),pos(91,34),function() run(mod.reset) end)
            local seen={}
            for _,pack in ipairs(mod:getAnimationList()) do
                if not seen[pack] then
                    seen[pack]=true
                    local body=card(tab,pack,"Animation pack","AN")
                    button(body,"Apply",pos(437,23),pos(91,34),function() run(mod.playAnimationSet,pack) end)
                end
            end
        else
            local range=opt and type(mod[opt[5]])=="function"
            local body,status=card(tab,name,desc,key,range and 116 or 80)
            local enabled=false
            local function apply(method,v)
                local ok,result=pcall(mod[method],mod,v)
                if not ok or result==false then
                    status.Text="Could not apply setting"
                    if not ok then warn(result) end
                    return false
                end
                status.Text=desc
                return true
            end
            toggle(body,function() return enabled end,function(v)
                if apply("setEnabled",v) then enabled=v end
            end)
            if range then
                local val=opt[4]
                table.insert(shutdown,function()
                    if val~=opt[4] then pcall(mod[opt[5]],mod,opt[4]) end
                end)
                slider(body,opt[1],opt[2],opt[3],function() return val end,function(v)
                    if apply(opt[5],v) then val=v end
                end)
            end
            table.insert(shutdown,function()
                if enabled then pcall(mod.setEnabled,mod,false) end
            end)
        end
    end

    local palette=card("Settings","Accent color","Choose a highlight","AC")
    for i,c in ipairs(colors) do
        local swatch=box(palette,pos(403+(i-1)*33,27),pos(26,26),c,13,"TextButton")
        swatch.TextColor3=ink
        swatch.Activated:Connect(function() accent=c repaint() end)
        bind(function() swatch.Text=accent==c and "✓" or "" end)
    end
    local function transparency(v)
        opacity=v
        for _,obj in ipairs(surfaces) do obj.BackgroundTransparency=v/100 end
    end
    slider(card("Settings","Transparency","Window and cards","TR",116),"Transparency %",0,55,
        function() return opacity end,transparency)
    toggle(card("Settings","Animations","Menu and control transitions","FX"),
        function() return motion end,function(v) motion=v repaint() end)
    slider(card("Settings","UI scale","Automatically fits your screen","UI",116),"Scale %",70,140,
        function() return zoom end,function(v) zoom=v layout() end)
    button(card("Settings","Reset UI settings","Restore theme and center window","RS"),
        "Reset",pos(437,23),pos(91,34),function()
            motion,accent,zoom=true,colors[1],100
            transparency(8)
            layout(root.AbsoluteSize.X/2,root.AbsoluteSize.Y/2)
            repaint()
        end)

    local floating
    local function show(v)
        opened=v
        sliding,moving=nil,nil
        host.Visible=true
        floating.Visible=not v
        if not v then search:ReleaseFocus() end
        for _,child in ipairs(host:GetChildren()) do
            if child.Name=="Shadow" then animate(child,{BackgroundTransparency=v and .86 or 1}) end
        end
        local t=animate(main,{GroupTransparency=v and 0 or 1},.18)
        animate(main,{Position=pos(0,v and 0 or 12)},.18)
        if not v and not motion then host.Visible=false
        elseif not v then
            t.Completed:Once(function()
                if not dead and not opened then host.Visible=false end
            end)
        end
    end
    floating=button(root,"TH",size(0,10,.5,-21),pos(46,42),function() show(true) end,function() return true end)
    button(main,"×",pos(740,24),pos(42,40),function() show(false) end)
    connect(Input.InputBegan,function(input,processed)
        if not processed and input.KeyCode==Enum.KeyCode.F4 then show(not opened) end
    end)
    search:GetPropertyChangedSignal("Text"):Connect(filter)
    self.Main,self.FloatingBtn=main,floating
    layout()
    filter()
    main.Position=pos(0,12)
    show(true)
end

return UI
