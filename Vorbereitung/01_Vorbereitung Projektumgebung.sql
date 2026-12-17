-- neue Datenbank mit Schema fürs Datenladen vorbereiten
CREATE DATABASE IF NOT EXISTS ENERGY;

-- Schema für die Rohdaten
CREATE SCHEMA IF NOT EXISTS ENERGY.RAW;

-- Warehouse für das Energieprojekt
CREATE WAREHOUSE IF NOT EXISTS ENERGY_WH
    WAREHOUSE_SIZE = 'XSMALL'
    AUTO_SUSPEND = 60              --- warehouse wird nach 60 Sekunden Inaktivität gestoppt
    AUTO_RESUME = TRUE              -- automtsicher Start bei Abfrage
    INITIALLY_SUSPENDED = TRUE;

-- Erstellte Umgebung nutzen
USE WAREHOUSE ENERGY_WH;
USE DATABASE ENERGY;
USE SCHEMA RAW;

-- Dateiformat für unsere CSV-Dateien festlegen
CREATE FILE FORMAT IF NOT EXISTS FF_ENERGY_CSV
    TYPE = CSV
    FIELD_DELIMITER = ','
    SKIP_HEADER = 1
    FIELD_OPTIONALLY_ENCLOSED_BY = '"'
    EMPTY_FIELD_AS_NULL = TRUE
    NULL_IF = ('', 'NULL', 'null')
    ENCODING = 'UTF8';

-- Ablageort für unsere CSV-Dateien erstellen
CREATE STAGE IF NOT EXISTS ENERGY_STAGE
    FILE_FORMAT = FF_ENERGY_CSV;
