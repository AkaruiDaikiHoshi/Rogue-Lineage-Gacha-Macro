CheckForNewVersions("v1.26")

#SingleInstance Force
SetWorkingDir %A_ScriptDir%

global IniFile := A_ScriptDir . "\Menu Gacha Macro Settings.ini"
global IniFileSection := "Stored Variables"
if !FileExist(IniFile) then
	FileAppend, , % IniFile

global MacroFolders := ["DisconnectScreenshots"
	, "DiscordWebhook"
	, "OtherScreenshots"
	, "Screenshots"
	, "ScrollScreenshots"
	, "SilverScreenshots"]
	
for FolderIndex, FolderName in MacroFolders
{
	%FolderName%Path := A_ScriptDir . "\" . FolderName
	if !FileExist(%FolderName%Path)
		FileCreateDir, % %FolderName%Path
}

ScreenshotsDownloaded := false
Loop, Files, % A_ScriptDir . "\*.png", FR
{
	SplitPath, % A_LoopFilePath, ScreenShotFileName
	if (InStr(ScreenShotFileName, "menu") or InStr(ScreenShotFileName, "scroll")) then
		ScreenshotsDownloaded := true
}

if (!ScreenshotsDownloaded) then
{
	SplitPath, % A_ScriptFullPath, MacroName
	
	MsgboxMessage := "Would you like to download all the images for the macro?"
	Msgbox, 4, % MacroName, % MsgboxMessage
	IfMsgBox, Yes
	{
		ScreenshotURLs := ["https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/DisconnectScreenshots/clickedreconnect_connect.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/DisconnectScreenshots/disconnected_connect.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/DisconnectScreenshots/error_connect.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/DisconnectScreenshots/failed_connect.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/DisconnectScreenshots/ok_connect.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/DisconnectScreenshots/reconnect_connect.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/DisconnectScreenshots/teleport_connect.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/DisconnectScreenshots/teleportfailed_connect.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/OtherScreenshots/menubutton.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/ScrollScreenshots/hoppascroll.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/ScrollScreenshots/percscroll.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/ScrollScreenshots/snarvscroll.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/SilverScreenshots/0silver.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/SilverScreenshots/250silver.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/SilverScreenshots/500silver.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/SilverScreenshots/750silver.png"
			, "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/SilverScreenshots/1000silver.png"]
			
		for index, value in ScreenshotURLs
		{
			FileName := SubStr(value, InStr(value, "/", false, 0) + 1)
			if InStr(value, "connect") then
				UrlDownloadToFile, % value, % A_ScriptDir . "\DisconnectScreenshots\" . FileName
			else
			if InStr(value, "scroll") then
				UrlDownloadToFile, % value, % A_ScriptDir . "\ScrollScreenshots\" . FileName
			else
			if InStr(value, "silver") then
				UrlDownloadToFile, % value, % A_ScriptDir . "\SilverScreenshots\" . FileName
			else ; menu button
				UrlDownloadToFile, % value, % A_ScriptDir . "\OtherScreenshots\" . FileName
		}
		
		Msgbox, Downloaded all images. (Make sure they are there)
	}
}

global SettingDefaults := {"WebhookURL": ""
    , "ScreenshotWebhookURL": ""
    , "ChairSlot": 1
	, "ForceFieldWaitTime": 115
	, "PixelOffset": 5
	, "ScreenshotInterval": 60
	, "ForceFieldCutoff": 6
	, "ForceFieldCheckDuration": 3
	, "SilverCutoff": "None"
	, "SleepTimer": 0
	, "InputBlock": "On"
	, "TimeGainedToolTip": "On"
	, "ForceFieldWaitCheckDetection": "0.5"
	, "ForceFieldWaitDetection": "Off"
	, "WebhookName": "Gacha Macro Webhook"
	, "WBProfilePictureFile": ""
	, "DiscordUserID": "everyone"
	, "GachaGuyDetectionOffset": "100"
	, "SnarvCutoff": "Off"
	, "HoppaCutoff": "Off"
	, "PercCutoff": "Off"
	, "StartHotkey": "f3"
	, "StopHotkey": "f7"}
	
global SettingEasterEggs := {"BasicMode": false
	, "DisconnectDetection": "Off"
	, "ScrollAutoPop": "Off"
	, "PlayerCountCutoff": 1
	, "PlayerDetectionPath": "Stop"
	, "UINaviKey": "\" ; no longer needed, fixed
	, "_GuiMainColor": "111111"
	, "_GuiBorderColor": "E4F0F6"
	, "_GuiTextColor": "E4F0F6"
	, "ClippingKey": ""
	, "ClippingKeyOverride": ""}

LoadVariables(SettingDefaults, IniFile, IniFileSection)

SSSC := 0
SilverCoList := []
Loop, Files, % A_ScriptDir . "\*.png", FR
{
	SSSC := SSSC + 1
	SplitPath, A_LoopFilePath, name, dir, ext, name_no_ext, drive
	if !InStr(name_no_ext, "silver") then
	{
		continue
	}
	Temp_SilverCoList := StrSplit(name_no_ext, "silver")
	for Temp_index, Temp_value in Temp_SilverCoList
	{
		SilverCoList.Push(Temp_value)
	}
}

Temp_SilverCoList := []

for index, value in SilverCoList
{
	if (value == "") then
	{
		P_Index := index - 1
		SilverCoList[P_Index] .= " Silver"
		SilverCoList.RemoveAt(index)
	}
}

global ScrollSSC := 0 ; scroll screenshot count
global ScrollScreenshots := []
global ScrollNames := ""
Loop, Files, % A_ScriptDir . "\*.png", FR
{
	SplitPath, A_LoopFilePath, name, dir, ext, name_no_ext, drive
	if InStr(name_no_ext, "scroll") then
	{
		ScrollSSC := ScrollSSC + 1
		ScrollScreenshots.Push(A_LoopFilePath) ; puts file path in array
		ScrollNames .= (StrSplit(name_no_ext, "scroll")[1]) " "
	}
	else
	{
		continue
	}
}

CreateGui()
return


UpdateSettings:
global SettingDefaults, IniFile, IniFileSection
global WebhookName, WebhookNameSaveInput
global WBProfilePictureFileSaveInput, WBProfilePictureFile

loop, 10
{
	sleep, 100
	if (A_TimeIdle > 250) then
	{
		break
	}
}

