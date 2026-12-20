CheckForNewVersions("v1.28")

#IfWinActive, ahk_exe RobloxPlayerBeta.exe
#SingleInstance Force
SetWorkingDir %A_ScriptDir%
Process Priority,, High

#NoEnv
#MaxHotkeysPerInterval 99000000
#HotkeyInterval 99000000
#KeyHistory 0
ListLines Off
SetBatchLines, -1
SetKeyDelay, -1 ; , -1
SetMouseDelay, -1
;SetDefaultMouseSpeed, 0
SetWinDelay, -1
SetControlDelay, -1

DllCall("ntdll\ZwSetTimerResolution", "UInt", 5000, "UInt", 1, "UInt*", currentRes)

CoordMode, Mouse, Screen
CoordMode, Pixel, Screen
CoordMode, ToolTip, Screen

SetUiNavi()
; The whole thing above does:
; gets the roblox settings file
; checks to see if you have ui navi set to true
; if not then it sets it to true
global UiNaviKey := "{SC02B}"

global IniFile := A_ScriptDir . "\Menu Gacha Macro Settings.ini"
global IniFileSection := "Stored Variables"
if !FileExist(IniFile) then
{
	Msgbox, Open The Gui First.
	ExitApp
}

IniRead, GachaGuyDetectionOffset, % IniFile, % IniFileSection, GachaGuyDetectionOffset
IniRead, ChairSlot, % IniFile, % IniFileSection, ChairSlot
IniRead, ForceFieldWaitTime, % IniFile, % IniFileSection, ForceFieldWaitTime
IniRead, ForceFieldCutoff, % IniFile, % IniFileSection, ForceFieldCutoff
IniRead, ForceFieldCheckDuration, % IniFile, % IniFileSection, ForceFieldCheckDuration
IniRead, PixelOffset, % IniFile, % IniFileSection, PixelOffset
IniRead, ScreenshotInterval, % IniFile, % IniFileSection, ScreenshotInterval
IniRead, SilverCutoff, % IniFile, % IniFileSection, SilverCutoff
IniRead, SleepTimer, % IniFile, % IniFileSection, SleepTimer
IniRead, InputBlock, % IniFile, % IniFileSection, InputBlock
IniRead, TimeGainedToolTip, % IniFile, % IniFileSection, TimeGainedToolTip
IniRead, ForceFieldWaitCheckDetection, % IniFile, % IniFileSection, ForceFieldWaitCheckDetection
IniRead, ForceFieldWaitDetection, % IniFile, % IniFileSection, ForceFieldWaitDetection
IniRead, WebhookURL, % IniFile, % IniFileSection, WebhookURL
IniRead, ScreenshotWebhookURL, % IniFile, % IniFileSection, ScreenshotWebhookURL
IniRead, DiscordUserID, % IniFile, % IniFileSection, DiscordUserID
IniRead, SnarvCutoff, % IniFile, % IniFileSection, SnarvCutoff
IniRead, HoppaCutoff, % IniFile, % IniFileSection, HoppaCutoff
IniRead, PercCutoff, % IniFile, % IniFileSection, PercCutoff
IniRead, StartHotkey, % IniFile, % IniFileSection, StartHotkey
IniRead, StopHotkey, % IniFile, % IniFileSection, StopHotkey

IniRead, ErrorIgnore, % IniFile, % IniFileSection, ErrorIgnore
IniRead, DisconnectDetection, % IniFile, % IniFileSection, DisconnectDetection
IniRead, ScrollAutoPop, % IniFile, % IniFileSection, ScrollAutoPop
IniRead, PlayerCountCutoff, % IniFile, % IniFileSection, PlayerCountCutoff
IniRead, PlayerDetectionPath, % IniFile, % IniFileSection, PlayerDetectionPath

global InputBlock := InputBlock == "On"
global TimeGainedToolTip := TimeGainedToolTip == "On"
global ForceFieldWaitDetection := ForceFieldWaitDetection == "On"
global HasSilverCutoff := SilverCutoff != "None"
global HasRealWebhook := CheckRealWebhook(WebhookURL)
global HasSnarvCutoff := SnarvCutoff == "On"
global HasHoppaCutoff := HoppaCutoff == "On"
global HasPercCutoff := PercCutoff == "On"
if (StartHotkey != "ERROR" && StartHotkey != "" && StopHotkey != "ERROR" && StopHotkey != "") then
{
	Hotkey, IfWinActive, ahk_exe RobloxPlayerBeta.exe
	Hotkey, % StartHotkey, StartGachaMacro, On
	StartHotkeyError := ErrorLevel
	Hotkey, % StopHotkey, StopGachaMacro, On
	StopHotkeyError := ErrorLevel
	
	if (StartHotkeyError == 2) then
		Msgbox, % "START hotkey is not supported, please pick a different one."
	else
	if (StopHotkeyError == 2) then
		Msgbox, % "STOP hotkey is not supported, please pick a different one."
}

global DisconnectDetection := DisconnectDetection == "On" ; idk
global ScrollAutoPop := ScrollAutoPop == "On"
if (PlayerCountCutoff == "ERROR") then
	PlayerCountCutoff := 1
global PlayerDetectionStop := false
if (PlayerDetectionPath != "Off" && PlayerDetectionPath != "ERROR") then
	PlayerDetectionStop := PlayerDetectionPath == "Stop"

if (!A_IsAdmin && InputBlock) then
{
	Run, *RunAs "%A_AhkPath%" "%A_ScriptFullPath%"
	ExitApp
	return
}

if (DisconnectDetection) then ; gets file paths for disconnect screenshots
{
	global DisconnectSSC := 0 ; disconnect screenshot count
	global DisconnectScreenshots := []
	global OkButtonFilePath := ""
	global ReconnectButtonFilePath := ""
	
	Loop, Files, % A_ScriptDir . "\DisconnectScreenshots\*.png", FR
	{
		SplitPath, A_LoopFilePath, name, dir, ext, name_no_ext, drive
		if InStr(name_no_ext, "connect") then
		{
			;DisconnectSSC := DisconnectSSC + 1
			
			if InStr(name_no_ext, "ok") then
				OkButtonFilePath := A_LoopFileFullPath
			else
			if (InStr(name_no_ext, "reconnect") && !InStr(name_no_ext, "clicked")) then
				ReconnectButtonFilePath := A_LoopFileFullPath
			
			DisconnectScreenshots.Push(A_LoopFilePath) ; puts file path in array
		}
		else
			continue
	}
}

