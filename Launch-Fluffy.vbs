Option Explicit

Dim WshShell
Dim FSO
Dim ScriptFolder
Dim PS1Path
Dim Game
Dim Regex
Dim Command

Set WshShell = CreateObject("WScript.Shell")
Set FSO = CreateObject("Scripting.FileSystemObject")

' PATHS
ScriptFolder = FSO.GetParentFolderName(WScript.ScriptFullName)
PS1Path = FSO.BuildPath(ScriptFolder, "Launch-Fluffy.ps1")

' GAME ARGUMENT
Game = ""
If WScript.Arguments.Count > 0 Then
    Game = WScript.Arguments(0)
End If

' VALIDATE ARGUMENT SYNTAX
Set Regex = New RegExp
Regex.Pattern = "^[A-Za-z0-9_-]*$"
Regex.IgnoreCase = True

If Not Regex.Test(Game) Then
    Game = "__invalid__"
End If

' EXECUTION
Command = "powershell.exe" & _
    " -NoLogo" & _
    " -NoProfile" & _
    " -NonInteractive" & _
    " -STA" & _
    " -ExecutionPolicy Bypass" & _
    " -File """ & PS1Path & """" & _
    " -Game """ & Game & """"

WshShell.Run Command, 0, False

' CLEANUP
Set Regex = Nothing
Set FSO = Nothing
Set WshShell = Nothing