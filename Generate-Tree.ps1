<#
.SYNOPSIS
    Génère une représentation textuelle de l'arborescence d'un répertoire,
    au format ├──, └── et │ comme dans votre exemple, avec prise en charge
    d'une liste d'éléments à ignorer.
.DESCRIPTION
    Le script parcourt récursivement le répertoire fourni,
    trie d'abord les dossiers puis les fichiers,
    applique les filtres d'ignore, puis construit les préfixes nécessaires
    pour garder les barres verticales.
.PARAMETER Path
    Chemin du répertoire à analyser.
.PARAMETER Ignore
    Tableau de motifs (wildcards) à exclure. Exemple : *.git*, bin, *.tmp
.EXAMPLE
    .\Generate-Tree.ps1 -Path ..\Shield -Ignore @('*.git*','bin','*.tmp', 'obj', '*.dll', 'Assets', '.vs')
#>

param(
    # Par défaut, on prend le dossier où se trouve la console (.)
    [Parameter(Mandatory=$false)]
    [string]$Path = ".",

    # Liste d'exclusion par défaut (tu peux en ajouter d'autres ici)
    [string[]]$Ignore = @(
        '*.git*', 'node_modules', '.venv', '__pycache__', 
        '.vs', 'bin', 'obj', '*.dll', 'dist', '.DS_Store',
        'Thumbs.db', 'Assets', 'logs', 'temp', 'tmp',
        'venv', 'env', 'virtualenv', '*.log', '*.cache', '*.bak', '*.backup', '*.swp', '*.swo',
        'node_modules', 'bower_components', 'vendor', 'packages',
        'coverage', 'dist', 'build', 'out', 'release', 'debug',
        'logs', 'temp', 'tmp', 'cache', 'caches', 'sessions', 'session',
        '.nuxt', '.nuxt', '.next', '.vuepress', '.vscode', '.idea', '.vs', '.vsscc',
        '.git', '.github', '.gitlab', '.gitattributes', '.gitignore',
        '.gitmodules', '.gitkeep', '.gitconfig', '.git-credentials',
        'node_modules', 'bower_components', 'vendor', 'packages'
    )
)

function Should-Ignore {
    <#
    .SYNOPSIS
        Détermine si un objet (fichier ou dossier) doit être ignoré.
    .DESCRIPTION
        Compare le nom complet de l'objet (ou son nom simple) à chaque motif
        fourni dans `$Ignore`. La comparaison utilise le mode -like (wildcards).
    .PARAMETER Item
        L'objet retourné par Get-ChildItem.
    .OUTPUTS
        [bool] True si l'objet correspond à l'un des motifs d'ignore.
    #>
    param([System.IO.FileSystemInfo]$Item)

    foreach ($pattern in $Ignore) {
        if ($Item.FullName -like $pattern -or $Item.Name -like $pattern) {
            return $true
        }
    }
    return $false
}

function Write-Tree {
    param(
        [string]$Folder,
        [string]$Prefix
    )

    # -------------------------------------------------
    # 1️ Récupérer les entrées, appliquer le filtre
    # -------------------------------------------------
    $children = Get-ChildItem -LiteralPath $Folder -Force |
                Where-Object { -not (Should-Ignore $_) } |
                # Trier : dossiers d'abord (0), fichiers (1), puis par nom
                Sort-Object `
                    @{Expression = { if ($_.PSIsContainer) { 0 } else { 1 } }}, `
                    Name

    $count = $children.Count
    $i = 0

    foreach ($item in $children) {
        $i++

        # Choix du connecteur (├── ou └──)
        if ($i -eq $count) {
            $connector = '└── '
        } else {
            $connector = '├── '
        }

        # Remplace la ligne Write-Host existante par celle-ci pour différencier les dossiers
        if ($item.PSIsContainer) {
            Write-Host ("{0}{1}" -f $Prefix, $connector) -NoNewline
            Write-Host $item.Name -ForegroundColor Cyan
        } else {
            Write-Host ("{0}{1}{2}" -f $Prefix, $connector, $item.Name)
        }

        if ($item.PSIsContainer) {
            # -------------------------------------------------
            # 2️ Calcul du préfixe pour le niveau suivant
            # -------------------------------------------------
            if ($i -eq $count) {
                # Dernier élément du niveau : pas de barre verticale
                $newPrefix = $Prefix + '    '
            } else {
                # Il reste d'autres éléments au même niveau : on garde la barre
                $newPrefix = $Prefix + '│   '
            }

            Write-Tree -Folder $item.FullName -Prefix $newPrefix
        }
    }
}

# -------------------------------------------------------------------------
# Point d'entrée du script
# -------------------------------------------------------------------------

# Affichage du répertoire racine (ex. : Shield/)
$baseName = Split-Path -Leaf (Resolve-Path $Path)
Write-Host ("{0}/" -f $baseName) -ForegroundColor Cyan

Write-Tree -Folder (Resolve-Path $Path) -Prefix ''