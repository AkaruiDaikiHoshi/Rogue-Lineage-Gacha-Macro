CheckForNewVersions("v1.29")

#IfWinActive, ahk_exe RobloxPlayerBeta.exe
#SingleInstance Force
SetWorkingDir %A_ScriptDir%
Process Priority,, High

#NoEnv
#MaxHotkeysPerInterval 99000000
#HotkeyInterval 99000000
#KeyHistory 0
#MaxMem 4095
ListLines Off
SetBatchLines, -1
SetKeyDelay, -1
SetMouseDelay, -1
SetWinDelay, -1
SetControlDelay, -1

DllCall("ntdll\ZwSetTimerResolution", "UInt", 5000, "UInt", 1, "UInt*", currentRes)
DllCall("QueryPerformanceFrequency", "Int64*", qpcFreq)
DllCall("winmm\timeBeginPeriod", "UInt", 1)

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

GoSub, ReadIniVariables
SetTimer, CheckIniChanges, % 3 * 1000
GoSub, InitializeVariables

if (!A_IsAdmin && InputBlock) then
{
	Run *RunAs "%A_ScriptFullPath%"
	ExitApp
	return
}
return


StartGachaMacro:
GoSub, CheckForGui

MacroOn := true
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

GoSub, MacroStartMessage

if (BasicMode) then
{
	GoSub, BasicGachaMacro
	SetTimer, BasicGachaMacro, % 1 * 1000
}
else
{
	GoSub, GachaMacro
	SetTimer, GachaMacro, % 1 * 1000
}
return


StopGachaMacro:
MacroOn := false
SetTimer, GachaMacro, Off
SendWebhook("MACRO ENDED")
ReasonForReload := "Pressed Stop Macro Key"
Reload
return


GachaMacro:
if (MacroForceStop) then
{
	UiNavigation("", "Menu")
	
	SetTimer, GachaMacro, Off
	
	GoSub, TurnOffInputBlock
	
	Loop, 2
		ToolTip, , , , % A_Index

	SetTimer, ActivateClippingKey, -5000
	
	WebhookMessage := "MACRO STOPPED"
	SendWebhook(WebhookMessage, true)
	Reload
	return
}

if (MacroForceStop) then
	return

MacroIndex++

ResetVariables()

ToolTip, , , , 1

GoSub, TurnOffInputBlock

WinActivate, ahk_id %RobloxID%

UiNavigation()

ForceFieldStartTime_1 := A_TickCount

sleep, 3000 ; Bypasses lag if you spawn in while in a ping spike
GoSub, UseChair

GoSub, ResetCameraAngle

sleep, 2000 ; No more motion from resetting camera

/*
GoSub, ForceFieldBGDetection
SetTimer, ForceFieldBGDetection, % ForceFieldBGCheckInterval * 1000
GoSub, PlayerBGSearch
SetTimer, PlayerBGSearch, % PlayerNameBGCheckInterval * 1000
*/
GoSub, BGChecks
SetTimer, BGChecks, % BGCheckInterval * 1000

GachaGuyDetectionStartTime := A_TickCount
while ((A_TickCount - GachaGuyDetectionStartTime) < (GachaGuyCheckDuration_Miliseconds / 2) && GachaGuyCount <= 0 && GachaGuyErrorLevel == 1 && !MacroForceStop)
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
				send {,}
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
	while ((A_TickCount - GachaGuyDetectionStartTime) < (GachaGuyCheckDuration_Miliseconds / 2) && GachaGuyCount <= 0 && GCGachaGuyErrorLevel == 1 && !MacroForceStop)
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
					send, {,}
					sleep, 500
				}
			}
			else
			if (GCGachaGuyErrorLevel == 0) then
			{
				GachaGuyCount++
				GachaGuySpinStop := true
				break, 2
			}
		}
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
				send, {click}
				sleep, 16
				send, {click}
			}
		}
		else
			continue ; even number, y cord
	}
	
	sleep, 3000 ; Delay to let the captcha pop up
	
	GoSub, GachaGuyCaptchaDialogue
	
	sleep, 25
	
	GoSub, UseChair
}
else ; NO GACHA GUY
{
	if (MacroForceStop) then
	{
		SetTimer, GachaMacro, Off
		return
	}
	
	SetTimer, ActivateClippingKey, -5000
	
	NoGachaGuyIndex.Push(MacroIndex)
	WebhookMessage := "NO GACHA GUY`nNO GACHA GUY COUNT: " NoGachaGuyIndex.MaxIndex()
	WebhookMessage .= "`nMACRO INDEX: " MacroIndex

	if (NoGachaGuyIndex.MaxIndex() >= 3) then ; didnt detect gacha guy 3+ times
	{
		if (NoGachaGuyIndex[NoGachaGuyIndex.MaxIndex()] - NoGachaGuyIndex[NoGachaGuyIndex.MaxIndex() - 2] == 2) then
		{
			; ^ didnt detect 3 times in a row
			MacroForceStop := true
			
			GoSub, TurnOffInputBlock
			
			UiNavigation("", "Menu")
			
			WebhookMessage .= "`nNO GACHA GUY 3 TIMES IN A ROW"
			WebhookMessage .= "`nMOST LIKELY HAVE DIED"
			WebhookMessage .= "`nSTOPPING MACRO"
			SendWebhook(WebhookMessage, true)

			SetTimer, GachaMacro, Off
			
			NoGachaGuyIndex := []
			return
		}
		NoGachaGuyIndex := []
	}
	else
	{
		WebhookMessage .= "`n``````INFORMATION:`n"
		WebhookMessage .= "Did not detect gacha guy (Duration)`nOr"
		WebhookMessage .= "`nDid not capture enough gacha guy pixels (Cutoff)``````"
		SendWebhook(WebhookMessage, true)
	}
}

send, `` ; open inv
sleep, 1000 ; let inv open

