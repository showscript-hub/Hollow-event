--[[
 CAT HUB UI LIBRARY
 Reusable Roblox Luau UI framework based on the original Sleep_v9_cat visual style.
 Run on the client (LocalScript / supported executor environment).
]]
local Players = game:GetService("Players")
local TweenService = game:GetService("TweenService")
local UserInputService = game:GetService("UserInputService")
local Library = {}
Library.__index = Library

local THEMES = {
 Orange={BG=Color3.fromRGB(31,20,16),Panel=Color3.fromRGB(42,27,20),Card=Color3.fromRGB(53,35,26),Line=Color3.fromRGB(90,58,40),Accent=Color3.fromRGB(255,140,42),Text=Color3.fromRGB(255,242,230),Sub=Color3.fromRGB(201,165,138),Muted=Color3.fromRGB(130,100,82)},
 Blue={BG=Color3.fromRGB(14,20,34),Panel=Color3.fromRGB(20,29,47),Card=Color3.fromRGB(27,39,62),Line=Color3.fromRGB(48,70,103),Accent=Color3.fromRGB(64,150,255),Text=Color3.fromRGB(238,246,255),Sub=Color3.fromRGB(165,190,220),Muted=Color3.fromRGB(105,130,160)},
 White={BG=Color3.fromRGB(226,230,237),Panel=Color3.fromRGB(245,247,250),Card=Color3.fromRGB(232,236,242),Line=Color3.fromRGB(190,198,210),Accent=Color3.fromRGB(255,140,42),Text=Color3.fromRGB(32,38,48),Sub=Color3.fromRGB(75,84,98),Muted=Color3.fromRGB(115,124,138)},
 Black={BG=Color3.fromRGB(8,8,10),Panel=Color3.fromRGB(16,16,19),Card=Color3.fromRGB(25,25,29),Line=Color3.fromRGB(52,52,58),Accent=Color3.fromRGB(255,140,42),Text=Color3.fromRGB(245,245,247),Sub=Color3.fromRGB(175,175,182),Muted=Color3.fromRGB(110,110,120)},
 Gray={BG=Color3.fromRGB(35,37,41),Panel=Color3.fromRGB(46,49,54),Card=Color3.fromRGB(58,62,68),Line=Color3.fromRGB(82,87,95),Accent=Color3.fromRGB(255,140,42),Text=Color3.fromRGB(245,245,245),Sub=Color3.fromRGB(195,198,204),Muted=Color3.fromRGB(135,140,148)},
}
local function make(class, props, parent)
 local o=Instance.new(class); for k,v in pairs(props or {}) do o[k]=v end; o.Parent=parent; return o
end
local function round(o,n) make("UICorner",{CornerRadius=UDim.new(0,n or 7)},o) end
local function outline(o,color,transparency) make("UIStroke",{Color=color,Thickness=1,Transparency=transparency or .35,ApplyStrokeMode=Enum.ApplyStrokeMode.Border},o) end
local function animate(o,props,duration) TweenService:Create(o,TweenInfo.new(duration or .18,Enum.EasingStyle.Quad,Enum.EasingDirection.Out),props):Play() end

