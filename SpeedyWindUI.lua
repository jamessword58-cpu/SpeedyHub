--========================================================--
--  CUSTOM WIND UI LIBRARY (MADE FOR SPEEDY HUB)
--========================================================--

local WindUI = {}

-- Create Draggable UI Window
local UIS = game:GetService("UserInputService")

local function makeDraggable(frame, drag)
    local dragging, dragStart, startPos

    drag.InputBegan:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = true
            dragStart = input.Position
            startPos = frame.Position
        end
    end)

    drag.InputEnded:Connect(function(input)
        if input.UserInputType == Enum.UserInputType.MouseButton1 then
            dragging = false
        end
    end)

    UIS.InputChanged:Connect(function(input)
        if dragging and input.UserInputType == Enum.UserInputType.MouseMovement then
            local delta = input.Position - dragStart
            frame.Position = UDim2.fromOffset(startPos.X.Offset + delta.X, startPos.Y.Offset + delta.Y)
        end
    end)
end

-- Main Window Creator
function WindUI:CreateWindow(settings)
    local gui = Instance.new("ScreenGui", game.CoreGui)
    gui.ResetOnSpawn = false
    
    local window = Instance.new("Frame", gui)
    window.Size = settings.Size or UDim2.fromOffset(500, 300)
    window.Position = UDim2.fromOffset(300, 200)
    window.BackgroundColor3 = Color3.fromRGB(25, 25, 25)
    window.BorderSizePixel = 0
    
    local title = Instance.new("TextLabel", window)
    title.Size = UDim2.fromOffset(window.Size.X.Offset, 35)
    title.BackgroundColor3 = Color3.fromRGB(35,35,35)
    title.Text = settings.Title or "Wind UI"
    title.TextColor3 = Color3.fromRGB(255,255,255)
    title.Font = Enum.Font.GothamBold
    title.TextSize = 20

    makeDraggable(window, title)

    local tabHolder = Instance.new("Frame", window)
    tabHolder.Size = UDim2.fromOffset(120, window.Size.Y.Offset - 40)
    tabHolder.Position = UDim2.fromOffset(0, 40)
    tabHolder.BackgroundColor3 = Color3.fromRGB(30,30,30)
    
    local contentHolder = Instance.new("Frame", window)
    contentHolder.Size = UDim2.fromOffset(window.Size.X.Offset - 130, window.Size.Y.Offset - 40)
    contentHolder.Position = UDim2.fromOffset(130, 40)
    contentHolder.BackgroundColor3 = Color3.fromRGB(45,45,45)

    local uiList = Instance.new("UIListLayout", tabHolder)
    uiList.Padding = UDim.new(0, 5)
    
    local WindowObj = {Tabs = {}}

    -- Add Tabs
    function WindowObj:AddTab(tabName)
        local tabBtn = Instance.new("TextButton", tabHolder)
        tabBtn.Size = UDim2.fromOffset(120, 30)
        tabBtn.Text = tabName
        tabBtn.BackgroundColor3 = Color3.fromRGB(40,40,40)
        tabBtn.TextColor3 = Color3.fromRGB(255,255,255)
        tabBtn.BorderSizePixel = 0

        local tabFrame = Instance.new("ScrollingFrame", contentHolder)
        tabFrame.Size = contentHolder.Size
        tabFrame.CanvasSize = UDim2.new(0,0,0,0)
        tabFrame.BackgroundTransparency = 1
        tabFrame.Visible = false

        local layout = Instance.new("UIListLayout", tabFrame)
        layout.Padding = UDim.new(0, 8)

        tabBtn.MouseButton1Click:Connect(function()
            for _, v in pairs(contentHolder:GetChildren()) do
                if v:IsA("ScrollingFrame") then v.Visible = false end
            end
            tabFrame.Visible = true
        end)

        -- Tab Object Functions
        local tabObj = {}

        -- Button
        function tabObj:AddButton(text, callback)
            local btn = Instance.new("TextButton", tabFrame)
            btn.Size = UDim2.fromOffset(180, 35)
            btn.Text = text
            btn.BackgroundColor3 = Color3.fromRGB(50,50,50)
            btn.TextColor3 = Color3.fromRGB(255,255,255)
            btn.BorderSizePixel = 0
            btn.MouseButton1Click:Connect(callback)
        end

        -- Toggle
        function tabObj:AddToggle(text, default, callback)
            local toggle = Instance.new("TextButton", tabFrame)
            toggle.Size = UDim2.fromOffset(180, 35)
            toggle.TextColor3 = Color3.fromRGB(255,255,255)
            toggle.BorderSizePixel = 0
            
            local state = default
            toggle.Text = text .. ": " .. tostring(state)
            toggle.BackgroundColor3 = Color3.fromRGB(state and 0 or 60, state and 150 or 60,0)

            toggle.MouseButton1Click:Connect(function()
                state = not state
                toggle.Text = text .. ": " .. tostring(state)
                callback(state)
            end)
        end

        -- Textbox
        function tabObj:AddTextbox(placeholder, desc, callback)
            local box = Instance.new("TextBox", tabFrame)
            box.Size = UDim2.fromOffset(180, 35)
            box.PlaceholderText = desc
            box.Text = ""
            box.BackgroundColor3 = Color3.fromRGB(55,55,55)
            box.TextColor3 = Color3.fromRGB(255,255,255)
            box.BorderSizePixel = 0
            
            box.FocusLost:Connect(function()
                callback(box.Text)
            end)
        end

        -- Slider
        function tabObj:AddSlider(title, settings)
            local sliderFrame = Instance.new("Frame", tabFrame)
            sliderFrame.Size = UDim2.fromOffset(200, 40)
            sliderFrame.BackgroundTransparency = 1

            local label = Instance.new("TextLabel", sliderFrame)
            label.Size = UDim2.fromOffset(200, 20)
            label.Text = title .. ": " .. settings.Default
            label.BackgroundTransparency = 1
            label.TextColor3 = Color3.fromRGB(255,255,255)
            label.Font = Enum.Font.Gotham
            label.TextSize = 14

            local sliderBack = Instance.new("Frame", sliderFrame)
            sliderBack.Size = UDim2.fromOffset(200, 10)
            sliderBack.Position = UDim2.fromOffset(0, 25)
            sliderBack.BackgroundColor3 = Color3.fromRGB(60,60,60)

            local sliderBtn = Instance.new("Frame", sliderBack)
            sliderBtn.Size = UDim2.fromOffset(20, 10)
            sliderBtn.BackgroundColor3 = Color3.fromRGB(0,150,255)

            local function update(inputX)
                local percent = math.clamp((inputX - sliderBack.AbsolutePosition.X) / sliderBack.AbsoluteSize.X, 0, 1)
                sliderBtn.Position = UDim2.fromScale(percent, 0)
                local value = math.floor(settings.Min + (settings.Max - settings.Min) * percent)
                label.Text = title .. ": " .. value
                settings.Callback(value)
            end

            sliderBack.InputBegan:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseButton1 then
                    update(input.Position.X)
                end
            end)

            UIS.InputChanged:Connect(function(input)
                if input.UserInputType == Enum.UserInputType.MouseMovement and UIS:IsMouseButtonPressed(Enum.UserInputType.MouseButton1) then
                    update(input.Position.X)
                end
            end)
        end

        return tabObj
    end

    return WindowObj
end

-- Notification System
function WindUI:Notification(title, text, duration)
    duration = duration or 3
    local gui = Instance.new("ScreenGui", game.CoreGui)
    gui.ResetOnSpawn = false
    
    local note = Instance.new("TextLabel", gui)
    note.Size = UDim2.fromOffset(300, 40)
    note.Position = UDim2.fromOffset(20, 20)
    note.BackgroundColor3 = Color3.fromRGB(30,30,30)
    note.TextColor3 = Color3.fromRGB(255,255,255)
    note.Text = "["..title.."] "..text
    note.TextSize = 16
    note.Font = Enum.Font.GothamBold

    task.delay(duration, function()
        note:Destroy()
        gui:Destroy()
    end)
end

return WindUI