for SLindex, SLFilePath in ScrollScreenshots
{
	if !FileExist(SLFilePath) then
		continue
	
	ImageSearch, SLx, SLy, % ScrollDetection_TopLeftCorner[1], % ScrollDetection_TopLeftCorner[2], % ScrollDetection_BottomRightCorner[1], % ScrollDetection_BottomRightCorner[2], % "*" ScrollDetectionVariation " " SLFilePath
	if (ErrorLevel == 0) then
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
					
					if (MacroIndex != 1) then
						SendWebhook("ROLLED: " UpperCaseScrollName, true, ScreenshotScrollFilePath)
				}
				if (MacroIndex != 1) then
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
					send, {click}
					sleep, 250 ; delay
					send, `` ; inv is already opened so this closes it
					sleep, 250 ; delay
					MouseMove, % PixelOffsetCords[1], % PixelOffsetCords[2] ; moves to a clickable place
					sleep, 250 ; delay
					send, {click} ; pops scroll
					sleep, 250 ; delay
					send, `` ; inv is already closed so this opens it
					sleep, 250
					if (HasChair) then
						send, % ChairSlot ChairSlot ; equips and unequips chair so you have nothing equipped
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
		if (ErrorLevel == 0) then
		{
			MacroForceStop := true
			LowSilver := true
			SendWebhook("LOW ON SILVER", true)
		}
	}
}

sleep, 1000 ; let checks happen
send, `` ; close inv

if (TimeGainedToolTip && PlayerDetectionPath != "Stop" && PlayerDetectionPath != "Hop") then
{
	; TimeGained gets turned into seconds and minutes
	TimeGainedOutputText := "Time Gained: " Round((TimeGained / 1000), 0) " Seconds (" Round((TimeGained / 60000), 2) " Minute(s))"
	ToolTip, % TimeGainedOutputText, % ToolTipCords[1], % ToolTipCords[2], 1
}

ForceFieldMilisecondsLeft := ForceFieldWaitTime_Miliseconds - (A_TickCount - ForceFieldStartTime_1)
while ((A_TickCount - LastScreenshot) + ForceFieldSecondsLeft - ScreenshotWaitOffset >= ScreenshotInterval_Miliseconds)
	sleep, 1000

if ((A_TickCount - LastScreenshot) >= ScreenshotInterval_Miliseconds) then
{
	; ^ if the time between current and last screenshot is more than
	; whatever screenshotinterval is
	
	LastScreenshot := A_TickCount
	ScreenshotIntervalFilePath := A_ScriptDir . "\Screenshots" . "\Index" . MacroIndex . "Screenshot.png"
	TakeScreenshot(ScreenshotIntervalFilePath)
	while (!FileExist(ScreenshotIntervalFilePath) && (A_TickCount - LastScreenshot) <= 1 * 1000)
		sleep, 100
	
	SendWebhook("SCREENSHOT INTERVAL`nMACRO INDEX: " MacroIndex, false, ScreenshotIntervalFilePath)
}

GoSub, TurnOffInputBlock

while ((A_TickCount - ForceFieldStartTime_1) < (ForceFieldWaitTime_Miliseconds) && !MacroForceStop)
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
			SetTimer, ActivateClippingKey, -5000
			
			MacroForceStop := true
			
			GoSub, TurnOffInputBlock
			
			UiNavigation("", "Menu")
			
			WebhookMessage := "NO FORCE FIELD`nFORCE FIELD COUNT: " Temp_ForceFieldWaitCount
			WebhookMessage .= "`nMACRO INDEX: " MacroIndex
			WebhookMessage .= "``````INFORMATION:`nDuring Force Field Wait`nDid not detect force field at first (Duration)`nOr`nDid not capture enough force field pixels (Cutoff)``````"
			SendWebhook(WebhookMessage)
			
			sleep, % DelayBetweenMenuSpawn * 1000
			SetTimer, GachaMacro, Off
			SetTimer, GachaMacro, % 1 * 1000
			return
		}
	}
	
	if (DisconnectDetection) then
	{
		if (DisconnectSearch()) then
			return
	}
	
	if (PlayerDetectionPath != "ERROR" && PlayerDetectionPath != "" && PlayerDetectionPath != "Off") then
	{
		if (PlayerSearch()) then
			return
	}
	
	if (TimeGainedToolTip && PlayerDetectionPath != "Stop" && PlayerDetectionPath != "Hop") then
	{
		ForceFieldSecondsLeft := Round((ForceFieldWaitTime_Miliseconds - (A_TickCount - ForceFieldStartTime_1)) / 1000)
		ToolTip, % "Waiting: " ForceFieldSecondsLeft " seconds...", % ToolTipCords[3], % ToolTipCords[4], 2
	}
}

GoSub, TurnOffInputBlock

WinActivate, ahk_id %RobloxID%

ToolTip, , , , 2 ; removes the tooltip
TimeGained := TimeGained + (A_TickCount - ForceFieldStartTime_1)

if (TimeGainedToolTip) then
{
	; TimeGained gets turned into seconds and minutes
	TimeGainedOutputText := "Time Gained: " Round((TimeGained / 1000), 0) " Seconds (" Round((TimeGained / 60000), 2) " Minute(s))"
	ToolTip, % TimeGainedOutputText, % ToolTipCords[1], % ToolTipCords[2], 1
}

;SetTimer, ForceFieldBGDetection, Off
;SetTimer, PlayerBGSearch, Off
SetTimer, BGChecks, Off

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


BasicGachaMacro:
B_CS := 1

B_FFCD := 3 * 1000
B_FFC := 0
B_FFCO := 1
B_FFDS := [0, 0, A_ScreenWidth, A_ScreenHeight]
B_FFDV := 10
B_FFCID := "0xB9B496"

B_GGCD := 10 * 1000
B_GGC := 0
B_GGCO := 1
B_GGDS := [0, 0, A_ScreenWidth, A_ScreenHeight]
B_GGCID := "0xFBA7BD"
B_GGDV := 1

B_WT := 115 * 1000

if (B_MFS == "STOPPED") then
{
	WebhookMessage := "MACRO STOPPED"
	SendWebhook(WebhookMessage, true)
	
	SetTimer, BasicGachaMacro, Off
	return
}

MacroIndex++

WinActivate, ahk_id %RobloxID%
UiNavigation()
B_FFST := A_TickCount
sleep, 3000
send % B_CS
sleep, 25
send {click}
sleep, 25
send % B_CS
GoSub, ResetCameraAngle
sleep, 2000

