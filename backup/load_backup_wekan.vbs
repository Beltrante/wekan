' load_wekan_backup.vbs
' Script per ripristino (restore) di un backup Wekan
' Esegue i comandi Docker e scrive output nel file load_backup_log.txt

Option Explicit

' === VARIABILI ===
Dim shell, fso, projectDir, scriptPath, scriptFolder
Dim logFile, cmd, timeStamp, restoreFolder

' === INIZIALIZZAZIONE ===
Set shell = CreateObject("WScript.Shell")
Set fso   = CreateObject("Scripting.FileSystemObject")

' === PATHS ===
scriptPath   = WScript.ScriptFullName                 ' Percorso completo dello script
scriptFolder = fso.GetParentFolderName(scriptPath)    ' Cartella che contiene lo script (backup)
projectDir   = fso.GetParentFolderName(scriptFolder)  ' Cartella di progetto per comandi Docker (una sopra "backup")
logFile      = scriptFolder & "\logs\load_backup_log.txt" ' Percorso file di log

' === DEFINIZIONE FOLDER DA RIPRISTINARE ===
restoreFolder = scriptFolder & "\toRestore" ' Inserisci qui il nome della cartella di backup da ripristinare (es: "backups\dump_02_11_2025" oppure "toRestore")
If Not fso.FolderExists(restoreFolder & "\dump") Then ' Controlla esistenza folder del dump
    MsgBox "Cartella del dump da ripristinare non trovata: " & restoreFolder & "\dump", vbCritical, "Errore"
    WScript.Quit 1
End If

If Not fso.FolderExists(scriptFolder & "\logs") Then ' Controlla esistenza folder logs
    fso.CreateFolder scriptFolder & "\logs"
End If

' === DATA E ORA PER LOGS ===
timeStamp = "[" & Year(Now) & "-" & Right("0" & Month(Now),2) & "-" & Right("0" & Day(Now),2) & _
            " " & Right("0" & Hour(Now),2) & ":" & Right("0" & Minute(Now),2) & ":" & Right("0" & Second(Now),2) & "]"

' === COMANDO COMPLETO ===
cmd = "cmd /c cd /d """ & projectDir & """ && " & _
      "echo """ & timeStamp & """ Avvio ripristino backup Wekan >> """ & logFile & """ && " & _
      "docker stop wekan-app >> """ & logFile & """ 2>&1 && " & _
      "docker exec wekan-db rm -rf /data/dump >> """ & logFile & """ 2>&1 && " & _
      "docker cp """ & restoreFolder & "\dump"" wekan-db:/data/ >> """ & logFile & """ 2>&1 && " & _
      "docker exec wekan-db mongorestore --drop --dir=/data/dump >> """ & logFile & """ 2>&1 && " & _
      "docker start wekan-app >> """ & logFile & """ 2>&1 && " & _
      "echo """ & timeStamp & """ Ripristino completato da: """ & restoreFolder & "\dump"" >> """ & logFile & """ && echo. >> """ & logFile & """"

' === ESECUZIONE ===
shell.Run cmd, 1, True   ' 0 = finestra nascosta, True = attendi fine

Set shell = Nothing
Set fso   = Nothing