Gui, Submit, NoHide

if (WebhookName && !WebhookNameSaveInput) then
{
	WebhookNameSaveInput := WebhookName
}

if (WBProfilePictureFile && !WBProfilePictureFileSaveInput) then
{
	WBProfilePictureFileSaveInput := WBProfilePictureFile
}

SnarvCutoffSaveInput := (SnarvCutoffSaveInput ? "On" : "Off")
HoppaCutoffSaveInput := (HoppaCutoffSaveInput ? "On" : "Off")
PercCutoffSaveInput := (PercCutoffSaveInput ? "On" : "Off")

for v_Name, v_Value in SettingDefaults
{
	InpVarName := v_Name . "SaveInput"
	IniWrite, % %InpVarName%, % IniFile, % IniFileSection, % v_Name
	IniRead, t_Value, % IniFile, % IniFileSection, % v_Name
	if (t_Value != %InpVarName%) then
		IniWrite, % %InpVarName%, % IniFile, % IniFileSection, % v_Name
}

LoadVariables(SettingDefaults, IniFile, IniFileSection)

if (ScreenshotWebhookURL == "" && WebhookURL != "") then
	IniWrite, % WebhookURL, % IniFile, % IniFileSection, ScreenshotWebhookURL

LoadVariables(SettingDefaults, IniFile, IniFileSection)