B_FFDST := A_TickCount
while ((A_TickCount - B_FFDST) < B_FFCD && B_FFC < B_FFCO && B_MFS != "STOPPED")
{
	PixelSearch, FFx, FFy, % B_FFDS[1], % B_FFDS[2], % B_FFDS[3], % B_FFDS[4], % B_FFCID, % B_FFDV, Fast
	if (ErrorLevel == 0) then
		B_FFC++
}

if (B_FFC < B_FFCO) then ; NO FF
{
	B_MFS := "STOPPED"
	
	UiNavigation("", "Menu")
	
	WebhookMessage := "NO FORCE FIELD`nFORCE FIELD COUNT: " B_FFC
	WebhookMessage .= "`nMACRO INDEX: " MacroIndex
	WebhookMessage .= "``````INFORMATION:`nAfter Unmenuing`n"
	WebhookMessage .= "Did not detect force field at first (Duration)`nOr`n"
	WebhookMessage .= "Did not capture enough force field pixels (Cutoff)``````"
	SendWebhook(WebhookMessage)
	
	SetTimer, BasicGachaMacro, Off
	return
}

B_GGDST := A_TickCount
while ((A_TickCount - B_GGDST) < B_GGCD && B_GGC < B_GGCO && B_MFS != "STOPPED")
{
	PixelSearch, GGx, GGy, % B_GGDS[1], % B_GGDS[2], % B_GGDS[3], % B_GGDS[4], % B_GGCID, % B_GGDV + A_Index, Fast
	if (ErrorLevel == 0) then
		B_GGC++
	else
		send {,}
	
	sleep, 500
}

if (B_GGC < B_GGCO) then ; no gacha guy
{
	B_MFS := "STOPPED"
	
	UiNavigation("", "Menu")
	
	WebhookMessage := "NO GACHA GUY`n"
	WebhookMessage .= "`nMACRO INDEX: " MacroIndex
	SendWebhook(WebhookMessage)
	
	SetTimer, BasicGachaMacro, Off
	return
}
else
{
	MouseMove, % GGx, % GGy
	sleep, 25
	send {click}

	sleep, 3000

	GoSub, GachaGuyCaptchaDialogue
	
	sleep, 25
	
	send % B_CS
	sleep, 25
	send {click}
	sleep, 25
	send % B_CS
}

sleep, 1000

sleep, % B_WT - (A_TickCount - B_FFST)
WinActivate, ahk_id %RobloxID%
UiNavigation("", "Menu")
sleep, % 10 * 1000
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


MacroStartMessage:
WebhookMessage := "# MACRO STARTED"
WebhookMessage .= "`n``````SETTINGS LIST:"
WebhookMessage .= "`nGacha Guy Detection Offset: " GachaGuyDetectionOffset
WebhookMessage .= "`nChair Slot: " ChairSlot
WebhookMessage .= "`nForce Field Wait Time: " ForceFieldWaitTime
WebhookMessage .= "`nForce Field Cutoff: " ForceFieldCutoff
WebhookMessage .= "`nForce Field Check Duration: " ForceFieldCheckDuration
WebhookMessage .= "`nGacha Guy Pixel Offset: " PixelOffset
WebhookMessage .= "`nScreenshot Interval: " ScreenshotInterval
WebhookMessage .= "`nSilver Cutoff: " SilverCutoff

WebhookMessage .= "`nSleep Timer: " (SleepTimer ? SleepTimer : "Off")
WebhookMessage .= "`nInput Block: " (InputBlock ? "On" : "Off")
WebhookMessage .= "`nTime Gained ToolTip: " TimeGainedToolTip
WebhookMessage .= "`nForce Field Wait Detection: " (ForceFieldWaitDetection ? "On" : "Off")
WebhookMessage .= "`nForce Field Wait Check Duration: " ForceFieldWaitCheckDetection
WebhookMessage .= "`nSpell Cutoff: Snarv: " SnarvCutoff ", Hoppa: " HoppaCutoff ", Perc: " PercCutoff
WebhookMessage .= "`n"
WebhookMessage .= "`nScroll Auto Pop: " (ScrollAutoPop ? "On" : "Off")
WebhookMessage .= "`nPlayer Detection: " PlayerDetectionPath
WebhookMessage .= "`nDisconnect Detection: " (DisconnectDetection ? "On" : "Off")
WebhookMessage .= "`nBasic Mode: " (BasicMode ? "On" : "Off")
WebhookMessage .= "`nClipping Key: " ClippingKeyText
WebhookMessage .= "``````"
SendWebhook(WebhookMessage)
return


BGChecks:
if (ForceFieldStartTime_1 && (A_TickCount - ForceFieldStartTime_1) > ForceFieldWaitTime_Miliseconds) then
{
	UiNavigation("", "Menu")
	SetTimer, BGChecks, Off
	return
}

FFDTLC := ForceFieldDetection_TopLeftCorner
FFDBRC := ForceFieldDetection_BottomRightCorner

Temp_ForceFieldBGCount := ForceFieldBGCount ; 0
ForceFieldBGDetectionStartTime := A_TickCount
while ((A_TickCount - ForceFieldBGDetectionStartTime) < ForceFieldBGCheckDuration_Miliseconds && Temp_ForceFieldBGCount < ForceFieldBGCutoff)
{
	for index, ForceFieldColorID in ForceFieldColors
	{
		PixelSearch, FFx, FFy, % FFDTLC[1], % FFDTLC[2], % FFDBRC[1], % FFDBRC[2], % ForceFieldColorID, % ForceFieldBGDetectionVariation, Fast
		if (ErrorLevel = 0) then
		{
			Temp_ForceFieldBGCount++
			if (Temp_ForceFieldBGCount >= ForceFieldBGCutoff) then
				break
		}
	}
}

