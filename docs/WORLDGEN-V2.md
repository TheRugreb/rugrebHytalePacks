# Worldgen V2: belegter Workflow und erstes Beispiel

Geprueft am 27.11.2026 gegen den aktuellen abrufbaren `main`-Stand von
HytaleModding/site, Commit `903303336cfc29f07b2a18c09c8c7055bfdc1ac0`.
Die Website kennzeichnet diesen Bereich als von Hypixel Studios Canada Inc.
bereitgestellte offizielle Dokumentation. Das ist ein Dokumentationsabgleich,
kein Test gegen deine konkrete Hytale-Buildnummer. Hytale.com selbst war
aus der Cloud nicht erreichbar. Die verlinkten Google-Drive-Downloads
wurden hier nicht heruntergeladen oder im Spiel geprueft.

## Ist das der Standard?

Der dokumentierte Weg ist ein **Asset Pack**, vorzugsweise im Asset Editor
angelegt, und der **Hytale Node Editor** fuer Worldgen-Assets. Ein ZIP oder
ein Ordner mit Manifest und korrekter Asset-Struktur ist vorgesehen.
IntelliJ, unsere ZIP-Installation und der Rueckimport sind zusaetzliche
Entwicklungshilfen, keine offiziellen Hytale-Integrationen.

Die Dokumentation nennt:

- `Server/HytaleGenerator/Biomes`: Biom-Konfigurationen.
- `Server/HytaleGenerator/WorldStructure`: Zusammenstellung der Biome.
- `Server/HytaleGenerator/Density` und `Assignments`: gemeinsam referenzierte Assets.
- `Server/Instances`: Testinstanzen mit `Instance.bson`, die den Generator
  `HytaleGenerator` und eine `WorldStructure` auswaehlen.
- Node Editor ueber **B > Content Creation > Asset-Editor-Dropdown**.
- Testinstanz ueber `/instances spawn <instance>`.
- Live-Vorschau neu generierter Bereiche ueber `/viewport --radius 5`.

Meine fruehere allgemeine Empfehlung "neue Testwelt erstellen" war deshalb
unvollstaendig: Fuer den hier beschriebenen Weg ist die passend konfigurierte
HytaleGenerator-Instanz entscheidend. Eine einzelne Biom-JSON reicht nicht.

## So holst du ein brauchbares Beispiel

1. Notiere die Hytale-Version/Buildnummer und den verwendeten Update-Kanal.
2. Oeffne die unten verlinkte Anleitung **How to edit and create Biomes**.
   Sie verlinkt ein Beispiel-Asset-Pack **mit Instanz-Konfiguration**:
   https://drive.google.com/file/d/1W3llGUxdi5yuVV4Xjxg0nYEXksEKamwQ/view
   Lade das dort angebotene Beispiel herunter; der Inhalt und seine
   Kompatibilitaet muessen bei dir noch geprueft werden.
3. Pack gemaess Anleitung unter `%APPDATA%\Hytale\UserData\Mods` ablegen
   und in einer separaten Testwelt aktivieren. Nicht das vorhandene
   RugrebBiomes-Grundgeruest damit ueberschreiben.
4. Laut Anleitung Operator werden (`/op self`) und Creative-Modus verwenden
   (dort ist die Taste **O** genannt). Die mitgelieferte Instanz identifizieren
   und mit `/instances spawn <instance>` starten. Der Name stammt aus dem
   Beispiel, er ist hier nicht geraten.
5. Mit **B** den Content-Creation-Bereich oeffnen und im Dropdown den
   **Node Editor** waehlen. Ueber dessen File-Menue eine Biom-Datei aus
   `Server/HytaleGenerator/Biomes` des Beispiels oeffnen. Fuer eine erste
   Aenderung das Beispiel in einem eigenen bearbeitbaren Pack verwenden;
   den tatsaechlichen Speicherort beim Speichern festhalten.
6. Pruefen, ob die Instanz ohne Asset-Fehler startet. Fuer die Live-Vorschau
   `/viewport --radius 5` nutzen. Falls Menues oder Befehle abweichen,
   Fehlermeldung und Buildnummer notieren, statt ein Format zu erraten.
7. Mir das kleine Beispiel-Pack als ZIP mit Manifest, `Server/HytaleGenerator`,
   `Server/Instances` und benoetigten eigenen Abhaengigkeiten geben, dazu
   Buildnummer und Testergebnis. Nicht die komplette Spiel-Assets.zip oder
   deinen gesamten Save hochladen. Alternativ das unveraenderte offizielle
   Beispiel und die konkreten geaenderten Dateien getrennt bereitstellen.

Darauf koennen wir ein eigenes, eindeutig benanntes RugrebBiomes-Biom samt
WorldStructure und Testinstanz aufbauen. Ab dann funktioniert der eingerichtete
Import fuer dein eigenes Pack mit Group `Rugreb` und Name `RugrebBiomes`.

## Quellen

- [Asset Packs: Erstellung, Manifest, globale und weltbezogene Mod-Ordner](https://github.com/HytaleModding/site/blob/903303336cfc29f07b2a18c09c8c7055bfdc1ac0/content/docs/en/official-documentation/worldgen/pack-tutorial/asset-packs.mdx)
- [How to edit and create Biomes: Beispiel, Instanzen, Node Editor, Viewport](https://github.com/HytaleModding/site/blob/903303336cfc29f07b2a18c09c8c7055bfdc1ac0/content/docs/en/official-documentation/worldgen/worldgen-tutorial/README.mdx)