if (HasSilverCutoff) then ; gets file paths for silver screenshots
{
	global SilverScreenshot := ""
	
	Loop, Files, % A_ScriptDir . "\*.png", FR
	{
		SplitPath, A_LoopFilePath, name, dir, ext, name_no_ext, drive
		SilverCutoffFormat := StrReplace(SilverCutoff, " ")
		StringLower, SilverCutoffFormat, SilverCutoffFormat
		if (InStr(name_no_ext, "silver") && name_no_ext == SilverCutoffFormat) then
			SilverScreenshot := A_LoopFilePath
		else
			continue
	}
}

global ScrollSSC := 0 ; scroll screenshot count
global ScrollScreenshots := []
global ScrollNames := []
Loop, Files, % A_ScriptDir . "\*.png", FR
{
	SplitPath, A_LoopFilePath, name, dir, ext, name_no_ext, drive
	
	if ((dir == A_ScriptDir . "\ScrollScreenshots") && (InStr(name_no_ext, "scroll"))) then
	{
		ScrollSSC := ScrollSSC + 1
		ScrollScreenshots.Push(A_LoopFilePath) ; puts file path in array
		ScrollNames.Push(StrSplit(name_no_ext, "scroll")[1])
	}
	else
		continue
}

for ScrollIndex, ScrollName in ScrollNames
{
	%ScrollName%Found := false
}

MenuButtonFilePath := A_ScriptDir . "\OtherScreenshots\menubutton.png"
Loop, Files, % A_ScriptDir . "\*.png", FR
{
	SplitPath, A_LoopFilePath, name, dir, ext, name_no_ext, drive
	if !FileExist(MenuButtonFilePath) then
	{
		if InStr(name_no_ext, "menu") then
			MenuButtonFilePath := A_LoopFilePath
		else
			continue
	}
}
global MenuDetectionVariation := 20
global MenuDetectionStartTime := 0

global GlobalDisconnectDetectionVariation := 40
global OkDetectionVariation := 40
global ReconnectDetectionVariation := 40

global WebhookMessage := ""

global MacroIndex := 0 ; how many times it has looped
global MacroForceStop := false
global RobloxID := 0
global Roblox_X := 0
global Roblox_Y := 0
global Roblox_W := 0
global Roblox_H := 0
global ShowedErrorText := false

global DelayBetweenMenuSpawn := 10 ; 10 seconds
global SleepTimer_Miliseconds := SleepTimer * 1000
global MenuButtonShowTime := 6
global MenuButtonShowTime_Miliseconds := MenuButtonShowTime * 1000
global TimeGained := 0
global TimeGainedOutputText := ""
global ToolTipCords := [A_ScreenWidth // 1.52, A_ScreenHeight // 1.91, A_ScreenWidth // 1.52, A_ScreenHeight // 2]
global ScreenshotFilePath := ""

global ResolutionRatio := [A_ScreenWidth / 1920, A_ScreenHeight / 1080]
; ^ since the macro was tested and made in 1920x1080 environments

global PlayerCount := 0
global PlayerNameColors := ["0xE9EAE9"] ; , "0xB6B8B5"]
global PlayerNameDetectionVariation := 3
global PlayerSearchDetectionSections := [100 * ResolutionRatio[1], 75 * ResolutionRatio[2], 747 * ResolutionRatio[1], 1000 * ResolutionRatio[2] ; Left Section
		, 100 * ResolutionRatio[1], 75 * ResolutionRatio[2], 1684 * ResolutionRatio[1], 340 * ResolutionRatio[2] ; Top Section
		, 1177 * ResolutionRatio[1], 75 * ResolutionRatio[2], 1684 * ResolutionRatio[1], 1000 * ResolutionRatio[2] ; Right Section
		, 100 * ResolutionRatio[1], 765 * ResolutionRatio[2], 1684 * ResolutionRatio[1], 931 * ResolutionRatio[2]] ; Bottom Section

global ForceFieldColors := ["0xB9B496", "0x9FA16B", "0xC2C6A2", "0x50A787", "0xD3D8C8", "0xBBB699"]
global ForceFieldCount := 0
global ForceFieldWaitCount := 0
global ForceFieldWaitTime_Miliseconds := ForceFieldWaitTime * 1000
global ForceFieldCheckDuration_Miliseconds := ForceFieldCheckDuration * 1000
global ForceFieldCheckDuration_2_Miliseconds := ForceFieldWaitCheckDetection * 1000
global ForceFieldDetection_TopLeftCorner := [780 * ResolutionRatio[1], 370 * ResolutionRatio[2]]
global ForceFieldDetection_BottomRightCorner := [1140 * ResolutionRatio[1], 760 * ResolutionRatio[2]]
global ForceFieldDetectionVariation_1 := 20
global ForceFieldDetectionVariation_2 := 6
global ForceFieldCutoff_2 := Round(ForceFieldCutoff / 2)
global FirstForceFieldDetected := false
global ForceFieldSecondsLeft := 0
global ForceFieldMilisecondsLeft := 0

global GachaGuyColors := ["0xFBA7BD", "0x875445"
		, "0xF4D8BE", "0xC6B78F"
		, "0xDB8899", "0xBB7861"]
		
global GCGachaGuyColors := ["0x571C18"] ; GC meaning glowing chair
global GGDO := GachaGuyDetectionOffset ; shorter name
/*
global GachaGuyDetectionSections := [0 + GGDO, 0 + GGDO, 860 * ResolutionRatio[1], A_ScreenHeight - GGDO ; Left Section
        , 0 + GGDO, 0 + GGDO, A_ScreenWidth - GGDO, 480 * ResolutionRatio[2] ; Top Section
        , 1054 * ResolutionRatio[1], 0 + GGDO, A_ScreenWidth - GGDO, A_ScreenHeight - GGDO ; Right Section
        , 0 + GGDO, 700 * ResolutionRatio[2], A_ScreenWidth - GGDO, A_ScreenHeight - GGDO] ; Bottom Section
*/
; OLD ^^ --------------------------------------------------------------------------------------------------------------- OLD ^^