if (Temp_ForceFieldBGCount < ForceFieldBGCutoff) then ; NO FF
{
	SetTimer, ActivateClippingKey, -5000
	
	MacroForceStop := true
	
	GoSub, TurnOffInputBlock
	
	UiNavigation("", "Menu")
	
	WebhookMessage := "NO FORCE FIELD`nFORCE FIELD COUNT: " ForceFieldBGCount
	WebhookMessage .= "`nMACRO INDEX: " MacroIndex
	WebhookMessage .= "``````INFORMATION:`nDuring Force Field Background`n"
	WebhookMessage .= "Did not detect force field at first (Duration)`nOr`n"
	WebhookMessage .= "Did not capture enough force field pixels (Cutoff)``````"
	SendWebhook(WebhookMessage)
	
	SetTimer, BGChecks, Off
	SetTimer, GachaMacro, Off
	return
}

if (PlayerDetectionPath != "Stop" && PlayerDetectionPath != "Hop") then
	return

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
	GoSub, TurnOffInputBlock
	
	UiNavigation("", "Menu")
	
	SetTimer, ActivateClippingKey, -5000
	SetTimer, GachaMacro, Off
	
	Quadrants := [0, 0, A_ScreenWidth // 2, A_ScreenHeight // 2
		, A_ScreenWidth // 2, 0, A_ScreenWidth, A_ScreenHeight // 2
		, A_ScreenWidth // 2, A_ScreenHeight // 2, A_ScreenWidth, A_ScreenHeight
		, 0, A_ScreenHeight // 2, A_ScreenWidth // 2, A_ScreenHeight]
		
	InQuadrant := ""
	if Plx between % Quadrants[1] and % Quadrants[3] ; left half
	{
		if Ply between % Quadrants[2] and % Quadrants[4] ; top half
			InQuadrant := "FIRST QUADRANT"
		else ; bottom half
			InQuadrant := "FOURTH QUADRANT"
	}
	else ; right half
	{
		if Ply between % Quadrants[2] and % Quadrants[4] ; top half
			InQuadrant := "SECOND QUADRANT"
		else ; bottom half
			InQuadrant := "THIRD QUADRANT"
	}
		
	WebhookMessage := "DETECTED PLAYER``````DETECTION PATH: " PlayerDetectionPath
	WebhookMessage .= "`nPLAYER CORDS: " Plx ", " Ply
	WebhookMessage .= "`nQUADRANT: " InQuadrant "`n``````"
	SendWebhook(WebhookMessage)
	
	SetTimer, PlayerBGSearch, Off
	
	if (PlayerDetectionPath == "Stop") then
	{
		MacroForceStop := true
		
		SetTimer, GachaMacro, % 1 * 1000
		return
	}
	else
	if (PlayerDetectionPath == "Hop") then
	{
		sleep, % 10 * 1000
		send, % UiNaviKey
		sleep, 25
		send, {down}
		sleep, 25
		send, {down}
		sleep, 25
		send, {enter}
		sleep, 25
		send, % UiNaviKey
		
		sleep, 25
		
		send, % UiNaviKey
		sleep, 25
		send, {right}
		sleep, 25
		send, {right}
		sleep, 25
		send, {enter}
		sleep, 25
		send, % UiNaviKey
		
		sleep, 25
		
		send, % UiNaviKey
		sleep, 25
		send, {down}
		sleep, 25
		send, {down}
		sleep, 25
		Loop, 3
		{
			send, {down}
			sleep, 25
		}
		send, {enter}
		sleep, 25
		send, % UiNaviKey
		sleep, % 20 * 1000
		
		SetTimer, GachaMacro, % 1 * 1000
	}
}
return


ForceFieldBGDetection:
if (ForceFieldStartTime_1 && (A_TickCount - ForceFieldStartTime_1) > ForceFieldWaitTime_Miliseconds) then
{
	UiNavigation("", "Menu")
	SetTimer, ForceFieldBGDetection, Off
	return
}

FFDTLC := ForceFieldDetection_TopLeftCorner
FFDBRC := ForceFieldDetection_BottomRightCorner

Temp_ForceFieldBGCount := ForceFieldBGCount ; 0
ForceFieldBGDetectionStartTime := A_TickCount
while ((A_TickCount - ForceFieldBGDetectionStartTime) < ForceFieldBGCheckDuration_Miliseconds && Temp_ForceFieldBGCount < ForceFieldBGCutoff)
{
	for index, ForceFieldColorID in ForceFieldColors
	{
		PixelSearch, FFx, FFy, % FFDTLC[1], % FFDTLC[2], % FFDBRC[1], % FFDBRC[2], % ForceFieldColorID, % ForceFieldBGDetectionVariation, Fast
		if (ErrorLevel = 0) then
		{
			Temp_ForceFieldBGCount++
			if (Temp_ForceFieldBGCount >= ForceFieldBGCutoff) then
				break
		}
	}
}

if (Temp_ForceFieldBGCount < ForceFieldBGCutoff) then ; NO FF
{
	SetTimer, ActivateClippingKey, -5000
	
	MacroForceStop := true
	
	GoSub, TurnOffInputBlock
	
	UiNavigation("", "Menu")
	
	WebhookMessage := "NO FORCE FIELD`nFORCE FIELD COUNT: " ForceFieldBGCount
	WebhookMessage .= "`nMACRO INDEX: " MacroIndex
	WebhookMessage .= "``````INFORMATION:`nDuring Force Field Background`n"
	WebhookMessage .= "Did not detect force field at first (Duration)`nOr`n"
	WebhookMessage .= "Did not capture enough force field pixels (Cutoff)``````"
	SendWebhook(WebhookMessage)
	
	SetTimer, ForceFieldBGDetection, Off
	SetTimer, GachaMacro, Off
	return
}
return


PlayerBGSearch:
if (ForceFieldStartTime_1 && (A_TickCount - ForceFieldStartTime_1) > ForceFieldWaitTime_Miliseconds) then
{
	UiNavigation("", "Menu")
	SetTimer, PlayerBGSearch, Off
	return
}

