# RugrebBiomes entwickeln und testen

## Stand

Dieses Repository bereitet den Windows-/IntelliJ-Workflow vor. Es ist noch
kein funktionsfaehiges Worldgen-V2-Pack: Biome, Generator-Verknuepfungen und
ein Test im Spiel fehlen. Auch das Manifest muss gegen die installierte
Hytale-Version geprueft werden. Die aktuelle offizielle Dokumentation war
bei der Vorbereitung aus der Cloud nicht erreichbar.

## Pack vervollstaendigen

1. In deiner Hytale-Version ein minimales Worldgen-V2-Beispiel mit den
   verfuegbaren Asset-/Worldgen-Werkzeugen erstellen oder ein zur Version
   passendes offizielles Beispiel verwenden.
2. Die exportierten Server-Assets unter `packs/RugrebBiomes/Server` ablegen;
   dabei die vom Export vorgegebene Verzeichnisstruktur beibehalten.
   Zusaetzliche gemeinsame Assets kommen gegebenenfalls unter `Common`.
3. Eigene eindeutige Asset-IDs verwenden und das Biom in der passenden
   Worldgen-V2-Generator-Konfiguration referenzieren. Eine Biom-Datei allein
   bewirkt noch nicht, dass das Biom generiert wird.
4. Manifest und Pack-Layout mit dem gueltigen Beispiel deiner Version
   vergleichen. Keine Versions- oder Schema-Kompatibilitaet wird hier behauptet.

## IntelliJ unter Windows

Repository lokal klonen und als Projekt oeffnen. PowerShell 5.1 (Windows)
oder PowerShell 7 verwenden. Kein JDK fuer diesen Kopier-/Pack-Workflow noetig.

Die gemeinsame Run-Konfiguration unter `.run` wird mit dem Repository
geliefert. In IntelliJ oben **Hytale-Pack installieren** auswaehlen und **Run**
druecken. Dafuer muss das **Shell Script**-Plugin aktiviert sein und
`powershell.exe` ueber den Windows-PATH erreichbar sein.

Das Skript ermittelt den Standardordner zur Laufzeit aus der Windows-Variable
`APPDATA`: `%APPDATA%\Hytale\UserData\Mods`. Der Ordner muss existieren;
sein Vorhandensein auf deinem PC wurde hier nicht geprueft.
Bei einem anderen Datenordner unter **Run > Edit Configurations > Script options**
`-ModsDirectory "D:\Dein\Hytale\Mods"` eintragen. Fuer eine Vorschau dort
zusaetzlich `-WhatIf` eintragen. Es wird keine globale Ausfuehrungsrichtlinie geaendert.

Optional kannst du stattdessen unter **Settings > Tools > External Tools > +** eintragen:

| Feld | Wert |
| --- | --- |
| Name | RugrebBiomes installieren |
| Program | `C:\Windows\System32\WindowsPowerShell\v1.0\powershell.exe` |
| Arguments | `-NoProfile -File "$ProjectFileDir$\scripts\Install-Pack.ps1" -ModsDirectory "D:\DEIN\Hytale-Test\mods"` |
| Working directory | `$ProjectFileDir$` |

Den Beispielpfad durch den existierenden Mod-Ordner deiner Testinstallation
ersetzen. Bei PowerShell 7 stattdessen den Pfad zu `pwsh.exe` verwenden.
Falls eine lokale Ausfuehrungsrichtlinie Skripte blockiert, die nach deinen
Windows-/Organisationsvorgaben erlaubte Freigabe oder Signierung verwenden.

Das Tool anschliessend ueber **Tools > External Tools** starten.
Alternativ im PowerShell-Terminal im Repository:

```powershell
.\scripts\Install-Pack.ps1 -ModsDirectory 'D:\DEIN\Hytale-Test\mods' -WhatIf
.\scripts\Install-Pack.ps1 -ModsDirectory 'D:\DEIN\Hytale-Test\mods'
```

`-WhatIf` prueft die Voraussetzungen und zeigt das Ziel, ohne zu schreiben.
Das leere Grundgeruest wird absichtlich abgelehnt. Das Skript verpackt nur
Manifest, Server und optional Common; das Manifest liegt direkt im ZIP-Root.
Es ersetzt ausschliesslich `Rugreb.RugrebBiomes.zip`. Eine vorhandene Version
wird vorher unter `.local/backups` gesichert. Andere Mods bleiben erhalten.
Alte Dateien verschwinden beim Austausch des kompletten ZIPs automatisch.

## Im Spiel pruefen

1. Testwelt bzw. Testserver vor dem Austausch schliessen.
2. Pack installieren und in Hytale pruefen, ob es erkannt und geladen wird.
   Asset-Fehler im Spiel-/Serverlog beheben.
3. Eine separate neue Testwelt mit dem passenden Worldgen-V2-Generator
   erstellen. Keine produktive Welt fuer diese Experimente verwenden.
4. Mit einem festen Seed vergleichen: Wird das neue Biom tatsaechlich
   ausgewaehlt? Stimmen Terrain, Oberflaeche, Vegetation und Biom-Uebergaenge?
   Vorhandene Chunks eignen sich nicht als Nachweis fuer neue Generierung.

Das Installationsskript prueft keine Worldgen-Semantik; ein erfolgreicher
Kopiervorgang ersetzt keinen Test im Spiel. Hot Reload wird nicht vorausgesetzt.
Fuer lokale Tests ist kein Commit/Push erforderlich. Aenderungen aus der Cloud
muessen zuerst per Git auf den Windows-PC uebertragen werden.
