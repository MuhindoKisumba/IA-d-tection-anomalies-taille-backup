# ==========================================
# IA DETECTION ANOMALIE BACKUP
# ==========================================

function Detect-BackupAnomaly {
    param (
        [string]$BackupFile,
        [string]$HistoryFile
    )

    $size = (Get-Item $BackupFile).Length

    Write-Output " Taille backup : $size octets"

    # Si pas d'historique → init
    if (!(Test-Path $HistoryFile)) {
        "date,size" | Out-File $HistoryFile
    }

    # Charger historique
    $data = Import-Csv $HistoryFile

    # Ajouter nouvelle valeur
    $newEntry = [PSCustomObject]@{
        date = (Get-Date)
        size = $size
    }

    $data += $newEntry

    # Garder max 30 jours
    if ($data.Count -gt 30) {
        $data = $data | Select-Object -Last 30
    }

    # Calcul statistique
    $sizes = $data.size | ForEach-Object { [double]$_ }

    $mean = ($sizes | Measure-Object -Average).Average
    $std = [math]::Sqrt(($sizes | ForEach-Object { ($_ - $mean) * ($_ - $mean) } | Measure-Object -Average).Average)

    Write-Output " Moyenne : $mean"
    Write-Output " Écart-type : $std"

    $lower = $mean - (2 * $std)
    $upper = $mean + (2 * $std)

    Write-Output " Intervalle normal : [$lower - $upper]"

    # Sauvegarder historique
    $data | Export-Csv $HistoryFile -NoTypeInformation

    # Détection anomalie
    if ($size -lt $lower -or $size -gt $upper) {
        Write-Output " ANOMALIE DETECTEE"

        return @{
            IsAnomaly = $true
            Size = $size
            Mean = $mean
            Std = $std
        }
    }

    Write-Output " Taille normale"
    return @{ IsAnomaly = $false }
}