if (PlayerDetectionPath != "Stop" or PlayerDetectionPath != "Hop") then
{
	SetTimer, PlayerBGSearch, Off
	return
}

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
	GoSub, TurnOffInputBlock
	
	UiNavigation("", "Menu")
	
	SetTimer, ActivateClippingKey, -5000
	SetTimer, GachaMacro, Off
	
	Quadrants := [0, 0, A_ScreenWidth // 2, A_ScreenHeight // 2
		, A_ScreenWidth // 2, 0, A_ScreenWidth, A_ScreenHeight // 2
		, A_ScreenWidth // 2, A_ScreenHeight // 2, A_ScreenWidth, A_ScreenHeight
		, 0, A_ScreenHeight // 2, A_ScreenWidth // 2, A_ScreenHeight]
		
	InQuadrant := ""
	if Plx between % Quadrants[1] and % Quadrants[3] ; left half
	{
		if Ply between % Quadrants[2] and % Quadrants[4] ; top half
			InQuadrant := "FIRST QUADRANT"
		else ; bottom half
			InQuadrant := "FOURTH QUADRANT"
	}
	else ; right half
	{
		if Ply between % Quadrants[2] and % Quadrants[4] ; top half
			InQuadrant := "SECOND QUADRANT"
		else ; bottom half
			InQuadrant := "THIRD QUADRANT"
	}
		
	WebhookMessage := "DETECTED PLAYER``````DETECTION PATH: " PlayerDetectionPath
	WebhookMessage .= "`nPLAYER CORDS: " Plx ", " Ply
	WebhookMessage .= "`nQUADRANT: " InQuadrant "`n``````"
	SendWebhook(WebhookMessage)
	
	SetTimer, PlayerBGSearch, Off
	
	if (PlayerDetectionPath == "Stop") then
	{
		MacroForceStop := true
		
		SetTimer, GachaMacro, % 1 * 1000
		return
	}
	else
	if (PlayerDetectionPath == "Hop") then
	{
		sleep, % 10 * 1000
		send, % UiNaviKey
		sleep, 25
		send, {down}
		sleep, 25
		send, {down}
		sleep, 25
		send, {enter}
		sleep, 25
		send, % UiNaviKey
		
		sleep, 25
		
		send, % UiNaviKey
		sleep, 25
		send, {right}
		sleep, 25
		send, {right}
		sleep, 25
		send, {enter}
		sleep, 25
		send, % UiNaviKey
		
		sleep, 25
		
		send, % UiNaviKey
		sleep, 25
		send, {down}
		sleep, 25
		send, {down}
		sleep, 25
		Loop, 3
		{
			send, {down}
			sleep, 25
		}
		send, {enter}
		sleep, 25
		send, % UiNaviKey
		sleep, % 20 * 1000
		
		SetTimer, GachaMacro, % 1 * 1000
	}
}
return


ResetCameraAngle:
send, {,}
Loop, 12
{
	sleep, 25
	send, {PgUp}
}
Loop, 3
{
	sleep, 25
	send, {PgDn}
}
Loop, 12
{
	sleep, 25
	send, i
}
Loop, 4
{
	sleep, 25
	send, o
}
return


UseChair:
global ChairSlot, Roblox_W, Roblox_H

MouseMove, % Round(Roblox_W / 2), % Round(Roblox_H /2)

if (!HasChair) then
	return

sleep, 25

send, % ChairSlot
send, {click}
Loop, 20
{
	sleep, 25
	send, {click}
}
sleep, 25
send, % ChairSlot
return


GachaGuyCaptchaDialogue:
global UiNaviKey

send % UiNaviKey ; captcha
sleep, 25
send {down}
sleep, 25
send {enter}
sleep, 25
send % UiNaviKey

sleep, 2000

Loop, 2
{
	send % UiNaviKey ; first dialogue
	sleep, 25
	Loop, 3
	{
		send {left}
		sleep, 25
	}
	send {enter}
	sleep, 25
	send {right}
	sleep, 25
	send {enter}
	sleep, 25
	send % UiNaviKey
	sleep, 1000
}

sleep, 5000

send % UiNaviKey ; second diagloue
sleep, 25
Loop, 3
{
	send {left}
	sleep, 25
}
send {enter}
sleep, 25
send {right}
sleep, 25
send {enter}
sleep, 25
send % UiNaviKey
return


TurnOffInputBlock:
global InputBlock
if (InputBlock) then
	BlockInput, Off
return


UiNavigation(Direction := "", IsMenu := "") {
	global
	
	WinActivate, ahk_id %RobloxID%
	
	sleep, 25
	
	send, % UiNaviKey
	sleep, 25
	if (Direction != "") then
	{
		send, {%Direction%}
		sleep, 25
	}
	else
	if (IsMenu != "") then
	{
		send, {down}
		sleep, 25
		send, {right}
		sleep, 25
		send, {left}
		sleep, 25
	}
	send, {enter}
	sleep, 25
	send, % UiNaviKey
	
	if (IsMenu != "") then
	{
		sleep, 250
		send, % UiNaviKey
		sleep, 25
		if (Direction != "") then
		{
			send, {%Direction%}
			sleep, 25
		}
		else
		if (IsMenu != "") then
		{
			send, {down}
			sleep, 25
			send, {right}
			sleep, 25
			send, {left}
			sleep, 25
		}
		send, {enter}
		sleep, 25
		send, % UiNaviKey
	}
}