function Library:ConfigureIntro(config) self.IntroConfig=config or {}; return self end
function Library:_applyTheme(name)
 local old=self.Theme or THEMES.Orange
 local t=THEMES[name] or THEMES.Orange
 self.ThemeName=name; self.Theme=t
 if not self.Gui then return end
 -- Recolor existing controls too, not only the window background.
 for _,obj in ipairs(self.Gui:GetDescendants()) do
  if obj:IsA("GuiObject") then
   local bg=obj.BackgroundColor3
   if bg==old.BG then obj.BackgroundColor3=t.BG
   elseif bg==old.Panel then obj.BackgroundColor3=t.Panel
   elseif bg==old.Card then obj.BackgroundColor3=t.Card
   elseif bg==old.Accent then obj.BackgroundColor3=t.Accent end
   if obj:IsA("TextLabel") or obj:IsA("TextButton") or obj:IsA("TextBox") then
    local tc=obj.TextColor3
    if tc==old.Text then obj.TextColor3=t.Text
    elseif tc==old.Sub then obj.TextColor3=t.Sub
    elseif tc==old.Muted then obj.TextColor3=t.Muted end
    if obj:IsA("TextBox") then obj.PlaceholderColor3=t.Muted end
   end
  elseif obj:IsA("UIStroke") and obj.Color==old.Line then obj.Color=t.Line end
 end
 self.Main.BackgroundColor3=t.BG; self.Header.BackgroundColor3=t.Panel; self.Sidebar.BackgroundColor3=t.Panel; self.Content.BackgroundColor3=t.BG; self.MainStroke.Color=t.Line
 for _,tab in ipairs(self.Tabs) do
  tab.Button.BackgroundColor3=(tab==self.ActiveTab) and t.Accent or t.Card
  tab.Button.TextColor3=(tab==self.ActiveTab) and Color3.new(1,1,1) or t.Sub
 end
 if self.ThemeLabel then self.ThemeLabel.Text="Theme: "..name end
end
function Library:_makeCat(parent)
 local holder=make("Frame",{Name="CatFace",BackgroundTransparency=1,Size=UDim2.fromScale(1,1)},parent)
 local fur=Color3.fromRGB(255,157,61); local stripe=Color3.fromRGB(217,106,16); local pink=Color3.fromRGB(255,191,163); local dark=Color3.fromRGB(21,21,21); local eye=Color3.fromRGB(90,209,138)
 local function p(n,c,x,y,w,h,z,r,rot)
  local f=make("Frame",{Name=n,AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(x,y),Size=UDim2.fromScale(w,h),BackgroundColor3=c,BorderSizePixel=0,ZIndex=z or 10,Rotation=rot or 0},holder); if r then round(f,math.floor(r*20)) end; return f
 end
 p("LeftEar",fur,.23,.20,.28,.38,9,nil,-18); p("RightEar",fur,.77,.20,.28,.38,9,nil,18); p("Face",fur,.5,.58,.8,.68,10,1)
 p("LeftInnerEar",pink,.25,.27,.12,.2,11,1,-18); p("RightInnerEar",pink,.75,.27,.12,.2,11,1,18)
 p("Stripe",stripe,.5,.32,.035,.13,12,1); p("Stripe",stripe,.41,.33,.035,.11,12,1,-16); p("Stripe",stripe,.59,.33,.035,.11,12,1,16)
 p("LeftEye",eye,.33,.57,.17,.17,13,1); p("RightEye",eye,.67,.57,.17,.17,13,1); p("LeftPupil",dark,.33,.57,.055,.13,14,1); p("RightPupil",dark,.67,.57,.055,.13,14,1)
 p("Nose",pink,.5,.68,.055,.055,14,1,45); p("Mouth",dark,.5,.73,.02,.04,14,1); p("Whisker",Color3.new(1,1,1),.13,.66,.16,.018,14,1,12); p("Whisker",Color3.new(1,1,1),.87,.66,.16,.018,14,1,-12)
 return holder
