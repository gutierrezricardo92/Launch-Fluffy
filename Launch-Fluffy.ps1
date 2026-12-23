param([string]$Game)

$ErrorActionPreference = "Stop"

# DEFAULT MESSAGES
$Messages = @{
  Title  = "Fluffy Mod Manager"
  Errors = @{
    InvalidGame       = "Invalid game identifier: {0}"
    FluffyOpen        = "Close Fluffy Mod Manager before continuing."
    ConfigMissing     = "Data\config.cfg was not found."
    ExecutableMissing = "Modmanager.exe was not found."
    KeyNotFound       = "modman_default_game was not found."
    UnexpectedError   = "An unexpected error occurred. Check the terminal for more information."
  }
}

# DEPENDENCIES
$FormsAvailable = $false

# FUNCTIONS
function Get-Message {

  param(
    [Parameter(Mandatory = $true)]
    [string]$Key,
    [string[]]$Arguments
  )

  $Message = $Messages.Errors[$Key]

  if ($null -eq $Message) {
    throw "Translation key not found: $Key"
  }

  if ($Arguments) {
    $Message = $Message -f $Arguments
  }

  return $Message

}

function Show-MessageBox {

  param(
    [Parameter(Mandatory = $true)]
    [string]$Message,
    [System.Windows.Forms.MessageBoxIcon]$Icon =
    [System.Windows.Forms.MessageBoxIcon]::Error
  )

  [System.Windows.Forms.MessageBox]::Show(
    $Message,
    $Messages.Title,
    [System.Windows.Forms.MessageBoxButtons]::OK,
    $Icon
  ) | Out-Null

}

function Show-ErrorMessage {

  param(
    [Parameter(Mandatory = $true)]
    [string]$Key,
    [string[]]$Arguments
  )

  $Message = Get-Message -Key $Key -Arguments $Arguments
  Show-MessageBox -Message $Message
  Write-Host $Message -ForegroundColor Red

}

function Test-FileExists {
  param([string]$Path)
  return Test-Path -LiteralPath $Path -PathType Leaf
}

# MAIN EXECUTION
try {

  # DEPENDENCIES
  Add-Type -AssemblyName System.Windows.Forms
  $FormsAvailable = $true

  # LANGUAGE
  $Language = (Get-UICulture).TwoLetterISOLanguageName
  $LanguageFile = Join-Path $PSScriptRoot "messages.json"

  if ($Language -ne "en") {

    if (Test-FileExists -Path $LanguageFile) {

      try {
        $Translations = Get-Content `
          -LiteralPath $LanguageFile `
          -Raw `
          -Encoding UTF8 |
        ConvertFrom-Json

        $LocalizedMessages = $Translations.$Language

        if ($null -ne $LocalizedMessages) {

          # TITLE
          if (
            $LocalizedMessages.Title -is [string] -and
            -not [string]::IsNullOrWhiteSpace($LocalizedMessages.Title)
          ) {
            $Messages.Title = $LocalizedMessages.Title
          }

          # ERROR MESSAGES
          if ($null -ne $LocalizedMessages.Errors) {

            foreach ($Property in $LocalizedMessages.Errors.PSObject.Properties) {
              if (
                $Messages.Errors.ContainsKey($Property.Name) -and
                $Property.Value -is [string]
              ) {
                $Messages.Errors[$Property.Name] = $Property.Value
              }
            }

          }

        } else {
          Write-Warning "No translation available for language '$Language'. Using default English messages."
        }

      } catch {
        Write-Warning "Could not load translations from messages.json. Using default English messages."
        Write-Warning $_.Exception.Message
      }

    } else {
      Write-Warning "Translation file messages.json was not found. Using default English messages."
    }

  }

  # CONFIGURATION
  $ValidGames = @(
    "re0hd"
    "rehd"
    "re2r"
    "re3r"
    "re4r"
    "re7"
    "re8"
    "re9"
  )

  # FLUFFY MANAGER PATHS
  $FM = $PSScriptRoot
  $Config = Join-Path $FM "Data\config.cfg"
  $Exe = Join-Path $FM "Modmanager.exe"

  # VALIDATIONS

  # GAME
  if ($Game -notin $ValidGames) {
    Show-ErrorMessage -Key "InvalidGame" -Arguments $Game
    exit 1
  }

  # CONFIG FILE
  if (-not (Test-FileExists -Path $Config)) {
    Show-ErrorMessage -Key "ConfigMissing"
    exit 1
  }

  # EXECUTABLE
  if (-not (Test-FileExists -Path $Exe)) {
    Show-ErrorMessage -Key "ExecutableMissing"
    exit 1
  }

  # PROCESS
  if (Get-Process -Name "Modmanager" -ErrorAction SilentlyContinue) {
    Show-ErrorMessage -Key "FluffyOpen"
    exit 1
  }

  # BACKUP
  $Backup = "$Config.bak"

  if (-not (Test-FileExists -Path $Backup)) {
    Copy-Item -LiteralPath $Config -Destination $Backup
  }

  # CONFIGURATION FILE MODIFICATION

  $Bytes = [System.IO.File]::ReadAllBytes($Config)

  $Key = [System.Text.Encoding]::ASCII.GetBytes(
    "modman_default_game:"
  )

  $Position = -1

  # FIND KEY
  for ($i = 0; $i -le $Bytes.Length - $Key.Length; $i++) {

    $Match = $true

    for ($j = 0; $j -lt $Key.Length; $j++) {

      if ($Bytes[$i + $j] -ne $Key[$j]) {
        $Match = $false
        break
      }

    }

    if ($Match) {
      $Position = $i
      break
    }

  }

  # KEY NOT FOUND
  if ($Position -lt 0) {
    Show-ErrorMessage -Key "KeyNotFound"
    exit 1
  }

  # FIND END OF LINE
  $End = $Position + $Key.Length

  while (
    $End -lt $Bytes.Length -and $Bytes[$End] -ne 10 -and $Bytes[$End] -ne 13
  ) {
    $End++
  }

  # BUILD NEW CONFIGURATION
  $NewValue = [System.Text.Encoding]::ASCII.GetBytes(" $Game")

  $Result = [byte[]]::new(
    $Bytes.Length - ($End - ($Position + $Key.Length)) + $NewValue.Length
  )

  # COPY ORIGINAL CONTENT
  [Array]::Copy($Bytes, 0, $Result, 0, $Position + $Key.Length)

  # INSERT NEW VALUE
  [Array]::Copy(
    $NewValue, 0, $Result, $Position + $Key.Length, $NewValue.Length
  )

  # COPY REMAINING CONTENT
  [Array]::Copy(
    $Bytes,
    $End,
    $Result,
    $Position + $Key.Length + $NewValue.Length,
    $Bytes.Length - $End
  )

  # WRITE CONFIGURATION
  [System.IO.File]::WriteAllBytes($Config, $Result)

  # EXECUTION
  Start-Process -FilePath $Exe -WorkingDirectory $FM

} catch {

  # GLOBAL ERROR HANDLER
  $Exception = $_
  $ErrorMessage = $Messages.Errors.UnexpectedError

  if ($FormsAvailable) {
    Show-MessageBox -Message $ErrorMessage
  }

  Write-Host $ErrorMessage -ForegroundColor Red
  Write-Host $Exception.Exception.Message -ForegroundColor DarkRed

  exit 1

}
