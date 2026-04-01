$HISTORY_FILE = "/var/backups/postgresql/backup_history.csv"

$result = Detect-BackupAnomaly `
    -BackupFile $DAILY_FILE `
    -HistoryFile $HISTORY_FILE

if ($result.IsAnomaly) {

    $Message = " ANOMALIE BACKUP PostgreSQL
Fichier : $DAILY_FILE
Taille : $($result.Size)
Moyenne : $($result.Mean)
Ecart-type : $($result.Std)
Date : $(Get-Date)"

    Send-TelegramAlert -Message $Message
    Send-MailAlert `
        -Subject " Anomalie Backup PostgreSQL" `
        -Body $Message
}
