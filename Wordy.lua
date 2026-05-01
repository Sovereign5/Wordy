-- DB
if not WordyDB then
    WordyDB = {}
end

-- Global Variables
TextMessage = ""
Wordy_UpdateInterval = 1.0

-- Main Frame everything else resides in
local mainFrame = CreateFrame("Frame", "WordyMainFrame", UIParent, "BasicFrameTemplateWithInset")
mainFrame:SetSize(400, 700)
mainFrame:SetPoint("CENTER", UIParent, "CENTER", 0,0)
mainFrame.TitleBg:SetHeight(30)
mainFrame.title = mainFrame:CreateFontString(nil, "OVERLAY", "GameFontHighlight")
mainFrame.title:SetPoint("TOPLEFT", mainFrame.TitleBg, "TOPLEFT", 5, -3)
mainFrame.title:SetText("Wordy")
mainFrame:Show()

-- Top Half Frame (Text Preview)
local contentScrollFrame = CreateFrame("ScrollFrame", nil, mainFrame, "UIPanelScrollFrameTemplate")
contentScrollFrame:SetPoint("TOP", mainFrame, "TOP", 10,-30)
contentScrollFrame:SetSize(400, 400)

local contentFrame = CreateFrame("EditBox", nil, contentScrollFrame, "InputBoxTemplate")
contentFrame:SetPoint("TOP", contentScrollFrame, "TOP", 0,0)
contentFrame:SetSize(380,400)
contentFrame:SetEnabled(false)
contentFrame:SetMultiLine(true)
contentFrame:SetText("")
contentScrollFrame:SetScrollChild(contentFrame)

-- Bottom Half Frame (Writing)
local scrollFrame = CreateFrame("ScrollFrame", nil, mainFrame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("BOTTOM", mainFrame, "BOTTOM", 8,40)
scrollFrame:SetSize(400, 200)

local textFrame = CreateFrame("EditBox", "EditBoxFrame", scrollFrame, "InputBoxTemplate")
textFrame:SetPoint("BOTTOM", scrollFrame, "BOTTOM", 0, 0)
textFrame:SetSize(380, 200)
textFrame:SetAutoFocus(false)
textFrame:SetMultiLine(true)
scrollFrame:SetScrollChild(textFrame)
TextMessage = textFrame.GetText(textFrame)

-- Copy Text for Posting Frame
local copyFrame = CreateFrame("EditBox", nil, UIParent, "InputBoxTemplate")
copyFrame:SetPoint("CENTER", UIParent, "CENTER", 0,0)
copyFrame:SetSize(100, 40)
copyFrame:Hide()

-- Copy Button
local copyButton = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
copyButton:SetPoint("BOTTOMRIGHT")
copyButton:SetSize(100, 40)
copyButton:SetText("Copy")
copyButton:SetScript("OnClick", function(self, button, down)
    copyFrame:SetText(TextMessage)
    copyFrame:HighlightText()
    copyFrame:Show()
    copyFrame:HookScript("OnKeyUp", function(self, C)
        copyFrame:Hide()
    end)
end)

-- Clear Button
local clearButton = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
clearButton:SetPoint("BOTTOMLEFT")
clearButton:SetSize(100, 40)
clearButton:SetText("Clear")
clearButton:SetScript("OnClick", function(self, button, down)
    textFrame:SetText("")
end)

-- Makes Master Frame Interactable (Draggable, show/hide)
mainFrame:EnableMouse(true)
mainFrame:SetMovable(true)
mainFrame:RegisterForDrag("LeftButton")
mainFrame:SetScript("OnDragStart", function (self)
    self:StartMoving()
end)
mainFrame:SetScript("OnDragStop", function (self)
    self:StopMovingOrSizing()
end)
mainFrame:SetScript("OnShow", function ()
    PlaySound(808)
end)
mainFrame:SetScript("OnHide", function ()
    PlaySound(808)
end)


-- HookScripts
local timeElapsed = 0
mainFrame:HookScript("OnUpdate", function(self, elapsed)
    timeElapsed = timeElapsed + elapsed
    if timeElapsed > Wordy_UpdateInterval then
        timeElapsed = 0
        contentFrame:SetText(TextMessage)
    end
end)

local timeElapsed = 0
textFrame:HookScript("OnUpdate", function(self, elapsed)
    timeElapsed = timeElapsed + elapsed
    if timeElapsed > Wordy_UpdateInterval then
        timeElapsed = 0
        TextMessage = textFrame.GetText(textFrame)
    end
end)


-- Slash Command
SLASH_WORDY1 = "/wordy"
SLASH_WORDY2 = "/word"
SlashCmdList["WORDY"] = function ()
    if mainFrame:IsShown() then
        mainFrame:Hide()
    else
        mainFrame:Show()
    end
end

-- Add mainFrame to Escape to Close (Might have to remove lol)
_G["WordyFrame"] = mainFrame
tinsert(UISpecialFrames, mainFrame:GetName())