global GachaGuyDetectionSections := [0 + GGDO, 0 + GGDO, 780 * ResolutionRatio[1], A_ScreenHeight - GGDO ; Left Section
        , 0 + GGDO, 0 + GGDO, A_ScreenWidth - GGDO, 370 * ResolutionRatio[2] ; Top Section
        , 1140 * ResolutionRatio[1], 0 + GGDO, A_ScreenWidth - GGDO, A_ScreenHeight - GGDO ; Right Section
        , 0 + GGDO, 760 * ResolutionRatio[2], A_ScreenWidth - GGDO, A_ScreenHeight - GGDO] ; Bottom Section

global GachaGuyCount := 0
global GachaGuyDetectionVariation := 3 ; 3
global GCGachaGuyDetectionVariation := 10 ; GC meaning glowing chair
global GachaGuyCheckDuration := 5
global GachaGuyCheckDuration_Miliseconds := GachaGuyCheckDuration * 1000
global GachaGuySpinStop := false
global GGx := 0 ; gacha guy found x
global GGy := 0 ; gacha guy found y
global GGFoundX := 0
global GGFoundY := 0
global GachaGuyErrorLevel := 1
global GCGachaGuyErrorLevel := 1 ; ; GC meaning glowing chair
global NoGachaGuyIndex := [] ; if no detect then it will go here and put the MacroIndex