if (A_GuiControl == "Set Name/PFP") then
{
	if FileExist(WBProfilePictureFile) then
	{
		GuiControl,, WBPFP, % WBProfilePictureFile
		GuiControl, Move, WBPFP, w100 h100
		GuiControl, Move, WBPFP_2, x-1000 y-1000 w0 h0
	}
	
	Payload := ""

	if (WebhookURL && WebhookName) then
	{
		WebhookName := WebhookNameSaveInput
		Payload := "{""name"":""" WebhookName """}"

		Http := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		Http.Open("PATCH", WebhookURL, false)
		Http.SetRequestHeader("Content-Type", "application/json")
		Http.Send(Payload)
		
		sleep, 250
		
		Http := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		Http.Open("PATCH", ScreenshotWebhookURL, false)
		Http.SetRequestHeader("Content-Type", "application/json")
		Http.Send(Payload)
		sleep, 250
	}
	
	Payload := ""
	
	if (WebhookURL && WBProfilePictureFile or WBProfilePictureFileSaveInput) then
	{
		if (WBProfilePictureFileSaveInput) then
		{
			Base64 := FileToBase64(WBProfilePictureFileSaveInput)
		}
		else
		{
			Base64 := FileToBase64(WBProfilePictureFile)
		}
		
		Payload := "{"
			. """avatar"":""data:image/png;base64," Base64 """"
			. "}"

		Http := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		Http.Open("PATCH", WebhookURL, false)
		Http.SetRequestHeader("Content-Type", "application/json")
		Http.Send(Payload)
		
		sleep, 250
		
		Http := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		Http.Open("PATCH", ScreenshotWebhookURL, false)
		Http.SetRequestHeader("Content-Type", "application/json")
		Http.Send(Payload)
	}
}
return


WebhookTester:
Gui, Submit, NoHide

Message := "Successfully Sent"
if (DiscordUserID == "everyone") then
{
	Message .= "`nTesting Pings: @" DiscordUserID
}
else
{
	Message .= "`nTesting Pings: <@" DiscordUserID ">"
}

MessageFile := A_Temp . "\YekaUkufunda.txt"
FileDelete, %MessageFile%
FileAppend, %Message%, %MessageFile%
OutputFile := A_Temp . "\toffla.txt"

Command := ComSpec . " /c curl -sS"
	. " -F ""content=<" MessageFile """"
	. " """ WebhookURLSaveInput """"
	. " >""" OutputFile """ 2>&1"

RunWait, %Command%,, Hide
Loop, 10
{
	FileDelete, %MessageFile%
	FileDelete, %OutputFile%
}
return


FileSelectFile:
Gui, Submit, NoHide
FileSelectFile, WBProfilePictureFileSaveInput, 3, % A_ScriptDir . "\", Select a Profile Picture
IniWrite, % WBProfilePictureFileSaveInput, % IniFile, % IniFileSection, WBProfilePictureFile
return


ExpandGui:
Gui, Submit, NoHide
WinGetPos, Gui_X, Gui_Y, Gui_W, Gui_H, Main Gui
if !(Gui_Expanded) then
{
	Gui, %Gui1_Name%:Show, % "NoActivate W" Gui_Width " H" Gui1_Height + Gui2_Height " X" Gui_X " Y" Gui_Y, Main Gui
	Gui_Expanded := true
}
else
{
	Gui, %Gui1_Name%:Show, % "NoActivate W" Gui_Width " H" Gui_Height " X" Gui_X " Y" Gui_Y, Main Gui
	Gui_Expanded := false
}
return


ShowSettingDetails:
Gui, Submit, NoHide

WinGetPos, Gui_X, Gui_Y, , , Main Gui
Gui, 1:Hide
sleep, 50

if (A_GuiControl == "Gacha Guy Detection Offset Details") then
{
	Msgbox % AboutGachaGuyDetectionOffsetText
}
else
if (A_GuiControl == "Chair Slot Details") then
{
	Msgbox % AboutChairSlotText
}
else
if (A_GuiControl == "Force Field Wait Time Details") then
{
	Msgbox % AboutForceFieldWaitTimeText
}
else
if (A_GuiControl == "Force Field Cutoff Details") then
{
	Msgbox % AboutForceFieldCutoffText
}
else
if (A_GuiControl == "Force Field Check Duration Details") then
{
	Msgbox % AboutForceFieldCheckDurationText
}
else
if (A_GuiControl == "Pixel Offset Details") then
{
	Msgbox % AboutPixelOffsetText
}
else
if (A_GuiControl == "Screenshot Interval Details") then
{
	Msgbox % AboutScreenshotIntervalText
}
else
if (A_GuiControl == "Silver Cutoff Details") then
{
	Msgbox % AboutSilverCutOffText
}
else
if (A_GuiControl == "Sleep Timer Details") then
{
	Msgbox % AboutSleepTimerText
}
else
if (A_GuiControl == "Input Block Details") then
{
	Msgbox % AboutInputBlockText
}
else
if (A_GuiControl == "Time Gained ToolTip Details") then
{
	Msgbox % AboutTimeGainedToolTipText
}
else
if (A_GuiControl == "Force Field WaitC Detection Details") then
{
	Msgbox % AboutForceFieldWaitCheckDetectionText
}
else
if (A_GuiControl == "Force Field Wait Detection Details") then
{
	Msgbox % AboutForceFieldWaitDetectionText
}
else
if (A_GuiControl == "Webhook URL Details") then
{
	Msgbox % AboutWebhookURLText
}
else
if (A_GuiControl == "Screenshot Webhook URL Details") then
{
	Msgbox % AboutScreenshotWebhookURLText
}
else
if (A_GuiControl == "Webhook Name Details") then
{
	Msgbox % AboutWebhookNameText
}
else
if (A_GuiControl == "Webhook PFP Details") then
{
	Msgbox % AboutWebhookPFPText
}
else
if (A_GuiControl == "Discord User ID Details") then
{
	Msgbox % AboutDiscordUserIDText
}
else
if (A_GuiControl == "Webhook Tester Details") then
{
	Msgbox % AboutWebhookTesterText
}
else
if (A_GuiControl == "Spell Cutoff Details") then
{
	Msgbox % AboutSpellCutoffText
}
else
if (A_GuiControl == "Hotkeys Details") then
{
	Msgbox % AboutHotkeysText
}
else
if (A_GuiControl == "Spell Cutoff") then
{
	Msgbox, 15 wanted to name this along the lines of "femboy spell"
	sleep, 200
	Gui, %Gui1_Name%:Show, % "NoActivate W" Gui_Width " H" Gui_Height " X" Gui_XPos " Y" Gui_YPos, Main Gui
	return
}
else
if (A_GuiControl == "Show Clipping Key Format") then
{
	ClippingKeyFormat := "This is how to CORRECTLY format the clipping key"
	ClippingKeyFormat .= " so the macro can read it properly."
	ClippingKeyFormat .= " If there is an error, open Gacha Macro Gui (this macro) in an app like notepad"
	ClippingKeyFormat .= ", control f and search for ""ClippingKeyOverride""."
	ClippingKeyFormat .= " Make sure to put it in ahk hotkey format."
	ClippingKeyFormat .= " Example: Alt + F10 would be ""!F10""."
	ClippingKeyFormat .= "`nShift: Shift"
	ClippingKeyFormat .= "`nControl: CTRL"
	ClippingKeyFormat .= "`nWindows Key: WIN"
	ClippingKeyFormat .= "`nAlt: Alt"
	ClippingKeyFormat .= "`nCapslock: Capslock"
	ClippingKeyFormat .= "`nTab: Tab"
	ClippingKeyFormat .= "`nFunction Keys: FNum, Example: F10"
	ClippingKeyFormat .= "`nFor more than one key put "" + "" inbetween the keys."
	ClippingKeyFormat .= "`nExample: ""Control + Shift + P""."
	Msgbox % ClippingKeyFormat
	
	sleep, 200
	Gui, %Gui1_Name%:Show, % "NoActivate W" Gui_Width " H" Gui1_Height " X" Gui_X " Y" Gui_Y, Main Gui
	return
}

sleep, 200
Gui, %Gui1_Name%:Show, % "NoActivate W" Gui_Width " H" Gui1_Height + Gui2_Height " X" Gui_X " Y" Gui_Y, Main Gui
return


EasterEgg:
global EasterEggClicks, EasterEggClicksTime
Gui, Submit, NoHide

if (EasterEggClicksTime && (A_TickCount - EasterEggClicksTime) >= 1000) then
{
	EasterEggClicksTime := 0
	EasterEggClicks := 0
}

if (!EasterEggClicks or EasterEggClicks == 0) then
{
	EasterEggClicksTime := A_TickCount
	EasterEggClicks := 1
}
else
{
	EasterEggClicks++
}

if (EasterEggClicks >= 2) then
{
	if !WinExist("Easter Egg Gui") then
	{
		CreateGui2()
	}
	else
	{
		Gui, 2:Hide
	}
}
return


UpdateEasterEggSettings:
global SettingEasterEggs, IniFile, IniFileSection
Gui, Submit, NoHide

if (A_GuiControl == "ClippingKeySaveInput") then
	sleep, 3000

ClippingKeySaveInput := Trim(ClippingKeySaveInput)

if (ClippingKeyOverride != "") then
	IniWrite, % ClippingKeyOverride, % IniFile, % IniFileSection, ClippingKeyOverride

for v_Name, v_Value in SettingEasterEggs
{
	InpVarName := v_Name . "SaveInput"
	IniWrite, % %InpVarName%, % IniFile, % IniFileSection, % v_Name
	Gui, Submit, NoHide
	IniRead, t_Value, % IniFile, % IniFileSection, % v_Name
	if (t_Value != %InpVarName%) then
		IniWrite, % %InpVarName%, % IniFile, % IniFileSection, % v_Name
}

LoadVariables(SettingDefaults, IniFile, IniFileSection)
return


LinkOpen:
Gui, Submit, NoHide
if (A_GuiControl == "Made By Akarui") then
	Run, https://discord.com/users/1148540223681220628
else
if (A_GuiControl == "Might Be On GitHub") then
	Run, https://github.com/AkaruiDaikiHoshi
return


CreateGui() {
	global
	static TitleText, DummyText
	
	Gui1_Name := 1
	Gui_Width := 900 * 1
	Gui1_Width := 500
	Gui2_Width := 400
	Gui_Height := 300 * 1
	Gui1_Height := 300
	Gui2_Height := 300
	Gui_XPos := (A_ScreenWidth // 2) - (Gui_Width // 2)
	Gui_YPos := (A_ScreenHeight // 2) - (Gui_Height // 2) ; (A_ScreenHeight // 2) - (Gui_Height // 2)
	Gui_Expanded := false
	
	if (_GuiMainColor == "ERROR" or _GuiMainColor == "") then
		_GuiMainColor := "111111"
	GuiMainColor := _GuiMainColor
	if (GuiMainColor == "ERROR" or GuiMainColor == "") then
		GuiMainColor := "111111"
	
	if (_GuiBorderColor == "ERROR" or _GuiBorderColor == "") then
		_GuiBorderColor := "E4F0F6"
	GuiBorderColor := _GuiBorderColor
	if (GuiBorderColor == "ERROR" or GuiBorderColor == "") then
		GuiBorderColor := "E4F0F6"
	
	if (_GuiTextColor == "ERROR" or _GuiTextColor == "") then
		_GuiTextColor := "E4F0F6"
	GuiTextColor := _GuiTextColor
	if (GuiTextColor == "ERROR" or GuiTextColor == "") then
		GuiTextColor := "E4F0F6"
	
	GuiLinkColor := "5694EA"
	GuiFont := "MS Sans Serif"
	
	; GUI 1 -------------------------------------
	
	Gui, %Gui1_Name%:New
	Gui, %Gui1_Name%:Color, c%GuiMainColor%
	Gui, %Gui1_Name%:Font, c%GuiTextColor% s12, %GuiFont%
	Draw_Outline(Gui1_Name, 0, 0, Gui1_Width, Gui1_Height, GuiBorderColor, 2)
	
	Gui, Add, Text, vDummyText x-1000 y-1000 w0 h0, Dummy Text
	
	Gui, %Gui1_Name%:Add, Text, vTitleText +0x200 y10, Auto FF Gacha Settings
	GuiControlGet, Pos, Pos, TitleText
	GuiControl, %Gui1_Name%:Move, TitleText, % "x" ((Gui1_Width - PosW) // 2) + 2
	Draw_Line(Gui1_Name, 0, 35, Gui1_Width, 2, GuiBorderColor)
	Draw_Line(Gui1_Name, Gui1_Width // 2, 35, 2, Gui1_Height - 35, GuiBorderColor)
	Gui, %Gui1_Name%:Font, c%GuiTextColor% s10 norm, %GuiFont%
	
	; TEXTS/PICTURES ----------------------------
	
	if (WBProfilePictureFile != "" && FileExist(WBProfilePictureFile)) then
	{
		Gui, %Gui1_Name%:Add, Picture, gEasterEgg vWBPFP AltSubmit x650 y183 w100 h100, % WBProfilePictureFile
	}
	else
	{
		Gui, %Gui1_Name%:Add, Picture, gEasterEgg vWBPFP x650 y183 w100 h100, 
		Gui, %Gui1_Name%:Add, Text, gEasterEgg vWBPFP_2 x650 y183 w100 h100, Image Place Holder
	}
	
	Gui, %Gui1_Name%:Add, Text, x10 y50, Gacha Guy Detection Offset
	Gui, %Gui1_Name%:Add, Text, x10 y80, Chair Slot
	Gui, %Gui1_Name%:Add, Text, x10 y110, Force Field Wait Time
	Gui, %Gui1_Name%:Add, Text, x10 y140, Force Field Cutoff
	Gui, %Gui1_Name%:Add, Text, x10 y170, Force Field Check Duration
	Gui, %Gui1_Name%:Add, Text, x10 y200, Pixel Offset
	Gui, %Gui1_Name%:Add, Text, x10 y230, Screenshot Interval
	Gui, %Gui1_Name%:Add, Text, x10 y260, Silver Cutoff
	Gui, %Gui1_Name%:Add, Text, x260 y50, Sleep Timer
	Gui, %Gui1_Name%:Add, Text, x260 y80, Input Block
	Gui, %Gui1_Name%:Add, Text, x260 y110, Time Gained ToolTip
	Gui, %Gui1_Name%:Add, Text, x260 y140, Force Field Wait Detection
	Gui, %Gui1_Name%:Add, Text, x260 y170, Force Field WaitC Detection
	Gui, %Gui1_Name%:Add, Text, x260 y200, Spell Cutoff
	Gui, %Gui1_Name%:Add, Text, x260 y230, Hotkeys
	
	Gui, %Gui1_Name%:Font, c%GuiLinkColor% s10 underline, %GuiFont%
	Gui, %Gui1_Name%:Add, Text, gLinkOpen x260 y260, Made By Akarui
	Gui, %Gui1_Name%:Add, Text, gLinkOpen x765 y260, Might Be On GitHub
	
	Gui, %Gui1_Name%:Font, c%GuiMainColor% s10 norm, %GuiFont%
	; INPUT SAVES -------------------------------
	
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vGachaGuyDetectionOffsetSaveInput Number x186 y45 w40 h25, % GachaGuyDetectionOffset
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vChairSlotSaveInput Number x186 y75 w40 h25, % ChairSlot
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vForceFieldWaitTimeSaveInput Number x186 y105 w40 h25, % ForceFieldWaitTime
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vForceFieldCutoffSaveInput Number x186 y135 w40 h25, % ForceFieldCutoff
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vForceFieldCheckDurationSaveInput Number x186 y165 w40 h25, % ForceFieldCheckDuration
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vPixelOffsetSaveInput Number x186 y195 w40 h25, % PixelOffset
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vScreenshotIntervalSaveInput Number x186 y225 w40 h25, % ScreenshotInterval
	
	if (SilverCutoff == "None") then
		SilverCoListText := "None|"
	else
		SilverCoListText := "None"
		
	if (SilverCoList.MaxIndex() >= 1) then
	{
		for index, value in SilverCoList
		{
			if (value == SilverCutoff) then
				SilverCoListText .= "|" . value . "|"
			else
				SilverCoListText .= "|" . value
		}
	}
	else
		SilverCoListText .= "|"
	
	Gui, %Gui1_Name%:Add, DropDownList, gUpdateSettings vSilverCutoffSaveInput x115 y255 w111, % SilverCoListText
	
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vSleepTimerSaveInput Number x436 y45 w40 h25, % SleepTimer
	
	if (InputBlock == "On") then
		Gui, %Gui1_Name%:Add, DropDownList, gUpdateSettings vInputBlockSaveInput x436 y75 w40, % "Off|On||"
	else
		Gui, %Gui1_Name%:Add, DropDownList, gUpdateSettings vInputBlockSaveInput x436 y75 w40, % "Off||On"
	
	if (TimeGainedToolTip == "On") then
		Gui, %Gui1_Name%:Add, DropDownList, gUpdateSettings vTimeGainedToolTipSaveInput x436 y105 w40, % "Off|On||"
	else
		Gui, %Gui1_Name%:Add, DropDownList, gUpdateSettings vTimeGainedToolTipSaveInput x436 y105 w40, % "Off||On"
	
	if (ForceFieldWaitDetection == "On") then
		Gui, %Gui1_Name%:Add, DropDownList, gUpdateSettings vForceFieldWaitDetectionSaveInput x436 y135 w40, % "Off|On||"
	else
		Gui, %Gui1_Name%:Add, DropDownList, gUpdateSettings vForceFieldWaitDetectionSaveInput x436 y135 w40, % "Off||On"
		
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vForceFieldWaitCheckDetectionSaveInput Number x436 y165 w40, % ForceFieldWaitCheckDetection
	
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vStartHotkeySaveInput x320 y226 w35 h25, % StartHotkey
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vStopHotkeySaveInput x360 y226 w35 h25, % StopHotkey
	
	CheckBoxSnarvCutoff := SnarvCutoff == "On"
	CheckBoxHoppaCutoff := HoppaCutoff == "On"
	CheckBoxPercCutoff := PercCutoff == "On"
	
	if InStr(ScrollNames, "snarv") then
		Gui, %Gui1_Name%:Add, CheckBox, gUpdateSettings vSnarvCutoffSaveInput Checked%CheckBoxSnarvCutoff% c%GuiTextColor% x430 y195, Snarv
	if InStr(ScrollNames, "hoppa") then
		Gui, %Gui1_Name%:Add, CheckBox, gUpdateSettings vHoppaCutoffSaveInput Checked%CheckBoxHoppaCutoff% c%GuiTextColor% x430 y215, Hoppa
	if InStr(ScrollNames, "perc") then
		Gui, %Gui1_Name%:Add, CheckBox, gUpdateSettings vPercCutoffSaveInput Checked%CheckBoxPercCutoff% c%GuiTextColor% x430 y235, Perc
		
	Gui, %Gui1_Name%:Add, Button, gExpandGui x370 y255 w110 h25, Settings Info
	
	; GUI 2 -------------------------------------
	
	Gui, %Gui1_Name%:Font, c%GuiTextColor% s12 norm, %GuiFont%
	Gui, %Gui1_Name%:Add, Text, x614 y85 w250 h25, Webhook Customization
	Gui, %Gui1_Name%:Font, c%GuiTextColor% s10 norm, %GuiFont%
	
	Draw_Outline(Gui1_Name, Gui1_Width - 1, 0, Gui2_Width, Gui2_Height, GuiBorderColor, 2)
	Draw_Line(Gui1_Name, Gui1_Width - 1, 75, Gui2_Width, 2, GuiBorderColor)
	
	Gui, %Gui1_Name%:Add, Text, x510 y15 w250 h25, Webhook URL
	Gui, %Gui1_Name%:Add, Text, x510 y45 w250 h25, Screenshot Webhook URL
	Gui, %Gui1_Name%:Add, Text, x510 y115 h25, Name
	Gui, %Gui1_Name%:Add, Text, x510 y147 h25, Profile Picture
	Gui, %Gui1_Name%:Add, Text, x510 y175 h25, Discord User ID
	
	;Gui, %Gui1_Name%:Add, Button, gExpandGui x760 y255 w120 h25, About Webhooks
	Gui, %Gui1_Name%:Add, Button, gWebhookTester x520 y255 w120 h25, Webhook Tester
	Gui, %Gui1_Name%:Add, Button, gFileSelectFile x600 y143 h25, Select File (Image File)
	Gui, %Gui1_Name%:Add, Button, gUpdateSettings x772 y124 h25, Set Name/PFP
	
	Gui, %Gui1_Name%:Font, c%GuiMainColor% s10 norm, %GuiFont%
	
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vWebhookURLSaveInput x610 y13 w270 h25, % WebhookURL
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vScreenshotWebhookURLSaveInput x685 y43 w195 h25, % ScreenshotWebhookURL
	
	if (WebhookURL != "" && WebhookURL != "ERROR") then
	{
		whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
		whr.Open("GET", WebhookURL, true)
		whr.Send()
		whr.WaitForResponse()
		FullWBURLText := whr.ResponseText
		WBNameStart := InStr(FullWBURLText, """name"":") + 8
		WBNameEnd := InStr(FullWBURLText, """", false, WBNameStart)
		WBName := SubStr(FullWBURLText, WBNameStart, WBNameEnd - WBNameStart)
	}
	if (WBName && WebhookURL != "ERROR" && WebhookURL != "" && WebhookName == "" or WBName && WebhookName == "ERROR" or WBName && WebhookName != WBName) then
	{
		Gui, %Gui1_Name%:Add, Edit, vWebhookNameSaveInput x555 y113 w150 h25, % WBName
		IniWrite, % WBName, % IniFile, % IniFileSection, WebhookName
	}
	else
		Gui, %Gui1_Name%:Add, Edit, vWebhookNameSaveInput x555 y113 w150 h25, % WebhookName
	Gui, %Gui1_Name%:Add, Edit, gUpdateSettings vDiscordUserIDSaveInput Number x520 y200 w120 h25, % DiscordUserID
	
	; GUI 1.5 -------------------------------------
	
	Gui, %Gui1_Name%:Font, c%GuiTextColor% s10 norm, %GuiFont%
	Draw_Outline(Gui1_Name, 0, Gui2_Height - 1, Gui1_Width, Gui2_Height, GuiBorderColor, 2)
	
	; About Settings Part 1
	
	AboutClippingText := "Clipping:`nInputted when you: get ff pushed, roll a good scroll, or when unusual activity is detected at gacha room."
	AboutClippingText .= " Make sure to have clipping on and have the correct clipping keys set."
	AboutClippingText .= " Make sure to have the format like this if it has multiple keys: "
	AboutClippingText .= "Alt + F10, Control + Shift + F1"
	AboutGachaGuyDetectionOffsetText := "Gacha Guy Detection Offset:`nThis will be the pixel offset"
	AboutGachaGuyDetectionOffsetText .= " when trying to detect the gacha guy."
	AboutGachaGuyDetectionOffsetText .= " Having this prevents it from detecting around the borders"
	AboutGachaGuyDetectionOffsetText .= " of your roblox window"
	AboutChairSlotText := "Chair Slot:`nThis will be the key inputted to equip and unequip chair."
	AboutChairSlotText .= " If you do not have a chair then leave this blank."
	AboutForceFieldWaitTimeText := "Force Field Wait Time:`nThis will be (in seconds) how long you stay in ff for day farming."
	AboutForceFieldCutoffText := "Force Field Cutoff:`nThis will be the count for how many force fields it takes"
	AboutForceFieldCutoffText .= " to make sure you have force field."
	AboutForceFieldCheckDurationText := "Force Field Check Duration:`nThis will be (in seconds) how long it checks for force field."
	AboutForceFieldCheckDurationText .= " Please take note that if the macro doesn't have enough correct checks for force field"
	AboutForceFieldCheckDurationText .= ", it will menu. This will also be used for detecting gacha guy."
	AboutPixelOffsetText := "Pixel Offset:`nThis will be the ""MouseMove"" offset when trying to click on gacha."
	AboutPixelOffsetText .= " This is because the cursor may not be able to click on gacha, so this moves it around a bit"
	AboutPixelOffsetText .= " in each direction."
	AboutScreenshotIntervalText := "Screenshot Interval:`nThis is delay (in minutes) between each screenshot taken."
	AboutScreenshotIntervalText .= " Please note that this may be 1-3 minutes off."
	AboutSilverCutOffText := "Silver Cutoff:`nWhen your silver reaches this EXACT amount and detetcts it"
	AboutSilverCutOffText .= ", you will be menu'd and macro will be stopped."
	
	; About Settings Part 2
	
	AboutSleepTimerText := "Sleep Timer:`nIf this isn't 0 and the macro is on, it will menu you and stop"
	AboutSleepTimerText .= " once the current time - when you started the macro is greater than the number you put."
	AboutSleepTimerText .= " Example: Sleep Timer is set to 60, and 60 minutes after you start the macro it menus and stops."
	AboutSleepTimerText .= " Please note that this is in minutes."
	AboutInputBlockText := "Input Block:`nIf this is on then while the macro is NOT waiting in ff doing nothing"
	AboutInputBlockText .= ", it will block inputs to stop you from intefering with the macro."
	AboutInputBlockText .= " Please note that if this is on then it will ask for you to run as admin."
	AboutTimeGainedToolTipText := "Time Gained ToolTip:`nIf on then the tooltip showing time gained will be shown on screen."
	AboutTimeGainedToolTipText .= " This will also be used for the waiting tooltip."
	AboutServerHopText := "Server Hop:`nServer hops you if unusual activity is detected at gacha room"
	AboutServerHopText .= ", when you are ff pushed, or if server gets too big."
	AboutForceFieldWaitDetectionText := "Force Field Wait Detection:`nIf this is turned on the macro will"
	AboutForceFieldWaitDetectionText .= " check for force field while waiting for days."
	AboutForceFieldWaitCheckDetectionText := "Force Field Wait Check Detection:`nThis is the how long (in seconds) that the macro will check"
	AboutForceFieldWaitCheckDetectionText .= " for force field while waiting."
	AboutForceFieldWaitCheckDetectionText .= " Please take note that the lower this is, the faster you menu when out of ff."
	AboutDisconnectDetectionText := "DisconnectDetection:`nThis will make you rejoin if you are disconnected for whatever reason."
	AboutSpellCutoffText := "Spell Cutoff:`nThe macro will stop after it has:`n"
	AboutSpellCutoffText .= "Detected a spell you have checked off and when it menus."
	AboutHotkeysText := "Hotkeys:`nThe left one is where you will put the hotkey to start it."
	AboutHotkeysText .= " The right one is where you will put the hotkey to stop it."
	AboutHotkeysText .= " Hotkey Examples: f3, t, End, ["
	
	; Gui Adds
	
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x10 y314 h25, Gacha Guy Detection Offset Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x10 y349 h25, Chair Slot Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x10 y384 h25, Force Field Wait Time Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x10 y419 h25, Force Field Cutoff Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x10 y454 h25, Force Field Check Duration Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x10 y489 h25, Pixel Offset Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x10 y524 h25, Screenshot Interval Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x10 y559 h25, Silver Cutoff Details
	
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x270 y314 h25, Sleep Timer Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x270 y349 h25, Input Block Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x270 y384 h25, Time Gained ToolTip Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x270 y419 h25, Force Field Wait Detection Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x270 y454 h25, Force Field WaitC Detection Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x270 y489 h25, Spell Cutoff Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x270 y524 h25, Hotkeys Details
	
	Gui, %Gui1_Name%:Add, Text, x270 y550 w220 +Wrap, Theres something you can click on for a little easter egg...
	
	; GUI 2.5 -------------------------------------
	
	Draw_Outline(Gui1_Name, Gui1_Width - 1, Gui2_Height - 1, Gui_Width - Gui1_Width, Gui2_Height, GuiBorderColor, 2)
	
	; About Webhooks Part 1
	
	AboutWebhookURLText := "Webhook URL:`nThis is the URL to the webhook you are using."
	AboutWebhookURLText .= " Please take note that the macro will not work without one. (because I am too lazy to remove it)"
	AboutScreenshotWebhookURLText := "Screenshot Webhook URL:`nThis will be the url to the webhook you are"
	AboutScreenshotWebhookURLText .= " using for screenshots. If this is blank then it will copy ""Webhook URL"""
	AboutWebhookNameText := "Webhook Name:`nName customization for your webhook."
	AboutWebhookPFPText := "Webhook PFP:`nPFP customization for your webhook."
	AboutDiscordUserIDText := "Discord User ID:`nSince you might be wondering why this macro needs your discord user ID."
	AboutDiscordUserIDText .= " The webhooks will ping you if anything bad or good happens i.e rolling a good spell, getting ff pushed."
	AboutDiscordUserIDText .= " If this is blank it will ping @everyone"
	AboutWebhookTesterText := "Webhook Tester:`nTests out your webhook to see if everything is fine."
	AboutWebhookTesterText .= " Please take note that this will send a message to your webhook and if it doesn't then something is wrong."
	
	; Gui Adds
	
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x509 y314 h25, Webhook URL Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x509 y349 h25, Screenshot Webhook URL Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x509 y384 h25, Webhook Name Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x509 y419 h25, Webhook PFP Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x509 y454 h25, Discord User ID Details
	Gui, %Gui1_Name%:Add, Button, gShowSettingDetails x509 y489 h25, Webhook Tester Details
	
	Gui, %Gui1_Name%:Add, Text, x509 y550 w220 +Wrap, They say you click on it twice within a second...
	Gui, %Gui1_Name%:Add, Text, x750 y550 w140 +Wrap, The easter egg gives more features...
	
	OnMessage(0x201, "WM_LBUTTONDOWN")
	Gui, %Gui1_Name%:+AlwaysOnTop +ToolWindow -Caption
	Gui, %Gui1_Name%:Show, % "NoActivate W" Gui_Width " H" Gui_Height " X" Gui_XPos " Y" Gui_YPos, Main Gui
	GuiControl, Focus, DummyText
}


CreateGui2() {
	global
	static TitleText, DummyText
	
	WinGetPos, Gui_X, Gui_Y, Gui_W, Gui_H, Main Gui
	
	Gui2_Name := 2
	Gui_Width2 := 400
	Gui_Height2 := 320
	Gui_XPos2 := (Gui_X + (Gui_W // 2) - (Gui_Width2 // 2)) ; (A_ScreenWidth // 2) - (Gui_Width2 // 2)
	Gui_YPos2 := Gui_Y + Gui_H
	
	GuiMainColor := (_GuiMainColor ? _GuiMainColor : "111111")
	GuiBorderColor := (_GuiBorderColor ? _GuiBorderColor : "E4F0F6")
	GuiTextColor := (_GuiTextColor ? _GuiTextColor : "E4F0F6")
	
	GuiFont := "MS Sans Serif"
	
	; GUI 1 -------------------------------------
	
	Gui, %Gui2_Name%:New
	Gui, %Gui2_Name%:Color, c%GuiMainColor%
	Gui, %Gui2_Name%:Font, c%GuiTextColor% s10 norm, %GuiFont%
	Draw_Outline(Gui2_Name, 0, 0, Gui_Width2, Gui_Height2, GuiBorderColor, 2)
	
	Gui, Add, Text, vDummyText x-1000 y-1000 w0 h0, Dummy Text
	
	Gui, %Gui2_Name%:Add, Text, x10 y10, Scroll Auto Pop
	Gui, %Gui2_Name%:Add, Text, x10 y40, Player Count Cutoff
	Gui, %Gui2_Name%:Add, Text, x10 y70, Player Detection Path
	Gui, %Gui2_Name%:Add, Text, x10 y100, Disconnect Detection
	;Gui, %Gui2_Name%:Add, Text, x10 y130, UI Navi Key
	Gui, %Gui2_Name%:Add, Text, x10 y130, Gui Main Color
	Gui, %Gui2_Name%:Add, Text, x10 y160, Gui Border Color
	Gui, %Gui2_Name%:Add, Text, x10 y190, Gui Text Color
	Gui, %Gui2_Name%:Add, Text, x10 y220, Basic Mode
	Gui, %Gui2_Name%:Add, Text, x10 y250, Clipping Key
	Gui, %Gui2_Name%:Add, Button, x10 y280 gShowSettingDetails, Show Clipping Key Format
	
	if (ScrollAutoPop == "On") then
		Gui, %Gui2_Name%:Add, DropDownList, gUpdateEasterEggSettings vScrollAutoPopSaveInput x110 y7 w40, % "Off|On||"
	else
		Gui, %Gui2_Name%:Add, DropDownList, gUpdateEasterEggSettings vScrollAutoPopSaveInput x110 y7 w40, % "Off||On"
		
	if (PlayerDetectionPath == "Hop") then
		Gui, %Gui2_Name%:Add, DropDownList, gUpdateEasterEggSettings vPlayerDetectionPathSaveInput x145 y67 w60, % "Off|Stop|Hop||"
	else
	if (PlayerDetectionPath == "Stop") then
		Gui, %Gui2_Name%:Add, DropDownList, gUpdateEasterEggSettings vPlayerDetectionPathSaveInput x145 y67 w60, % "Off|Stop||Hop"
	else
		Gui, %Gui2_Name%:Add, DropDownList, gUpdateEasterEggSettings vPlayerDetectionPathSaveInput x145 y67 w60, % "Off||Stop|Hop"
		
	if (DisconnectDetection == "Off" or DisconnectDetection == "ERROR") then
		Gui, %Gui2_Name%:Add, DropDownList, gUpdateEasterEggSettings vDisconnectDetectionSaveInput x145 y97 w60, % "Off||On"
	else
	if (DisconnectDetection == "On") then
		Gui, %Gui2_Name%:Add, DropDownList, gUpdateEasterEggSettings vDisconnectDetectionSaveInput x145 y97 w60, % "Off|On||"
	
	Gui, %Gui2_Name%:Font, c%GuiMainColor% s10 norm, %GuiFont%
	if (PlayerCountCutoff != "ERROR") then
		Gui, %Gui2_Name%:Add, Edit, gUpdateEasterEggSettings vPlayerCountCutoffSaveInput Number x130 y37 w40 h25, % PlayerCountCutoff
	else
		Gui, %Gui2_Name%:Add, Edit, gUpdateEasterEggSettings vPlayerCountCutoffSaveInput Number x130 y37 w40 h25, % SettingEasterEggs["PlayerCountCutoff"]
	
	if (GuiMainColor != 1) then
		Gui, %Gui2_Name%:Add, Edit, gUpdateEasterEggSettings v_GuiMainColorSaveInput x125 y127 w60 h25, % GuiMainColor
	else
		Gui, %Gui2_Name%:Add, Edit, gUpdateEasterEggSettings v_GuiMainColorSaveInput x125 y127 w60 h25, % SettingEasterEggs["_GuiMainColor"]
	
	if (GuiBorderColor != 1) then
		Gui, %Gui2_Name%:Add, Edit, gUpdateEasterEggSettings v_GuiBorderColorSaveInput x125 y157 w60 h25, % GuiBorderColor
	else
		Gui, %Gui2_Name%:Add, Edit, gUpdateEasterEggSettings v_GuiBorderColorSaveInput x125 y157 w60 h25, % SettingEasterEggs["_GuiBorderColor"]
	
	if (GuiTextColor != 1) then
		Gui, %Gui2_Name%:Add, Edit, gUpdateEasterEggSettings v_GuiTextColorSaveInput x125 y187 w60 h25, % GuiTextColor
	else
		Gui, %Gui2_Name%:Add, Edit, gUpdateEasterEggSettings v_GuiTextColorSaveInput x125 y187 w60 h25, % SettingEasterEggs["_GuiTextColor"]
	
	if (BasicMode == "On") then
		Gui, %Gui2_Name%:Add, DropDownList, gUpdateEasterEggSettings vBasicModeSaveInput x90 y217 w40, % "Off|On||"
	else
		Gui, %Gui2_Name%:Add, DropDownList, gUpdateEasterEggSettings vBasicModeSaveInput x90 y217 w40, % "Off||On"
	
	if (ClippingKey != "ERROR") then
		Gui, %Gui2_Name%:Add, Edit, gUpdateEasterEggSettings vClippingKeySaveInput x100 y247 w120 h25, % ClippingKey
	else
		Gui, %Gui2_Name%:Add, Edit, gUpdateEasterEggSettings vClippingKeySaveInput x100 y247 w120 h25, 
	
	Gui, %Gui2_Name%:+AlwaysOnTop +ToolWindow -Caption
	Gui, %Gui2_Name%:Show, % "NoActivate W" Gui_Width2 " H" Gui_Height2 " X" Gui_XPos2 " Y" Gui_YPos2, Easter Egg Gui
	GuiControl, Focus, DummyText
}


LoadVariables(ByRef SettingDefaults, ByRef IniFile, ByRef IniFileSection) {
	global
	
	for v_Name, v_Value in SettingDefaults
	{
		%v_Name% := v_Value
		IniRead, t_Value, % IniFile, % IniFileSection, % v_Name
		
		if (v_Name == "DiscordUserID" && t_Value == "") then
		{
			t_Value := "everyone"
			IniWrite, % t_Value, % IniFile, % IniFileSection, %v_Name%
		}
		
		if (t_Value == "ERROR") then
		{
			IniWrite, % v_Value, % IniFile, % IniFileSection, %v_Name%
		}
		
		IniRead, t_Value, % IniFile, % IniFileSection, % v_Name
		%v_Name% := t_Value
		
		t_Value := v_Name . "SaveInput"
		
		%t_Value% := v_Value
	}
	
	for v_Name, v_Value in SettingEasterEggs
	{
		
		%v_Name% := v_Value
		IniRead, t_Value, % IniFile, % IniFileSection, % v_Name
		%v_Name% := t_Value
		
		t_Value := v_Name . "SaveInput"
		
		%t_Value% := v_Value
	}
}


ShowDiscordServer() {
	global
	Clipboard := "discord.gg/kMZ2zcWkFM"
	Msgbox, Macro Support Server: discord.gg/kMZ2zcWkFM (Copied to clipboard)
}


CheckForNewVersions(FileVersion) {
	MacroVersionsLink := "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/Gacha%20Macro%20Version.txt"
	whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
	whr.Open("GET", MacroVersionsLink, true)
	whr.Send()
	whr.WaitForResponse()
	
	MacroVersions := whr.ResponseText
	if RegExMatch(MacroVersions, "Macro Version: (v\d+\.\d+)", match) then
		MacroVersion := match1
		
	if RegExMatch(MacroVersions, "Gui Version: (v\d+\.\d+)", match) then
		GuiVersion := match1
		
	; This is the gui
	
	if (FileVersion != GuiVersion) then
	{
		ShowDiscordServer()
		
		SplitPath, % A_ScriptFullPath, MacroName
		
		if FileExist(A_ScriptDir . "\Download New Versions.ahk") then
		{
			MsgboxMessage := "This gui is outdated.`nWould you like to run the version downloader?"
			Msgbox, 4, % MacroName, % MsgboxMessage
			IfMsgBox, Yes
			{
				Run, % A_ScriptDir . "\Download New Versions.ahk"
				ExitApp
			}
		}
		else
		{
			MsgboxMessage := "This gui is outdated...`nIt seems you don't have the version downloader."
			MsgboxMessage .= " Would you like to download it?"
			Msgbox, 4, % MacroName, % MsgboxMessage
			IfMsgBox, Yes
			{
				DownloadNewVersionsURL := "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/Download%20New%20Versions.ahk"
				UrlDownloadToFile, % DownloadNewVersionsURL, % A_ScriptDir . "\Download New Versions.ahk"
				if FileExist(A_ScriptDir . "\Download New Versions.ahk") then
					Msgbox, Download successful.
				else
					Msgbox, Download failed, download from the GitHub repo instead.
			}
		}
	}
}


FileToBase64(FilePath)
{
    File := FileOpen(FilePath, "r")
    if !IsObject(File)
        return ""

    Size := File.Length
    VarSetCapacity(Data, Size, 0)
    File.RawRead(Data, Size)
    File.Close()

    DllCall("Crypt32.dll\CryptBinaryToString"
        , "Ptr", &Data
        , "UInt", Size
        , "UInt", 0x40000001 ; BASE64 | NOCRLF
        , "Ptr", 0
        , "UInt*", Length)

    VarSetCapacity(Base64, Length * 2, 0)

    DllCall("Crypt32.dll\CryptBinaryToString"
        , "Ptr", &Data
        , "UInt", Size
        , "UInt", 0x40000001
        , "Str", Base64
        , "UInt*", Length)

    return Base64
}


Draw_Outline(Gui_Name,x,y,w,h,Color:="Black",thickness:=1){
    x2:=X+W-thickness
    Gui,% Gui_Name ":Add",Progress,% "x" X " y" Y " w" W " h" thickness " Background" Color 
    Gui,% Gui_Name ":Add",Progress,% "x" X " y" Y " w" thickness " h" H " Background" Color 
    Gui,% Gui_Name ":Add",Progress,% "x" X " y" Y+H-thickness " w" W " h" thickness " Background" Color 
    Gui,% Gui_Name ":Add",Progress,% "x" X+W-thickness " y" Y " w" thickness " h" H " Background" Color     
}
Draw_Line(Gui_Name,x,y,w,h,color){
    Gui,% Gui_Name ":Add",Progress,% "x" X " y" Y " w" W " h" H " Background" Color 
}


WM_LBUTTONDOWN(wParam, lParam, msg, hwnd) {
		if (A_GuiControl == "") then
			PostMessage, 0xA1, 2,,, A
}


#If


*$f7::
Reload
return


*$End::
ExitApp
return


RemoveTT:
ToolTip
return
