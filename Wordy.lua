-- DB
if not WordyDB then
    WordyDB = {}
end

-- Global Variables
TextMessage = ""
Wordy_UpdateInterval = 1.0
Channel = {text="", value=""}
ClearedMessage = ""

-- Backdrop Information
backdropInfo = {
    bgFile = "Interface\\DialogFrame\\UI-DialogBox-Background",
    edgeFile = "Interface\\Tooltips\\UI-Tooltip-Border",
    tile = true,
    tileEdge = true,
    tileSize = 12,
    edgeSize = 8,
    insets = { left = 1, right = 1, top = 1, bottom = 1 },
}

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
contentScrollFrame:SetPoint("TOP", mainFrame, "TOP", 10,-60)
contentScrollFrame:SetSize(400, 400)

local contentFrame = CreateFrame("EditBox", nil, contentScrollFrame)
contentFrame:SetPoint("TOP", contentScrollFrame, "TOP", 0,0)
contentFrame:SetSize(380,400)
contentFrame:SetFontObject(ChatFontNormal)
contentFrame:SetEnabled(false)
contentFrame:SetMultiLine(true)
contentFrame:SetText("")
contentScrollFrame:SetScrollChild(contentFrame)

-- Dropdown for Channel select
local dropdownFrame = CreateFrame("DropdownButton", nil, mainFrame, "WoWStyle1DropdownTemplate")

local dropdownOptions = {
    { text = "Say", value="/s" },
    { text = "Emote", value="/em" },
    { text = "Party", value="/p" },
    { text = "Empty", value="" },
}

dropdownFrame:SetDefaultText("Active Channel: " .. Channel.text)
dropdownFrame:SetPoint("TOP", mainFrame, "TOP", 0,-30)
dropdownFrame:SetWidth(200)
dropdownFrame:SetupMenu(function(dropdown, rootDescription)
    rootDescription:CreateTitle("Choose Chat Channel")
    for _, option in pairs(dropdownOptions) do
        rootDescription:CreateButton(option.text, function()
            Channel.text = option.text
            Channel.value = option.value
            dropdownFrame:SetDefaultText("Active Channel: " .. Channel.text)
        end)
    end
end)

-- Bottom Half Frame (Writing)
local scrollFrame = CreateFrame("ScrollFrame", nil, mainFrame, "UIPanelScrollFrameTemplate")
scrollFrame:SetPoint("BOTTOM", mainFrame, "BOTTOM", 8,40)
scrollFrame:SetSize(400, 200)

local textFrame = CreateFrame("EditBox", "EditBoxFrame", scrollFrame, "BackdropTemplate")
textFrame:SetPoint("BOTTOM", scrollFrame, "BOTTOM", 0, 0)
textFrame:SetSize(380, 200)
textFrame:SetAutoFocus(false)
textFrame:SetMultiLine(true)
textFrame:SetBackdrop(backdropInfo)
textFrame:SetFontObject(ChatFontNormal)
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
    copyFrame:SetText(Channel.value .. " " .. TextMessage)
    copyFrame:HighlightText()
    copyFrame:Show()
    copyFrame:HookScript("OnKeyUp", function(self, C)
        copyFrame:Hide()
    end)
end)

local undoButton = CreateFrame("Button", nil, mainFrame,"UIPanelButtonTemplate")
undoButton:SetPoint("BOTTOMLEFT", 100, 0)
undoButton:SetSize(100,40)
undoButton:SetText("Undo")
undoButton:Hide()
undoButton:SetScript("OnClick", function(self, button, down)
    textFrame:SetText(ClearedMessage)
    undoButton:Hide()
end)

-- Clear Button
local clearButton = CreateFrame("Button", nil, mainFrame, "UIPanelButtonTemplate")
clearButton:SetPoint("BOTTOMLEFT")
clearButton:SetSize(100, 40)
clearButton:SetText("Clear")
clearButton:SetScript("OnClick", function(self, button, down)
    ClearedMessage = textFrame.GetText(textFrame)
    textFrame:SetText("")
    undoButton:Show()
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
function chunk_string(str, size)
    local chunks = {}
    for i = 1, #str, size do
        table.insert(chunks, str:sub(i, i + size - 1))
    end
    return chunks
end

mainFrame:HookScript("OnUpdate", function(self, elapsed)
    timeElapsed = timeElapsed + elapsed
    if timeElapsed > Wordy_UpdateInterval then
        timeElapsed = 0
        local wrapped_text = table.concat(chunk_string(Channel.value .. " " .. TextMessage, 248), "\n\n")
        contentFrame:SetText(wrapped_text)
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