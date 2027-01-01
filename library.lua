--[[
    spectral hook
    \ Made by @dacces & @__writecr3
    / For @xhafo
]]--


--Services
local ReplicatedStorage = cloneref(game:GetService("ReplicatedStorage"))
local TeleportService = cloneref(game:GetService("TeleportService"))
local ContentProvider = cloneref(game:GetService("ContentProvider"))
local TextService = cloneref(game:GetService("TextService"))
local UserInputService = cloneref(game:GetService("UserInputService"))
local TweenService = cloneref(game:GetService("TweenService"))
local HttpService = cloneref(game:GetService("HttpService"))
local RunService = cloneref(game:GetService("RunService"))
local Workspace = cloneref(game:GetService("Workspace"))
local Lighting = cloneref(game:GetService("Lighting"))
local Players = cloneref(game:GetService("Players"))
local StatsService = cloneref(game:GetService("Stats"))


--Variables
local LocalPlayer = Players.LocalPlayer
local CurrentCamera = Workspace.CurrentCamera
local Mouse = LocalPlayer:GetMouse()


--Input
-- Every slider and picker wants to know about the mouse. They share one connection each, and moving or scrolling
-- only reaches them while something is held. All of it is gone with the last window
local InputHub = { Held = false, Windows = 0, Connections = {} }
do
    local function List()
        local Callbacks = {}
        return {
            Callbacks = Callbacks,
            Connect = function(_, Callback)
                table.insert(Callbacks, Callback)
                return {
                    Disconnect = function()
                        local Index = table.find(Callbacks, Callback)
                        if Index then
                            table.remove(Callbacks, Index)
                        end
                    end
                }
            end
        }
    end

    InputHub.Began = List()
    InputHub.Changed = List()
    InputHub.Ended = List()
    InputHub.Wheel = List()

    local function IsPress(Input)
        return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
    end

    -- The newest one goes first, like it does for the connections of a signal
    local function Fire(Callbacks, ...)
        for Index = #Callbacks, 1, -1 do
            if Callbacks[Index] then
                task.spawn(Callbacks[Index], ...)
            end
        end
    end

    function InputHub:Keep(Connection)
        table.insert(self.Connections, Connection)
        return Connection
    end

    function InputHub:Start(ScreenGui)
        self.Windows = self.Windows + 1
        if self.Windows == 1 then
            self:Keep(UserInputService.InputBegan:Connect(function(Input, Processed)
                if IsPress(Input) then
                    self.Held = true
                end
                Fire(self.Began.Callbacks, Input, Processed)
            end))
            self:Keep(UserInputService.InputChanged:Connect(function(Input, Processed)
                if Input.UserInputType == Enum.UserInputType.MouseWheel then
                    Fire(self.Wheel.Callbacks, Input, Processed)
                elseif self.Held then
                    Fire(self.Changed.Callbacks, Input, Processed)
                end
            end))
            self:Keep(UserInputService.InputEnded:Connect(function(Input, Processed)
                Fire(self.Ended.Callbacks, Input, Processed)
                if IsPress(Input) then
                    self.Held = false
                end
            end))
        end

        ScreenGui.Destroying:Connect(function()
            self.Windows = self.Windows - 1
            if self.Windows > 0 then
                return
            end
            for _, Connection in self.Connections do
                Connection:Disconnect()
            end
            table.clear(self.Connections)
            for _, Name in { "Began", "Changed", "Ended", "Wheel" } do
                table.clear(self[Name].Callbacks)
            end
        end)
    end
end


--Other
pcall(function()
    ContentProvider:PreloadAsync({ "rbxassetid://115575573858247" }) -- Dropdown icon
    ContentProvider:PreloadAsync({ "rbxassetid://4796133259" }) -- Bra.
end)


--Menu
local Library

do
    local Folder = "spectralhook" -- Workspace folder for configs, fonts, themes and extensions


    local Flags = {}
    local Themes = {}
    local Assets = {}
    local Tweens = {}
    local Panels = {}
    local Components = {}
    local Clipboard


    --Themes
    do
        Themes = {
            Default = {
                Accent = Color3.fromRGB(204, 204, 255),


                Backgrounds = {
                    First = Color3.fromRGB(34, 32, 41),
                    Second = Color3.fromRGB(27, 25, 31)
                },


                Gradients = {
                    Normal = Color3.fromRGB(154, 154, 154),
                },


                Outline = {
                    Out = Color3.fromRGB(0, 0, 0),
                    In = Color3.fromRGB(58, 55, 66),
                    TextOut = Color3.fromRGB(0, 0, 0)
                },


                Text = {
                    Normal = Color3.fromRGB(230, 229, 233),
                    Unselected = Color3.fromRGB(200, 199, 203),
                    Textbox = Color3.fromRGB(118, 118, 120)
                },
            }
        }

        Themes.Fields = {
            { Key = "Accent", Name = "Accent" },
            { Key = "Backgrounds.First", Name = "Background One" },
            { Key = "Backgrounds.Second", Name = "Background Two" },
            { Key = "Gradients.Normal", Name = "Gradient" },
            { Key = "Outline.Out", Name = "Outline" },
            { Key = "Outline.In", Name = "Inline" },
            { Key = "Outline.TextOut", Name = "Text Outline" },
            { Key = "Text.Normal", Name = "Text" },
            { Key = "Text.Unselected", Name = "Inactive Text" },
            { Key = "Text.Textbox", Name = "Placeholder" }
        }

        -- Built-in themes. Colors are listed in the same order as Themes.Fields
        Themes.Presets = {}
        Themes.Order = {}
        for _, Preset in {
            { "default", "CCCCFF 222029 1B191F 9A9A9A 000000 3A3742 000000 E6E5E9 C8C7CB 767678" },
            { "primordial", "CF9BA6 222222 171717 A6A6A6 000000 323232 000000 FFFFFF AFAFAF 787878" },
            { "aimware", "C82828 2A2A2A 141414 A0A0A0 000000 424242 000000 FFFFFF B4B4B4 787878" },
            { "onetap", "E3B062 2D3039 21242A A6A6A6 000000 40444F 000000 FFFFFF A9ACB5 747884" },
            { "chudvision", "F06E1E 1F1F1F 161616 A6A6A6 0D0D0D 3E3E3E 000000 CDCDCD 9B9B9B 707070" },
            { "gamesense", "9BBF38 171717 0C0C0C A0A0A0 000000 282828 000000 CDCDCD 9D9D9D 5C5C5C" },
            { "neverlose", "0074E0 101012 0A0A0C B4B4B4 000000 1C1B1F 000000 EBEBEB A0A0A8 6E6E76" },
            { "fatality", "FF1F64 1F1A3E 14102A A6A6A6 000000 423963 000000 F5F2FF 887DAD 665C8A" },
            { "memesense", "E82243 1D1E22 121418 A6A6A6 000000 2F3035 000000 FFFFFF C4C6CA 737479" },
            { "nixware", "3D66F2 1C1C1C 0B0B0B A6A6A6 000000 2E2E2E 000000 FFFFFF 969696 646464" },
            { "plaguecheat", "5B86C6 1E1E1E 131313 A6A6A6 000000 323232 000000 FFFFFF C8C8C8 787878" },
            { "legendware", "7E83DB 212121 151415 A6A6A6 000000 262737 000000 F4F4F4 A5A5AA 5C5C5F" },
            { "millionware", "FF8B3E 191919 121212 B4B4B4 000000 2A2A2A 000000 E7E7E7 9B9B9B 6E6E6E" },
            { "weave", "FF8B3B 0E0E10 0B0B0C B4B4B4 000000 232326 000000 DDDDDD 8C8C8D 565657" },
            { "spirthack", "A01CFF 1A161F 110E15 A6A6A6 000000 352C40 000000 F0ECF5 AAA3B3 716A7A" }
        } do
            local Palette, Index = {}, 0
            for Hex in Preset[2]:gmatch("%x+") do
                Index = Index + 1
                Palette[Themes.Fields[Index].Key] = "#" .. Hex
            end
            Themes.Presets[Preset[1]] = Palette
            table.insert(Themes.Order, Preset[1])
        end

        Themes.Roots = {}
        Themes.Ignored = {}
        Themes.IgnoredTrees = setmetatable({}, { __mode = "k" })
        Themes.Pickers = {}
        Themes.Rainbows = {}
        Themes.Listeners = {}
        Themes.Current = "default"

        function Themes:OnChange(Callback)
            if type(Callback) ~= "function" then
                return function() end
            end
            table.insert(Themes.Listeners, Callback)
            return function()
                local Index = table.find(Themes.Listeners, Callback)
                if Index then
                    table.remove(Themes.Listeners, Index)
                end
            end
        end

        function Themes:Get(Key)
            if Key == "Accent" then
                return Themes.Default.Accent
            elseif Key == "Backgrounds.First" then
                return Themes.Default.Backgrounds.First
            elseif Key == "Backgrounds.Second" then
                return Themes.Default.Backgrounds.Second
            elseif Key == "Gradients.Normal" then
                return Themes.Default.Gradients.Normal
            elseif Key == "Outline.Out" then
                return Themes.Default.Outline.Out
            elseif Key == "Outline.In" then
                return Themes.Default.Outline.In
            elseif Key == "Outline.TextOut" then
                return Themes.Default.Outline.TextOut
            elseif Key == "Text.Normal" then
                return Themes.Default.Text.Normal
            elseif Key == "Text.Unselected" then
                return Themes.Default.Text.Unselected
            elseif Key == "Text.Textbox" then
                return Themes.Default.Text.Textbox
            end
        end

        function Themes:Set(Key, Value)
            if Key == "Accent" then
                Themes.Default.Accent = Value
            elseif Key == "Backgrounds.First" then
                Themes.Default.Backgrounds.First = Value
            elseif Key == "Backgrounds.Second" then
                Themes.Default.Backgrounds.Second = Value
            elseif Key == "Gradients.Normal" then
                Themes.Default.Gradients.Normal = Value
            elseif Key == "Outline.Out" then
                Themes.Default.Outline.Out = Value
            elseif Key == "Outline.In" then
                Themes.Default.Outline.In = Value
            elseif Key == "Outline.TextOut" then
                Themes.Default.Outline.TextOut = Value
            elseif Key == "Text.Normal" then
                Themes.Default.Text.Normal = Value
            elseif Key == "Text.Unselected" then
                Themes.Default.Text.Unselected = Value
            elseif Key == "Text.Textbox" then
                Themes.Default.Text.Textbox = Value
            end
        end

        function Themes:Hex(Color)
            return string.format("%02X%02X%02X",
                math.floor(Color.R * 255 + 0.5),
                math.floor(Color.G * 255 + 0.5),
                math.floor(Color.B * 255 + 0.5)
            )
        end

        function Themes:FromHex(Hex)
            Hex = tostring(Hex or ""):gsub("#", "")
            if #Hex ~= 6 then
                return nil
            end
            return Color3.fromRGB(
                tonumber(Hex:sub(1, 2), 16) or 0,
                tonumber(Hex:sub(3, 4), 16) or 0,
                tonumber(Hex:sub(5, 6), 16) or 0
            )
        end

        function Themes:Snapshot()
            local Palette = {}
            for _, Field in ipairs(Themes.Fields) do
                Palette[Field.Key] = Themes:Get(Field.Key)
            end
            return Palette
        end

        -- Objects that show their own color (swatches, text effects) are left alone by Apply
        function Themes:Ignore(Object, Value)
            Themes.Ignored[Object] = Value ~= false or nil
        end

        -- For things in the menu that have colors of their own, like an esp drawn over the preview
        function Themes:IgnoreTree(Object)
            Themes.IgnoredTrees[Object] = true
        end

        -- A window has thousands of objects, so reading them all on every color change is far too slow.
        -- Every colored property has a slot that knows which theme color it shows, and a change only paints the slots
        -- of that color, once a frame. States change colors too (toggled, selected), so a pass over everything runs
        -- next to it, a bit every frame, and moves those slots to the color they show now.
        -- Painting what's hidden (closed popups, other tabs) costs the most and nobody sees it, so that waits until
        -- it shows or until the color stops changing
        local PassBudget = 0.0015
        local SettleTime = 0.6

        local Slots = {}
        local Users = {}
        local Painted = {}
        local History = {}
        local Skipped = {}
        local Areas = {}
        local Stamp = 0
        local Pass
        local Driver
        local LastChange = 0
        local LastPass = 0
        local Settled = true

        for _, Field in Themes.Fields do
            Users[Field.Key] = {}
            History[Field.Key] = {}
            Painted[Field.Key] = Themes:Get(Field.Key)
        end

        local Fill = { "BackgroundColor3", { "Backgrounds.First", "Backgrounds.Second", "Accent", "Outline.In" } }
        local ScrollBar = { "ScrollBarImageColor3", { "Accent" } }
        local Text = { "TextColor3", { "Text.Normal", "Text.Unselected", "Text.Textbox", "Accent", "Backgrounds.First" } }
        local Image = { "ImageColor3", { "Text.Unselected", "Text.Normal", "Accent" } }
        local Stroke = { "Color", { "Outline.Out", "Outline.In", "Accent" } }
        local TextStroke = { "Color", { "Outline.TextOut", "Accent", "Outline.In", "Outline.Out" } }
        local Gradient = { "Gradient" }

        local Classes = {
            Frame = { Fill },
            CanvasGroup = { Fill },
            ViewportFrame = { Fill },
            VideoFrame = { Fill },
            ScrollingFrame = { Fill, ScrollBar },
            TextLabel = { Fill, Text },
            TextButton = { Fill, Text },
            TextBox = { Fill, Text },
            ImageLabel = { Fill, Image },
            ImageButton = { Fill, Image },
            UIStroke = { Stroke },
            UIGradient = { Gradient }
        }
        local TextClasses = { TextLabel = true, TextButton = true, TextBox = true }
        local White = Color3.new(1, 1, 1)

        local function Pack(Color)
            return math.floor(Color.R * 255 + 0.5) * 65536 + math.floor(Color.G * 255 + 0.5) * 256 + math.floor(Color.B * 255 + 0.5)
        end

        local function Bind(Slot, Key)
            if Slot.Key ~= Key then
                if Slot.Key then
                    Users[Slot.Key][Slot] = nil
                end
                Slot.Key = Key
                if Key then
                    Users[Key][Slot] = true
                end
            end
            Slot.Color = Key and Painted[Key]
        end

        -- Only when it still has the color it was given last, a state can have changed it since
        local function PaintSlot(Slot)
            local Object, Color = Slot.Object, Painted[Slot.Key]
            if Slot.Color == Color or Themes.Ignored[Object] or Skipped[Object] then
                return
            end
            if Slot.Candidates then
                if Object[Slot.Property] == Slot.Color then
                    Object[Slot.Property] = Color
                    Slot.Color = Color
                end
                return
            end
            local Points = Object.Color.Keypoints
            if Points[2] then
                Points[2] = ColorSequenceKeypoint.new(Points[2].Time, Color)
                Object.Color = ColorSequence.new(Points)
            end
            Slot.Color = Color
        end

        -- Finds the theme color a slot shows. Colors from a moment ago count too, an animation can still end on one
        local function CheckSlot(Slot, IsNew)
            local Property, Candidates = Slot.Property, Slot.Candidates
            if not Candidates then
                if Slot.Key then
                    PaintSlot(Slot)
                else
                    local Points = Slot.Object.Color.Keypoints
                    if #Points == 3 and Points[1].Value == White and Points[2].Value == Painted["Accent"] and Points[3].Value == White then
                        Bind(Slot, "Accent")
                    elseif #Points == 2 and Points[2].Value == Painted["Gradients.Normal"] then
                        Bind(Slot, "Gradients.Normal")
                    end
                end
                return
            end

            local Color, Key = Slot.Object[Property], Slot.Key
            if Key then
                if Color == Painted[Key] then
                    Slot.Color = Color
                    return
                elseif Color == Slot.Color then
                    PaintSlot(Slot)
                    return
                end
            end
            for _, Candidate in Candidates do
                if Color == Painted[Candidate] then
                    Bind(Slot, Candidate)
                    return
                end
            end
            if Settled or not Key and not IsNew then
                return
            end

            local Packed = Pack(Color)
            if not Key or not History[Key][Packed] then
                Key = nil
                for _, Candidate in Candidates do
                    if History[Candidate][Packed] then
                        Key = Candidate
                        break
                    end
                end
            end
            if Key then
                Bind(Slot, Key)
                Slot.Object[Property] = Painted[Key]
            end
        end

        local function CheckObject(Object, Area)
            local List = Slots[Object]
            if not List then
                local Class = Classes[Object.ClassName]
                if not Class then
                    return
                end
                List = {}
                for Index, Kind in Class do
                    if Kind == Stroke then
                        local Parent = Object.Parent
                        Kind = Parent and TextClasses[Parent.ClassName] and TextStroke or Stroke
                    end
                    List[Index] = { Object = Object, Property = Kind[1], Candidates = Kind[2] }
                end
                List.Found = os.clock()
                Slots[Object] = List
            end
            -- It can be in an animation the first time, so it stays new for a bit
            local IsNew = os.clock() - List.Found < 2
            List.Stamp = Stamp
            for _, Slot in ipairs(List) do
                Slot.Area = Area
            end
            if not Themes.Ignored[Object] and not Skipped[Object] then
                for _, Slot in ipairs(List) do
                    CheckSlot(Slot, IsNew)
                end
            end
        end

        -- A full pass also goes through what's hidden
        local function StartPass(Full)
            Stamp = Stamp + 1
            LastPass = os.clock()
            table.clear(Skipped)
            for Tree in Themes.IgnoredTrees do
                Skipped[Tree] = true
                for _, Object in Tree:GetDescendants() do
                    Skipped[Object] = true
                end
            end
            if Full then
                table.clear(Areas)
            end
            Pass = { Stack = {}, Hidden = {}, Index = 0, Full = Full, Started = LastPass }
            for _, Root in Themes.Roots do
                if Root.Parent then
                    table.insert(Pass.Stack, Root)
                end
            end
        end

        local function HideArea(Object)
            -- Parked things show by moving out of there
            if Object.Name == "Parked" then
                for _, Child in Object:GetChildren() do
                    if not Areas[Child] then
                        Areas[Child] = { Parent = Object, Objects = Child:GetDescendants() }
                        table.insert(Areas[Child].Objects, Child)
                        table.insert(Pass.Hidden, Child)
                    end
                end
            elseif not Areas[Object] then
                Areas[Object] = { Objects = Object:GetDescendants() }
                table.insert(Areas[Object].Objects, Object)
                table.insert(Pass.Hidden, Object)
            end
        end

        -- Returns if it got to the end
        local function StepPass(Budget)
            local Start = os.clock()
            local Count = 0
            local Stack, Hidden = Pass.Stack, Pass.Hidden
            while true do
                Count = Count + 1
                if Budget and Count % 32 == 0 and os.clock() - Start > Budget then
                    return false
                end

                local Object = table.remove(Stack)
                if Object then
                    local Class = Classes[Object.ClassName]
                    if Class and Class[1] == Fill and not Object.Visible then
                        HideArea(Object)
                    else
                        CheckObject(Object)
                        if not Object:IsA("ViewportFrame") then
                            for _, Child in Object:GetChildren() do
                                table.insert(Stack, Child)
                            end
                        end
                    end
                    continue
                end

                local Key = Hidden[#Hidden]
                if not Key then
                    break
                end
                local Area = Areas[Key]
                Pass.Index = Pass.Index + 1
                local Item = Area and Area.Objects[Pass.Index]
                if not Item then
                    table.remove(Hidden)
                    Pass.Index = 0
                elseif Pass.Full then
                    CheckObject(Item, Key)
                elseif Slots[Item] then
                    for _, Slot in ipairs(Slots[Item]) do
                        Slot.Area = Key
                    end
                end
            end

            -- What's gone from the window is forgotten
            if Pass.Full then
                for Object, List in Slots do
                    if List.Stamp ~= Stamp then
                        for _, Slot in ipairs(List) do
                            Bind(Slot, nil)
                        end
                        Slots[Object] = nil
                    end
                end
            end
            Pass = nil
            return true
        end

        -- What shows again gets the colors it missed
        local function ShowAreas()
            for Object, Area in Areas do
                local Shown
                if Area.Parent then
                    Shown = Object.Parent ~= Area.Parent
                else
                    Shown = Object.Visible
                end
                if Shown then
                    Areas[Object] = nil
                    for _, Item in Area.Objects do
                        for _, Slot in ipairs(Slots[Item] or {}) do
                            Slot.Area = nil
                            if Slot.Key then
                                PaintSlot(Slot)
                            end
                        end
                    end
                end
            end
        end

        local function Paint(Everything)
            local Changed = false
            for Key, Old in Painted do
                local New = Themes:Get(Key)
                if New ~= Old then
                    Changed = true
                    Painted[Key] = New
                    History[Key][Pack(Old)] = true
                    for Slot in Users[Key] do
                        if Everything or not Slot.Area then
                            PaintSlot(Slot)
                        end
                    end
                end
            end
            if not Changed then
                return
            end
            Settled = false
            LastChange = os.clock()

            for Key, Picker in Themes.Pickers do
                local Color = Themes:Get(Key)
                if Picker.Color ~= Color then
                    Picker:Set(Color, false)
                end
            end
            for _, Listener in table.clone(Themes.Listeners) do
                pcall(Listener)
            end
        end

        local function Step()
            Paint()
            ShowAreas()

            local Now = os.clock()
            local Done = Now - LastChange > SettleTime
            if Pass and Done and not Pass.Full then
                Pass = nil
            end
            if Pass then
                -- A color that changes again makes the full pass pointless, it would paint what's hidden
                if Pass.Full and LastChange > Pass.Started then
                    Pass = nil
                elseif StepPass(PassBudget) and Done then
                    Settled = true
                    for _, Colors in History do
                        table.clear(Colors)
                    end
                    table.clear(Areas)
                    Driver:Disconnect()
                    Driver = nil
                end
            elseif Done then
                StartPass(true)
            elseif Now - LastPass > 0.25 then
                StartPass(false)
            end
        end

        local function Wake()
            if not Driver then
                Driver = RunService.PreRender:Connect(Step)
            end
        end

        -- Gets to know a new window while nothing is happening, so the first color change is fast too
        function Themes:AddRoot(Root)
            table.insert(Themes.Roots, Root)
            task.delay(1, function()
                if Root.Parent then
                    Wake()
                end
            end)
        end

        -- Everything that uses the color is painted in the next frame, however often it is set until then
        function Themes:SetColor(Key, Color)
            if typeof(Color) ~= "Color3" then
                return
            end
            Themes:Set(Key, Color)
            Themes.Current = "Custom"
            Wake()
        end

        function Themes:LoadPalette(Palette, Name, Rainbows)
            if type(Palette) ~= "table" then
                return false
            end
            for _, Picker in Themes.Pickers do
                Picker:SetRainbow(false, false)
            end

            -- Two themes can use the same color for different things, so everything has to be known before they swap
            Paint(true)
            StartPass(true)
            StepPass()

            for _, Field in ipairs(Themes.Fields) do
                local Color = Palette[Field.Key] and Themes:FromHex(Palette[Field.Key])
                if Color then
                    Themes:Set(Field.Key, Color)
                end
            end
            Themes.Current = Name
            Paint(true)
            -- The pickers aren't there yet when the last theme is loaded, they take it from here
            Themes.Rainbows = type(Rainbows) == "table" and Rainbows or {}
            for Key, Picker in Themes.Pickers do
                Picker:LoadRainbow(Themes.Rainbows[Key])
            end
            Wake()
            return true
        end

        function Themes:LoadPreset(Name)
            return Themes:LoadPalette(Themes.Presets[Name], Name)
        end
    end


    --Tweens
    do
        Tweens = {
            Default = TweenInfo.new(0.45, Enum.EasingStyle.Quad, Enum.EasingDirection.Out),
        }
    end


    --Assets
    do
        local Root = Folder

        if not isfolder(Root) then
            makefolder(Root)
        end

        --Fonts and themes are shared by every game, configs and extensions belong to the game you are in
        --It has no id yet when this runs very early, and without one every game would use the same folder
        local Early = os.clock()
        while game.GameId == 0 and game.PlaceId == 0 and os.clock() - Early < 10 do
            task.wait()
        end
        local GameId = game.GameId ~= 0 and game.GameId or game.PlaceId
        local GameRoot = Root .. "/games/" .. string.format("%.0f", GameId)

        local Folders = {
            Fonts = Root .. "/Fonts",
            MenuFonts = Root .. "/Fonts/menu",
            EspFonts = Root .. "/Fonts/esp",
            Themes = Root .. "/themes",
            LastTheme = Root .. "/theme.txt",
            Game = GameRoot,
            Configs = GameRoot .. "/Configs",
            AutoConfig = GameRoot .. "/autoload.txt",
            Extensions = GameRoot .. "/Extensions"
        }

        for _, Path in ipairs({ Folders.Fonts, Folders.MenuFonts, Folders.EspFonts, Folders.Themes, Root .. "/games", GameRoot, Folders.Configs, Folders.Extensions }) do
            if not isfolder(Path) then
                makefolder(Path)
                --Themes saved before the folder had this name come along
                if Path == Folders.Themes and isfolder(Root .. "/Themes") then
                    for _, File in listfiles(Root .. "/Themes") do
                        local Item = File:match("([^/\\]+%.json)$")
                        if Item and not isfile(Path .. "/" .. Item) then
                            writefile(Path .. "/" .. Item, readfile(File))
                        end
                    end
                end
            end
        end


        --The first versions had one extensions folder for every game. Nothing reads it, so an empty one goes away
        pcall(function()
            local Old = Root .. "/Extensions"
            if isfolder(Old) and #listfiles(Old) == 0 then
                delfolder(Old)
            end
        end)


        Assets = {}
        Assets.Folders = Folders


        --Downloads
        --Everything that isn't installed yet is downloaded at once. After 10 seconds the menu opens without what's missing,
        --and that is tried again the next time
        local Deadline = os.clock() + 10

        local function WaitFor(Callbacks)
            local Left = #Callbacks
            for _, Callback in Callbacks do
                task.spawn(function()
                    pcall(Callback)
                    Left = Left - 1
                end)
            end
            while Left > 0 and os.clock() < Deadline do
                task.wait()
            end
        end

        local function IsFont(Data)
            if type(Data) ~= "string" or #Data < 1000 then
                return false
            end
            local Start = Data:sub(1, 4)
            return Start == "\0\1\0\0" or Start == "OTTO" or Start == "true"
        end

        -- MSSansSerifBitmapBold with the characters it didn't have (/ . , ? and more), Roblox drew those in a blurry font
        local BoldFont = "AAEAAAAKAIAAAwAgT1MvMo0Ad9oAAAEoAAAAYGNtYXAFnwR1AAADEAAAAJJnbHlmKhKZMAAABGwAABoEaGVhZCtskuYAAACsAAAANmhoZWEejgkdAAAA5AAAACRobXR4kU0S5AAAAYgAAAGIbG9jYVAdSVsAAAOkAAAAxm1heHAAagA+AAABCAAAACBuYW1lDZthswAAHnAAAAb8cG9zdAGcAMwAACVsAAAAIAABAAAAAQAAtidTEV8PPPUAAhAAAAAAANT4qOEAAAAA512RZv6M/RcRdA6LAAAACAACAAAAAAAAAAEAAA6L/RgAABLo/oz4uhF0AAEAAAAAAAAAAAAAAAAAAABiAAEAAABiADwABwAAAAAAAgAAAAAAAAAAAAAAAAAAAAAAAgebAZAABQAECAAIAAAA/owIAAgAAAAIAADMAzMAAAAABAAAAAAAAAAAAAABAAAAAAAAAAAAAAAARlNUUgBAACAAfg0X/RgAAA6LAugAAAABAAAAAAi6DRcAAAAgAAAF0QAAAAAAAARdAAAEXQAABF0AAAuiAAAKLgAADRcAAAouAAAF0QAABdEAAAdFAXQKLgAAB0UAAAouAAAKLgAACi4AAAouAAAKLgAACi4AAAouAAAKLgAABF0AAAXRAAARdAAADRcAAAouAAALogAAC6IAAAouAAAKLgAAC6IAAAuiAAAEXQAACLoAAAuiAAAKLgAADRcAAAuiAAALogAAC6IAAAuiAAALogAACi4AAAouAAALogAADRcAABLoAAANFwAADRcAAA0XAAAF0QAABdEAAAouAAAF0QAACi4AAAouAAAKLgAACi4AAAouAAAF0QAACi4AAAouAAAEXQAABF0AAAouAAAEXQAADRcAAAouAAAKLgAACi4AAAouAAAF0QAACLoAAAXRAAAKLgAACi4AAA0XAAAIugAACLr+jAi6AAAHRQAAB0UAAAuiAAAIugF0BF0BdAdGAXQKLwF0BdEBdAdGAXQIugF0Ci8BdAovAXQKLwF0Ci8BdAi6AXQKLwAABF0BdAAAAAIAAAADAAAAFAADAAEAAAAUAAQAfgAAABAAEAADAAAALwA7AD8AWwBfAHsAfv//AAAAIAAwADwAQABcAGAAfP//AAD/3AAf/9gAAP/WAAAAAQAQAAAAAAAAACgAAAAsAAAAAwAEAFQABQAGAAcACABVAAkACgBWAFcAWAALAFkAWgBfADQANQBgAGEAUgBTAAAAAAAyADIAMgAyAEYAgAC4ASIBUwFtAYYBlAG2AckB/AItAlUCfQKrAs0DAwMxA0UDYAOvA90EBwQsBFQEbASBBKkEwQTNBOYFHAUrBU8FcwWVBbQF4gYHBjgGSwZkBo8GxgcOBzkHbweCB5UHtAfIB+0IDAgxCFAIewiTCLgI0wjnCPwJJgkyCU0JZQmHCaYJxQnUCgsKJAo9ClwKgQqlCsgK7AsSCzcLVgtrC3kLlwu1C8sL2Av9DDoMUAyNDMIM5wz0DQIAAAAFAAAAAA0XDRcAAwAHAAsAEgAWAAABESERAREhEQERIREBESEiBwYVAREhEQaL/esEKvvWAhX96wQq/evdmp77ig0XAdsCFf3rAnACFP3sAmwCFP3sAm8CEZqd2vbaDRfy6QAAAgAAAAAC6A0XAAMABwAAMREhEQERIREC6P0YAugBdP6MAugKL/XRAAIAAAAACi4NFwADAB8AAAERIREBESERIREhESERIREhESERIREhESERIREhESERBdH+jP0X/owBdP6MAXQC6QF0AukBdP6MAXT+jP0X/owEXQRd+6P7owLoAXUEXQF0Aun9FwLp/Rf+jPuj/ov9GALo/RgAAQAA/owIug0XAB8AAAERIREhESERIREhESERIREhESERIREhESERIREhESERAuj+jP6MAuj+jP6MAXQBdALpAXQBdf0XAXQBdf6L/oz+jAF0AXQBdALpAXQC6QF0AXX+i/6M/oz9F/6M/Rf+jP6MAAUAAAAAC6INFwADAA8AEwAvADsAAAERIREBESERIREhESERIREBESERAREhESERIREhESERIREhESERIREhESERIREhEQERIREhESERIREhEQi6/ov+jP6MAXQEXQF0/oz6L/6L/RgBdAF0AXUBdAF0AXUC6P6M/oz+i/6M/oz+i/6M/owBdARdAXT+jAF0AXT+jP6MAXQBdAF1/ov+jP6MCi4BdP6M90YBdAF1AXQBdAF1AXQBdP6M/oz+i/6M/oz+i/6MB0YBdAF0AXX+i/6M/owAAgAAAAAIug0XAAMAGQAAAREhEQERIREhESERIREhESERIREhESERIREEXf6L/oz+jAF0/owBdALpAXT+jARd/osBdQF0Aun9F/6MAXQEXQLpAugBdf6L/Rj9F/6M/Rf+jAABAAD9GARdDRcACwAAAREhESERIREhESERAXT+jAF0Aun+iwF1/RgBdA0WAXX+i/Lq/owAAQAA/RgEXQ0XAAsAABERIREhESERIREhEQF0/owC6AF1/ov9GAF0DRYBdf6L8ur+jAABAXQEXQXRBdEAAwAAAREhEQF0BF0EXQF0/owAAgAAAAAIug0XAAMADwAAAREhEQERIREhESERIREhEQXR/Rf+jP6MAXQF0QF1/osBdAou9dL+jAF0Ci4Bdf6L9dL+jAABAAAAAAXRDRcABwAAIREhESERIREC6P0YAugC6QouAXQBdfLpAAEAAAAACLoNFwAdAAAxESERIREhESERIREhESERIREhESERIREhESERIREBdAF0AXUBdP0X/RgBdAXRAXX+i/6M/oz+iwXSAugBdQF0AXQEXf6MAXQBdf6L+6P+jP6M/ov+jP6MAAEAAAAACLoNFwAbAAAhESERIREhESERIREhESERIREhESERIREhESERAXT+jALoAun9FwLp/Rf9GAF0BdEBdf6LAXX+iwF0AXT+jARdAXQEXf6MAXQBdf6L+6P+jPuj/owAAgAAAAAIug0XAAMAEwAAAREhEQERIREhESERIREhESERIREEXf6LAXX7owF0AXQBdQLoAXX+iwRdAXT+jPujAugC6QLpAugBdfdG/ov9GAABAAAAAAi6DRcAFQAAIREhESERIREhESERIREhESERIREhEQF0/owC6ALp/Rf9GAi6+i4EXQF1/osBdAF0/owF0f6MB0b+i/0Y/ov6L/6MAAIAAAAACLoNFwADABcAAAERIREBESERIREhESERIREhESERIREhEQXR/Rf+jP6MAXQF0QF1/Rf9FwRdAXX+iwF0BF37o/6MAXQKLgF1/ov+jAF0+6P+jPuj/owAAQAAAAAIug0XABEAACERIREhESERIREhESERIREhEQF0AXQBdQF0+i8Iuv6L/oz+jARdAugC6QF0AXX9F/0X/Rj7owADAAAAAAi6DRcAAwAHABsAAAERIREBESERAREhESERIREhESERIREhESERIREF0f0XAun9F/6M/owBdP6MAXQF0QF1/osBdf6LAXQEXfujBdEEXfuj+LsBdARdAXQEXQF1/ov7o/6M+6P+jAACAAAAAAi6DRcAAwAXAAABESERAREhESERIREhESERIREhESERIREF0f0X/oz+jALoAun7o/6MAXQF0QF1/osHRQRd+6P4uwF0AXT+jARdAXQEXQF1/ov10v6MAAIAAAAAAugIugADAAcAADERIREBESERAuj9GALoAXT+jAdFAXX+iwACAAD+jARdCLoABwALAAARESERIREhEQERIREBdALp/ov+jALp/owBdAF0/oz+jAi5AXX+iwACAAD+jBAADRcAAwAtAAABESERAREhESERIREhESERIREhESERIREhESERIREhESERIREhESERIREhESERCLr+i/0Y/Rf+jAF0AukHRQLpAXX10f6MAXQF0QF1/ov+jPuj/oz+iwF1AXQHRgRdAuj9GPovAXQC6AXSAugBdf6L/Rj6LgF1AugBdfujBF0BdAF0/oz+jPou/oz+jP6MAAIAAAAAC6INFwADABcAAAERIREBESERIREhESERIREhESERIREhEQdF/Rj7owF0AXQBdQLoAXUBdAF0/Rj6LgRdAuj9GPujAugEXQLpAun9F/0X+6P9GALo/RgAAwAAAAAIug0XAAMABwATAAABESERAREhEQERIREhESERIREhEQXR/RcC6f0X/RgHRQF1/osBdf6LAXQEXfujBdEEXfuj+LsNF/6L+6P+jPuj/owAAQAAAAAKLg0XABMAACERIREhESERIREhESERIREhESERAXT+jAF0B0YBdP0X+6MEXQLp/owBdAouAXX+i/6MAXT10gF0/oz+jAACAAAAAAouDRcABwATAAABESERIREhEQERIREhESERIREhEQXRAXT+jP0X/RgHRQF1AXT+jP6LAXQBdAdGAXT10v6MDRf+i/6M+Lr+jP6MAAEAAAAACLoNFwALAAAxESERIREhESERIREIuvouBF37owXSDRf+i/uj/oz7o/6MAAEAAAAACLoNFwAJAAAxESERIREhESERCLr6LgRd+6MNF/6L+6P+jPovAAEAAAAACi4NFwAVAAAhESERIREhESERIREhESERIREhESERAXT+jAF0B0YBdP0X+6MC6QF0/RgF0QF0Ci4Bdf6L/owBdPXSAXQC6QF0+LsAAQAAAAAKLg0XAAsAADERIREhESERIREhEQLoBF0C6f0X+6MNF/ouBdLy6QXR+i8AAQAAAAAC6A0XAAMAADERIREC6A0X8ukAAQAAAAAHRQ0XAAsAACERIREhESERIREhEQF0/owC6AF1Auj+jAF0Aun9Fwuj9F3+jAABAAAAAAouDRcAHwAAMREhESERIREhESERIREhESERIREhESERIREhESERIREC6AF1AXQC6f6L/oz+jAF0AXQBdQF0/Rf+jP6M/osNF/0XAXQBdf6L/oz+jP0X/oz+i/6M/owBdAF0AXX7owABAAAAAAi6DRcABQAAMREhESERAugF0g0X9F3+jAABAAAAAAuiDRcAEwAAMREhESERIREhESERIREhESERIREC6AF1AugBdQLo/Rj+i/0Y/osNF/0X/RcC6QLp8ukEXf0XAun7owABAAAAAAouDRcAEwAAMREhESERIREhESERIREhESERIREC6AF1AXQBdALp/Rf+jP6M/osNF/6L/Rj9FwdG8ukBdALpAXT6LwACAAAAAAouDRcAAwAPAAABESERAREhESERIREhESERB0X7o/6M/owBdAdGAXT+jAF0Ci710v6MAXQKLgF1/ov10v6MAAIAAAAACi4NFwADAA0AAAERIREBESERIREhESERB0X7o/0YCLoBdP6M+i4HRQRd+6P4uw0X/ov7o/6M+i8AAgAA/owKLg0XAAcAFwAAAREhESERIREBESERIREhESERIREhESERBdH+jALo+6MEXfov/owBdAdGAXT+jAF0AXQBdAF1B0X10v0YAXQBdAouAXX+i/XS/oz+jAACAAAAAAouDRcAAwARAAABESERAREhESERIREhESERIREHRfuj/RgIugF0/owBdP0X+6MHRQRd+6P4uw0X/ov7o/6M+i8F0fovAAEAAAAACLoNFwAbAAAhESERIREhESERIREhESERIREhESERIREhESERAXT+jALoAun7o/6MAXQF0QF1/Rf9FwRdAXX+iwF0AXT+jARdAXQEXQF1/ov+jAF0+6P+jPuj/owAAQAAAAAIug0XAAcAACERIREhESERAuj9GAi6/RcLogF1/ov0XgABAAAAAAouDRcACwAAIREhESERIREhESERAXT+jALoBF0C6f6MAXQLo/RdC6P0Xf6MAAEAAAAAC6INFwAXAAAhESERIREhESERIREhESERIREhESERIREEXf6L/oz+jALoAXUC6AF1Auj+jP6M/osC6ALpBF0C6f0X+6MEXQLp/Rf7o/0X/RgAAQAAAAARdA0XAB8AACERIREhESERIREhESERIREhESERIREhESERIREhESERBF3+i/6M/owC6AF1AugC6QLpAXQC6f6M/ov+jP0X/RcC6ALpBF0C6f0X+6MEXfujBF0C6f0X+6P9F/0YAuj9GAABAAAAAAuiDRcAKwAAMREhESERIREhESERIREhESERIREhESERIREhESERIREhESERIREhESERIREBdAF0AXX+i/6M/owC6AF1AugBdQLo/oz+jP6LAXUBdAF0/Rj+i/0Y/osC6AF1AXQBdAF1AXQC6f0X/owBdALp/Rf+jP6L/oz+jP6L/RgC6AF1/ov9GAABAAAAAAuiDRcAFwAAIREhESERIREhESERIREhESERIREhESERBF3+i/6M/owC6AF1AugBdQLo/oz+jP6LB0UBdQF0Aun9F/6MAXQC6f0X/oz+i/i7AAEAAAAAC6INFwAfAAAxESERIREhESERIREhESERIREhESERIREhESERIREhEQF0AXQBdQF0AXQBdfdGC6L+jP6M/ov+jP6M/osIugLoAXUBdAF0AXUBdAF0AXX9F/6M/ov+jP6M/ov+jP6MAAEAAP0YBF0NFwAHAAARESERIREhEQRd/osBdf0YD//+i/Lq/owAAQAA/RgEXQ0XAAcAABERIREhESERAXT+jARd/RgBdA0WAXXwAQABAAAKLgi6DosADwAAEREhESERIREhESERIREhEQF0AXQC6QF0AXX9F/0XCi4BdAF1AXT+jP6L/owBdP6MAAEAAAouBF0NFwAHAAABESERIREhEQF0/owC6AF1Ci4BdAF1/ov+jAACAAAAAAi6CLoAAwARAAABESERAREhESERIREhESERIREF0f0X/oz+jAF0BF37owXRAXUBdALp/Rf+jAF0AukBdAF0AXX+i/i7AAIAAAAACLoNFwADAA0AAAERIREBESERIREhESERBdH9F/0YAugEXQF1/osBdAXR+i/+jA0X+6P+i/ov/owAAQAAAAAIugi6ABMAACERIREhESERIREhESERIREhESERAXT+jAF0BdEBdf0X/RcC6QLp/osBdAXRAXX+i/6MAXT6LwF0/oz+jAACAAAAAAi6DRcAAwANAAABESERAREhESERIREhEQXR/Rf+jP6MAXQEXQLpAXQF0fov/owBdAXRAXUEXfLpAAIAAAAACLoIugADABUAAAERIREBESERIREhESERIREhESERIREF0f0X/oz+jAF0BdEBdfouAukC6f6LBdEBdP6M+i8BdAXRAXX+i/0Y/RcBdP6M/owAAQAAAAAEXQ0XAAsAADERIREhESERIREhEQF0Aun+iwF1/osLogF1/ov9GP6L+LsAAgAA/RgIugi6AAMAEQAAAREhEQERIREhESERIREhESERBdH9F/0YBdH7o/6MAXQHRv6LAXQF0fov+6QBdAF0AXQF0QF19dL+jAABAAAAAAi6DRcADQAAMREhESERIREhESERIREC6ARdAXX9F/6M/osNF/uj/ov4uwdF/oz6LwACAAAAAALoDRcAAwAHAAAxESERAREhEQLo/RgC6Ai690YLogF1/osAAgAA/RgC6A0XAAMABwAAEREhEQERIREC6P0YAuj9GAui9F4OigF1/osAAQAAAAAIug0XABcAADERIREhESERIREhESERIREhESERIREhEQLoAXUC6P6M/owBdAF0AXX9F/6M/osNF/ouAXX+i/6M/oz+i/6M/owBdAF0/RgAAQAAAAAC6A0XAAMAADERIREC6A0X8ukAAQAAAAALogi6AA0AADERIREhESERIREhESERCi4BdP0Y/ov9GP6LCLr+i/i7B0X4uwdF+LsAAQAAAAAIugi6AAsAADERIREhESERIREhEQdFAXX9F/6M/osIuv6L+LsHRf6M+i8AAgAAAAAIugi6AAMADwAAAREhEQERIREhESERIREhEQXR/Rf+jP6MAXQF0QF1/osBdAXR+i/+jAF0BdEBdf6L+i/+jAACAAD9GAi6CLoAAwANAAABESERAREhESERIREhEQXR/Rf9GAdFAXX+i/ujAXQF0fov+6QLov6L+i/+jP0YAAIAAP0YCLoIugADAA0AAAERIREBESERIREhESERBdH9FwLp+6P+jAF0B0YBdAXR+i/7pALoAXQF0QF19F4AAQAAAAAEXQi6AAUAADERIREhEQRd/osIuv6L+LsAAQAAAAAHRQi6AB8AACERIREhESERIREhESERIREhESERIREhESERIREhESERAXT+jALoAXX+i/6M/owBdARdAXT9GP6LAXUBdAF0/owBdAF0/owBdAF1AXQBdAF1/ov+jAF0/oz+jP6L/oz+jAABAAAAAARdC6IACwAAIREhESERIREhESERAXT+jALoAXX+iwF1AXQKLv0Y/ov6L/6MAAEAAAAACLoIugALAAAhESERIREhESERIREBdP6MAugBdQF0AukBdAdG+LoBdAXS90YAAQAAAAAIugi6AA8AACERIREhESERIREhESERIREC6P6M/owC6ALpAun+i/6MAugC6QLp/RcC6f0X/Rf9GAABAAAAAAuiCLoAEwAAIREhESERIREhESERIREhESERIREBdP6MAugBdQLoAXUC6P6M/Rf9GALoBdL9FwLp/RcC6fou/RgC6P0YAAEAAAAAB0UIugATAAAxESERIREhESERIREhESERIREhEQF0/owC6AF1Auj+jAF0/Rj+iwLoAukC6f0XAun9F/0X/RgC6P0YAAH+jP0YB0UIugARAAABESERIREhESERIREhESERIRH+jALo/owC6AF1Auj+jP6M/ov9GAF0BFwF0vouBdL6Lv6M/Rj+jAABAAAAAAdFCLoAEwAAMREhESERIREhESERIREhESERIREBdAF0AXX7owdF/oz+jP6LBF0C6AF1AXQBdAF1/Rf+jP6L/oz+jAABAAD+jAXRDosAEwAAAREhESERIREhESERIREhESERIREC6P6M/owBdAF0Aun+jP6LAXUBdP6MAXQF0QF0BdIBdP6M+i7+jPov/owAAQAA/owF0Q6LABMAABERIREhESERIREhESERIREhESERAXQBdP6M/owC6AF1AXT+jP6L/owBdAXRAXQF0gF0/oz6Lv6M+i/+jAABAAAIugouC6IADwAAEREhESERIREhESERIREhEQF0BF0BdALp/oz7o/6LCLoBdAF0/owBdP6M/owBdP6MAAIBdAi6CLoNFwADAAcAAAERIREhESERBdEC6fi6AukIugRd+6MEXfujAAEBdAi6BF0NFwADAAABESERAXQC6Qi6BF37owADAXQHRgdGC6MAAwAHAAsAAAERIREBESERAREhEQF0BdL7owLo+6MF0gdGAXT+jAF0AXX+iwF1AXT+jAADAXQBdAovCLoAAwAHAAsAAAERIREBESERAREhEQRdAun6Lgi7+i4C6QF0Aun9FwLpAXT+jAF0Aun9FwACAXT+jAXRAXQAAwAHAAABESERAREhEQF0Aun+jALo/owBdP6MAXQBdP6MAAEBdAAABF0BdAADAAAhESERAXQC6QF0/owABAF0AAAIug0XAAMABwALAA8AACERIREBESERAREhEQERIREBdALp/owC6P6MAun+iwLpAun9FwLpAuj9GALoAun9FwLpBF37owAHAXQAAAi6Ci8AAwAHAAsADwATABcAGwAAIREhEQERIREBESERAREhEQERIREBESERAREhEQXRAun7owLp+6MC6PujAun+jALo/owC6f6LAukBdP6MAXQBdf6LAXUBdP6MAXQBdP6MAXQBdf6LAXUBdP6MAXQBdf6LAAIBdALpCi8HRgADAAcAAAERIREBESERAXQIu/dFCLsC6QF0/owC6AF1/osABwF0AAAIugovAAMABwALAA8AEwAXABsAACERIREBESERAREhEQERIREBESERAREhEQERIREBdALp/owC6P6MAun+iwLp+6MC6fujAuj7owLpAXT+jAF0AXX+iwF1AXT+jAF0AXT+jAF0AXX+iwF1AXT+jAF0AXX+iwAGAXQAAAovDRcAAwAHAAsADwATABcAACERIREBESERAREhEQERIREBESERAREhEQRdAun9FwLp/osC6f6MAun3RQLp/owF0QF0/owC6QLo/RgC6AF1/osBdQRd+6MC6QF0/owBdAF0/owABAF0AAAIug0XAAMABwALAA8AACERIREBESERAREhEQERIREF0QLp+6MC6fujAuj7owLpAun9FwLpAuj9GALoAun9FwLpBF37owABAAD9Fwov/owAAwAAEREhEQov/RcBdf6LAAEBdP6MBF0NFwADAAABESERAXQC6f6MDovxdQAAACABhgABAAAAAAAAABIAAAABAAAAAAABABIAEgABAAAAAAACAAcAJAABAAAAAAADAB0AKwABAAAAAAAEABoASAABAAAAAAAFAAsAYgABAAAAAAAGABIAbQABAAAAAAAHADwAfwABAAAAAAAIABYAuwABAAAAAAAJAAMA0QABAAAAAAAKAC8A1AABAAAAAAAMAEQBAwABAAAAAAANACgBRwABAAAAAAAOAC4BbwABAAAAAAATACkBnQABAAAAAAEAAAwBxgADAAEECQAAACQB0gADAAEECQABACQB9gADAAEECQACAA4CGgADAAEECQADADoCKAADAAEECQAEADQCYgADAAEECQAFABYClgADAAEECQAGACQCrAADAAEECQAHAHgC0AADAAEECQAIACwDSAADAAEECQAJAAYDdAADAAEECQAKAF4DegADAAEECQAMAIgD2AADAAEECQANAFAEYAADAAEECQAOAFwEsAADAAEECQATAFIFDAADAAEECQEAABgFXkNvcHlyaWdodCBsb3UgMjAxN01TIFNhbnMgU2VyaWYgQm9sZFJlZ3VsYXJGb250U3RydWN0IE1TIFNhbnMgU2VyaWYgQm9sZE1TIFNhbnMgU2VyaWYgQm9sZCBSZWd1bGFyVmVyc2lvbiAxLjBNUy1TYW5zLVNlcmlmLUJvbGRGb250U3RydWN0IGlzIGEgdHJhZGVtYXJrIG9mIEZTSSBGb250U2hvcCBJbnRlcm5hdGlvbmFsIEdtYkhodHRwOi8vZm9udHN0cnVjdC5jb20vbG910k1TIFNhbnMgU2VyaWYgQm9sZNMgd2FzIGJ1aWx0IHdpdGggRm9udFN0cnVjdApodHRwOi8vZm9udHN0cnVjdC5jb20vZm9udHN0cnVjdGlvbnMvc2hvdy8xMzg0ODYyL21zLXNhbnMtc2VyaWYtYm9sZENyZWF0aXZlIENvbW1vbnMgQXR0cmlidXRpb24gU2hhcmUgQWxpa2VodHRwOi8vY3JlYXRpdmVjb21tb25zLm9yZy9saWNlbnNlcy9ieS1zYS8zLjAvRml2ZSBiaWcgcXVhY2tpbmcgemVwaHlycyBqb2x0IG15IHdheCBiZWRBd29BY1ZGaVhBPT0AQwBvAHAAeQByAGkAZwBoAHQAIABsAG8AdQAgADIAMAAxADcATQBTACAAUwBhAG4AcwAgAFMAZQByAGkAZgAgAEIAbwBsAGQAUgBlAGcAdQBsAGEAcgBGAG8AbgB0AFMAdAByAHUAYwB0ACAATQBTACAAUwBhAG4AcwAgAFMAZQByAGkAZgAgAEIAbwBsAGQATQBTACAAUwBhAG4AcwAgAFMAZQByAGkAZgAgAEIAbwBsAGQAIABSAGUAZwB1AGwAYQByAFYAZQByAHMAaQBvAG4AIAAxAC4AMABNAFMALQBTAGEAbgBzAC0AUwBlAHIAaQBmAC0AQgBvAGwAZABGAG8AbgB0AFMAdAByAHUAYwB0ACAAaQBzACAAYQAgAHQAcgBhAGQAZQBtAGEAcgBrACAAbwBmACAARgBTAEkAIABGAG8AbgB0AFMAaABvAHAAIABJAG4AdABlAHIAbgBhAHQAaQBvAG4AYQBsACAARwBtAGIASABoAHQAdABwADoALwAvAGYAbwBuAHQAcwB0AHIAdQBjAHQALgBjAG8AbQAvAGwAbwB1IBwATQBTACAAUwBhAG4AcwAgAFMAZQByAGkAZgAgAEIAbwBsAGQgHQAgAHcAYQBzACAAYgB1AGkAbAB0ACAAdwBpAHQAaAAgAEYAbwBuAHQAUwB0AHIAdQBjAHQACgBoAHQAdABwADoALwAvAGYAbwBuAHQAcwB0AHIAdQBjAHQALgBjAG8AbQAvAGYAbwBuAHQAcwB0AHIAdQBjAHQAaQBvAG4AcwAvAHMAaABvAHcALwAxADMAOAA0ADgANgAyAC8AbQBzAC0AcwBhAG4AcwAtAHMAZQByAGkAZgAtAGIAbwBsAGQAQwByAGUAYQB0AGkAdgBlACAAQwBvAG0AbQBvAG4AcwAgAEEAdAB0AHIAaQBiAHUAdABpAG8AbgAgAFMAaABhAHIAZQAgAEEAbABpAGsAZQBoAHQAdABwADoALwAvAGMAcgBlAGEAdABpAHYAZQBjAG8AbQBtAG8AbgBzAC4AbwByAGcALwBsAGkAYwBlAG4AcwBlAHMALwBiAHkALQBzAGEALwAzAC4AMAAvAEYAaQB2AGUAIABiAGkAZwAgAHEAdQBhAGMAawBpAG4AZwAgAHoAZQBwAGgAeQByAHMAIABqAG8AbAB0ACAAbQB5ACAAdwBhAHgAIABiAGUAZABBAHcAbwBBAGMAVgBGAGkAWABBAD0APQADAAAAAAAAAZkAzAAAAAAAAAAAAAAAAAAAAAAAAAAA"

        local function Decode(Text)
            local Values = {}
            for Index, Byte in { string.byte("ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/", 1, -1) } do
                Values[Byte] = Index - 1
            end
            local Parts = {}
            for Index = 1, #Text, 4 do
                local A, B, C, D = string.byte(Text, Index, Index + 3)
                local Value = Values[A] * 262144 + Values[B] * 4096 + (Values[C] or 0) * 64 + (Values[D] or 0)
                local Part = string.char(Value // 65536, Value // 256 % 256, Value % 256)
                table.insert(Parts, Values[D] and Part or Part:sub(1, Values[C] and 2 or 1))
            end
            return table.concat(Parts)
        end

        do
            local Sources = {
                [Folders.MenuFonts] = {
                    Url = "https://raw.githubusercontent.com/dacces/HolyFonts/main/",
                    Files = { "MSSansSerifBitmap", "JetBrainsMono-Regular" }
                },
                [Folders.EspFonts] = {
                    Url = "https://raw.githubusercontent.com/Collinbarr/lukewarm-soup-tribunal/main/assets/",
                    Files = { "minecraftia", "tahomapixel", "proggysmall", "smallestpixel", "04b03", "tahomathin" }
                }
            }

            --They used to be one folder up
            for _, File in { "MSSansSerifBitmap.ttf", "JetBrainsMono-Regular.ttf", "MSSansSerifBitmap.font", "JetBrainsMono.font" } do
                local Old, New = Folders.Fonts .. "/" .. File, Folders.MenuFonts .. "/" .. File
                pcall(function()
                    if isfile(Old) then
                        if not isfile(New) then
                            writefile(New, readfile(Old))
                        end
                        delfile(Old)
                    end
                end)
            end

            pcall(function()
                local File = Folders.MenuFonts .. "/MSSansSerifBitmapBoldFull.ttf"
                local Data = Decode(BoldFont)
                if not isfile(File) or readfile(File) ~= Data then
                    writefile(File, Data)
                end
                for _, Folder in { Folders.Fonts, Folders.MenuFonts } do
                    if isfile(Folder .. "/MSSansSerifBitmapBold.ttf") then
                        delfile(Folder .. "/MSSansSerifBitmapBold.ttf")
                    end
                end
            end)

            local Downloads = {}
            for Path, Source in Sources do
                for _, Name in Source.Files do
                    local File = Path .. "/" .. Name .. ".ttf"
                    local Success, Data = pcall(function()
                        return isfile(File) and readfile(File)
                    end)
                    if not (Success and IsFont(Data)) then
                        table.insert(Downloads, function()
                            for _ = 1, 3 do
                                local Loaded, Body = pcall(game.HttpGet, game, Source.Url .. Name .. ".ttf")
                                if Loaded and IsFont(Body) then
                                    writefile(File, Body)
                                    return
                                end
                                task.wait(0.5)
                            end
                        end)
                    end
                end
            end
            WaitFor(Downloads)
        end


        --Fonts
        do
            local Fonts = {}

            local FontPath = Folders.MenuFonts

            local RegularPath = FontPath .. "/MSSansSerifBitmap.ttf"
            local BoldPath = FontPath .. "/MSSansSerifBitmapBoldFull.ttf"
            local MonoPath = FontPath .. "/JetBrainsMono-Regular.ttf"


            --Roblox's own font when it could not be downloaded
            local function LoadFamily(Name, Faces, Fallback)
                local Loaded, Asset = pcall(function()
                    for _, Face in Faces do
                        Face.style = "Normal"
                        Face.assetId = getcustomasset(Face.assetId)
                    end
                    local Path = FontPath .. "/" .. Name .. ".font"
                    writefile(Path, HttpService:JSONEncode({ name = Name, faces = Faces }))
                    return getcustomasset(Path)
                end)
                if Loaded and Asset then
                    return Asset
                end
                warn("using a default font instead of " .. Name .. ", it could not be installed")
                return Font.fromEnum(Fallback).Family
            end

            local FontAsset = LoadFamily("MSSansSerifBitmap", {
                { name = "Regular", weight = 400, assetId = RegularPath },
                { name = "Bold", weight = 700, assetId = BoldPath }
            }, Enum.Font.Arial)
            local MonoAsset = LoadFamily("JetBrainsMono", {
                { name = "Regular", weight = 400, assetId = MonoPath }
            }, Enum.Font.RobotoMono)

            Fonts["Regular"] = Font.new(FontAsset, Enum.FontWeight.Regular, Enum.FontStyle.Normal)
            Fonts["Bold"] = Font.new(FontAsset, Enum.FontWeight.Bold, Enum.FontStyle.Normal)
            Fonts["Mono"] = Font.new(MonoAsset, Enum.FontWeight.Regular, Enum.FontStyle.Normal)

            do
                local ProbeGui = Instance.new("ScreenGui")
                ProbeGui.Enabled = false
                ProbeGui.Parent = LocalPlayer:WaitForChild("PlayerGui")

                local Probes = {}
                for _, Weight in ipairs({ "Regular", "Bold", "Mono" }) do
                    local Probe = Instance.new("TextLabel")
                    Probe.FontFace = Fonts[Weight]
                    Probe.Text = "spectralhook"
                    Probe.TextSize = 11
                    Probe.Parent = ProbeGui
                    table.insert(Probes, Probe)
                end

                --The pictures the menu uses come along
                for _, Id in { "rbxassetid://115575573858247", "rbxassetid://4796133259" } do
                    table.insert(Probes, Id)
                end

                WaitFor({
                    function()
                        ContentProvider:PreloadAsync(Probes)
                    end
                })
                ProbeGui:Destroy()
            end


            Assets.Fonts = Fonts
        end

    end


    --Library
    do
        Library = {
            Themes = Themes,
            Components = Components,
            Flags = Flags,
            Tweens = Tweens,
            Assets = Assets
        }

        -- Roblox only draws four CanvasGroups inside each other, a fifth shows up as a white box.
        -- Past that depth a clipped Frame is used, which shows and hides without the fade
        function Library:Group(Parent)
            local Depth = 0
            local Ancestor = Parent
            while Ancestor do
                if Ancestor:IsA("CanvasGroup") then
                    Depth = Depth + 1
                end
                Ancestor = Ancestor.Parent
            end
            if Depth < 4 then
                return Instance.new("CanvasGroup")
            end
            local Frame = Instance.new("Frame")
            Frame.ClipsDescendants = true
            return Frame
        end

        function Library:SetGroup(Object, Transparency)
            if Object:IsA("CanvasGroup") then
                Object.GroupTransparency = Transparency
            else
                Object.Visible = Transparency < 1
            end
        end

        function Library:GetGroup(Object)
            if Object:IsA("CanvasGroup") then
                return Object.GroupTransparency
            end
            return Object.Visible and 0 or 1
        end

        function Library:Animate(Object, Info, Properties, Previous)
            if Previous then
                Previous:Cancel()
            end
            if Properties.GroupTransparency and not Object:IsA("CanvasGroup") then
                local Transparency = Properties.GroupTransparency
                Properties.GroupTransparency = nil
                -- When it also shrinks, it stays visible until that is done
                if Transparency < 1 or next(Properties) == nil then
                    Library:SetGroup(Object, Transparency)
                end
            end
            local Tween = TweenService:Create(Object, Info, Properties)
            Tween:Play()
            return Tween
        end

        function Library:RefreshLayout(Target)
            if not Target then
                return
            end

            task.spawn(function()
                RunService.RenderStepped:Wait()
                RunService.RenderStepped:Wait()
                if not Target or not Target.Parent then
                    return
                end

                local Nodes = {}
                local Descendants = Target:GetDescendants()
                for Index = #Descendants, 1, -1 do
                    local Object = Descendants[Index]
                    if Object:IsA("GuiObject") and Object.AutomaticSize ~= Enum.AutomaticSize.None then
                        table.insert(Nodes, Object)
                    end
                end
                if Target:IsA("GuiObject") and Target.AutomaticSize ~= Enum.AutomaticSize.None then
                    table.insert(Nodes, Target)
                end
                if #Nodes == 0 then
                    return
                end

                local Modes = {}
                for _, Object in ipairs(Nodes) do
                    Modes[Object] = Object.AutomaticSize
                    Object.AutomaticSize = Enum.AutomaticSize.None
                end

                RunService.RenderStepped:Wait()

                for _, Object in ipairs(Nodes) do
                    if Object.Parent then
                        Object.AutomaticSize = Modes[Object]
                    end
                end
            end)
        end

        -- Scrolling moves everything in a column, hidden rows too. What's closed waits in a hidden frame outside of it
        function Library:Park(Window, Object)
            local Parked = Window.Parked
            if not Parked then
                Parked = Instance.new("Frame")
                Parked.Name = "Parked"
                Parked.BackgroundTransparency = 1
                Parked.BorderSizePixel = 0
                Parked.Size = UDim2.fromOffset(250, 0)
                Parked.Visible = false
                Parked.Parent = Window.ScreenGui
                Window.Parked = Parked
            end
            Object.Parent = Parked
        end

        function Library:Window(Config)
            local Window = {
                Config = Config,
                Name = Config.Name,
                Tabs = {}
            }

            local Success, LastTheme = pcall(readfile, Assets.Folders.LastTheme)
            if Success and type(LastTheme) == "string" and LastTheme ~= "" then
                Library:Theme("Load", LastTheme)
            end

            Window.Bind = Config.Keybind
            Flags["UI Bind"] = Window.Bind and Window.Bind.Name or nil

            Panels.Main:Window(Window)
            Panels.Main:Watermark(Window)
            Panels.Main:Keybinds(Window)
            Window.Notifications = Panels.Main:Notifications(Window)
            Window:SetOpen(Config.Open ~= false)

            function Window:SetBind(Key)
                if Key ~= nil and typeof(Key) ~= "EnumItem" then
                    Key = nil
                end
                Window.Bind = Key
                Flags["UI Bind"] = Key and Key.Name or nil
            end

            Components["UI Bind"] = {
                Get = function()
                    return Window.Bind and Window.Bind.Name or nil
                end,
                Set = function(Value)
                    local Key
                    if typeof(Value) == "EnumItem" then
                        Key = Value
                    elseif type(Value) == "string" then
                        local Success, Found = pcall(function()
                            return Enum.KeyCode[Value]
                        end)
                        if Success and Found then
                            Key = Found
                        else
                            Success, Found = pcall(function()
                                return Enum.UserInputType[Value]
                            end)
                            if Success and Found then
                                Key = Found
                            end
                        end
                    end
                    if Key then
                        Window:SetBind(Key)
                    end
                end
            }

            function Window:Tab(TabConfig)
                local Tab = {
                    Name = TabConfig.Name,
                    Window = self,
                    Selected = false,
                    SubTabs = {}
                }

                table.insert(self.Tabs, Tab)
                Panels.Main:Tab(self, Tab, TabConfig)

                return Tab
            end

            function Window:BottomTab(TabConfig)
                local Tab = {
                    Name = TabConfig.Name,
                    Window = self,
                    Selected = false,
                    SubTabs = {}
                }

                table.insert(self.Tabs, Tab)
                Panels.Main:BottomTab(self, Tab, TabConfig)

                return Tab
            end

            function Window:Notify(Value, Duration)
                return Window.Notifications:Send(Value, Duration)
            end

            function Window:BuiltInTab(TabConfig)
                local Tab = {
                    Name = TabConfig.Name,
                    Window = self,
                    Selected = false,
                    BuiltIn = true,
                    SubTabs = {}
                }

                table.insert(self.Tabs, Tab)
                Panels.Main:BottomTab(self, Tab, TabConfig)

                return Tab
            end

            Panels.Pages:Extensions(Window)
            Panels.Pages:Configs(Window)
            Library:RefreshLayout(Window.ScreenGui)

            return Window
        end

        --Text effects
        do
            local Active = {}
            local Connection

            local function Rainbow(Time)
                local Points = {}
                for Index = 0, 6 do
                    Points[Index + 1] = ColorSequenceKeypoint.new(Index / 6, Color3.fromHSV((Index / 6 * 0.7 - Time * 0.35) % 1, 0.65, 1))
                end
                return ColorSequence.new(Points)
            end

            local function Step()
                local Time = os.clock()
                local Wave = 0.5 + 0.5 * math.sin(Time * 3)

                for Effect in pairs(Active) do
                    local Label = Effect.Label
                    if not Label.Parent then
                        Active[Effect] = nil
                        continue
                    end

                    local Mode = Effect.Mode
                    Effect.Gradient.Enabled = Mode == "rainbow"
                    Effect.Glow.Enabled = Mode == "glow"
                    Effect.Outline.Color = Mode == "outline" and Effect.SecondColor or Themes.Default.Outline.TextOut

                    if Mode == "rainbow" then
                        Label.TextColor3 = Color3.new(1, 1, 1)
                        Effect.Gradient.Color = Rainbow(Time)
                    elseif Mode == "pulse" then
                        Label.TextColor3 = Effect.Color:Lerp(Effect.SecondColor, Wave)
                    else
                        Label.TextColor3 = Effect.Color
                    end

                    if Mode == "glow" then
                        Effect.Glow.Color = Effect.SecondColor
                        Effect.Glow.Transparency = 0.85 - 0.45 * Wave
                    end
                end

                if not next(Active) and Connection then
                    Connection:Disconnect()
                    Connection = nil
                end
            end

            -- Modes: none, glow, outline, rainbow, pulse
            function Library:TextEffect(Label)
                local Effect = {
                    Label = Label,
                    Outline = Label:FindFirstChildOfClass("UIStroke"),
                    Mode = "none",
                    Color = Label.TextColor3,
                    SecondColor = Color3.new(1, 1, 1)
                }

                if not Effect.Outline then
                    Effect.Outline = Instance.new("UIStroke")
                    Effect.Outline.LineJoinMode = Enum.LineJoinMode.Miter
                    Effect.Outline.Name = "Outline"
                    Effect.Outline.Parent = Label
                end

                Effect.Glow = Instance.new("UIStroke")
                Effect.Glow.Name = "Glow"
                Effect.Glow.LineJoinMode = Enum.LineJoinMode.Round
                Effect.Glow.Thickness = 4
                Effect.Glow.Enabled = false
                pcall(function()
                    Effect.Glow.ZIndex = -1
                end)
                Effect.Glow.Parent = Label

                Effect.Gradient = Instance.new("UIGradient")
                Effect.Gradient.Name = "Rainbow"
                Effect.Gradient.Enabled = false
                Effect.Gradient.Parent = Label

                for _, Object in ipairs({ Label, Effect.Outline, Effect.Glow, Effect.Gradient }) do
                    Themes:Ignore(Object)
                end

                function Effect:Set(Mode, Color, SecondColor)
                    Effect.Mode = Mode or "none"
                    Effect.Color = Color or Effect.Color
                    Effect.SecondColor = SecondColor or Effect.SecondColor
                end

                function Effect:Destroy()
                    Active[Effect] = nil
                    for _, Object in ipairs({ Label, Effect.Outline, Effect.Glow, Effect.Gradient }) do
                        Themes:Ignore(Object, false)
                    end
                    Effect.Glow:Destroy()
                    Effect.Gradient:Destroy()
                    Effect.Outline.Color = Themes.Default.Outline.TextOut
                end

                Active[Effect] = true
                if not Connection then
                    Connection = RunService.RenderStepped:Connect(Step)
                end
                return Effect
            end
        end

        -- Every rainbow color moves in one loop, 60 times a second is as smooth as it gets for a color
        do
            local CycleTime = 5
            local Active = {}
            local Connection
            local Waited = 0

            local function Step(Delta)
                Waited = Waited + Delta
                if Waited < 1 / 61 then
                    return
                end
                local Passed = Waited
                Waited = 0
                for Picker, Hue in table.clone(Active) do
                    Hue = (Hue + Passed * Picker.RainbowSpeed / 100 / CycleTime) % 1
                    Active[Picker] = Hue
                    local Success, Problem = pcall(Picker.ShowRainbow, Picker, Hue)
                    if not Success then
                        Active[Picker] = nil
                        warn("stopped a rainbow color, " .. tostring(Problem))
                    end
                end
            end

            -- The same speed means the same color, however late it is turned on
            function Library:AddRainbow(Picker)
                Active[Picker] = os.clock() * Picker.RainbowSpeed / 100 / CycleTime % 1
                if not Connection then
                    Connection = RunService.PreRender:Connect(Step)
                end
            end

            function Library:RemoveRainbow(Picker)
                Active[Picker] = nil
                if Connection and not next(Active) then
                    Connection:Disconnect()
                    Connection = nil
                end
            end
        end

        -- Built-in themes are always listed first and can't be saved over or deleted
        function Library:IsDefaultTheme(Name)
            Name = tostring(Name or ""):lower()
            for _, Preset in ipairs(Themes.Order) do
                if Preset:lower() == Name then
                    return Preset
                end
            end
        end

        -- Theme code is plain text: "--theme name" first, then one color per line. It is only read, never run.
        -- A color that is rainbow has its speed, strength and brightness behind it
        local function ToThemeCode(Name, Palette, Rainbows)
            local Lines = { "--" .. Name }
            for _, Field in Themes.Fields do
                local Color = Themes:FromHex(Palette[Field.Key]) or Themes:FromHex(Themes.Presets.default[Field.Key])
                local Line = string.format('%s = "#%s"', Field.Key, Themes:Hex(Color))
                local Rainbow = type(Rainbows) == "table" and Rainbows[Field.Key]
                if type(Rainbow) == "table" then
                    Line = Line .. string.format(" rainbow %g %g %g", tonumber(Rainbow.Speed) or 100, tonumber(Rainbow.Sat) or 1, tonumber(Rainbow.Vib) or 1)
                end
                table.insert(Lines, Line)
            end
            return table.concat(Lines, "\n")
        end

        local function FromThemeCode(Code)
            local Name = Code:match("^%s*%-%-+[ \t]*([^\r\n]*)")
            Name = Name and Name:match("^(.-)%s*$")

            local Found, FoundRainbows = {}, {}
            for Key, Hex, Rest in Code:gmatch('([%a%.]+)["%]%s]*[=:]%s*"?#(%x%x%x%x%x%x)([^\r\n]*)') do
                Found[Key:lower()] = "#" .. Hex:upper()
                local Speed, Sat, Vib = Rest:match('^["%s]*rainbow%s+([%d%.]+)%s+([%d%.]+)%s+([%d%.]+)')
                if Speed then
                    FoundRainbows[Key:lower()] = { Speed = tonumber(Speed), Sat = tonumber(Sat), Vib = tonumber(Vib) }
                end
            end

            local Palette, Rainbows, Count = {}, {}, 0
            for _, Field in Themes.Fields do
                local Hex = Found[Field.Key:lower()]
                Count = Count + (Hex and 1 or 0)
                Palette[Field.Key] = Hex or Themes.Presets.default[Field.Key]
                Rainbows[Field.Key] = FoundRainbows[Field.Key:lower()]
            end
            return Name, Count > 0 and Palette or nil, Rainbows
        end

        -- Export returns the code for a theme. Import takes that code and returns the new theme's name,
        -- or false with "code", "name" or "exists" and the name it found.
        -- The picked theme is kept in one file for every game, so it's back wherever the menu is opened next
        local function KeepTheme(Name)
            pcall(writefile, Assets.Folders.LastTheme, Name)
            return true
        end

        function Library:Theme(Action, Name)
            local Folder = Assets.Folders.Themes

            if Action == "Import" then
                local NewName, Palette, Rainbows = FromThemeCode(tostring(Name or ""))
                if not Palette then
                    return false, "code"
                end
                if not NewName or NewName == "" or NewName == "." or NewName == ".." or NewName:find('[<>:"/\\|%?%*%c]') then
                    return false, "name"
                end
                for _, Existing in Library:Theme("List") do
                    if Existing:lower() == NewName:lower() then
                        return false, "exists", Existing
                    end
                end
                local Success = pcall(writefile, Folder .. "/" .. NewName .. ".json", HttpService:JSONEncode({ Version = 1, Colors = Palette, Rainbows = next(Rainbows) and Rainbows or nil }))
                return Success and NewName, "file"
            end

            -- Default lists the built-in themes, Custom the saved ones, List both
            if Action == "Default" then
                return table.clone(Themes.Order)
            end
            if Action == "List" or Action == "Custom" then
                local List = {}
                local Success, Files = pcall(listfiles, Folder)
                if Success and type(Files) == "table" then
                    for _, File in ipairs(Files) do
                        local Item = string.match(File, "([^/\\]+)%.json$")
                        if Item and not Library:IsDefaultTheme(Item) then
                            List[#List + 1] = Item
                        end
                    end
                end
                table.sort(List)
                if Action == "Custom" then
                    return List
                end
                for Index, Preset in ipairs(Themes.Order) do
                    table.insert(List, Index, Preset)
                end
                return List
            end

            Name = tostring(Name or ""):match("^%s*(.-)%s*$")
            local Preset = Library:IsDefaultTheme(Name)
            if Preset and Action == "Export" then
                return ToThemeCode(Preset, Themes.Presets[Preset])
            elseif Preset then
                return Action == "Load" and Themes:LoadPreset(Preset) and KeepTheme(Preset)
            end
            if Name == "" or Name == "." or Name == ".." or Name:find('[<>:"/\\|%?%*%c]') then
                return false
            end

            local Path = Folder .. "/" .. Name .. ".json"
            if Action == "Save" then
                local Colors, Rainbows = {}, {}
                for _, Field in ipairs(Themes.Fields) do
                    local Picker = Themes.Pickers[Field.Key]
                    Colors[Field.Key] = "#" .. Themes:Hex(Picker and Picker.Rainbow and Picker.Base or Themes:Get(Field.Key))
                    Rainbows[Field.Key] = Picker and Picker:GetRainbow()
                end
                local Success = pcall(writefile, Path, HttpService:JSONEncode({ Version = 1, Colors = Colors, Rainbows = next(Rainbows) and Rainbows or nil }))
                if Success then
                    Themes.Current = Name
                    KeepTheme(Name)
                end
                return Success
            end

            if not isfile(Path) then
                return false
            end
            if Action == "Load" or Action == "Export" then
                local Success, Data = pcall(function()
                    return HttpService:JSONDecode(readfile(Path))
                end)
                if not Success or type(Data) ~= "table" or type(Data.Colors) ~= "table" then
                    return false
                end
                if Action == "Export" then
                    return ToThemeCode(Name, Data.Colors, Data.Rainbows)
                end
                return Themes:LoadPalette(Data.Colors, Name, Data.Rainbows) and KeepTheme(Name)
            elseif Action == "Delete" then
                if Themes.Current == Name then
                    KeepTheme("default")
                end
                return (pcall(delfile, Path))
            end
            return false
        end

        -- Theme colors stay out of configs, those are per game and themes are the same everywhere
        local function IsThemeFlag(Flag)
            return type(Flag) == "string" and Flag:sub(1, 6) == "Theme_"
        end

        local function ReadConfig(Path)
            local Success, Data = pcall(function()
                return HttpService:JSONDecode(readfile(Path))
            end)
            if not Success or type(Data) ~= "table" then
                return nil
            end
            local Values = Data.Flags or Data
            return type(Values) == "table" and Values or nil
        end

        -- Takes what it could set out of the values, so what's left had no control yet
        local function ApplyConfig(Values)
            for Flag, Value in table.clone(Values) do
                local Entry = Components[Flag]
                if Entry and Entry.Set then
                    Values[Flag] = nil
                    if not IsThemeFlag(Flag) then
                        pcall(Entry.Set, Value)
                    end
                end
            end
        end

        -- The config that loads by itself in this game, nil when there is none
        function Library:GetAutoConfig()
            local Success, Name = pcall(readfile, Assets.Folders.AutoConfig)
            if Success and Name ~= "" and isfile(Assets.Folders.Configs .. "/" .. Name .. ".cfg") then
                return Name
            end
            return nil
        end

        function Library:SetAutoConfig(Name)
            return (pcall(writefile, Assets.Folders.AutoConfig, Name or ""))
        end

        -- The window is made before the script adds its own controls, so this waits until no new ones show up.
        -- What comes even later, from an extension for example, still gets its value
        function Library:RunAutoConfig(Window, Loaded)
            local Name = Library:GetAutoConfig()
            local Values = Name and ReadConfig(Assets.Folders.Configs .. "/" .. Name .. ".cfg")
            if not Values then
                return
            end

            task.spawn(function()
                local Started = os.clock()
                local Count, Changed = 0, Started
                local Ready = false
                while os.clock() - Started < 15 and next(Values) do
                    task.wait(0.05)
                    if not Window.ScreenGui.Parent then
                        return
                    end
                    local Now = 0
                    for _ in Components do
                        Now = Now + 1
                    end
                    if Now ~= Count then
                        Count, Changed = Now, os.clock()
                    elseif os.clock() - Changed > 0.25 then
                        ApplyConfig(Values)
                        if not Ready then
                            Ready = true
                            Loaded(Name)
                        end
                    end
                end
            end)
        end

        function Library:Config(Action, Method)
            local Folder = Assets.Folders.Configs

            if Action == "Get" then
                local List = {}
                for Flag, Entry in pairs(Components) do
                    local Success, Value = pcall(Entry.Get)
                    if Success and Value ~= nil and not IsThemeFlag(Flag) then
                        List[Flag] = Value
                    end
                end
                local Success, Data = pcall(HttpService.JSONEncode, HttpService, {
                    Version = 1,
                    Flags = List
                })
                return Success and Data or nil
            elseif Action == "List" then
                local List = {}
                local Success, Files = pcall(listfiles, Folder)
                if Success and type(Files) == "table" then
                    for _, File in ipairs(Files) do
                        local Name = string.match(File, "([^/\\]+)%.cfg$")
                        if Name then
                            List[#List + 1] = Name
                        end
                    end
                end
                table.sort(List)
                return List
            end

            Method = tostring(Method or ""):match("^%s*(.-)%s*$")
            if Method:sub(-4):lower() == ".cfg" then
                Method = Method:sub(1, -5)
            end
            if Method == "" or Method == "." or Method == ".." or Method:find('[<>:"/\\|%?%*%c]') then
                return false
            end

            local Path = Folder .. "/" .. Method .. ".cfg"
            if Action == "New" then
                if isfile(Path) then
                    return false
                end
                local Data = Library:Config("Get")
                if not Data then
                    return false
                end
                return (pcall(writefile, Path, Data))
            elseif Action == "Save" then
                if not isfile(Path) then
                    return false
                end
                local Data = Library:Config("Get")
                if not Data then
                    return false
                end
                return (pcall(writefile, Path, Data))
            elseif Action == "Load" then
                if not isfile(Path) then
                    return false
                end
                local Values = ReadConfig(Path)
                if not Values then
                    return false
                end
                ApplyConfig(Values)
                return true
            elseif Action == "Delete" then
                if not isfile(Path) then
                    return false
                end
                return (pcall(delfile, Path))
            end
            return false
        end

        function Library:ExtensionFile(Action, Name, Source)
            local Folder = Assets.Folders.Extensions

            if Action == "List" then
                local List = {}
                local Success, Files = pcall(listfiles, Folder)
                if Success and type(Files) == "table" then
                    for _, File in ipairs(Files) do
                        local Item = string.match(File, "([^/\\]+)%.lua$")
                        if Item then
                            List[#List + 1] = Item
                        end
                    end
                end
                table.sort(List)
                return List
            end

            Name = tostring(Name or ""):match("^%s*(.-)%s*$")
            Name = Name:gsub("%.lua$", "")
            if Name == "" or Name:find('[<>:"/\\|%?%*%c]') then
                return false
            end

            local Path = Folder .. "/" .. Name .. ".lua"
            if Action == "Read" then
                if not isfile(Path) then
                    return nil
                end
                local Success, Data = pcall(readfile, Path)
                return Success and Data or nil
            elseif Action == "Save" then
                return (pcall(writefile, Path, tostring(Source or "")))
            elseif Action == "Delete" then
                if not isfile(Path) then
                    return false
                end
                return (pcall(delfile, Path))
            elseif Action == "Exists" then
                return isfile(Path)
            end
            return false
        end
    end


    --Panels
    do
        --Main
        do
            Panels.Main = {}

            -- While the menu is open the overlays show examples and can be dragged
            function Panels.Main:IsOverOverlay(Window, Point)
                local Sample = Window.Notifications and Window.Notifications.Sample
                for _, Frame in pairs({ Window.Watermark and Window.Watermark.Frame, Window.Keybinds and Window.Keybinds.Frame, Sample and Sample.Frame }) do
                    local Position, Size = Frame.AbsolutePosition, Frame.AbsoluteSize
                    if Frame.Visible and Point.X >= Position.X and Point.X <= Position.X + Size.X
                        and Point.Y >= Position.Y and Point.Y <= Position.Y + Size.Y then
                        return true
                    end
                end
                return false
            end

            function Panels.Main:Window(Window)
                function Window:SetOpen(Value)
                    Window.Open = Value == true
                    if Window.Keybinds then
                        Window.Keybinds:SetPreview(Window.Open)
                    end
                    if Window.Notifications then
                        Window.Notifications:SetPreview(Window.Open)
                    end
                end

                local Config = Window.Config
                local Theme = Themes.Default


                --ScreenGui bro
                local ScreenGuiParent = LocalPlayer:WaitForChild("PlayerGui")
                if type(gethui) == "function" then
                    local Success, Hidden = pcall(gethui)
                    if Success and typeof(Hidden) == "Instance" then
                        ScreenGuiParent = Hidden
                    end
                end

                local ScreenGui = Instance.new("ScreenGui")
                ScreenGui.ResetOnSpawn = false
                ScreenGui.IgnoreGuiInset = true
                ScreenGui.ZIndexBehavior = Enum.ZIndexBehavior.Sibling
                ScreenGui.DisplayOrder = 2147483647
                ScreenGui.Parent = ScreenGuiParent
                InputHub:Start(ScreenGui)


                --Main menu
                local MainMenu = Instance.new("CanvasGroup")
                MainMenu.Name = "Main menu"
                MainMenu.AnchorPoint = Vector2.new(0.5, 0.5)
                MainMenu.Position = UDim2.fromScale(0.5, 0.5)
                MainMenu.Size = UDim2.fromOffset(672, 606)
                MainMenu.BorderSizePixel = 0
                MainMenu.BackgroundColor3 = Theme.Backgrounds.First
                MainMenu.GroupTransparency = 0
                MainMenu.Parent = ScreenGui

                local MainMenuOutline = Instance.new("UIStroke")
                MainMenuOutline.LineJoinMode = Enum.LineJoinMode.Miter
                MainMenuOutline.Name = "Outline"
                MainMenuOutline.Color = Theme.Outline.Out
                MainMenuOutline.Parent = MainMenu

                local MainMenuInline = Instance.new("UIStroke")
                MainMenuInline.LineJoinMode = Enum.LineJoinMode.Miter
                MainMenuInline.Name = "Inline"
                MainMenuInline.Color = Theme.Outline.In
                MainMenuInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                MainMenuInline.Parent = MainMenu


                --Title
                local Title = Instance.new("Frame")
                Title.Name = "Title"
                Title.Position = UDim2.fromOffset(5, 8)
                Title.Size = UDim2.new(1, -10, 0, 22)
                Title.BorderSizePixel = 0
                Title.BackgroundColor3 = Theme.Backgrounds.Second
                Title.Parent = MainMenu

                local TitleInline = Instance.new("UIStroke")
                TitleInline.LineJoinMode = Enum.LineJoinMode.Miter
                TitleInline.Name = "Inline"
                TitleInline.Color = Theme.Outline.In
                TitleInline.Parent = Title

                local TitleOutline = Instance.new("UIStroke")
                TitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                TitleOutline.Name = "Outline"
                TitleOutline.Color = Theme.Outline.Out
                TitleOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                TitleOutline.Parent = Title

                local MenuTitle = Instance.new("TextLabel")
                MenuTitle.Name = "Menu title"
                MenuTitle.FontFace = Assets.Fonts.Bold
                MenuTitle.TextColor3 = Theme.Text.Normal
                MenuTitle.Text = Config.Name
                MenuTitle.Size = UDim2.fromScale(0, 1)
                MenuTitle.BackgroundTransparency = 1
                MenuTitle.TextXAlignment = Enum.TextXAlignment.Left
                MenuTitle.BorderSizePixel = 0
                MenuTitle.AutomaticSize = Enum.AutomaticSize.X
                MenuTitle.TextSize = 11

                local MenuTitleOutline = Instance.new("UIStroke")
                MenuTitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                MenuTitleOutline.Name = "Outline"
                MenuTitleOutline.Color = Theme.Outline.TextOut
                MenuTitleOutline.Parent = MenuTitle

                local MenuTitlePadding = Instance.new("UIPadding")
                MenuTitlePadding.PaddingRight = UDim.new(0, 8)
                MenuTitlePadding.PaddingLeft = UDim.new(0, 8)
                MenuTitlePadding.Parent = MenuTitle

                MenuTitle.Parent = Title

                local MenuTitleShimmer = Instance.new("UIGradient")
                MenuTitleShimmer.Name = "Accent shimmer"
                MenuTitleShimmer.Rotation = 65
                MenuTitleShimmer.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(0.54, Theme.Accent),
                    ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255)),
                })
                MenuTitleShimmer.Parent = MenuTitle

                MenuTitleShimmer.Offset = Vector2.new(-1, 0)
                Library:Animate(MenuTitleShimmer, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false), {
                    Offset = Vector2.new(1, 0),
                })

                local BuildName = Instance.new("TextLabel")
                BuildName.Name = "Build name"
                BuildName.FontFace = Assets.Fonts.Bold
                BuildName.TextColor3 = Theme.Text.Normal
                BuildName.Text = "build : " .. Config.SubName
                BuildName.BackgroundTransparency = 1
                BuildName.TextXAlignment = Enum.TextXAlignment.Right
                BuildName.AnchorPoint = Vector2.new(1, 0)
                BuildName.Position = UDim2.fromScale(1, 0)
                BuildName.AutomaticSize = Enum.AutomaticSize.X
                BuildName.Size = UDim2.fromScale(0, 1)
                BuildName.BorderSizePixel = 0
                BuildName.TextSize = 11
                BuildName.Parent = Title

                local BuildNameOutline = Instance.new("UIStroke")
                BuildNameOutline.LineJoinMode = Enum.LineJoinMode.Miter
                BuildNameOutline.Name = "Outline"
                BuildNameOutline.Color = Theme.Outline.TextOut
                BuildNameOutline.Parent = BuildName

                local BuildNamePadding = Instance.new("UIPadding")
                BuildNamePadding.PaddingRight = UDim.new(0, 8)
                BuildNamePadding.Parent = BuildName

                local BuildNameShimmer = MenuTitleShimmer:Clone()
                BuildNameShimmer.Offset = Vector2.new(-1, 0)
                BuildNameShimmer.Parent = BuildName
                Library:Animate(BuildNameShimmer, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false), {
                    Offset = Vector2.new(1, 0),
                })


                --Accent bar
                local AccentBar = Instance.new("Frame")
                AccentBar.Name = "Accent bar"
                AccentBar.Position = UDim2.fromOffset(1, 1)
                AccentBar.Size = UDim2.new(1, -2, 0, 2)
                AccentBar.BorderSizePixel = 0
                AccentBar.BackgroundColor3 = Theme.Accent
                AccentBar.Parent = MainMenu

                local AccentBarGradient = Instance.new("UIGradient")
                AccentBarGradient.Name = "Gradient"
                AccentBarGradient.Rotation = 90
                AccentBarGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal),
                })
                AccentBarGradient.Parent = AccentBar

                local AccentBarInline = Instance.new("UIStroke")
                AccentBarInline.LineJoinMode = Enum.LineJoinMode.Miter
                AccentBarInline.Name = "Inline"
                AccentBarInline.Color = Theme.Outline.In
                AccentBarInline.Parent = AccentBar


                --Shadow
                local Shadow = Instance.new("UIShadow")
                Shadow.Name = "Shadow"
                Shadow.Transparency = 0.5
                Shadow.BlurRadius = UDim.new(0, 20)
                Shadow.Parent = MainMenu


                --Content
                local Inner = Instance.new("Frame")
                Inner.Name = "Inner"
                Inner.Position = UDim2.fromOffset(5, 35)
                Inner.Size = UDim2.new(1, -10, 1, -40)
                Inner.BorderSizePixel = 0
                Inner.BackgroundColor3 = Theme.Backgrounds.Second
                Inner.Parent = MainMenu

                local InnerInline = Instance.new("UIStroke")
                InnerInline.LineJoinMode = Enum.LineJoinMode.Miter
                InnerInline.Name = "Inline"
                InnerInline.Color = Theme.Outline.In
                InnerInline.Parent = Inner

                local InnerOutline = Instance.new("UIStroke")
                InnerOutline.LineJoinMode = Enum.LineJoinMode.Miter
                InnerOutline.Name = "Outline"
                InnerOutline.Color = Theme.Outline.Out
                InnerOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                InnerOutline.Parent = Inner


                --Subtabs
                local Subtabs = Instance.new("CanvasGroup")
                Subtabs.Name = "Subtabs"
                Subtabs.Position = UDim2.fromOffset(5, 5)
                Subtabs.Size = UDim2.new(1, -10, 0, 30)
                Subtabs.BorderSizePixel = 0
                Subtabs.BackgroundColor3 = Theme.Backgrounds.First
                Subtabs.GroupTransparency = 0
                Subtabs.Parent = Inner

                local SubtabsOutline = Instance.new("UIStroke")
                SubtabsOutline.LineJoinMode = Enum.LineJoinMode.Miter
                SubtabsOutline.Name = "Outline"
                SubtabsOutline.Color = Theme.Outline.Out
                SubtabsOutline.Parent = Subtabs

                local SubtabsInline = Instance.new("UIStroke")
                SubtabsInline.LineJoinMode = Enum.LineJoinMode.Miter
                SubtabsInline.Name = "Inline"
                SubtabsInline.Color = Theme.Outline.In
                SubtabsInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                SubtabsInline.Parent = Subtabs

                --Tabs
                local Sidebar = Instance.new("Frame")
                Sidebar.Name = "Tabs"
                Sidebar.Position = UDim2.fromOffset(5, 41)
                Sidebar.Size = UDim2.new(0, 124, 1, -46)
                Sidebar.BorderSizePixel = 0
                Sidebar.BackgroundColor3 = Theme.Backgrounds.First
                Sidebar.Parent = Inner

                local SidebarOutline = Instance.new("UIStroke")
                SidebarOutline.LineJoinMode = Enum.LineJoinMode.Miter
                SidebarOutline.Name = "Outline"
                SidebarOutline.Color = Theme.Outline.Out
                SidebarOutline.Parent = Sidebar

                local SidebarInline = Instance.new("UIStroke")
                SidebarInline.LineJoinMode = Enum.LineJoinMode.Miter
                SidebarInline.Name = "Inline"
                SidebarInline.Color = Theme.Outline.In
                SidebarInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                SidebarInline.Parent = Sidebar

                local TabList = Instance.new("Frame")
                TabList.Name = "List"
                TabList.BackgroundTransparency = 1
                TabList.Position = UDim2.fromOffset(4, 4)
                TabList.Size = UDim2.new(1, -8, 1, -8)
                TabList.Parent = Sidebar

                local TabListLayout = Instance.new("UIListLayout")
                TabListLayout.FillDirection = Enum.FillDirection.Vertical
                TabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                TabListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
                TabListLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
                TabListLayout.VerticalFlex = Enum.UIFlexAlignment.None
                TabListLayout.Padding = UDim.new(0, 3)
                TabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                TabListLayout.Wraps = false
                TabListLayout.Parent = TabList

                local BottomTabList = Instance.new("Frame")
                BottomTabList.Name = "Bottom list"
                BottomTabList.BackgroundTransparency = 1
                BottomTabList.Position = UDim2.fromOffset(4, 4)
                BottomTabList.Size = UDim2.new(1, -8, 1, -8)
                BottomTabList.Parent = Sidebar

                local BottomTabListLayout = Instance.new("UIListLayout")
                BottomTabListLayout.FillDirection = Enum.FillDirection.Vertical
                BottomTabListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                BottomTabListLayout.VerticalAlignment = Enum.VerticalAlignment.Bottom
                BottomTabListLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
                BottomTabListLayout.VerticalFlex = Enum.UIFlexAlignment.None
                BottomTabListLayout.Padding = UDim.new(0, 3)
                BottomTabListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                BottomTabListLayout.Wraps = false
                BottomTabListLayout.Parent = BottomTabList

                TabList.ZIndex = 2
                BottomTabList.ZIndex = 2

                local SidebarSelection = Instance.new("Frame")
                SidebarSelection.Name = "Selection"
                SidebarSelection.BackgroundColor3 = Theme.Outline.In
                SidebarSelection.BorderSizePixel = 0
                SidebarSelection.Visible = false
                SidebarSelection.ZIndex = 1
                SidebarSelection.Parent = Sidebar

                local SidebarSelectionGradient = Instance.new("UIGradient")
                SidebarSelectionGradient.Name = "Gradient"
                SidebarSelectionGradient.Rotation = 90
                SidebarSelectionGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal),
                })
                SidebarSelectionGradient.Parent = SidebarSelection

                local SidebarSelectionInline = Instance.new("UIStroke")
                SidebarSelectionInline.LineJoinMode = Enum.LineJoinMode.Miter
                SidebarSelectionInline.Name = "Inline"
                SidebarSelectionInline.Color = Theme.Outline.In
                SidebarSelectionInline.Parent = SidebarSelection

                local SidebarSelectionOutline = Instance.new("UIStroke")
                SidebarSelectionOutline.LineJoinMode = Enum.LineJoinMode.Miter
                SidebarSelectionOutline.Name = "Outline"
                SidebarSelectionOutline.Color = Theme.Outline.Out
                SidebarSelectionOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                SidebarSelectionOutline.Parent = SidebarSelection


                --Content area
                local ContentArea = Instance.new("Frame")
                ContentArea.Name = "Bra"
                ContentArea.Position = UDim2.fromOffset(135, 41)
                ContentArea.Size = UDim2.new(1, -141, 1, -46)
                ContentArea.BorderSizePixel = 0
                ContentArea.BackgroundColor3 = Theme.Backgrounds.First
                ContentArea.Parent = Inner

                local ContentOutline = Instance.new("UIStroke")
                ContentOutline.LineJoinMode = Enum.LineJoinMode.Miter
                ContentOutline.Name = "Outline"
                ContentOutline.Color = Theme.Outline.Out
                ContentOutline.Parent = ContentArea

                local ContentInline = Instance.new("UIStroke")
                ContentInline.LineJoinMode = Enum.LineJoinMode.Miter
                ContentInline.Name = "Inline"
                ContentInline.Color = Theme.Outline.In
                ContentInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                ContentInline.Parent = ContentArea


                --Draggify
                local dragging = false
                local dragStart, startPos
                local DragTween

                InputHub.Began:Connect(function(Input, Processed)
                    if Processed then
                        return
                    end

                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        local MousePosition = Input.Position
                        if Panels.Main:IsOverOverlay(Window, MousePosition) then
                            return
                        end
                        local TitlePosition = Title.AbsolutePosition
                        local TitleSize = Title.AbsoluteSize

                        if MousePosition.X >= TitlePosition.X and MousePosition.X <= TitlePosition.X + TitleSize.X
                            and MousePosition.Y >= TitlePosition.Y and MousePosition.Y <= TitlePosition.Y + TitleSize.Y then
                            dragging = true
                            dragStart = MousePosition
                            startPos = MainMenu.Position
                        end
                    end
                end)

                InputHub.Changed:Connect(function(Input)
                    if dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
                        local delta = Input.Position - dragStart

                        local NewPosition = UDim2.new(startPos.X.Scale, startPos.X.Offset + delta.X, startPos.Y.Scale, startPos.Y.Offset + delta.Y)
                        if DragTween then
                            DragTween:Cancel()
                        end
                        DragTween = Library:Animate(MainMenu, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Position = NewPosition
                        })
                    end
                end)

                InputHub.Ended:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        dragging = false
                    end
                end)


                --Keybind
                -- Open = false starts it hidden, the keybind shows it
                local MenuOpen = Config.Open ~= false
                local MenuTween
                local MenuTweens = {}

                if not MenuOpen then
                    MainMenu.Visible = false
                    MainMenu.GroupTransparency = 1
                    MainMenuOutline.Transparency = 1
                    MainMenuInline.Transparency = 1
                    Shadow.Transparency = 1
                end

                InputHub.Began:Connect(function(Input, Processed)
                    if Processed then
                        return
                    end

                    if Window.Bind and (Input.KeyCode == Window.Bind or Input.UserInputType == Window.Bind) then
                        MenuOpen = not MenuOpen
                        Window:SetOpen(MenuOpen)

                        if MenuTween then
                            MenuTween:Cancel()
                        end
                        for _, Item in ipairs(MenuTweens) do
                            Item:Cancel()
                        end
                        MenuTweens = {}

                        if MenuOpen then
                            MainMenu.Visible = true
                        end

                        local Info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                        MenuTween = Library:Animate(MainMenu, Info, {
                            GroupTransparency = MenuOpen and 0 or 1
                        })

                        local OutlineTween = Library:Animate(MainMenuOutline, Info, {
                            Transparency = MenuOpen and 0 or 1
                        })
                        local InlineTween = Library:Animate(MainMenuInline, Info, {
                            Transparency = MenuOpen and 0 or 1
                        })
                        local ShadowTween = Library:Animate(Shadow, Info, {
                            Transparency = MenuOpen and 0.5 or 1
                        })
                        MenuTweens = { OutlineTween, InlineTween, ShadowTween }

                        if not MenuOpen then
                            MenuTween.Completed:Connect(function(State)
                                if State == Enum.PlaybackState.Completed and not MenuOpen then
                                    MainMenu.Visible = false
                                end
                            end)
                        end
                    end
                end)


                Themes:AddRoot(ScreenGui)
                Window.ScreenGui = ScreenGui
                Window.Frame = MainMenu
                Window.MainMenu = MainMenu
                Window.Inner = Inner
                Window.Subtabs = Subtabs
                Window.Sidebar = Sidebar
                Window.TabList = TabList
                Window.BottomTabList = BottomTabList
                Window.SidebarSelection = SidebarSelection
                Window.ContentArea = ContentArea
                Window.SubtabLayoutVisible = true
                Window.SubtabLayoutTweens = {}
                Window.SubtabLayoutAnimating = false
                Window.SubtabLayoutToken = 0

                InputHub:Keep(RunService.RenderStepped:Connect(function()
                    if Window.SubtabLayoutAnimating then
                        Panels.Main:SyncSidebarSelection(Window, false)
                    end
                end))
            end

            function Panels.Main:SyncSidebarSelection(Window, Animate)
                local Selection = Window.SidebarSelection
                local Sidebar = Window.Sidebar
                local Tab = Window.SelectedTab
                if not (Selection and Sidebar and Tab and Tab.Button) then
                    return
                end

                local Position = Tab.Button.AbsolutePosition - Sidebar.AbsolutePosition
                local Size = Tab.Button.AbsoluteSize

                if Animate then
                    if Window.SelectionTween then
                        Window.SelectionTween:Cancel()
                    end
                    Window.SelectionTween = Library:Animate(Selection, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Position = UDim2.fromOffset(Position.X, Position.Y),
                        Size = UDim2.fromOffset(Size.X, Size.Y)
                    })
                else
                    if Window.SelectionTween then
                        Window.SelectionTween:Cancel()
                        Window.SelectionTween = nil
                    end
                    Selection.Position = UDim2.fromOffset(Position.X, Position.Y)
                    Selection.Size = UDim2.fromOffset(Size.X, Size.Y)
                end
            end

            function Panels.Main:UpdateSubtabLayout(Window, ShowSubtabs)
                local Subtabs = Window.Subtabs
                local Sidebar = Window.Sidebar
                local ContentArea = Window.ContentArea
                if not (Subtabs and Sidebar and ContentArea) then
                    return
                end

                if Window.SubtabLayoutVisible == ShowSubtabs then
                    return
                end
                Window.SubtabLayoutVisible = ShowSubtabs
                Window.SubtabLayoutToken = (Window.SubtabLayoutToken or 0) + 1
                local Token = Window.SubtabLayoutToken
                Window.SubtabLayoutAnimating = true

                if Window.SelectionTween then
                    Window.SelectionTween:Cancel()
                    Window.SelectionTween = nil
                end

                local Info = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

                for _, Tween in ipairs(Window.SubtabLayoutTweens) do
                    Tween:Cancel()
                end
                Window.SubtabLayoutTweens = {}

                local function Track(Tween)
                    table.insert(Window.SubtabLayoutTweens, Tween)
                    return Tween
                end

                if ShowSubtabs then
                    Subtabs.Visible = true
                end

                local SidebarTween = Track(Library:Animate(Sidebar, Info, {
                    Position = UDim2.fromOffset(5, ShowSubtabs and 41 or 5),
                    Size = UDim2.new(0, 124, 1, ShowSubtabs and -46 or -10),
                }))

                Track(Library:Animate(ContentArea, Info, {
                    Position = UDim2.fromOffset(135, ShowSubtabs and 41 or 5),
                    Size = UDim2.new(1, -141, 1, ShowSubtabs and -46 or -10),
                }))

                local SubtabsTween = Track(Library:Animate(Subtabs, Info, {
                    GroupTransparency = ShowSubtabs and 0 or 1,
                }))

                SidebarTween.Completed:Connect(function(State)
                    if State ~= Enum.PlaybackState.Completed or Token ~= Window.SubtabLayoutToken then
                        return
                    end
                    Window.SubtabLayoutAnimating = false
                    Panels.Main:SyncSidebarSelection(Window, false)
                end)

                if not ShowSubtabs then
                    SubtabsTween.Completed:Connect(function(State)
                        if State == Enum.PlaybackState.Completed and not Window.SubtabLayoutVisible then
                            Subtabs.Visible = false
                        end
                    end)
                end
            end

            function Panels.Main:Columns(Content, Count)
                local Theme = Themes.Default

                local Columns = Instance.new("Frame")
                Columns.Name = "Columns"
                Columns.BackgroundTransparency = 1
                Columns.BorderSizePixel = 0
                Columns.Position = UDim2.fromOffset(3, 3)
                Columns.Size = UDim2.new(1, -6, 1, -6)
                Columns.Parent = Content

                local Layout = Instance.new("UIListLayout")
                Layout.FillDirection = Enum.FillDirection.Horizontal
                Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                Layout.VerticalAlignment = Enum.VerticalAlignment.Center
                Layout.HorizontalFlex = Enum.UIFlexAlignment.Fill
                Layout.VerticalFlex = Enum.UIFlexAlignment.Fill
                Layout.Padding = UDim.new(0, 3)
                Layout.SortOrder = Enum.SortOrder.LayoutOrder
                Layout.Wraps = false
                Layout.Parent = Columns

                local TabColumns = {}
                for ColumnIndex = 1, math.clamp(tonumber(Count) or 2, 1, 8) do
                    local ColumnFrame = Instance.new("ScrollingFrame")
                    ColumnFrame.Name = ColumnIndex == 1 and "Column one" or (ColumnIndex == 2 and "Column two" or ("Column " .. ColumnIndex))
                    ColumnFrame.Active = true
                    ColumnFrame.AutomaticCanvasSize = Enum.AutomaticSize.Y
                    ColumnFrame.BackgroundTransparency = 1
                    ColumnFrame.BorderSizePixel = 0
                    ColumnFrame.CanvasPosition = Vector2.new(0, 0)
                    ColumnFrame.CanvasSize = UDim2.new(0, 0, 0, 0)
                    ColumnFrame.ElasticBehavior = Enum.ElasticBehavior.Never
                    ColumnFrame.TopImage = "rbxassetid://4796133259"
                    ColumnFrame.MidImage = "rbxassetid://4796133259"
                    ColumnFrame.BottomImage = "rbxassetid://4796133259"
                    ColumnFrame.HorizontalScrollBarInset = Enum.ScrollBarInset.None
                    ColumnFrame.VerticalScrollBarInset = Enum.ScrollBarInset.None
                    ColumnFrame.ScrollBarImageColor3 = Theme.Accent
                    ColumnFrame.ScrollBarImageTransparency = 0
                    ColumnFrame.ScrollBarThickness = 2
                    ColumnFrame.ScrollingDirection = Enum.ScrollingDirection.Y
                    ColumnFrame.ScrollingEnabled = true
                    ColumnFrame.Size = UDim2.new(0, 100, 0, 100)
                    ColumnFrame.LayoutOrder = ColumnIndex
                    ColumnFrame.Parent = Columns

                    local ColumnLayout = Instance.new("UIListLayout")
                    ColumnLayout.FillDirection = Enum.FillDirection.Vertical
                    ColumnLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                    ColumnLayout.VerticalAlignment = Enum.VerticalAlignment.Top
                    ColumnLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
                    ColumnLayout.VerticalFlex = Enum.UIFlexAlignment.None
                    ColumnLayout.Padding = UDim.new(0, 4)
                    ColumnLayout.SortOrder = Enum.SortOrder.LayoutOrder
                    ColumnLayout.Wraps = false
                    ColumnLayout.Parent = ColumnFrame

                    local ColumnPadding = Instance.new("UIPadding")
                    ColumnPadding.PaddingTop = UDim.new(0, 1)
                    ColumnPadding.PaddingBottom = UDim.new(0, 1)
                    ColumnPadding.PaddingLeft = UDim.new(0, 1)
                    ColumnPadding.PaddingRight = UDim.new(0, 1)
                    ColumnPadding.Parent = ColumnFrame

                    TabColumns[ColumnIndex] = ColumnFrame
                end

                return TabColumns, Columns
            end

            function Panels.Main:Tab(Window, Tab, Config, Bottom)
                local Theme = Themes.Default

                --Button
                local TabButton = Instance.new("Frame")
                TabButton.Name = "Tab"
                TabButton.Size = UDim2.new(1, 0, 0, 29)
                TabButton.BorderSizePixel = 0
                TabButton.BackgroundTransparency = 1
                TabButton.ZIndex = 2
                TabButton.LayoutOrder = Tab.BuiltIn and 1000 + #Window.Tabs or #Window.Tabs
                TabButton.Parent = Bottom and Window.BottomTabList or Window.TabList

                local TabTitle = Instance.new("TextLabel")
                TabTitle.Name = "Tab title"
                TabTitle.FontFace = Assets.Fonts.Bold
                TabTitle.TextColor3 = Theme.Text.Unselected
                TabTitle.Text = Config.Name
                TabTitle.BackgroundTransparency = 1
                TabTitle.BorderSizePixel = 0
                TabTitle.Size = UDim2.fromScale(1, 1)
                TabTitle.TextSize = 11
                TabTitle.TextXAlignment = Enum.TextXAlignment.Center
                TabTitle.TextYAlignment = Enum.TextYAlignment.Center
                TabTitle.ZIndex = 3
                TabTitle.Parent = TabButton

                local TabTitleOutline = Instance.new("UIStroke")
                TabTitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                TabTitleOutline.Name = "Outline"
                TabTitleOutline.Color = Theme.Outline.TextOut
                TabTitleOutline.Parent = TabTitle

                local TabHit = Instance.new("TextButton")
                TabHit.Name = "Hit"
                TabHit.BackgroundTransparency = 1
                TabHit.BorderSizePixel = 0
                TabHit.Text = ""
                TabHit.Size = UDim2.fromScale(1, 1)
                TabHit.ZIndex = 4
                TabHit.Parent = TabButton

                --Content panel
                local TabContent = Instance.new("CanvasGroup")
                TabContent.Name = "Tab content"
                TabContent.BackgroundTransparency = 1
                TabContent.BorderSizePixel = 0
                TabContent.Size = UDim2.fromScale(1, 1)
                TabContent.GroupTransparency = 1
                TabContent.Visible = false
                TabContent.Parent = Window.ContentArea

                local TabColumns, Columns = Panels.Main:Columns(TabContent, Config.Columns)
                Tab.Columns = TabColumns
                Tab.ColumnsFrame = Columns

                --Selection
                Tab.Selected = false
                Tab.Button = TabButton
                Tab.Content = TabContent
                Tab.Selection = Window.SidebarSelection

                function Tab:SetSelected(Selected)
                    Tab.Selected = Selected
                    if Selected then
                        Window.SelectedTab = Tab
                    end
                    TabTitle.TextColor3 = Selected and Theme.Text.Normal or Theme.Text.Unselected

                    if Selected then
                        if Tab.ContentTween then
                            Tab.ContentTween:Cancel()
                        end
                        TabContent.Visible = true
                        Tab.ContentTween = Library:Animate(TabContent, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            GroupTransparency = 0
                        })
                    elseif TabContent.Visible then
                        if Tab.ContentTween then
                            Tab.ContentTween:Cancel()
                        end
                        TabContent.Visible = false
                        TabContent.GroupTransparency = 1
                    end

                    if Selected then
                        Panels.Main:UpdateSubtabLayout(Window, #Tab.SubTabs > 0)

                        for _, OtherTab in ipairs(Window.Tabs) do
                            local Group = OtherTab.SubtabGroup
                            if Group then
                                if OtherTab.SubtabTween then
                                    OtherTab.SubtabTween:Cancel()
                                end

                                if OtherTab == Tab then
                                    Group.Visible = true
                                    OtherTab.SubtabTween = Library:Animate(Group, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                        GroupTransparency = 0
                                    })
                                elseif Group.Visible then
                                    Group.Visible = false
                                    Group.GroupTransparency = 1
                                end
                            end
                        end
                    end

                    if Selected and Tab.Selection then
                        local Selection = Tab.Selection
                        local Container = Selection.Parent

                        if not Selection.Visible then
                            task.spawn(function()
                                RunService.RenderStepped:Wait()
                                RunService.RenderStepped:Wait()

                                if not Tab.Selected then
                                    return
                                end

                                local Position = TabButton.AbsolutePosition - Container.AbsolutePosition
                                local Size = TabButton.AbsoluteSize
                                Selection.Position = UDim2.fromOffset(Position.X, Position.Y)
                                Selection.Size = UDim2.fromOffset(Size.X, Size.Y)
                                Selection.Visible = true
                            end)
                        else
                            local Position = TabButton.AbsolutePosition - Container.AbsolutePosition
                            local Size = TabButton.AbsoluteSize
                            if Window.SelectionTween then
                                Window.SelectionTween:Cancel()
                            end
                            Window.SelectionTween = Library:Animate(Selection, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                Position = UDim2.fromOffset(Position.X, Position.Y),
                                Size = UDim2.fromOffset(Size.X, Size.Y)
                            })
                        end
                    end
                end

                TabHit.MouseButton1Click:Connect(function()
                    for _, OtherTab in ipairs(Window.Tabs) do
                        OtherTab:SetSelected(OtherTab == Tab)
                    end
                end)

                function Tab:Section(SectionConfig)
                    local SubTab = Tab.SelectedSubTab or Tab.SubTabs[1]
                    if SubTab then
                        return SubTab:Section(SectionConfig)
                    end
                    return Panels.Main:Section(self, SectionConfig)
                end

                function Tab:MultiSection(MultiConfig)
                    local SubTab = Tab.SelectedSubTab or Tab.SubTabs[1]
                    if SubTab then
                        return SubTab:MultiSection(MultiConfig)
                    end
                    return Panels.Main:MultiSection(self, MultiConfig)
                end

                function Tab:SubTab(SubConfig)
                    local SubTab = {
                        Name = SubConfig.Name,
                        Window = Tab.Window,
                        Owner = Tab,
                        SubTabs = {},
                        Selected = false
                    }

                    table.insert(Tab.SubTabs, SubTab)
                    Panels.Main:SubTab(Tab, SubTab, SubConfig)

                    return SubTab
                end

                -- The window opens on the script's first tab, not on a built-in page
                local First = not Tab.BuiltIn
                for _, OtherTab in Window.Tabs do
                    if OtherTab ~= Tab and not OtherTab.BuiltIn then
                        First = false
                        break
                    end
                end
                Tab:SetSelected(First)
            end

            function Panels.Main:BottomTab(Window, Tab, Config)
                return Panels.Main:Tab(Window, Tab, Config, true)
            end

            function Panels.Main:SubTab(Owner, Tab, Config)
                local Theme = Themes.Default
                local Window = Owner.Window

                if Owner.ColumnsFrame then
                    Owner.ColumnsFrame.Visible = false
                end

                --Content panel
                local SubContent = Instance.new("CanvasGroup")
                SubContent.Name = "Subtab content"
                SubContent.BackgroundTransparency = 1
                SubContent.BorderSizePixel = 0
                SubContent.Size = UDim2.fromScale(1, 1)
                SubContent.GroupTransparency = 1
                SubContent.Visible = false
                SubContent.Parent = Owner.Content

                local ColumnsCount = tonumber(Config.Columns) or #(Owner.Columns or {})
                if not ColumnsCount or ColumnsCount < 1 then
                    ColumnsCount = 2
                end
                ColumnsCount = math.clamp(ColumnsCount, 1, 8)

                local SubTabColumns, SubColumnsFrame = Panels.Main:Columns(SubContent, ColumnsCount)
                Tab.Columns = SubTabColumns
                Tab.ColumnsFrame = SubColumnsFrame
                Tab.Content = SubContent

                function Tab:Section(SectionConfig)
                    return Panels.Main:Section(self, SectionConfig)
                end

                function Tab:MultiSection(MultiConfig)
                    return Panels.Main:MultiSection(self, MultiConfig)
                end

                if not Owner.SubtabGroup then
                    local Group = Instance.new("CanvasGroup")
                    Group.Name = "Subtabs group"
                    Group.BackgroundTransparency = 1
                    Group.BorderSizePixel = 0
                    Group.Position = UDim2.fromOffset(0, 0)
                    Group.Size = UDim2.fromScale(1, 1)
                    Group.GroupTransparency = Owner.Selected == true and 0 or 1
                    Group.Visible = Owner.Selected == true
                    Group.Parent = Window.Subtabs

                    local List = Instance.new("Frame")
                    List.Name = "List"
                    List.BackgroundTransparency = 1
                    List.Position = UDim2.fromOffset(4, 4)
                    List.Size = UDim2.new(1, -8, 1, -8)
                    List.ZIndex = 2
                    List.Parent = Group

                    local ListLayout = Instance.new("UIListLayout")
                    ListLayout.FillDirection = Enum.FillDirection.Horizontal
                    ListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                    ListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
                    ListLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
                    ListLayout.VerticalFlex = Enum.UIFlexAlignment.Fill
                    ListLayout.Padding = UDim.new(0, 3)
                    ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                    ListLayout.Wraps = false
                    ListLayout.Parent = List

                    local Selection = Instance.new("Frame")
                    Selection.Name = "Selection"
                    Selection.BackgroundColor3 = Theme.Outline.In
                    Selection.BorderSizePixel = 0
                    Selection.Visible = false
                    Selection.ZIndex = 1
                    Selection.Parent = Group

                    local SelectionGradient = Instance.new("UIGradient")
                    SelectionGradient.Name = "Gradient"
                    SelectionGradient.Rotation = 90
                    SelectionGradient.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Theme.Gradients.Normal),
                    })
                    SelectionGradient.Parent = Selection

                    local SelectionInline = Instance.new("UIStroke")
                    SelectionInline.LineJoinMode = Enum.LineJoinMode.Miter
                    SelectionInline.Name = "Inline"
                    SelectionInline.Color = Theme.Outline.In
                    SelectionInline.Parent = Selection

                    local SelectionOutline = Instance.new("UIStroke")
                    SelectionOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    SelectionOutline.Name = "Outline"
                    SelectionOutline.Color = Theme.Outline.Out
                    SelectionOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    SelectionOutline.Parent = Selection

                    Owner.SubtabGroup = Group
                    Owner.SubtabList = List
                    Owner.SubtabSelection = Selection
                    Owner.SubtabSelectionGradient = SelectionGradient
                    Owner.SubtabSelectionInline = SelectionInline
                    Owner.SubtabSelectionOutline = SelectionOutline
                end

                --Button
                local TabButton = Instance.new("Frame")
                TabButton.Name = "Tab"
                TabButton.Size = UDim2.new(0, 100, 0, 100)
                TabButton.BorderSizePixel = 0
                TabButton.BackgroundTransparency = 1
                TabButton.ZIndex = 2
                TabButton.Parent = Owner.SubtabList

                local TabTitle = Instance.new("TextLabel")
                TabTitle.Name = "Tab title"
                TabTitle.FontFace = Assets.Fonts.Bold
                TabTitle.TextColor3 = Theme.Text.Unselected
                TabTitle.Text = Config.Name
                TabTitle.BackgroundTransparency = 1
                TabTitle.BorderSizePixel = 0
                TabTitle.Size = UDim2.fromScale(1, 1)
                TabTitle.TextSize = 11
                TabTitle.TextXAlignment = Enum.TextXAlignment.Center
                TabTitle.TextYAlignment = Enum.TextYAlignment.Center
                TabTitle.ZIndex = 3
                TabTitle.Parent = TabButton

                local TabTitleOutline = Instance.new("UIStroke")
                TabTitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                TabTitleOutline.Name = "Outline"
                TabTitleOutline.Color = Theme.Outline.TextOut
                TabTitleOutline.Parent = TabTitle

                local TabHit = Instance.new("TextButton")
                TabHit.Name = "Hit"
                TabHit.BackgroundTransparency = 1
                TabHit.BorderSizePixel = 0
                TabHit.Text = ""
                TabHit.Size = UDim2.fromScale(1, 1)
                TabHit.ZIndex = 4
                TabHit.Parent = TabButton

                --Selection
                Tab.Selected = false
                Tab.Button = TabButton
                Tab.Title = TabTitle
                Tab.TitleOutline = TabTitleOutline
                Tab.Hit = TabHit
                Tab.Selection = Owner.SubtabSelection
                Tab.Events = {
                    Hover = {},
                    Leave = {},
                    Selected = {},
                    Unselected = {},
                    Click = {}
                }

                local EventAliases = {
                    hover = "Hover",
                    mouseenter = "Hover",
                    mouseleave = "Leave",
                    leave = "Leave",
                    selected = "Selected",
                    select = "Selected",
                    unselected = "Unselected",
                    unselect = "Unselected",
                    deselect = "Unselected",
                    click = "Click",
                    clicked = "Click"
                }

                function Tab:On(Event, Callback)
                    local Name = EventAliases[tostring(Event or ""):lower()] or tostring(Event or "")
                    local Listeners = Tab.Events[Name]
                    if not Listeners or type(Callback) ~= "function" then
                        return function() end
                    end

                    table.insert(Listeners, Callback)
                    return function()
                        local Index = table.find(Listeners, Callback)
                        if Index then
                            table.remove(Listeners, Index)
                        end
                    end
                end

                function Tab:Fire(Event, Extra)
                    local Listeners = Tab.Events[Event]
                    if not Listeners or #Listeners == 0 then
                        return
                    end

                    local Context = {
                        Tab = Tab,
                        SubTab = Tab,
                        Title = TabTitle,
                        TitleOutline = TabTitleOutline,
                        Button = TabButton,
                        Hit = TabHit,
                        Selection = Tab.Selection,
                        SelectionGradient = Owner.SubtabSelectionGradient,
                        SelectionInline = Owner.SubtabSelectionInline,
                        SelectionOutline = Owner.SubtabSelectionOutline,
                        Group = Owner.SubtabGroup,
                        List = Owner.SubtabList,
                        Owner = Owner,
                        ExtensionTab = Owner,
                        Window = Window,
                        Selected = Tab.Selected,
                        Animate = function(Object, Properties, Info)
                            return Library:Animate(Object, Info or Tweens.Default, Properties)
                        end
                    }
                    if Extra then
                        for Key, Value in pairs(Extra) do
                            Context[Key] = Value
                        end
                    end

                    for _, Callback in ipairs(Listeners) do
                        pcall(Callback, Context)
                    end
                end

                function Tab:SetSelected(Selected)
                    Tab.Selected = Selected
                    TabTitle.TextColor3 = Selected and Theme.Text.Normal or Theme.Text.Unselected

                    if Tab.Content then
                        if Tab.ContentTween then
                            Tab.ContentTween:Cancel()
                        end

                        if Selected then
                            Tab.Content.Visible = true
                            Tab.ContentTween = Library:Animate(Tab.Content, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                GroupTransparency = 0
                            })
                        elseif Tab.Content.Visible then
                            Tab.Content.Visible = false
                            Tab.Content.GroupTransparency = 1
                        end
                    end

                    if Selected then
                        Owner.SelectedSubTab = Tab
                        for _, OtherTab in ipairs(Owner.SubTabs) do
                            if OtherTab ~= Tab and OtherTab.Content then
                                if OtherTab.ContentTween then
                                    OtherTab.ContentTween:Cancel()
                                end
                                if OtherTab.Content.Visible then
                                    OtherTab.Content.Visible = false
                                    OtherTab.Content.GroupTransparency = 1
                                end
                            end
                        end
                    end

                    if Selected and Tab.Selection then
                        local Selection = Tab.Selection
                        local Container = Selection.Parent

                        if not Selection.Visible then
                            task.spawn(function()
                                RunService.RenderStepped:Wait()
                                RunService.RenderStepped:Wait()

                                if not Tab.Selected then
                                    return
                                end

                                local Position = TabButton.AbsolutePosition - Container.AbsolutePosition
                                local Size = TabButton.AbsoluteSize
                                Selection.Position = UDim2.fromOffset(Position.X, Position.Y)
                                Selection.Size = UDim2.fromOffset(Size.X, Size.Y)
                                Selection.Visible = true
                            end)
                        else
                            local Position = TabButton.AbsolutePosition - Container.AbsolutePosition
                            local Size = TabButton.AbsoluteSize
                            Library:Animate(Selection, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                Position = UDim2.fromOffset(Position.X, Position.Y),
                                Size = UDim2.fromOffset(Size.X, Size.Y)
                            })
                        end
                    end

                    if Selected then
                        Tab:Fire("Selected")
                    else
                        Tab:Fire("Unselected")
                    end
                end

                TabHit.MouseEnter:Connect(function()
                    Tab:Fire("Hover")
                end)

                TabHit.MouseLeave:Connect(function()
                    Tab:Fire("Leave")
                end)

                TabHit.MouseButton1Click:Connect(function()
                    for _, OtherTab in ipairs(Owner.SubTabs) do
                        OtherTab:SetSelected(OtherTab == Tab)
                    end
                    Tab:Fire("Click")
                end)

                Tab:SetSelected(#Owner.SubTabs == 1)

                if Owner.Selected and #Owner.SubTabs == 1 then
                    Panels.Main:UpdateSubtabLayout(Window, true)
                end
            end

            function Panels.Main:Section(Tab, SectionConfig)
                local Config = SectionConfig or {}
                local Theme = Themes.Default
                local Column = Tab.Columns[Config.Column or 1] or Tab.Columns[1]

                local Section = Instance.new("Frame")
                Section.Name = "Section"
                Section.AutomaticSize = Enum.AutomaticSize.Y
                Section.BackgroundColor3 = Theme.Backgrounds.Second
                Section.BorderSizePixel = 0
                Section.Size = UDim2.new(1, 0, 0, 0)
                Section.LayoutOrder = #Column:GetChildren()
                Section.Parent = Column

                local SectionOutline = Instance.new("UIStroke")
                SectionOutline.LineJoinMode = Enum.LineJoinMode.Miter
                SectionOutline.Name = "Outline"
                SectionOutline.Color = Theme.Outline.Out
                SectionOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                SectionOutline.Parent = Section

                local SectionInline = Instance.new("UIStroke")
                SectionInline.LineJoinMode = Enum.LineJoinMode.Miter
                SectionInline.Name = "Inline"
                SectionInline.Color = Theme.Outline.In
                SectionInline.Parent = Section

                local SectionPadding = Instance.new("UIPadding")
                SectionPadding.PaddingBottom = UDim.new(0, 8)
                SectionPadding.Parent = Section

                local Title = Instance.new("Frame")
                Title.Name = "Title"
                Title.Position = UDim2.fromOffset(1, 1)
                Title.Size = UDim2.new(1, -2, 0, 23)
                Title.BorderSizePixel = 0
                Title.BackgroundColor3 = Theme.Outline.In
                Title.Parent = Section

                local TitleGradient = Instance.new("UIGradient")
                TitleGradient.Name = "Gradient"
                TitleGradient.Rotation = 90
                TitleGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal),
                })
                TitleGradient.Parent = Title

                local TitleInline = Instance.new("UIStroke")
                TitleInline.LineJoinMode = Enum.LineJoinMode.Miter
                TitleInline.Name = "Inline"
                TitleInline.Color = Theme.Outline.In
                TitleInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                TitleInline.Parent = Title

                local TitleOutline = Instance.new("UIStroke")
                TitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                TitleOutline.Name = "Outline"
                TitleOutline.Color = Theme.Outline.Out
                TitleOutline.Parent = Title

                local TitleLabel = Instance.new("TextLabel")
                TitleLabel.Name = "Section title"
                TitleLabel.FontFace = Assets.Fonts.Bold
                TitleLabel.TextColor3 = Theme.Text.Normal
                TitleLabel.Text = Config.Name or "Section"
                TitleLabel.BackgroundTransparency = 1
                TitleLabel.BorderSizePixel = 0
                TitleLabel.Size = UDim2.fromScale(1, 1)
                TitleLabel.TextSize = 11
                TitleLabel.TextWrapped = true
                TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
                TitleLabel.TextYAlignment = Enum.TextYAlignment.Center
                TitleLabel.Parent = Title

                local TitleLabelOutline = Instance.new("UIStroke")
                TitleLabelOutline.LineJoinMode = Enum.LineJoinMode.Miter
                TitleLabelOutline.Name = "Outline"
                TitleLabelOutline.Color = Theme.Outline.TextOut
                TitleLabelOutline.Parent = TitleLabel

                local TitleLabelPadding = Instance.new("UIPadding")
                TitleLabelPadding.PaddingLeft = UDim.new(0, 6)
                TitleLabelPadding.Parent = TitleLabel

                local Elements = Instance.new("Frame")
                Elements.Name = "Elements list"
                Elements.AutomaticSize = Enum.AutomaticSize.Y
                Elements.BackgroundTransparency = 1
                Elements.BorderSizePixel = 0
                Elements.Position = UDim2.fromOffset(0, 32)
                Elements.Size = UDim2.new(1, 0, 0, 0)
                Elements.Parent = Section

                local ElementsLayout = Instance.new("UIListLayout")
                ElementsLayout.FillDirection = Enum.FillDirection.Vertical
                ElementsLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                ElementsLayout.VerticalAlignment = Enum.VerticalAlignment.Top
                ElementsLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
                ElementsLayout.VerticalFlex = Enum.UIFlexAlignment.None
                ElementsLayout.Padding = UDim.new(0, 4)
                ElementsLayout.SortOrder = Enum.SortOrder.LayoutOrder
                ElementsLayout.Wraps = false
                ElementsLayout.Parent = Elements

                local SectionObject = {
                    Window = Tab.Window,
                    Frame = Section,
                    Section = Section,
                    SectionFrame = Section,
                    Elements = Elements,
                    ElementsLayout = ElementsLayout,
                    Padding = SectionPadding,
                    Outline = SectionOutline,
                    Inline = SectionInline,
                    SectionOutline = SectionOutline,
                    SectionInline = SectionInline,
                    Title = Title,
                    TitleFrame = Title,
                    TitleGradient = TitleGradient,
                    TitleInline = TitleInline,
                    TitleOutline = TitleOutline,
                    TitleLabel = TitleLabel,
                    TitleLabelOutline = TitleLabelOutline,
                    TitleLabelPadding = TitleLabelPadding
                }

                function SectionObject:Toggle(ToggleConfig)
                    return Panels.Main:Toggle(self, ToggleConfig)
                end

                function SectionObject:Dropdown(DropdownConfig)
                    return Panels.Main:Dropdown(self, DropdownConfig)
                end

                function SectionObject:Button(ButtonConfig)
                    return Panels.Main:Button(self, ButtonConfig)
                end

                function SectionObject:Textbox(TextboxConfig)
                    return Panels.Main:Textbox(self, TextboxConfig)
                end

                function SectionObject:Editor(EditorConfig)
                    return Panels.Main:Editor(self, EditorConfig)
                end

                function SectionObject:CompactTextbox(TextboxConfig)
                    TextboxConfig = TextboxConfig or {}
                    TextboxConfig.Compact = true
                    return Panels.Main:Textbox(self, TextboxConfig)
                end

                function SectionObject:List(ListConfig)
                    return Panels.Main:List(self, ListConfig)
                end

                function SectionObject:Label(LabelConfig)
                    return Panels.Main:Label(self, LabelConfig)
                end

                function SectionObject:Keybind(KeybindConfig)
                    return Panels.Main:Keybind(self, KeybindConfig)
                end

                function SectionObject:Colorpicker(ColorConfig)
                    return Panels.Main:ColorpickerRow(self, ColorConfig)
                end

                function SectionObject:Preview(PreviewConfig)
                    return Panels.Main:Preview(self, PreviewConfig)
                end

                function SectionObject:Slider(SliderConfig)
                    return Panels.Main:Slider(self, SliderConfig)
                end

                function SectionObject:RangeSlider(SliderConfig)
                    return Panels.Main:RangeSlider(self, SliderConfig)
                end

                function SectionObject:CompactSlider(SliderConfig)
                    SliderConfig = SliderConfig or {}
                    SliderConfig.Compact = true
                    return Panels.Main:Slider(self, SliderConfig)
                end

                function SectionObject:CompactRangeSlider(SliderConfig)
                    SliderConfig = SliderConfig or {}
                    SliderConfig.Compact = true
                    return Panels.Main:RangeSlider(self, SliderConfig)
                end

                return SectionObject
            end

            function Panels.Main:MultiSection(Tab, MultiConfig)
                local Config = MultiConfig or {}
                local Theme = Themes.Default
                local Column = Tab.Columns[Config.Column or 1] or Tab.Columns[1]

                local MultiFrame = Instance.new("Frame")
                MultiFrame.Name = "Multi section"
                MultiFrame.BackgroundColor3 = Theme.Backgrounds.Second
                MultiFrame.BorderSizePixel = 0
                MultiFrame.Size = UDim2.new(1, 0, 0, 40)
                MultiFrame.LayoutOrder = #Column:GetChildren()
                MultiFrame.Parent = Column

                local MultiOutline = Instance.new("UIStroke")
                MultiOutline.LineJoinMode = Enum.LineJoinMode.Miter
                MultiOutline.Name = "Outline"
                MultiOutline.Color = Theme.Outline.Out
                MultiOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                MultiOutline.Parent = MultiFrame

                local MultiInline = Instance.new("UIStroke")
                MultiInline.LineJoinMode = Enum.LineJoinMode.Miter
                MultiInline.Name = "Inline"
                MultiInline.Color = Theme.Outline.In
                MultiInline.Parent = MultiFrame

                local MultiPadding = Instance.new("UIPadding")
                MultiPadding.PaddingBottom = UDim.new(0, 8)
                MultiPadding.Parent = MultiFrame

                local Header = Instance.new("Frame")
                Header.Name = "Multi section tabs"
                Header.Position = UDim2.fromOffset(1, 1)
                Header.Size = UDim2.new(1, -2, 0, 23)
                Header.BorderSizePixel = 0
                Header.BackgroundColor3 = Theme.Backgrounds.First
                Header.Parent = MultiFrame

                local HeaderOutline = Instance.new("UIStroke")
                HeaderOutline.LineJoinMode = Enum.LineJoinMode.Miter
                HeaderOutline.Name = "Outline"
                HeaderOutline.Color = Theme.Outline.Out
                HeaderOutline.Parent = Header

                local HeaderInline = Instance.new("UIStroke")
                HeaderInline.LineJoinMode = Enum.LineJoinMode.Miter
                HeaderInline.Name = "Inline"
                HeaderInline.Color = Theme.Outline.In
                HeaderInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                HeaderInline.Parent = Header

                local List = Instance.new("Frame")
                List.Name = "List"
                List.BackgroundTransparency = 1
                List.Position = UDim2.fromOffset(4, 4)
                List.Size = UDim2.new(1, -8, 1, -8)
                List.ZIndex = 2
                List.Parent = Header

                local ListLayout = Instance.new("UIListLayout")
                ListLayout.FillDirection = Enum.FillDirection.Horizontal
                ListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                ListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
                ListLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
                ListLayout.VerticalFlex = Enum.UIFlexAlignment.Fill
                ListLayout.Padding = UDim.new(0, 3)
                ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                ListLayout.Wraps = false
                ListLayout.Parent = List

                local Selection = Instance.new("Frame")
                Selection.Name = "Selection"
                Selection.BackgroundColor3 = Theme.Outline.In
                Selection.BorderSizePixel = 0
                Selection.Visible = false
                Selection.ZIndex = 1
                Selection.Parent = Header

                local SelectionGradient = Instance.new("UIGradient")
                SelectionGradient.Name = "Gradient"
                SelectionGradient.Rotation = 90
                SelectionGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal),
                })
                SelectionGradient.Parent = Selection

                local SelectionInline = Instance.new("UIStroke")
                SelectionInline.LineJoinMode = Enum.LineJoinMode.Miter
                SelectionInline.Name = "Inline"
                SelectionInline.Color = Theme.Outline.In
                SelectionInline.Parent = Selection

                local SelectionOutline = Instance.new("UIStroke")
                SelectionOutline.LineJoinMode = Enum.LineJoinMode.Miter
                SelectionOutline.Name = "Outline"
                SelectionOutline.Color = Theme.Outline.Out
                SelectionOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                SelectionOutline.Parent = Selection

                local Multi = {
                    Window = Tab.Window,
                    Frame = MultiFrame,
                    Header = Header,
                    List = List,
                    Selection = Selection,
                    Pages = {},
                    Selected = nil,
                    TargetHeight = 40,
                    SizeTween = nil
                }

                function Multi:Page(PageConfig)
                    return Panels.Main:MultiPage(self, PageConfig)
                end

                return Multi
            end

            function Panels.Main:MultiPage(Multi, PageConfig)
                local Config = type(PageConfig) == "string" and { Name = PageConfig } or (PageConfig or {})
                local Theme = Themes.Default

                local PageElements = Instance.new("CanvasGroup")
                PageElements.Name = "Elements list"
                PageElements.AutomaticSize = Enum.AutomaticSize.Y
                PageElements.BackgroundTransparency = 1
                PageElements.BorderSizePixel = 0
                PageElements.GroupTransparency = 0
                PageElements.Position = UDim2.fromOffset(0, 32)
                PageElements.Size = UDim2.new(1, 0, 0, 0)
                PageElements.Visible = false
                Library:Park(Multi.Window, PageElements)

                local PageLayout = Instance.new("UIListLayout")
                PageLayout.FillDirection = Enum.FillDirection.Vertical
                PageLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                PageLayout.VerticalAlignment = Enum.VerticalAlignment.Top
                PageLayout.HorizontalFlex = Enum.UIFlexAlignment.Fill
                PageLayout.VerticalFlex = Enum.UIFlexAlignment.None
                PageLayout.Padding = UDim.new(0, 4)
                PageLayout.SortOrder = Enum.SortOrder.LayoutOrder
                PageLayout.Wraps = false
                PageLayout.Parent = PageElements

                local TabButton = Instance.new("Frame")
                TabButton.Name = "Tab"
                TabButton.Size = UDim2.new(0, 100, 0, 100)
                TabButton.BorderSizePixel = 0
                TabButton.BackgroundTransparency = 1
                TabButton.ZIndex = 2
                TabButton.Parent = Multi.List

                local TabTitle = Instance.new("TextLabel")
                TabTitle.Name = "Tab title"
                TabTitle.FontFace = Assets.Fonts.Bold
                TabTitle.TextColor3 = Theme.Text.Unselected
                TabTitle.Text = Config.Name or "Page"
                TabTitle.BackgroundTransparency = 1
                TabTitle.BorderSizePixel = 0
                TabTitle.Size = UDim2.fromScale(1, 1)
                TabTitle.TextSize = 11
                TabTitle.TextXAlignment = Enum.TextXAlignment.Center
                TabTitle.TextYAlignment = Enum.TextYAlignment.Center
                TabTitle.ZIndex = 3
                TabTitle.Parent = TabButton

                local TabTitleOutline = Instance.new("UIStroke")
                TabTitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                TabTitleOutline.Name = "Outline"
                TabTitleOutline.Color = Theme.Outline.TextOut
                TabTitleOutline.Parent = TabTitle

                local TabHit = Instance.new("TextButton")
                TabHit.Name = "Hit"
                TabHit.BackgroundTransparency = 1
                TabHit.BorderSizePixel = 0
                TabHit.Text = ""
                TabHit.Size = UDim2.fromScale(1, 1)
                TabHit.ZIndex = 4
                TabHit.Parent = TabButton

                local Page = {
                    Multi = Multi,
                    Window = Multi.Window,
                    Name = Config.Name or "Page",
                    Frame = Multi.Frame,
                    Elements = PageElements,
                    Button = TabButton,
                    Selected = false,
                    FadeTween = nil
                }

                function Page:Toggle(ToggleConfig)
                    return Panels.Main:Toggle(self, ToggleConfig)
                end

                function Page:Dropdown(DropdownConfig)
                    return Panels.Main:Dropdown(self, DropdownConfig)
                end

                function Page:Button(ButtonConfig)
                    return Panels.Main:Button(self, ButtonConfig)
                end

                function Page:Textbox(TextboxConfig)
                    return Panels.Main:Textbox(self, TextboxConfig)
                end

                function Page:Editor(EditorConfig)
                    return Panels.Main:Editor(self, EditorConfig)
                end

                function Page:CompactTextbox(TextboxConfig)
                    TextboxConfig = TextboxConfig or {}
                    TextboxConfig.Compact = true
                    return Panels.Main:Textbox(self, TextboxConfig)
                end

                function Page:List(ListConfig)
                    return Panels.Main:List(self, ListConfig)
                end

                function Page:Label(LabelConfig)
                    return Panels.Main:Label(self, LabelConfig)
                end

                function Page:Keybind(KeybindConfig)
                    return Panels.Main:Keybind(self, KeybindConfig)
                end

                function Page:Colorpicker(ColorConfig)
                    return Panels.Main:ColorpickerRow(self, ColorConfig)
                end

                function Page:Preview(PreviewConfig)
                    return Panels.Main:Preview(self, PreviewConfig)
                end

                function Page:Slider(SliderConfig)
                    return Panels.Main:Slider(self, SliderConfig)
                end

                function Page:RangeSlider(SliderConfig)
                    return Panels.Main:RangeSlider(self, SliderConfig)
                end

                function Page:CompactSlider(SliderConfig)
                    SliderConfig = SliderConfig or {}
                    SliderConfig.Compact = true
                    return Panels.Main:Slider(self, SliderConfig)
                end

                function Page:CompactRangeSlider(SliderConfig)
                    SliderConfig = SliderConfig or {}
                    SliderConfig.Compact = true
                    return Panels.Main:RangeSlider(self, SliderConfig)
                end

                function Page:SetSelected(Selected)
                    Page.Selected = Selected
                    TabTitle.TextColor3 = Selected and Theme.Text.Normal or Theme.Text.Unselected

                    if not Selected or Multi.Selected == Page then
                        return
                    end

                    local Previous = Multi.Selected
                    Multi.Selected = Page

                    if Previous then
                        if Previous.FadeTween then Previous.FadeTween:Cancel() end
                        Previous.FadeTween = Library:Animate(Previous.Elements, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            GroupTransparency = 1
                        })
                        Previous.FadeTween.Completed:Connect(function()
                            if Multi.Selected ~= Previous then
                                Previous.Elements.Visible = false
                                Library:Park(Multi.Window, Previous.Elements)
                            end
                        end)
                    end

                    if Page.FadeTween then Page.FadeTween:Cancel() end
                    PageElements.Parent = Multi.Frame
                    PageElements.Visible = true
                    PageElements.GroupTransparency = 1

                    task.delay(Previous and 0.12 or 0, function()
                        if not Page.Selected then
                            return
                        end
                        if Page.FadeTween then Page.FadeTween:Cancel() end
                        Page.FadeTween = Library:Animate(PageElements, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            GroupTransparency = 0
                        })
                    end)

                    local ContentHeight = math.max(PageElements.AbsoluteSize.Y, PageLayout.AbsoluteContentSize.Y)
                    local TargetHeight = 32 + ContentHeight + 8
                    Multi.TargetHeight = TargetHeight
                    if Multi.SizeTween then Multi.SizeTween:Cancel() end
                    Multi.SizeTween = Library:Animate(Multi.Frame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.new(1, 0, 0, TargetHeight)
                    })

                    if not Multi.Selection.Visible then
                        task.spawn(function()
                            RunService.RenderStepped:Wait()
                            RunService.RenderStepped:Wait()

                            if not Page.Selected then
                                return
                            end

                            local Position = TabButton.AbsolutePosition - Multi.Header.AbsolutePosition
                            local Size = TabButton.AbsoluteSize
                            Multi.Selection.Position = UDim2.fromOffset(Position.X, Position.Y)
                            Multi.Selection.Size = UDim2.fromOffset(Size.X, Size.Y)
                            Multi.Selection.Visible = true
                        end)
                    else
                        local Position = TabButton.AbsolutePosition - Multi.Header.AbsolutePosition
                        local Size = TabButton.AbsoluteSize
                        Library:Animate(Multi.Selection, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Position = UDim2.fromOffset(Position.X, Position.Y),
                            Size = UDim2.fromOffset(Size.X, Size.Y)
                        })
                    end
                end

                TabHit.MouseButton1Click:Connect(function()
                    for _, OtherPage in ipairs(Multi.Pages) do
                        OtherPage:SetSelected(OtherPage == Page)
                    end
                end)

                PageLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    if Multi.Selected ~= Page then
                        return
                    end

                    local ContentHeight = math.max(PageElements.AbsoluteSize.Y, PageLayout.AbsoluteContentSize.Y)
                    local TargetHeight = 32 + ContentHeight + 8
                    if math.abs(Multi.TargetHeight - TargetHeight) < 0.5 then
                        return
                    end

                    Multi.TargetHeight = TargetHeight
                    if Multi.SizeTween then Multi.SizeTween:Cancel() end
                    Multi.SizeTween = Library:Animate(Multi.Frame, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.new(1, 0, 0, TargetHeight)
                    })
                end)

                table.insert(Multi.Pages, Page)

                if #Multi.Pages == 1 then
                    Page:SetSelected(true)
                end

                return Page
            end

            -- A group of child controls under a parent control. Gap is the space kept below the rows
            -- Rows with a title above their box: the guide line points at the box instead of the row's middle
            local GuideTargets = {
                ["Slider"] = "Slider",
                ["Range slider"] = "Range slider",
                ["Textbox"] = "Textbox",
                ["Dropdown"] = "Preview"
            }

            function Panels.Main:Expand(Owner, Parent, Gap)
                Gap = Gap or 0
                local Theme = Themes.Default

                local Clip = Instance.new("Frame")
                Clip.Name = "Expand"
                Clip.BackgroundTransparency = 1
                Clip.BorderSizePixel = 0
                Clip.Size = UDim2.new(1, 0, 0, 0)
                Clip.Visible = false
                Clip.LayoutOrder = #Owner.Elements:GetChildren()
                Clip.Parent = Owner.Elements

                -- Outlines and the bottom of letters stick out of their row, so it cuts a bit further out than the group
                local Mask = Instance.new("Frame")
                Mask.Name = "Mask"
                Mask.BackgroundTransparency = 1
                Mask.BorderSizePixel = 0
                Mask.ClipsDescendants = true
                Mask.Position = UDim2.fromOffset(0, -1)
                Mask.Size = UDim2.new(1, 0, 1, 3)
                Mask.Parent = Clip

                local Content = Instance.new("Frame")
                Content.Name = "Content"
                Content.BackgroundTransparency = 1
                Content.BorderSizePixel = 0
                Content.Position = UDim2.fromOffset(0, 1)
                Content.Size = UDim2.new(1, 0, 0, 0)
                Library:Park(Owner.Window, Content)

                local Trunk = Instance.new("Frame")
                Trunk.Name = "Trunk"
                Trunk.BackgroundColor3 = Theme.Accent
                Trunk.BorderSizePixel = 0
                Trunk.Position = UDim2.fromOffset(14, 0)
                Trunk.Size = UDim2.new(0, 1, 0, 0)
                Trunk.Parent = Content

                local BranchLayer = Instance.new("Frame")
                BranchLayer.Name = "Branches"
                BranchLayer.BackgroundTransparency = 1
                BranchLayer.BorderSizePixel = 0
                BranchLayer.Size = UDim2.new(1, 0, 0, 0)
                BranchLayer.Parent = Content

                local Elements = Instance.new("Frame")
                Elements.Name = "Elements list"
                Elements.AutomaticSize = Enum.AutomaticSize.Y
                Elements.BackgroundTransparency = 1
                Elements.BorderSizePixel = 0
                Elements.Position = UDim2.fromOffset(18, 0)
                Elements.Size = UDim2.new(1, -18, 0, 0)
                Elements.Parent = Content

                local Layout = Instance.new("UIListLayout")
                Layout.FillDirection = Enum.FillDirection.Vertical
                Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                Layout.VerticalAlignment = Enum.VerticalAlignment.Top
                Layout.HorizontalFlex = Enum.UIFlexAlignment.Fill
                Layout.VerticalFlex = Enum.UIFlexAlignment.None
                Layout.Padding = UDim.new(0, 4)
                Layout.SortOrder = Enum.SortOrder.LayoutOrder
                Layout.Wraps = false
                Layout.Parent = Elements

                local Expand = {
                    Window = Owner.Window,
                    Owner = Parent,
                    Frame = Clip,
                    Content = Content,
                    Elements = Elements,
                    Open = false,
                    Height = 0,
                    LastY = 0,
                    Linked = false,
                    Cycle = 0,
                    BranchFrames = {}
                }

                function Expand:Refresh()
                    local Rows = {}
                    for _, Child in ipairs(Elements:GetChildren()) do
                        -- Nested groups draw their own lines
                        if Child:IsA("GuiObject") and Child.Visible and Child.Name ~= "Expand" then
                            Rows[#Rows + 1] = Child
                        end
                    end
                    table.sort(Rows, function(A, B)
                        return A.LayoutOrder < B.LayoutOrder
                    end)

                    local LastY = 0
                    for Index, Row in ipairs(Rows) do
                        local Branch = Expand.BranchFrames[Index]
                        if not Branch then
                            Branch = Instance.new("Frame")
                            Branch.Name = "Branch"
                            Branch.BackgroundColor3 = Theme.Accent
                            Branch.BorderSizePixel = 0
                            Branch.Size = UDim2.fromOffset(10, 1)
                            Branch.Parent = BranchLayer

                            local Fade = Instance.new("UIGradient")
                            Fade.Transparency = NumberSequence.new({
                                NumberSequenceKeypoint.new(0, 0),
                                NumberSequenceKeypoint.new(0.55, 0),
                                NumberSequenceKeypoint.new(1, 1)
                            })
                            Fade.Parent = Branch
                            Expand.BranchFrames[Index] = Branch
                        end
                        local Target = GuideTargets[Row.Name] and Row:FindFirstChild(GuideTargets[Row.Name]) or Row
                        local Y = math.floor(Target.AbsolutePosition.Y - Content.AbsolutePosition.Y + Target.AbsoluteSize.Y * 0.5)
                        Branch.Position = UDim2.fromOffset(14, Y)
                        Branch.Visible = true
                        LastY = math.max(LastY, Y)
                    end

                    for Index = #Rows + 1, #Expand.BranchFrames do
                        Expand.BranchFrames[Index].Visible = false
                    end

                    local Height = Elements.AbsoluteSize.Y > 0 and Elements.AbsoluteSize.Y + Gap or 0
                    Expand.Height = Height
                    Content.Size = UDim2.new(1, 0, 0, Height)
                    BranchLayer.Size = UDim2.new(1, 0, 0, Height)
                    Expand.LastY = math.max(LastY, 0)
                    Trunk.Size = UDim2.new(0, 1, 0, Expand.Linked and Height or Expand.LastY)

                    if Expand.Open then
                        if Expand.Tween then
                            Expand.Tween:Cancel()
                        end
                        Expand.Tween = Library:Animate(Clip, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Size = UDim2.new(1, 0, 0, Height)
                        })
                    end
                end

                -- Linked groups run their line down into the group below them
                function Expand:SetLinked(Value)
                    Expand.Linked = Value
                    Trunk.Size = UDim2.new(0, 1, 0, Value and Expand.Height or Expand.LastY)
                end

                function Expand:SetOpen(Value, Instant)
                    Value = Value == true
                    if Expand.Open == Value then
                        if Value then
                            Expand:Refresh()
                        end
                        return
                    end

                    Expand.Open = Value
                    Expand.Cycle = Expand.Cycle + 1
                    local Cycle = Expand.Cycle

                    if Expand.Tween then
                        Expand.Tween:Cancel()
                    end

                    if Value then
                        Content.Parent = Mask
                        Clip.Visible = true
                        Expand:Refresh()
                        if Instant then
                            Clip.Size = UDim2.new(1, 0, 0, Expand.Height)
                        end
                        return
                    end

                    -- Popups float above the menu, so they have to close with the row they belong to
                    local Current = Panels.Main.CurrentDropdown
                    if Current and Current.Frame:IsDescendantOf(Clip) then
                        Current:Close()
                    end
                    Current = Panels.Main.CurrentColorpicker
                    if Current and Current.Frame:IsDescendantOf(Clip) then
                        Current:Close()
                    end
                    Current = Panels.Main.CurrentContext
                    if Current and Current.Frame:IsDescendantOf(Clip) then
                        Current:CloseContext()
                    end

                    if Instant then
                        Clip.Size = UDim2.new(1, 0, 0, 0)
                        Clip.Visible = false
                        Library:Park(Expand.Window, Content)
                        return
                    end

                    Expand.Tween = Library:Animate(Clip, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.new(1, 0, 0, 0)
                    })
                    Expand.Tween.Completed:Connect(function()
                        if Expand.Cycle == Cycle and not Expand.Open then
                            Clip.Visible = false
                            Library:Park(Expand.Window, Content)
                        end
                    end)
                end

                function Expand:Toggle(Config)
                    return Panels.Main:Toggle(self, Config)
                end

                function Expand:Dropdown(Config)
                    return Panels.Main:Dropdown(self, Config)
                end

                function Expand:Button(Config)
                    return Panels.Main:Button(self, Config)
                end

                function Expand:Textbox(Config)
                    return Panels.Main:Textbox(self, Config)
                end

                function Expand:CompactTextbox(Config)
                    Config = Config or {}
                    Config.Compact = true
                    return Panels.Main:Textbox(self, Config)
                end

                function Expand:List(Config)
                    return Panels.Main:List(self, Config)
                end

                function Expand:Label(Config)
                    return Panels.Main:Label(self, Config)
                end

                function Expand:Keybind(Config)
                    return Panels.Main:Keybind(self, Config)
                end

                function Expand:Colorpicker(Config)
                    return Panels.Main:ColorpickerRow(self, Config)
                end

                function Expand:Slider(Config)
                    return Panels.Main:Slider(self, Config)
                end

                function Expand:RangeSlider(Config)
                    return Panels.Main:RangeSlider(self, Config)
                end

                function Expand:CompactSlider(Config)
                    Config = Config or {}
                    Config.Compact = true
                    return Panels.Main:Slider(self, Config)
                end

                function Expand:CompactRangeSlider(Config)
                    Config = Config or {}
                    Config.Compact = true
                    return Panels.Main:RangeSlider(self, Config)
                end

                Layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(function()
                    Expand:Refresh()
                end)
                Elements:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                    Expand:Refresh()
                end)

                task.spawn(function()
                    RunService.RenderStepped:Wait()
                    RunService.RenderStepped:Wait()
                    Expand:Refresh()
                end)

                return Expand
            end

            function Panels.Main:Toggle(Owner, Options)
                Options = Options or {}
                local Theme = Themes.Default
                local ShowKeybind = Options.Keybind ~= false
                local Keybind = Options.Keybind
                if Keybind == nil then
                    Keybind = Options.Key
                end
                if typeof(Keybind) ~= "EnumItem" then
                    Keybind = nil
                end
                local Mode = Options.Mode or Options.KeybindMode or "Toggle"
                if Mode ~= "Hold" and Mode ~= "Toggle" and Mode ~= "Always" then
                    Mode = "Toggle"
                end

                local Row = Instance.new("Frame")
                Row.Name = "Toggle"
                Row.BackgroundTransparency = 1
                Row.BorderSizePixel = 0
                Row.Size = UDim2.new(1, 0, 0, 13)
                Row.LayoutOrder = #Owner.Elements:GetChildren()
                Row.Parent = Owner.Elements

                local Box = Instance.new("Frame")
                Box.Name = "Box"
                Box.Position = UDim2.fromOffset(9, 1)
                Box.Size = UDim2.fromOffset(11, 11)
                Box.BorderSizePixel = 0
                Box.BackgroundColor3 = Theme.Backgrounds.First
                Box.Parent = Row

                local BoxInline = Instance.new("UIStroke")
                BoxInline.LineJoinMode = Enum.LineJoinMode.Miter
                BoxInline.Name = "Inline"
                BoxInline.Color = Theme.Outline.In
                BoxInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                BoxInline.Parent = Box

                local BoxOutline = Instance.new("UIStroke")
                BoxOutline.LineJoinMode = Enum.LineJoinMode.Miter
                BoxOutline.Name = "Outline"
                BoxOutline.Color = Theme.Outline.Out
                BoxOutline.Parent = Box

                local BoxGradient = Instance.new("UIGradient")
                BoxGradient.Name = "Gradient"
                BoxGradient.Rotation = 90
                BoxGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal),
                })
                BoxGradient.Parent = Box

                local Label = Instance.new("TextLabel")
                Label.Name = "Toggle title"
                Label.FontFace = Assets.Fonts.Regular
                Label.TextColor3 = Theme.Text.Unselected
                Label.Text = Options.Name or "toggle"
                Label.BackgroundTransparency = 1
                Label.BorderSizePixel = 0
                Label.Size = UDim2.new(1, 0, 0, 13)
                Label.TextSize = 11
                Label.TextXAlignment = Enum.TextXAlignment.Left
                Label.TextYAlignment = Enum.TextYAlignment.Center
                Label.Parent = Row

                local LabelStroke = Instance.new("UIStroke")
                LabelStroke.LineJoinMode = Enum.LineJoinMode.Miter
                LabelStroke.Name = "Outline"
                LabelStroke.Color = Theme.Outline.TextOut
                LabelStroke.Parent = Label

                local LabelPadding = Instance.new("UIPadding")
                LabelPadding.PaddingLeft = UDim.new(0, 26)
                LabelPadding.Parent = Label

                local Partners = Instance.new("Frame")
                Partners.Name = "Partners"
                Partners.BackgroundTransparency = 1
                Partners.BorderSizePixel = 0
                Partners.Position = UDim2.new(1, -10, 0, 1)
                Partners.Size = UDim2.new(0, 1, 0, 11)
                Partners.ZIndex = 10
                Partners.Parent = Row

                local Layout = Instance.new("UIListLayout")
                Layout.FillDirection = Enum.FillDirection.Horizontal
                Layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
                Layout.VerticalAlignment = Enum.VerticalAlignment.Center
                Layout.HorizontalFlex = Enum.UIFlexAlignment.None
                Layout.VerticalFlex = Enum.UIFlexAlignment.None
                Layout.Padding = UDim.new(0, 5)
                Layout.SortOrder = Enum.SortOrder.LayoutOrder
                Layout.Wraps = false
                Layout.Parent = Partners

                local Button = Instance.new("TextButton")
                Button.Name = "Hit"
                Button.BackgroundTransparency = 1
                Button.BorderSizePixel = 0
                Button.Text = ""
                Button.Size = UDim2.fromScale(1, 1)
                Button.ZIndex = 5
                Button.Parent = Row

                local KeyLabel, KeyButton, KeyMenu, ModeDropdown

                local Toggle = {
                    Window = Owner.Window,
                    Frame = Row,
                    Box = Box,
                    Title = Label,
                    Partners = Partners,
                    Flag = Options.Flag,
                    KeybindFlag = Options.KeybindFlag,
                    KeyFlag = Options.KeyFlag or (Options.Flag and Options.Flag .. "_Key" or nil),
                    Callback = Options.Callback,
                    Value = false,
                    Mode = Mode,
                    Keybind = Keybind,
                    Listening = false,
                    KeyDown = false
                }

                function Toggle:Set(Value, Silent)
                    if Toggle.Mode == "Always" then
                        Value = true
                    else
                        Value = Value == true
                    end
                    Toggle.Value = Value

                    Library:Animate(Box, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        BackgroundColor3 = Value and Theme.Accent or Theme.Backgrounds.First
                    })
                    Library:Animate(BoxInline, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Color = Value and Theme.Accent or Theme.Outline.In
                    })
                    Library:Animate(Label, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        TextColor3 = Value and Theme.Text.Normal or Theme.Text.Unselected
                    })

                    if Toggle.Flag then
                        Flags[Toggle.Flag] = Value
                    end
                    if Toggle.Window.Keybinds then
                        Toggle.Window.Keybinds:Refresh()
                    end
                    if Toggle.Expansion then
                        Toggle.Expansion:SetOpen(Value)
                    end
                    if not Silent and Toggle.Callback then
                        Toggle.Callback(Value)
                    end
                end

                function Toggle:Get()
                    return Toggle.Value
                end

                function Toggle:GetMode()
                    return Toggle.Mode
                end

                function Toggle:SetMode(NewMode)
                    if NewMode ~= "Hold" and NewMode ~= "Toggle" and NewMode ~= "Always" then
                        return
                    end
                    if Toggle.Mode == NewMode then
                        return
                    end

                    Toggle.Mode = NewMode
                    Toggle.KeyDown = false

                    if ModeDropdown then
                        ModeDropdown:Set(NewMode, false)
                    end
                    if Toggle.KeybindFlag then
                        Flags[Toggle.KeybindFlag] = NewMode
                    end

                    if NewMode == "Always" then
                        Toggle:Set(true)
                    elseif NewMode == "Hold" then
                        Toggle:Set(false)
                    end
                end

                function Toggle:Colorpicker(Settings)
                    return Panels.Main:Colorpicker(self, Settings)
                end

                -- Child controls that only show while the toggle is on
                function Toggle:Expand()
                    if not Toggle.Expansion then
                        Toggle.Expansion = Panels.Main:Expand(Owner, Toggle)
                        Toggle.Expansion:SetOpen(Toggle:Get(), true)
                    end
                    return Toggle.Expansion
                end

                if Toggle.KeybindFlag then
                    Flags[Toggle.KeybindFlag] = Toggle.Mode
                end

                Button.MouseButton1Click:Connect(function()
                    Toggle:Set(not Toggle:Get())
                end)

                if ShowKeybind then
                    KeyLabel = Instance.new("TextLabel")
                    KeyLabel.Name = "Keypicker"

                    local KeyLabelPadding = Instance.new("UIPadding")
                    KeyLabelPadding.PaddingBottom = UDim.new(0, 3)
                    KeyLabelPadding.PaddingRight = UDim.new(0, -1)
                    KeyLabelPadding.Parent = KeyLabel

                    KeyLabel.FontFace = Assets.Fonts.Bold
                    KeyLabel.TextColor3 = Theme.Text.Unselected
                    KeyLabel.Text = Toggle.Keybind and "[" .. Toggle.Keybind.Name .. "]" or "[None]"
                    KeyLabel.BackgroundTransparency = 1
                    KeyLabel.BorderSizePixel = 0
                    KeyLabel.AutomaticSize = Enum.AutomaticSize.X
                    KeyLabel.Size = UDim2.fromOffset(0, 13)
                    KeyLabel.LayoutOrder = 1
                    KeyLabel.TextSize = 11
                    KeyLabel.TextXAlignment = Enum.TextXAlignment.Center
                    KeyLabel.TextYAlignment = Enum.TextYAlignment.Center
                    KeyLabel.ZIndex = 11
                    KeyLabel.Parent = Partners

                    local KeyLabelStroke = Instance.new("UIStroke")
                    KeyLabelStroke.LineJoinMode = Enum.LineJoinMode.Miter
                    KeyLabelStroke.Name = "Outline"
                    KeyLabelStroke.Color = Theme.Outline.TextOut
                    KeyLabelStroke.Parent = KeyLabel

                    KeyButton = Instance.new("TextButton")
                    KeyButton.Name = "Hit"
                    KeyButton.BackgroundTransparency = 1
                    KeyButton.BorderSizePixel = 0
                    KeyButton.AutoButtonColor = false
                    KeyButton.Text = ""
                    KeyButton.Size = UDim2.fromScale(1, 1)
                    KeyButton.ZIndex = 12
                    KeyButton.Parent = KeyLabel

                    KeyMenu = Instance.new("CanvasGroup")
                    KeyMenu.Name = "Keybind menu"
                    KeyMenu.BackgroundTransparency = 1
                    KeyMenu.BorderSizePixel = 0
                    KeyMenu.Size = UDim2.fromOffset(106, 30)
                    KeyMenu.GroupTransparency = 1
                    KeyMenu.Visible = false
                    KeyMenu.ZIndex = 100
                    KeyMenu.Parent = Owner.Window.ScreenGui

                    local KeyMenuBody = Instance.new("Frame")
                    KeyMenuBody.Name = "Body"
                    KeyMenuBody.Position = UDim2.fromOffset(1, 1)
                    KeyMenuBody.Size = UDim2.new(1, -2, 1, -2)
                    KeyMenuBody.BackgroundColor3 = Theme.Backgrounds.Second
                    KeyMenuBody.BorderSizePixel = 0
                    KeyMenuBody.Parent = KeyMenu

                    local KeyMenuOutline = Instance.new("UIStroke")
                    KeyMenuOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    KeyMenuOutline.Name = "Outline"
                    KeyMenuOutline.Color = Theme.Outline.Out
                    KeyMenuOutline.Parent = KeyMenuBody

                    local KeyMenuInline = Instance.new("UIStroke")
                    KeyMenuInline.LineJoinMode = Enum.LineJoinMode.Miter
                    KeyMenuInline.Name = "Inline"
                    KeyMenuInline.Color = Theme.Outline.In
                    KeyMenuInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    KeyMenuInline.Parent = KeyMenuBody

                    local ModeOwner = { Window = Owner.Window, Elements = KeyMenuBody }
                    ModeDropdown = Panels.Main:Dropdown(ModeOwner, {
                        Compact = true,
                        Items = { "Hold", "Toggle", "Always" },
                        Default = Toggle.Mode,
                        ZIndex = 110,
                        Callback = function(Value)
                            Toggle:SetMode(Value)
                        end
                    })
                    ModeDropdown.Frame.Position = UDim2.fromOffset(6, 5)
                    ModeDropdown.Frame.Size = UDim2.new(1, -12, 0, 18)

                    local KeyMenuFadeTween

                    function Toggle:SetKeybind(NewKey)
                        Toggle.Keybind = typeof(NewKey) == "EnumItem" and NewKey or nil
                        Toggle.Listening = false
                        Toggle.KeyDown = false
                        KeyLabel.Text = Toggle.Keybind and "[" .. Toggle.Keybind.Name .. "]" or "[None]"

                        if Toggle.KeyFlag then
                            Flags[Toggle.KeyFlag] = Toggle.Keybind and Toggle.Keybind.Name or nil
                        end
                        if Toggle.Window.Keybinds then
                            Toggle.Window.Keybinds:Refresh()
                        end
                    end

                    function Toggle:GetKeybind()
                        return Toggle.Keybind
                    end

                    function Toggle:OpenKeybindMenu()
                        if Panels.Main.CurrentDropdown then
                            Panels.Main.CurrentDropdown:Close()
                        end
                        if Panels.Main.CurrentColorpicker then
                            Panels.Main.CurrentColorpicker:Close()
                        end
                        if Panels.Main.CurrentContext then
                            Panels.Main.CurrentContext:CloseContext()
                        end
                        if Panels.Main.CurrentKeybind and Panels.Main.CurrentKeybind ~= Toggle then
                            Panels.Main.CurrentKeybind:CloseKeybindMenu()
                        end

                        local Target = KeyLabel.AbsolutePosition + Vector2.new(0, KeyLabel.AbsoluteSize.Y + 4)
                        KeyMenu.Position = UDim2.fromOffset(math.floor(Target.X), math.floor(Target.Y))
                        KeyMenu.Visible = true

                        local Offset = Target - KeyMenu.AbsolutePosition
                        KeyMenu.Position = UDim2.fromOffset(
                            math.floor(KeyMenu.Position.X.Offset + Offset.X),
                            math.floor(KeyMenu.Position.Y.Offset + Offset.Y)
                        )

                        Panels.Main.CurrentKeybind = Toggle

                        if KeyMenuFadeTween then KeyMenuFadeTween:Cancel() end
                        KeyMenuFadeTween = Library:Animate(KeyMenu, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            GroupTransparency = 0
                        })
                    end

                    function Toggle:CloseKeybindMenu()
                        if Panels.Main.CurrentKeybind == Toggle then
                            Panels.Main.CurrentKeybind = nil
                        end
                        if Panels.Main.CurrentDropdown == ModeDropdown then
                            ModeDropdown:Close()
                        end

                        if KeyMenuFadeTween then KeyMenuFadeTween:Cancel() end
                        KeyMenuFadeTween = Library:Animate(KeyMenu, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            GroupTransparency = 1
                        })
                        KeyMenuFadeTween.Completed:Connect(function()
                            if KeyMenu.GroupTransparency > 0.99 and Panels.Main.CurrentKeybind ~= Toggle then
                                KeyMenu.Visible = false
                            end
                        end)
                    end

                    KeyButton.MouseButton1Click:Connect(function()
                        Toggle.Listening = not Toggle.Listening
                        KeyLabel.Text = Toggle.Listening and "[...]" or (Toggle.Keybind and "[" .. Toggle.Keybind.Name .. "]" or "[None]")
                    end)

                    KeyButton.MouseButton2Click:Connect(function()
                        if KeyMenu.Visible and Panels.Main.CurrentKeybind == Toggle then
                            Toggle:CloseKeybindMenu()
                        else
                            Toggle:OpenKeybindMenu()
                        end
                    end)

                    InputHub.Began:Connect(function(Input)
                        if not KeyMenu.Visible or Panels.Main.CurrentKeybind ~= Toggle then
                            return
                        end

                        if Input.KeyCode == Enum.KeyCode.Escape then
                            Toggle:CloseKeybindMenu()
                            return
                        end

                        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.MouseButton2 and Input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end

                        local Mouse = Input.Position
                        local MenuPosition, MenuSize = KeyMenu.AbsolutePosition, KeyMenu.AbsoluteSize
                        local LabelPosition, LabelSize = KeyLabel.AbsolutePosition, KeyLabel.AbsoluteSize
                        local InsideMenu = Mouse.X >= MenuPosition.X and Mouse.X <= MenuPosition.X + MenuSize.X
                            and Mouse.Y >= MenuPosition.Y and Mouse.Y <= MenuPosition.Y + MenuSize.Y
                        local InsideLabel = Mouse.X >= LabelPosition.X and Mouse.X <= LabelPosition.X + LabelSize.X
                            and Mouse.Y >= LabelPosition.Y and Mouse.Y <= LabelPosition.Y + LabelSize.Y
                        local InsideMode = false

                        if ModeDropdown.Panel.Visible then
                            local ModePosition, ModeSize = ModeDropdown.Panel.AbsolutePosition, ModeDropdown.Panel.AbsoluteSize
                            InsideMode = Mouse.X >= ModePosition.X and Mouse.X <= ModePosition.X + ModeSize.X
                                and Mouse.Y >= ModePosition.Y and Mouse.Y <= ModePosition.Y + ModeSize.Y
                        end

                        if not InsideMenu and not InsideLabel and not InsideMode then
                            Toggle:CloseKeybindMenu()
                        end
                    end)

                    InputHub.Began:Connect(function(Input, Processed)
                        if Toggle.Listening then
                            if Input.UserInputType == Enum.UserInputType.Keyboard then
                                Toggle:SetKeybind(Input.KeyCode ~= Enum.KeyCode.Escape and Input.KeyCode or nil)
                            elseif Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.MouseButton2 or Input.UserInputType == Enum.UserInputType.MouseButton3 then
                                Toggle:SetKeybind(Input.UserInputType)
                            end
                            return
                        end

                        if Processed or not Toggle.Keybind or Toggle.KeyDown or Toggle.Mode == "Always" then
                            return
                        end
                        if Input.KeyCode ~= Toggle.Keybind and Input.UserInputType ~= Toggle.Keybind then
                            return
                        end

                        Toggle.KeyDown = true
                        if Toggle.Mode == "Toggle" then
                            Toggle:Set(not Toggle:Get())
                        elseif Toggle.Mode == "Hold" then
                            Toggle:Set(true)
                        end
                    end)

                    InputHub.Ended:Connect(function(Input)
                        if not Toggle.KeyDown then
                            return
                        end
                        if Toggle.Keybind then
                            local Matches = Input.KeyCode == Toggle.Keybind or Input.UserInputType == Toggle.Keybind
                            if not Matches then
                                if Toggle.Keybind.EnumType == Enum.KeyCode and UserInputService:IsKeyDown(Toggle.Keybind) then
                                    return
                                end
                                if Toggle.Keybind.EnumType == Enum.UserInputType and UserInputService:IsMouseButtonPressed(Toggle.Keybind) then
                                    return
                                end
                            end
                        end

                        Toggle.KeyDown = false
                        if Toggle.Mode == "Hold" then
                            Toggle:Set(false)
                        end
                    end)

                    InputHub:Keep(UserInputService.WindowFocusReleased:Connect(function()
                        if not Toggle.KeyDown then
                            return
                        end
                        Toggle.KeyDown = false
                        if Toggle.Mode == "Hold" then
                            Toggle:Set(false)
                        end
                    end))
                end

                if ShowKeybind and Owner.Window.Keybinds then
                    Owner.Window.Keybinds:Add(Toggle)
                end

                if Options.Flag then
                    Components[Options.Flag] = {
                        Get = function()
                            return Toggle:Get()
                        end,
                        Set = function(Value)
                            Toggle:Set(Value)
                        end
                    }
                end
                if Options.KeybindFlag then
                    Components[Options.KeybindFlag] = {
                        Get = function()
                            return Toggle:GetMode()
                        end,
                        Set = function(Value)
                            Toggle:SetMode(Value)
                        end
                    }
                end
                if Toggle.KeyFlag and ShowKeybind then
                    Components[Toggle.KeyFlag] = {
                        Get = function()
                            local Key = Toggle:GetKeybind()
                            return Key and Key.Name or nil
                        end,
                        Set = function(Value)
                            local Key
                            if typeof(Value) == "EnumItem" then
                                Key = Value
                            elseif type(Value) == "string" then
                                local Success, Found = pcall(function()
                                    return Enum.KeyCode[Value]
                                end)
                                if Success and Found then
                                    Key = Found
                                else
                                    Success, Found = pcall(function()
                                        return Enum.UserInputType[Value]
                                    end)
                                    if Success and Found then
                                        Key = Found
                                    end
                                end
                            end
                            if Key then
                                Toggle:SetKeybind(Key)
                            end
                        end
                    }
                end

                Toggle:Set(Options.Default == true, true)

                return Toggle
            end

            function Panels.Main:Label(Owner, Settings)
                Settings = Settings or {}
                local Theme = Themes.Default

                local Row = Instance.new("Frame")
                Row.Name = "Label"
                Row.BackgroundTransparency = 1
                Row.BorderSizePixel = 0
                Row.Size = UDim2.new(1, 0, 0, 13)
                Row.LayoutOrder = #Owner.Elements:GetChildren()
                Row.Parent = Owner.Elements

                local Text = Instance.new("TextLabel")
                Text.Name = "Label"
                Text.FontFace = Assets.Fonts.Regular
                Text.TextColor3 = Theme.Text.Unselected
                Text.Text = Settings.Name or "Label"
                Text.BackgroundTransparency = 1
                Text.BorderSizePixel = 0
                Text.Size = UDim2.fromScale(1, 1)
                Text.TextSize = 11
                Text.TextXAlignment = Enum.TextXAlignment.Left
                Text.TextYAlignment = Enum.TextYAlignment.Center
                Text.Parent = Row

                local Stroke = Instance.new("UIStroke")
                Stroke.LineJoinMode = Enum.LineJoinMode.Miter
                Stroke.Name = "Outline"
                Stroke.Color = Theme.Outline.TextOut
                Stroke.Parent = Text

                local Padding = Instance.new("UIPadding")
                Padding.PaddingLeft = UDim.new(0, 8)
                Padding.Parent = Text

                local Label = {
                    Window = Owner.Window,
                    Frame = Row,
                    Title = Text
                }

                function Label:Set(Value, Fire)
                    Text.Text = tostring(Value or "")
                    if Fire ~= false and Settings.Callback then
                        Settings.Callback(Text.Text)
                    end
                end

                function Label:Get()
                    return Text.Text
                end

                return Label
            end

            function Panels.Main:Keybind(Owner, Settings)
                Settings = Settings or {}
                local Theme = Themes.Default

                local Row = Instance.new("Frame")
                Row.Name = "Keybind"
                Row.BackgroundTransparency = 1
                Row.BorderSizePixel = 0
                Row.Size = UDim2.new(1, 0, 0, 13)
                Row.LayoutOrder = #Owner.Elements:GetChildren()
                Row.Parent = Owner.Elements

                local Title = Instance.new("TextLabel")
                Title.Name = "Keybind title"
                Title.FontFace = Assets.Fonts.Regular
                Title.TextColor3 = Theme.Text.Unselected
                Title.Text = Settings.Name or "Keybind"
                Title.BackgroundTransparency = 1
                Title.BorderSizePixel = 0
                Title.Size = UDim2.fromScale(1, 1)
                Title.TextSize = 11
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.TextYAlignment = Enum.TextYAlignment.Center
                Title.Parent = Row

                local TitleOutline = Instance.new("UIStroke")
                TitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                TitleOutline.Name = "Outline"
                TitleOutline.Color = Theme.Outline.TextOut
                TitleOutline.Parent = Title

                local TitlePadding = Instance.new("UIPadding")
                TitlePadding.PaddingLeft = UDim.new(0, 8)
                TitlePadding.Parent = Title

                local KeyText = Instance.new("TextLabel")
                KeyText.Name = "Key"
                KeyText.FontFace = Assets.Fonts.Bold
                KeyText.TextColor3 = Theme.Text.Unselected
                KeyText.Text = "[None]"
                KeyText.BackgroundTransparency = 1
                KeyText.BorderSizePixel = 0
                KeyText.AnchorPoint = Vector2.new(1, 0)
                KeyText.Position = UDim2.new(1, -8, 0, 0)
                KeyText.AutomaticSize = Enum.AutomaticSize.X
                KeyText.Size = UDim2.fromOffset(0, 13)
                KeyText.TextSize = 11
                KeyText.TextXAlignment = Enum.TextXAlignment.Right
                KeyText.TextYAlignment = Enum.TextYAlignment.Center
                KeyText.ZIndex = 11
                KeyText.Parent = Row

                local KeyOutline = Instance.new("UIStroke")
                KeyOutline.LineJoinMode = Enum.LineJoinMode.Miter
                KeyOutline.Name = "Outline"
                KeyOutline.Color = Theme.Outline.TextOut
                KeyOutline.Parent = KeyText

                local Hit = Instance.new("TextButton")
                Hit.Name = "Hit"
                Hit.BackgroundTransparency = 1
                Hit.BorderSizePixel = 0
                Hit.AutoButtonColor = false
                Hit.Text = ""
                Hit.Size = UDim2.fromScale(1, 1)
                Hit.ZIndex = 12
                Hit.Parent = Row

                local Key = Settings.Default
                if typeof(Key) ~= "EnumItem" then
                    Key = nil
                end

                local Keybind = {
                    Window = Owner.Window,
                    Frame = Row,
                    Title = Title,
                    KeyLabel = KeyText,
                    Flag = Settings.Flag,
                    Callback = Settings.Callback,
                    Value = Key,
                    Listening = false
                }

                function Keybind:Refresh()
                    if Keybind.Listening then
                        KeyText.Text = "[...]"
                    elseif Keybind.Value then
                        KeyText.Text = "[" .. Keybind.Value.Name .. "]"
                    else
                        KeyText.Text = "[None]"
                    end
                    if Keybind.Flag then
                        Flags[Keybind.Flag] = Keybind.Value and Keybind.Value.Name or nil
                    end
                end

                function Keybind:Set(Value, Fire)
                    if typeof(Value) ~= "EnumItem" then
                        Value = nil
                    end
                    Keybind.Value = Value
                    Keybind.Listening = false
                    Keybind:Refresh()
                    if Fire ~= false and Keybind.Callback then
                        Keybind.Callback(Value)
                    end
                end

                function Keybind:Get()
                    return Keybind.Value
                end

                Hit.MouseButton1Click:Connect(function()
                    if Panels.Main.ActiveKeybind and Panels.Main.ActiveKeybind ~= Keybind then
                        Panels.Main.ActiveKeybind.Listening = false
                        Panels.Main.ActiveKeybind:Refresh()
                    end

                    Keybind.Listening = not Keybind.Listening
                    Panels.Main.ActiveKeybind = Keybind.Listening and Keybind or nil
                    Keybind:Refresh()
                end)

                InputHub.Began:Connect(function(Input)
                    if not Keybind.Listening or Input.UserInputType ~= Enum.UserInputType.Keyboard then
                        return
                    end
                    Keybind:Set(Input.KeyCode ~= Enum.KeyCode.Escape and Input.KeyCode or nil)
                    if Panels.Main.ActiveKeybind == Keybind then
                        Panels.Main.ActiveKeybind = nil
                    end
                end)

                Keybind:Set(Key, false)

                if Keybind.Flag then
                    Components[Keybind.Flag] = {
                        Get = function()
                            local Current = Keybind:Get()
                            return Current and Current.Name or nil
                        end,
                        Set = function(Value)
                            local NewKey
                            if typeof(Value) == "EnumItem" then
                                NewKey = Value
                            elseif type(Value) == "string" then
                                local Success, Found = pcall(function()
                                    return Enum.KeyCode[Value]
                                end)
                                if Success and Found then
                                    NewKey = Found
                                else
                                    Success, Found = pcall(function()
                                        return Enum.UserInputType[Value]
                                    end)
                                    if Success and Found then
                                        NewKey = Found
                                    end
                                end
                            end
                            Keybind:Set(NewKey)
                        end
                    }
                end

                return Keybind
            end

            function Panels.Main:ColorpickerRow(Owner, Settings)
                Settings = Settings or {}
                local Theme = Themes.Default

                local Row = Instance.new("Frame")
                Row.Name = "Colorpicker"
                Row.BackgroundTransparency = 1
                Row.BorderSizePixel = 0
                Row.Size = UDim2.new(1, 0, 0, 13)
                Row.LayoutOrder = #Owner.Elements:GetChildren()
                Row.Parent = Owner.Elements

                local Title = Instance.new("TextLabel")
                Title.Name = "Colorpicker title"
                Title.FontFace = Assets.Fonts.Regular
                Title.TextColor3 = Theme.Text.Unselected
                Title.Text = Settings.Name or "Color"
                Title.BackgroundTransparency = 1
                Title.BorderSizePixel = 0
                Title.Size = UDim2.fromScale(1, 1)
                Title.TextSize = 11
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.TextYAlignment = Enum.TextYAlignment.Center
                Title.Parent = Row

                local TitleOutline = Instance.new("UIStroke")
                TitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                TitleOutline.Name = "Outline"
                TitleOutline.Color = Theme.Outline.TextOut
                TitleOutline.Parent = Title

                local TitlePadding = Instance.new("UIPadding")
                TitlePadding.PaddingLeft = UDim.new(0, 8)
                TitlePadding.Parent = Title

                local Partners = Instance.new("Frame")
                Partners.Name = "Partners"
                Partners.BackgroundTransparency = 1
                Partners.BorderSizePixel = 0
                Partners.Position = UDim2.new(1, -10, 0, 1)
                Partners.Size = UDim2.new(0, 1, 0, 11)
                Partners.ZIndex = 10
                Partners.Parent = Row

                local Layout = Instance.new("UIListLayout")
                Layout.FillDirection = Enum.FillDirection.Horizontal
                Layout.HorizontalAlignment = Enum.HorizontalAlignment.Right
                Layout.VerticalAlignment = Enum.VerticalAlignment.Center
                Layout.HorizontalFlex = Enum.UIFlexAlignment.None
                Layout.VerticalFlex = Enum.UIFlexAlignment.None
                Layout.Padding = UDim.new(0, 5)
                Layout.SortOrder = Enum.SortOrder.LayoutOrder
                Layout.Wraps = false
                Layout.Parent = Partners

                local Holder = {
                    Window = Owner.Window,
                    Frame = Row,
                    Title = Title,
                    Partners = Partners
                }
                local Colorpicker = Panels.Main:Colorpicker(Holder, Settings)

                -- Another color on the same row
                function Colorpicker:Colorpicker(Config)
                    return Panels.Main:Colorpicker(Holder, Config)
                end

                return Colorpicker
            end

            function Panels.Main:Dropdown(Owner, Settings)
                Settings = Settings or {}
                local Theme = Themes.Default
                local Items = Settings.Items or Settings.Options or {}
                local Multiple = Settings.Multi == true
                local Compact = Settings.Compact == true
                -- Inline puts the title and the box on one line
                local Inline = Settings.Inline == true and not Compact
                local Selected = {}
                local SelectedIndex = 1

                if Multiple then
                    if type(Settings.Default) == "table" then
                        for _, DefaultValue in ipairs(Settings.Default) do
                            local Index
                            if type(DefaultValue) == "number" and Items[DefaultValue] ~= nil then
                                Index = DefaultValue
                            else
                                for Candidate, Item in ipairs(Items) do
                                    if Item == DefaultValue then
                                        Index = Candidate
                                        break
                                    end
                                end
                            end
                            if Index then
                                Selected[Index] = true
                            end
                        end
                    elseif Settings.Default ~= nil then
                        local Index
                        if type(Settings.Default) == "number" and Items[Settings.Default] ~= nil then
                            Index = Settings.Default
                        else
                            for Candidate, Item in ipairs(Items) do
                                if Item == Settings.Default then
                                    Index = Candidate
                                    break
                                end
                            end
                        end
                        if Index then
                            Selected[Index] = true
                        end
                    elseif Items[1] ~= nil then
                        Selected[1] = true
                    end
                elseif Settings.Default ~= nil then
                    if type(Settings.Default) == "number" and Items[Settings.Default] ~= nil then
                        SelectedIndex = Settings.Default
                    else
                        for Index, Item in ipairs(Items) do
                            if Item == Settings.Default then
                                SelectedIndex = Index
                                break
                            end
                        end
                    end
                end

                local Row = Instance.new("Frame")
                Row.Name = "Dropdown"
                Row.BackgroundTransparency = 1
                Row.BorderSizePixel = 0
                Row.Size = (Compact or Inline) and UDim2.new(1, 0, 0, 18) or UDim2.new(1, 0, 0, 35)
                Row.LayoutOrder = #Owner.Elements:GetChildren()
                Row.Parent = Owner.Elements

                local Preview = Instance.new("Frame")
                Preview.Name = "Preview"
                Preview.Position = Compact and UDim2.fromOffset(0, 0) or UDim2.fromOffset(9, 16)
                Preview.Size = Compact and UDim2.new(1, 0, 0, 18) or UDim2.new(1, -18, 0, 18)
                if Inline then
                    Preview.AnchorPoint = Vector2.new(1, 0)
                    Preview.Position = UDim2.new(1, -9, 0, 0)
                    Preview.Size = UDim2.new(0.5, 0, 0, 18)
                end
                Preview.BackgroundColor3 = Theme.Backgrounds.First
                Preview.BorderSizePixel = 0
                Preview.Parent = Row

                local PreviewInline = Instance.new("UIStroke")
                PreviewInline.LineJoinMode = Enum.LineJoinMode.Miter
                PreviewInline.Name = "Inline"
                PreviewInline.Color = Theme.Outline.In
                PreviewInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                PreviewInline.Parent = Preview

                local PreviewOutline = Instance.new("UIStroke")
                PreviewOutline.LineJoinMode = Enum.LineJoinMode.Miter
                PreviewOutline.Name = "Outline"
                PreviewOutline.Color = Theme.Outline.Out
                PreviewOutline.Parent = Preview

                local PreviewGradient = Instance.new("UIGradient")
                PreviewGradient.Name = "Gradient"
                PreviewGradient.Rotation = 90
                PreviewGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                })
                PreviewGradient.Parent = Preview

                local ValueGroup = Instance.new("Frame")
                ValueGroup.Name = "Value"
                ValueGroup.BackgroundTransparency = 1
                ValueGroup.BorderSizePixel = 0
                ValueGroup.Size = UDim2.fromScale(1, 1)
                ValueGroup.Parent = Preview

                local ValueLabel = Instance.new("TextLabel")
                ValueLabel.Name = "Dropdown value"
                ValueLabel.FontFace = Assets.Fonts.Regular
                ValueLabel.TextColor3 = Theme.Text.Unselected
                ValueLabel.Text = ""
                ValueLabel.BackgroundTransparency = 1
                ValueLabel.BorderSizePixel = 0
                ValueLabel.Size = UDim2.fromScale(1, 1)
                ValueLabel.TextSize = 11
                ValueLabel.TextTruncate = Enum.TextTruncate.AtEnd
                ValueLabel.TextXAlignment = Enum.TextXAlignment.Left
                ValueLabel.TextYAlignment = Enum.TextYAlignment.Center
                ValueLabel.Parent = ValueGroup

                local ValueStroke = Instance.new("UIStroke")
                ValueStroke.LineJoinMode = Enum.LineJoinMode.Miter
                ValueStroke.Name = "Outline"
                ValueStroke.Color = Theme.Outline.TextOut
                ValueStroke.Parent = ValueLabel

                local ValuePadding = Instance.new("UIPadding")
                ValuePadding.PaddingBottom = UDim.new(0, 1)
                ValuePadding.PaddingLeft = UDim.new(0, 4)
                ValuePadding.PaddingRight = UDim.new(0, 17)
                ValuePadding.Parent = ValueLabel

                local IconRoot = Instance.new("Frame")
                IconRoot.Name = "DropdownIconRoot"
                IconRoot.BackgroundTransparency = 1
                IconRoot.BorderSizePixel = 0
                IconRoot.Position = UDim2.new(1, -14, 0, 7)
                IconRoot.Size = UDim2.fromOffset(8, 5)
                IconRoot.Parent = Preview

                local IconBg = Instance.new("ImageLabel")
                IconBg.Name = "DropdownIconBg"
                IconBg.BackgroundTransparency = 1
                IconBg.BorderSizePixel = 0
                IconBg.Image = "rbxassetid://115575573858247"
                IconBg.ImageColor3 = Color3.fromRGB(0, 0, 0)
                IconBg.Position = UDim2.fromOffset(1, 1)
                IconBg.Size = UDim2.fromOffset(7, 4)
                IconBg.Parent = IconRoot

                local Icon = Instance.new("ImageLabel")
                Icon.Name = "DropdownIcon"
                Icon.BackgroundTransparency = 1
                Icon.BorderSizePixel = 0
                Icon.Image = "rbxassetid://115575573858247"
                Icon.ImageColor3 = Theme.Text.Unselected
                Icon.Position = UDim2.fromOffset(0, 0)
                Icon.Size = UDim2.fromOffset(7, 4)
                Icon.Parent = IconRoot

                if not Compact then
                    local Title = Instance.new("TextLabel")
                    Title.Name = "Dropdown title"
                    Title.FontFace = Assets.Fonts.Regular
                    Title.TextColor3 = Theme.Text.Unselected
                    Title.Text = Settings.Name or "Dropdown"
                    Title.BackgroundTransparency = 1
                    Title.BorderSizePixel = 0
                    Title.Position = UDim2.fromOffset(0, Inline and 0 or -1)
                    Title.Size = Inline and UDim2.new(0.5, -9, 0, 18) or UDim2.new(1, 0, 0, 13)
                    Title.TextSize = 11
                    Title.TextXAlignment = Enum.TextXAlignment.Left
                    Title.TextYAlignment = Enum.TextYAlignment.Center
                    Title.Parent = Row

                    local TitleStroke = Instance.new("UIStroke")
                    TitleStroke.LineJoinMode = Enum.LineJoinMode.Miter
                    TitleStroke.Name = "Outline"
                    TitleStroke.Color = Theme.Outline.TextOut
                    TitleStroke.Parent = Title

                    local TitlePadding = Instance.new("UIPadding")
                    TitlePadding.PaddingLeft = UDim.new(0, 8)
                    TitlePadding.Parent = Title
                end

                local Button = Instance.new("TextButton")
                Button.Name = "Hit"
                Button.BackgroundTransparency = 1
                Button.BorderSizePixel = 0
                Button.Text = ""
                Button.Size = UDim2.fromScale(1, 1)
                Button.ZIndex = 5
                Button.Parent = Preview

                local Dropdown = {
                    Window = Owner.Window,
                    Frame = Row,
                    Preview = Preview,
                    Flag = Settings.Flag,
                    Callback = Settings.Callback,
                    Multi = Multiple,
                    Value = Multiple and {} or Items[SelectedIndex],
                    Values = {},
                    SelectedIndex = SelectedIndex,
                    Selected = Selected
                }

                local ContentHeight = 6 + #Items * 13 + math.max(#Items - 1, 0) * 3 + 7
                local PanelHeight = math.min(ContentHeight + 2, 118)

                local Panel = Instance.new("CanvasGroup")
                Panel.Name = "Dropdown menu"
                Panel.BackgroundTransparency = 1
                Panel.BorderSizePixel = 0
                Panel.Size = UDim2.fromOffset(2, PanelHeight + 2)
                Panel.GroupTransparency = 1
                Panel.Visible = false
                Panel.ZIndex = Settings.ZIndex or 90
                Panel.Parent = Owner.Window.ScreenGui

                Dropdown.Panel = Panel

                local List = Instance.new("Frame")
                List.Name = "List"
                List.Position = UDim2.fromOffset(1, 1)
                List.Size = UDim2.new(1, -2, 1, -2)
                List.BackgroundColor3 = Theme.Backgrounds.First
                List.BorderSizePixel = 0
                List.ClipsDescendants = true
                List.Parent = Panel

                local ListInline = Instance.new("UIStroke")
                ListInline.LineJoinMode = Enum.LineJoinMode.Miter
                ListInline.Name = "Inline"
                ListInline.Color = Theme.Outline.In
                ListInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                ListInline.Parent = List

                local ListOutline = Instance.new("UIStroke")
                ListOutline.LineJoinMode = Enum.LineJoinMode.Miter
                ListOutline.Name = "Outline"
                ListOutline.Color = Theme.Outline.Out
                ListOutline.Parent = List

                local ListGradient = Instance.new("UIGradient")
                ListGradient.Name = "Gradient"
                ListGradient.Rotation = 90
                ListGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                })
                ListGradient.Parent = List

                local Holder = Instance.new("Frame")
                Holder.Name = "Options"
                Holder.Position = UDim2.fromOffset(1, 1)
                Holder.Size = UDim2.new(1, -2, 1, -1)
                Holder.BackgroundTransparency = 1
                Holder.BorderSizePixel = 0
                Holder.Parent = List

                local Scroll = Instance.new("ScrollingFrame")
                Scroll.Name = "ScrollingFrame"
                Scroll.Active = true
                Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
                Scroll.BackgroundTransparency = 1
                Scroll.BorderSizePixel = 0
                Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
                Scroll.ElasticBehavior = Enum.ElasticBehavior.Never
                Scroll.TopImage = "rbxassetid://4796133259"
                Scroll.MidImage = "rbxassetid://4796133259"
                Scroll.BottomImage = "rbxassetid://4796133259"
                Scroll.HorizontalScrollBarInset = Enum.ScrollBarInset.None
                Scroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
                Scroll.ScrollBarImageColor3 = Theme.Accent
                Scroll.ScrollBarImageTransparency = 0
                Scroll.ScrollBarThickness = 2
                Scroll.ScrollingDirection = Enum.ScrollingDirection.Y
                Scroll.ScrollingEnabled = true
                Scroll.Size = UDim2.new(1, 0, 1, -1)
                Scroll.Parent = Holder

                local Layout = Instance.new("UIListLayout")
                Layout.FillDirection = Enum.FillDirection.Vertical
                Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                Layout.VerticalAlignment = Enum.VerticalAlignment.Top
                Layout.Padding = UDim.new(0, 3)
                Layout.SortOrder = Enum.SortOrder.LayoutOrder
                Layout.Parent = Scroll

                local Padding = Instance.new("UIPadding")
                Padding.PaddingTop = UDim.new(0, 6)
                Padding.PaddingBottom = UDim.new(0, 7)
                Padding.Parent = Scroll

                local Options = {}
                local OptionTweens = {}
                local function AddOption(Index, Item)
                    local Option = Instance.new("TextButton")
                    Option.Name = "Option"
                    Option.LayoutOrder = Index
                    Option.Size = UDim2.new(1, 0, 0, 13)
                    Option.BackgroundTransparency = 1
                    Option.BorderSizePixel = 0
                    Option.AutoButtonColor = false
                    Option.Text = tostring(Item)
                    Option.FontFace = Assets.Fonts.Regular
                    Option.TextSize = 11
                    Option.TextColor3 = (Multiple and Selected[Index] or not Multiple and Index == SelectedIndex) and Theme.Accent or Theme.Text.Unselected
                    Option.TextXAlignment = Enum.TextXAlignment.Left
                    Option.TextYAlignment = Enum.TextYAlignment.Center
                    Option.Parent = Scroll

                    local Stroke = Instance.new("UIStroke")
                    Stroke.LineJoinMode = Enum.LineJoinMode.Miter
                    Stroke.Name = "Outline"
                    Stroke.Color = Theme.Outline.TextOut
                    Stroke.Parent = Option

                    local TextPadding = Instance.new("UIPadding")
                    TextPadding.PaddingLeft = UDim.new(0, 8)
                    TextPadding.Parent = Option

                    Option.MouseEnter:Connect(function()
                        local Active = Multiple and Selected[Index] or not Multiple and Dropdown.SelectedIndex == Index
                        if Active then
                            return
                        end

                        if OptionTweens[Index] then OptionTweens[Index]:Cancel() end
                        OptionTweens[Index] = Library:Animate(Option, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            TextColor3 = Theme.Text.Normal
                        })
                    end)

                    Option.MouseLeave:Connect(function()
                        local Active = Multiple and Selected[Index] or not Multiple and Dropdown.SelectedIndex == Index

                        if OptionTweens[Index] then OptionTweens[Index]:Cancel() end
                        OptionTweens[Index] = Library:Animate(Option, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            TextColor3 = Active and Theme.Accent or Theme.Text.Unselected
                        })
                    end)

                    Option.MouseButton1Click:Connect(function()
                        if Multiple then
                            Dropdown:Toggle(Index)
                        else
                            Dropdown:Set(Index)
                            Dropdown:Close()
                        end
                    end)

                    Options[Index] = Option
                end
                for Index, Item in ipairs(Items) do
                    AddOption(Index, Item)
                end

                local FadeTween
                local IconFadeTween
                local IconInnerFadeTween
                local IconOpen = false
                local IconCycle = 0

                local Expansions = {}
                local ExpandHolder
                local ExpandLayout
                local RowHeight = (Compact or Inline) and 18 or 35
                local RowTarget = RowHeight
                local RowTween

                local function FindOption(Value)
                    if type(Value) == "number" and Items[Value] ~= nil then
                        return Value
                    end
                    return table.find(Items, Value)
                end

                local function RefreshHolder()
                    local Last
                    for _, Expand in Expansions do
                        if Expand.Open then
                            if Last then
                                Last:SetLinked(true)
                            end
                            Last = Expand
                        end
                    end
                    if Last then
                        Last:SetLinked(false)
                    end

                    -- The groups live inside the dropdown's row, so it grows from zero without a jump
                    -- It has one animation of its own, following the groups would shake it by a pixel when they swap
                    local Height = RowHeight
                    for _, Expand in Expansions do
                        if Expand.Open then
                            Height = Height + Expand.Height
                        end
                    end
                    if Height ~= RowTarget then
                        RowTarget = Height
                        RowTween = Library:Animate(Row, TweenInfo.new(0.18, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Size = UDim2.new(1, 0, 0, Height)
                        }, RowTween)
                    end
                end

                function Dropdown:RefreshExpansions(Instant)
                    if not ExpandHolder then
                        return
                    end
                    for _, Expand in Expansions do
                        local Open = Expand.Test ~= nil and not Multiple and Expand.Test(Items[SelectedIndex]) == true
                        for Index in Expand.Options do
                            if Multiple and Selected[Index] or not Multiple and Index == SelectedIndex then
                                Open = true
                                break
                            end
                        end
                        -- Unchanged groups are left alone so their animation isn't restarted
                        if Expand.Open ~= Open then
                            Expand:SetOpen(Open, Instant)
                        end
                    end
                    RefreshHolder()
                end

                -- Child controls that only show while Option is picked. A list of options shows them for any of those,
                -- and a function gets what's picked and returns if they show
                function Dropdown:Expand(Option)
                    local Test = type(Option) == "function" and Option or nil
                    local Picked = {}
                    local First
                    for _, Value in Test and {} or type(Option) == "table" and Option or { Option } do
                        local Index = FindOption(Value)
                        if Index then
                            Picked[Index] = true
                            First = math.min(First or Index, Index)
                        end
                    end
                    if Test then
                        First = math.huge
                    elseif not First then
                        error("Dropdown:Expand needs an option from the dropdown, got " .. tostring(Option), 2)
                    end

                    for _, Expand in Expansions do
                        local Same = not Test and not Expand.Test
                        for Index in Items do
                            if Expand.Options[Index] ~= Picked[Index] then
                                Same = false
                                break
                            end
                        end
                        if Same then
                            return Expand
                        end
                    end

                    if not ExpandHolder then
                        ExpandHolder = Instance.new("Frame")
                        ExpandHolder.Name = "Expand list"
                        ExpandHolder.BackgroundTransparency = 1
                        ExpandHolder.BorderSizePixel = 0
                        ExpandHolder.Size = UDim2.new(1, 0, 0, 0)
                        ExpandHolder.Position = UDim2.fromOffset(0, RowHeight + 4)
                        ExpandHolder.Parent = Row

                        ExpandLayout = Instance.new("UIListLayout")
                        ExpandLayout.FillDirection = Enum.FillDirection.Vertical
                        ExpandLayout.SortOrder = Enum.SortOrder.LayoutOrder
                        ExpandLayout.Parent = ExpandHolder
                        ExpandLayout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(RefreshHolder)
                    end

                    local Expand = Panels.Main:Expand({ Window = Owner.Window, Elements = ExpandHolder }, Dropdown, 4)
                    Expand.Options = Picked
                    Expand.Test = Test
                    Expand.Values = {}
                    for Index in Picked do
                        table.insert(Expand.Values, Items[Index])
                    end
                    Expand.First = First
                    Expand.Order = #Expansions
                    table.insert(Expansions, Expand)

                    -- Groups follow the order of the options, not the order they were made in
                    table.sort(Expansions, function(A, B)
                        if A.First ~= B.First then
                            return A.First < B.First
                        end
                        return A.Order < B.Order
                    end)
                    for Index, Group in Expansions do
                        Group.Frame.LayoutOrder = Index
                    end

                    Dropdown:RefreshExpansions(true)
                    return Expand
                end

                function Dropdown:Refresh(Fire)
                    Dropdown:RefreshExpansions()

                    local Values = {}
                    local NewText

                    for Index, Item in ipairs(Items) do
                        local Active = Multiple and Selected[Index] or not Multiple and Index == SelectedIndex

                        if OptionTweens[Index] then OptionTweens[Index]:Cancel() end
                        OptionTweens[Index] = Library:Animate(Options[Index], TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            TextColor3 = Active and Theme.Accent or Theme.Text.Unselected
                        })

                        if Multiple and Active then
                            Values[#Values + 1] = Item
                        end
                    end

                    if Multiple then
                        Dropdown.Values = Values
                        Dropdown.Value = Values
                        NewText = table.concat(Values, ", ")

                        if Dropdown.Flag then
                            Flags[Dropdown.Flag] = Values
                        end
                        if Fire ~= false and Dropdown.Callback then
                            Dropdown.Callback(Values)
                        end
                    else
                        Dropdown.Value = Items[SelectedIndex]
                        NewText = Dropdown.Value ~= nil and tostring(Dropdown.Value) or ""

                        if Dropdown.Flag then
                            Flags[Dropdown.Flag] = Dropdown.Value
                        end
                        if Fire ~= false and Dropdown.Callback then
                            Dropdown.Callback(Dropdown.Value)
                        end
                    end

                    if ValueLabel.Text ~= NewText then
                        ValueLabel.Text = NewText
                    end
                end

                function Dropdown:Set(NewValue, Fire)
                    if Multiple then
                        for Index in pairs(Selected) do
                            Selected[Index] = nil
                        end

                        if type(NewValue) == "table" then
                            for _, ValueItem in ipairs(NewValue) do
                                local Index
                                if type(ValueItem) == "number" and Items[ValueItem] ~= nil then
                                    Index = ValueItem
                                else
                                    for Candidate, Item in ipairs(Items) do
                                        if Item == ValueItem then
                                            Index = Candidate
                                            break
                                        end
                                    end
                                end
                                if Index then
                                    Selected[Index] = true
                                end
                            end
                        elseif NewValue ~= nil then
                            local Index
                            if type(NewValue) == "number" and Items[NewValue] ~= nil then
                                Index = NewValue
                            else
                                for Candidate, Item in ipairs(Items) do
                                    if Item == NewValue then
                                        Index = Candidate
                                        break
                                    end
                                end
                            end
                            if Index then
                                Selected[Index] = true
                            end
                        end

                        Dropdown:Refresh(Fire)
                        return
                    end

                    local Index
                    if type(NewValue) == "number" and Items[NewValue] ~= nil then
                        Index = NewValue
                    else
                        for Candidate, Item in ipairs(Items) do
                            if Item == NewValue then
                                Index = Candidate
                                break
                            end
                        end
                    end

                    if not Index then
                        return
                    end

                    SelectedIndex = Index
                    Dropdown.SelectedIndex = Index
                    Dropdown:Refresh(Fire)
                end

                -- Keeps what was picked if it is still there
                function Dropdown:SetItems(NewItems)
                    local Previous = Dropdown:Get()
                    for Index, Option in Options do
                        if OptionTweens[Index] then
                            OptionTweens[Index]:Cancel()
                        end
                        Option:Destroy()
                    end
                    table.clear(Options)
                    table.clear(OptionTweens)

                    Items = NewItems or {}
                    for Index, Item in ipairs(Items) do
                        AddOption(Index, Item)
                    end
                    ContentHeight = 6 + #Items * 13 + math.max(#Items - 1, 0) * 3 + 7
                    PanelHeight = math.min(ContentHeight + 2, 118)

                    for _, Expand in Expansions do
                        table.clear(Expand.Options)
                        for _, Value in Expand.Values do
                            local Index = table.find(Items, Value)
                            if Index then
                                Expand.Options[Index] = true
                            end
                        end
                    end

                    SelectedIndex = not Multiple and table.find(Items, Previous) or 1
                    Dropdown.SelectedIndex = SelectedIndex
                    if Multiple then
                        Dropdown:Set(Previous, false)
                    else
                        Dropdown:Refresh(false)
                    end
                end

                function Dropdown:Toggle(NewValue, Fire)
                    local Index
                    if type(NewValue) == "number" and Items[NewValue] ~= nil then
                        Index = NewValue
                    else
                        for Candidate, Item in ipairs(Items) do
                            if Item == NewValue then
                                Index = Candidate
                                break
                            end
                        end
                    end

                    if not Index then
                        return
                    end

                    if Multiple then
                        if Selected[Index] then
                            Selected[Index] = nil
                        else
                            Selected[Index] = true
                        end
                        Dropdown:Refresh(Fire)
                    else
                        Dropdown:Set(Index, Fire)
                    end
                end

                function Dropdown:Get()
                    if Multiple then
                        return Dropdown.Values
                    end
                    return Dropdown.Value
                end

                function Dropdown:SetIconOpen(Open, Instant)
                    Open = Open == true
                    if IconOpen == Open and not Instant then
                        return
                    end

                    IconOpen = Open
                    IconCycle = IconCycle + 1
                    local Cycle = IconCycle
                    local Rotation = Open and 180 or 0

                    if IconFadeTween then
                        IconFadeTween:Cancel()
                    end
                    if IconInnerFadeTween then
                        IconInnerFadeTween:Cancel()
                    end

                    local function ApplyIconOffsets()
                        if Open then
                            -- 180 degree rotation mirrors child offsets, so reverse the local
                            -- offsets to move the visible icon left/up and its bg right/down.
                            Icon.Position = UDim2.fromOffset(1, 1)
                            IconBg.Position = UDim2.fromOffset(0, 0)
                        else
                            Icon.Position = UDim2.fromOffset(0, 0)
                            IconBg.Position = UDim2.fromOffset(1, 1)
                        end
                    end

                    if Instant then
                        ApplyIconOffsets()
                        IconRoot.Rotation = Rotation
                        IconBg.ImageTransparency = 0
                        Icon.ImageTransparency = 0
                        return
                    end

                    local Info = TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    IconFadeTween = Library:Animate(IconBg, Info, {
                        ImageTransparency = 1
                    })
                    IconInnerFadeTween = Library:Animate(Icon, Info, {
                        ImageTransparency = 1
                    })

                    IconFadeTween.Completed:Connect(function(State)
                        if State ~= Enum.PlaybackState.Completed or IconCycle ~= Cycle then
                            return
                        end

                        ApplyIconOffsets()
                        IconRoot.Rotation = Rotation
                        IconFadeTween = Library:Animate(IconBg, Info, {
                            ImageTransparency = 0
                        })
                        IconInnerFadeTween = Library:Animate(Icon, Info, {
                            ImageTransparency = 0
                        })
                    end)
                end

                function Dropdown:Open()
                    Dropdown:SetIconOpen(true)
                    if Panels.Main.CurrentDropdown and Panels.Main.CurrentDropdown ~= Dropdown then
                        Panels.Main.CurrentDropdown:Close()
                    end
                    if Panels.Main.CurrentColorpicker then
                        Panels.Main.CurrentColorpicker:Close()
                    end
                    if Panels.Main.CurrentContext then
                        Panels.Main.CurrentContext:CloseContext()
                    end

                    local Target = Preview.AbsolutePosition + Vector2.new(0, Preview.AbsoluteSize.Y + 4)
                    local PanelTarget = Target - Vector2.new(1, 1)
                    Panel.Size = UDim2.fromOffset(math.floor(Preview.AbsoluteSize.X) + 2, PanelHeight + 2)
                    Panel.Position = UDim2.fromOffset(math.floor(PanelTarget.X), math.floor(PanelTarget.Y))
                    Panel.Visible = true

                    local Offset = PanelTarget - Panel.AbsolutePosition
                    Panel.Position = UDim2.fromOffset(
                        math.floor(Panel.Position.X.Offset + Offset.X),
                        math.floor(Panel.Position.Y.Offset + Offset.Y)
                    )

                    Panels.Main.CurrentDropdown = Dropdown

                    if FadeTween then FadeTween:Cancel() end
                    FadeTween = Library:Animate(Panel, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        GroupTransparency = 0
                    })
                end

                function Dropdown:Close()
                    Dropdown:SetIconOpen(false)
                    if Panels.Main.CurrentDropdown == Dropdown then
                        Panels.Main.CurrentDropdown = nil
                    end

                    if FadeTween then FadeTween:Cancel() end
                    FadeTween = Library:Animate(Panel, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        GroupTransparency = 1
                    })
                    FadeTween.Completed:Connect(function()
                        if Panel.GroupTransparency > 0.99 and Panels.Main.CurrentDropdown ~= Dropdown then
                            Panel.Visible = false
                        end
                    end)
                end

                Button.MouseButton1Click:Connect(function()
                    if Panel.Visible and Panels.Main.CurrentDropdown == Dropdown then
                        Dropdown:Close()
                    else
                        Dropdown:Open()
                    end
                end)

                InputHub.Began:Connect(function(Input)
                    if not Panel.Visible or Panels.Main.CurrentDropdown ~= Dropdown then
                        return
                    end

                    if Input.KeyCode == Enum.KeyCode.Escape then
                        Dropdown:Close()
                        return
                    end

                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                        return
                    end

                    local Mouse = Input.Position
                    local PanelPosition, PanelSize = Panel.AbsolutePosition, Panel.AbsoluteSize
                    local PreviewPosition, PreviewSize = Preview.AbsolutePosition, Preview.AbsoluteSize
                    local InsidePanel = Mouse.X >= PanelPosition.X and Mouse.X <= PanelPosition.X + PanelSize.X
                        and Mouse.Y >= PanelPosition.Y and Mouse.Y <= PanelPosition.Y + PanelSize.Y
                    local InsidePreview = Mouse.X >= PreviewPosition.X and Mouse.X <= PreviewPosition.X + PreviewSize.X
                        and Mouse.Y >= PreviewPosition.Y and Mouse.Y <= PreviewPosition.Y + PreviewSize.Y

                    if not InsidePanel and not InsidePreview then
                        Dropdown:Close()
                    end
                end)

                Dropdown:Refresh(false)

                if Settings.Flag then
                    Components[Settings.Flag] = {
                        Get = function()
                            return Dropdown:Get()
                        end,
                        Set = function(Value)
                            Dropdown:Set(Value)
                        end
                    }
                end

                return Dropdown
            end

            -- Shared typing visuals for single line boxes: gliding caret, letters that fade in,
            -- a selection highlight, and scrolling when the text is wider than the box.
            -- The real TextBox stays underneath and handles all input, its own text is hidden.
            local TextInputs = setmetatable({}, { __mode = "k" })
            local MeasureCache = {}
            local MeasureCount = 0

            local function MeasureText(Text, FontFace, TextSize)
                if Text == "" then
                    return 0
                end

                local Key = TextSize .. FontFace.Family .. FontFace.Weight.Value .. ":" .. Text
                local Cached = MeasureCache[Key]
                if Cached then
                    return Cached
                end

                local Params = Instance.new("GetTextBoundsParams")
                Params.Font = FontFace
                Params.Size = TextSize
                Params.Width = 1000000
                Params.Text = Text .. "|"
                local Success, Bounds = pcall(TextService.GetTextBoundsAsync, TextService, Params)
                Params.Text = "|"
                local EndSuccess, EndBounds = pcall(TextService.GetTextBoundsAsync, TextService, Params)
                Params:Destroy()
                if not (Success and EndSuccess) then
                    return #Text * TextSize * 0.5
                end

                if MeasureCount > 500 then
                    table.clear(MeasureCache)
                    MeasureCount = 0
                end
                local Width = Bounds.X - EndBounds.X
                MeasureCache[Key] = Width
                MeasureCount = MeasureCount + 1
                return Width
            end

            local function GetWordAt(Text, Cursor)
                local From, To = Cursor, Cursor
                while From > 1 and Text:sub(From - 1, From - 1):match("[%w_\128-\255]") do
                    From = From - 1
                end
                while To <= #Text and Text:sub(To, To):match("[%w_\128-\255]") do
                    To = To + 1
                end
                return From, To
            end

            local function SelectRange(Input, From, To)
                Input.CursorPosition = To
                Input.SelectionStart = From
            end

            local function CaretTransparency(Idle)
                if Idle < 0.45 then
                    return 0
                end
                return (1 - math.cos((Idle - 0.45) * math.pi * 2 / 1.1)) / 2
            end

            -- Ctrl+A, plus double click for a word and triple click for everything
            function Panels.Main:TrackSelection(Input)
                TextInputs[Input] = true

                local Clicks, LastClick, LastPosition = 0, 0, Vector3.zero
                Input.InputBegan:Connect(function(InputObject)
                    if InputObject.UserInputType ~= Enum.UserInputType.MouseButton1 then
                        return
                    end
                    local Now = os.clock()
                    local Near = (InputObject.Position - LastPosition).Magnitude < 6
                    Clicks = Near and Now - LastClick < 0.35 and Clicks + 1 or 1
                    LastClick, LastPosition = Now, InputObject.Position
                end)

                Input.InputEnded:Connect(function(InputObject)
                    if InputObject.UserInputType ~= Enum.UserInputType.MouseButton1 or Clicks < 2 then
                        return
                    end

                    local All = Clicks > 2
                    RunService.Heartbeat:Wait()
                    if not Input:IsFocused() or Input.CursorPosition < 1 then
                        return
                    end
                    if All then
                        SelectRange(Input, 1, #Input.Text + 1)
                    else
                        SelectRange(Input, GetWordAt(Input.Text, Input.CursorPosition))
                    end
                end)
            end

            InputHub.Began:Connect(function(InputObject)
                if InputObject.KeyCode ~= Enum.KeyCode.A then
                    return
                end
                if not (UserInputService:IsKeyDown(Enum.KeyCode.LeftControl) or UserInputService:IsKeyDown(Enum.KeyCode.RightControl)) then
                    return
                end
                local Input = UserInputService:GetFocusedTextBox()
                if Input and TextInputs[Input] then
                    SelectRange(Input, 1, #Input.Text + 1)
                end
            end)

            function Panels.Main:TextInput(Input, Centered)
                local Theme = Themes.Default
                local FontFace, TextSize = Input.FontFace, Input.TextSize
                local Placeholder = Input.PlaceholderText
                local FadeTime = 0.14

                local Clip = Instance.new("Frame")
                Clip.Name = "Text area"
                Clip.BackgroundTransparency = 1
                Clip.BorderSizePixel = 0
                Clip.ClipsDescendants = true
                Clip.Position = Input.Position
                Clip.Size = Input.Size
                Clip.Parent = Input.Parent

                Input.Position = UDim2.fromOffset(0, 0)
                Input.Size = UDim2.fromScale(1, 1)
                Input.TextTransparency = 1
                Input.PlaceholderText = ""
                Input.ZIndex = 3
                Input.Parent = Clip

                local Selection = Instance.new("Frame")
                Selection.Name = "Selection"
                Selection.BackgroundColor3 = Theme.Accent
                Selection.BackgroundTransparency = 1
                Selection.BorderSizePixel = 0
                Selection.AnchorPoint = Vector2.new(0, 0.5)
                Selection.ZIndex = 1
                Selection.Parent = Clip

                local Display = Instance.new("TextLabel")
                Display.Name = "Text"
                Display.FontFace = FontFace
                Display.TextColor3 = Theme.Text.Normal
                Display.TextSize = TextSize
                Display.RichText = true
                Display.Text = ""
                Display.BackgroundTransparency = 1
                Display.BorderSizePixel = 0
                Display.TextXAlignment = Enum.TextXAlignment.Left
                Display.TextYAlignment = Enum.TextYAlignment.Center
                Display.ZIndex = 2
                Display.Parent = Clip

                local Caret = Instance.new("Frame")
                Caret.Name = "Caret"
                Caret.BackgroundColor3 = Theme.Text.Normal
                Caret.BackgroundTransparency = 1
                Caret.BorderSizePixel = 0
                Caret.AnchorPoint = Vector2.new(0, 0.5)
                Caret.Size = UDim2.fromOffset(1, TextSize + 1)
                Caret.ZIndex = 4
                Caret.Parent = Clip

                local Fades = {}
                local LastText = Input.Text
                local LastCursor, LastSelection
                local Idle = 0
                local CaretX, CaretAlpha = 0, 0
                local SelectFrom, SelectTo, SelectAlpha = 0, 0, 0
                local Scroll, ScrollTarget = 0, 0
                local Connection

                local function Escape(Text)
                    return (Text:gsub("[&<>\"']", { ["&"] = "&amp;", ["<"] = "&lt;", [">"] = "&gt;", ['"'] = "&quot;", ["'"] = "&apos;" }))
                end

                local function Render(Text)
                    if Text == "" then
                        Display.Text = Placeholder ~= "" and '<font color="#' .. Themes:Hex(Theme.Text.Textbox) .. '">' .. Escape(Placeholder) .. "</font>" or ""
                        return
                    end

                    local Now = os.clock()
                    local Parts, Position = {}, 1
                    for _, Fade in Fades do
                        if Fade.From >= Position and Fade.To <= #Text then
                            local Hidden = math.clamp(1 - (Now - Fade.Time) / FadeTime, 0, 1)
                            table.insert(Parts, Escape(Text:sub(Position, Fade.From - 1)))
                            table.insert(Parts, string.format('<font transparency="%.2f">%s</font>', Hidden * Hidden, Escape(Text:sub(Fade.From, Fade.To))))
                            Position = Fade.To + 1
                        end
                    end
                    table.insert(Parts, Escape(Text:sub(Position)))
                    Display.Text = table.concat(Parts)
                end

                -- Finds what was inserted since the last change so only those letters fade in
                local function TrackChange(Text)
                    local Old = LastText
                    LastText = Text

                    local Limit = math.min(#Old, #Text)
                    local Start = 0
                    while Start < Limit and Old:byte(Start + 1) == Text:byte(Start + 1) do
                        Start = Start + 1
                    end
                    local End = 0
                    while End < Limit - Start and Old:byte(#Old - End) == Text:byte(#Text - End) do
                        End = End + 1
                    end

                    local Shift = #Text - #Old
                    local Kept = {}
                    for _, Fade in Fades do
                        if Fade.To <= Start then
                            table.insert(Kept, Fade)
                        elseif Fade.From > #Old - End then
                            Fade.From, Fade.To = Fade.From + Shift, Fade.To + Shift
                            table.insert(Kept, Fade)
                        end
                    end

                    local From, To = Start + 1, #Text - End
                    if To >= From and utf8.len(Text, From, To) and (To == #Text or utf8.len(Text, To + 1)) then
                        table.insert(Kept, { From = From, To = To, Time = os.clock() })
                    end
                    table.sort(Kept, function(A, B)
                        return A.From < B.From
                    end)
                    Fades = Kept
                end

                local function Step(Delta)
                    if not Input.Parent then
                        Connection:Disconnect()
                        Connection = nil
                        return
                    end

                    local Text = LastText
                    local Focused = Input:IsFocused()
                    local Glide = 1 - math.exp(-Delta * 30)
                    local View = Clip.AbsoluteSize.X
                    local Width = MeasureText(Text ~= "" and Text or Placeholder, FontFace, TextSize)

                    local Cursor = math.clamp(Input.CursorPosition, 1, #Text + 1)
                    local Anchor = Input.SelectionStart
                    if Input.CursorPosition < 1 then
                        Cursor = #Text + 1
                    end
                    local TargetX = MeasureText(Text:sub(1, Cursor - 1), FontFace, TextSize)

                    Idle = Idle + Delta
                    if Cursor ~= LastCursor or Anchor ~= LastSelection then
                        LastCursor, LastSelection = Cursor, Anchor
                        Idle = 0
                    end

                    -- Scrolling
                    local Origin = 0
                    if Centered then
                        Origin = math.floor((View - Width) / 2)
                    else
                        if not Focused then
                            ScrollTarget = 0
                        elseif TargetX - ScrollTarget > View - 2 then
                            ScrollTarget = TargetX - View + 2
                        elseif TargetX < ScrollTarget then
                            ScrollTarget = math.max(TargetX - 12, 0)
                        end
                        ScrollTarget = math.clamp(ScrollTarget, 0, math.max(Width - View + 2, 0))
                        Scroll = Scroll + (ScrollTarget - Scroll) * Glide
                        if math.abs(ScrollTarget - Scroll) < 0.5 then
                            Scroll = ScrollTarget
                        end
                        Origin = -math.round(Scroll)
                        Input.Position = UDim2.fromOffset(Origin, 0)
                        Input.Size = UDim2.new(0, math.max(Width + 4, View), 1, 0)
                    end
                    Display.Position = UDim2.fromOffset(Origin, 0)
                    Display.Size = UDim2.new(0, math.max(Width + 4, View), 1, 0)

                    -- Caret
                    if CaretAlpha < 0.05 then
                        CaretX = TargetX
                    end
                    CaretX = CaretX + (TargetX - CaretX) * Glide
                    if math.abs(TargetX - CaretX) < 0.3 then
                        CaretX = TargetX
                    end
                    CaretAlpha = CaretAlpha + ((Focused and 1 or 0) - CaretAlpha) * Glide
                    Caret.Position = UDim2.new(0, Origin + math.round(CaretX), 0.5, 0)
                    Caret.BackgroundTransparency = 1 - CaretAlpha * (1 - CaretTransparency(Idle))

                    -- Selection
                    local Selected = Focused and Anchor > 0 and Anchor ~= Cursor
                    if Selected then
                        local AnchorX = MeasureText(Text:sub(1, math.clamp(Anchor, 1, #Text + 1) - 1), FontFace, TextSize)
                        local From, To = math.min(AnchorX, TargetX), math.max(AnchorX, TargetX)
                        if SelectAlpha < 0.05 then
                            SelectFrom, SelectTo = From, From
                        end
                        SelectFrom = SelectFrom + (From - SelectFrom) * Glide
                        SelectTo = SelectTo + (To - SelectTo) * Glide
                    end
                    SelectAlpha = SelectAlpha + ((Selected and 1 or 0) - SelectAlpha) * Glide
                    Selection.BackgroundTransparency = 1 - 0.4 * SelectAlpha
                    Selection.Position = UDim2.new(0, Origin + math.round(SelectFrom), 0.5, 0)
                    Selection.Size = UDim2.fromOffset(math.round(SelectTo) - math.round(SelectFrom), TextSize + 2)

                    -- Letters
                    if #Fades > 0 then
                        local Now = os.clock()
                        for Index = #Fades, 1, -1 do
                            if Now - Fades[Index].Time >= FadeTime then
                                table.remove(Fades, Index)
                            end
                        end
                        Render(Text)
                    end

                    if not Focused and #Fades == 0 and Scroll == ScrollTarget and CaretAlpha < 0.01 and SelectAlpha < 0.01 then
                        Caret.BackgroundTransparency = 1
                        Selection.BackgroundTransparency = 1
                        CaretAlpha, SelectAlpha = 0, 0
                        Connection:Disconnect()
                        Connection = nil
                    end
                end

                local function Wake()
                    Idle = 0
                    if not Connection then
                        Connection = RunService.RenderStepped:Connect(Step)
                    end
                end

                Input:GetPropertyChangedSignal("Text"):Connect(function()
                    local Text = Input.Text
                    if Text == LastText then
                        return
                    end
                    TrackChange(Text)
                    Render(Text)
                    Wake()
                end)
                Input.Focused:Connect(Wake)
                Input.FocusLost:Connect(Wake)
                Clip:GetPropertyChangedSignal("AbsoluteSize"):Connect(Wake)
                Input.Destroying:Connect(function()
                    if Connection then
                        Connection:Disconnect()
                        Connection = nil
                    end
                end)

                Panels.Main:TrackSelection(Input)
                Render(LastText)
                Wake()
            end

            function Panels.Main:Textbox(Owner, Settings)
                Settings = Settings or {}
                local Theme = Themes.Default
                local Compact = Settings.Compact == true

                local Row = Instance.new("Frame")
                Row.Name = "Textbox"
                Row.BackgroundTransparency = 1
                Row.BorderSizePixel = 0
                Row.Size = Compact and UDim2.new(1, 0, 0, 20) or UDim2.new(1, 0, 0, 35)
                Row.LayoutOrder = #Owner.Elements:GetChildren()
                Row.Parent = Owner.Elements

                local Box = Instance.new("Frame")
                Box.Name = "Textbox"
                Box.Position = Compact and UDim2.fromOffset(9, 1) or UDim2.fromOffset(9, 16)
                Box.Size = UDim2.new(1, -18, 0, 18)
                Box.BackgroundColor3 = Theme.Backgrounds.First
                Box.BorderSizePixel = 0
                Box.Parent = Row

                local BoxInline = Instance.new("UIStroke")
                BoxInline.LineJoinMode = Enum.LineJoinMode.Miter
                BoxInline.Name = "Inline"
                BoxInline.Color = Theme.Outline.In
                BoxInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                BoxInline.Parent = Box

                local BoxOutline = Instance.new("UIStroke")
                BoxOutline.LineJoinMode = Enum.LineJoinMode.Miter
                BoxOutline.Name = "Outline"
                BoxOutline.Color = Theme.Outline.Out
                BoxOutline.Parent = Box

                local BoxGradient = Instance.new("UIGradient")
                BoxGradient.Name = "Gradient"
                BoxGradient.Rotation = 90
                BoxGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                })
                BoxGradient.Parent = Box

                local Hint = Library:Group(Box)
                Hint.Name = "Placeholder"
                Hint.BackgroundTransparency = 1
                Hint.BorderSizePixel = 0
                Hint.Size = UDim2.fromScale(1, 1)
                Library:SetGroup(Hint, 0)
                Hint.Parent = Box

                local HintLabel = Instance.new("TextLabel")
                HintLabel.Name = "Type here"
                HintLabel.FontFace = Assets.Fonts.Regular
                HintLabel.TextColor3 = Theme.Text.Textbox
                HintLabel.Text = Settings.Placeholder or (Compact and "Compact textbox..." or "Textbox...")
                HintLabel.BackgroundTransparency = 1
                HintLabel.BorderSizePixel = 0
                HintLabel.Size = UDim2.fromScale(1, 1)
                HintLabel.TextSize = 11
                HintLabel.TextXAlignment = Enum.TextXAlignment.Left
                HintLabel.TextYAlignment = Enum.TextYAlignment.Center
                HintLabel.Parent = Hint

                local HintStroke = Instance.new("UIStroke")
                HintStroke.LineJoinMode = Enum.LineJoinMode.Miter
                HintStroke.Name = "Outline"
                HintStroke.Color = Theme.Outline.TextOut
                HintStroke.Parent = HintLabel

                local HintPadding = Instance.new("UIPadding")
                HintPadding.PaddingBottom = UDim.new(0, 1)
                HintPadding.PaddingLeft = UDim.new(0, 4)
                HintPadding.Parent = HintLabel

                local Input = Instance.new("TextBox")
                Input.Name = "Input"
                Input.FontFace = Assets.Fonts.Regular
                Input.TextColor3 = Theme.Text.Normal
                Input.Text = ""
                Input.BackgroundTransparency = 1
                Input.BorderSizePixel = 0
                Input.Position = UDim2.fromOffset(4, 0)
                Input.Size = UDim2.new(1, -8, 1, -1)
                Input.TextSize = 11
                Input.TextXAlignment = Enum.TextXAlignment.Left
                Input.TextYAlignment = Enum.TextYAlignment.Center
                Input.ClearTextOnFocus = false
                Input.PlaceholderText = ""
                Input.Parent = Box
                Panels.Main:TextInput(Input)

                local Title
                if not Compact then
                    Title = Instance.new("TextLabel")
                    Title.Name = "Textbox title"
                    Title.FontFace = Assets.Fonts.Regular
                    Title.TextColor3 = Theme.Text.Unselected
                    Title.Text = Settings.Name or "Textbox"
                    Title.BackgroundTransparency = 1
                    Title.BorderSizePixel = 0
                    Title.Position = UDim2.fromOffset(0, -1)
                    Title.Size = UDim2.new(1, 0, 0, 13)
                    Title.TextSize = 11
                    Title.TextXAlignment = Enum.TextXAlignment.Left
                    Title.TextYAlignment = Enum.TextYAlignment.Center
                    Title.Parent = Row

                    local TitleStroke = Instance.new("UIStroke")
                    TitleStroke.LineJoinMode = Enum.LineJoinMode.Miter
                    TitleStroke.Name = "Outline"
                    TitleStroke.Color = Theme.Outline.TextOut
                    TitleStroke.Parent = Title

                    local TitlePadding = Instance.new("UIPadding")
                    TitlePadding.PaddingLeft = UDim.new(0, 8)
                    TitlePadding.Parent = Title
                end

                local Textbox = {
                    Window = Owner.Window,
                    Frame = Row,
                    Box = Box,
                    Input = Input,
                    Hint = Hint,
                    Flag = Settings.Flag,
                    Callback = Settings.Callback,
                    Value = ""
                }

                local HintTween
                local FocusTween
                local TitleTween
                local Syncing = false

                function Textbox:Set(Value, Fire)
                    Value = tostring(Value or "")
                    Syncing = true
                    Input.Text = Value
                    Syncing = false
                    Textbox.Value = Value

                    local Target = Value == "" and 0 or 1
                    if HintTween then
                        HintTween:Cancel()
                    end
                    if Library:GetGroup(Hint) ~= Target then
                        HintTween = Library:Animate(Hint, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            GroupTransparency = Target
                        })
                    end

                    if Textbox.Flag then
                        Flags[Textbox.Flag] = Value
                    end
                    if Fire ~= false and Textbox.Callback then
                        Textbox.Callback(Value)
                    end
                end

                function Textbox:Get()
                    return Textbox.Value
                end

                function Textbox:Focus()
                    Input:CaptureFocus()
                end

                function Textbox:SelectAll()
                    Input:CaptureFocus()
                    SelectRange(Input, 1, #Input.Text + 1)
                end

                Input:GetPropertyChangedSignal("Text"):Connect(function()
                    if Syncing then
                        return
                    end
                    Textbox:Set(Input.Text)
                end)

                Input.Focused:Connect(function()
                    if FocusTween then
                        FocusTween:Cancel()
                    end
                    FocusTween = Library:Animate(BoxInline, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Color = Theme.Accent
                    })

                    if Title then
                        if TitleTween then
                            TitleTween:Cancel()
                        end
                        TitleTween = Library:Animate(Title, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            TextColor3 = Theme.Text.Normal
                        })
                    end
                end)

                Input.FocusLost:Connect(function()
                    if FocusTween then
                        FocusTween:Cancel()
                    end
                    FocusTween = Library:Animate(BoxInline, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Color = Theme.Outline.In
                    })

                    if Title then
                        if TitleTween then
                            TitleTween:Cancel()
                        end
                        TitleTween = Library:Animate(Title, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            TextColor3 = Theme.Text.Unselected
                        })
                    end
                end)

                Textbox:Set(Settings.Default or "", false)

                if Settings.Flag then
                    Components[Settings.Flag] = {
                        Get = function()
                            return Textbox:Get()
                        end,
                        Set = function(Value)
                            Textbox:Set(Value)
                        end
                    }
                end

                return Textbox
            end

            function Panels.Main:Editor(Owner, Settings)
                Settings = Settings or {}
                local Theme = Themes.Default
                -- Plain uses the same font as the rest of the UI instead of the code font
                local Plain = Settings.Plain == true
                local CodeTextSize = Plain and 11 or 14
                local MonoEnum = Enum.Font.RobotoMono
                local CodeFace = Plain and Assets.Fonts.Regular or Assets.Fonts.Mono or Font.fromEnum(MonoEnum)
                local MeasureWidth = MeasureText

                local Palette = {
                    Comment = "#6E6A7E",
                    Keyword = "#C792EA",
                    Literal = "#FF9CAC",
                    String = "#C3E88D",
                    Number = "#F78C6C",
                    Function = "#82AAFF",
                    Builtin = "#FFCB6B",
                    Property = "#B2CCD6",
                    Operator = "#89DDFF"
                }

                local Keywords = {
                    ["and"] = true,
                    ["break"] = true,
                    ["do"] = true,
                    ["else"] = true,
                    ["elseif"] = true,
                    ["end"] = true,
                    ["for"] = true,
                    ["function"] = true,
                    ["if"] = true,
                    ["in"] = true,
                    ["local"] = true,
                    ["not"] = true,
                    ["or"] = true,
                    ["repeat"] = true,
                    ["return"] = true,
                    ["then"] = true,
                    ["until"] = true,
                    ["while"] = true,
                    ["continue"] = true,
                    ["export"] = true,
                    ["type"] = true
                }

                local Literals = {
                    ["true"] = true,
                    ["false"] = true,
                    ["nil"] = true
                }

                local Builtins = {}
                for _, Name in ipairs({
                    "game",
                    "workspace",
                    "script",
                    "_G",
                    "shared",
                    "self",
                    "print",
                    "warn",
                    "error",
                    "assert",
                    "pcall",
                    "xpcall",
                    "pairs",
                    "ipairs",
                    "next",
                    "select",
                    "type",
                    "typeof",
                    "tostring",
                    "tonumber",
                    "rawget",
                    "rawset",
                    "rawequal",
                    "rawlen",
                    "setmetatable",
                    "getmetatable",
                    "unpack",
                    "require",
                    "loadstring",
                    "load",
                    "dofile",
                    "collectgarbage",
                    "string",
                    "table",
                    "math",
                    "coroutine",
                    "os",
                    "bit32",
                    "utf8",
                    "debug",
                    "task",
                    "tick",
                    "time",
                    "wait",
                    "delay",
                    "spawn",
                    "elapsedTime",
                    "settings",
                    "UserSettings",
                    "setclipboard",
                    "getclipboard",
                    "writefile",
                    "readfile",
                    "appendfile",
                    "isfile",
                    "isfolder",
                    "delfile",
                    "delfolder",
                    "listfiles",
                    "makefolder",
                    "getgenv",
                    "getrenv",
                    "gethui",
                    "getcustomasset",
                    "syn",
                    "request",
                    "http",
                    "fireclickdetector",
                    "firetouchinterest",
                    "fireproximityprompt",
                    "Instance",
                    "Vector2",
                    "Vector3",
                    "CFrame",
                    "Color3",
                    "UDim",
                    "UDim2",
                    "TweenInfo",
                    "Enum",
                    "Ray",
                    "Rect",
                    "Region3",
                    "NumberRange",
                    "NumberSequence",
                    "NumberSequenceKeypoint",
                    "ColorSequence",
                    "ColorSequenceKeypoint",
                    "BrickColor",
                    "Random",
                    "Faces",
                    "Axes",
                    "PhysicalProperties",
                    "RaycastParams",
                    "OverlapParams",
                    "Font",
                    "DateTime",
                    "RaycastResult",
                    "PathWaypoint"
                }) do
                    Builtins[Name] = true
                end

                local MultiOperators = {
                    ["..."] = true,
                    ["..="] = true,
                    ["//="] = true,
                    [".."] = true,
                    ["=="] = true,
                    ["~="] = true,
                    ["<="] = true,
                    [">="] = true,
                    ["::"] = true,
                    ["//"] = true,
                    ["+="] = true,
                    ["-="] = true,
                    ["*="] = true,
                    ["/="] = true,
                    ["%="] = true,
                    ["^="] = true,
                    ["->"] = true
                }

                local function EscapeRich(Text)
                    return (Text:gsub("&", "&amp;"):gsub("<", "&lt;"):gsub(">", "&gt;"))
                end

                local function HexColor(Color)
                    return string.format(
                        "#%02X%02X%02X",
                        math.floor(math.clamp(Color.R, 0, 1) * 255 + 0.5),
                        math.floor(math.clamp(Color.G, 0, 1) * 255 + 0.5),
                        math.floor(math.clamp(Color.B, 0, 1) * 255 + 0.5)
                    )
                end

                local PlaceholderColor = HexColor(Theme.Text.Textbox)

                local function ReadLongBracket(Source, Start)
                    local StartIndex, BodyStart, EqualSigns = string.find(Source, "%[(=*)%[", Start)
                    if StartIndex ~= Start then
                        return nil
                    end
                    local CloseStart, CloseEnd = string.find(Source, "]" .. EqualSigns .. "]", BodyStart + 1, true)
                    if CloseStart then
                        return Source:sub(Start, CloseEnd), CloseEnd + 1
                    end
                    return Source:sub(Start), #Source + 1
                end

                local function HighlightLua(Source)
                    local Length = #Source
                    local Out = {}
                    local Index = 1
                    local LastSig = nil

                    local function Emit(Hex, Text)
                        if Hex then
                            Out[#Out + 1] = '<font color="' .. Hex .. '">' .. EscapeRich(Text) .. "</font>"
                        else
                            Out[#Out + 1] = EscapeRich(Text)
                        end
                    end

                    local function MatchAt(Pattern)
                        local StartIndex, EndIndex = string.find(Source, Pattern, Index)
                        if StartIndex == Index then
                            return Source:sub(StartIndex, EndIndex), EndIndex + 1
                        end
                        return nil
                    end

                    while Index <= Length do
                        local Ch = Source:sub(Index, Index)
                        local NextCh = Source:sub(Index + 1, Index + 1)

                        if Ch:match("%s") then
                            local Token, NextIndex = MatchAt("%s+")
                            Emit(nil, Token)
                            Index = NextIndex
                        elseif Ch == "-" and NextCh == "-" then
                            local Token, NextIndex
                            if Source:sub(Index + 2, Index + 2) == "[" then
                                local Long, After = ReadLongBracket(Source, Index + 2)
                                if Long then
                                    Token = "--" .. Long
                                    NextIndex = After
                                end
                            end
                            if not Token then
                                local LineEnd = string.find(Source, "\n", Index + 2, true)
                                if LineEnd then
                                    Token = Source:sub(Index, LineEnd - 1)
                                    NextIndex = LineEnd
                                else
                                    Token = Source:sub(Index)
                                    NextIndex = Length + 1
                                end
                            end
                            Emit(Palette.Comment, Token)
                            Index = NextIndex
                        elseif Ch == "[" and (NextCh == "[" or NextCh == "=") then
                            local Long, After = ReadLongBracket(Source, Index)
                            if Long then
                                Emit(Palette.String, Long)
                                LastSig = "value"
                                Index = After
                            else
                                Emit(nil, Ch)
                                LastSig = Ch
                                Index = Index + 1
                            end
                        elseif Ch == '"' or Ch == "'" then
                            local J = Index + 1
                            while J <= Length do
                                local Current = Source:sub(J, J)
                                if Current == "\\" then
                                    J = J + 2
                                elseif Current == Ch then
                                    J = J + 1
                                    break
                                elseif Current == "\n" then
                                    break
                                else
                                    J = J + 1
                                end
                            end
                            if J > Length + 1 then
                                J = Length + 1
                            end
                            Emit(Palette.String, Source:sub(Index, J - 1))
                            LastSig = "value"
                            Index = J
                        elseif Ch:match("[%a_]") then
                            local Token, NextIndex = MatchAt("[%a_][%w_]*")
                            local Hex
                            if Keywords[Token] then
                                Hex = Palette.Keyword
                            elseif Literals[Token] then
                                Hex = Palette.Literal
                            elseif Builtins[Token] then
                                Hex = Palette.Builtin
                            else
                                local Look = NextIndex
                                while true do
                                    local LookCh = Source:sub(Look, Look)
                                    if LookCh == " " or LookCh == "\t" then
                                        Look = Look + 1
                                    else
                                        break
                                    end
                                end
                                local LookCh = Source:sub(Look, Look)
                                if LastSig == "." or LastSig == ":" then
                                    local Called = LookCh == "(" or LookCh == "{" or LookCh == '"' or LookCh == "'"
                                    Hex = Called and Palette.Function or Palette.Property
                                elseif LookCh == "(" then
                                    Hex = Palette.Function
                                end
                            end
                            Emit(Hex, Token)
                            LastSig = "value"
                            Index = NextIndex
                        elseif Ch:match("%d") or (Ch == "." and NextCh:match("%d")) then
                            local Token, NextIndex
                            if Ch == "0" and (NextCh == "x" or NextCh == "X") then
                                Token, NextIndex = MatchAt("0[xX][%da-fA-F_]+")
                            elseif Ch == "0" and (NextCh == "b" or NextCh == "B") then
                                Token, NextIndex = MatchAt("0[bB][01_]+")
                            end
                            if not Token then
                                Token, NextIndex = MatchAt("%d[%d_]*%.?[%d_]*[eE][%+%-]?[%d_]+")
                                if not Token then
                                    Token, NextIndex = MatchAt("%d[%d_]*%.?[%d_]*")
                                end
                                if not Token then
                                    Token, NextIndex = MatchAt("%.%d[%d_]*[eE][%+%-]?[%d_]+")
                                end
                                if not Token then
                                    Token, NextIndex = MatchAt("%.%d[%d_]*")
                                end
                                if not Token then
                                    Token = Ch
                                    NextIndex = Index + 1
                                end
                            end
                            Emit(Palette.Number, Token)
                            LastSig = "value"
                            Index = NextIndex
                        else
                            local Three = Source:sub(Index, Index + 2)
                            local Two = Source:sub(Index, Index + 1)
                            if MultiOperators[Three] then
                                Emit(Palette.Operator, Three)
                                LastSig = Three
                                Index = Index + 3
                            elseif MultiOperators[Two] then
                                Emit(Palette.Operator, Two)
                                LastSig = Two
                                Index = Index + 2
                            elseif Ch:match("[%+%-%*/%%%^%#=<>~]") then
                                Emit(Palette.Operator, Ch)
                                LastSig = Ch
                                Index = Index + 1
                            else
                                Emit(nil, Ch)
                                LastSig = Ch
                                Index = Index + 1
                            end
                        end
                    end

                    return table.concat(Out)
                end

                local Row = Instance.new("Frame")
                Row.Name = "Editor"
                Row.BackgroundTransparency = 1
                Row.BorderSizePixel = 0
                Row.Size = UDim2.new(1, 0, 0, tonumber(Settings.Height) or 160)
                Row.LayoutOrder = #Owner.Elements:GetChildren()
                Row.Parent = Owner.Elements

                local Title = Instance.new("TextLabel")
                Title.Name = "Editor title"
                Title.FontFace = Assets.Fonts.Regular
                Title.TextColor3 = Theme.Text.Unselected
                Title.Text = Settings.Name or "editor"
                Title.BackgroundTransparency = 1
                Title.BorderSizePixel = 0
                Title.Position = UDim2.fromOffset(0, -1)
                Title.Size = UDim2.new(1, 0, 0, 13)
                Title.TextSize = 11
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.TextYAlignment = Enum.TextYAlignment.Center
                Title.Parent = Row

                local TitleStroke = Instance.new("UIStroke")
                TitleStroke.LineJoinMode = Enum.LineJoinMode.Miter
                TitleStroke.Name = "Outline"
                TitleStroke.Color = Theme.Outline.TextOut
                TitleStroke.Parent = Title

                local TitlePadding = Instance.new("UIPadding")
                TitlePadding.PaddingLeft = UDim.new(0, 8)
                TitlePadding.Parent = Title

                local Box = Instance.new("Frame")
                Box.Name = "Editor"
                Box.Position = UDim2.fromOffset(9, 16)
                Box.Size = UDim2.new(1, -18, 1, -16)
                Box.BackgroundColor3 = Theme.Backgrounds.First
                Box.BorderSizePixel = 0
                Box.Parent = Row

                local BoxInline = Instance.new("UIStroke")
                BoxInline.LineJoinMode = Enum.LineJoinMode.Miter
                BoxInline.Name = "Inline"
                BoxInline.Color = Theme.Outline.In
                BoxInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                BoxInline.Parent = Box

                local BoxOutline = Instance.new("UIStroke")
                BoxOutline.LineJoinMode = Enum.LineJoinMode.Miter
                BoxOutline.Name = "Outline"
                BoxOutline.Color = Theme.Outline.Out
                BoxOutline.Parent = Box

                local BoxGradient = Instance.new("UIGradient")
                BoxGradient.Name = "Gradient"
                BoxGradient.Rotation = 90
                BoxGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                })
                BoxGradient.Parent = Box

                local Scroll = Instance.new("ScrollingFrame")
                Scroll.Name = "Scroll"
                Scroll.Active = true
                Scroll.BackgroundTransparency = 1
                Scroll.BorderSizePixel = 0
                Scroll.Position = UDim2.fromOffset(1, 1)
                Scroll.Size = UDim2.new(1, -2, 1, -2)
                Scroll.CanvasPosition = Vector2.new(0, 0)
                Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
                Scroll.ElasticBehavior = Enum.ElasticBehavior.Never
                Scroll.TopImage = "rbxassetid://4796133259"
                Scroll.MidImage = "rbxassetid://4796133259"
                Scroll.BottomImage = "rbxassetid://4796133259"
                Scroll.HorizontalScrollBarInset = Enum.ScrollBarInset.None
                Scroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
                Scroll.ScrollBarImageColor3 = Theme.Accent
                Scroll.ScrollBarImageTransparency = 0
                Scroll.ScrollBarThickness = 2
                Scroll.ScrollingDirection = Enum.ScrollingDirection.XY
                Scroll.ScrollingEnabled = true
                Scroll.Parent = Box

                local SelectionLayer = Instance.new("Frame")
                SelectionLayer.Name = "Selection"
                SelectionLayer.BackgroundTransparency = 1
                SelectionLayer.BorderSizePixel = 0
                SelectionLayer.Position = UDim2.fromOffset(6, 5)
                SelectionLayer.Size = UDim2.new(1, -12, 1, -10)
                SelectionLayer.ClipsDescendants = false
                SelectionLayer.ZIndex = 1
                SelectionLayer.Parent = Scroll

                local Highlight = Instance.new("TextLabel")
                Highlight.Name = "Highlight"
                Highlight.RichText = true
                Highlight.FontFace = CodeFace
                Highlight.TextColor3 = Theme.Text.Normal
                Highlight.Text = ""
                Highlight.TextSize = CodeTextSize
                Highlight.TextWrapped = false
                Highlight.TextScaled = false
                Highlight.TextXAlignment = Enum.TextXAlignment.Left
                Highlight.TextYAlignment = Enum.TextYAlignment.Top
                Highlight.BackgroundTransparency = 1
                Highlight.BorderSizePixel = 0
                Highlight.Position = UDim2.fromOffset(6, 5)
                Highlight.Size = UDim2.new(1, -12, 1, -10)
                Highlight.ZIndex = 2
                Highlight.Parent = Scroll

                local Caret = Instance.new("Frame")
                Caret.Name = "Caret"
                Caret.BackgroundColor3 = Theme.Text.Normal
                Caret.BorderSizePixel = 0
                Caret.Size = UDim2.fromOffset(1, CodeTextSize)
                Caret.ZIndex = 4
                Caret.Visible = false
                Caret.Parent = Scroll

                local Input = Instance.new("TextBox")
                Input.Name = "Input"
                Input.FontFace = CodeFace
                Input.TextColor3 = Theme.Text.Normal
                Input.TextTransparency = 1
                Input.PlaceholderColor3 = Theme.Text.Textbox
                Input.PlaceholderText = ""
                Input.Text = ""
                Input.TextSize = CodeTextSize
                Input.TextWrapped = false
                Input.MultiLine = true
                Input.ClearTextOnFocus = false
                Input.TextXAlignment = Enum.TextXAlignment.Left
                Input.TextYAlignment = Enum.TextYAlignment.Top
                Input.BackgroundTransparency = 1
                Input.BorderSizePixel = 0
                Input.Position = UDim2.fromOffset(6, 5)
                Input.Size = UDim2.new(1, -12, 1, -10)
                Input.ZIndex = 3
                Input.Parent = Scroll
                Panels.Main:TrackSelection(Input)

                local function MeasureText(Text)
                    local Success, Bounds = pcall(function()
                        return TextService:GetTextBoundsAsync({
                            Text = Text,
                            Font = CodeFace,
                            Size = CodeTextSize,
                            Width = 100000,
                            Height = 100000
                        })
                    end)
                    if Success and typeof(Bounds) == "Vector2" then
                        return Bounds
                    end
                    return TextService:GetTextSize(Text, CodeTextSize, MonoEnum, Vector2.new(100000, 100000))
                end

                local NarrowBounds = MeasureText("M")
                local WideBounds = MeasureText(string.rep("M", 500))
                local CharWidth = WideBounds.X / 500
                if CharWidth <= 0 then
                    CharWidth = NarrowBounds.X > 0 and NarrowBounds.X or CodeTextSize * 0.6
                end
                local LineHeight = NarrowBounds.Y
                local MultiBounds = MeasureText(string.rep("M\n", 9) .. "M")
                if MultiBounds.Y >= NarrowBounds.Y * 5 then
                    LineHeight = MultiBounds.Y / 10
                end
                if LineHeight <= 0 then
                    LineHeight = CodeTextSize + 2
                end
                if Plain then
                    local Params = Instance.new("GetTextBoundsParams")
                    Params.Font = CodeFace
                    Params.Size = CodeTextSize
                    Params.Width = 100000
                    Params.Text = string.rep("M\n", 9) .. "M"
                    local Success, Bounds = pcall(TextService.GetTextBoundsAsync, TextService, Params)
                    Params:Destroy()
                    LineHeight = Success and Bounds.Y / 10 or CodeTextSize
                end

                local function TextWidth(Text)
                    return Plain and MeasureWidth(Text, CodeFace, CodeTextSize) or #Text * CharWidth
                end

                local Editor = {
                    Window = Owner.Window,
                    Frame = Row,
                    Box = Box,
                    Input = Input,
                    Scroll = Scroll,
                    Highlight = Highlight,
                    Flag = Settings.Flag,
                    Callback = Settings.Callback,
                    Value = ""
                }

                local Syncing = false
                local FocusTween
                local TitleTween
                local TextVersion = 0
                local BlinkReset = os.clock()
                local SelectionFrames = {}
                local SelectionSignature = nil
                local RenderConnection
                local TabConnection
                local LastCursorPos
                local LastSelectionStart
                local LastTextVersion
                local SmoothX, SmoothY

                local function GetTextMetrics(Text)
                    local Lines, MaxWidth = 0, 0
                    for Line in (Text .. "\n"):gmatch("(.-)\n") do
                        Lines = Lines + 1
                        MaxWidth = math.max(MaxWidth, TextWidth(Line))
                    end
                    return Lines, MaxWidth
                end

                local function UpdateSize()
                    if not Scroll.Parent then
                        return
                    end
                    local Viewport = Scroll.AbsoluteSize
                    local Text = Editor.Value or ""
                    local LineCount, MaxWidth = GetTextMetrics(Text)
                    local ContentWidth = math.max(MaxWidth + 22, Viewport.X + 2, 60)
                    local ContentHeight = math.max(LineCount * LineHeight + 16, Viewport.Y + 2, 30)
                    local InnerWidth = math.max(ContentWidth - 12, 30)
                    local InnerHeight = math.max(ContentHeight - 10, 20)
                    Input.Size = UDim2.fromOffset(InnerWidth, InnerHeight)
                    Highlight.Size = UDim2.fromOffset(InnerWidth, InnerHeight)
                    SelectionLayer.Size = UDim2.fromOffset(InnerWidth, InnerHeight)
                    Scroll.CanvasSize = UDim2.fromOffset(ContentWidth, ContentHeight)
                end

                local function UpdateHighlight()
                    local Text = Editor.Value or ""
                    if Text == "" then
                        local Placeholder = Settings.Placeholder or ""
                        if Placeholder ~= "" then
                            Highlight.Text = '<font color="' .. PlaceholderColor .. '">' .. EscapeRich(Placeholder) .. "</font>"
                        else
                            Highlight.Text = ""
                        end
                    else
                        Highlight.Text = HighlightLua(Text)
                    end
                end

                local function GetLineColumn(Text, Offset)
                    local Prefix = Text:sub(1, Offset)
                    local _, Newlines = Prefix:gsub("\n", "\n")
                    local LastNewline = Prefix:match(".*()\n") or 0
                    return Newlines + 1, Offset - LastNewline
                end

                local function DrawSelection(StartOffset, EndOffset)
                    if EndOffset <= StartOffset then
                        if SelectionSignature ~= "none" then
                            SelectionSignature = "none"
                            for _, Frame in ipairs(SelectionFrames) do
                                Frame.Visible = false
                            end
                        end
                        return
                    end

                    local Signature = StartOffset .. ":" .. EndOffset .. ":" .. TextVersion
                    if SelectionSignature == Signature then
                        return
                    end
                    SelectionSignature = Signature

                    local Text = Editor.Value or ""
                    local Lines = {}
                    for Line in (Text .. "\n"):gmatch("(.-)\n") do
                        Lines[#Lines + 1] = Line
                    end

                    local FrameCount = 0
                    local LineStart = 0
                    for LineIndex, Line in ipairs(Lines) do
                        local LineLength = #Line
                        local LineEnd = LineStart + LineLength
                        if EndOffset > LineStart and StartOffset <= LineEnd then
                            local From = math.max(StartOffset, LineStart)
                            local To = math.min(EndOffset, LineEnd)
                            local Extend = 0
                            if EndOffset > LineEnd and LineIndex < #Lines then
                                Extend = 1
                            end
                            local Left = TextWidth(Line:sub(1, From - LineStart))
                            local Width = TextWidth(Line:sub(1, To - LineStart)) - Left + Extend * TextWidth(" ")
                            if Width > 0 then
                                FrameCount = FrameCount + 1
                                local Rect = SelectionFrames[FrameCount]
                                if not Rect then
                                    Rect = Instance.new("Frame")
                                    Rect.Name = "Selection"
                                    Rect.BackgroundColor3 = Theme.Accent
                                    Rect.BackgroundTransparency = 0.72
                                    Rect.BorderSizePixel = 0
                                    Rect.ZIndex = 1
                                    Rect.Parent = SelectionLayer
                                    SelectionFrames[FrameCount] = Rect
                                end
                                Rect.Position = UDim2.fromOffset(Left, (LineIndex - 1) * LineHeight)
                                Rect.Size = UDim2.fromOffset(Width, LineHeight)
                                Rect.Visible = true
                            end
                        end
                        LineStart = LineEnd + 1
                        if LineStart > EndOffset then
                            break
                        end
                    end

                    for Index = FrameCount + 1, #SelectionFrames do
                        SelectionFrames[Index].Visible = false
                    end
                end

                function Editor:Set(Value, Fire)
                    Value = tostring(Value or "")
                    local Changed = Value ~= Editor.Value

                    Syncing = true
                    Input.Text = Value
                    Syncing = false
                    Editor.Value = Value
                    TextVersion = TextVersion + 1
                    UpdateHighlight()
                    UpdateSize()
                    BlinkReset = os.clock()

                    if Changed then
                        Highlight.TextTransparency = 0.35
                        if Editor.TextTween then
                            Editor.TextTween:Cancel()
                        end
                        Editor.TextTween = Library:Animate(Highlight, TweenInfo.new(0.14, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            TextTransparency = 0
                        })
                    end

                    if Editor.Flag then
                        Flags[Editor.Flag] = Value
                    end
                    if Fire ~= false and Editor.Callback then
                        Editor.Callback(Value)
                    end
                end

                function Editor:Get()
                    return Editor.Value
                end

                function Editor:Focus()
                    Input:CaptureFocus()
                    BlinkReset = os.clock()
                end

                function Editor:SelectAll()
                    Input:CaptureFocus()
                    Input.SelectionStart = 1
                    Input.CursorPosition = #Input.Text + 1
                    BlinkReset = os.clock()
                end

                function Editor:CopyAll()
                    if type(setclipboard) == "function" then
                        return pcall(setclipboard, Input.Text)
                    end
                    return false
                end

                Input:GetPropertyChangedSignal("Text"):Connect(function()
                    if Syncing then
                        return
                    end
                    Editor.Value = Input.Text
                    TextVersion = TextVersion + 1
                    UpdateHighlight()
                    UpdateSize()
                    BlinkReset = os.clock()
                    if Editor.Flag then
                        Flags[Editor.Flag] = Editor.Value
                    end
                    if Editor.Callback then
                        Editor.Callback(Editor.Value)
                    end
                end)

                Scroll:GetPropertyChangedSignal("AbsoluteSize"):Connect(UpdateSize)

                Input.Focused:Connect(function()
                    BlinkReset = os.clock()
                    if FocusTween then
                        FocusTween:Cancel()
                    end
                    FocusTween = Library:Animate(BoxInline, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Color = Theme.Accent
                    })

                    if TitleTween then
                        TitleTween:Cancel()
                    end
                    TitleTween = Library:Animate(Title, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        TextColor3 = Theme.Text.Normal
                    })
                end)

                Input.FocusLost:Connect(function()
                    BlinkReset = os.clock()
                    if FocusTween then
                        FocusTween:Cancel()
                    end
                    FocusTween = Library:Animate(BoxInline, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Color = Theme.Outline.In
                    })

                    if TitleTween then
                        TitleTween:Cancel()
                    end
                    TitleTween = Library:Animate(Title, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        TextColor3 = Theme.Text.Unselected
                    })
                end)

                RenderConnection = RunService.RenderStepped:Connect(function(Delta)
                    if not Row.Parent then
                        if RenderConnection then
                            RenderConnection:Disconnect()
                            RenderConnection = nil
                        end
                        return
                    end

                    local Focused = Input:IsFocused()
                    if not Focused then
                        Caret.Visible = false
                        DrawSelection(0, 0)
                        LastCursorPos = nil
                        LastSelectionStart = nil
                        SmoothX, SmoothY = nil, nil
                        return
                    end

                    local Text = Editor.Value or ""
                    local TextLength = #Text
                    local CursorPos = Input.CursorPosition
                    if type(CursorPos) ~= "number" or CursorPos < 1 then
                        CursorPos = TextLength + 1
                    end
                    CursorPos = math.clamp(CursorPos, 1, TextLength + 1)
                    local SelectionStart = Input.SelectionStart

                    local HasSelection = type(SelectionStart) == "number" and SelectionStart > 0 and SelectionStart ~= CursorPos
                    if HasSelection then
                        local ClampedSelection = math.clamp(SelectionStart, 1, TextLength + 1)
                        local StartOffset = math.min(ClampedSelection, CursorPos) - 1
                        local EndOffset = math.max(ClampedSelection, CursorPos) - 1
                        DrawSelection(StartOffset, EndOffset)
                    else
                        DrawSelection(0, 0)
                    end

                    local Line, Column = GetLineColumn(Text, CursorPos - 1)
                    local CaretX = 6 + TextWidth(Text:sub(CursorPos - Column, CursorPos - 1))
                    local CaretY = 5 + (Line - 1) * LineHeight
                    local Glide = 1 - math.exp(-Delta * 30)
                    SmoothX = SmoothX and SmoothX + (CaretX - SmoothX) * Glide or CaretX
                    SmoothY = SmoothY and SmoothY + (CaretY - SmoothY) * Glide or CaretY
                    Caret.Position = UDim2.fromOffset(math.round(SmoothX), math.round(SmoothY))
                    Caret.Size = UDim2.fromOffset(1, LineHeight)

                    if CursorPos ~= LastCursorPos or SelectionStart ~= LastSelectionStart or TextVersion ~= LastTextVersion then
                        BlinkReset = os.clock()
                        LastCursorPos = CursorPos
                        LastSelectionStart = SelectionStart
                        LastTextVersion = TextVersion

                        local Position = Scroll.CanvasPosition
                        local Viewport = Scroll.AbsoluteSize
                        local NewX, NewY = Position.X, Position.Y
                        if CaretX - NewX < 0 then
                            NewX = math.max(CaretX - 4, 0)
                        elseif CaretX + CharWidth - NewX > Viewport.X then
                            NewX = CaretX + CharWidth - Viewport.X + 4
                        end
                        if CaretY - NewY < 0 then
                            NewY = math.max(CaretY - 4, 0)
                        elseif CaretY + LineHeight - NewY > Viewport.Y then
                            NewY = CaretY + LineHeight - Viewport.Y + 4
                        end
                        if NewX ~= Position.X or NewY ~= Position.Y then
                            Scroll.CanvasPosition = Vector2.new(NewX, NewY)
                        end
                    end

                    Caret.Visible = true
                    Caret.BackgroundTransparency = HasSelection and 0 or CaretTransparency(os.clock() - BlinkReset)
                end)

                TabConnection = InputHub.Began:Connect(function(InputObject)
                    if not Row.Parent or not Input:IsFocused() then
                        return
                    end
                    if InputObject.KeyCode ~= Enum.KeyCode.Tab then
                        return
                    end

                    local Text = Input.Text
                    local CursorPos = Input.CursorPosition
                    if type(CursorPos) ~= "number" or CursorPos < 1 then
                        CursorPos = #Text + 1
                    end
                    CursorPos = math.clamp(CursorPos, 1, #Text + 1)
                    local SelectionPos = Input.SelectionStart
                    local RangeStart, RangeEnd = CursorPos, CursorPos
                    if type(SelectionPos) == "number" and SelectionPos > 0 and SelectionPos ~= CursorPos then
                        RangeStart = math.min(SelectionPos, CursorPos)
                        RangeEnd = math.max(SelectionPos, CursorPos)
                    end

                    local Indent = "    "
                    Input.Text = Text:sub(1, RangeStart - 1) .. Indent .. Text:sub(RangeEnd)
                    local NextPosition = RangeStart + #Indent
                    Input.SelectionStart = NextPosition
                    Input.CursorPosition = NextPosition
                    Input:CaptureFocus()
                end)

                Row.Destroying:Connect(function()
                    if RenderConnection then
                        RenderConnection:Disconnect()
                        RenderConnection = nil
                    end
                    if TabConnection then
                        TabConnection:Disconnect()
                        TabConnection = nil
                    end
                    if Editor.TextTween then
                        Editor.TextTween:Cancel()
                        Editor.TextTween = nil
                    end
                    if FocusTween then
                        FocusTween:Cancel()
                        FocusTween = nil
                    end
                    if TitleTween then
                        TitleTween:Cancel()
                        TitleTween = nil
                    end
                end)

                Editor:Set(Settings.Default or "", false)

                if Settings.Flag then
                    Components[Settings.Flag] = {
                        Get = function()
                            return Editor:Get()
                        end,
                        Set = function(Value)
                            Editor:Set(Value)
                        end
                    }
                end

                task.defer(UpdateSize)

                return Editor
            end

            function Panels.Main:List(Owner, Settings)
                Settings = Settings or {}
                local Theme = Themes.Default
                local Items = Settings.Items or Settings.Options or {}
                local SelectedIndex = 1

                if Settings.Default ~= nil then
                    if type(Settings.Default) == "number" and Items[Settings.Default] ~= nil then
                        SelectedIndex = Settings.Default
                    else
                        for Index, Item in ipairs(Items) do
                            if Item == Settings.Default then
                                SelectedIndex = Index
                                break
                            end
                        end
                    end
                end

                local Height = tonumber(Settings.Height or Settings.Size or Settings.MaxHeight)
                if not Height then
                    local Total = 6 + #Items * 13 + math.max(#Items - 1, 0) * 3 + 7 + 2
                    Height = math.min(Total, 118)
                end
                Height = math.clamp(Height, 24, 600)

                local Row = Instance.new("Frame")
                Row.Name = "List"
                Row.BackgroundTransparency = 1
                Row.BorderSizePixel = 0
                Row.Size = UDim2.new(1, 0, 0, Height + 17)
                Row.LayoutOrder = #Owner.Elements:GetChildren()
                Row.Parent = Owner.Elements

                local Title = Instance.new("TextLabel")
                Title.Name = "List title"
                Title.FontFace = Assets.Fonts.Regular
                Title.TextColor3 = Theme.Text.Unselected
                Title.Text = Settings.Name or "List"
                Title.BackgroundTransparency = 1
                Title.BorderSizePixel = 0
                Title.Position = UDim2.fromOffset(0, -1)
                Title.Size = UDim2.new(1, 0, 0, 13)
                Title.TextSize = 11
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.TextYAlignment = Enum.TextYAlignment.Center
                Title.Parent = Row

                local TitleOutline = Instance.new("UIStroke")
                TitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                TitleOutline.Name = "Outline"
                TitleOutline.Color = Theme.Outline.TextOut
                TitleOutline.Parent = Title

                local TitlePadding = Instance.new("UIPadding")
                TitlePadding.PaddingLeft = UDim.new(0, 8)
                TitlePadding.Parent = Title

                local Panel = Instance.new("Frame")
                Panel.Name = "List"
                Panel.Position = UDim2.fromOffset(9, 16)
                Panel.Size = UDim2.new(1, -18, 0, Height)
                Panel.BackgroundColor3 = Theme.Backgrounds.First
                Panel.BorderSizePixel = 0
                Panel.ClipsDescendants = true
                Panel.Parent = Row

                local Inline = Instance.new("UIStroke")
                Inline.LineJoinMode = Enum.LineJoinMode.Miter
                Inline.Name = "Inline"
                Inline.Color = Theme.Outline.In
                Inline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                Inline.Parent = Panel

                local Outline = Instance.new("UIStroke")
                Outline.LineJoinMode = Enum.LineJoinMode.Miter
                Outline.Name = "Outline"
                Outline.Color = Theme.Outline.Out
                Outline.Parent = Panel

                local Gradient = Instance.new("UIGradient")
                Gradient.Name = "Gradient"
                Gradient.Rotation = 90
                Gradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                })
                Gradient.Parent = Panel

                local Holder = Instance.new("Frame")
                Holder.Name = "Options"
                Holder.Position = UDim2.fromOffset(1, 1)
                Holder.Size = UDim2.new(1, -2, 1, -1)
                Holder.BackgroundTransparency = 1
                Holder.BorderSizePixel = 0
                Holder.Parent = Panel

                local Scroll = Instance.new("ScrollingFrame")
                Scroll.Name = "ScrollingFrame"
                Scroll.Active = true
                Scroll.AutomaticCanvasSize = Enum.AutomaticSize.Y
                Scroll.BackgroundTransparency = 1
                Scroll.BorderSizePixel = 0
                Scroll.CanvasPosition = Vector2.new(0, 0)
                Scroll.CanvasSize = UDim2.new(0, 0, 0, 0)
                Scroll.ElasticBehavior = Enum.ElasticBehavior.Never
                Scroll.TopImage = "rbxassetid://4796133259"
                Scroll.MidImage = "rbxassetid://4796133259"
                Scroll.BottomImage = "rbxassetid://4796133259"
                Scroll.HorizontalScrollBarInset = Enum.ScrollBarInset.None
                Scroll.VerticalScrollBarInset = Enum.ScrollBarInset.None
                Scroll.ScrollBarImageColor3 = Theme.Accent
                Scroll.ScrollBarImageTransparency = 0
                Scroll.ScrollBarThickness = 2
                Scroll.ScrollingDirection = Enum.ScrollingDirection.Y
                Scroll.ScrollingEnabled = true
                Scroll.Size = UDim2.new(1, 0, 1, -1)
                Scroll.Parent = Holder

                local Layout = Instance.new("UIListLayout")
                Layout.FillDirection = Enum.FillDirection.Vertical
                Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                Layout.VerticalAlignment = Enum.VerticalAlignment.Top
                Layout.Padding = UDim.new(0, 3)
                Layout.SortOrder = Enum.SortOrder.LayoutOrder
                Layout.Parent = Scroll

                local Padding = Instance.new("UIPadding")
                Padding.PaddingTop = UDim.new(0, 6)
                Padding.PaddingBottom = UDim.new(0, 7)
                Padding.Parent = Scroll

                local Info = TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                local Options = {}
                local TextTweens = {}
                local RowTweens = {}
                local List = {
                    Window = Owner.Window,
                    Frame = Row,
                    Panel = Panel,
                    Scroll = Scroll,
                    Flag = Settings.Flag,
                    Callback = Settings.Callback,
                    Value = Items[SelectedIndex],
                    SelectedIndex = SelectedIndex
                }

                function List:AddOption(Item, Index, Animated)
                    local Frame = Library:Group(Scroll)
                    Frame.Name = "Option"
                    Frame.BackgroundTransparency = 1
                    Frame.BorderSizePixel = 0
                    Frame.ClipsDescendants = true
                    Frame.LayoutOrder = Index
                    Frame.Size = UDim2.new(1, 0, 0, Animated and 0 or 13)
                    Library:SetGroup(Frame, Animated and 1 or 0)
                    Frame.Parent = Scroll

                    local Option = Instance.new("TextButton")
                    Option.Name = "Option"
                    Option.Size = UDim2.fromScale(1, 1)
                    Option.BackgroundTransparency = 1
                    Option.BorderSizePixel = 0
                    Option.AutoButtonColor = false
                    Option.Text = tostring(Item)
                    Option.FontFace = Assets.Fonts.Regular
                    Option.TextSize = 11
                    Option.TextColor3 = Index == SelectedIndex and Theme.Accent or Theme.Text.Unselected
                    Option.TextXAlignment = Enum.TextXAlignment.Left
                    Option.TextYAlignment = Enum.TextYAlignment.Center
                    Option.Parent = Frame

                    local Stroke = Instance.new("UIStroke")
                    Stroke.LineJoinMode = Enum.LineJoinMode.Miter
                    Stroke.Name = "Outline"
                    Stroke.Color = Theme.Outline.TextOut
                    Stroke.Parent = Option

                    local TextPadding = Instance.new("UIPadding")
                    TextPadding.PaddingLeft = UDim.new(0, 8)
                    TextPadding.Parent = Option

                    local Entry = {
                        Frame = Frame,
                        Button = Option,
                        Value = Item,
                        Index = Index
                    }

                    Option.MouseEnter:Connect(function()
                        if Entry.Removing or List.Value == Entry.Value then
                            return
                        end
                        TextTweens[Entry] = Library:Animate(Option, TweenInfo.new(0.1, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            TextColor3 = Theme.Text.Normal
                        }, TextTweens[Entry])
                    end)

                    Option.MouseLeave:Connect(function()
                        TextTweens[Entry] = Library:Animate(Option, Info, {
                            TextColor3 = List.Value == Entry.Value and Theme.Accent or Theme.Text.Unselected
                        }, TextTweens[Entry])
                    end)

                    Option.MouseButton1Click:Connect(function()
                        if not Entry.Removing then
                            List:Set(Entry.Value)
                        end
                    end)

                    if Animated then
                        RowTweens[Entry] = Library:Animate(Frame, Info, {
                            Size = UDim2.new(1, 0, 0, 13),
                            GroupTransparency = 0
                        }, RowTweens[Entry])
                    end

                    return Entry
                end

                function List:RemoveOption(Entry)
                    Entry.Removing = true
                    if TextTweens[Entry] then
                        TextTweens[Entry]:Cancel()
                    end
                    RowTweens[Entry] = Library:Animate(Entry.Frame, Info, {
                        Size = UDim2.new(1, 0, 0, 0),
                        GroupTransparency = 1
                    }, RowTweens[Entry])
                    RowTweens[Entry].Completed:Connect(function(State)
                        if State == Enum.PlaybackState.Completed and Entry.Removing then
                            Entry.Frame:Destroy()
                            RowTweens[Entry] = nil
                        end
                    end)
                end

                for Index, Item in ipairs(Items) do
                    Options[Index] = List:AddOption(Item, Index, false)
                end

                function List:Refresh(Fire)
                    List.Value = Items[List.SelectedIndex]

                    for _, Entry in ipairs(Options) do
                        TextTweens[Entry] = Library:Animate(Entry.Button, Info, {
                            TextColor3 = Entry.Value == List.Value and Theme.Accent or Theme.Text.Unselected
                        }, TextTweens[Entry])
                    end

                    if List.Flag then
                        Flags[List.Flag] = List.Value
                    end
                    if Fire ~= false and List.Callback then
                        List.Callback(List.Value)
                    end
                end

                function List:Set(Value, Fire)
                    local Index
                    if type(Value) == "number" and Items[Value] ~= nil then
                        Index = Value
                    else
                        for Candidate, Item in ipairs(Items) do
                            if Item == Value then
                                Index = Candidate
                                break
                            end
                        end
                    end
                    if not Index then
                        return
                    end
                    List.SelectedIndex = Index
                    List:Refresh(Fire)
                end

                function List:Get()
                    return List.Value
                end

                function List:Clear()
                    List.SelectedIndex = 0
                    List:Refresh(false)
                end

                function List:SetItems(NewItems)
                    local Previous = List.Value
                    local Old = Options
                    local New = {}

                    for _, Entry in ipairs(Old) do
                        Entry.Keep = false
                    end

                    for Index, Item in ipairs(NewItems or {}) do
                        local Existing
                        for _, Entry in ipairs(Old) do
                            if not Entry.Keep and Entry.Value == Item then
                                Existing = Entry
                                break
                            end
                        end

                        if Existing then
                            Existing.Keep = true
                            Existing.Index = Index
                            Existing.Frame.LayoutOrder = Index
                            New[Index] = Existing
                        else
                            local Entry = List:AddOption(Item, Index, true)
                            Entry.Keep = true
                            New[Index] = Entry
                        end
                    end

                    for _, Entry in ipairs(Old) do
                        if not Entry.Keep then
                            List:RemoveOption(Entry)
                        end
                    end

                    Items = NewItems or {}
                    Options = New
                    SelectedIndex = 1
                    for Index, Item in ipairs(Items) do
                        if Item == Previous then
                            SelectedIndex = Index
                            break
                        end
                    end
                    List.SelectedIndex = SelectedIndex
                    List:Refresh(false)
                end

                List:Refresh(false)

                -- A highlight that is still animating would end on the old theme's color
                Row.Destroying:Connect(Themes:OnChange(function()
                    List:Refresh(false)
                end))

                if Settings.Flag then
                    Components[Settings.Flag] = {
                        Get = function()
                            return List:Get()
                        end,
                        Set = function(Value)
                            List:Set(Value)
                        end
                    }
                end

                return List
            end

            function Panels.Main:Button(Owner, Settings)
                Settings = Settings or {}
                local Theme = Themes.Default

                local Row = Instance.new("Frame")
                Row.Name = "Button"
                Row.BackgroundTransparency = 1
                Row.BorderSizePixel = 0
                Row.Size = UDim2.new(1, 0, 0, 20)
                Row.LayoutOrder = #Owner.Elements:GetChildren()
                Row.Parent = Owner.Elements

                local Buttons = Instance.new("Frame")
                Buttons.Name = "Buttons"
                Buttons.BackgroundTransparency = 1
                Buttons.BorderSizePixel = 0
                Buttons.Position = UDim2.fromOffset(9, 1)
                Buttons.Size = UDim2.new(1, -18, 0, 18)
                Buttons.Parent = Row

                local Layout = Instance.new("UIListLayout")
                Layout.FillDirection = Enum.FillDirection.Horizontal
                Layout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                Layout.VerticalAlignment = Enum.VerticalAlignment.Center
                Layout.HorizontalFlex = Enum.UIFlexAlignment.Fill
                Layout.VerticalFlex = Enum.UIFlexAlignment.Fill
                Layout.Padding = UDim.new(0, 6)
                Layout.SortOrder = Enum.SortOrder.LayoutOrder
                Layout.Wraps = false
                Layout.Parent = Buttons

                local Button = {
                    Window = Owner.Window,
                    Frame = Row,
                    Buttons = Buttons,
                    Items = {}
                }

                function Button:Add(Config)
                    Config = Config or {}

                    local Box = Instance.new("Frame")
                    Box.Name = "Button"
                    Box.Size = UDim2.new(1, 0, 1, 0)
                    Box.BackgroundColor3 = Theme.Backgrounds.First
                    Box.BorderSizePixel = 0
                    Box.LayoutOrder = #Button.Items + 1
                    Box.Parent = Buttons

                    local Inline = Instance.new("UIStroke")
                    Inline.LineJoinMode = Enum.LineJoinMode.Miter
                    Inline.Name = "Inline"
                    Inline.Color = Theme.Outline.In
                    Inline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    Inline.Parent = Box

                    local Outline = Instance.new("UIStroke")
                    Outline.LineJoinMode = Enum.LineJoinMode.Miter
                    Outline.Name = "Outline"
                    Outline.Color = Theme.Outline.Out
                    Outline.Parent = Box

                    local Gradient = Instance.new("UIGradient")
                    Gradient.Name = "Gradient"
                    Gradient.Rotation = 90
                    Gradient.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                    })
                    Gradient.Parent = Box

                    local Title = Instance.new("TextLabel")
                    Title.Name = "Button title"
                    Title.FontFace = Assets.Fonts.Regular
                    Title.TextColor3 = Theme.Text.Unselected
                    Title.Text = Config.Name or "Button"
                    Title.BackgroundTransparency = 1
                    Title.BorderSizePixel = 0
                    Title.Size = UDim2.fromScale(1, 1)
                    Title.TextSize = 11
                    Title.TextXAlignment = Enum.TextXAlignment.Center
                    Title.TextYAlignment = Enum.TextYAlignment.Center
                    Title.Parent = Box

                    local TitleOutline = Instance.new("UIStroke")
                    TitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    TitleOutline.Name = "Outline"
                    TitleOutline.Color = Theme.Outline.TextOut
                    TitleOutline.Parent = Title

                    local TextPadding = Instance.new("UIPadding")
                    TextPadding.PaddingBottom = UDim.new(0, 1)
                    TextPadding.Parent = Title

                    local Hit = Instance.new("TextButton")
                    Hit.Name = "Hit"
                    Hit.BackgroundTransparency = 1
                    Hit.BorderSizePixel = 0
                    Hit.AutoButtonColor = false
                    Hit.Text = ""
                    Hit.Size = UDim2.fromScale(1, 1)
                    Hit.ZIndex = 5
                    Hit.Parent = Box

                    local Item = {
                        Frame = Box,
                        Title = Title,
                        Callback = Config.Callback,
                        Hovering = false,
                        Pressing = false
                    }

                    function Item:Refresh(Duration)
                        Duration = Duration or 0.12
                        local Info = TweenInfo.new(Duration, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)

                        local Background = Theme.Backgrounds.First
                        local TextColor = Theme.Text.Unselected
                        local StrokeColor = Theme.Outline.In

                        if Item.Pressing then
                            Background = Theme.Accent
                            TextColor = Theme.Text.Normal
                            StrokeColor = Theme.Accent
                        elseif Item.Hovering then
                            Background = Theme.Outline.In
                            TextColor = Theme.Text.Normal
                            StrokeColor = Theme.Accent
                        end

                        Item.FillTween = Library:Animate(Box, Info, { BackgroundColor3 = Background }, Item.FillTween)
                        Item.ColorTween = Library:Animate(Title, Info, { TextColor3 = TextColor }, Item.ColorTween)
                        Item.LineTween = Library:Animate(Inline, Info, { Color = StrokeColor }, Item.LineTween)
                    end

                    function Item:Add(Config)
                        return Button:Add(Config)
                    end
                    Item.AddButton = Item.Add
                    Item.Button = Item.Add

                    Hit.MouseEnter:Connect(function()
                        Item.Hovering = true
                        Item:Refresh(0.12)
                    end)

                    Hit.MouseLeave:Connect(function()
                        Item.Hovering = false
                        Item.Pressing = false
                        Item:Refresh(0.14)
                    end)

                    Hit.MouseButton1Down:Connect(function()
                        Item.Pressing = true
                        Item:Refresh(0.06)
                    end)

                    Hit.MouseButton1Up:Connect(function()
                        Item.Pressing = false
                        Item:Refresh(0.14)
                    end)

                    Hit.MouseButton1Click:Connect(function()
                        if Item.Callback then
                            Item.Callback()
                        end
                    end)

                    Button.Items[#Button.Items + 1] = Item
                    return Item
                end

                function Button:AddButton(Config)
                    return Button:Add(Config)
                end

                function Button:Button(Config)
                    return Button:Add(Config)
                end

                Button:Add(Settings)

                return Button
            end

            function Panels.Main:Slider(Owner, Settings)
                Settings = Settings or {}
                local Theme = Themes.Default
                local Compact = Settings.Compact == true
                local Min = tonumber(Settings.Min or Settings.Minimum) or 0
                local Max = tonumber(Settings.Max or Settings.Maximum) or 100
                if Max < Min then
                    Min, Max = Max, Min
                end
                local Step = tonumber(Settings.Step or Settings.Increment) or 1
                if Step <= 0 then
                    Step = 1
                end
                local Suffix = Settings.Suffix
                if Suffix == nil then
                    Suffix = "%"
                end

                local Row = Instance.new("Frame")
                Row.Name = "Slider"
                Row.BackgroundTransparency = 1
                Row.BorderSizePixel = 0
                Row.Size = Compact and UDim2.new(1, 0, 0, 15) or UDim2.new(1, 0, 0, 30)
                Row.LayoutOrder = #Owner.Elements:GetChildren()
                Row.Parent = Owner.Elements

                local Track = Instance.new("Frame")
                Track.Name = "Slider"
                Track.Position = Compact and UDim2.fromOffset(9, 1) or UDim2.fromOffset(9, 16)
                Track.Size = UDim2.new(1, -18, 0, 13)
                Track.BackgroundColor3 = Theme.Backgrounds.First
                Track.BorderSizePixel = 0
                Track.Parent = Row

                local TrackInline = Instance.new("UIStroke")
                TrackInline.LineJoinMode = Enum.LineJoinMode.Miter
                TrackInline.Name = "Inline"
                TrackInline.Color = Theme.Outline.In
                TrackInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                TrackInline.Parent = Track

                local TrackOutline = Instance.new("UIStroke")
                TrackOutline.LineJoinMode = Enum.LineJoinMode.Miter
                TrackOutline.Name = "Outline"
                TrackOutline.Color = Theme.Outline.Out
                TrackOutline.Parent = Track

                local TrackGradient = Instance.new("UIGradient")
                TrackGradient.Name = "Gradient"
                TrackGradient.Rotation = 90
                TrackGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                })
                TrackGradient.Parent = Track

                local Fill = Instance.new("Frame")
                Fill.Name = "Fill"
                Fill.Size = UDim2.new(0, 0, 1, 0)
                Fill.BackgroundColor3 = Theme.Accent
                Fill.BorderSizePixel = 0
                Fill.Parent = Track

                local FillGradient = Instance.new("UIGradient")
                FillGradient.Name = "Gradient"
                FillGradient.Rotation = 90
                FillGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                })
                FillGradient.Parent = Fill

                local FillInline = Instance.new("UIStroke")
                FillInline.LineJoinMode = Enum.LineJoinMode.Miter
                FillInline.Name = "Accent Inline"
                FillInline.Color = Theme.Accent
                FillInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                FillInline.Parent = Fill

                -- The outline needs two pixels, on a thinner fill it would be drawn past the slider's edge
                local function RefreshFillInline()
                    FillInline.Enabled = Fill.AbsoluteSize.X >= 2
                end
                Fill:GetPropertyChangedSignal("AbsoluteSize"):Connect(RefreshFillInline)
                RefreshFillInline()

                local Title = Instance.new("TextLabel")
                Title.Name = "Slider title"
                Title.FontFace = Assets.Fonts.Regular
                Title.TextColor3 = Theme.Text.Unselected
                Title.Text = Settings.Name or "Slider"
                Title.BackgroundTransparency = 1
                Title.BorderSizePixel = 0
                Title.Position = Compact and UDim2.fromOffset(0, 0) or UDim2.fromOffset(0, -1)
                Title.Size = Compact and UDim2.fromScale(1, 1) or UDim2.new(1, 0, 0, 13)
                Title.TextSize = 11
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.TextYAlignment = Enum.TextYAlignment.Center
                Title.Parent = Compact and Track or Row

                local TitleStroke = Instance.new("UIStroke")
                TitleStroke.LineJoinMode = Enum.LineJoinMode.Miter
                TitleStroke.Name = "Outline"
                TitleStroke.Color = Theme.Outline.TextOut
                TitleStroke.Parent = Title

                local TitlePadding = Instance.new("UIPadding")
                TitlePadding.PaddingLeft = UDim.new(0, Compact and 2 or 8)
                TitlePadding.Parent = Title

                local ValueText = Instance.new("TextLabel")
                ValueText.Name = "Slider value"
                ValueText.FontFace = Assets.Fonts.Regular
                ValueText.TextColor3 = Theme.Text.Unselected
                ValueText.Text = ""
                ValueText.BackgroundTransparency = 1
                ValueText.BorderSizePixel = 0
                ValueText.Position = Compact and UDim2.fromOffset(0, 0) or UDim2.fromOffset(0, -1)
                ValueText.Size = Compact and UDim2.fromScale(1, 1) or UDim2.new(1, 0, 0, 13)
                ValueText.TextSize = 11
                ValueText.TextXAlignment = Enum.TextXAlignment.Right
                ValueText.TextYAlignment = Enum.TextYAlignment.Center
                ValueText.Parent = Compact and Track or Row

                local ValueOutline = Instance.new("UIStroke")
                ValueOutline.LineJoinMode = Enum.LineJoinMode.Miter
                ValueOutline.Name = "Outline"
                ValueOutline.Color = Theme.Outline.TextOut
                ValueOutline.Parent = ValueText

                local ValuePadding = Instance.new("UIPadding")
                ValuePadding.PaddingRight = UDim.new(0, Compact and 2 or 9)
                ValuePadding.Parent = ValueText

                local Hit = Instance.new("TextButton")
                Hit.Name = "Hit"
                Hit.BackgroundTransparency = 1
                Hit.BorderSizePixel = 0
                Hit.AutoButtonColor = false
                Hit.Text = ""
                Hit.Position = Track.Position
                Hit.Size = Track.Size
                Hit.ZIndex = 20
                Hit.Parent = Row

                local Slider = {
                    Window = Owner.Window,
                    Frame = Row,
                    Track = Track,
                    Fill = Fill,
                    ValueText = ValueText,
                    Flag = Settings.Flag,
                    Callback = Settings.Callback,
                    Min = Min,
                    Max = Max,
                    Step = Step,
                    Suffix = Suffix,
                    Value = Min
                }

                local FillTween

                function Slider:Set(Value, Fire)
                    Value = tonumber(Value) or Min
                    Value = math.clamp(Value, Min, Max)
                    Value = Min + math.floor((Value - Min) / Step + 0.5) * Step
                    Value = math.clamp(Value, Min, Max)

                    Slider.Value = Value
                    local Fraction = Max > Min and (Value - Min) / (Max - Min) or 0

                    FillTween = Library:Animate(Fill, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Size = UDim2.new(Fraction, 0, 1, 0)
                    }, FillTween)

                    local Text
                    if Step % 1 == 0 then
                        Text = tostring(math.floor(Value + 0.5))
                    else
                        Text = string.format("%.2f", Value):gsub("0+$", ""):gsub("%.$", "")
                    end
                    ValueText.Text = Text .. Suffix

                    if Slider.Flag then
                        Flags[Slider.Flag] = Value
                    end
                    if Fire ~= false and Slider.Callback then
                        Slider.Callback(Value)
                    end
                end

                function Slider:Get()
                    return Slider.Value
                end

                local Popup = Instance.new("CanvasGroup")
                Popup.Name = "Slider input"
                Popup.BackgroundTransparency = 1
                Popup.BorderSizePixel = 0
                Popup.Size = UDim2.fromOffset(92, 30)
                Popup.GroupTransparency = 1
                Popup.Visible = false
                Popup.ZIndex = 105
                Popup.Parent = Owner.Window.ScreenGui

                local Body = Instance.new("Frame")
                Body.Name = "Body"
                Body.Position = UDim2.fromOffset(1, 1)
                Body.Size = UDim2.new(1, -2, 1, -2)
                Body.BackgroundColor3 = Theme.Backgrounds.Second
                Body.BorderSizePixel = 0
                Body.Parent = Popup

                local BodyOutline = Instance.new("UIStroke")
                BodyOutline.LineJoinMode = Enum.LineJoinMode.Miter
                BodyOutline.Name = "Outline"
                BodyOutline.Color = Theme.Outline.Out
                BodyOutline.Parent = Body

                local BodyInline = Instance.new("UIStroke")
                BodyInline.LineJoinMode = Enum.LineJoinMode.Miter
                BodyInline.Name = "Inline"
                BodyInline.Color = Theme.Outline.In
                BodyInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                BodyInline.Parent = Body

                local Box = Instance.new("Frame")
                Box.Name = "Input"
                Box.Position = UDim2.fromOffset(5, 5)
                Box.Size = UDim2.new(1, -10, 1, -10)
                Box.BackgroundColor3 = Theme.Backgrounds.First
                Box.BorderSizePixel = 0
                Box.Parent = Body

                local BoxOutline = Instance.new("UIStroke")
                BoxOutline.LineJoinMode = Enum.LineJoinMode.Miter
                BoxOutline.Name = "Outline"
                BoxOutline.Color = Theme.Outline.Out
                BoxOutline.Parent = Box

                local BoxInline = Instance.new("UIStroke")
                BoxInline.LineJoinMode = Enum.LineJoinMode.Miter
                BoxInline.Name = "Inline"
                BoxInline.Color = Theme.Outline.In
                BoxInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                BoxInline.Parent = Box

                local Field = Instance.new("TextBox")
                Field.Name = "Value"
                Field.FontFace = Assets.Fonts.Regular
                Field.TextColor3 = Theme.Text.Normal
                Field.PlaceholderColor3 = Theme.Text.Textbox
                Field.PlaceholderText = "value"
                Field.Text = ""
                Field.BackgroundTransparency = 1
                Field.BorderSizePixel = 0
                Field.Size = UDim2.fromScale(1, 1)
                Field.TextSize = 11
                Field.TextXAlignment = Enum.TextXAlignment.Center
                Field.TextYAlignment = Enum.TextYAlignment.Center
                Field.ClearTextOnFocus = false
                Field.Parent = Box
                Panels.Main:TextInput(Field, true)

                local PopupTween
                local Syncing = false

                function Slider:OpenInput()
                    if Panels.Main.CurrentSliderInput and Panels.Main.CurrentSliderInput ~= Slider then
                        Panels.Main.CurrentSliderInput:CloseInput()
                    end
                    if Panels.Main.CurrentDropdown then
                        Panels.Main.CurrentDropdown:Close()
                    end
                    if Panels.Main.CurrentColorpicker then
                        Panels.Main.CurrentColorpicker:Close()
                    end
                    if Panels.Main.CurrentContext then
                        Panels.Main.CurrentContext:CloseContext()
                    end
                    if Panels.Main.CurrentKeybind and Panels.Main.CurrentKeybind.CloseKeybindMenu then
                        Panels.Main.CurrentKeybind:CloseKeybindMenu()
                    end

                    local Target = Vector2.new(Track.AbsolutePosition.X - 1, Track.AbsolutePosition.Y + Track.AbsoluteSize.Y + 3)
                    Popup.Position = UDim2.fromOffset(math.floor(Target.X), math.floor(Target.Y))
                    Popup.Visible = true

                    local Offset = Target - Popup.AbsolutePosition
                    Popup.Position = UDim2.fromOffset(
                        math.floor(Popup.Position.X.Offset + Offset.X),
                        math.floor(Popup.Position.Y.Offset + Offset.Y)
                    )

                    Panels.Main.CurrentSliderInput = Slider
                    Syncing = true
                    if Slider.Step % 1 == 0 then
                        Field.Text = tostring(math.floor(Slider.Value + 0.5))
                    else
                        Field.Text = string.format("%.2f", Slider.Value):gsub("0+$", ""):gsub("%.$", "")
                    end
                    Syncing = false

                    if PopupTween then
                        PopupTween:Cancel()
                    end
                    PopupTween = Library:Animate(Popup, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        GroupTransparency = 0
                    })

                    task.defer(function()
                        if Panels.Main.CurrentSliderInput == Slider and Popup.Visible then
                            Field:CaptureFocus()
                            SelectRange(Field, 1, #Field.Text + 1)
                        end
                    end)
                end

                function Slider:CloseInput()
                    if Panels.Main.CurrentSliderInput == Slider then
                        Panels.Main.CurrentSliderInput = nil
                    end
                    if Field:IsFocused() then
                        Field:ReleaseFocus()
                    end

                    if PopupTween then
                        PopupTween:Cancel()
                    end
                    PopupTween = Library:Animate(Popup, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        GroupTransparency = 1
                    })
                    PopupTween.Completed:Connect(function()
                        if Popup.GroupTransparency > 0.99 and Panels.Main.CurrentSliderInput ~= Slider then
                            Popup.Visible = false
                        end
                    end)
                end

                Field:GetPropertyChangedSignal("Text"):Connect(function()
                    if Syncing or Panels.Main.CurrentSliderInput ~= Slider then
                        return
                    end
                    local Number = tonumber(Field.Text)
                    if Number then
                        Slider:Set(Number)
                    end
                end)

                Field.FocusLost:Connect(function(EnterPressed)
                    if not EnterPressed then
                        return
                    end
                    local Number = tonumber(Field.Text)
                    if Number then
                        Slider:Set(Number)
                    end
                    Slider:CloseInput()
                end)

                Hit.MouseButton2Click:Connect(function()
                    if Popup.Visible and Panels.Main.CurrentSliderInput == Slider then
                        Slider:CloseInput()
                    else
                        Slider:OpenInput()
                    end
                end)

                InputHub.Began:Connect(function(Input)
                    if not Popup.Visible or Panels.Main.CurrentSliderInput ~= Slider then
                        return
                    end

                    if Input.KeyCode == Enum.KeyCode.Escape then
                        Slider:CloseInput()
                        return
                    end

                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.MouseButton2 and Input.UserInputType ~= Enum.UserInputType.Touch then
                        return
                    end

                    local Mouse = Input.Position
                    local PanelPosition, PanelSize = Popup.AbsolutePosition, Popup.AbsoluteSize
                    local TrackPosition, TrackSize = Track.AbsolutePosition, Track.AbsoluteSize
                    local InsidePanel = Mouse.X >= PanelPosition.X and Mouse.X <= PanelPosition.X + PanelSize.X
                        and Mouse.Y >= PanelPosition.Y and Mouse.Y <= PanelPosition.Y + PanelSize.Y
                    local InsideTrack = Mouse.X >= TrackPosition.X and Mouse.X <= TrackPosition.X + TrackSize.X
                        and Mouse.Y >= TrackPosition.Y and Mouse.Y <= TrackPosition.Y + TrackSize.Y

                    if not InsidePanel and not InsideTrack then
                        Slider:CloseInput()
                    end
                end)

                local Dragging = false

                Hit.InputBegan:Connect(function(Input)
                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                        return
                    end
                    Dragging = true

                    local Fraction = math.clamp((Input.Position.X - Track.AbsolutePosition.X) / math.max(Track.AbsoluteSize.X, 1), 0, 1)
                    Slider:Set(Min + Fraction * (Max - Min))
                end)

                InputHub.Changed:Connect(function(Input)
                    if not Dragging or (Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch) then
                        return
                    end

                    local Fraction = math.clamp((Input.Position.X - Track.AbsolutePosition.X) / math.max(Track.AbsoluteSize.X, 1), 0, 1)
                    Slider:Set(Min + Fraction * (Max - Min))
                end)

                InputHub.Ended:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        Dragging = false
                    end
                end)

                Slider:Set(Settings.Default or Min, false)

                if Settings.Flag then
                    Components[Settings.Flag] = {
                        Get = function()
                            return Slider:Get()
                        end,
                        Set = function(Value)
                            Slider:Set(Value)
                        end
                    }
                end

                return Slider
            end

            function Panels.Main:RangeSlider(Owner, Settings)
                Settings = Settings or {}
                local Theme = Themes.Default
                local Compact = Settings.Compact == true
                local Min = tonumber(Settings.Min or Settings.Minimum) or 0
                local Max = tonumber(Settings.Max or Settings.Maximum) or 100
                if Max < Min then
                    Min, Max = Max, Min
                end
                local Step = tonumber(Settings.Step or Settings.Increment) or 1
                if Step <= 0 then
                    Step = 1
                end
                local Suffix = Settings.Suffix
                if Suffix == nil then
                    Suffix = "%"
                end

                local Row = Instance.new("Frame")
                Row.Name = "Range slider"
                Row.BackgroundTransparency = 1
                Row.BorderSizePixel = 0
                Row.Size = Compact and UDim2.new(1, 0, 0, 15) or UDim2.new(1, 0, 0, 30)
                Row.LayoutOrder = #Owner.Elements:GetChildren()
                Row.Parent = Owner.Elements

                local Track = Instance.new("Frame")
                Track.Name = "Range slider"
                Track.Position = Compact and UDim2.fromOffset(9, 1) or UDim2.fromOffset(9, 16)
                Track.Size = UDim2.new(1, -18, 0, 13)
                Track.BackgroundColor3 = Theme.Backgrounds.First
                Track.BorderSizePixel = 0
                Track.Parent = Row

                local TrackInline = Instance.new("UIStroke")
                TrackInline.LineJoinMode = Enum.LineJoinMode.Miter
                TrackInline.Name = "Inline"
                TrackInline.Color = Theme.Outline.In
                TrackInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                TrackInline.Parent = Track

                local TrackOutline = Instance.new("UIStroke")
                TrackOutline.LineJoinMode = Enum.LineJoinMode.Miter
                TrackOutline.Name = "Outline"
                TrackOutline.Color = Theme.Outline.Out
                TrackOutline.Parent = Track

                local TrackGradient = Instance.new("UIGradient")
                TrackGradient.Name = "Gradient"
                TrackGradient.Rotation = 90
                TrackGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                })
                TrackGradient.Parent = Track

                local Fill = Instance.new("Frame")
                Fill.Name = "Fill"
                Fill.Size = UDim2.new(1, 0, 1, 0)
                Fill.BackgroundColor3 = Theme.Accent
                Fill.BorderSizePixel = 0
                Fill.Parent = Track

                local FillGradient = Instance.new("UIGradient")
                FillGradient.Name = "Gradient"
                FillGradient.Rotation = 90
                FillGradient.Color = ColorSequence.new({
                    ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                    ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                })
                FillGradient.Parent = Fill

                local FillInline = Instance.new("UIStroke")
                FillInline.LineJoinMode = Enum.LineJoinMode.Miter
                FillInline.Name = "Accent Inline"
                FillInline.Color = Theme.Accent
                FillInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                FillInline.Parent = Fill

                -- The outline needs two pixels, on a thinner fill it would be drawn past the slider's edge
                local function RefreshFillInline()
                    FillInline.Enabled = Fill.AbsoluteSize.X >= 2
                end
                Fill:GetPropertyChangedSignal("AbsoluteSize"):Connect(RefreshFillInline)
                RefreshFillInline()

                local Title = Instance.new("TextLabel")
                Title.Name = "Range slider title"
                Title.FontFace = Assets.Fonts.Regular
                Title.TextColor3 = Theme.Text.Unselected
                Title.Text = Settings.Name or "Range slider"
                Title.BackgroundTransparency = 1
                Title.BorderSizePixel = 0
                Title.Position = Compact and UDim2.fromOffset(0, 0) or UDim2.fromOffset(0, -1)
                Title.Size = Compact and UDim2.fromScale(1, 1) or UDim2.new(1, 0, 0, 13)
                Title.TextSize = 11
                Title.TextXAlignment = Enum.TextXAlignment.Left
                Title.TextYAlignment = Enum.TextYAlignment.Center
                Title.Parent = Compact and Track or Row

                local TitleStroke = Instance.new("UIStroke")
                TitleStroke.LineJoinMode = Enum.LineJoinMode.Miter
                TitleStroke.Name = "Outline"
                TitleStroke.Color = Theme.Outline.TextOut
                TitleStroke.Parent = Title

                local TitlePadding = Instance.new("UIPadding")
                TitlePadding.PaddingLeft = UDim.new(0, Compact and 2 or 8)
                TitlePadding.Parent = Title

                local ValueText = Instance.new("TextLabel")
                ValueText.Name = "Range slider value"
                ValueText.FontFace = Assets.Fonts.Regular
                ValueText.TextColor3 = Theme.Text.Unselected
                ValueText.Text = ""
                ValueText.BackgroundTransparency = 1
                ValueText.BorderSizePixel = 0
                ValueText.Position = Compact and UDim2.fromOffset(0, 0) or UDim2.fromOffset(0, -1)
                ValueText.Size = Compact and UDim2.fromScale(1, 1) or UDim2.new(1, 0, 0, 13)
                ValueText.TextSize = 11
                ValueText.TextXAlignment = Enum.TextXAlignment.Right
                ValueText.TextYAlignment = Enum.TextYAlignment.Center
                ValueText.Parent = Compact and Track or Row

                local ValueOutline = Instance.new("UIStroke")
                ValueOutline.LineJoinMode = Enum.LineJoinMode.Miter
                ValueOutline.Name = "Outline"
                ValueOutline.Color = Theme.Outline.TextOut
                ValueOutline.Parent = ValueText

                local ValuePadding = Instance.new("UIPadding")
                ValuePadding.PaddingRight = UDim.new(0, Compact and 2 or 9)
                ValuePadding.Parent = ValueText

                local Hit = Instance.new("TextButton")
                Hit.Name = "Hit"
                Hit.BackgroundTransparency = 1
                Hit.BorderSizePixel = 0
                Hit.AutoButtonColor = false
                Hit.Text = ""
                Hit.Position = Track.Position
                Hit.Size = Track.Size
                Hit.ZIndex = 20
                Hit.Parent = Row

                local Slider = {
                    Window = Owner.Window,
                    Frame = Row,
                    Track = Track,
                    Fill = Fill,
                    ValueText = ValueText,
                    Flag = Settings.Flag,
                    Callback = Settings.Callback,
                    Min = Min,
                    Max = Max,
                    Step = Step,
                    Suffix = Suffix,
                    Low = Min,
                    High = Max
                }
                local Dragging = 0
                local Gap = math.min(Step, Max - Min)
                local FillTween

                function Slider:Set(LowValue, HighValue, Fire)
                    if type(LowValue) == "table" then
                        Fire = HighValue
                        HighValue = LowValue[2]
                        LowValue = LowValue[1]
                    end

                    LowValue = tonumber(LowValue) or Min
                    HighValue = tonumber(HighValue) or Max

                    LowValue = math.clamp(LowValue, Min, Max)
                    LowValue = Min + math.floor((LowValue - Min) / Step + 0.5) * Step
                    LowValue = math.clamp(LowValue, Min, Max)

                    HighValue = math.clamp(HighValue, Min, Max)
                    HighValue = Min + math.floor((HighValue - Min) / Step + 0.5) * Step
                    HighValue = math.clamp(HighValue, Min, Max)

                    if LowValue > HighValue then
                        LowValue, HighValue = HighValue, LowValue
                    end
                    if HighValue - LowValue < Gap then
                        if LowValue + Gap <= Max then
                            HighValue = LowValue + Gap
                        else
                            LowValue = HighValue - Gap
                        end
                    end

                    Slider.Low = LowValue
                    Slider.High = HighValue

                    local LowFraction = Max > Min and (LowValue - Min) / (Max - Min) or 0
                    local HighFraction = Max > Min and (HighValue - Min) / (Max - Min) or 0

                    if FillTween then
                        FillTween:Cancel()
                    end
                    FillTween = Library:Animate(Fill, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        Position = UDim2.new(LowFraction, 0, 0, 0),
                        Size = UDim2.new(HighFraction - LowFraction, 0, 1, 0)
                    })

                    local LowText, HighText
                    if Step % 1 == 0 then
                        LowText = tostring(math.floor(LowValue + 0.5))
                        HighText = tostring(math.floor(HighValue + 0.5))
                    else
                        LowText = string.format("%.2f", LowValue):gsub("0+$", ""):gsub("%.$", "")
                        HighText = string.format("%.2f", HighValue):gsub("0+$", ""):gsub("%.$", "")
                    end
                    ValueText.Text = LowText .. Suffix .. " - " .. HighText .. Suffix

                    if Slider.Flag then
                        Flags[Slider.Flag] = { LowValue, HighValue }
                    end
                    if Fire ~= false and Slider.Callback then
                        Slider.Callback(LowValue, HighValue)
                    end
                end

                function Slider:Get()
                    return Slider.Low, Slider.High
                end

                function Slider:Slide(Fraction)
                    local Value = Min + math.clamp(Fraction, 0, 1) * (Max - Min)
                    Value = math.clamp(Value, Min, Max)
                    Value = Min + math.floor((Value - Min) / Step + 0.5) * Step
                    Value = math.clamp(Value, Min, Max)

                    if Dragging == 1 then
                        local Limit = Slider.High - Gap
                        if Limit < Min then
                            Limit = Min
                        end
                        if Value > Limit then
                            Value = Limit
                        end
                        Slider:Set(Value, Slider.High)
                    elseif Dragging == 2 then
                        local Limit = Slider.Low + Gap
                        if Limit > Max then
                            Limit = Max
                        end
                        if Value < Limit then
                            Value = Limit
                        end
                        Slider:Set(Slider.Low, Value)
                    end
                end

                local Popup = Instance.new("CanvasGroup")
                Popup.Name = "Range slider input"
                Popup.BackgroundTransparency = 1
                Popup.BorderSizePixel = 0
                Popup.Size = UDim2.fromOffset(130, 30)
                Popup.GroupTransparency = 1
                Popup.Visible = false
                Popup.ZIndex = 105
                Popup.Parent = Owner.Window.ScreenGui

                local Body = Instance.new("Frame")
                Body.Name = "Body"
                Body.Position = UDim2.fromOffset(1, 1)
                Body.Size = UDim2.new(1, -2, 1, -2)
                Body.BackgroundColor3 = Theme.Backgrounds.Second
                Body.BorderSizePixel = 0
                Body.Parent = Popup

                local BodyOutline = Instance.new("UIStroke")
                BodyOutline.LineJoinMode = Enum.LineJoinMode.Miter
                BodyOutline.Name = "Outline"
                BodyOutline.Color = Theme.Outline.Out
                BodyOutline.Parent = Body

                local BodyInline = Instance.new("UIStroke")
                BodyInline.LineJoinMode = Enum.LineJoinMode.Miter
                BodyInline.Name = "Inline"
                BodyInline.Color = Theme.Outline.In
                BodyInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                BodyInline.Parent = Body

                local Boxes = {}
                for Index, Info in ipairs({ { X = 5 }, { X = 71 } }) do
                    local Box = Instance.new("Frame")
                    Box.Name = Index == 1 and "Min" or "Max"
                    Box.Position = UDim2.fromOffset(Info.X, 5)
                    Box.Size = UDim2.fromOffset(52, 18)
                    Box.BackgroundColor3 = Theme.Backgrounds.First
                    Box.BorderSizePixel = 0
                    Box.Parent = Body

                    local BoxOutline = Instance.new("UIStroke")
                    BoxOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    BoxOutline.Name = "Outline"
                    BoxOutline.Color = Theme.Outline.Out
                    BoxOutline.Parent = Box

                    local BoxInline = Instance.new("UIStroke")
                    BoxInline.LineJoinMode = Enum.LineJoinMode.Miter
                    BoxInline.Name = "Inline"
                    BoxInline.Color = Theme.Outline.In
                    BoxInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    BoxInline.Parent = Box

                    local Field = Instance.new("TextBox")
                    Field.Name = "Value"
                    Field.FontFace = Assets.Fonts.Regular
                    Field.TextColor3 = Theme.Text.Normal
                    Field.PlaceholderColor3 = Theme.Text.Textbox
                    Field.PlaceholderText = "value"
                    Field.Text = ""
                    Field.BackgroundTransparency = 1
                    Field.BorderSizePixel = 0
                    Field.Size = UDim2.fromScale(1, 1)
                    Field.TextSize = 11
                    Field.TextXAlignment = Enum.TextXAlignment.Center
                    Field.TextYAlignment = Enum.TextYAlignment.Center
                    Field.ClearTextOnFocus = false
                    Field.Parent = Box
                    Panels.Main:TextInput(Field, true)

                    Boxes[Index] = Field
                end

                local LowBox, HighBox = Boxes[1], Boxes[2]

                local Separator = Instance.new("TextLabel")
                Separator.Name = "Separator"
                Separator.FontFace = Assets.Fonts.Regular
                Separator.TextColor3 = Theme.Text.Unselected
                Separator.Text = "-"
                Separator.BackgroundTransparency = 1
                Separator.BorderSizePixel = 0
                Separator.Position = UDim2.fromOffset(57, 5)
                Separator.Size = UDim2.fromOffset(14, 18)
                Separator.TextSize = 11
                Separator.TextXAlignment = Enum.TextXAlignment.Center
                Separator.TextYAlignment = Enum.TextYAlignment.Center
                Separator.Parent = Body

                local PopupTween
                local Syncing = false

                function Slider:OpenInput()
                    if Panels.Main.CurrentSliderInput and Panels.Main.CurrentSliderInput ~= Slider then
                        Panels.Main.CurrentSliderInput:CloseInput()
                    end
                    if Panels.Main.CurrentDropdown then
                        Panels.Main.CurrentDropdown:Close()
                    end
                    if Panels.Main.CurrentColorpicker then
                        Panels.Main.CurrentColorpicker:Close()
                    end
                    if Panels.Main.CurrentContext then
                        Panels.Main.CurrentContext:CloseContext()
                    end
                    if Panels.Main.CurrentKeybind and Panels.Main.CurrentKeybind.CloseKeybindMenu then
                        Panels.Main.CurrentKeybind:CloseKeybindMenu()
                    end

                    local Target = Vector2.new(Track.AbsolutePosition.X - 1, Track.AbsolutePosition.Y + Track.AbsoluteSize.Y + 3)
                    Popup.Position = UDim2.fromOffset(math.floor(Target.X), math.floor(Target.Y))
                    Popup.Visible = true

                    local Offset = Target - Popup.AbsolutePosition
                    Popup.Position = UDim2.fromOffset(
                        math.floor(Popup.Position.X.Offset + Offset.X),
                        math.floor(Popup.Position.Y.Offset + Offset.Y)
                    )

                    Panels.Main.CurrentSliderInput = Slider
                    Syncing = true
                    if Step % 1 == 0 then
                        LowBox.Text = tostring(math.floor(Slider.Low + 0.5))
                        HighBox.Text = tostring(math.floor(Slider.High + 0.5))
                    else
                        LowBox.Text = string.format("%.2f", Slider.Low):gsub("0+$", ""):gsub("%.$", "")
                        HighBox.Text = string.format("%.2f", Slider.High):gsub("0+$", ""):gsub("%.$", "")
                    end
                    Syncing = false

                    if PopupTween then
                        PopupTween:Cancel()
                    end
                    PopupTween = Library:Animate(Popup, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        GroupTransparency = 0
                    })

                    task.defer(function()
                        if Panels.Main.CurrentSliderInput == Slider and Popup.Visible then
                            LowBox:CaptureFocus()
                            SelectRange(LowBox, 1, #LowBox.Text + 1)
                        end
                    end)
                end

                function Slider:CloseInput()
                    if Panels.Main.CurrentSliderInput == Slider then
                        Panels.Main.CurrentSliderInput = nil
                    end
                    if LowBox:IsFocused() then
                        LowBox:ReleaseFocus()
                    end
                    if HighBox:IsFocused() then
                        HighBox:ReleaseFocus()
                    end

                    if PopupTween then
                        PopupTween:Cancel()
                    end
                    PopupTween = Library:Animate(Popup, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                        GroupTransparency = 1
                    })
                    PopupTween.Completed:Connect(function()
                        if Popup.GroupTransparency > 0.99 and Panels.Main.CurrentSliderInput ~= Slider then
                            Popup.Visible = false
                        end
                    end)
                end

                LowBox:GetPropertyChangedSignal("Text"):Connect(function()
                    if Syncing or Panels.Main.CurrentSliderInput ~= Slider then
                        return
                    end
                    local Number = tonumber(LowBox.Text)
                    if Number then
                        Slider:Set(Number, Slider.High)
                    end
                end)

                HighBox:GetPropertyChangedSignal("Text"):Connect(function()
                    if Syncing or Panels.Main.CurrentSliderInput ~= Slider then
                        return
                    end
                    local Number = tonumber(HighBox.Text)
                    if Number then
                        Slider:Set(Slider.Low, Number)
                    end
                end)

                LowBox.FocusLost:Connect(function(EnterPressed)
                    if not EnterPressed then
                        return
                    end
                    local LowValue = tonumber(LowBox.Text) or Slider.Low
                    local HighValue = tonumber(HighBox.Text) or Slider.High
                    Slider:Set(LowValue, HighValue)
                    Slider:CloseInput()
                end)

                HighBox.FocusLost:Connect(function(EnterPressed)
                    if not EnterPressed then
                        return
                    end
                    local LowValue = tonumber(LowBox.Text) or Slider.Low
                    local HighValue = tonumber(HighBox.Text) or Slider.High
                    Slider:Set(LowValue, HighValue)
                    Slider:CloseInput()
                end)

                Hit.MouseButton2Click:Connect(function()
                    if Popup.Visible and Panels.Main.CurrentSliderInput == Slider then
                        Slider:CloseInput()
                    else
                        Slider:OpenInput()
                    end
                end)

                InputHub.Began:Connect(function(Input)
                    if not Popup.Visible or Panels.Main.CurrentSliderInput ~= Slider then
                        return
                    end

                    if Input.KeyCode == Enum.KeyCode.Escape then
                        Slider:CloseInput()
                        return
                    end

                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.MouseButton2 and Input.UserInputType ~= Enum.UserInputType.Touch then
                        return
                    end

                    local Mouse = Input.Position
                    local PanelPosition, PanelSize = Popup.AbsolutePosition, Popup.AbsoluteSize
                    local TrackPosition, TrackSize = Track.AbsolutePosition, Track.AbsoluteSize
                    local InsidePanel = Mouse.X >= PanelPosition.X and Mouse.X <= PanelPosition.X + PanelSize.X
                        and Mouse.Y >= PanelPosition.Y and Mouse.Y <= PanelPosition.Y + PanelSize.Y
                    local InsideTrack = Mouse.X >= TrackPosition.X and Mouse.X <= TrackPosition.X + TrackSize.X
                        and Mouse.Y >= TrackPosition.Y and Mouse.Y <= TrackPosition.Y + TrackSize.Y

                    if not InsidePanel and not InsideTrack then
                        Slider:CloseInput()
                    end
                end)

                Hit.InputBegan:Connect(function(Input)
                    if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                        return
                    end

                    local Fraction = math.clamp((Input.Position.X - Track.AbsolutePosition.X) / math.max(Track.AbsoluteSize.X, 1), 0, 1)
                    local LowFraction = Max > Min and (Slider.Low - Min) / (Max - Min) or 0
                    local HighFraction = Max > Min and (Slider.High - Min) / (Max - Min) or 0
                    if math.abs(Fraction - LowFraction) <= math.abs(Fraction - HighFraction) then
                        Dragging = 1
                    else
                        Dragging = 2
                    end
                    Slider:Slide(Fraction)
                end)

                InputHub.Changed:Connect(function(Input)
                    if Dragging == 0 or (Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch) then
                        return
                    end

                    local Fraction = math.clamp((Input.Position.X - Track.AbsolutePosition.X) / math.max(Track.AbsoluteSize.X, 1), 0, 1)
                    Slider:Slide(Fraction)
                end)

                InputHub.Ended:Connect(function(Input)
                    if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                        Dragging = 0
                    end
                end)

                local Default = Settings.Default
                local LowDefault, HighDefault
                if type(Default) == "table" then
                    LowDefault = Default[1]
                    HighDefault = Default[2]
                elseif type(Default) == "number" then
                    LowDefault = Default
                    HighDefault = Settings.DefaultHigh or Max
                end
                Slider:Set(LowDefault or Min, HighDefault or Max, false)

                if Settings.Flag then
                    Components[Settings.Flag] = {
                        Get = function()
                            return { Slider.Low, Slider.High }
                        end,
                        Set = function(Value)
                            Slider:Set(Value)
                        end
                    }
                end

                return Slider
            end

            function Panels.Main:Colorpicker(Toggle, Options)
                Options = Options or {}
                local Theme = Themes.Default
                local Name = Options.Name or "Colorpicker"
                local Color = typeof(Options.Default) == "Color3" and Options.Default or typeof(Options.Color) == "Color3" and Options.Color or Color3.fromRGB(255, 255, 255)
                local Alpha = typeof(Options.Alpha) == "number" and math.clamp(Options.Alpha, 0, 1) or typeof(Options.Transparency) == "number" and math.clamp(1 - Options.Transparency, 0, 1) or 1
                local H, S, V = Color:ToHSV()
                -- The row with the rainbow switch, Rainbow = false leaves it out
                local RainbowSpace = Options.Rainbow ~= false and 22 or 0

                --Color
                do
                    local ColorWrap = Instance.new("Frame")
                    ColorWrap.Name = "Colorpicker wrap"
                    ColorWrap.Size = UDim2.fromOffset(24, 11)
                    ColorWrap.BackgroundTransparency = 1
                    ColorWrap.BorderSizePixel = 0
                    ColorWrap.LayoutOrder = #Toggle.Partners:GetChildren()
                    ColorWrap.ZIndex = 11
                    ColorWrap.Parent = Toggle.Partners

                    for X = 0, 7 do
                        for Y = 0, 1 do
                            local Checker = Instance.new("Frame")
                            Checker.Name = "Checker"
                            Checker.Position = UDim2.new(X / 8, 0, Y / 2, 0)
                            Checker.Size = UDim2.new(1 / 8, 0, 1 / 2, 0)
                            Checker.BackgroundColor3 = (X + Y) % 2 == 0 and Theme.Outline.In or Theme.Backgrounds.Second
                            Checker.BorderSizePixel = 0
                            Checker.ZIndex = 11
                            Checker.Parent = ColorWrap
                        end
                    end

                    local ColorBox = Instance.new("Frame")
                    ColorBox.Name = "Colorpicker"
                    ColorBox.Size = UDim2.fromScale(1, 1)
                    ColorBox.Position = UDim2.fromOffset(0, 0)
                    ColorBox.BorderSizePixel = 0
                    ColorBox.BackgroundColor3 = Color
                    ColorBox.BackgroundTransparency = 1 - Alpha
                    ColorBox.ZIndex = 12
                    ColorBox.Parent = ColorWrap

                    local ColorBoxStroke = Instance.new("UIStroke")
                    ColorBoxStroke.LineJoinMode = Enum.LineJoinMode.Miter
                    ColorBoxStroke.Name = "Color inline"
                    ColorBoxStroke.Color = Color
                    ColorBoxStroke.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    ColorBoxStroke.Parent = ColorBox

                    local ColorBoxBorder = Instance.new("UIStroke")
                    ColorBoxBorder.LineJoinMode = Enum.LineJoinMode.Miter
                    ColorBoxBorder.Name = "Outline"
                    ColorBoxBorder.Color = Theme.Outline.Out
                    ColorBoxBorder.Parent = ColorBox

                    local ColorBoxTint = Instance.new("UIGradient")
                    ColorBoxTint.Name = "Gradient"
                    ColorBoxTint.Rotation = 90
                    ColorBoxTint.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                    })
                    ColorBoxTint.Parent = ColorBox

                    local ColorBoxButton = Instance.new("TextButton")
                    ColorBoxButton.Name = "Hit"
                    ColorBoxButton.BackgroundTransparency = 1
                    ColorBoxButton.BorderSizePixel = 0
                    ColorBoxButton.Text = ""
                    ColorBoxButton.Size = UDim2.fromScale(1, 1)
                    ColorBoxButton.ZIndex = 13
                    ColorBoxButton.Parent = ColorBox

                    --Popup
                    local Popup = Instance.new("CanvasGroup")
                    Popup.Name = "Colorpicker menu"
                    Popup.Size = UDim2.fromOffset(250, 270 + RainbowSpace)
                    Popup.BackgroundColor3 = Theme.Backgrounds.First
                    Popup.BorderSizePixel = 0
                    Popup.GroupTransparency = 1
                    Popup.Visible = false
                    Popup.ZIndex = 100
                    Popup.Parent = Toggle.Window.ScreenGui

                    local Outline = Instance.new("UIStroke")
                    Outline.LineJoinMode = Enum.LineJoinMode.Miter
                    Outline.Name = "Outline"
                    Outline.Color = Theme.Outline.Out
                    Outline.Parent = Popup

                    local Inline = Instance.new("UIStroke")
                    Inline.LineJoinMode = Enum.LineJoinMode.Miter
                    Inline.Name = "Inline"
                    Inline.Color = Theme.Outline.In
                    Inline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    Inline.Parent = Popup

                    local Shadow = Instance.new("UIShadow")
                    Shadow.Name = "Shadow"
                    Shadow.BlurRadius = UDim.new(0, 20)
                    Shadow.Color = Color3.fromRGB(0, 0, 0)
                    Shadow.Transparency = 0.5
                    Shadow.Parent = Popup

                    local Header = Instance.new("Frame")
                    Header.Name = "Title"
                    Header.Position = UDim2.fromOffset(5, 5)
                    Header.Size = UDim2.new(1, -10, 0, 25)
                    Header.BackgroundColor3 = Theme.Backgrounds.Second
                    Header.BorderSizePixel = 0
                    Header.ZIndex = 101
                    Header.Parent = Popup

                    local HeaderInline = Instance.new("UIStroke")
                    HeaderInline.LineJoinMode = Enum.LineJoinMode.Miter
                    HeaderInline.Name = "Inline"
                    HeaderInline.Color = Theme.Outline.In
                    HeaderInline.Parent = Header

                    local HeaderOutline = Instance.new("UIStroke")
                    HeaderOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    HeaderOutline.Name = "Outline"
                    HeaderOutline.Color = Theme.Outline.Out
                    HeaderOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    HeaderOutline.Parent = Header

                    local Title = Instance.new("TextLabel")
                    Title.Name = "Menu title"
                    Title.FontFace = Assets.Fonts.Bold
                    Title.TextColor3 = Theme.Text.Normal
                    Title.Text = Name
                    Title.BackgroundTransparency = 1
                    Title.BorderSizePixel = 0
                    Title.Size = UDim2.fromScale(1, 1)
                    Title.TextSize = 11
                    Title.TextXAlignment = Enum.TextXAlignment.Left
                    Title.TextYAlignment = Enum.TextYAlignment.Center
                    Title.ZIndex = 102
                    Title.Parent = Header

                    local TitleStroke = Instance.new("UIStroke")
                    TitleStroke.LineJoinMode = Enum.LineJoinMode.Miter
                    TitleStroke.Name = "Outline"
                    TitleStroke.Color = Theme.Outline.TextOut
                    TitleStroke.Parent = Title

                    local TitlePadding = Instance.new("UIPadding")
                    TitlePadding.PaddingLeft = UDim.new(0, 8)
                    TitlePadding.Parent = Title

                    local Inner = Instance.new("Frame")
                    Inner.Name = "Inner"
                    Inner.Position = UDim2.fromOffset(5, 35)
                    Inner.Size = UDim2.new(1, -10, 1, -40)
                    Inner.BackgroundColor3 = Theme.Backgrounds.Second
                    Inner.BorderSizePixel = 0
                    Inner.ZIndex = 101
                    Inner.Parent = Popup

                    local InnerOutline = Instance.new("UIStroke")
                    InnerOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    InnerOutline.Name = "Outline"
                    InnerOutline.Color = Theme.Outline.Out
                    InnerOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    InnerOutline.Parent = Inner

                    local InnerInline = Instance.new("UIStroke")
                    InnerInline.LineJoinMode = Enum.LineJoinMode.Miter
                    InnerInline.Name = "Inline"
                    InnerInline.Color = Theme.Outline.In
                    InnerInline.Parent = Inner

                    --Field
                    local Field = Instance.new("Frame")
                    Field.Name = "Colorpicker"
                    Field.Position = UDim2.fromOffset(5, 5)
                    Field.Size = UDim2.new(1, -45, 1, -45 - RainbowSpace)
                    Field.BackgroundColor3 = Color3.fromHSV(H, 1, 1)
                    Field.BorderSizePixel = 0
                    Field.ZIndex = 102
                    Field.Parent = Inner

                    local FieldOutline = Instance.new("UIStroke")
                    FieldOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    FieldOutline.Name = "Outline"
                    FieldOutline.Color = Theme.Outline.Out
                    FieldOutline.Parent = Field

                    local FieldInline = Instance.new("UIStroke")
                    FieldInline.LineJoinMode = Enum.LineJoinMode.Miter
                    FieldInline.Name = "Inline"
                    FieldInline.Color = Theme.Outline.In
                    FieldInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    FieldInline.Parent = Field

                    local SatLayer = Instance.new("Frame")
                    SatLayer.Name = "Saturation"
                    SatLayer.Size = UDim2.fromScale(1, 1)
                    SatLayer.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    SatLayer.BorderSizePixel = 0
                    SatLayer.ZIndex = 103
                    SatLayer.Parent = Field

                    local SatGradient = Instance.new("UIGradient")
                    SatGradient.Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 0),
                        NumberSequenceKeypoint.new(1, 1)
                    })
                    SatGradient.Parent = SatLayer

                    local VibLayer = Instance.new("Frame")
                    VibLayer.Name = "Value"
                    VibLayer.Size = UDim2.fromScale(1, 1)
                    VibLayer.BackgroundColor3 = Color3.fromRGB(0, 0, 0)
                    VibLayer.BorderSizePixel = 0
                    VibLayer.ZIndex = 104
                    VibLayer.Parent = Field

                    local VibGradient = Instance.new("UIGradient")
                    VibGradient.Rotation = 90
                    VibGradient.Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(1, 0)
                    })
                    VibGradient.Parent = VibLayer

                    local FieldCursor = Instance.new("Frame")
                    FieldCursor.Name = "Cursor"
                    FieldCursor.AnchorPoint = Vector2.new(0.5, 0.5)
                    FieldCursor.Position = UDim2.new(S, 0, 1 - V, 0)
                    FieldCursor.Size = UDim2.fromOffset(3, 3)
                    FieldCursor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    FieldCursor.BorderSizePixel = 0
                    FieldCursor.ZIndex = 105
                    FieldCursor.Parent = Field

                    local FieldCursorStroke = Instance.new("UIStroke")
                    FieldCursorStroke.LineJoinMode = Enum.LineJoinMode.Miter
                    FieldCursorStroke.Name = "Outline"
                    FieldCursorStroke.Color = Theme.Outline.Out
                    FieldCursorStroke.Parent = FieldCursor

                    local FieldButton = Instance.new("TextButton")
                    FieldButton.Name = "Hit"
                    FieldButton.BackgroundTransparency = 1
                    FieldButton.BorderSizePixel = 0
                    FieldButton.Text = ""
                    FieldButton.Size = UDim2.fromScale(1, 1)
                    FieldButton.ZIndex = 106
                    FieldButton.Parent = Field

                    --Hue
                    local HueBar = Instance.new("Frame")
                    HueBar.Name = "Hue bar"
                    HueBar.Position = UDim2.new(1, -32, 0, 5)
                    HueBar.Size = UDim2.new(0, 27, 1, -45 - RainbowSpace)
                    HueBar.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    HueBar.BorderSizePixel = 0
                    HueBar.ZIndex = 102
                    HueBar.Parent = Inner

                    local HueOutline = Instance.new("UIStroke")
                    HueOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    HueOutline.Name = "Outline"
                    HueOutline.Color = Theme.Outline.Out
                    HueOutline.Parent = HueBar

                    local HueInline = Instance.new("UIStroke")
                    HueInline.LineJoinMode = Enum.LineJoinMode.Miter
                    HueInline.Name = "Inline"
                    HueInline.Color = Theme.Outline.In
                    HueInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    HueInline.Parent = HueBar

                    local HueGradient = Instance.new("UIGradient")
                    HueGradient.Rotation = 90
                    HueGradient.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 0, 0)),
                        ColorSequenceKeypoint.new(1 / 6, Color3.fromRGB(255, 255, 0)),
                        ColorSequenceKeypoint.new(2 / 6, Color3.fromRGB(0, 255, 0)),
                        ColorSequenceKeypoint.new(3 / 6, Color3.fromRGB(0, 255, 255)),
                        ColorSequenceKeypoint.new(4 / 6, Color3.fromRGB(0, 0, 255)),
                        ColorSequenceKeypoint.new(5 / 6, Color3.fromRGB(255, 0, 255)),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 0, 0))
                    })
                    HueGradient.Parent = HueBar

                    local HueCursor = Instance.new("Frame")
                    HueCursor.Name = "Cursor"
                    HueCursor.AnchorPoint = Vector2.new(0, 0.5)
                    HueCursor.Position = UDim2.new(0, 0, H, 0)
                    HueCursor.Size = UDim2.new(1, 0, 0, 1)
                    HueCursor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    HueCursor.BorderSizePixel = 0
                    HueCursor.ZIndex = 105
                    HueCursor.Parent = HueBar

                    local HueCursorStroke = Instance.new("UIStroke")
                    HueCursorStroke.LineJoinMode = Enum.LineJoinMode.Miter
                    HueCursorStroke.Name = "Outline"
                    HueCursorStroke.Color = Theme.Outline.Out
                    HueCursorStroke.Parent = HueCursor

                    local HueButton = Instance.new("TextButton")
                    HueButton.Name = "Hit"
                    HueButton.BackgroundTransparency = 1
                    HueButton.BorderSizePixel = 0
                    HueButton.Text = ""
                    HueButton.Size = UDim2.fromScale(1, 1)
                    HueButton.ZIndex = 106
                    HueButton.Parent = HueBar

                    --Alpha
                    local AlphaBar = Instance.new("Frame")
                    AlphaBar.Name = "Alpha bar"
                    AlphaBar.Position = UDim2.new(0, 5, 1, -32 - RainbowSpace)
                    AlphaBar.Size = UDim2.new(1, -10, 0, 27)
                    AlphaBar.BackgroundColor3 = Theme.Backgrounds.Second
                    AlphaBar.BorderSizePixel = 0
                    AlphaBar.ZIndex = 102
                    AlphaBar.Parent = Inner

                    for X = 0, 15 do
                        for Y = 0, 1 do
                            local Checker = Instance.new("Frame")
                            Checker.Name = "Checker"
                            Checker.Position = UDim2.new(X / 16, 0, Y / 2, 0)
                            Checker.Size = UDim2.new(1 / 16, 0, 1 / 2, 0)
                            Checker.BackgroundColor3 = (X + Y) % 2 == 0 and Theme.Outline.In or Theme.Backgrounds.Second
                            Checker.BorderSizePixel = 0
                            Checker.ZIndex = 102
                            Checker.Parent = AlphaBar
                        end
                    end

                    local AlphaFill = Instance.new("Frame")
                    AlphaFill.Name = "Fill"
                    AlphaFill.Size = UDim2.fromScale(1, 1)
                    AlphaFill.BackgroundColor3 = Color
                    AlphaFill.BorderSizePixel = 0
                    AlphaFill.ZIndex = 103
                    AlphaFill.Parent = AlphaBar

                    local AlphaGradient = Instance.new("UIGradient")
                    AlphaGradient.Name = "Transparency"
                    AlphaGradient.Transparency = NumberSequence.new({
                        NumberSequenceKeypoint.new(0, 1),
                        NumberSequenceKeypoint.new(1, 0)
                    })
                    AlphaGradient.Parent = AlphaFill

                    local AlphaOutline = Instance.new("UIStroke")
                    AlphaOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    AlphaOutline.Name = "Outline"
                    AlphaOutline.Color = Theme.Outline.Out
                    AlphaOutline.Parent = AlphaBar

                    local AlphaInline = Instance.new("UIStroke")
                    AlphaInline.LineJoinMode = Enum.LineJoinMode.Miter
                    AlphaInline.Name = "Inline"
                    AlphaInline.Color = Theme.Outline.In
                    AlphaInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    AlphaInline.Parent = AlphaBar

                    local AlphaCursor = Instance.new("Frame")
                    AlphaCursor.Name = "Cursor"
                    AlphaCursor.AnchorPoint = Vector2.new(0.5, 0)
                    AlphaCursor.Position = UDim2.new(Alpha, 0, 0, 0)
                    AlphaCursor.Size = UDim2.new(0, 1, 1, 0)
                    AlphaCursor.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
                    AlphaCursor.BorderSizePixel = 0
                    AlphaCursor.ZIndex = 105
                    AlphaCursor.Parent = AlphaBar

                    local AlphaCursorStroke = Instance.new("UIStroke")
                    AlphaCursorStroke.LineJoinMode = Enum.LineJoinMode.Miter
                    AlphaCursorStroke.Name = "Outline"
                    AlphaCursorStroke.Color = Theme.Outline.Out
                    AlphaCursorStroke.Parent = AlphaCursor

                    local AlphaButton = Instance.new("TextButton")
                    AlphaButton.Name = "Hit"
                    AlphaButton.BackgroundTransparency = 1
                    AlphaButton.BorderSizePixel = 0
                    AlphaButton.Text = ""
                    AlphaButton.Size = UDim2.fromScale(1, 1)
                    AlphaButton.ZIndex = 106
                    AlphaButton.Parent = AlphaBar

                    local Colorpicker = {
                        Frame = ColorBox,
                        Flag = Options.Flag,
                        Callback = Options.Callback,
                        Color = Color,
                        Alpha = Alpha,
                        Hue = H,
                        Sat = S,
                        Vib = V,
                        Rainbow = false,
                        RainbowSpeed = 100
                    }

                    --Right click menu
                    local Context = Instance.new("CanvasGroup")
                    Context.Name = "Colorpicker options"
                    Context.Size = UDim2.fromOffset(68, 58)
                    Context.BackgroundColor3 = Theme.Backgrounds.First
                    Context.BorderSizePixel = 0
                    Context.GroupTransparency = 1
                    Context.Visible = false
                    Context.ZIndex = 100
                    Context.Parent = Toggle.Window.ScreenGui

                    local ContextOutline = Instance.new("UIStroke")
                    ContextOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    ContextOutline.Name = "Outline"
                    ContextOutline.Color = Theme.Outline.Out
                    ContextOutline.Parent = Context

                    local ContextInline = Instance.new("UIStroke")
                    ContextInline.LineJoinMode = Enum.LineJoinMode.Miter
                    ContextInline.Name = "Inline"
                    ContextInline.Color = Theme.Outline.In
                    ContextInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    ContextInline.Parent = Context

                    local ContextShadow = Instance.new("UIShadow")
                    ContextShadow.Name = "Shadow"
                    ContextShadow.BlurRadius = UDim.new(0, 20)
                    ContextShadow.Color = Color3.fromRGB(0, 0, 0)
                    ContextShadow.Transparency = 0.5
                    ContextShadow.Parent = Context

                    for Index, Action in ipairs({ "Reset", "Copy", "Paste" }) do
                        local Name = Action

                        local Row = Instance.new("Frame")
                        Row.Name = Name
                        Row.Position = UDim2.fromOffset(5, 5 + (Index - 1) * 16)
                        Row.Size = UDim2.new(1, -10, 0, 16)
                        Row.BackgroundColor3 = Theme.Outline.In
                        Row.BackgroundTransparency = 1
                        Row.BorderSizePixel = 0
                        Row.ZIndex = 102
                        Row.Parent = Context

                        local Label = Instance.new("TextLabel")
                        Label.Name = "Title"
                        Label.FontFace = Assets.Fonts.Regular
                        Label.TextColor3 = Theme.Text.Unselected
                        Label.Text = Name
                        Label.BackgroundTransparency = 1
                        Label.BorderSizePixel = 0
                        Label.Size = UDim2.fromScale(1, 1)
                        Label.TextSize = 11
                        Label.TextXAlignment = Enum.TextXAlignment.Center
                        Label.TextYAlignment = Enum.TextYAlignment.Center
                        Label.ZIndex = 103
                        Label.Parent = Row

                        local LabelStroke = Instance.new("UIStroke")
                        LabelStroke.LineJoinMode = Enum.LineJoinMode.Miter
                        LabelStroke.Name = "Outline"
                        LabelStroke.Color = Theme.Outline.TextOut
                        LabelStroke.Parent = Label

                        local LabelPadding = Instance.new("UIPadding")
                        LabelPadding.PaddingLeft = UDim.new(0, 8)
                        LabelPadding.PaddingRight = UDim.new(0, 8)
                        LabelPadding.Parent = Label

                        local ColorTween

                        local Button = Instance.new("TextButton")
                        Button.Name = "Hit"
                        Button.BackgroundTransparency = 1
                        Button.BorderSizePixel = 0
                        Button.AutoButtonColor = false
                        Button.Text = ""
                        Button.Size = UDim2.fromScale(1, 1)
                        Button.ZIndex = 104
                        Button.Parent = Row

                        Button.MouseEnter:Connect(function()
                            if ColorTween then ColorTween:Cancel() end
                            ColorTween = Library:Animate(Label, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                TextColor3 = Theme.Accent
                            })
                        end)

                        Button.MouseLeave:Connect(function()
                            if ColorTween then ColorTween:Cancel() end
                            ColorTween = Library:Animate(Label, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                TextColor3 = Theme.Text.Unselected
                            })
                        end)

                        Button.MouseButton1Click:Connect(function()
                            if ColorTween then ColorTween:Cancel() end
                            Label.TextColor3 = Theme.Text.Unselected

                            if Name == "Reset" then
                                Colorpicker:SetRainbow(false, false)
                                Colorpicker:SetAlpha(Alpha, false)
                                Colorpicker:Set(Color)
                            elseif Name == "Copy" then
                                Clipboard = { Colorpicker.Rainbow and Colorpicker.Base or Colorpicker.Color, Colorpicker.Alpha, Colorpicker:GetRainbow() }
                            elseif Name == "Paste" and Clipboard then
                                Colorpicker:SetRainbow(false, false)
                                Colorpicker:SetAlpha(Clipboard[2], false)
                                Colorpicker:Set(Clipboard[1])
                                Colorpicker:LoadRainbow(Clipboard[3])
                            end

                            Colorpicker:CloseContext()
                        end)
                    end

                    for _, Object in ipairs({ ColorBox, ColorBoxStroke, Field, SatLayer, VibLayer, FieldCursor, HueBar, HueCursor, AlphaFill, AlphaCursor }) do
                        Themes:Ignore(Object)
                    end

                    local FieldColorTween, FieldCursorTween, HueCursorTween, AlphaColorTween, AlphaCursorTween

                    function Colorpicker:Set(Value, Fire)
                        if typeof(Value) ~= "Color3" then
                            return
                        end

                        -- It stays rainbow, this is the color it goes back to
                        if Colorpicker.Rainbow then
                            Colorpicker.Base = Value
                            return
                        end

                        local Hue, Sat, Vib = Value:ToHSV()
                        if Sat > 0 then
                            Colorpicker.Hue = Hue
                        end

                        Colorpicker.Color = Value
                        Colorpicker.Sat = Sat
                        Colorpicker.Vib = Vib

                        ColorBox.BackgroundColor3 = Value
                        ColorBox.BackgroundTransparency = 1 - Colorpicker.Alpha
                        ColorBoxStroke.Color = Value

                        if FieldColorTween then FieldColorTween:Cancel() end
                        FieldColorTween = Library:Animate(Field, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            BackgroundColor3 = Color3.fromHSV(Colorpicker.Hue, 1, 1)
                        })

                        if FieldCursorTween then FieldCursorTween:Cancel() end
                        FieldCursorTween = Library:Animate(FieldCursor, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Position = UDim2.new(Colorpicker.Sat, 0, 1 - Colorpicker.Vib, 0)
                        })

                        if HueCursorTween then HueCursorTween:Cancel() end
                        HueCursorTween = Library:Animate(HueCursor, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Position = UDim2.new(0, 0, Colorpicker.Hue, 0)
                        })

                        if AlphaColorTween then AlphaColorTween:Cancel() end
                        AlphaColorTween = Library:Animate(AlphaFill, TweenInfo.new(0.12, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            BackgroundColor3 = Value
                        })

                        if AlphaCursorTween then AlphaCursorTween:Cancel() end
                        AlphaCursorTween = Library:Animate(AlphaCursor, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Position = UDim2.new(Colorpicker.Alpha, 0, 0, 0)
                        })

                        if Colorpicker.Flag then
                            Flags[Colorpicker.Flag] = Value
                        end

                        if Fire ~= false and Colorpicker.Callback then
                            Colorpicker.Callback(Value, Colorpicker.Alpha)
                        end
                    end

                    function Colorpicker:SetAlpha(Value, Fire)
                        if typeof(Value) ~= "number" then
                            return
                        end

                        Colorpicker.Alpha = math.clamp(Value, 0, 1)
                        ColorBox.BackgroundTransparency = 1 - Colorpicker.Alpha

                        if AlphaCursorTween then AlphaCursorTween:Cancel() end
                        AlphaCursorTween = Library:Animate(AlphaCursor, TweenInfo.new(0.09, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Position = UDim2.new(Colorpicker.Alpha, 0, 0, 0)
                        })

                        if Colorpicker.Flag then
                            Flags[Colorpicker.Flag] = Colorpicker.Color
                            Flags[Colorpicker.Flag .. "_Alpha"] = Colorpicker.Alpha
                        end

                        if Fire ~= false and Colorpicker.Callback then
                            Colorpicker.Callback(Colorpicker.Color, Colorpicker.Alpha)
                        end
                    end

                    function Colorpicker:Get()
                        return Colorpicker.Color, Colorpicker.Alpha
                    end

                    local RainbowToggle, RainbowSlider
                    local Watched = false

                    -- Runs for every step of the rainbow, so there are no animations in here
                    function Colorpicker:ShowRainbow(Hue)
                        local Value = Color3.fromHSV(Hue, Colorpicker.Sat, Colorpicker.Vib)
                        Colorpicker.Hue = Hue
                        Colorpicker.Color = Value
                        ColorBox.BackgroundColor3 = Value
                        ColorBoxStroke.Color = Value

                        if Popup.Visible then
                            Field.BackgroundColor3 = Color3.fromHSV(Hue, 1, 1)
                            HueCursor.Position = UDim2.new(0, 0, Hue, 0)
                            AlphaFill.BackgroundColor3 = Value
                        end
                        if Colorpicker.Flag then
                            Flags[Colorpicker.Flag] = Value
                        end
                        if Colorpicker.Callback then
                            Colorpicker.Callback(Value, Colorpicker.Alpha)
                        end
                    end

                    -- How strong and how bright the rainbow is, the field sets it
                    function Colorpicker:SetRainbowLook(Sat, Vib)
                        Colorpicker.Sat = math.clamp(tonumber(Sat) or 1, 0, 1)
                        Colorpicker.Vib = math.clamp(tonumber(Vib) or 1, 0, 1)
                        if FieldCursorTween then FieldCursorTween:Cancel() end
                        FieldCursor.Position = UDim2.new(Colorpicker.Sat, 0, 1 - Colorpicker.Vib, 0)
                    end

                    function Colorpicker:SetRainbowSpeed(Speed)
                        Colorpicker.RainbowSpeed = math.clamp(tonumber(Speed) or 100, 5, 300)
                        if RainbowSlider and RainbowSlider:Get() ~= Colorpicker.RainbowSpeed then
                            RainbowSlider:Set(Colorpicker.RainbowSpeed, false)
                        end
                    end

                    function Colorpicker:SetRainbow(Value, Fire)
                        Value = Value == true and RainbowSpace > 0
                        if Value == Colorpicker.Rainbow then
                            return
                        end

                        if Value then
                            Colorpicker.Base = Colorpicker.Color
                            Colorpicker.Rainbow = true
                            for _, Tween in { FieldColorTween, HueCursorTween, AlphaColorTween } do
                                Tween:Cancel()
                            end
                            -- Pale and dark colors would hardly show one
                            Colorpicker:SetRainbowLook(Colorpicker.Sat < 0.5 and 1 or Colorpicker.Sat, Colorpicker.Vib < 0.5 and 1 or Colorpicker.Vib)
                            Library:AddRainbow(Colorpicker)
                            if not Watched then
                                Watched = true
                                ColorBox.Destroying:Connect(function()
                                    Library:RemoveRainbow(Colorpicker)
                                end)
                            end
                        else
                            Colorpicker.Rainbow = false
                            Library:RemoveRainbow(Colorpicker)
                            Colorpicker:Set(Colorpicker.Base, Fire)
                        end

                        if RainbowToggle and RainbowToggle:Get() ~= Value then
                            RainbowToggle:Set(Value, true)
                        end
                    end

                    -- What configs and themes keep, nil when it's off
                    function Colorpicker:GetRainbow()
                        return Colorpicker.Rainbow and {
                            Speed = Colorpicker.RainbowSpeed,
                            Sat = math.floor(Colorpicker.Sat * 100 + 0.5) / 100,
                            Vib = math.floor(Colorpicker.Vib * 100 + 0.5) / 100
                        } or nil
                    end

                    function Colorpicker:LoadRainbow(Saved)
                        if type(Saved) ~= "table" then
                            Colorpicker:SetRainbow(false)
                            return
                        end
                        Colorpicker:SetRainbowSpeed(Saved.Speed)
                        Colorpicker:SetRainbow(true)
                        Colorpicker:SetRainbowLook(Saved.Sat, Saved.Vib)
                    end

                    -- Most pickers are never opened, so these are made the first time
                    local function AddRainbowRow()
                        if RainbowToggle or RainbowSpace == 0 then
                            return
                        end

                        local function Holder(Position, Size)
                            local Frame = Instance.new("Frame")
                            Frame.Name = "Rainbow"
                            Frame.BackgroundTransparency = 1
                            Frame.BorderSizePixel = 0
                            Frame.Position = Position
                            Frame.Size = Size
                            Frame.ZIndex = 107
                            Frame.Parent = Inner
                            return { Window = Toggle.Window, Elements = Frame }
                        end

                        RainbowToggle = Panels.Main:Toggle(Holder(UDim2.new(0, -4, 1, -21), UDim2.fromOffset(80, 15)), {
                            Name = "rainbow",
                            Default = Colorpicker.Rainbow,
                            Keybind = false,
                            Callback = function(Value)
                                Colorpicker:SetRainbow(Value)
                            end
                        })
                        RainbowSlider = Panels.Main:Slider(Holder(UDim2.new(0, 76, 1, -21), UDim2.new(1, -72, 0, 15)), {
                            Name = "speed",
                            Min = 5,
                            Max = 300,
                            Default = Colorpicker.RainbowSpeed,
                            Compact = true,
                            Callback = function(Value)
                                Colorpicker:SetRainbowSpeed(Value)
                            end
                        })
                    end

                    local Strokes = {}
                    for _, Child in ipairs(Popup:GetChildren()) do
                        if Child:IsA("UIStroke") then
                            Child.Transparency = 1
                            Strokes[#Strokes + 1] = Child
                        end
                    end

                    local Fade = Instance.new("NumberValue")
                    local FadeTween
                    Fade.Value = 1
                    Fade:GetPropertyChangedSignal("Value"):Connect(function()
                        local Transparency = Fade.Value
                        Popup.GroupTransparency = Transparency
                        Shadow.Transparency = 0.5 + 0.5 * Transparency

                        for _, Stroke in ipairs(Strokes) do
                            Stroke.Transparency = Transparency
                        end
                    end)

                    local ContextStrokes = {}
                    for _, Child in ipairs(Context:GetChildren()) do
                        if Child:IsA("UIStroke") then
                            Child.Transparency = 1
                            ContextStrokes[#ContextStrokes + 1] = Child
                        end
                    end

                    local ContextFade = Instance.new("NumberValue")
                    local ContextFadeTween
                    ContextFade.Value = 1
                    ContextFade:GetPropertyChangedSignal("Value"):Connect(function()
                        local Transparency = ContextFade.Value
                        Context.GroupTransparency = Transparency
                        ContextShadow.Transparency = 0.5 + 0.5 * Transparency

                        for _, Stroke in ipairs(ContextStrokes) do
                            Stroke.Transparency = Transparency
                        end
                    end)

                    function Colorpicker:Open()
                        AddRainbowRow()
                        if Panels.Main.CurrentDropdown then
                            Panels.Main.CurrentDropdown:Close()
                        end
                        if Panels.Main.CurrentContext then
                            Panels.Main.CurrentContext:CloseContext()
                        end

                        local Current = Panels.Main.CurrentColorpicker
                        if Current and Current ~= Colorpicker then
                            Current:Close()
                        end

                        local Target = ColorBox.AbsolutePosition + Vector2.new(0, ColorBox.AbsoluteSize.Y + 4)
                        Popup.Position = UDim2.fromOffset(math.floor(Target.X), math.floor(Target.Y))
                        Popup.Visible = true

                        local Offset = Target - Popup.AbsolutePosition
                        Popup.Position = UDim2.fromOffset(
                            math.floor(Popup.Position.X.Offset + Offset.X),
                            math.floor(Popup.Position.Y.Offset + Offset.Y)
                        )

                        Panels.Main.CurrentColorpicker = Colorpicker

                        if FadeTween then FadeTween:Cancel() end
                        FadeTween = Library:Animate(Fade, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Value = 0
                        })
                    end

                    function Colorpicker:Close()
                        if Panels.Main.CurrentColorpicker == Colorpicker then
                            Panels.Main.CurrentColorpicker = nil
                        end

                        if FadeTween then FadeTween:Cancel() end
                        FadeTween = Library:Animate(Fade, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Value = 1
                        })
                        FadeTween.Completed:Connect(function()
                            if Fade.Value > 0.99 and Panels.Main.CurrentColorpicker ~= Colorpicker then
                                Popup.Visible = false
                            end
                        end)
                    end

                    function Colorpicker:OpenContext()
                        if Panels.Main.CurrentDropdown then
                            Panels.Main.CurrentDropdown:Close()
                        end
                        if Panels.Main.CurrentColorpicker then
                            Panels.Main.CurrentColorpicker:Close()
                        end

                        local Current = Panels.Main.CurrentContext
                        if Current and Current ~= Colorpicker then
                            Current:CloseContext()
                        end

                        local Target = ColorBox.AbsolutePosition + Vector2.new(0, ColorBox.AbsoluteSize.Y + 4)
                        Context.Position = UDim2.fromOffset(math.floor(Target.X), math.floor(Target.Y))
                        Context.Visible = true

                        local Offset = Target - Context.AbsolutePosition
                        Context.Position = UDim2.fromOffset(
                            math.floor(Context.Position.X.Offset + Offset.X),
                            math.floor(Context.Position.Y.Offset + Offset.Y)
                        )

                        Panels.Main.CurrentContext = Colorpicker

                        if ContextFadeTween then ContextFadeTween:Cancel() end
                        ContextFadeTween = Library:Animate(ContextFade, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Value = 0
                        })
                    end

                    function Colorpicker:CloseContext()
                        if Panels.Main.CurrentContext == Colorpicker then
                            Panels.Main.CurrentContext = nil
                        end

                        if ContextFadeTween then ContextFadeTween:Cancel() end
                        ContextFadeTween = Library:Animate(ContextFade, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Value = 1
                        })
                        ContextFadeTween.Completed:Connect(function()
                            if ContextFade.Value > 0.99 and Panels.Main.CurrentContext ~= Colorpicker then
                                Context.Visible = false
                            end
                        end)
                    end

                    local MovingField, MovingHue, MovingAlpha = false, false, false

                    local function PickField(Sat, Vib)
                        if Colorpicker.Rainbow then
                            Colorpicker:SetRainbowLook(Sat, Vib)
                        else
                            Colorpicker:Set(Color3.fromHSV(Colorpicker.Hue, Sat, Vib))
                        end
                    end

                    -- The rainbow moves the hue by itself
                    local function PickHue(Hue)
                        if not Colorpicker.Rainbow then
                            Colorpicker.Hue = Hue
                            Colorpicker:Set(Color3.fromHSV(Hue, Colorpicker.Sat, Colorpicker.Vib))
                        end
                    end

                    FieldButton.InputBegan:Connect(function(Input)
                        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end
                        MovingField = true
                        local X = math.clamp((Input.Position.X - Field.AbsolutePosition.X) / math.max(Field.AbsoluteSize.X, 1), 0, 1)
                        local Y = math.clamp((Input.Position.Y - Field.AbsolutePosition.Y) / math.max(Field.AbsoluteSize.Y, 1), 0, 1)
                        PickField(X, 1 - Y)
                    end)

                    HueButton.InputBegan:Connect(function(Input)
                        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end
                        MovingHue = true
                        local Hue = math.clamp((Input.Position.Y - HueBar.AbsolutePosition.Y) / math.max(HueBar.AbsoluteSize.Y, 1), 0, 1)
                        PickHue(Hue)
                    end)

                    AlphaButton.InputBegan:Connect(function(Input)
                        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end
                        MovingAlpha = true
                        Colorpicker:SetAlpha((Input.Position.X - AlphaBar.AbsolutePosition.X) / math.max(AlphaBar.AbsoluteSize.X, 1))
                    end)

                    InputHub.Changed:Connect(function(Input)
                        if Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end
                        if not Popup.Visible then
                            return
                        end

                        if MovingField then
                            local X = math.clamp((Input.Position.X - Field.AbsolutePosition.X) / math.max(Field.AbsoluteSize.X, 1), 0, 1)
                            local Y = math.clamp((Input.Position.Y - Field.AbsolutePosition.Y) / math.max(Field.AbsoluteSize.Y, 1), 0, 1)
                            PickField(X, 1 - Y)
                        elseif MovingHue then
                            local Hue = math.clamp((Input.Position.Y - HueBar.AbsolutePosition.Y) / math.max(HueBar.AbsoluteSize.Y, 1), 0, 1)
                            PickHue(Hue)
                        elseif MovingAlpha then
                            Colorpicker:SetAlpha((Input.Position.X - AlphaBar.AbsolutePosition.X) / math.max(AlphaBar.AbsoluteSize.X, 1))
                        end
                    end)

                    InputHub.Ended:Connect(function(Input)
                        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                            MovingField, MovingHue, MovingAlpha = false, false, false
                        end
                    end)

                    ColorBoxButton.MouseButton1Click:Connect(function()
                        if Popup.Visible and Panels.Main.CurrentColorpicker == Colorpicker then
                            Colorpicker:Close()
                        else
                            Colorpicker:Open()
                        end
                    end)

                    ColorBoxButton.MouseButton2Click:Connect(function()
                        if Context.Visible and Panels.Main.CurrentContext == Colorpicker then
                            Colorpicker:CloseContext()
                        else
                            Colorpicker:OpenContext()
                        end
                    end)

                    InputHub.Began:Connect(function(Input)
                        if not Popup.Visible or Panels.Main.CurrentColorpicker ~= Colorpicker then
                            return
                        end

                        if Input.KeyCode == Enum.KeyCode.Escape then
                            Colorpicker:Close()
                            return
                        end

                        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end

                        local Mouse = Input.Position
                        local PopupPosition, PopupSize = Popup.AbsolutePosition, Popup.AbsoluteSize
                        local ColorBoxPosition, ColorBoxSize = ColorBox.AbsolutePosition, ColorBox.AbsoluteSize
                        local InsidePopup = Mouse.X >= PopupPosition.X and Mouse.X <= PopupPosition.X + PopupSize.X
                            and Mouse.Y >= PopupPosition.Y and Mouse.Y <= PopupPosition.Y + PopupSize.Y
                        local InsideColorBox = Mouse.X >= ColorBoxPosition.X and Mouse.X <= ColorBoxPosition.X + ColorBoxSize.X
                            and Mouse.Y >= ColorBoxPosition.Y and Mouse.Y <= ColorBoxPosition.Y + ColorBoxSize.Y

                        -- The box to type the speed in is outside of it
                        if not InsidePopup and not InsideColorBox and not Panels.Main.CurrentSliderInput then
                            Colorpicker:Close()
                        end
                    end)

                    InputHub.Began:Connect(function(Input)
                        if not Context.Visible or Panels.Main.CurrentContext ~= Colorpicker then
                            return
                        end

                        if Input.KeyCode == Enum.KeyCode.Escape then
                            Colorpicker:CloseContext()
                            return
                        end

                        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.MouseButton2 and Input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end

                        local Mouse = Input.Position
                        local ContextPosition, ContextSize = Context.AbsolutePosition, Context.AbsoluteSize
                        local ColorBoxPosition, ColorBoxSize = ColorBox.AbsolutePosition, ColorBox.AbsoluteSize
                        local InsideContext = Mouse.X >= ContextPosition.X and Mouse.X <= ContextPosition.X + ContextSize.X
                            and Mouse.Y >= ContextPosition.Y and Mouse.Y <= ContextPosition.Y + ContextSize.Y
                        local InsideColorBox = Mouse.X >= ColorBoxPosition.X and Mouse.X <= ColorBoxPosition.X + ColorBoxSize.X
                            and Mouse.Y >= ColorBoxPosition.Y and Mouse.Y <= ColorBoxPosition.Y + ColorBoxSize.Y

                        if not InsideContext and not InsideColorBox then
                            Colorpicker:CloseContext()
                        end
                    end)

                    Colorpicker:Set(Color, false)
                    Colorpicker:SetAlpha(Alpha, false)

                    if Options.Flag then
                        Components[Options.Flag] = {
                            Get = function()
                                return {
                                    Color = Themes:Hex(Colorpicker.Rainbow and Colorpicker.Base or Colorpicker.Color),
                                    Alpha = Colorpicker.Alpha,
                                    Rainbow = Colorpicker:GetRainbow()
                                }
                            end,
                            Set = function(Value)
                                if type(Value) == "table" then
                                    Colorpicker:SetRainbow(false, false)
                                    local NewColor = Value.Color
                                    if type(NewColor) == "string" then
                                        NewColor = Themes:FromHex(NewColor)
                                    end
                                    -- The callback of Set also gets the alpha, so that goes first
                                    if type(Value.Alpha) == "number" then
                                        Colorpicker:SetAlpha(Value.Alpha, false)
                                    end
                                    if typeof(NewColor) == "Color3" then
                                        Colorpicker:Set(NewColor)
                                    end
                                    Colorpicker:LoadRainbow(Value.Rainbow)
                                elseif type(Value) == "string" then
                                    local NewColor = Themes:FromHex(Value)
                                    if NewColor then
                                        Colorpicker:Set(NewColor)
                                    end
                                elseif typeof(Value) == "Color3" then
                                    Colorpicker:Set(Value)
                                end
                            end
                        }
                    end

                    return Colorpicker
                end
            end
        end


        --Huds
        do
            --Preview
            do
                function Panels.Main:Preview(Owner, Settings)
                    Settings = Settings or {}
                    local Theme = Themes.Default
                    local Height = math.max(80, tonumber(Settings.Height) or 218)

                    local Wrapper = Instance.new("Frame")
                    Wrapper.Name = "Esp preview"
                    Wrapper.BackgroundTransparency = 1
                    Wrapper.BorderSizePixel = 0
                    Wrapper.Size = UDim2.new(1, 0, 0, Height + 17)
                    Wrapper.LayoutOrder = #Owner.Elements:GetChildren()
                    Wrapper.Parent = Owner.Elements

                    local Title = Instance.new("TextLabel")
                    Title.Name = "Esp preview title"
                    Title.FontFace = Assets.Fonts.Regular
                    Title.TextColor3 = Theme.Text.Unselected
                    Title.Text = Settings.Title or "Preview"
                    Title.BackgroundTransparency = 1
                    Title.BorderSizePixel = 0
                    Title.Position = UDim2.fromOffset(0, -1)
                    Title.Size = UDim2.new(1, 0, 0, 13)
                    Title.TextSize = 11
                    Title.TextXAlignment = Enum.TextXAlignment.Left
                    Title.TextYAlignment = Enum.TextYAlignment.Center
                    Title.Parent = Wrapper

                    local TitleOutline = Instance.new("UIStroke")
                    TitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    TitleOutline.Name = "Outline"
                    TitleOutline.Color = Theme.Outline.TextOut
                    TitleOutline.Parent = Title

                    local TitlePadding = Instance.new("UIPadding")
                    TitlePadding.PaddingLeft = UDim.new(0, 8)
                    TitlePadding.Parent = Title

                    local Preview = Instance.new("Frame")
                    Preview.Name = "Preview"
                    Preview.Position = UDim2.fromOffset(9, 16)
                    Preview.Size = UDim2.new(1, -18, 0, Height)
                    Preview.BackgroundColor3 = Theme.Backgrounds.First
                    Preview.BorderSizePixel = 0
                    Preview.ClipsDescendants = true
                    Preview.Parent = Wrapper

                    local PreviewInline = Instance.new("UIStroke")
                    PreviewInline.LineJoinMode = Enum.LineJoinMode.Miter
                    PreviewInline.Name = "Inline"
                    PreviewInline.Color = Theme.Outline.In
                    PreviewInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    PreviewInline.Parent = Preview

                    local PreviewOutline = Instance.new("UIStroke")
                    PreviewOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    PreviewOutline.Name = "Outline"
                    PreviewOutline.Color = Theme.Outline.Out
                    PreviewOutline.Parent = Preview

                    local PreviewGradient = Instance.new("UIGradient")
                    PreviewGradient.Name = "Gradient"
                    PreviewGradient.Rotation = 90
                    PreviewGradient.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                    })
                    PreviewGradient.Parent = Preview

                    local Viewport = Instance.new("ViewportFrame")
                    Viewport.Name = "Viewport"
                    Viewport.Active = true
                    Viewport.BackgroundTransparency = 1
                    Viewport.BorderSizePixel = 0
                    Viewport.Position = UDim2.fromOffset(1, 1)
                    Viewport.Size = UDim2.new(1, -2, 1, -2)
                    Viewport.Ambient = Color3.fromRGB(180, 180, 180)
                    Viewport.LightColor = Color3.fromRGB(255, 255, 255)
                    Viewport.LightDirection = Vector3.new(-1, -1, -1)
                    Viewport.Parent = Preview

                    local Model, Camera

                    local function SetModel(Character)
                        Viewport:ClearAllChildren()

                        Model = nil
                        Camera = nil
                        Viewport.CurrentCamera = nil

                        if not Character or not Character:IsA("Model") then
                            return
                        end

                        Character.Archivable = true
                        local Success, Clone = pcall(function()
                            return Character:Clone()
                        end)
                        if not Success or not Clone then
                            return
                        end

                        for _, Object in ipairs(Clone:GetDescendants()) do
                            if Object:IsA("BasePart") then
                                Object.Anchored = true
                            elseif Object:IsA("Script") or Object:IsA("LocalScript") or Object:IsA("ModuleScript") or Object:IsA("Sound") then
                                Object:Destroy()
                            elseif Object:IsA("ForceField") or Object:IsA("Highlight") or Object:IsA("BillboardGui") or Object:IsA("SurfaceGui") then
                                Object:Destroy()
                            end
                        end

                        Clone.Parent = Viewport

                        local Root = Clone:FindFirstChild("HumanoidRootPart")
                        if not (Root and Root:IsA("BasePart")) then
                            Root = nil
                            for _, Object in ipairs(Clone:GetDescendants()) do
                                if Object:IsA("BasePart") then
                                    Root = Object
                                    break
                                end
                            end
                        end

                        if not Root then
                            Clone:Destroy()
                            return
                        end

                        Clone.PrimaryPart = Root
                        Clone:PivotTo(CFrame.new())

                        Camera = Instance.new("Camera")
                        Camera.FieldOfView = 45
                        Camera.Parent = Viewport
                        Viewport.CurrentCamera = Camera
                        Model = Clone
                    end

                    SetModel(LocalPlayer.Character)

                    if not LocalPlayer.Character then
                        task.spawn(function()
                            local Success, Character = pcall(function()
                                return Players:CreateHumanoidModelFromUserId(LocalPlayer.UserId)
                            end)
                            if Success and Character then
                                if not Model then
                                    SetModel(Character)
                                end
                                Character:Destroy()
                            end
                        end)
                    end

                    InputHub:Keep(LocalPlayer.CharacterAdded:Connect(function(Character)
                        task.spawn(function()
                            local Humanoid = Character:WaitForChild("Humanoid", 10)
                            local Root = Character:WaitForChild("HumanoidRootPart", 10)
                            task.wait(0.25)
                            if Humanoid and Root then
                                SetModel(Character)
                            end
                        end)
                    end))

                    local RotationX, RotationY = 0, math.pi
                    local TargetX, TargetY = 0, math.pi
                    local ReturnX, ReturnY = 0, math.pi
                    local Distance = 10
                    local Dragging = false
                    local Returning = false
                    local LastX, LastY = 0, 0

                    local FollowSpeed = 18
                    local DragSensitivity = 0.01
                    local AutoSpinSpeed = 0.8
                    local ReturnGoalX, ReturnGoalY = 0, math.pi
                    local ReturnInfo = TweenInfo.new(0.25, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local ReturnState = Instance.new("Vector3Value")
                    ReturnState.Parent = Wrapper
                    local ReturnTween

                    local function IsPress(Input)
                        return Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch
                    end

                    local function IsShown()
                        local Object = Wrapper
                        while Object and not Object:IsA("ScreenGui") do
                            if Object:IsA("GuiObject") and not Object.Visible then
                                return false
                            end
                            Object = Object.Parent
                        end
                        return Object ~= nil and Object.Enabled
                    end

                    local function IsInsideViewport(Position)
                        local ViewportPosition = Viewport.AbsolutePosition
                        local ViewportSize = Viewport.AbsoluteSize
                        return Position.X >= ViewportPosition.X and Position.X <= ViewportPosition.X + ViewportSize.X
                            and Position.Y >= ViewportPosition.Y and Position.Y <= ViewportPosition.Y + ViewportSize.Y
                    end

                    InputHub.Changed:Connect(function(Input)
                        if Dragging and (Input.UserInputType == Enum.UserInputType.MouseMovement or Input.UserInputType == Enum.UserInputType.Touch) then
                            local X, Y = Input.Position.X, Input.Position.Y

                            TargetY = TargetY - (X - LastX) * DragSensitivity
                            TargetX = math.clamp(TargetX - (Y - LastY) * DragSensitivity, -math.pi / 2 + 0.1, math.pi / 2 - 0.1)

                            LastX, LastY = X, Y
                        end
                    end)

                    InputHub.Wheel:Connect(function(Input)
                        if IsShown() and IsInsideViewport(Input.Position) then
                            Distance = math.clamp(Distance - Input.Position.Z * 1.5, 3, 40)
                        end
                    end)

                    Viewport.InputBegan:Connect(function(Input)
                        if not IsPress(Input) then
                            return
                        end

                        if ReturnTween then
                            ReturnTween:Cancel()
                            ReturnTween = nil
                        end
                        if Returning then
                            TargetX, TargetY = ReturnGoalX, ReturnGoalY
                        end

                        Dragging = true
                        Returning = false

                        ReturnX, ReturnY = TargetX, TargetY
                        TargetX, TargetY = RotationX, RotationY
                        LastX, LastY = Input.Position.X, Input.Position.Y
                    end)

                    InputHub.Ended:Connect(function(Input)
                        if not IsPress(Input) or not Dragging then
                            return
                        end

                        Dragging = false
                        Returning = true

                        local Delta = (ReturnY - TargetY + math.pi) % (2 * math.pi) - math.pi
                        local ReturnTargetY = TargetY + Delta
                        ReturnGoalX, ReturnGoalY = ReturnX, ReturnTargetY

                        ReturnState.Value = Vector3.new(RotationX, RotationY, 0)
                        if ReturnTween then
                            ReturnTween:Cancel()
                        end
                        local Tween = Library:Animate(ReturnState, ReturnInfo, {
                            Value = Vector3.new(ReturnGoalX, ReturnGoalY, 0)
                        })
                        ReturnTween = Tween

                        Tween.Completed:Connect(function(State)
                            if State ~= Enum.PlaybackState.Completed or ReturnTween ~= Tween or not Returning then
                                return
                            end
                            RotationX, TargetX = ReturnGoalX, ReturnGoalX
                            RotationY, TargetY = ReturnGoalY, ReturnGoalY
                            ReturnTween = nil
                            Returning = false
                        end)
                    end)

                    InputHub:Keep(RunService.RenderStepped:Connect(function(Delta)
                        if not (Camera and Model and Model.PrimaryPart) or not IsShown() then
                            return
                        end

                        if Returning and ReturnTween then
                            local Value = ReturnState.Value
                            RotationX = Value.X
                            RotationY = Value.Y
                        elseif not Returning then
                            if not Dragging then
                                TargetY = TargetY + AutoSpinSpeed * Delta
                            end

                            local Alpha = 1 - math.exp(-FollowSpeed * Delta)
                            RotationX = RotationX + (TargetX - RotationX) * Alpha
                            RotationY = RotationY + (TargetY - RotationY) * Alpha
                        end

                        local Center = Model.PrimaryPart.Position
                        local Rotation = CFrame.Angles(0, RotationY, 0) * CFrame.Angles(RotationX, 0, 0)
                        local CamCF = CFrame.new(Center) * Rotation * CFrame.new(0, 0, Distance)

                        Camera.CFrame = CFrame.lookAt(CamCF.Position, Center + Vector3.new(0, -0.5, 0))
                    end))

                    return {
                        Frame = Wrapper,
                        Title = Title,
                        Preview = Preview,
                        Viewport = Viewport,
                        Camera = Viewport.CurrentCamera
                    }
                end
            end


            --Watermark
            do
                function Panels.Main:Watermark(Window)
                    local Theme = Themes.Default
                    local ScreenGui = Window.ScreenGui
                    if Flags["Watermark"] == nil then
                        Flags["Watermark"] = true
                    end

                    local Root = Instance.new("Frame")
                    Root.Name = "Watermark"
                    Root.AutomaticSize = Enum.AutomaticSize.X
                    Root.BackgroundColor3 = Theme.Backgrounds.First
                    Root.BorderSizePixel = 0
                    Root.AnchorPoint = Vector2.new(0.5, 0)
                    Root.Position = UDim2.new(0.5, 0, 0, 10)
                    Root.Size = UDim2.fromOffset(0, 38)
                    Root.ZIndex = 1000
                    Root.Parent = ScreenGui

                    local RootOutline = Instance.new("UIStroke")
                    RootOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    RootOutline.Name = "Outline"
                    RootOutline.Color = Theme.Outline.Out
                    RootOutline.Parent = Root

                    local RootInline = Instance.new("UIStroke")
                    RootInline.LineJoinMode = Enum.LineJoinMode.Miter
                    RootInline.Name = "Inline"
                    RootInline.Color = Theme.Outline.In
                    RootInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    RootInline.Parent = Root

                    local RootShadow = Instance.new("UIShadow")
                    RootShadow.Name = "Shadow"
                    RootShadow.BlurRadius = UDim.new(0, 20)
                    RootShadow.Color = Color3.fromRGB(0, 0, 0)
                    RootShadow.Transparency = 0.5
                    RootShadow.Parent = Root

                    local AccentBar = Instance.new("Frame")
                    AccentBar.Name = "Accent bar"
                    AccentBar.Position = UDim2.fromOffset(1, 1)
                    AccentBar.Size = UDim2.new(1, 4, 0, 2)
                    AccentBar.BackgroundColor3 = Theme.Accent
                    AccentBar.BorderSizePixel = 0
                    AccentBar.Parent = Root

                    local AccentGradient = Instance.new("UIGradient")
                    AccentGradient.Name = "Gradient"
                    AccentGradient.Rotation = 90
                    AccentGradient.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                    })
                    AccentGradient.Parent = AccentBar

                    local AccentInline = Instance.new("UIStroke")
                    AccentInline.LineJoinMode = Enum.LineJoinMode.Miter
                    AccentInline.Name = "Inline"
                    AccentInline.Color = Theme.Outline.In
                    AccentInline.Parent = AccentBar

                    local RootPadding = Instance.new("UIPadding")
                    RootPadding.PaddingRight = UDim.new(0, 6)
                    RootPadding.Parent = Root

                    local List = Instance.new("Frame")
                    List.Name = "List"
                    List.AutomaticSize = Enum.AutomaticSize.X
                    List.BackgroundTransparency = 1
                    List.BorderSizePixel = 0
                    List.Position = UDim2.fromOffset(6, 8)
                    List.Size = UDim2.fromOffset(0, 24)
                    List.Parent = Root

                    local ListLayout = Instance.new("UIListLayout")
                    ListLayout.FillDirection = Enum.FillDirection.Horizontal
                    ListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                    ListLayout.VerticalAlignment = Enum.VerticalAlignment.Center
                    ListLayout.Padding = UDim.new(0, 6)
                    ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                    ListLayout.Parent = List

                    local TitleBox = Instance.new("Frame")
                    TitleBox.Name = "Title"
                    TitleBox.AutomaticSize = Enum.AutomaticSize.X
                    TitleBox.BackgroundColor3 = Theme.Backgrounds.Second
                    TitleBox.BorderSizePixel = 0
                    TitleBox.LayoutOrder = 0
                    TitleBox.Size = UDim2.fromOffset(0, 24)
                    TitleBox.Parent = List

                    local TitleInline = Instance.new("UIStroke")
                    TitleInline.LineJoinMode = Enum.LineJoinMode.Miter
                    TitleInline.Name = "Inline"
                    TitleInline.Color = Theme.Outline.In
                    TitleInline.Parent = TitleBox

                    local TitleOutline = Instance.new("UIStroke")
                    TitleOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    TitleOutline.Name = "Outline"
                    TitleOutline.Color = Theme.Outline.Out
                    TitleOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    TitleOutline.Parent = TitleBox

                    local TitleLabel = Instance.new("TextLabel")
                    TitleLabel.Name = "Menu title"
                    TitleLabel.FontFace = Assets.Fonts.Bold
                    TitleLabel.TextColor3 = Theme.Text.Normal
                    TitleLabel.Text = Window.Name
                    TitleLabel.RichText = true
                    TitleLabel.BackgroundTransparency = 1
                    TitleLabel.BorderSizePixel = 0
                    TitleLabel.AutomaticSize = Enum.AutomaticSize.X
                    TitleLabel.Size = UDim2.new(0, 0, 1, 0)
                    TitleLabel.TextSize = 11
                    TitleLabel.TextXAlignment = Enum.TextXAlignment.Left
                    TitleLabel.TextYAlignment = Enum.TextYAlignment.Center

                    local TitleLabelOutline = Instance.new("UIStroke")
                    TitleLabelOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    TitleLabelOutline.Name = "Outline"
                    TitleLabelOutline.Color = Theme.Outline.TextOut
                    TitleLabelOutline.Parent = TitleLabel

                    local TitlePadding = Instance.new("UIPadding")
                    TitlePadding.PaddingLeft = UDim.new(0, 8)
                    TitlePadding.PaddingRight = UDim.new(0, 8)
                    TitlePadding.Parent = TitleLabel

                    TitleLabel.Parent = TitleBox

                    local TitleShimmer = Instance.new("UIGradient")
                    TitleShimmer.Name = "Accent shimmer"
                    TitleShimmer.Rotation = 65
                    TitleShimmer.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(0.54, Theme.Accent),
                        ColorSequenceKeypoint.new(1, Color3.fromRGB(255, 255, 255))
                    })
                    TitleShimmer.Parent = TitleLabel
                    TitleShimmer.Offset = Vector2.new(-1, 0)

                    Library:Animate(TitleShimmer, TweenInfo.new(1.5, Enum.EasingStyle.Linear, Enum.EasingDirection.InOut, -1, false), {
                        Offset = Vector2.new(1, 0)
                    })

                    -- Who the script says is using it, 0 when it doesn't know
                    local UserId = Window.Config.UserId or Library.UserId
                    if type(UserId) == "number" then
                        UserId = string.format("%.0f", UserId)
                    end
                    UserId = tostring(UserId or ""):gsub("[^%w_%-]", "")

                    local Metrics = {
                        { Name = "Uid", Text = "uid : " .. (UserId ~= "" and UserId or "0") },
                        { Name = "Fps", Text = '<font color="#00e600">0</font> fps' },
                        { Name = "Ping", Text = '<font color="#c0e600">0</font> ms' },
                        { Name = "Players", Text = "0/0 players" }
                    }
                    local FpsLabel, PingLabel, PlayersLabel

                    for Index, Info in ipairs(Metrics) do
                        local Box = Instance.new("Frame")
                        Box.Name = Info.Name
                        Box.AutomaticSize = Enum.AutomaticSize.X
                        Box.BackgroundColor3 = Theme.Backgrounds.Second
                        Box.BorderSizePixel = 0
                        Box.LayoutOrder = Index
                        Box.Size = UDim2.fromOffset(0, 24)
                        Box.Parent = List

                        local BoxInline = Instance.new("UIStroke")
                        BoxInline.LineJoinMode = Enum.LineJoinMode.Miter
                        BoxInline.Name = "Inline"
                        BoxInline.Color = Theme.Outline.In
                        BoxInline.Parent = Box

                        local BoxOutline = Instance.new("UIStroke")
                        BoxOutline.LineJoinMode = Enum.LineJoinMode.Miter
                        BoxOutline.Name = "Outline"
                        BoxOutline.Color = Theme.Outline.Out
                        BoxOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                        BoxOutline.Parent = Box

                        local Label = Instance.new("TextLabel")
                        Label.Name = "Title"
                        Label.FontFace = Assets.Fonts.Regular
                        Label.TextColor3 = Theme.Text.Normal
                        Label.Text = Info.Text
                        Label.RichText = true
                        Label.BackgroundTransparency = 1
                        Label.BorderSizePixel = 0
                        Label.AutomaticSize = Enum.AutomaticSize.X
                        Label.Size = UDim2.new(0, 0, 1, 0)
                        Label.TextSize = 11
                        Label.TextXAlignment = Enum.TextXAlignment.Left
                        Label.TextYAlignment = Enum.TextYAlignment.Center

                        local LabelOutline = Instance.new("UIStroke")
                        LabelOutline.LineJoinMode = Enum.LineJoinMode.Miter
                        LabelOutline.Name = "Outline"
                        LabelOutline.Color = Theme.Outline.TextOut
                        LabelOutline.Parent = Label

                        local LabelPadding = Instance.new("UIPadding")
                        LabelPadding.PaddingLeft = UDim.new(0, 8)
                        LabelPadding.PaddingRight = UDim.new(0, 8)
                        LabelPadding.Parent = Label

                        Label.Parent = Box

                        if Info.Name == "Fps" then
                            FpsLabel = Label
                        elseif Info.Name == "Ping" then
                            PingLabel = Label
                        elseif Info.Name == "Players" then
                            PlayersLabel = Label
                        end
                    end

                    local Frames, Elapsed = 0, 0
                    InputHub:Keep(RunService.RenderStepped:Connect(function(Delta)
                        Frames = Frames + 1
                        Elapsed = Elapsed + Delta

                        if Elapsed < 0.5 then
                            return
                        end

                        local FPS = math.floor(Frames / Elapsed + 0.5)
                        local Ping = 0
                        pcall(function()
                            Ping = math.floor(StatsService.Network.ServerStatsItem["Data Ping"]:GetValue() + 0.5)
                        end)

                        FpsLabel.Text = '<font color="#00e600">' .. FPS .. '</font> fps'
                        PingLabel.Text = '<font color="#c0e600">' .. Ping .. '</font> ms'
                        PlayersLabel.Text = #Players:GetPlayers() .. "/" .. Players.MaxPlayers .. " players"
                        Frames, Elapsed = 0, 0
                    end))

                    local Watermark = {
                        Frame = Root,
                        Position = Root.Position,
                        Visible = false,
                        TargetVisible = false,
                        VisibilityCycle = 0,
                        Tweens = {}
                    }
                    local WatermarkTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quart, Enum.EasingDirection.Out)
                    local DragTween
                    Root.Visible = false

                    function Watermark:SetVisible(Value, Instant)
                        Value = Value == true
                        if Watermark.TargetVisible == Value then
                            return
                        end

                        Watermark.TargetVisible = Value
                        Watermark.VisibilityCycle = Watermark.VisibilityCycle + 1
                        local Cycle = Watermark.VisibilityCycle

                        if Value then
                            Root.Visible = true
                            Watermark.Visible = true
                        end

                        local TargetPosition = Value and Watermark.Position or (Watermark.Position - UDim2.fromOffset(0, 6))
                        local Transparency = Value and 0 or 1
                        local ShadowTransparency = Value and 0.5 or 1

                        if Instant then
                            Root.Position = TargetPosition
                            Root.BackgroundTransparency = Transparency
                            RootShadow.Transparency = ShadowTransparency
                            AccentBar.BackgroundTransparency = Transparency
                            for _, Object in ipairs(Root:GetDescendants()) do
                                if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
                                    Object.TextTransparency = Transparency
                                elseif Object:IsA("UIStroke") then
                                    Object.Transparency = Transparency
                                elseif Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
                                    Object.ImageTransparency = Transparency
                                end
                            end
                            Root.Visible = Value
                            Watermark.Visible = Value
                            return
                        end

                        for _, Item in ipairs(Watermark.Tweens) do
                            Item:Cancel()
                        end
                        Watermark.Tweens = {}
                        if DragTween then
                            DragTween:Cancel()
                        end

                        local PositionTween = Library:Animate(Root, WatermarkTweenInfo, {
                            Position = TargetPosition
                        })
                        table.insert(Watermark.Tweens, PositionTween)

                        table.insert(Watermark.Tweens, Library:Animate(Root, WatermarkTweenInfo, {
                            BackgroundTransparency = Transparency
                        }))
                        table.insert(Watermark.Tweens, Library:Animate(RootShadow, WatermarkTweenInfo, {
                            Transparency = ShadowTransparency
                        }))
                        table.insert(Watermark.Tweens, Library:Animate(AccentBar, WatermarkTweenInfo, {
                            BackgroundTransparency = Transparency
                        }))

                        for _, Object in ipairs(Root:GetDescendants()) do
                            local Tween
                            if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
                                Tween = Library:Animate(Object, WatermarkTweenInfo, {
                                    TextTransparency = Transparency
                                })
                            elseif Object:IsA("UIStroke") then
                                Tween = Library:Animate(Object, WatermarkTweenInfo, {
                                    Transparency = Transparency
                                })
                            elseif Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
                                Tween = Library:Animate(Object, WatermarkTweenInfo, {
                                    ImageTransparency = Transparency
                                })
                            end
                            if Tween then
                                table.insert(Watermark.Tweens, Tween)
                            end
                        end

                        if not Value then
                            PositionTween.Completed:Connect(function(State)
                                if State == Enum.PlaybackState.Completed and Watermark.VisibilityCycle == Cycle then
                                    Root.Visible = false
                                    Watermark.Visible = false
                                end
                            end)
                        end
                    end

                    local Dragging = false
                    local DragStart, StartPosition

                    InputHub.Began:Connect(function(Input, Processed)
                        if Processed then
                            return
                        end
                        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end

                        if not (Window.Open and Root.Visible) then
                            return
                        end

                        local Mouse = Input.Position
                        local Position = Root.AbsolutePosition
                        local Size = Root.AbsoluteSize
                        if Mouse.X >= Position.X and Mouse.X <= Position.X + Size.X
                            and Mouse.Y >= Position.Y and Mouse.Y <= Position.Y + Size.Y then
                            Dragging = true
                            DragStart = Mouse
                            StartPosition = Root.Position
                        end
                    end)

                    InputHub.Changed:Connect(function(Input)
                        if not Dragging or (Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch) then
                            return
                        end

                        local Delta = Input.Position - DragStart
                        Watermark.Position = UDim2.new(
                            StartPosition.X.Scale,
                            StartPosition.X.Offset + Delta.X,
                            StartPosition.Y.Scale,
                            StartPosition.Y.Offset + Delta.Y
                        )
                        if DragTween then
                            DragTween:Cancel()
                        end
                        DragTween = Library:Animate(Root, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Position = Watermark.Position
                        })
                    end)

                    InputHub.Ended:Connect(function(Input)
                        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                            Dragging = false
                        end
                    end)

                    Watermark:SetVisible(Flags["Watermark"] ~= false, true)
                    Window.Watermark = Watermark
                end
            end


            --Keybinds
            do
                function Panels.Main:Keybinds(Window)
                    local Theme = Themes.Default
                    local ScreenGui = Window.ScreenGui
                    if Flags["Keybinds"] == nil then
                        Flags["Keybinds"] = true
                    end

                    local Root = Instance.new("Frame")
                    Root.Name = "Hotkeys"
                    Root.AnchorPoint = Vector2.new(0, 0.5)
                    Root.AutomaticSize = Enum.AutomaticSize.Y
                    Root.BackgroundColor3 = Theme.Backgrounds.First
                    Root.BorderSizePixel = 0
                    Root.Position = UDim2.new(0, 11, 0.5, 0)
                    Root.Size = UDim2.fromOffset(178, 0)
                    Root.Parent = ScreenGui

                    local RootOutline = Instance.new("UIStroke")
                    RootOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    RootOutline.Name = "Outline"
                    RootOutline.Color = Theme.Outline.Out
                    RootOutline.Parent = Root

                    local RootInline = Instance.new("UIStroke")
                    RootInline.LineJoinMode = Enum.LineJoinMode.Miter
                    RootInline.Name = "Inline"
                    RootInline.Color = Theme.Outline.In
                    RootInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    RootInline.Parent = Root

                    local RootShadow = Instance.new("UIShadow")
                    RootShadow.Name = "Shadow"
                    RootShadow.BlurRadius = UDim.new(0, 20)
                    RootShadow.Color = Color3.fromRGB(0, 0, 0)
                    RootShadow.Transparency = 0.5
                    RootShadow.Parent = Root

                    local AccentBar = Instance.new("Frame")
                    AccentBar.Name = "Accent bar"
                    AccentBar.Position = UDim2.fromOffset(1, 1)
                    AccentBar.Size = UDim2.new(1, -2, 0, 2)
                    AccentBar.BackgroundColor3 = Theme.Accent
                    AccentBar.BorderSizePixel = 0
                    AccentBar.Parent = Root

                    local AccentGradient = Instance.new("UIGradient")
                    AccentGradient.Name = "Gradient"
                    AccentGradient.Rotation = 90
                    AccentGradient.Color = ColorSequence.new({
                        ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                        ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                    })
                    AccentGradient.Parent = AccentBar

                    local AccentInline = Instance.new("UIStroke")
                    AccentInline.LineJoinMode = Enum.LineJoinMode.Miter
                    AccentInline.Name = "Inline"
                    AccentInline.Color = Theme.Outline.In
                    AccentInline.Parent = AccentBar

                    local RootPadding = Instance.new("UIPadding")
                    RootPadding.PaddingBottom = UDim.new(0, 5)
                    RootPadding.Parent = Root

                    local Header = Instance.new("TextLabel")
                    Header.Name = "title of Hotkeys"
                    Header.FontFace = Assets.Fonts.Bold
                    Header.TextColor3 = Theme.Text.Normal
                    Header.Text = "hotkeys"
                    Header.RichText = true
                    Header.BackgroundTransparency = 1
                    Header.BorderSizePixel = 0
                    Header.Position = UDim2.fromOffset(0, 0)
                    Header.Size = UDim2.new(1, 0, 0, 29)
                    Header.TextSize = 11
                    Header.TextXAlignment = Enum.TextXAlignment.Center
                    Header.TextYAlignment = Enum.TextYAlignment.Center
                    Header.Parent = Root

                    local HeaderOutline = Instance.new("UIStroke")
                    HeaderOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    HeaderOutline.Name = "Outline"
                    HeaderOutline.Color = Theme.Outline.TextOut
                    HeaderOutline.Parent = Header

                    local HeaderPadding = Instance.new("UIPadding")
                    HeaderPadding.PaddingTop = UDim.new(0, 2)
                    HeaderPadding.Parent = Header

                    local List = Instance.new("Frame")
                    List.Name = "List"
                    List.AutomaticSize = Enum.AutomaticSize.Y
                    List.BackgroundColor3 = Theme.Backgrounds.Second
                    List.BorderSizePixel = 0
                    List.Position = UDim2.fromOffset(5, 29)
                    List.Size = UDim2.new(1, -10, 0, 22)
                    List.Parent = Root

                    local ListInline = Instance.new("UIStroke")
                    ListInline.LineJoinMode = Enum.LineJoinMode.Miter
                    ListInline.Name = "Inline"
                    ListInline.Color = Theme.Outline.In
                    ListInline.Parent = List

                    local ListOutline = Instance.new("UIStroke")
                    ListOutline.LineJoinMode = Enum.LineJoinMode.Miter
                    ListOutline.Name = "Outline"
                    ListOutline.Color = Theme.Outline.Out
                    ListOutline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                    ListOutline.Parent = List

                    local ListLayout = Instance.new("UIListLayout")
                    ListLayout.FillDirection = Enum.FillDirection.Vertical
                    ListLayout.HorizontalAlignment = Enum.HorizontalAlignment.Center
                    ListLayout.VerticalAlignment = Enum.VerticalAlignment.Top
                    ListLayout.Padding = UDim.new(0, 0)
                    ListLayout.SortOrder = Enum.SortOrder.LayoutOrder
                    ListLayout.Parent = List

                    local Keybinds = {
                        Frame = Root,
                        Entries = {},
                        Enabled = Flags["Keybinds"] ~= false,
                        Visible = true,
                        TargetVisible = true,
                        VisibilityCycle = 0,
                        WidthTween = nil,
                        Tweens = {}
                    }
                    local ListTweenInfo = TweenInfo.new(0.2, Enum.EasingStyle.Quad, Enum.EasingDirection.Out)
                    local DragTween

                    function Keybinds:SetVisible(Value, Instant)
                        Value = Value == true
                        if Keybinds.TargetVisible == Value then
                            return
                        end

                        Keybinds.TargetVisible = Value
                        Keybinds.VisibilityCycle = Keybinds.VisibilityCycle + 1
                        local Cycle = Keybinds.VisibilityCycle

                        if Value then
                            Root.Visible = true
                            Keybinds.Visible = true
                        end

                        local Transparency = Value and 0 or 1
                        local ShadowTransparency = Value and 0.5 or 1

                        if Instant then
                            Root.BackgroundTransparency = Transparency
                            AccentBar.BackgroundTransparency = Transparency
                            List.BackgroundTransparency = Transparency
                            RootShadow.Transparency = ShadowTransparency
                            for _, Object in ipairs(Root:GetDescendants()) do
                                if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
                                    Object.TextTransparency = Transparency
                                elseif Object:IsA("UIStroke") then
                                    Object.Transparency = Transparency
                                elseif Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
                                    Object.ImageTransparency = Transparency
                                end
                            end
                            Root.Visible = Value
                            Keybinds.Visible = Value
                            return
                        end

                        for _, Item in ipairs(Keybinds.Tweens) do
                            Item:Cancel()
                        end
                        Keybinds.Tweens = {}
                        if DragTween then
                            DragTween:Cancel()
                        end

                        local BackgroundTween = Library:Animate(Root, ListTweenInfo, {
                            BackgroundTransparency = Transparency
                        })
                        table.insert(Keybinds.Tweens, BackgroundTween)

                        local AccentTween = Library:Animate(AccentBar, ListTweenInfo, {
                            BackgroundTransparency = Transparency
                        })
                        table.insert(Keybinds.Tweens, AccentTween)

                        local ListTween = Library:Animate(List, ListTweenInfo, {
                            BackgroundTransparency = Transparency
                        })
                        table.insert(Keybinds.Tweens, ListTween)

                        local ShadowTween = Library:Animate(RootShadow, ListTweenInfo, {
                            Transparency = ShadowTransparency
                        })
                        table.insert(Keybinds.Tweens, ShadowTween)

                        for _, Object in ipairs(Root:GetDescendants()) do
                            local Tween
                            if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
                                Tween = Library:Animate(Object, ListTweenInfo, {
                                    TextTransparency = Transparency
                                })
                            elseif Object:IsA("UIStroke") then
                                Tween = Library:Animate(Object, ListTweenInfo, {
                                    Transparency = Transparency
                                })
                            elseif Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
                                Tween = Library:Animate(Object, ListTweenInfo, {
                                    ImageTransparency = Transparency
                                })
                            end
                            if Tween then
                                table.insert(Keybinds.Tweens, Tween)
                            end
                        end

                        if not Value then
                            BackgroundTween.Completed:Connect(function(State)
                                if State == Enum.PlaybackState.Completed and Keybinds.VisibilityCycle == Cycle then
                                    Root.Visible = false
                                    Keybinds.Visible = false
                                end
                            end)
                        end
                    end

                    function Keybinds:Resize()
                        local Width = 178
                        for _, Entry in ipairs(Keybinds.Entries) do
                            if Entry.Shown then
                                local Needed = Entry.Name.TextBounds.X + Entry.Key.TextBounds.X + 28
                                if Needed > Width then
                                    Width = Needed
                                end
                            end
                        end

                        Keybinds.WidthTween = Library:Animate(Root, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Size = UDim2.fromOffset(math.ceil(Width), 0)
                        }, Keybinds.WidthTween)
                    end

                    function Keybinds:Refresh()
                        local ActiveCount = 0

                        for _, Entry in ipairs(Keybinds.Entries) do
                            local Key = Entry.Toggle:GetKeybind()
                            local Enabled = Key ~= nil and Entry.Toggle:Get() == true
                            Entry.Row.LayoutOrder = Entry.Toggle.Example and 1000 or 1

                            if Enabled then
                                ActiveCount = ActiveCount + 1
                            end

                            Entry.Name.Text = Entry.Toggle.Title.Text
                            Entry.Key.Text = Key and Key.Name or ""

                            if Entry.Shown ~= Enabled then
                                Entry.Shown = Enabled

                                if Entry.Tween then
                                    Entry.Tween:Cancel()
                                end

                                if Enabled then
                                    Entry.Row.Visible = true
                                    Entry.Tween = Library:Animate(Entry.Row, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                        Size = UDim2.new(1, 0, 0, 22),
                                        GroupTransparency = 0
                                    })
                                else
                                    Entry.Tween = Library:Animate(Entry.Row, TweenInfo.new(0.16, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                                        Size = UDim2.new(1, 0, 0, 0),
                                        GroupTransparency = 1
                                    })
                                    Entry.Tween.Completed:Connect(function()
                                        if not Entry.Shown then
                                            Entry.Row.Visible = false
                                        end
                                    end)
                                end
                            end
                        end

                        Keybinds:SetVisible(ActiveCount > 0 and Keybinds.Enabled ~= false)
                        Keybinds:Resize()
                    end

                    function Keybinds:SetEnabled(Value)
                        Keybinds.Enabled = Value == true
                        Keybinds:Refresh()
                    end

                    function Keybinds:Add(Toggle)
                        local Key = Toggle:GetKeybind()
                        local Enabled = Key ~= nil and Toggle:Get() == true

                        local Row = Instance.new("CanvasGroup")
                        Row.Name = "Keybind"
                        Row.BackgroundTransparency = 1
                        Row.BorderSizePixel = 0
                        Row.ClipsDescendants = true
                        Row.GroupTransparency = Enabled and 0 or 1
                        Row.LayoutOrder = #Keybinds.Entries + 1
                        Row.Size = UDim2.new(1, 0, 0, Enabled and 22 or 0)
                        Row.Visible = Enabled
                        Row.Parent = List

                        local NameLabel = Instance.new("TextLabel")
                        NameLabel.Name = "Name"
                        NameLabel.FontFace = Assets.Fonts.Bold
                        NameLabel.TextColor3 = Theme.Text.Normal
                        NameLabel.Text = Toggle.Title.Text
                        NameLabel.BackgroundTransparency = 1
                        NameLabel.BorderSizePixel = 0
                        NameLabel.Position = UDim2.fromOffset(0, 0)
                        NameLabel.AutomaticSize = Enum.AutomaticSize.X
                        NameLabel.Size = UDim2.new(0, 0, 1, 0)
                        NameLabel.TextSize = 11
                        NameLabel.TextXAlignment = Enum.TextXAlignment.Left
                        NameLabel.TextYAlignment = Enum.TextYAlignment.Center

                        local NameStroke = Instance.new("UIStroke")
                        NameStroke.LineJoinMode = Enum.LineJoinMode.Miter
                        NameStroke.Name = "Outline"
                        NameStroke.Color = Theme.Outline.TextOut
                        NameStroke.Parent = NameLabel

                        local NamePadding = Instance.new("UIPadding")
                        NamePadding.PaddingLeft = UDim.new(0, 7)
                        NamePadding.Parent = NameLabel

                        NameLabel.Parent = Row

                        local KeyLabel = Instance.new("TextLabel")
                        KeyLabel.Name = "Key"
                        KeyLabel.FontFace = Assets.Fonts.Bold
                        KeyLabel.TextColor3 = Color3.fromRGB(0, 230, 0)
                        KeyLabel.Text = Key and Key.Name or ""
                        KeyLabel.BackgroundTransparency = 1
                        KeyLabel.BorderSizePixel = 0
                        KeyLabel.AnchorPoint = Vector2.new(1, 0)
                        KeyLabel.Position = UDim2.new(1, 0, 0, 0)
                        KeyLabel.AutomaticSize = Enum.AutomaticSize.X
                        KeyLabel.Size = UDim2.new(0, 0, 1, 0)
                        KeyLabel.TextSize = 11
                        KeyLabel.TextXAlignment = Enum.TextXAlignment.Right
                        KeyLabel.TextYAlignment = Enum.TextYAlignment.Center

                        local KeyStroke = Instance.new("UIStroke")
                        KeyStroke.LineJoinMode = Enum.LineJoinMode.Miter
                        KeyStroke.Name = "Outline"
                        KeyStroke.Color = Theme.Outline.TextOut
                        KeyStroke.Parent = KeyLabel

                        local KeyPadding = Instance.new("UIPadding")
                        KeyPadding.PaddingRight = UDim.new(0, 7)
                        KeyPadding.Parent = KeyLabel

                        KeyLabel.Parent = Row

                        NameLabel:GetPropertyChangedSignal("TextBounds"):Connect(function()
                            Keybinds:Resize()
                        end)
                        KeyLabel:GetPropertyChangedSignal("TextBounds"):Connect(function()
                            Keybinds:Resize()
                        end)

                        Keybinds.Entries[#Keybinds.Entries + 1] = {
                            Toggle = Toggle,
                            Row = Row,
                            Name = NameLabel,
                            Key = KeyLabel,
                            Shown = Enabled
                        }
                        Keybinds:Refresh()
                    end

                    local ExampleStep = 0
                    local function AddExample(Text, Key, IsShown)
                        Keybinds:Add({
                            Example = true,
                            Title = { Text = Text },
                            GetKeybind = function()
                                return { Name = Key }
                            end,
                            Get = function()
                                return Window.Open == true and IsShown()
                            end
                        })
                    end

                    -- The last two swap places, so the list animates without changing height
                    AddExample("example hotkey", "E", function()
                        return true
                    end)
                    AddExample("example hold", "Q", function()
                        return ExampleStep % 2 == 0
                    end)
                    AddExample("example toggle", "V", function()
                        return ExampleStep % 2 == 1
                    end)

                    local PreviewCycle = 0
                    function Keybinds:SetPreview(Value)
                        PreviewCycle = PreviewCycle + 1
                        local Cycle = PreviewCycle
                        Keybinds:Refresh()
                        if not Value then
                            return
                        end

                        task.spawn(function()
                            while true do
                                task.wait(1.2)
                                if PreviewCycle ~= Cycle or not Root.Parent then
                                    return
                                end
                                ExampleStep = ExampleStep + 1
                                Keybinds:Refresh()
                            end
                        end)
                    end

                    function Keybinds:Remove(Toggle)
                        for Index, Entry in ipairs(Keybinds.Entries) do
                            if Entry.Toggle == Toggle then
                                Entry.Row:Destroy()
                                table.remove(Keybinds.Entries, Index)
                                break
                            end
                        end
                        Keybinds:Refresh()
                    end

                    local Dragging = false
                    local DragStart, StartPosition

                    InputHub.Began:Connect(function(Input, Processed)
                        if Processed then
                            return
                        end
                        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end

                        if not (Window.Open and Root.Visible) then
                            return
                        end

                        local Mouse = Input.Position
                        local Position = Root.AbsolutePosition
                        local Size = Root.AbsoluteSize
                        if Mouse.X >= Position.X and Mouse.X <= Position.X + Size.X
                            and Mouse.Y >= Position.Y and Mouse.Y <= Position.Y + Size.Y then
                            Dragging = true
                            DragStart = Mouse
                            StartPosition = Root.Position
                        end
                    end)

                    InputHub.Changed:Connect(function(Input)
                        if not Dragging or (Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch) then
                            return
                        end

                        local Delta = Input.Position - DragStart
                        local NewPosition = UDim2.new(
                            StartPosition.X.Scale,
                            StartPosition.X.Offset + Delta.X,
                            StartPosition.Y.Scale,
                            StartPosition.Y.Offset + Delta.Y
                        )
                        if DragTween then
                            DragTween:Cancel()
                        end
                        DragTween = Library:Animate(Root, TweenInfo.new(0.08, Enum.EasingStyle.Quad, Enum.EasingDirection.Out), {
                            Position = NewPosition
                        })
                    end)

                    InputHub.Ended:Connect(function(Input)
                        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                            Dragging = false
                        end
                    end)

                    Keybinds:SetVisible(false, true)
                    Window.Keybinds = Keybinds
                end
            end


            --Notifications
            do
                function Panels.Main:Notifications(Window)
                    local Theme = Themes.Default
                    local ScreenGui = Window.ScreenGui

                    local Notifications = {
                        Items = {},
                        Window = Window,
                        Position = Vector2.new(12, 62),
                        Enabled = Flags["Notifications"] ~= false
                    }

                    local function CreateFade(Parent, IncludeBackground)
                        local Properties = {}
                        local CurrentTween

                        local function Capture(Object)
                            local Entry = {}

                            if Object:IsA("GuiObject") then
                                if IncludeBackground or Object ~= Parent then
                                    Entry.BackgroundTransparency = Object.BackgroundTransparency
                                end

                                if Object:IsA("TextLabel") or Object:IsA("TextButton") or Object:IsA("TextBox") then
                                    Entry.TextTransparency = Object.TextTransparency
                                elseif Object:IsA("ImageLabel") or Object:IsA("ImageButton") then
                                    Entry.ImageTransparency = Object.ImageTransparency
                                end
                            elseif Object:IsA("UIStroke") then
                                Entry.Transparency = Object.Transparency
                            end

                            if next(Entry) then
                                Properties[Object] = Entry
                            end
                        end

                        Capture(Parent)
                        for _, Object in ipairs(Parent:GetDescendants()) do
                            Capture(Object)
                        end

                        local Transparency = Instance.new("NumberValue")
                        Transparency.Value = 1

                        local function Update()
                            for Object, Entry in pairs(Properties) do
                                if Object.Parent then
                                    for Property, Original in pairs(Entry) do
                                        Object[Property] = Original + (1 - Original) * Transparency.Value
                                    end
                                end
                            end
                        end

                        Transparency:GetPropertyChangedSignal("Value"):Connect(Update)
                        Update()

                        return function(Visible, Instant)
                            if CurrentTween then
                                CurrentTween:Cancel()
                            end

                            if Instant then
                                Transparency.Value = Visible and 0 or 1
                                return
                            end

                            CurrentTween = Library:Animate(Transparency, Tweens.Default, {
                                Value = Visible and 0 or 1
                            })
                        end
                    end

                    function Notifications:GetTarget(Frame, Y)
                        local Limit = ScreenGui.AbsoluteSize.X - Frame.AbsoluteSize.X - 12
                        return UDim2.fromOffset(math.round(math.max(12, math.min(Notifications.Position.X, Limit))), math.round(Y))
                    end

                    -- Slide off the left edge when docked there, otherwise a short slide next to the spot
                    function Notifications:GetHidden(Frame, Target)
                        local Docked = Target.X.Offset < 240
                        local X = Docked and -math.max(180, Frame.AbsoluteSize.X) - 20 or Target.X.Offset - 40
                        return UDim2.fromOffset(X, Target.Y.Offset)
                    end

                    function Notifications:Layout(Instant)
                        local Top = Notifications.Position.Y
                        local Gap = 6

                        for _, Item in ipairs(Notifications.Items) do
                            if Item.Frame.Parent then
                                Item.Target = Notifications:GetTarget(Item.Frame, Top)
                                if Item.Entered and Item.Frame.Position ~= Item.Target then
                                    if Item.Move then
                                        Item.Move:Cancel()
                                    end
                                    if Instant then
                                        Item.Frame.Position = Item.Target
                                    else
                                        Item.Move = Library:Animate(Item.Frame, Tweens.Default, {
                                            Position = Item.Target
                                        })
                                    end
                                end
                                Top = Top + Item.Frame.AbsoluteSize.Y + Gap
                            end
                        end
                    end

                    function Notifications:Send(Value, Duration, Sample)
                        if not Notifications.Enabled then
                            return
                        end
                        local Lifetime = math.max(0.25, tonumber(Duration) or 3)

                        local Frame = Instance.new("Frame")
                        Frame.Name = "Notification"
                        Frame.Position = UDim2.fromOffset(-400, 42)
                        Frame.Size = UDim2.fromOffset(0, 22)
                        Frame.AutomaticSize = Enum.AutomaticSize.X
                        Frame.BackgroundColor3 = Theme.Backgrounds.First
                        Frame.BorderSizePixel = 0
                        Frame.Active = false
                        Frame.ZIndex = 1001
                        Frame.Parent = ScreenGui

                        local FrameGradient = Instance.new("UIGradient")
                        FrameGradient.Name = "Gradient"
                        FrameGradient.Rotation = 90
                        FrameGradient.Color = ColorSequence.new({
                            ColorSequenceKeypoint.new(0, Color3.fromRGB(255, 255, 255)),
                            ColorSequenceKeypoint.new(1, Theme.Gradients.Normal)
                        })
                        FrameGradient.Parent = Frame

                        local FrameInline = Instance.new("UIStroke")
                        FrameInline.LineJoinMode = Enum.LineJoinMode.Miter
                        FrameInline.Name = "Inline"
                        FrameInline.Color = Theme.Outline.In
                        FrameInline.BorderStrokePosition = Enum.BorderStrokePosition.Inner
                        FrameInline.Parent = Frame

                        local FrameOutline = Instance.new("UIStroke")
                        FrameOutline.LineJoinMode = Enum.LineJoinMode.Miter
                        FrameOutline.Name = "Outline"
                        FrameOutline.Color = Theme.Outline.Out
                        FrameOutline.Parent = Frame

                        local Label = Instance.new("TextLabel")
                        Label.Name = "Text"
                        Label.Position = UDim2.fromOffset(0, 0)
                        Label.Size = UDim2.fromOffset(0, 22)
                        Label.AutomaticSize = Enum.AutomaticSize.X
                        Label.FontFace = Assets.Fonts.Regular
                        Label.TextColor3 = Theme.Text.Normal
                        Label.Text = tostring(Value)
                        Label.TextSize = 11
                        Label.BackgroundTransparency = 1
                        Label.BorderSizePixel = 0
                        Label.TextWrapped = false
                        Label.TextXAlignment = Enum.TextXAlignment.Left
                        Label.TextYAlignment = Enum.TextYAlignment.Center
                        Label.ZIndex = 1002

                        local LabelOutline = Instance.new("UIStroke")
                        LabelOutline.LineJoinMode = Enum.LineJoinMode.Miter
                        LabelOutline.Name = "Outline"
                        LabelOutline.Color = Theme.Outline.TextOut
                        LabelOutline.Parent = Label

                        local LabelPadding = Instance.new("UIPadding")
                        LabelPadding.PaddingLeft = UDim.new(0, 9)
                        LabelPadding.PaddingRight = UDim.new(0, 7)
                        LabelPadding.Parent = Label

                        Label.Parent = Frame
                        Library:RefreshLayout(Frame)

                        local Timeline = Instance.new("Frame")
                        Timeline.Name = "Timeline"
                        Timeline.Position = UDim2.new(0, 0, 1, -1)
                        Timeline.Size = UDim2.new(1, 0, 0, 1)
                        Timeline.BackgroundColor3 = Theme.Accent
                        Timeline.BorderSizePixel = 0
                        Timeline.ZIndex = 1003
                        Timeline.Parent = Frame

                        local Accent = Instance.new("Frame")
                        Accent.Name = "Accent bar"
                        Accent.Size = UDim2.new(0, 1, 1, 0)
                        Accent.BackgroundColor3 = Theme.Accent
                        Accent.BorderSizePixel = 0
                        Accent.ZIndex = 1003
                        Accent.Parent = Frame

                        local Item = {
                            Frame = Frame,
                            Timeline = Timeline,
                            Entered = false
                        }
                        table.insert(Notifications.Items, Sample and 1 or #Notifications.Items + 1, Item)

                        Frame:GetPropertyChangedSignal("AbsoluteSize"):Connect(function()
                            if Item.Entered then
                                Notifications:Layout()
                            end
                        end)

                        local Fade = CreateFade(Frame, true)
                        Fade(false, true)

                        Notifications:Layout()
                        local Target = Item.Target
                        Frame.Position = Notifications:GetHidden(Frame, Target)
                        Item.Move = Library:Animate(Frame, Tweens.Default, {
                            Position = Target
                        })
                        Fade(true)
                        Item.Entered = true

                        local LifetimeInfo = TweenInfo.new(Lifetime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out, Sample and -1 or 0)
                        Item.Progress = Library:Animate(Timeline, LifetimeInfo, {
                            Size = UDim2.new(0, 0, 0, 1)
                        })

                        function Item:Close()
                            if Item.Closed or not Frame.Parent then
                                return
                            end

                            Item.Closed = true
                            Item.Entered = false
                            for Index, Current in ipairs(Notifications.Items) do
                                if Current == Item then
                                    table.remove(Notifications.Items, Index)
                                    break
                                end
                            end
                            Notifications:Layout()

                            if Item.Move then
                                Item.Move:Cancel()
                            end
                            Item.Move = Library:Animate(Frame, Tweens.Default, {
                                Position = Notifications:GetHidden(Frame, Frame.Position)
                            })
                            Fade(false)

                            local Closing = Item.Move
                            Closing.Completed:Connect(function(State)
                                if State == Enum.PlaybackState.Completed then
                                    Frame:Destroy()
                                end
                            end)
                        end

                        if not Sample then
                            task.delay(Lifetime, Item.Close)
                        end

                        return Item
                    end

                    function Notifications:SetPreview(Value)
                        local Show = Value == true and Notifications.Enabled
                        if Show and not Notifications.Sample then
                            Notifications.Sample = Notifications:Send("example notification", 3, true)
                        elseif not Show and Notifications.Sample then
                            Notifications.Sample:Close()
                            Notifications.Sample = nil
                        end
                    end

                    function Notifications:SetEnabled(Value)
                        Notifications.Enabled = Value == true
                        Notifications:SetPreview(Window.Open)
                    end

                    local DragStart, StartPosition

                    InputHub.Began:Connect(function(Input, Processed)
                        local Sample = Notifications.Sample
                        if Processed or not Sample then
                            return
                        end
                        if Input.UserInputType ~= Enum.UserInputType.MouseButton1 and Input.UserInputType ~= Enum.UserInputType.Touch then
                            return
                        end

                        local Mouse = Input.Position
                        local Position, Size = Sample.Frame.AbsolutePosition, Sample.Frame.AbsoluteSize
                        if Mouse.X >= Position.X and Mouse.X <= Position.X + Size.X
                            and Mouse.Y >= Position.Y and Mouse.Y <= Position.Y + Size.Y then
                            DragStart = Mouse
                            StartPosition = Vector2.new(Sample.Frame.Position.X.Offset, Sample.Frame.Position.Y.Offset)
                        end
                    end)

                    InputHub.Changed:Connect(function(Input)
                        if not DragStart or (Input.UserInputType ~= Enum.UserInputType.MouseMovement and Input.UserInputType ~= Enum.UserInputType.Touch) then
                            return
                        end
                        local Delta = Input.Position - DragStart
                        Notifications.Position = StartPosition + Vector2.new(Delta.X, Delta.Y)
                        Notifications:Layout(true)
                    end)

                    InputHub.Ended:Connect(function(Input)
                        if Input.UserInputType == Enum.UserInputType.MouseButton1 or Input.UserInputType == Enum.UserInputType.Touch then
                            DragStart = nil
                        end
                    end)

                    return Notifications
                end
            end
        end
    end


    --Pages
    -- Every window has these, a script only adds its own tabs
    do
        Panels.Pages = {}

        -- the extensions page: lua files kept per game that add their own tab to the menu
        function Panels.Pages:Extensions(Window)
            local ExtensionsTab = Window:BuiltInTab({ Name = "extensions", Columns = 1 })

            local Theme = Themes.Default
            local ExtensionRuns = {}
            local ExtensionSavingTab
            local ExtensionEditorTab
            local ExtensionEditor
            local ExtensionList
            local ExtensionNameBox
            local ExtensionHeading
            local ExtensionHeadingEffect
            local ExtensionTitleBox
            local ExtensionEffectDropdown
            local ExtensionColor
            local ExtensionSecondColor
            local ExtensionLoadToggle

            local DefaultExtensionColor = Theme.Accent
            local DefaultSecondColor = Color3.fromRGB(255, 255, 255)
            local EffectItems = { "none", "glow", "outline", "rainbow", "pulse" }

            -- the file the editor is on, "" for one that was never saved. What you typed but didn't save waits in Drafts
            local NewItem = "new extension"
            local CurrentFile, SavedText = "", ""
            local Drafts = {}
            local ScriptPicker
            local EditorHeader
            local UpdateEditorTitle
            local OpenNewExtension

            local RefreshExtensionList
            local UnloadExtension
            local RunExtension
            local LoadExtensionIntoWorkspace
            local SaveCurrentExtension
            local ApplySectionStyle
            local ThemeAPI

            local function Trim(Value)
                return tostring(Value or ""):match("^%s*(.-)%s*$")
            end

            local function Notify(Message, Duration)
                Message = Trim(Message or "")
                if Message ~= "" then
                    Window:Notify(Message, Duration or 3)
                end
            end

            local function NormalizeConfig(Config)
                Config = Config or {}
                local Result = {}
                for Key, Value in Config do
                    Result[Key] = Value
                end

                local function Alias(Target, ...)
                    if Result[Target] ~= nil then
                        return
                    end
                    for _, Source in { ... } do
                        if Config[Source] ~= nil then
                            Result[Target] = Config[Source]
                            return
                        end
                    end
                end

                Alias("Name", "name")
                Alias("Default", "default")
                Alias("Min", "min", "minimum")
                Alias("Max", "max", "maximum")
                Alias("Callback", "callback")
                Alias("Items", "items", "options")
                Alias("Flag", "flag")
                Alias("Suffix", "suffix")
                Alias("Placeholder", "placeholder")
                Alias("Multi", "multi")
                Alias("Height", "height")
                Alias("Keybind", "keybind", "key")
                Alias("Mode", "mode")
                Alias("Text", "text")

                return Result
            end

            local function CreateSectionWrapper(Section, Record)
                local Entry = {
                    Section = Section,
                    Style = nil
                }
                if not Record.Sections then
                    Record.Sections = {}
                end
                table.insert(Record.Sections, Entry)

                local Wrapper = {
                    Section = Section,
                    Frame = Section.Frame,
                    Window = Section.Window,
                    Entry = Entry
                }

                function Wrapper:style(Config)
                    Entry.Style = Config
                    if Record.DefaultSectionStyle then
                        ApplySectionStyle(Section, Record.DefaultSectionStyle, Record)
                    end
                    ApplySectionStyle(Section, Config, Record)
                    return self
                end

                local function Track(Element)
                    if Element then
                        table.insert(Record.Elements, Element)
                        if Element.Flag then
                            table.insert(Record.Flags, Element.Flag)
                        end
                        if Element.KeyFlag then
                            table.insert(Record.Flags, Element.KeyFlag)
                        end
                        if Element.KeybindFlag then
                            table.insert(Record.Flags, Element.KeybindFlag)
                        end
                    end
                    return Element
                end

                function Wrapper:toggle(Config)
                    return Track(Section:Toggle(NormalizeConfig(Config)))
                end

                function Wrapper:button(Config)
                    return Track(Section:Button(NormalizeConfig(Config)))
                end

                function Wrapper:slider(Config)
                    return Track(Section:Slider(NormalizeConfig(Config)))
                end

                function Wrapper:range_slider(Config)
                    return Track(Section:RangeSlider(NormalizeConfig(Config)))
                end

                Wrapper.rangeslider = Wrapper.range_slider
                Wrapper.rangeSlider = Wrapper.range_slider

                function Wrapper:dropdown(Config)
                    return Track(Section:Dropdown(NormalizeConfig(Config)))
                end

                function Wrapper:textbox(Config)
                    return Track(Section:Textbox(NormalizeConfig(Config)))
                end

                function Wrapper:colorpicker(Config)
                    return Track(Section:Colorpicker(NormalizeConfig(Config)))
                end

                Wrapper.colorPicker = Wrapper.colorpicker

                function Wrapper:keybind(Config)
                    return Track(Section:Keybind(NormalizeConfig(Config)))
                end

                function Wrapper:list(Config)
                    return Track(Section:List(NormalizeConfig(Config)))
                end

                function Wrapper:label(Config)
                    local Normalized = NormalizeConfig(Config)
                    if Normalized.Name == nil then
                        Normalized.Name = Normalized.Text or ""
                    end
                    return Track(Section:Label(Normalized))
                end

                function Wrapper:preview(Config)
                    return Track(Section:Preview(NormalizeConfig(Config)))
                end

                return Wrapper
            end

            local function IsMetaKey(Key)
                local Normalized = Trim(tostring(Key or ""):lower()):gsub("%s+", " ")
                return Normalized == "title"
                    or Normalized == "effect"
                    or Normalized == "color"
                    or Normalized == "second color"
                    or Normalized == "second_color"
                    or Normalized == "secondary color"
                    or Normalized == "secondary_color"
                    or Normalized == "secondary"
                    or Normalized == "secondcolor"
                    or Normalized == "load"
                    or Normalized == "auto"
            end

            local function Unquote(Value)
                Value = Trim(Value)
                local Quoted = Value:match('^"(.*)"$') or Value:match("^'(.*)'$")
                return Quoted or Value
            end

            local function ColorToHex(Color)
                return string.format(
                    "#%02X%02X%02X",
                    math.floor(math.clamp(Color.R, 0, 1) * 255 + 0.5),
                    math.floor(math.clamp(Color.G, 0, 1) * 255 + 0.5),
                    math.floor(math.clamp(Color.B, 0, 1) * 255 + 0.5)
                )
            end

            local function ParseColor(Value, Default)
                Value = Trim(Value)
                if Value == "" then
                    return Default
                end

                local Hex = Value:match("#?(%x%x%x%x%x%x)")
                if Hex then
                    return Color3.fromRGB(tonumber(Hex:sub(1, 2), 16), tonumber(Hex:sub(3, 4), 16), tonumber(Hex:sub(5, 6), 16))
                end

                local R, G, B = Value:match("Color3%.fromRGB%(%s*(%d+)%s*,%s*(%d+)%s*,%s*(%d+)%s*%)")
                if not R then
                    R, G, B = Value:match("(%d+)%s*,%s*(%d+)%s*,%s*(%d+)")
                end
                if R then
                    return Color3.fromRGB(tonumber(R), tonumber(G), tonumber(B))
                end
                return Default
            end

            local ThemeTokenMeta = {
                __tostring = function(Token)
                    return "Theme." .. tostring(Token.__theme)
                end
            }

            local function ThemeToken(Key)
                if Themes:Get(Key) == nil then
                    return nil
                end
                return setmetatable({ __theme = Key, Key = Key }, ThemeTokenMeta)
            end

            ThemeAPI = (function()
                local API = {}
                for _, Field in Themes.Fields do
                    local Parts = {}
                    for Part in string.gmatch(Field.Key, "[^%.]+") do
                        table.insert(Parts, Part)
                    end

                    local Node = API
                    for Index = 1, #Parts - 1 do
                        if type(Node[Parts[Index]]) ~= "table" then
                            Node[Parts[Index]] = {}
                        end
                        Node = Node[Parts[Index]]
                    end
                    Node[Parts[#Parts]] = ThemeToken(Field.Key)
                end

                setmetatable(API, {
                    __call = function(_, Key)
                        if type(Key) == "table" and Key.__theme then
                            Key = Key.__theme
                        end
                        return Themes:Get(tostring(Key or ""))
                    end,
                    __index = function(_, Key)
                        if Key == "Get" then
                            return function(_, Name)
                                return Themes:Get(tostring(Name or ""))
                            end
                        elseif Key == "Token" then
                            return function(_, Name)
                                return ThemeToken(tostring(Name or ""))
                            end
                        elseif Key == "Fields" then
                            return Themes.Fields
                        end
                    end
                })

                return API
            end)()

            local function SetThemeBinding(Record, Object, Property, Token)
                if not Record then
                    return
                end
                Record.ThemeBindings = Record.ThemeBindings or {}
                for Index = #Record.ThemeBindings, 1, -1 do
                    local Binding = Record.ThemeBindings[Index]
                    if Binding.Object == Object and Binding.Property == Property then
                        table.remove(Record.ThemeBindings, Index)
                    end
                end
                if Token then
                    table.insert(Record.ThemeBindings, {
                        Object = Object,
                        Property = Property,
                        Token = Token
                    })
                end
            end

            local function ApplyProperties(Object, Properties, Record)
                if not Object or type(Properties) ~= "table" then
                    return
                end

                for Key, Value in Properties do
                    if Key == "Font" then
                        Key = "FontFace"
                    end

                    local Binding = nil
                    if type(Value) == "table" and Value.__theme then
                        Binding = Value.__theme
                        Value = Themes:Get(Binding) or Value
                    elseif type(Value) == "string" and (Key == "Color" or Key:match("Color3$")) then
                        local ThemeKey = Value:match("^@(.+)$") or Value:match("^[Tt]heme%.(.+)$") or Value
                        local ThemeColor = Themes:Get(ThemeKey)
                        if ThemeColor ~= nil then
                            Binding = ThemeKey
                            Value = ThemeColor
                        elseif not Object:IsA("UIGradient") then
                            local Current = Object[Key]
                            local Fallback = typeof(Current) == "Color3" and Current or Color3.new(1, 1, 1)
                            Value = ParseColor(Value, Fallback)
                        end
                    end

                    SetThemeBinding(Record, Object, Key, Binding)
                    Object[Key] = Value
                end
            end

            ApplySectionStyle = function(Section, Config, Record)
                if not Section or type(Config) ~= "table" then
                    return
                end

                local Targets = {
                    Section = Section.SectionFrame,
                    Frame = Section.SectionFrame,
                    SectionFrame = Section.SectionFrame,
                    Background = Section.SectionFrame,
                    Outline = Section.Outline,
                    SectionOutline = Section.SectionOutline,
                    Inline = Section.Inline,
                    SectionInline = Section.SectionInline,
                    Title = Section.Title,
                    TitleFrame = Section.Title,
                    TitleGradient = Section.TitleGradient,
                    TitleInline = Section.TitleInline,
                    TitleOutline = Section.TitleOutline,
                    TitleLabel = Section.TitleLabel,
                    TitleLabelOutline = Section.TitleLabelOutline,
                    TitleLabelPadding = Section.TitleLabelPadding,
                    Elements = Section.Elements,
                    ElementsLayout = Section.ElementsLayout,
                    Padding = Section.Padding
                }

                for Key, Value in Config do
                    if type(Value) == "table" and Targets[Key] then
                        ApplyProperties(Targets[Key], Value, Record)
                    elseif type(Value) ~= "function" and not Targets[Key] then
                        ApplyProperties(Section.SectionFrame, { [Key] = Value }, Record)
                    end
                end
            end

            local TabStyleAliases = {
                hover = "Hover",
                mouseenter = "Hover",
                leave = "Leave",
                mouseleave = "Leave",
                selected = "Selected",
                select = "Selected",
                unselected = "Unselected",
                unselect = "Unselected",
                deselect = "Unselected",
                click = "Click",
                clicked = "Click"
            }

            local function ApplyTabStyle(Extension, SubTab, Config, Record)
                if not SubTab or type(Config) ~= "table" then
                    return
                end

                local Owner = SubTab.Owner
                local Targets = {
                    Tab = SubTab,
                    Title = SubTab.Title,
                    TitleLabel = SubTab.Title,
                    TitleOutline = SubTab.TitleOutline,
                    Outline = SubTab.TitleOutline,
                    Button = SubTab.Button,
                    TabButton = SubTab.Button,
                    Hit = SubTab.Hit,
                    Selection = SubTab.Selection,
                    SelectionFrame = SubTab.Selection,
                    SelectionGradient = Owner and Owner.SubtabSelectionGradient,
                    SelectionInline = Owner and Owner.SubtabSelectionInline,
                    SelectionOutline = Owner and Owner.SubtabSelectionOutline,
                    Group = Owner and Owner.SubtabGroup,
                    List = Owner and Owner.SubtabList
                }

                if Record and Record.TabStyleDisconnects then
                    for _, Disconnect in Record.TabStyleDisconnects do
                        pcall(Disconnect)
                    end
                end
                local Disconnects = {}
                if Record then
                    Record.TabStyleDisconnects = Disconnects
                end

                for Key, Value in Config do
                    local EventName = TabStyleAliases[tostring(Key):lower()]
                    if EventName and type(Value) == "function" then
                        local Disconnect = SubTab:On(EventName, function(Context, ...)
                            Context.Extension = Extension
                            return Value(Context, Extension, ...)
                        end)
                        table.insert(Disconnects, Disconnect)
                    elseif type(Value) == "table" and Targets[Key] then
                        ApplyProperties(Targets[Key], Value, Record)
                    elseif type(Value) ~= "function" and not EventName then
                        ApplyProperties(SubTab.Title, { [Key] = Value }, Record)
                    end
                end
            end

            local function ParseMetadata(Source)
                local Metadata = {
                    Title = "",
                    Effect = "none",
                    Color = DefaultExtensionColor,
                    SecondColor = DefaultSecondColor,
                    Load = false
                }

                for RawLine in (tostring(Source or "") .. "\n"):gmatch("(.-)\n") do
                    local Line = RawLine:gsub("\r$", "")
                    local Key, Value = Line:match("^%s*%-%-%s*([%a_][%a_%s]-)%s*=%s*(.-)%s*$")
                    if Key then
                        local Normalized = Trim(Key:lower()):gsub("%s+", " ")
                        Value = Unquote(Value)
                        if Normalized == "title" then
                            Metadata.Title = Value
                        elseif Normalized == "effect" then
                            Metadata.Effect = Value ~= "" and Value or "none"
                        elseif Normalized == "color" then
                            Metadata.Color = ParseColor(Value, DefaultExtensionColor)
                        elseif
                            Normalized == "second color"
                            or Normalized == "second_color"
                            or Normalized == "secondary color"
                            or Normalized == "secondary_color"
                            or Normalized == "secondary"
                            or Normalized == "secondcolor"
                        then
                            Metadata.SecondColor = ParseColor(Value, DefaultSecondColor)
                        elseif Normalized == "load" or Normalized == "auto" then
                            Metadata.Load = Value:lower() == "true"
                        end
                    end
                end

                return Metadata
            end

            local function StripMetadata(Source)
                local Lines = {}
                for RawLine in (tostring(Source or "") .. "\n"):gmatch("(.-)\n") do
                    local Line = RawLine:gsub("\r$", "")
                    local Key = Line:match("^%s*%-%-%s*([%a_][%a_%s]-)%s*=")
                    if not (Key and IsMetaKey(Key)) then
                        Lines[#Lines + 1] = Line
                    end
                end

                local Body = table.concat(Lines, "\n")
                while true do
                    local Trimmed = Body:gsub("^[ \t]*\r?\n", "", 1)
                    if Trimmed == Body then
                        break
                    end
                    Body = Trimmed
                end
                return Body
            end

            local function BuildExtensionSource(Source, Metadata)
                local Header = {
                    '-- title = "' .. (Trim(Metadata.Title or ""):gsub('[\r\n"]', "'")) .. '"',
                    '-- effect = "' .. (Trim(Metadata.Effect or "none"):gsub('[\r\n"]', "'")) .. '"',
                    '-- color = "' .. ColorToHex(Metadata.Color or DefaultExtensionColor) .. '"',
                    '-- second color = "' .. ColorToHex(Metadata.SecondColor or DefaultSecondColor) .. '"'
                }
                if Metadata.Load then
                    Header[#Header + 1] = "-- load = true"
                end

                local Body = StripMetadata(Source)
                local Text = table.concat(Header, "\n")
                if Body ~= "" then
                    Text = Text .. "\n\n" .. Body
                end
                return Text
            end

            local function GetLookFields()
                local Effect = ExtensionEffectDropdown:Get() or "none"
                local Color = ExtensionColor:Get()
                local SecondColor = ExtensionSecondColor:Get()
                return {
                    Title = Trim(ExtensionTitleBox:Get()),
                    Effect = Effect,
                    Color = Color or DefaultExtensionColor,
                    SecondColor = SecondColor or DefaultSecondColor,
                    Load = ExtensionLoadToggle:Get() == true
                }
            end

            local function ApplyTabEffect(Record, Look)
                if Look.Effect == "none" then
                    if Record.Effect then
                        Record.Effect:Destroy()
                        Record.Effect = nil
                        Record.SubTab.Title.TextColor3 = Record.SubTab.Selected and Theme.Text.Normal or Theme.Text.Unselected
                    end
                    return
                end
                Record.Effect = Record.Effect or Library:TextEffect(Record.SubTab.Title)
                Record.Effect:Set(Look.Effect, Look.Color, Look.SecondColor)
            end

            local function UpdateLookHeading()
                if not (ExtensionHeadingEffect and ExtensionLoadToggle) then
                    return
                end

                local Look = GetLookFields()
                local Title = Look.Title
                if Title == "" then
                    Title = Trim(ExtensionNameBox:Get())
                end
                ExtensionHeading:Set(Title ~= "" and Title or "extension", false)
                ExtensionHeadingEffect:Set(Look.Effect, Look.Color, Look.SecondColor)
            end

            -- Preview the look, and push it straight to the extension's tab when it is running
            local function UpdateLook()
                UpdateLookHeading()

                local Key = Trim(ExtensionNameBox:Get())
                local Record = ExtensionRuns[Key]
                if Record and ExtensionLoadToggle then
                    local Look = GetLookFields()
                    Record.Title = Look.Title ~= "" and Look.Title or Key
                    Record.SubTab.Title.Text = Record.Title
                    ApplyTabEffect(Record, Look)
                end
            end

            local function SetLookFields(Metadata)
                Metadata = Metadata or {}
                ExtensionTitleBox:Set(Metadata.Title or "", false)

                local Effect = Metadata.Effect or "none"
                if not table.find(EffectItems, Effect) then
                    Effect = "none"
                end
                ExtensionEffectDropdown:Set(Effect, false)
                ExtensionColor:Set(Metadata.Color or DefaultExtensionColor, false)
                ExtensionSecondColor:Set(Metadata.SecondColor or DefaultSecondColor, false)
                ExtensionLoadToggle:Set(Metadata.Load == true, true)
                UpdateLookHeading()
            end

            local function DefaultExtensionSource()
                return [=[
local main = extension:section("ui elements", "left")

main:label({ Name = "label: plain text" })

main:toggle({
    Name = "toggle",
    Default = true,
    Callback = function(value)
        print("toggle", value)
    end
})

main:slider({
    Name = "slider",
    Min = 0,
    Max = 100,
    Default = 50,
    Suffix = "%",
    Callback = function(value)
        print("slider", value)
    end
})

main:range_slider({
    Name = "range slider",
    Min = 0,
    Max = 100,
    Default = { 25, 75 },
    Suffix = "%",
    Callback = function(low, high)
        print("range", low, high)
    end
})

main:dropdown({
    Name = "dropdown",
    Items = { "option one", "option two", "option three" },
    Default = "option one",
    Callback = function(value)
        print("dropdown", value)
    end
})

main:textbox({
    Name = "textbox",
    Placeholder = "type something",
    Callback = function(value)
        print("textbox", value)
    end
})

main:colorpicker({
    Name = "colorpicker",
    Default = Color3.fromRGB(204, 204, 255),
    Callback = function(color)
        print("color", color)
    end
})

main:keybind({
    Name = "keybind",
    Default = Enum.KeyCode.E,
    Callback = function(key)
        print("keybind", key)
    end
})

main:list({
    Name = "list",
    Items = { "alpha", "beta", "gamma" },
    Default = "alpha",
    Height = 70,
    Callback = function(value)
        print("list", value)
    end
})

local buttons = main:button({
    Name = "button",
    Callback = function()
        extension.Window:Notify("button clicked", 2)
    end
})
buttons:Add({
    Name = "second button",
    Callback = function()
        extension.Window:Notify("second button clicked", 2)
    end
})

main:preview({
    Title = "Player"
})

local themeDemo = extension:section("theme + animation", "right")
themeDemo:style({
    Section = { BackgroundColor3 = Theme.Backgrounds.Second },
    Title = { BackgroundColor3 = Theme.Outline.In },
    TitleLabel = { TextColor3 = Theme.Text.Normal },
    TitleOutline = { Color = Theme.Outline.Out }
})
themeDemo:label({ Name = "theme tokens update when the theme changes" })
themeDemo:label({ Name = "style a section with group:style({...})" })
themeDemo:label({ Name = "style the tab with extension:tab({...})" })

extension:tab({
    Title = { TextColor3 = Theme.Text.Normal },
    Hover = function(ctx)
        extension:tween(ctx.Title, { TextTransparency = 0.25 }, TweenInfo.new(0.12))
    end,
    Leave = function(ctx)
        extension:tween(ctx.Title, { TextTransparency = 0 }, TweenInfo.new(0.12))
    end,
    Selected = function(ctx)
        extension:tween(ctx.Title, { TextColor3 = Theme.Accent }, TweenInfo.new(0.12))
    end,
    Unselected = function(ctx)
        extension:tween(ctx.Title, { TextColor3 = Theme.Text.Unselected }, TweenInfo.new(0.12))
    end
})
]=]
            end

            local function KeepDraft()
                local Text = ExtensionEditor:Get()
                Drafts[CurrentFile] = Text ~= SavedText and Text or nil
            end

            UpdateEditorTitle = function()
                local Name = Trim(ExtensionNameBox:Get())
                if Name == "" then
                    EditorHeader.Text = "editing " .. NewItem .. " (not saved)"
                    return
                end
                local Saved = Name == CurrentFile and ExtensionEditor:Get() == SavedText
                EditorHeader.Text = "editing " .. Name .. ".lua" .. (Saved and "" or " (not saved)")
            end

            local function ShowFile(Name, Saved)
                CurrentFile, SavedText = Name, Saved
                ScriptPicker:Set(Name ~= "" and Name .. ".lua" or NewItem, false)
                if Name ~= "" then
                    ExtensionList:Set(Name, false)
                end
                UpdateEditorTitle()
            end

            local function ForgetFile(Name)
                Drafts[Name] = nil
                if CurrentFile == Name then
                    CurrentFile, SavedText = "", ExtensionEditor:Get()
                end
            end

            local function ClearWorkspace()
                KeepDraft()
                Drafts[""] = nil
                local Source = DefaultExtensionSource()
                ExtensionNameBox:Set("", false)
                ExtensionEditor:Set(Source, false)
                SetLookFields({
                    Title = "",
                    Effect = "none",
                    Color = DefaultExtensionColor,
                    SecondColor = DefaultSecondColor,
                    Load = false
                })
                ShowFile("", Source)
            end

            ExtensionSavingTab = ExtensionsTab:SubTab({ Name = "loading and saving", Columns = 2 })
            do
                local SavingSubTab = ExtensionSavingTab
                local ExtensionsSection = SavingSubTab:Section({ Name = "extensions", Column = 1 })
                ExtensionList = ExtensionsSection:List({
                    Name = "saved extensions",
                    Items = {},
                    Height = 118,
                    Callback = function(Value)
                        if Value and LoadExtensionIntoWorkspace(Value) then
                            Notify("loaded " .. Value)
                        end
                    end
                })

                local ManageSection = SavingSubTab:Section({ Name = "manage", Column = 1 })
                ExtensionNameBox = ManageSection:Textbox({
                    Name = "name",
                    Placeholder = "extension name",
                    Callback = function()
                        UpdateLookHeading()
                        UpdateEditorTitle()
                    end
                })

                local SaveRunButtons = ManageSection:Button({
                    Name = "save",
                    Callback = function()
                        SaveCurrentExtension()
                    end
                })
                SaveRunButtons:Add({
                    Name = "run",
                    Callback = function()
                        local Name = Trim(ExtensionNameBox:Get())
                        if Name == "" then
                            Name = ExtensionList:Get() or ""
                        end

                        local Source
                        if Name ~= "" then
                            Source = Library:ExtensionFile("Read", Name)
                        end
                        local FromDisk = type(Source) == "string"
                        if not FromDisk then
                            Source = BuildExtensionSource(ExtensionEditor:Get(), GetLookFields())
                        end

                        local Success, Result = RunExtension(Name, nil, Source)
                        if Success then
                            if not FromDisk then
                                ExtensionNameBox:Set(Result, false)
                                UpdateEditorTitle()
                            end
                            Notify("running " .. Result)
                        else
                            Notify("error: " .. tostring(Result))
                        end
                    end
                })

                local EditUnloadButtons = ManageSection:Button({
                    Name = "edit",
                    Callback = function()
                        local Name = Trim(ExtensionNameBox:Get())
                        if Name == "" then
                            Name = ExtensionList:Get() or ""
                        end

                        if Name == "" then
                            Notify("select an extension")
                            return
                        end

                        LoadExtensionIntoWorkspace(Name)
                        ExtensionEditorTab:SetSelected(true)
                        task.spawn(function()
                            RunService.RenderStepped:Wait()
                            RunService.RenderStepped:Wait()
                            if ExtensionsTab.SelectedSubTab == ExtensionEditorTab then
                                ExtensionEditorTab:SetSelected(true)
                            end
                        end)
                        Notify("editing " .. Name)
                    end
                })
                EditUnloadButtons:Add({
                    Name = "unload",
                    Callback = function()
                        local Name = Trim(ExtensionNameBox:Get())
                        if Name == "" then
                            Name = ExtensionList:Get() or ""
                        end
                        if Name ~= "" and UnloadExtension(Name) then
                            Notify("unloaded " .. Name)
                        else
                            Notify("not running")
                        end
                    end
                })

                local DeleteRefreshButtons = ManageSection:Button({
                    Name = "delete",
                    Callback = function()
                        local Name = Trim(ExtensionNameBox:Get())
                        if Name == "" then
                            Name = ExtensionList:Get() or ""
                        end

                        if Name ~= "" and Library:ExtensionFile("Delete", Name) then
                            UnloadExtension(Name)
                            ForgetFile(Name)
                            local _, NextName = RefreshExtensionList()
                            if NextName then
                                LoadExtensionIntoWorkspace(NextName)
                                Notify("deleted " .. Name)
                            else
                                ClearWorkspace()
                                Notify("this game has no extensions")
                            end
                        else
                            Notify("select a saved extension")
                        end
                    end
                })
                DeleteRefreshButtons:Add({
                    Name = "refresh",
                    Callback = function()
                        local _, Name = RefreshExtensionList()
                        if Name then
                            LoadExtensionIntoWorkspace(Name, true)
                            Notify("refreshed")
                        else
                            ClearWorkspace()
                            Notify("this game has no extensions")
                        end
                    end
                })

                local LookSection = SavingSubTab:Section({ Name = "look", Column = 2 })
                ExtensionHeading = LookSection:Label({
                    Name = "extension"
                })
                ExtensionHeading.Frame.Size = UDim2.new(1, 0, 0, 20)
                ExtensionHeading.Title.FontFace = Assets.Fonts.Bold
                ExtensionHeading.Title.TextColor3 = Theme.Accent
                ExtensionHeading.Title.TextSize = 15
                ExtensionHeading.Title:FindFirstChildOfClass("UIStroke").Thickness = 2
                ExtensionHeadingEffect = Library:TextEffect(ExtensionHeading.Title)

                ExtensionTitleBox = LookSection:Textbox({
                    Name = "title",
                    Placeholder = "title",
                    Callback = UpdateLook
                })
                ExtensionEffectDropdown = LookSection:Dropdown({
                    Name = "effect",
                    Items = EffectItems,
                    Default = "none",
                    Callback = UpdateLook
                })
                ExtensionColor = LookSection:Colorpicker({
                    Name = "color",
                    Default = DefaultExtensionColor,
                    Rainbow = false,
                    Callback = UpdateLook
                })
                ExtensionSecondColor = LookSection:Colorpicker({
                    Name = "second color",
                    Default = DefaultSecondColor,
                    Rainbow = false,
                    Callback = UpdateLook
                })
                ExtensionLoadToggle = LookSection:Toggle({
                    Name = "load by itself",
                    Default = false
                })
                LookSection:Label({
                    Name = "press save to keep it"
                })
            end

            ExtensionEditorTab = ExtensionsTab:SubTab({ Name = "editor", Columns = 1 })
            do
                local EditorSubTab = ExtensionEditorTab
                local EditorSection = EditorSubTab:Section({ Name = "editor", Column = 1 })
                EditorHeader = EditorSection.TitleLabel

                ScriptPicker = EditorSection:Dropdown({
                    Name = "script",
                    Items = { NewItem },
                    Inline = true,
                    Callback = function(Value)
                        if Value == NewItem then
                            if CurrentFile ~= "" then
                                OpenNewExtension()
                            end
                        elseif not LoadExtensionIntoWorkspace(Value:sub(1, -5)) then
                            Notify("could not open " .. Value)
                            RefreshExtensionList()
                            ScriptPicker:Set(CurrentFile ~= "" and CurrentFile .. ".lua" or NewItem, false)
                        end
                    end
                })

                local EditorButtons = EditorSection:Button({
                    Name = "run",
                    Callback = function()
                        local Source = BuildExtensionSource(ExtensionEditor:Get(), GetLookFields())
                        local Name = Trim(ExtensionNameBox:Get())
                        local Success, Result = RunExtension(Name, nil, Source)
                        if Success then
                            ExtensionNameBox:Set(Result, false)
                            UpdateEditorTitle()
                            Notify("running " .. Result)
                        else
                            Notify("error: " .. tostring(Result))
                        end
                    end
                })
                EditorButtons:Add({
                    Name = "save",
                    Callback = function()
                        SaveCurrentExtension()
                    end
                })
                EditorButtons:Add({
                    Name = "new",
                    Callback = function()
                        ClearWorkspace()
                        Notify("new extension")
                    end
                })

                local TextButtons = EditorSection:Button({
                    Name = "select all",
                    Callback = function()
                        ExtensionEditor:SelectAll()
                        Notify("selected all")
                    end
                })
                TextButtons:Add({
                    Name = "copy all",
                    Callback = function()
                        if ExtensionEditor:CopyAll() then
                            Notify("copied all")
                        else
                            Notify("copy failed")
                        end
                    end
                })

                ExtensionEditor = EditorSection:Editor({
                    Name = "lua",
                    Height = 250,
                    Placeholder = "-- extension code",
                    Callback = function()
                        UpdateEditorTitle()
                    end
                })
            end

            -- Goes back to the new one you were writing, if there is one
            OpenNewExtension = function()
                KeepDraft()
                local Draft = Drafts[""]
                ClearWorkspace()
                if Draft then
                    ExtensionEditor:Set(Draft, false)
                    SetLookFields(ParseMetadata(Draft))
                    UpdateEditorTitle()
                end
            end

            local function RefreshThemeBindings()
                for _, Record in ExtensionRuns do
                    for _, Binding in Record.ThemeBindings or {} do
                        if Binding.Object and Binding.Object.Parent then
                            local Value = Themes:Get(Binding.Token)
                            if Value ~= nil then
                                pcall(function()
                                    Binding.Object[Binding.Property] = Value
                                end)
                            end
                        end
                    end
                end
            end

            Themes:OnChange(RefreshThemeBindings)

            -- An untouched color follows the accent
            Themes:OnChange(function()
                local Previous = DefaultExtensionColor
                DefaultExtensionColor = Theme.Accent
                if ExtensionColor.Color == Previous and Previous ~= DefaultExtensionColor then
                    ExtensionColor:Set(DefaultExtensionColor)
                end
            end)

            UnloadExtension = function(Key)
                local Record = ExtensionRuns[Key]
                if not Record then
                    return false
                end
                ExtensionRuns[Key] = nil

                for _, Element in Record.Elements do
                    if Element and Element.Window and Element.Window.Keybinds and Element.GetKeybind then
                        pcall(function()
                            Element.Window.Keybinds:Remove(Element)
                        end)
                    end
                end
                for _, Flag in Record.Flags do
                    Components[Flag] = nil
                    Flags[Flag] = nil
                end
                for _, Cleanup in Record.Cleanups do
                    pcall(Cleanup)
                end

                if Record.Effect then
                    Record.Effect:Destroy()
                end

                local SubTab = Record.SubTab
                if SubTab then
                    local WasSelected = ExtensionsTab.SelectedSubTab == SubTab
                    for Index, Other in ExtensionsTab.SubTabs do
                        if Other == SubTab then
                            table.remove(ExtensionsTab.SubTabs, Index)
                            break
                        end
                    end
                    if ExtensionsTab.SelectedSubTab == SubTab then
                        ExtensionsTab.SelectedSubTab = ExtensionSavingTab
                    end
                    if SubTab.ContentTween then
                        SubTab.ContentTween:Cancel()
                    end
                    if SubTab.Content then
                        SubTab.Content:Destroy()
                    end
                    if SubTab.Button then
                        SubTab.Button:Destroy()
                    end
                    if WasSelected and ExtensionSavingTab then
                        ExtensionSavingTab:SetSelected(true)
                        task.spawn(function()
                            RunService.RenderStepped:Wait()
                            RunService.RenderStepped:Wait()
                            if ExtensionsTab.SelectedSubTab == ExtensionSavingTab then
                                ExtensionSavingTab:SetSelected(true)
                            end
                        end)
                    end
                end

                return true
            end

            RunExtension = function(Key, Title, Source)
                Key = Trim(Key)
                Source = tostring(Source or "")
                local Metadata = ParseMetadata(Source)
                local MetaTitle = Trim(Metadata.Title or "")
                if Key == "" then
                    Key = MetaTitle ~= "" and MetaTitle or "extension"
                end
                local DisplayName = Title or (MetaTitle ~= "" and MetaTitle or nil) or Key

                UnloadExtension(Key)

                local ExtSubTab = ExtensionsTab:SubTab({ Name = DisplayName, Columns = 2 })
                local Record = {
                    Key = Key,
                    Title = DisplayName,
                    SubTab = ExtSubTab,
                    Elements = {},
                    Flags = {},
                    Cleanups = {},
                    Sections = {},
                    TabStyleDisconnects = {},
                    ThemeBindings = {}
                }
                ExtensionRuns[Key] = Record

                local Extension = {
                    Name = DisplayName,
                    Key = Key,
                    Window = Window,
                    SubTab = ExtSubTab,
                    Tab = ExtSubTab,
                    Fonts = Assets.Fonts,
                    Theme = ThemeAPI,
                    Effect = Metadata.Effect,
                    Color = Metadata.Color,
                    SecondColor = Metadata.SecondColor,
                    AutoLoad = Metadata.Load
                }

                function Extension:tween(Object, Properties, Info)
                    if typeof(Properties) == "TweenInfo" then
                        Properties, Info = Info, Properties
                    end
                    local Resolved = {}
                    for Key, Value in Properties or {} do
                        if type(Value) == "table" and Value.__theme then
                            Value = Themes:Get(Value.__theme) or Value
                        elseif type(Value) == "string" and (Key == "Color" or Key:match("Color3$")) then
                            local ThemeKey = Value:match("^@(.+)$") or Value:match("^[Tt]heme%.(.+)$") or Value
                            local ThemeColor = Themes:Get(ThemeKey)
                            if ThemeColor ~= nil then
                                Value = ThemeColor
                            else
                                local Current = Object and Object[Key]
                                local Fallback = typeof(Current) == "Color3" and Current or Color3.new(1, 1, 1)
                                Value = ParseColor(Value, Fallback)
                            end
                        end
                        Resolved[Key] = Value
                    end
                    return Library:Animate(Object, Info or Tweens.Default, Resolved)
                end

                Extension.animate = Extension.tween

                function Extension:on(Event, Callback)
                    if type(Callback) ~= "function" then
                        return function() end
                    end
                    return ExtSubTab:On(Event, function(Context, ...)
                        Context.Extension = Extension
                        return Callback(Context, Extension, ...)
                    end)
                end

                function Extension:tab(Config)
                    ApplyTabStyle(Extension, ExtSubTab, Config, Record)
                    return Extension
                end

                function Extension:groupbox(Config)
                    Record.DefaultSectionStyle = Config
                    for _, Entry in Record.Sections do
                        if Record.DefaultSectionStyle then
                            ApplySectionStyle(Entry.Section, Record.DefaultSectionStyle, Record)
                        end
                        if Entry.Style then
                            ApplySectionStyle(Entry.Section, Entry.Style, Record)
                        end
                    end
                    return Extension
                end

                Extension.sectionStyle = Extension.groupbox

                function Extension:theme(Config)
                    Config = Config or {}
                    local TabConfig = Config.Tab or Config.SubTab or Config.Tabs
                    if type(TabConfig) == "table" then
                        Extension:tab(TabConfig)
                    end
                    local SectionConfig = Config.Section or Config.Sections or Config.Groupbox or Config.GroupBox or Config.Group
                    if type(SectionConfig) == "table" then
                        Extension:groupbox(SectionConfig)
                    end
                    return Extension
                end

                function Extension:section(SectionName, Side)
                    local Column = 1
                    if Side == "right" or Side == "Right" or Side == 2 or Side == "2" or Side == "column 2" then
                        Column = 2
                    end
                    local Section = ExtSubTab:Section({ Name = tostring(SectionName or "section"), Column = Column })
                    local Wrapper = CreateSectionWrapper(Section, Record)
                    if Record.DefaultSectionStyle then
                        ApplySectionStyle(Section, Record.DefaultSectionStyle, Record)
                    end
                    return Wrapper
                end

                function Extension:onUnload(Callback)
                    if type(Callback) == "function" then
                        table.insert(Record.Cleanups, Callback)
                    end
                end

                local Wrapped = "local extension = ...\nlocal Extension = extension\nlocal Theme = extension.Theme\n" .. Source
                local Loader, CompileError = loadstring(Wrapped, "=" .. DisplayName)
                if not Loader then
                    UnloadExtension(Key)
                    return false, CompileError
                end

                local Success, ExecuteError = pcall(Loader, Extension)
                if not Success then
                    UnloadExtension(Key)
                    return false, ExecuteError
                end

                ApplyTabEffect(Record, Metadata)
                ExtSubTab:SetSelected(true)
                task.spawn(function()
                    RunService.RenderStepped:Wait()
                    RunService.RenderStepped:Wait()
                    if ExtensionsTab.SelectedSubTab == ExtSubTab then
                        ExtSubTab:SetSelected(true)
                    end
                end)

                return true, Key, DisplayName
            end

            LoadExtensionIntoWorkspace = function(Name, FromDisk)
                Name = Trim(Name)
                if Name == "" then
                    return false
                end

                local Source = Library:ExtensionFile("Read", Name)
                if type(Source) ~= "string" then
                    return false
                end

                KeepDraft()
                local Text = not FromDisk and Drafts[Name] or Source
                ExtensionNameBox:Set(Name, false)
                ExtensionEditor:Set(Text, false)
                SetLookFields(ParseMetadata(Text))
                ShowFile(Name, Source)
                return true
            end

            SaveCurrentExtension = function()
                local Name = Trim(ExtensionNameBox:Get())
                local Look = GetLookFields()
                if Name == "" then
                    Name = Trim(Look.Title)
                end
                if Name == "" then
                    Notify("name required")
                    return false
                end

                local Source = BuildExtensionSource(ExtensionEditor:Get(), Look)
                if not Library:ExtensionFile("Save", Name, Source) then
                    Notify("could not save")
                    return false
                end

                ExtensionNameBox:Set(Name, false)
                ExtensionEditor:Set(Source, false)
                RefreshExtensionList(Name)
                SetLookFields(Look)
                Drafts[CurrentFile], Drafts[Name] = nil, nil
                ShowFile(Name, Source)
                Notify("saved " .. Name)
                return true
            end

            RefreshExtensionList = function(SelectName)
                local Names = Library:ExtensionFile("List")
                ExtensionList:SetItems(Names)

                local Files = { NewItem }
                for _, File in Names do
                    table.insert(Files, File .. ".lua")
                end
                ScriptPicker:SetItems(Files)

                local Current = ExtensionList:Get()
                local Name
                if SelectName and table.find(Names, SelectName) then
                    Name = SelectName
                elseif Current and table.find(Names, Current) then
                    Name = Current
                elseif Names[1] then
                    Name = Names[1]
                end

                if Name then
                    ExtensionList:Set(Name, false)
                end
                return Names, Name
            end

            ExtensionSavingTab:SetSelected(true)

            local _, InitialName = RefreshExtensionList()
            if InitialName then
                LoadExtensionIntoWorkspace(InitialName)
            else
                ClearWorkspace()
            end

            -- After the script has added its own tabs
            task.defer(function()
                local AutoNames = Library:ExtensionFile("List")
                for _, AutoName in AutoNames do
                    local Source = Library:ExtensionFile("Read", AutoName)
                    if type(Source) == "string" and ParseMetadata(Source).Load then
                        RunExtension(AutoName, nil, Source)
                    end
                end
            end)

            -- what an extension left behind goes away with the menu
            Window.ScreenGui.Destroying:Connect(function()
                for _, Record in ExtensionRuns do
                    for _, Cleanup in Record.Cleanups do
                        pcall(Cleanup)
                    end
                    if Record.Effect then
                        Record.Effect:Destroy()
                    end
                end
                table.clear(ExtensionRuns)
            end)
        end

        -- saved configs, the theme page and the menu's own options
        -- configs are kept per game, themes are the same in every game (spectralhook/themes)
        function Panels.Pages:Configs(Window)
            local Tab, SubTab, Section, Color
            local NameBox, Names, ConfigList, AutoList, ManageButtons, ConfigActions, ThemeList

            Tab = Window:BuiltInTab({ Name = "configs" })
            do
                SubTab = Tab:SubTab({ Name = "configs" })
                do
                    Names = Library:Config("List")

                    local function AutoItems()
                        local Items = Library:Config("List")
                        table.insert(Items, 1, "none")
                        return Items
                    end

                    Section = SubTab:Section({ Name = "configs", Column = 1 })
                    do
                        ConfigList = Section:List({
                            Name = "configs",
                            Items = Names,
                            Default = Names[1],
                            Height = 118,
                            Callback = function(Value)
                                NameBox:Set(Value, false)
                            end
                        })
                    end

                    Section = SubTab:Section({ Name = "manage", Column = 2 })
                    do
                        NameBox = Section:Textbox({
                            Name = "Config name",
                            Placeholder = "config name"
                        })
                        if Names[1] then
                            NameBox:Set(Names[1], false)
                        end

                        ManageButtons = Section:Button({
                            Name = "Create",
                            Callback = function()
                                local ConfigName = NameBox:Get()
                                if Library:Config("New", ConfigName) then
                                    local NewNames = Library:Config("List")
                                    ConfigList:SetItems(NewNames)
                                    AutoList:SetItems(AutoItems())
                                    ConfigList:Set(ConfigName, false)
                                    NameBox:Set(ConfigName, false)
                                end
                            end
                        })
                        do
                            ManageButtons:Add({
                                Name = "Delete",
                                Callback = function()
                                    if Library:Config("Delete", NameBox:Get()) then
                                        local NewNames = Library:Config("List")
                                        ConfigList:SetItems(NewNames)
                                        AutoList:SetItems(AutoItems())
                                        if not Library:GetAutoConfig() then
                                            Library:SetAutoConfig(nil)
                                        end
                                        local NextName = NewNames[1]
                                        if NextName then
                                            ConfigList:Set(NextName, false)
                                            NameBox:Set(NextName, false)
                                        else
                                            NameBox:Set("", false)
                                        end
                                    end
                                end
                            })
                        end

                        ConfigActions = Section:Button({
                            Name = "Load",
                            Callback = function()
                                Library:Config("Load", NameBox:Get())
                            end
                        })
                        do
                            ConfigActions:Add({
                                Name = "Save",
                                Callback = function()
                                    Library:Config("Save", NameBox:Get())
                                end
                            })
                        end

                        AutoList = Section:Dropdown({
                            Name = "autoload",
                            Items = AutoItems(),
                            Default = Library:GetAutoConfig() or "none",
                            Inline = true,
                            Callback = function(Value)
                                Library:SetAutoConfig(Value ~= "none" and Value or nil)
                            end
                        })
                        -- Configs can also be put in the folder by hand
                        local OpenAutoList = AutoList.Open
                        function AutoList:Open()
                            AutoList:SetItems(AutoItems())
                            OpenAutoList(AutoList)
                        end

                        Library:RunAutoConfig(Window, function(Name)
                            ConfigList:Set(Name, false)
                            NameBox:Set(Name, false)
                            Window:Notify("loaded " .. Name, 3)
                        end)
                    end
                end

                SubTab = Tab:SubTab({ Name = "theme" })
                do
                    Section = SubTab:Section({ Name = "colors", Column = 1 })
                    do
                        for _, Field in Themes.Fields do
                            local Key = Field.Key
                            local Flag = "Theme_" .. Key

                            Color = Section:Colorpicker({
                                Name = Field.Name,
                                Default = Themes:Get(Key),
                                Flag = Flag,
                                Callback = function(Value)
                                    -- A rainbow is part of the theme, so it's still that one
                                    local Current = Themes.Current
                                    Themes:SetColor(Key, Value)
                                    if Themes.Pickers[Key].Rainbow then
                                        Themes.Current = Current
                                    end
                                end
                            })
                            Themes.Pickers[Key] = Color
                            Color:LoadRainbow(Themes.Rainbows[Key])
                            Components[Flag] = {
                                Get = function()
                                    return Themes:Hex(Themes:Get(Key))
                                end,
                                Set = function(Value)
                                    local NewColor = type(Value) == "string" and Themes:FromHex(Value) or Value
                                    if typeof(NewColor) == "Color3" then
                                        Themes:SetColor(Key, NewColor)
                                    end
                                end
                            }
                        end
                    end

                    do
                        local DefaultList, ThemeName
                        local SelectedTheme = "default"

                        -- Both lists share one selection, so export always uses the theme picked last
                        local function SelectTheme(Name)
                            SelectedTheme = Name
                            if Library:IsDefaultTheme(Name) then
                                DefaultList:Set(Name, false)
                                ThemeList:Clear()
                                ThemeName:Set("", false)
                            else
                                DefaultList:Clear()
                                ThemeList:Set(Name, false)
                                ThemeName:Set(Name, false)
                            end
                        end

                        local function RefreshThemes(Selected)
                            ThemeList:SetItems(Library:Theme("Custom"))
                            SelectTheme(Selected)
                        end

                        local function LoadTheme(Name)
                            if not Name then
                                Window:Notify("pick a theme first", 3)
                            elseif Library:Theme("Load", Name) then
                                Window:Notify("loaded " .. Name, 3)
                            else
                                Window:Notify("could not load " .. Name, 3)
                            end
                        end

                        Section = SubTab:Section({ Name = "default themes", Column = 1 })
                        DefaultList = Section:List({
                            Name = "built-in",
                            Items = Library:Theme("Default"),
                            Default = "default",
                            Height = 198,
                            Callback = SelectTheme
                        })
                        Section:Button({
                            Name = "Load",
                            Callback = function()
                                LoadTheme(DefaultList:Get())
                            end
                        })

                        Section = SubTab:Section({ Name = "custom themes", Column = 2 })
                        ThemeList = Section:List({
                            Name = "created",
                            Items = Library:Theme("Custom"),
                            Height = 118,
                            Callback = SelectTheme
                        })
                        ThemeName = Section:Textbox({
                            Name = "theme name",
                            Placeholder = "theme name"
                        })
                        SelectTheme(Themes.Current)

                        local ThemeButtons = Section:Button({
                            Name = "Load",
                            Callback = function()
                                LoadTheme(ThemeList:Get())
                            end
                        })
                        ThemeButtons:Add({
                            Name = "Save",
                            Callback = function()
                                local Value = ThemeName:Get():match("^%s*(.-)%s*$")
                                if Value == "" or Library:IsDefaultTheme(Value) then
                                    Window:Notify("type a new theme name first", 3)
                                elseif Library:Theme("Save", Value) then
                                    RefreshThemes(Value)
                                    Window:Notify("saved " .. Value, 3)
                                else
                                    Window:Notify("could not save " .. Value, 3)
                                end
                            end
                        })
                        ThemeButtons:Add({
                            Name = "Delete",
                            Callback = function()
                                local Selected = ThemeList:Get()
                                if not Selected then
                                    Window:Notify("pick a custom theme first", 3)
                                elseif Library:Theme("Delete", Selected) then
                                    RefreshThemes("default")
                                    Window:Notify("deleted " .. Selected, 3)
                                else
                                    Window:Notify("could not delete " .. Selected, 3)
                                end
                            end
                        })

                        Section = SubTab:Section({ Name = "export / import", Column = 2 })
                        local ThemeCode = Section:Editor({
                            Name = "theme code",
                            Plain = true,
                            Height = 184,
                            Placeholder = "--theme name"
                        })

                        local CodeButtons = Section:Button({
                            Name = "Export theme",
                            Callback = function()
                                local Selected = SelectedTheme
                                local Code = Library:Theme("Export", Selected)
                                if not Code then
                                    Window:Notify("could not export " .. Selected, 3)
                                    return
                                end
                                ThemeCode:Set(Code)
                                Window:Notify(ThemeCode:CopyAll() and "copied " .. Selected or "exported " .. Selected, 3)
                            end
                        })
                        CodeButtons:Add({
                            Name = "Import theme",
                            Callback = function()
                                local Added, Problem, Existing = Library:Theme("Import", ThemeCode:Get())
                                if Added then
                                    RefreshThemes(Added)
                                    Window:Notify("added " .. Added, 3)
                                elseif Problem == "exists" then
                                    RefreshThemes(Existing)
                                    Window:Notify(Existing .. " is already in your list", 3)
                                elseif Problem == "name" then
                                    Window:Notify("put --theme name on the first line", 3)
                                elseif Problem == "code" then
                                    Window:Notify("paste a theme code first", 3)
                                else
                                    Window:Notify("could not save the theme", 3)
                                end
                            end
                        })
                    end
                end

                SubTab = Tab:SubTab({ Name = "ui settings" })
                do
                    Section = SubTab:Section({ Name = "personalization", Column = 1 })
                    do
                        Section:Keybind({
                            Name = "UI Keybind",
                            Default = Window.Bind,
                            Flag = "UI Bind",
                            Callback = function(Key)
                                Window:SetBind(Key)
                            end
                        })
                    end

                    Section = SubTab:Section({ Name = "hud", Column = 2 })
                    do
                        Section:Toggle({
                            Name = "Keybind List",
                            Default = true,
                            Flag = "Keybinds",
                            Callback = function(Value)
                                Window.Keybinds:SetEnabled(Value)
                            end
                        })
                        Section:Toggle({
                            Name = "Watermark",
                            Default = true,
                            Flag = "Watermark",
                            Callback = function(Value)
                                Window.Watermark:SetVisible(Value)
                            end
                        })
                        Section:Toggle({
                            Name = "Notifications",
                            Default = true,
                            Flag = "Notifications",
                            Callback = function(Value)
                                Window.Notifications:SetEnabled(Value)
                            end
                        })
                        Section:Button({
                            Name = "Test notify",
                            Callback = function()
                                Window:Notify("Hello World!", 3)
                            end
                        })
                    end
                end
            end
        end
    end
end

return Library