/*
BoughtScrollSearch:
if !FileExist(BoughtScrollFilePath) then
{
	SetTimer, BoughtScrollSearch, Off
	return
}

BSTLC := BoughtScroll_TopLeftCorner
BSBRC := BoughtScroll_BottomRightCorner
BSDV := BoughtScrollDetectionVariation

ImageSearch, BSx, BSy, % BSTLC[1], % BSTLC[2], % BSBRC[1], % BSBRC[2], % "*" BSDV " " BoughtScrollFilePath
if (ErrorLevel == 0) then
{
	ScrollsBought++
	SendWebhook("Bought Scroll`nScrolls Bought Count: " ScrollsBought)
	SetTimer, BoughtScrollSearch, Off
	return
}
return
*/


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
		GoSub, TurnOffInputBlock
		
		UiNavigation("", "Menu")
		
		SetTimer, ActivateClippingKey, -5000
		SetTimer, GachaMacro, Off
		
		if (PlayerDetectionPath == "Stop") then
		{
			MacroForceStop := true
			Quadrants := [0, 0, A_ScreenWidth // 2, A_ScreenHeight // 2
				, A_ScreenWidth // 2, 0, A_ScreenWidth, A_ScreenHeight // 2
				, A_ScreenWidth // 2, A_ScreenHeight // 2, A_ScreenWidth, A_ScreenHeight
				, 0, A_ScreenHeight // 2, A_ScreenWidth // 2, A_ScreenHeight]
				
			InQuadrant := ""
			if Plx between % Quadrants[1] and % Quadrants[3] ; left half
				if Ply between % Quadrants[2] and % Quadrants[4] ; top half
					InQuadrant := "FIRST QUADRANT"
				else ; bottom half
					InQuadrant := "FOURTH QUADRANT"
			else ; right half
				if Ply between % Quadrants[2] and % Quadrants[4] ; top half
					InQuadrant := "SECOND QUADRANT"
				else ; bottom half
					InQuadrant := "THIRD QUADRANT"
			
			WebhookMessage := "DETECTED PLAYER``````DETECTION PATH: " PlayerDetectionPath
			WebhookMessage .= "`nPLAYER CORDS: " Plx ", " Ply
			WebhookMessage .= "`nQUADRANT: " InQuadrant "`n``````"
			SendWebhook(WebhookMessage)
			return true
		}
		else
		if (PlayerDetectionPath == "Hop") then
		{
			Quadrants := [0, 0, A_ScreenWidth // 2, A_ScreenHeight // 2
				, A_ScreenWidth // 2, 0, A_ScreenWidth, A_ScreenHeight // 2
				, A_ScreenWidth // 2, A_ScreenHeight // 2, A_ScreenWidth, A_ScreenHeight
				, 0, A_ScreenHeight // 2, A_ScreenWidth // 2, A_ScreenHeight]
				
			InQuadrant := ""
			if Plx between % Quadrants[1] and % Quadrants[3] ; left half
				if Ply between % Quadrants[2] and % Quadrants[4] ; top half
					InQuadrant := "FIRST QUADRANT"
				else ; bottom half
					InQuadrant := "FOURTH QUADRANT"
			else ; right half
				if Ply between % Quadrants[2] and % Quadrants[4] ; top half
					InQuadrant := "SECOND QUADRANT"
				else ; bottom half
					InQuadrant := "THIRD QUADRANT"
			
			WebhookMessage := "DETECTED PLAYER`nDETECTION PATH: PlayerDetectionPath"
			WebhookMessage .= "`nPLAYER CORDS: " Plx ", " Ply
			WebhookMessage .= "`nQUADRANT: " InQuadrant
			SendWebhook(WebhookMessage)
		
			sleep, % 10 * 1000
			send, % UiNaviKey
			sleep, 25
			send, {down}
			sleep, 25
			send, {down}
			sleep, 25
			send, {enter}
			sleep, 25
			send, % UiNaviKey
			
			sleep, 25
			
			send, % UiNaviKey
			sleep, 25
			send, {right}
			sleep, 25
			send, {right}
			sleep, 25
			send, {enter}
			sleep, 25
			send, % UiNaviKey
			
			sleep, 25
			
			send, % UiNaviKey
			sleep, 25
			send, {down}
			sleep, 25
			send, {down}
			sleep, 25
			Loop, 3
			{
				send, {down}
				sleep, 25
			}
			send, {enter}
			sleep, 25
			send, % UiNaviKey
			sleep, % 20 * 1000
			
			SetTimer, GachaMacro, % 1 * 1000
			return true
		}
	}
	else
		return false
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
				SetTimer, ActivateClippingKey, -5000
				SetTimer, GachaMacro, Off
				
				SendWebhook("DISCONNECTED")
				sleep, 500
				ImageSearch, Rx, Ry, 0, 0, % A_ScreenWidth, % A_ScreenHeight, % "*" ReconnectDetectionVariation " " ReconnectButtonFilePath
				if (ErrorLevel == 0) then
				{
					MouseMove, % Rx, % Ry
					sleep, 25
					send, {click}
					SendWebhook("DISCONNECTED``````INFORMATION:`nMost likely account disconnected by bad connection.``````TRYING TO REJOIN")
					sleep, % 60 * 1000
					SetTimer, GachaMacro, % 1 * 1000
				}
				else
				if (ErrorLevel == 1) then
				{
					ImageSearch, Ox, Oy, 0, 0, % A_ScreenWidth, % A_ScreenHeight, % "*" OkDetectionVariation " " OkButtonFilePath
					if (ErrorLevel == 0) then
						SendWebhook("DISCONNECTED``````INFORMATION:`nMost likely account disconnected by same account launch.``````", true)
				}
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
	
	send, {alt down}
	sleep, 25
	send, {PrintScreen}
	sleep, 25
	send, {alt up}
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
	if (DiscordServerShown) then
		IniDelete, % IniFile, % IniFileSection, DiscordServerShown
	
	Clipboard := "discord.gg/kMZ2zcWkFM"
	Msgbox, Macro Support Server: discord.gg/kMZ2zcWkFM (Copied to clipboard)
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


InitializeVariables:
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

if (ChairSlot == "ERROR" or ChairSlot == "") then
	global HasChair := false
else
	global HasChair := true
if (ForceFieldWaitTime < 45) then
{
	global ForceFieldWaitTime := 45
	WebhookMessage := "Force Field Wait Time is too low, it is now 45"
	WebhookMessage .= " (only for the macro, it is not changed in the ini file or gui)."
	SendWebhook(WebhookMessage)
}
global InputBlock := InputBlock == "On"
global TimeGainedToolTip := TimeGainedToolTip == "On"
global ForceFieldWaitDetection := ForceFieldWaitDetection == "On"
global HasSilverCutoff := SilverCutoff != "None"
global HasRealWebhook := CheckRealWebhook(WebhookURL)
global HasSnarvCutoff := SnarvCutoff == "On"
global HasHoppaCutoff := HoppaCutoff == "On"
global HasPercCutoff := PercCutoff == "On"

global DisconnectDetection := DisconnectDetection == "On"
global ScrollAutoPop := ScrollAutoPop == "On"
if (PlayerCountCutoff == "ERROR") then
	PlayerCountCutoff := 1
global PlayerDetectionStop := false
if (PlayerDetectionPath != "Off" && PlayerDetectionPath != "ERROR") then
	PlayerDetectionStop := PlayerDetectionPath == "Stop"
global HasClippingKey := ClippingKey != "ERROR" && ClippingKey != ""
if (ClippingKeyOverride != "ERROR" && ClippingKeyOverride != "") then
	ClippingKey := ReadClippingKeyOverride()
else
if (HasClippingKey) then
	ClippingKey := ReadClippingKey()
else
	ClippingKey := false ; i could do an empty string but this works
BasicMode := BasicMode == "On"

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
}

