' backup_wekan_log.vbs
' Script per backup Wekan con log giornaliero
' Esegue i comandi Docker e scrive output nel file create_backup_log.txt

Option Explicit

' === VARIABILI ===
Dim shell, fso, projectDir, scriptPath, scriptFolder, logFile
Dim cmd, timeStamp, dumpFolderName, dumpFolderPath, dateSuffix, innerDumpFolder

' === INIZIALIZZAZIONE ===
Set shell = CreateObject("WScript.Shell")
Set fso   = CreateObject("Scripting.FileSystemObject")

' === PATHS ===
scriptPath   = WScript.ScriptFullName                   ' Percorso completo dello script
scriptFolder = fso.GetParentFolderName(scriptPath)      ' Cartella che contiene lo script (backup)
projectDir   = fso.GetParentFolderName(scriptFolder)    ' Cartella di progetto per comandi Docker (una sopra "backup")
logFile      = scriptFolder & "\logs\create_backup_log.txt" ' Percorso file di log

' === CREAZIONE FOLDER STRUTTURA ===
If Not fso.FolderExists(scriptFolder & "\logs") Then
    fso.CreateFolder scriptFolder & "\logs"
End If
If Not fso.FolderExists(scriptFolder & "\backups") Then
    fso.CreateFolder scriptFolder & "\backups"
End If

' === DEFINIZIONE NOMI E PERCORSI ===
dateSuffix       = Right("0" & Day(Now),2) & "_" & Right("0" & Month(Now),2) & "_" & Year(Now)
dumpFolderName   = "dump_" & dateSuffix
dumpFolderPath   = scriptFolder & "\backups\" & dumpFolderName
innerDumpFolder  = dumpFolderPath & "\dump"

' Crea le cartelle di destinazione se non esistono
If Not fso.FolderExists(dumpFolderPath) Then
    fso.CreateFolder dumpFolderPath
End If
If Not fso.FolderExists(innerDumpFolder) Then
    fso.CreateFolder innerDumpFolder
End If

' === DATA E ORA PER LOGS ===
timeStamp = "[" & Year(Now) & "-" & Right("0" & Month(Now),2) & "-" & Right("0" & Day(Now),2) & _
            " " & Right("0" & Hour(Now),2) & ":" & Right("0" & Minute(Now),2) & ":" & Right("0" & Second(Now),2) & "]"

' === COMANDO COMPLETO ===
' NOTA: il punto finale dopo /data/dump/. serve a copiare solo il contenuto della cartella dump
cmd = "cmd /c cd /d """ & projectDir & """ && " & _
      "echo """ & timeStamp & """ Avvio backup Wekan >> """ & logFile & """ && " & _
      "docker stop wekan-app >> """ & logFile & """ 2>&1 && " & _
      "docker exec wekan-db rm -rf /data/dump >> """ & logFile & """ 2>&1 && " & _
      "docker exec wekan-db mongodump -o /data/dump >> """ & logFile & """ 2>&1 && " & _
      "docker cp wekan-db:/data/dump/. """ & innerDumpFolder & """ >> """ & logFile & """ 2>&1 && " & _
      "docker start wekan-app >> """ & logFile & """ 2>&1 && " & _
      "echo """ & timeStamp & """ Backup completato: """ & innerDumpFolder & """ >> """ & logFile & """ && echo. >> """ & logFile & """"

' === ESECUZIONE ===
shell.Run cmd, 1, True   ' 0 = finestra nascosta, True = attendi fine

Set shell = Nothing
Set fso   = Nothing
