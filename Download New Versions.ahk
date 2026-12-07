sleep, 1000 ; delay

TempDir := A_ScriptDir . "\TemporaryFolder"
MacroURL := "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/Gacha%20Macro%20Main.ahk"
GuiURL := "https://raw.githubusercontent.com/AkaruiDaikiHoshi/Rogue-Lineage-Gacha-Macro/refs/heads/Gacha-Macro/Gacha%20Macro%20Gui.ahk"

BaseMacroFilePath := "\Gacha Macro Main.ahk"
BaseGuiFilePath := "\Gacha Macro Gui.ahk"

MacroFilePath := A_ScriptDir . BaseMacroFilePath
GuiFilePath := A_ScriptDir . BaseGuiFilePath
; ^ url, file path variables

if !FileExist(TempDir) then
	FileCreateDir, % TempDir ; creates folder if it isnt there already

sleep, 250

if FileExist(TempDir) then
{
	TempMacroFilePath := TempDir . BaseMacroFilePath
	TempGuiFilePath := TempDir . BaseGuiFilePath
	; ^ file path variables
	
	FileDelete, % TempMacroFilePath
	FileDelete, % TempGuiFilePath
	; ^ deletes incase old temp files are there
	
	if FileExist(MacroFilePath) then
	{
		FileRead, MacroContents, % MacroFilePath
		FileAppend, %MacroContents%, % TempMacroFilePath
	}
	if FileExist(GuiFilePath) then
	{
		FileRead, GuiContents, % GuiFilePath
		FileAppend, %GuiContents%, % TempGuiFilePath
	}
	; ^ gets the contents of the macros you have
	; then "moves" them to the temp folder
	
	if (FileExist(TempDir . BaseMacroFilePath) && FileExist(TempDir . BaseGuiFilePath)) then
	{
		FileDelete, % MacroFilePath
		FileDelete, % GuiFilePath
	}
	; ^ if the temp files are there then it deletes
	; the ones in the main folder
}

UrlDownloadToFile, % MacroURL, % MacroFilePath
UrlDownloadToFile, % GuiURL, % GuiFilePath
; ^ downloads new macros

GachaFileText := ""
if FileExist(MacroFilePath) then
	GachaFileText .= "Successfully Downloaded Macro`n"

if FileExist(GuiFilePath) then
	GachaFileText .= "Successfully Downloaded Gui"

if (!FileExist(MacroFilePath) or !FileExist(GuiFilePath)) then
	Msgbox % GachaFileText . "`nOne download has failed. Old versions are in ""TemporaryFolder"""
else
{
	;FileRemoveDir, % TempDir, 1 ; deletes temp folder if both macro downloads were successful
	Msgbox % GachaFileText
}