for ScrollIndex, ScrollName in ScrollNames
	%ScrollName%Found := false

/*
global BoughtScrollFilePath := A_ScriptDir . "\OtherScreenshots\boughtscroll.png"
Loop, Files, % A_ScriptDir . "\*.png", FR
{
	SplitPath, A_LoopFilePath, name, dir, ext, name_no_ext, drive
	if !FileExist(BoughtScrollFilePath) then
	{
		if InStr(name_no_ext, "bought") then
			BoughtScrollFilePath := A_LoopFilePath
	}
}
*/

global GlobalDisconnectDetectionVariation := 40
global OkDetectionVariation := 40
global ReconnectDetectionVariation := 40

global WebhookMessage := ""

global MacroOn := false
global MacroIndex := 0 ; how many times it has looped
global MacroStartTime := 0
global MacroForceStop := false
global RobloxID := 0
global Roblox_X := 0
global Roblox_Y := 0
global Roblox_W := 0
global Roblox_H := 0
global ShowedErrorText := false

global DelayBetweenMenuSpawn := 10 ; 10 seconds
global SleepTimer_Miliseconds := SleepTimer * 1000
global TimeGained := 0
global TimeGainedOutputText := ""
global ToolTipCords := [A_ScreenWidth // 1.52, A_ScreenHeight // 1.91, A_ScreenWidth // 1.52, A_ScreenHeight // 2]
global ScreenshotFilePath := ""

global ResolutionRatio := [A_ScreenWidth / 1920, A_ScreenHeight / 1080]
; ^ since the macro was tested and made in 1920x1080 environments
global ClippingKeyText := (IsObject(ClippingKey) ? ReadableClippingKey(ClippingKey[1]) : (ClippingKey ? ClippingKey : "None"))

global PlayerCount := 0
global PlayerNameColors := ["0xE9EAE9"] ; , "0xB6B8B5"]
global PlayerNameDetectionVariation := 6
global PlayerNameBGCheckInterval := 1
global PlayerSearchDetectionSections := [100 * ResolutionRatio[1], 75 * ResolutionRatio[2], 747 * ResolutionRatio[1], 1000 * ResolutionRatio[2] ; Left Section
		, 100 * ResolutionRatio[1], 75 * ResolutionRatio[2], 1684 * ResolutionRatio[1], 300 * ResolutionRatio[2] ; Top Section
		, 1177 * ResolutionRatio[1], 75 * ResolutionRatio[2], 1684 * ResolutionRatio[1], 1000 * ResolutionRatio[2] ; Right Section
		, 100 * ResolutionRatio[1], 765 * ResolutionRatio[2], 1684 * ResolutionRatio[1], 931 * ResolutionRatio[2]] ; Bottom Section

global ForceFieldColors := ["0xB9B496", "0x9FA16B", "0xC2C6A2", "0x50A787", "0xD3D8C8", "0xBBB699"]
global ForceFieldCount := 0
global ForceFieldWaitCount := 0
global ForceFieldBGCount := 0
global ForceFieldBGCheckDuration := 1
global ForceFieldWaitTime_Miliseconds := ForceFieldWaitTime * 1000
global ForceFieldCheckDuration_Miliseconds := ForceFieldCheckDuration * 1000
global ForceFieldCheckDuration_2_Miliseconds := ForceFieldWaitCheckDetection * 1000
global ForceFieldBGCheckDuration_Miliseconds := ForceFieldBGCheckDuration * 1000
global ForceFieldDetection_TopLeftCorner := [780 * ResolutionRatio[1], 370 * ResolutionRatio[2]]
global ForceFieldDetection_BottomRightCorner := [1140 * ResolutionRatio[1], 760 * ResolutionRatio[2]]
global ForceFieldDetectionVariation_1 := 10
global ForceFieldDetectionVariation_2 := 15
global ForceFieldBGDetectionVariation := 15
global ForceFieldCutoff_2 := 1
global ForceFieldBGCutoff := 1
global ForceFieldSecondsLeft := 0
global ForceFieldMilisecondsLeft := 0
global ForceFieldBGCheckInterval := 1

global GachaGuyColors := ["0xFBA7BD", "0x875445"
		, "0xF4D8BE", "0xC6B78F"
		, "0xDB8899", "0xBB7861"]
		
global GCGachaGuyColors := ["0x571C18", "0x2D100E"
		,"0x561B18", "0xF59FB6"] ; GC meaning glowing chair
; ^ "0x621D30", "0x34111A", "0xFAA8ED"
global GGDO := GachaGuyDetectionOffset ; shorter name
global GachaGuyDetectionSections := [0 + GGDO, 0 + GGDO, 780 * ResolutionRatio[1], A_ScreenHeight - GGDO ; Left Section
        , 0 + GGDO, 0 + GGDO, A_ScreenWidth - GGDO, 370 * ResolutionRatio[2] ; Top Section
        , 1140 * ResolutionRatio[1], 0 + GGDO, A_ScreenWidth - GGDO, A_ScreenHeight - GGDO ; Right Section
        , 0 + GGDO, 760 * ResolutionRatio[2], A_ScreenWidth - GGDO, A_ScreenHeight - GGDO] ; Bottom Section

global GachaGuyCount := 0
global GachaGuyDetectionVariation := 6 ; 3
global GCGachaGuyDetectionVariation := 10 ; GC meaning glowing chair
global GachaGuyCheckDuration := 20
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

