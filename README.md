# Snowflake-Projekt Energiewirtschaft USA 2025

## Projektbeschreibung

Wie ist der US-amerikanische Stromsektor im Jahr 2025 aufgestellt? Welche Energieträger prägen die Stromerzeugung, wie verteilt sich die installierte Erzeugungsleistung und welche Kundengruppen weisen den höchsten Stromabsatz auf?

In diesem Projekt analysiere ich den US-amerikanischen Strommarkt auf Basis offizieller Daten der **U.S. Energy Information Administration (EIA)** für das Jahr 2025.

Ziel ist es, einen Überblick über die Struktur des US-amerikanischen Strommarktes zu gewinnen und aus umfangreichen Rohdaten eine strukturierte Datengrundlage für verschiedene energiewirtschaftliche Analysen zu schaffen.


## Technologien

- **Snowflake** – Cloud Data Warehouse
- **SQL** – Datenaufbereitung, Transformation und Analyse
- **dbt** – Datenmodellierung und Qualitätssicherung
- **Python** – Datenvorbereitung
- **Git & GitHub** – Versionsverwaltung


## Datenquellen

Verwendet werden drei Datensätze der U.S. Energy Information Administration:

- **EIA-860:** Kraftwerke, Generatoren und installierte Erzeugungskapazitäten
- **EIA-923:** Stromerzeugung und Brennstoffdaten
- **EIA-861:** Stromabsatz und Kundengruppen

Die Analyse beschränkt sich auf das Datenjahr 2025 und umfasst die 50 US-Bundesstaaten sowie Washington, D.C.


## Vorgehensweise

Das Projekt wurde in mehreren Schritten umgesetzt:

1. **Datenbeschaffung und Vorbereitung:** Herunterladen, Prüfen und Aufbereiten der EIA-Rohdaten.
2. **Datenimport:** Laden der ausgewählten Datensätze in Snowflake.
3. **Explorative Datenanalyse:** Untersuchung von Datenstrukturen, fehlenden Werten, Duplikaten und Datenbeziehungen.
4. **Datenmodellierung mit dbt:** Aufbau von Staging-, Intermediate- und Mart-Modellen.
5. **Qualitätssicherung:** Einsatz von dbt-Tests und Snapshots.
6. **Analyse und Visualisierung:** Auswertung der aufbereiteten Daten in Snowflake Notebooks.


## Datenmodell

Für die analytische Auswertung wurden drei zentrale Faktenmodelle erstellt:

| Faktenmodell | Inhalt |
|---|---|
| `FCT_MONTHLY_GENERATION` | Monatliche Stromerzeugung nach Kraftwerk und Energieträger |
| `FCT_INSTALLED_CAPACITY` | Installierte Erzeugungsleistung nach Bundesstaat und Technologie |
| `FCT_ELECTRICITY_SALES` | Stromabsatz nach Versorgungsunternehmen und Kundengruppe |

Ergänzend werden Seed-Tabellen für Energieträger, Anlagentechnologien und US-Bundesstaaten als Referenzdaten verwendet.


## Analysefragen


### 1. Stromerzeugung (Electricity Generation)

- Wie verteilt sich die Stromerzeugung auf die verschiedenen Energieträger?
- Wie hoch ist der Anteil erneuerbarer Energien?
- Wie entwickelt sich die Stromerzeugung im Jahresverlauf?


### 2. Installierte Leistung (Installed Capacity)

- Welche Technologien verfügen über die höchste installierte Leistung?
- In welchen Bundesstaaten ist besonders viel Erzeugungskapazität vorhanden?
- Wo ist der Anteil erneuerbarer Energien an der installierten Leistung besonders hoch?


### 3. Stromabsatz (Electricity Sales)

- Wie verteilt sich der Stromabsatz auf Privathaushalte, Gewerbe, Industrie und Verkehr?
- Welche Kundengruppen weisen den höchsten Stromabsatz auf?

## Zentrale Erkenntnisse

- **Erdgas prägt die Stromerzeugung:** Erdgas ist mit rund 1,8 Milliarden MWh der mit Abstand wichtigste Energieträger. Kernenergie und Kohle folgen mit deutlichem Abstand.

- **Erneuerbare Energien erreichen rund 24 %:** Wind- und Solarenergie sind die wichtigsten erneuerbaren Stromquellen in unserer Auswertung. Zusammen mit Wasserkraft und weiteren erneuerbaren Energieträgern erreichen sie einen Anteil von 23,98 %.

- **Die installierte Leistung zeigt eine vielfältige Erzeugungsstruktur:** Erdgas- und Kohlekraftwerke stellen einen großen Teil der installierten Leistung. Gleichzeitig verfügen Wind- und Solaranlagen bereits über erhebliche Erzeugungsleistungen.

- **Private Haushalte sind die größte Kundengruppe:** In der betrachteten Auswertung gebündelter Stromlieferungen entfallen rund 1.268 Mio. MWh Stromabsatz auf private Haushalte, rund 1.052 Mio. MWh auf Gewerbe und Dienstleistungen sowie rund 702 Mio. MWh auf die Industrie.

## Ergebnisse im Überblick

### Stromerzeugung nach Energieträger

<img width="2187" height="360" alt="image" src="https://github.com/user-attachments/assets/a76abf6e-2bc4-4cf3-aca2-91f8aef7eb0d" />

### Monatliche Stromerzeugung

<img width="1417" height="367" alt="image" src="https://github.com/user-attachments/assets/bfd6d87f-b27a-46a0-9b82-b01461bea8f1" />

### Erneuerbare Stromerzeugung nach Energieträger

<img width="1183" height="381" alt="image" src="https://github.com/user-attachments/assets/d21ef39d-5ae7-44a4-a470-aa1f89d32397" />

### Installierte Erzeugungsleistung nach Bundesstaaten und Technologien

<img width="1350" height="371" alt="image" src="https://github.com/user-attachments/assets/1dfd74ef-df61-43f4-a06e-d3a427ff1107" />

### Technologien nach höchster installierter Leistung

<img width="1418" height="365" alt="image" src="https://github.com/user-attachments/assets/243b7f26-7423-415c-9018-96fddfee3e1f" />


## Was ich aus dem Projekt mitnehme

Von der Aufbereitung der Rohdaten über die Modellierung mit dbt bis zur Analyse in Snowflake habe ich eine vollständige Datenpipeline aufgebaut.

Dabei konnte ich insbesondere meine Kenntnisse in SQL, Datenmodellierung, Datenqualität und analytischer Auswertung praktisch vertiefen.

**Projektziel:** Aufbau einer nachvollziehbaren Datenpipeline vom Rohdatensatz bis zur analytischen Auswertung – mit Fokus auf Datenqualität, verständliche Modellierung und aussagekräftige Ergebnisse.

---

**Datenquelle:** [U.S. Energy Information Administration (EIA)](https://www.eia.gov/)