end
function Library:NewWindow(title,options)
 options=options or {}; local player=Players.LocalPlayer; assert(player,"Use CatHubLibrary on the client")
 local pg=player:WaitForChild("PlayerGui"); local old=pg:FindFirstChild("CatHubLibraryGui"); if old then old:Destroy() end
 self.Tabs={}; self.ThemeName=options.Theme or "Orange"; self.Theme=THEMES[self.ThemeName] or THEMES.Orange; self.Minimized=false
 local t=self.Theme; local gui=make("ScreenGui",{Name="CatHubLibraryGui",ResetOnSpawn=false,ZIndexBehavior=Enum.ZIndexBehavior.Sibling},pg); self.Gui=gui
 local size=options.Size or UDim2.fromOffset(650,420)
 local main=make("Frame",{Name="Main",AnchorPoint=Vector2.new(.5,.5),Position=UDim2.fromScale(.5,.5),Size=size,BackgroundColor3=t.BG,BorderSizePixel=0},gui); round(main,12); self.Main=main; self.MainStroke=outline(main,t.Line,.15)
 local header=make("Frame",{Name="Header",Size=UDim2.new(1,0,0,58),BackgroundColor3=t.Panel,BorderSizePixel=0},main); round(header,12); self.Header=header
 make("TextLabel",{Name="Title",BackgroundTransparency=1,Position=UDim2.fromOffset(18,5),Size=UDim2.new(1,-130,0,27),Font=Enum.Font.GothamBold,Text=title or "CAT HUB",TextSize=17,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=t.Text},header)
 make("TextLabel",{BackgroundTransparency=1,Position=UDim2.fromOffset(19,31),Size=UDim2.new(1,-130,0,15),Font=Enum.Font.Gotham,Text=options.Subtitle or "CAT HUB • CUSTOM INTERFACE",TextSize=8,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=t.Muted},header)
 local cat=make("Frame",{Name="TopRightCat",AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-46,.5,0),Size=UDim2.fromOffset(40,40),BackgroundColor3=t.Card,BorderSizePixel=0},header); round(cat,20); self:_makeCat(cat)
 local close=make("TextButton",{AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-8,.5,0),Size=UDim2.fromOffset(22,26),BackgroundTransparency=1,Text="×",Font=Enum.Font.GothamBold,TextSize=19,TextColor3=t.Sub},header); close.MouseButton1Click:Connect(function() gui:Destroy() end)
 local sidebar=make("Frame",{Name="Sidebar",Position=UDim2.fromOffset(0,58),Size=UDim2.new(0,154,1,-58),BackgroundColor3=t.Panel,BorderSizePixel=0},main); self.Sidebar=sidebar
 local nav=make("ScrollingFrame",{Name="TabList",Position=UDim2.fromOffset(8,10),Size=UDim2.new(1,-16,1,-20),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=3,ScrollBarImageColor3=t.Accent,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y},sidebar); make("UIListLayout",{Padding=UDim.new(0,6),SortOrder=Enum.SortOrder.LayoutOrder},nav); self.NavScroll=nav
 local content=make("Frame",{Name="Content",Position=UDim2.fromOffset(154,58),Size=UDim2.new(1,-154,1,-58),BackgroundColor3=t.BG,BorderSizePixel=0,ClipsDescendants=true},main); self.Content=content
 local dragging,dragStart,startPos=false,nil,nil
 header.InputBegan:Connect(function(input) if input.UserInputType==Enum.UserInputType.MouseButton1 or input.UserInputType==Enum.UserInputType.Touch then dragging=true; dragStart=input.Position; startPos=main.Position; input.Changed:Connect(function() if input.UserInputState==Enum.UserInputState.End then dragging=false end end) end end)
 UserInputService.InputChanged:Connect(function(input) if dragging and (input.UserInputType==Enum.UserInputType.MouseMovement or input.UserInputType==Enum.UserInputType.Touch) then local d=input.Position-dragStart; main.Position=UDim2.new(startPos.X.Scale,startPos.X.Offset+d.X,startPos.Y.Scale,startPos.Y.Offset+d.Y) end end)
 local mini=make("TextButton",{Name="CatRestore",AnchorPoint=Vector2.new(1,1),Position=UDim2.new(1,-22,1,-22),Size=UDim2.fromOffset(58,58),BackgroundColor3=t.Accent,Text="",Visible=false,AutoButtonColor=false,ZIndex=50},gui); round(mini,29); outline(mini,t.Text,.25); self:_makeCat(mini); self.MinimizeButton=mini
 local min=make("TextButton",{Name="Minimize",AnchorPoint=Vector2.new(1,.5),Position=UDim2.new(1,-74,.5,0),Size=UDim2.fromOffset(22,26),BackgroundTransparency=1,Text="−",Font=Enum.Font.GothamBold,TextSize=20,TextColor3=t.Sub},header)
 self.Minimize=function() self.Minimized=true; main.Visible=false; mini.Visible=true end
 self.Restore=function() mini.Visible=false; main.Visible=true; self.Minimized=false end
 min.MouseButton1Click:Connect(self.Minimize); mini.MouseButton1Click:Connect(self.Restore)
 self:NewTab("Robux"); local settings=self:NewTab("Settings"); self:_createSettings(settings)
 return self