global ScrollDetection_TopLeftCorner := [0, 0] ; [A_ScreenWidth // 4.09, A_ScreenHeight // 2.41]
global ScrollDetection_BottomRightCorner := [A_ScreenWidth, A_ScreenHeight] ; [A_ScreenWidth // 1.33, A_ScreenHeight // 1.08]
global ScrollDetectionVariation := 60 ; ~50-60 works if not highlighted (equipped), but if
; ^ the screenshots are highlighted then make it ~70+

global SilverDetection_TopLeftCorner := [0, A_ScreenHeight // 1.05] ; its on the far left so thats why x is 0
global SilverDetection_BottomRightCorner := [A_ScreenWidth // 15.23, A_ScreenHeight] ; bottom of screen
global SilverDetectionVariation := 110
global LowSilver := false

global ScreenshotInterval_Miliseconds := ((ScreenshotInterval * 1000) * 60)
global ScreenshotIntervalWaitOffset := 10 * 1000 ; makes it 10 seconds
global LastScreenshot := 0
global LastScrollScreenshot := 0
return


StartGachaMacro:
WinGet, RobloxID, ID, A
WinGetPos, Roblox_X, Roblox_Y, Roblox_W, Roblox_H, ahk_id %RobloxID%
MatchComputerRes := A_ScreenWidth == 1920 and A_ScreenHeight == 1080
MatchRobloxRes := Roblox_X == 0 and Roblox_Y == 0 and Roblox_W == A_ScreenWidth and Roblox_H == A_ScreenHeight and MatchComputerRes
GoodToRun := MatchComputerRes and MatchRobloxRes
if (!GoodToRun and !ShowedErrorText) then
{
	ErrorText := ""
	if (!MatchComputerRes) then
		ErrorText .= "Make sure to be on 1920x1080 resolution for the macro to work."
	if (!MatchRobloxRes) then
		ErrorText .= "`nMake sure Roblox is fullscreened, meaning you can't see the tab or x at the top of the window."
	
	ErrorText .= "`nIf this is an error, press your start macro hotkey again."
	ShowedErrorText := true
	Msgbox % ErrorText
	return
}

MacroStartTime := A_TickCount ; sleep timer, etc
LastScreenshot := A_TickCount ; so screenshotinterval doesnt happen on first macroindex
SendWebhook("MACRO STARTED")
GoSub, GachaMacro
SetTimer, GachaMacro, % 1 * 1000
return


StopGachaMacro:
SetTimer, GachaMacro, Off
SendWebhook("MACRO ENDED")
reload
return


GachaMacro:
if (MacroForceStop) then
{
	SetTimer, GachaMacro, Off
	WebhookMessage := "MACRO STOPPED"
	SendWebhook(WebhookMessage, true)

	if (InputBlock) then
		BlockInput, Off
	return
}

MacroIndex++

ResetVariables()

ToolTip, , , , 1

if (InputBlock) then
	BlockInput, On

WinActivate, ahk_id %RobloxID%

UiNavigation()

ForceFieldStartTime_1 := A_TickCount

sleep, 3000 ; Bypasses lag if you spawn in while in a ping spike
GoSub, UseChair

GoSub, ResetCameraAngle

sleep, 2000 ; No more motion from resetting camera

for index, ForceFieldColorID in ForceFieldColors
{
	PixelSearch, FFx, FFy, % ForceFieldDetection_TopLeftCorner[1], % ForceFieldDetection_TopLeftCorner[2], % ForceFieldDetection_BottomRightCorner[1], % ForceFieldDetection_BottomRightCorner[2], % ForceFieldColorID, % ForceFieldDetectionVariation_1, Fast
	if (ErrorLevel = 0) then
	{
		FirstForceFieldDetected := true
		break
	}
}

if (FirstForceFieldDetected) then
{
	ForceFieldDetectionStartTime_1 := A_TickCount
	while ((A_TickCount - ForceFieldDetectionStartTime_1) < ForceFieldCheckDuration_Miliseconds && ForceFieldCount < ForceFieldCutoff)
	{
		for index, ForceFieldColorID in ForceFieldColors
		{
			PixelSearch, FFx, FFy, % ForceFieldDetection_TopLeftCorner[1], % ForceFieldDetection_TopLeftCorner[2], % ForceFieldDetection_BottomRightCorner[1], % ForceFieldDetection_BottomRightCorner[2], % ForceFieldColorID, % ForceFieldDetectionVariation_1, Fast
			if (ErrorLevel = 0) then
			{
				ForceFieldCount++
			}
		}
	}
}

if (ForceFieldCount < ForceFieldCutoff) then ; NO FF
{
	UiNavigation("", "Menu")
	
	WebhookMessage := "NO FORCE FIELD`nFORCE FIELD COUNT: " ForceFieldCount
	WebhookMessage .= "`nMACRO INDEX: " MacroIndex
	WebhookMessage .= "``````INFORMATION:`nAfter Unmenuing`nDid not detect force field at first (Duration)`nOr`nDid not capture enough force field pixels (Cutoff)``````"
	SendWebhook(WebhookMessage)

	if (InputBlock) then
		BlockInput, Off

	sleep, % DelayBetweenMenuSpawn * 1000
	SetTimer, GachaMacro, Off
	SetTimer, GachaMacro, % 1 * 1000
}

GachaGuyDetectionStartTime := A_TickCount
while ((A_TickCount - GachaGuyDetectionStartTime) < (GachaGuyCheckDuration_Miliseconds / 2) && GachaGuyCount <= 0 && GachaGuyErrorLevel == 1)
{
	for GGi, GachaGuyColorID in GachaGuyColors
	{
		for GSi, Cords in GachaGuyDetectionSections
		{
			; its 4 cords for every section
			; theres 4 sections
			; it goes: 1, 5, 9, 13
			Cords := GachaGuyDetectionSections ; makes it so that the pixel search doesnt go too far
			if (GSi == 1 or GSi == 5 or GSi == 9 or GSi == 13) then
			{
				PixelSearch, GGx, GGy, % Cords[GSi], % Cords[GSi + 1], % Cords[GSi + 2], % Cords[GSi + 3], % GachaGuyColorID, % GachaGuyDetectionVariation, Fast
				if (ErrorLevel == 0) then
				{
					GGFoundX := GGx
					GGFoundY := GGy
					GachaGuyErrorLevel := ErrorLevel
					break
				}
			}
		}
		
		if (GachaGuyErrorLevel == 1) then
		{
			if (!GachaGuySpinStop) then
			{
				sleep, 500
				SendInput, {,}
				sleep, 500
			}
		}
		else
		if (GachaGuyErrorLevel == 0) then
		{
			GachaGuyCount++
			GachaGuySpinStop := true
			break
		}
	}
	
	if (GachaGuyErrorLevel == 0) then
		break
}

if (GachaGuyCount <= 0) then ; no gacha guy from above
{
	GachaGuyDetectionStartTime := A_TickCount
	while ((A_TickCount - GachaGuyDetectionStartTime) < (GachaGuyCheckDuration_Miliseconds / 2) && GachaGuyCount <= 0 && GCGachaGuyErrorLevel == 1)
	{
		for GGi, GCGachaGuyColorID in GCGachaGuyColors
		{
			for GSi, Cords in GachaGuyDetectionSections
			{
				; its 4 cords for every section
				; theres 4 sections
				; it goes: 1, 5, 9, 13
				Cords := GachaGuyDetectionSections ; makes it so that the pixel search doesnt go too far
				if (GSi == 1 or GSi == 5 or GSi == 9 or GSi == 13) then
				{
					PixelSearch, GGx, GGy, % Cords[GSi], % Cords[GSi + 1], % Cords[GSi + 2], % Cords[GSi + 3], % GCGachaGuyColorID, % GCGachaGuyDetectionVariation, Fast
					if (ErrorLevel == 0) then
					{
						GGFoundX := GGx
						GGFoundY := GGy
						GCGachaGuyErrorLevel := ErrorLevel
						break
					}
				}
			}
			
			if (GCGachaGuyErrorLevel == 1) then
			{
				if (!GachaGuySpinStop) then
				{
					sleep, 500
					SendInput, {,}
					sleep, 500
				}
			}
			else
			if (GCGachaGuyErrorLevel == 0) then
			{
				GachaGuyCount++
				GachaGuySpinStop := true
				break
			}
		}
		
		if (GCGachaGuyErrorLevel == 0) then
			break
	}
}

if (GachaGuyCount >= 1) then
{
	if (GGFoundX) then
		GGx := GGFoundX
	if (GGFoundY) then
		GGy := GGFoundY
	
	PixelOffsetCords := [GGx, GGy
	, GGx - PixelOffset, GGy
	, GGx - PixelOffset, GGy - PixelOffset
	, GGx, GGy - PixelOffset
	, GGx + PixelOffset, GGy - PixelOffset
	, GGx + PixelOffset, GGy
	, GGx + PixelOffset, GGy + PixelOffset
	, GGx, GGy + PixelOffset
	, GGx - PixelOffset, GGy + PixelOffset]
	
	; ^ x cords are odd, y cords are even

	for index, CordValue in PixelOffsetCords
	{
		if (Mod(index, 2) == 1) then ; odd number, x cord
		{
			MouseMove, % CordValue, % PixelOffsetCords[index + 1] ; gets the y cords
			sleep, 20
			Loop, 5
			{
				SendInput, {click}
				sleep, 16
				SendInput, {click}
			}
		}
		else
			continue ; even number, y cord
	}
	
	sleep, 3000 ; Delay to let the captcha pop up
	
	SendInput, % UiNaviKey ; captcha
	sleep, 25
	Loop, 3
	{
		SendInput, {right}
		sleep, 25
	}
	Loop, 2
	{
		SendInput, {left}
		sleep, 25
	}
	SendInput, {enter down}
	sleep, 25
	SendInput, {enter up}
	sleep, 25
	SendInput, % UiNaviKey
	
	sleep, 2000
	
	;UiNavigation("") ; first dialogue
	SendInput, % UiNaviKey
	sleep, 25
	Loop, 3
	{
		SendInput, {left}
		sleep, 25
	}
	SendInput, {right}
	sleep, 25
	SendInput, {enter down}
	sleep, 25
	SendInput, {enter up}
	sleep, 25
	SendInput, % UiNaviKey
		
	sleep, 6000
	
	SendInput, % UiNaviKey
	sleep, 25
	Loop, 3
	{
		SendInput, {left}
		sleep, 25
	}
	SendInput, {enter down}
	sleep, 25
	SendInput, {enter up}
	sleep, 25
	SendInput, % UiNaviKey
	
	sleep, 250
	
	SendInput, % UiNaviKey
	sleep, 25
	Loop, 3
	{
		SendInput, {left}
		sleep, 25
	}
	SendInput, {right}
	sleep, 25
	SendInput, {enter down}
	sleep, 25
	SendInput, {enter up}
	sleep, 25
	SendInput, % UiNaviKey
	;UiNavigation("down") last dialogue
	
	; ^ the downs are because of the menu button.
	
	sleep, 25
	
	GoSub, UseChair
}
else ; NO GACHA GUY
{
	NoGachaGuyIndex.Push(MacroIndex)
	WebhookMessage := "NO GACHA GUY`nNO GACHA GUY COUNT: " NoGachaGuyIndex.MaxIndex()
	WebhookMessage .= "`nMACRO INDEX: " MacroIndex
	WebhookMessage .= "`n``````INFORMATION:`n"
	WebhookMessage .= "Did not detect gacha guy (Duration)`nOr`nDid not capture enough gacha guy pixels (Cutoff)``````"
	SendWebhook(WebhookMessage)
	
	if (NoGachaGuyIndex.MaxIndex() >= 3) then ; didnt detect gacha guy 3+ times
	{
		if (NoGachaGuyIndex[NoGachaGuyIndex.MaxIndex()] - NoGachaGuyIndex[NoGachaGuyIndex.MaxIndex() - 2] == 2) then
		{
			; ^ didnt detect 3 times in a row
			UiNavigation("", "Menu")
			
			MacroForceStop := true

			if (InputBlock) then
				BlockInput, Off
			
			sleep, 500
			
			WebhookMessage := "NO GACHA GUY 3 TIMES IN A ROW"
			WebhookMessage .= "`nMOST LIKELY HAVE DIED"
			SendWebhook(WebhookMessage, true)

			SetTimer, GachaMacro, Off
			
			NoGachaGuyIndex := []
			return
		}
		NoGachaGuyIndex := []
	}
}

SendInput, `` ; open inv
sleep, 1000 ; let inv open

for SLindex, SLFilePath in ScrollScreenshots
{
	if !FileExist(SLFilePath) then
		continue
	
	ImageSearch, SLx, SLy, % ScrollDetection_TopLeftCorner[1], % ScrollDetection_TopLeftCorner[2], % ScrollDetection_BottomRightCorner[1], % ScrollDetection_BottomRightCorner[2], % "*" ScrollDetectionVariation " " SLFilePath
	if (ErrorLevel = 0) then
	{
		for ScrollIndex, ScrollName in ScrollNames
		{
			if InStr(SLFilePath, ScrollName) then
			{
				if !(%ScrollName%Found) then
				{
					StringUpper, UpperCaseScrollName, ScrollName
					ScreenshotScrollFilePath := A_ScriptDir . "\Screenshots" . "\Index" . MacroIndex . "Scroll" . UpperCaseScrollName . "Screenshot.png"
					TakeScreenshot(ScreenshotScrollFilePath)
					LastScrollScreenshot := A_TickCount
					while (!FileExist(ScreenshotIntervalFilePath) && (A_TickCount - LastScrollScreenshot) <= 1 * 1000)
						sleep, 100
					
					if (MacroIndex > 1) then
						SendWebhook("ROLLED: " UpperCaseScrollName, true, ScreenshotScrollFilePath)
				}
				if !(MacroIndex > 1) then
					%ScrollName%Found := true
			
				if (HasSnarvCutoff && InStr(ScrollName, "snarv")) then
				{
					SendWebhook("SNARV CUTOFF ON`nSTOPPING MACRO")
					MacroForceStop := true
				}

				if (HasHoppaCutoff && InStr(ScrollName, "hoppa")) then
				{
					SendWebhook("HOPPA CUTOFF ON`nSTOPPING MACRO")
					MacroForceStop := true
				}
				
				if (HasPercCutoff && InStr(ScrollName, "perc")) then
				{
					SendWebhook("PERC CUTOFF ON`nSTOPPING MACRO")
					MacroForceStop := true
				}
				
				if (ScrollAutoPop) then
				{
					MouseMove, SLx, SLy
					sleep, 250 ; delay
					SendInput, {click}
					sleep, 250 ; delay
					SendInput, `` ; inv is already opened so this closes it
					sleep, 250 ; delay
					MouseMove, % PixelOffsetCords[1], % PixelOffsetCords[2] ; moves to a clickable place
					sleep, 250 ; delay
					SendInput, {click} ; pops scroll
					sleep, 250 ; delay
					SendInput, `` ; inv is already closed so this opens it
					sleep, 250
					SendInput, % ChairSlot ChairSlot ; equips and unequips chair so you have nothing equipped
				}
			}
		}
	}
}

if !(LowSilver) then
{
	if FileExist(SilverScreenshot) then
	{
		ImageSearch, SRx, SRy, % SilverDetection_TopLeftCorner[1], % SilverDetection_TopLeftCorner[2], % SilverDetection_BottomRightCorner[1], % SilverDetection_BottomRightCorner[2], % "*" SilverDetectionVariation " " SilverScreenshot
		if (ErrorLevel = 0) then
		{
			MacroForceStop := true
			LowSilver := true
			SendWebhook("LOW ON SILVER", true)
		}
	}
}

sleep, 1000 ; let checks happen
SendInput, `` ; close inv

if (TimeGainedToolTip && PlayerDetectionPath != "Stop" && PlayerDetectionPath != "Hop") then
{
	; TimeGained gets turned into seconds and minutes
	TimeGainedOutputText := "Time Gained: " Round((TimeGained / 1000), 0) " Seconds (" Round((TimeGained / 60000), 2) " Minute(s))"
	ToolTip, % TimeGainedOutputText, % ToolTipCords[1], % ToolTipCords[2], 1
}

if ((A_TickCount - LastScreenshot) >= ScreenshotInterval_Miliseconds) then
{
	; ^ if the time between current and last screenshot is more than
	; whatever screenshotinterval is
	
	; Minimizing delay (well at least it should)
	/*
	ForceFieldMilisecondsLeft := (ForceFieldWaitTime_Miliseconds - (A_TickCount - ForceFieldStartTime_1))
	if (((A_TickCount - LastScreenshot) + (ForceFieldMilisecondsLeft)) > ScreenshotInterval_Miliseconds - ScreenshotIntervalWaitOffset) then
		sleep, % ScreenshotInterval_Miliseconds - (A_TickCount - LastScreenshot) + ScreenshotIntervalWaitOffset
	*/
	
	LastScreenshot := A_TickCount
	ScreenshotIntervalFilePath := A_ScriptDir . "\Screenshots" . "\Index" . MacroIndex . "Screenshot.png"
	TakeScreenshot(ScreenshotIntervalFilePath)
	while (!FileExist(ScreenshotIntervalFilePath) && (A_TickCount - LastScreenshot) <= 1 * 1000)
		sleep, 100
	
	SendWebhook("SCREENSHOT INTERVAL`nMACRO INDEX: " MacroIndex, false, ScreenshotIntervalFilePath)
}

if (InputBlock) then
	BlockInput, Off

while ((A_TickCount - ForceFieldStartTime_1) < (ForceFieldWaitTime_Miliseconds))
{
	if (ForceFieldWaitDetection) then
	{
		Temp_ForceFieldWaitCount := ForceFieldWaitCount ; 0
		ForceFieldDetectionStartTime_2 := A_TickCount
		while ((A_TickCount - ForceFieldDetectionStartTime_2) < ForceFieldCheckDuration_2_Miliseconds && Temp_ForceFieldWaitCount < ForceFieldCutoff_2)
		{
			for index, ForceFieldColorID in ForceFieldColors
			{
				PixelSearch, FFx, FFy, % ForceFieldDetection_TopLeftCorner[1], % ForceFieldDetection_TopLeftCorner[2], % ForceFieldDetection_BottomRightCorner[1], % ForceFieldDetection_BottomRightCorner[2], % ForceFieldColorID, % ForceFieldDetectionVariation_2, Fast
				if (ErrorLevel = 0) then
				{
					Temp_ForceFieldWaitCount++
					if (Temp_ForceFieldWaitCount >= ForceFieldCutoff_2) then
						break
				}
			}
		}
		
		if (Temp_ForceFieldWaitCount < ForceFieldCutoff_2) then ; NO FF
		{
			MacroForceStop := true
			UiNavigation("", "Menu")
			
			WebhookMessage := "NO FORCE FIELD`nFORCE FIELD COUNT: " Temp_ForceFieldWaitCount
			WebhookMessage .= "`nMACRO INDEX: " MacroIndex
			WebhookMessage .= "``````INFORMATION:`nDuring Force Field Wait`nDid not detect force field at first (Duration)`nOr`nDid not capture enough force field pixels (Cutoff)``````"
			SendWebhook(WebhookMessage)
			
			sleep, % DelayBetweenMenuSpawn * 1000
			SetTimer, GachaMacro, Off
			SetTimer, GachaMacro, % 1 * 1000
			break
		}
	}
	
	if (DisconnectDetection) then
	{
		if (DisconnectSearch()) then
			break
	}
	
	if (PlayerDetectionPath != "ERROR" && PlayerDetectionPath != "" && PlayerDetectionPath != "Off") then
	{
		if (PlayerSearch()) then
			break
	}
	
	if (TimeGainedToolTip && PlayerDetectionPath != "Stop" && PlayerDetectionPath != "Hop") then
	{
		ForceFieldSecondsLeft := Round((ForceFieldWaitTime_Miliseconds - (A_TickCount - ForceFieldStartTime_1)) / 1000, 0)
		ToolTip, % "Waiting: " ForceFieldSecondsLeft " seconds...", % ToolTipCords[3], % ToolTipCords[4], 2
	}
}

if (InputBlock) then
	BlockInput, On

WinActivate, ahk_id %RobloxID%

ToolTip, , , , 2 ; removes the tooltip
TimeGained := TimeGained + (A_TickCount - ForceFieldStartTime_1)

if (TimeGainedToolTip) then
{
	; TimeGained gets turned into seconds and minutes
	TimeGainedOutputText := "Time Gained: " Round((TimeGained / 1000), 0) " Seconds (" Round((TimeGained / 60000), 2) " Minute(s))"
	ToolTip, % TimeGainedOutputText, % ToolTipCords[1], % ToolTipCords[2], 1
}

UiNavigation("", "Menu")

if (SleepTimer) then
{
	if (SleepTimer_Miliseconds >= (A_TickCount - MacroStartTime)) then
	{
		MacroForceStop := true
		SendWebhook("HIT SLEEP TIMER`nMACRO INDEX: " MacroIndex)
	}
}

sleep, % DelayBetweenMenuSpawn * 1000 ; delay so the play button can show up again.
ResetVariables()
return


ResetCameraAngle:
SendInput, {,}
Loop, 12
{
	sleep, 25
	SendInput, {PgUp}
}
Loop, 3
{
	sleep, 25
	SendInput, {PgDn}
}
Loop, 12
{
	sleep, 25
	SendInput, i
}
Loop, 4
{
	sleep, 25
	SendInput, o
}
return


UseChair:
global ChairSlot, Roblox_W, Roblox_H

MouseMove, % Round(Roblox_W / 2), % Round(Roblox_H /2)

sleep, 25

SendInput, % ChairSlot
SendInput, {click}
Loop, 20
{
	sleep, 25
	SendInput, {click}
}
sleep, 25
SendInput, % ChairSlot
return


ResetVariables() {
	global
	
	FirstForceFieldDetected := false
	ForceFieldCount := 0
	GachaGuyErrorLevel := 1
	GachaGuyCount := 0
	GachaGuySpinStop := false
	Temp_ForceFieldWaitCount := 0
	PixelOffsetCords := []
}


UiNavigation(Direction := "", IsMenu := "") {
	global
	
	WinActivate, ahk_id %RobloxID%
	
	sleep, 25
	
	SendInput, % UiNaviKey
	sleep, 25
	if (Direction != "") then
	{
		SendInput, {%Direction%}
		sleep, 25
	}
	else
	if (IsMenu != "") then
	{
		SendInput, {down}
		sleep, 25
		SendInput, {right}
		sleep, 25
		SendInput, {left}
		sleep, 25
	}
	SendInput, {enter}
	sleep, 25
	SendInput, % UiNaviKey
	
	if (FileExist(MenuButtonFilePath) && Direction == "" && IsMenu != "") then
	{
		;sleep, % 1 * 1000
		MenuDetectionStartTime := A_TickCount
		InMenu := false
		while (!InMenu && (A_TickCount - MenuDetectionStartTime) <= 2 * 1000) ; 2 second cutoff
		{
			ImageSearch, FoundX, FoundY, % A_ScreenWidth / 2, 0, % A_ScreenWidth, % A_ScreenHeight / 2, % "*" MenuDetectionVariation " " MenuButtonFilePath
			if (ErrorLevel == 0) then
			{
				SendInput, % UiNaviKey
				sleep, 25
				SendInput, {enter}
				sleep, 25
				SendInput, % UiNaviKey
				sleep, 250
			}
			else
			if (ErrorLevel == 1) then
			{
				; cant find
				InMenu := true
			}
		}
		
		if (!InMenu) then
			SendWebhook("MAY NOT BE IN MENU`nMACRO INDEX: " MacroIndex, true)
	}
}


PlayerSearch() {
	global
	
	PlayerCount := 0
	
	for index, value in PlayerNameColors
	{
		for PSi, Cords in PlayerSearchDetectionSections ; im using this so it doesnt detect ff
		{
			Cords := PlayerSearchDetectionSections ; makes it so that the pixel search doesnt go too far
			if (PSi == 1 or PSi == 5 or PSi == 9 or PSi == 13) then
			{
				PixelSearch, Plx, Ply, % Cords[PSi], % Cords[PSi + 1], % Cords[PSi + 2], % Cords[PSi + 3], % value, % PlayerNameDetectionVariation, Fast
				if (ErrorLevel == 0) then
					PlayerCount++
			}
			
			if (PlayerCount >= PlayerCountCutoff) then
				break
		}
		
		if (PlayerCount >= PlayerCountCutoff) then
			break
	}
	
	if (PlayerCount >= PlayerCountCutoff) then
	{
		UiNavigation("", "Menu")
		SetTimer, GachaMacro, Off
		if (PlayerDetectionPath == "Stop") then
		{
			MacroForceStop := true
			SendWebhook("DETECTED PLAYER`nDETECTION PATH: " PlayerDetectionPath "`nPLAYER CORDS: " Plx ", " Ply)
		}
		else
		if (PlayerDetectionPath == "Hop") then
		{
			SendWebhook("DETECTED PLAYER`nDETECTION PATH: " PlayerDetectionPath "`nPLAYER CORDS: " Plx ", " Ply, true)
		
			sleep, % 8 * 1000
			SendInput, % UiNaviKey
			sleep, 25
			SendInput, {down}
			sleep, 25
			SendInput, {down}
			sleep, 25
			SendInput, {enter}
			sleep, 25
			SendInput, % UiNaviKey
			
			sleep, 25
			
			SendInput, % UiNaviKey
			sleep, 25
			SendInput, {right}
			sleep, 25
			SendInput, {right}
			sleep, 25
			SendInput, {enter}
			sleep, 25
			SendInput, % UiNaviKey
			
			sleep, 25
			
			SendInput, % UiNaviKey
			sleep, 25
			SendInput, {down}
			sleep, 25
			SendInput, {down}
			sleep, 25
			Loop, 3
			{
				SendInput, {down}
				sleep, 25
			}
			SendInput, {enter}
			sleep, 25
			SendInput, % UiNaviKey
			sleep, % 15 * 1000
			
			SetTimer, GachaMacro, % 1 * 1000
		}
		
		return true
	}
}


DisconnectSearch() {
	global
	
	for DCi, DCFP in DisconnectScreenshots
	{
		if FileExist(DCFP) then
		{
			ImageSearch, Dx, Dy, 0, 0, % A_ScreenWidth, % A_ScreenHeight, % "*" GlobalDisconnectDetectionVariation " " DCFP
			if (ErrorLevel == 0) then
			{
				SendWebhook("DISCONNECTED")
				sleep, 500
				ImageSearch, Rx, Ry, 0, 0, % A_ScreenWidth, % A_ScreenHeight, % "*" ReconnectDetectionVariation " " ReconnectButtonFilePath
				if (ErrorLevel == 0) then
				{
					MouseMove, % Rx, % Ry
					sleep, 25
					SendInput, {click}
					SendWebhook("DISCONNECTED``````INFORMATION:`nMost likely account disconnected by bad connection.``````TRYING TO REJOIN")
					sleep, % 30 * 1000
					SetTimer, GachaMacro, Off
					SetTimer, GachaMacro, % 1 * 1000
					return true
				}
				else
				if (ErrorLevel == 1) then
				{
					ImageSearch, Ox, Oy, 0, 0, % A_ScreenWidth, % A_ScreenHeight, % "*" OkDetectionVariation " " OkButtonFilePath
					if (ErrorLevel == 0) then
						SendWebhook("DISCONNECTED``````INFORMATION:`nMost likely account disconnected by same account launch.``````", true)
				}
				
				SetTimer, GachaMacro, Off
				return true
			}
		}
	}
}


TakeScreenshot(SSFilePath) {
	; SSFilePath stands for ScreenshotFilePath
	global
	
	SplitPath, SSFilePath, , Screenshot_dir

	Clipboard := "Taking Screenshot..."
	
	SendInput, {alt down}
	sleep, 25
	SendInput, {PrintScreen}
	sleep, 25
	SendInput, {alt up}
	ClipboardTime := A_TickCount
	while (Clipboard == "Taking Screenshot..." && (A_TickCount - ClipboardTime) <= 1 * 1000)
		sleep, 100
	
	if FileExist(Screenshot_dir) then
		RunWait, PowerShell -Command "Add-Type -AssemblyName System.Windows.Forms; $clipboard = [Windows.Forms.Clipboard]::GetImage(); $clipboard.Save('%SSFilePath%')",, Hide
	; ^ this just makes it so that the screenshot
	; (which is on clipboard) goes to "SSFilePath"
	; that is all.
	
	return FileExist(SSFilePath) == "A"
}


SendWebhook(Message := "", Ping := false, ImagePath := "") {
	global
	
	if (!HasRealWebhook) then
		return "No Real Webhook"
	
	if (WebhookURL != "") then
	{
		if (Ping) then
			Message .= "`n<@" DiscordUserID ">"
			
		if Instr(Message, "NO") then
		{
			ToolTip, , , , 1
			ToolTip, , , , 2
		}
		
		TempLogFile := A_ScriptDir . "\DiscordWebhook\DiscordWebhookLog.txt"
		TempMessageSendFile := A_ScriptDir . "\DiscordWebhook\DiscordWebhookMessage.txt"
		FileDelete, %TempMessageSendFile%
		FileAppend, %Message%, %TempMessageSendFile%
		
		Webhook := WebhookURL
		if (ImagePath != "" && FileExist(ImagePath) && ScreenshotWebhookURL != "") then
			Webhook := ScreenshotWebhookURL
		
		Command := "curl -s -X POST """ Webhook """"
		Command .= " -F ""content=<" TempMessageSendFile """"
		if (ImagePath != "" && FileExist(ImagePath)) then
			Command .= " -F ""files[0]=@" ImagePath """"
		Command .= " -o """ TempLogFile """"
		
		RunWait, % ComSpec " /C " Command,, Hide
		FileRead, Response, %TempLogFile%
		return Response
	}
}


ShowDiscordServer() {
	global
	
	IniRead, DiscordServerShown, % IniFile, % IniFileSection, DiscordServerShown
	DiscordServerShown := DiscordServerShown != "ERROR" && DiscordServerShown != ""
	if (!DiscordServerShown) then
	{
		Msgbox, 4, Discord Server, Macro Support Server: discord.gg/kMZ2zcWkFM (Copy to clipboard?)
		IfMsgBox, Yes
			Clipboard := "discord.gg/kMZ2zcWkFM"
		IniWrite, 1, % IniFile, % IniFileSection, DiscordServerShown
		; 1 is also true in ahk
	}
}


SetUiNavi() {
	if InStr(A_AppData, "Roaming") then
		SplitPath, A_AppData, name, dir, ext, name_no_ext, drive
	global RobloxADPath := dir . "\Local\Roblox"
	Loop, Files, %RobloxADPath%\GlobalBasicSettings*.xml
	{
		if RegExMatch(A_LoopFileName, "^GlobalBasicSettings(_\d+)?\.xml$")
		{
			if FileExist(A_LoopFileFullPath)
			{
				global GlobalBasicSettingsFilePath := A_LoopFileFullPath
				Attributes := FileExist(GlobalBasicSettingsFilePath)
				FileSetAttrib, -R, % GlobalBasicSettingsFilePath
				break
			}
		}
	}
	FileRead, Contents, %GlobalBasicSettingsFilePath%
	if RegExMatch(Contents, "<bool name=""UiNavigationKeyBindEnabled"">(?!true</bool>)(.*?)</bool>", match) then
	{
		global UiNavi := match1
		Contents := RegExReplace(Contents, "<bool name=""UiNavigationKeyBindEnabled"">(?!true</bool>)(.*?)</bool>", "<bool name=""UiNavigationKeyBindEnabled"">true</bool>")
		FileDelete, %GlobalBasicSettingsFilePath%
		FileAppend, %Contents%, %GlobalBasicSettingsFilePath%
		Loop
		{
			if FileExist(GlobalBasicSettingsFilePath) then
			{
				Attributes := FileExist(GlobalBasicSettingsFilePath)
				FileSetAttrib, +R, % GlobalBasicSettingsFilePath
				break
			}
			sleep, 100
		}
		FileSetAttrib, +R, % GlobalBasicSettingsFilePath
		
		if WinExist("ahk_exe RobloxPlayerBeta.exe") then
			Msgbox, % "Please fully restart Roblox for the macro to work."
	}
	FileSetAttrib, +R, % GlobalBasicSettingsFilePath
}


CheckRealWebhook(webhookurl) {
	if (webhookurl == "") then
		return "No Webhook"
	
	whr := ComObjCreate("WinHttp.WinHttpRequest.5.1")
	whr.Open("GET", webhookurl, true)
	whr.Send()
	whr.WaitForResponse()

	FullWBURLText := whr.ResponseText

	if (RegExMatch(FullWBURLText, """code"":\s*(\d+)", WBCode))
		return false ; makes it false so HASRealWebhook becomes false because you only get the code when its deleted
	else
		return true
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
	
	if (FileVersion != MacroVersion) then
	{
		ShowDiscordServer()
		
		SplitPath, % A_ScriptFullPath, MacroName
		
		if FileExist(A_ScriptDir . "\Download New Versions.ahk") then
		{
			MsgboxMessage := "This macro is outdated.`nWould you like to run the version downloader?"
			Msgbox, 4, % MacroName, % MsgboxMessage
			IfMsgBox, Yes
			{
				Run, % A_ScriptDir . "\Download New Versions.ahk"
				ExitApp
			}
		}
		else
		{
			MsgboxMessage := "This macro is outdated...`nIt seems you don't have the version downloader."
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


#If

/*
$f5::
MouseGetPos, MouseX, MouseY,
PixelGetColor, Color, % MouseX, % MouseY
Msgbox % Color
return
*/


*$f7::
Reload
return


RemoveTT:
ToolTip
return