/*
global ScrollsBought := 0
global BoughtScroll_TopLeftCorner := [0, A_ScreenHeight // 2]
global BoughtScroll_BottomRightCorner := [A_ScreenWidth, A_ScreenHeight]
global BoughtScrollDetectionVariation := 40
*/

global ScreenshotInterval_Miliseconds := ((ScreenshotInterval * 1000) * 60)
global ScreenshotIntervalWaitOffset := 10 * 1000 ; makes it 10 seconds
global LastScreenshot := 0
global LastScrollScreenshot := 0
global ScreenshotWaitOffset := 10 * 1000 ; 10 seconds

global BGCheckInterval := 1 * 1000
return


ReadIniVariables:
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

IniRead, BasicMode, % IniFile, % IniFileSection, BasicMode
IniRead, DisconnectDetection, % IniFile, % IniFileSection, DisconnectDetection
IniRead, ScrollAutoPop, % IniFile, % IniFileSection, ScrollAutoPop
IniRead, PlayerCountCutoff, % IniFile, % IniFileSection, PlayerCountCutoff
IniRead, PlayerDetectionPath, % IniFile, % IniFileSection, PlayerDetectionPath
IniRead, ClippingKey, % IniFile, % IniFileSection, ClippingKey
IniRead, ClippingKeyOverride, % IniFile, % IniFileSection, ClippingKeyOverride
return


CheckIniChanges:
if (FileExist(IniFile) && !MacroOn) then
{
	if (!OldIniContents) then
		FileRead, OldIniContents, % IniFile
	
	FileRead, NewIniContents, % IniFile
	if (OldIniContents != NewIniContents) then
	{
		OldIniContents := StrSplit(OldIniContents, "`n")
		NewIniContents := StrSplit(NewIniContents, "`n")
		VariablesChanged := ""
		FromValue := 0
		ToValue := 0
		
		for index, line in NewIniContents
		{
			if (line != OldIniContents[index]) then
			{
				FromValue := SubStr(OldIniContents[index], InStr(OldIniContents[index], "=") + 1)
				ToValue := SubStr(line, InStr(line, "=") + 1)
				VariablesChanged .= "`n" SubStr(OldIniContents[index], 1, InStr(OldIniContents[index], "=") - 1) ", from: " FromValue ", to: " ToValue
			}
		}
		
		GoSub, ReadIniVariables
		GoSub, InitializeVariables
		FileRead, OldIniContents, % IniFile
		SendWebhook("INI CHANGED`n``````VARIABLES CHANGED: " VariablesChanged "``````UPDATED VARIABLES")
	}
}
return


ActivateClippingKey:
if (!ClippingKey) then
	return
	
if (IsObject(ClippingKey)) then
{
	send % ClippingKey[1]
	sleep, 100
	send % ClippingKey[2]
}
else
	send % ClippingKey

SendWebhook("ACTIVATED CLIPPING KEY")
return


ReadClippingKey() {
	global
	
	if (ClippingKey == "ERROR" or ClippingKey == "") then
		return false
		
	parts := StrSplit(ClippingKey, " + ")
	codes := {Shift: "SC02A", CTRL: "SC01D", WIN: "SC15B", Alt: "SC038"}
	keys := []

	for index, str in parts
	{
		if (codes.HasKey(str)) then
			keys.Push(codes[str])
		else
			keys.Push(Format("SC{:03X}", GetKeySC(str)))
	}

	down := ""
	up := ""
	for index, sc in keys
	{
		down .= "{" sc " down}"
		up := "{" sc " up}" . up
	}
	
	return [down, up]
}


ReadClippingKeyOverride() {
	global
	
	if (ClippingKeyOverride == "ERROR" or ClippingKeyOverride == "") then
		return false
	
	RegExMatch(ClippingKeyOverride, "^([+^#!]*)(.+)$", m)
    return m1 . "{" . Format("SC{:03X}", GetKeySC(m2)) . "}"
}


ReadableClippingKey(ck) {
	ReadableClippingKey := ck
	StrReplace(ReadableClippingKey, "SC", "", SCKeyCount)
	Loop, % SCKeyCount
	{
		SCKeyPos := InStr(ReadableClippingKey, "SC")
		SCKey := SubStr(ReadableClippingKey, SCKeyPos, 5)
		KeyName := GetKeyName(SCKey)
		ReadableClippingKey := StrReplace(ReadableClippingKey, SCKey, KeyName)
	}
	return ReadableClippingKey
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


CheckForGui:
DetectHiddenWindows, On
WinGet, id, List, ahk_class AutoHotkey
global Gui1Made := false
global NumberOfAutoHotKeysOpen := id
global AutoHotKeysOpen := []
DetectHiddenWindows, On
WinGet, AHK_ids, List, ahk_class AutoHotkey
Loop, %AHK_ids%
{
	AHK_id := AHK_ids%A_Index%
	WinGetTitle, AHKFilePath, ahk_id %AHK_id%
	SplitPath, AHKFilePath, , AHK_dir, , AHK_name_no_ext
	AHK_FilePath_ExtPos := InStr(AHKFilePath, ".ahk")
	AHK_FilePath := SubStr(AHKFilePath, 1, AHK_FilePath_ExtPos + 4)
	SplitPath, AHK_FilePath, , , , AHK_Name_NoExt
	SplitPath, A_ScriptFullPath, , , , ThisAHK_Name_NoExt
	
	if (AHK_dir != A_ScriptDir or AHK_id == A_ScriptHwnd) then
		continue
	
	FileRead, Macro_Contents, % AHK_FilePath
	IsGui := InStr(SubStr(Macro_Contents, InStr(Macro_Contents, "CheckForNewVersions(FileVersion)")), "This is the gui")
	if (IsGui) then
		WinClose, % AHK_FilePath
}
DetectHiddenWindows, Off
return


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
	
	; This is the main, otherwise said above as "Macro"
	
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


$f5::
MouseGetPos, MouseX, MouseY,
PixelGetColor, Color, % MouseX, % MouseY
Msgbox % Color
return


*$f7::
Reload
return


*$End::
ExitApp
return


RemoveTT:
ToolTip
return
