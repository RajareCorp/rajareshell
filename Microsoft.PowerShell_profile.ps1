# --- CONFIGURATION PERSONNALISEE : RAJARESHELL ---
# Set-PSReadLineOption -PredictionSource History
# Set-PSReadLineOption -PredictionViewStyle ListView

function Update-TerminalTitle {
    $cpu = [math]::Round((Get-CimInstance Win32_Processor | Measure-Object -Property LoadPercentage -Average).Average)
    $os = Get-CimInstance Win32_OperatingSystem
    $ram = [math]::Round((($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / $os.TotalVisibleMemorySize) * 100)
    
    $host.ui.RawUI.WindowTitle = "RAJARESHELL | CPU: $cpu% | RAM: $ram%"
}

# Lancer la mise a jour toutes les 5 secondes en arriere-plan
$timer = New-Object System.Timers.Timer
$timer.Interval = 5000
Register-ObjectEvent -InputObject $timer -EventName Elapsed -Action { Update-TerminalTitle }
$timer.Start()

# 1. La commande d'aide
function rhelp {
    Write-Host "`n--- RAJARESHELL ---" -ForegroundColor DarkRed
    Write-Host "rhelp      : Affiche cette aide"
    Write-Host "rvenv      : Cree et active un venv Python"
    Write-Host "rprofil    : Ouvre la configuration du profil"
    Write-Host "rtree      : Arbre de fichiers (Option: -copy)"
    Write-Host "rfind      : Recherche de fichiers par nom"
    Write-Host "rfindtext  : Cherche un mot dans le code"
    Write-Host "rexplore   : Ouvre le dossier actuel dans l'explorateur"
    Write-Host "rport      : Gestion des ports (liste ou precis)"
    Write-Host "rip        : IPs Locale et Publique"
    Write-Host "rscratch   : Espace de test ephemere (-clean / -py)"
    Write-Host "rback      : Retour au dossier precedent"
    Write-Host "rbench {cmd} : Mesure le temps d'execution (Ex: rbench {python script.py})"
    Write-Host ".. / ...   : Navigation rapide"
    Write-Host "----------------------------`n" -ForegroundColor DarkRed
}

function rbench {
    param([Parameter(Mandatory=$true)][scriptblock]$code)
    
    Write-Host "Lancement du benchmark..." -ForegroundColor Gray
    $sw = [System.Diagnostics.Stopwatch]::StartNew()
    
    # Execution du code fourni
    & $code
    
    $sw.Stop()
    
    $ms = $sw.Elapsed.TotalMilliseconds
    $seconds = [math]::Round($ms / 1000, 3)
    
    Write-Host "`n----------------------------" -ForegroundColor DarkRed
    Write-Host "Temps d'execution : " -NoNewline
    Write-Host "$seconds secondes " -NoNewline -ForegroundColor Cyan
    Write-Host "($([math]::Round($ms, 2)) ms)" -ForegroundColor Gray
    Write-Host "----------------------------" -ForegroundColor DarkRed
}

# 2. Gestion de l'environnement virtuel Python
function rvenv {
    if (!(Test-Path ".venv")) {
        Write-Host "--- Creation du venv... ---" -ForegroundColor Yellow
        # On tente la création standard
        python -m venv .venv
        
        if ($LASTEXITCODE -ne 0) {
            Write-Host "Erreur lors de la création. Nettoyage..." -ForegroundColor Red
            Remove-Item -Recurse -Force .venv
            return
        }
    }
    
    if (Test-Path ".\.venv\Scripts\Activate.ps1") {
        Write-Host "--- Activation du venv... ---" -ForegroundColor Green
        & .\.venv\Scripts\Activate.ps1
    } else {
        Write-Host "Erreur : Le script d'activation est introuvable." -ForegroundColor Red
    }
}

# 3. Generation de l'arborescence
function rtree {
    param(
        [string]$customPath = ".", 
        [switch]$copy
    )

    # Localisation dynamique du script compagnon
    $scriptPath = Join-Path -Path $PSScriptRoot -ChildPath "Generate-Tree.ps1"

    if (Test-Path $scriptPath) {
        # Préparation de la commande avec Bypass
        if ($copy) {
            powershell -ExecutionPolicy Bypass -File "$scriptPath" -Path "$customPath" | Set-Clipboard
            Write-Host "Arborescence copiée dans le presse-papier !" -ForegroundColor Magenta
        } else {
            powershell -ExecutionPolicy Bypass -File "$scriptPath" -Path "$customPath"
        }
    } else {
        # L'affichage de $scriptPath ici aide à débugger si le fichier est déplacé
        Write-Host "Erreur : Script introuvable à l'emplacement : $scriptPath" -ForegroundColor Red
    }
}

# 4. Edition rapide du profil
function rprofil {
    Write-Host "Ouverture du profil..." -ForegroundColor Magenta
    code $PROFILE
}

# 5. Recherche de texte avec exclusion
function rfindtext {
    param([Parameter(Mandatory=$true)][string]$text)
    
    $exclude = @("*.git*", "*node_modules*", "*.venv*", "*__pycache__*", "*dist*", "*bin*", "*obj*", "*build*", "*coverage*", "*logs*", "*tmp*", "*temp*", "*cache*", "*vendor*", "*packages*", "*.nuxt*")
    
    Get-ChildItem -Recurse -Exclude $exclude -ErrorAction SilentlyContinue | 
    Select-String -Pattern $text | 
    Select-Object Path, LineNumber, Line
}

function rfind {
    param([string]$name)
    Get-ChildItem -Recurse -Filter "*$name*" -ErrorAction SilentlyContinue | Select-Object Name, FullName
}

# 6. Explorateur Windows
function rexplore {
    param([string]$path = ".")
    Invoke-Item $path
}

# 7. Raccourcis de navigation et Historique
$global:PreviousLocation = $null

function rback {
    if ($global:PreviousLocation) {
        $temp = Get-Location
        Set-Location $global:PreviousLocation
        $global:PreviousLocation = $temp
    } else {
        Write-Host "Aucun historique de dossier." -ForegroundColor Gray
    }
}

function .. { $global:PreviousLocation = Get-Location; cd .. }
function ... { $global:PreviousLocation = Get-Location; cd ../.. }
function .... { $global:PreviousLocation = Get-Location; cd ../../.. }

# 8. Outils Reseau
function rip {
    $localIp = (Get-NetIPAddress -AddressFamily IPv4 | Where-Object { $_.InterfaceAlias -like "*Wi-Fi*" -or $_.InterfaceAlias -like "*Ethernet*" }).IPAddress
    Write-Host "IP Locale   : $localIp" -ForegroundColor Cyan
    try {
        $publicIp = Invoke-RestMethod -Uri "https://api.ipify.org" -TimeoutSec 2
        Write-Host "IP Publique : $publicIp" -ForegroundColor Magenta
    } catch {
        Write-Host "IP Publique : Impossible de recuperer l'IP" -ForegroundColor Red
    }
}

function rport {
    param([Parameter(Mandatory=$false)][int]$port)

    if ($port) {
        $process = Get-NetTCPConnection -LocalPort $port -State Listen -ErrorAction SilentlyContinue
        if ($process) {
            $id = $process[0].OwningProcess
            $name = (Get-Process -Id $id).ProcessName
            Write-Host "Le port $port est utilise par : $name (PID: $id)" -ForegroundColor Yellow
        } else {
            Write-Host "Le port $port est libre." -ForegroundColor Green
        }
    } else {
        Write-Host "--- PORTS EN ECOUTE ---" -ForegroundColor Cyan
        $connections = Get-NetTCPConnection -State Listen -ErrorAction SilentlyContinue | 
                       Select-Object LocalPort, OwningProcess | Sort-Object LocalPort -Unique

        foreach ($conn in $connections) {
            try {
                $pName = (Get-Process -Id $conn.OwningProcess -ErrorAction SilentlyContinue).ProcessName
                if ($null -eq $pName) { $pName = "Inconnu" }
                Write-Host ("Port: {0,-10} Process: {1}" -f $conn.LocalPort, $pName) -ForegroundColor Gray
            } catch { continue }
        }
    }
}

# Le Scratchpad (Le bac a sable Linux-style)
function rscratch {
    param(
        [switch]$clean, # Vide le dossier
        [switch]$py     # Cree un fichier script.py vide et l'ouvre
    )
    
    if ($clean) {
        Remove-Item "$global:ScratchPath\*" -Recurse -Force -ErrorAction SilentlyContinue
        Write-Host "Scratchpad nettoye." -ForegroundColor Yellow
    }

    Set-Location $global:ScratchPath
    
    if ($py) {
        $file = "test_script.py"
        if (!(Test-Path $file)) { New-Item $file }
        code $file
    }

    Write-Host "Mode Scratchpad actif : $global:ScratchPath" -ForegroundColor Magenta
}

# 9. Prompt Custom (Style moderne avec Git)
function prompt {
    $path = $ExecutionContext.SessionState.Path.CurrentLocation
    $time = Get-Date -Format "HH:mm"
    
    $gitBranch = ""
    if (git rev-parse --is-inside-work-tree 2>$null) {
        $branch = git branch --show-current 2>$null
        if ($branch) { $gitBranch = " ($branch)" }
    }
    
    Write-Host "" 
    Write-Host "[$time]" -NoNewline -ForegroundColor Gray
    Write-Host " RAJARESHELL" -NoNewline -ForegroundColor DarkRed
    Write-Host " > " -NoNewline -ForegroundColor White
    Write-Host "$path" -NoNewline -ForegroundColor Cyan
    
    if ($gitBranch) {
        Write-Host "$gitBranch" -NoNewline -ForegroundColor Yellow
    }
    
    Write-Host "" 
    return ">> "
}

# Lancer l'aide au demarrage
Clear-Host
rhelp