end
function Library:NewTab(name)
 assert(self.Gui,"Call NewWindow first"); local t=self.Theme
 local page=make("ScrollingFrame",{Name=tostring(name).."Page",Size=UDim2.fromScale(1,1),BackgroundTransparency=1,BorderSizePixel=0,ScrollBarThickness=4,ScrollBarImageColor3=t.Accent,CanvasSize=UDim2.new(),AutomaticCanvasSize=Enum.AutomaticSize.Y,Visible=false},self.Content)
 make("UIPadding",{PaddingTop=UDim.new(0,13),PaddingBottom=UDim.new(0,14),PaddingLeft=UDim.new(0,14),PaddingRight=UDim.new(0,14)},page); make("UIListLayout",{Padding=UDim.new(0,9),SortOrder=Enum.SortOrder.LayoutOrder},page)
 local b=make("TextButton",{Name=tostring(name).."Tab",Size=UDim2.new(1,0,0,34),BackgroundColor3=t.Card,BackgroundTransparency=1,BorderSizePixel=0,Text="  "..tostring(name),TextXAlignment=Enum.TextXAlignment.Left,Font=Enum.Font.GothamSemibold,TextSize=11,TextColor3=t.Sub,AutoButtonColor=false},self.NavScroll); round(b,7)
 local tab={Name=name,Page=page,Button=b,Sections={}}; table.insert(self.Tabs,tab)
 b.MouseButton1Click:Connect(function() self:SelectTab(tab) end); if not self.ActiveTab then self:SelectTab(tab) end
 return setmetatable(tab,{__index={NewSection=function(tb,n) return self:_newSection(tb,n) end}})
end
function Library:SelectTab(which)
 local selected; for _,tab in ipairs(self.Tabs) do if tab==which or tab.Name==which then selected=tab end end; if not selected then return end; self.ActiveTab=selected
 for _,tab in ipairs(self.Tabs) do local active=tab==selected; tab.Page.Visible=active; tab.Button.BackgroundColor3=active and self.Theme.Accent or self.Theme.Card; tab.Button.BackgroundTransparency=active and 0 or 1; tab.Button.TextColor3=active and Color3.new(1,1,1) or self.Theme.Sub end
end
function Library:_newSection(tab,name)
 local t=self.Theme; local frame=make("Frame",{Name=tostring(name).."Section",Size=UDim2.new(1,-2,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=t.Panel,BorderSizePixel=0},tab.Page); round(frame,9); outline(frame,t.Line,.45)
 make("UIPadding",{PaddingTop=UDim.new(0,10),PaddingBottom=UDim.new(0,10),PaddingLeft=UDim.new(0,10),PaddingRight=UDim.new(0,10)},frame); make("UIListLayout",{Padding=UDim.new(0,7),SortOrder=Enum.SortOrder.LayoutOrder},frame)
 make("TextLabel",{Name="Heading",Size=UDim2.new(1,0,0,20),BackgroundTransparency=1,Font=Enum.Font.GothamBold,Text=tostring(name),TextSize=12,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=t.Text},frame)
 local section={Frame=frame,Tab=tab,Name=name}; table.insert(tab.Sections,section)
 return setmetatable(section,{__index={Button=function(s,l,cb) return self:_control(s,"Button",l,cb) end,Toggle=function(s,l,d,cb) return self:_control(s,"Toggle",l,cb,d) end,Label=function(s,l) return self:_control(s,"Label",l) end,Dropdown=function(s,l,opts,d,cb) return self:_control(s,"Dropdown",l,cb,d,opts) end,TextBox=function(s,l,ph,cb) return self:_control(s,"TextBox",l,cb,ph) end}})
end
function Library:_control(section,kind,label,callback,value,choices)
 local t=self.Theme
 if kind=="Label" then return make("TextLabel",{Size=UDim2.new(1,0,0,22),BackgroundTransparency=1,Font=Enum.Font.Gotham,Text=tostring(label),TextSize=10,TextWrapped=true,TextXAlignment=Enum.TextXAlignment.Left,TextColor3=t.Sub},section.Frame) end
 if kind=="Button" or kind=="Toggle" then
  local state=value==true; local b=make("TextButton",{Size=UDim2.new(1,0,0,32),BackgroundColor3=t.Card,BorderSizePixel=0,Font=Enum.Font.GothamSemibold,Text=kind=="Toggle" and (tostring(label)..(state and "     ON" or "     OFF")) or tostring(label),TextSize=10,TextColor3=t.Text,AutoButtonColor=false},section.Frame); round(b,6); outline(b,t.Line,.55)
  b.MouseButton1Click:Connect(function() if kind=="Toggle" then state=not state; b.Text=tostring(label)..(state and "     ON" or "     OFF"); b.BackgroundColor3=state and t.Accent or t.Card; if callback then task.spawn(callback,state) end else if callback then task.spawn(callback) end end end); return b
 end
 if kind=="Dropdown" then
  local current=value or (choices and choices[1]) or ""; local holder=make("Frame",{Size=UDim2.new(1,0,0,32),BackgroundTransparency=1},section.Frame)
  local b=make("TextButton",{Size=UDim2.new(1,0,1,0),BackgroundColor3=t.Card,BorderSizePixel=0,Font=Enum.Font.GothamSemibold,Text=tostring(label)..": "..tostring(current).."  ▾",TextSize=10,TextColor3=t.Text,AutoButtonColor=false},holder); round(b,6)
  local menu=make("Frame",{Position=UDim2.new(0,0,1,4),Size=UDim2.new(1,0,0,0),AutomaticSize=Enum.AutomaticSize.Y,BackgroundColor3=t.Panel,BorderSizePixel=0,Visible=false,ZIndex=20},holder); round(menu,6); outline(menu,t.Line,.2); make("UIListLayout",{Padding=UDim.new(0,3)},menu)
  for _,choice in ipairs(choices or {}) do local option=make("TextButton",{Size=UDim2.new(1,0,0,27),BackgroundTransparency=1,Text=tostring(choice),Font=Enum.Font.Gotham,TextSize=10,TextColor3=t.Text,ZIndex=21},menu); option.MouseButton1Click:Connect(function() current=choice; b.Text=tostring(label)..": "..tostring(current).."  ▾"; menu.Visible=false; if callback then task.spawn(callback,current) end end) end
  b.MouseButton1Click:Connect(function() menu.Visible=not menu.Visible end); return holder
 end
 if kind=="TextBox" then local box=make("TextBox",{Size=UDim2.new(1,0,0,32),BackgroundColor3=t.Card,BorderSizePixel=0,Font=Enum.Font.Gotham,TextSize=10,TextColor3=t.Text,PlaceholderColor3=t.Muted,PlaceholderText=tostring(value or ""),Text="",ClearTextOnFocus=false},section.Frame); round(box,6); box.FocusLost:Connect(function(enter) if callback then task.spawn(callback,box.Text,enter) end end); return box end
end
function Library:_createSettings(tab)
 local s=tab:NewSection("Appearance"); self.ThemeLabel=s:Label("Theme: "..self.ThemeName)
 s:Dropdown("Color theme",{"Orange","Blue","White","Black","Gray"},self.ThemeName,function(v) self:_applyTheme(v) end)
 s:Toggle("UI transparency",false,function(v) self.Main.BackgroundTransparency=v and .12 or 0; self.Header.BackgroundTransparency=v and .12 or 0; self.Sidebar.BackgroundTransparency=v and .12 or 0 end)
 s:Button("Reset theme",function() self:_applyTheme("Orange") end)
end
function Library:Destroy() if self.Gui then self.Gui:Destroy() end end
return setmetatable({},Library)
