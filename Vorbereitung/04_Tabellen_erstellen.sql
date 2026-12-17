-- weitere Tabellen erstellen

USE WAREHOUSE ENERGY_WH;
USE DATABASE ENERGY;
USE SCHEMA RAW;

-- Tabelle 1 EIA860_UTILITY bereits erstellt und geladen  (Wer betreibt die Anlagen?)

------------------------------------------------------------
-- Tabelle 2 EIA860_PLANT (Wo befindet sich die Anlage?)
------------------------------------------------------------
SELECT *
FROM TABLE(
    INFER_SCHEMA(
        LOCATION => '@ENERGY.RAW.ENERGY_STAGE/eia860_plant.csv',
        FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_HEADER'
    )
);
-- es sind insgesamt 42 Tabellen, das ist zu viel, wir müssen reduzieren
-- daher brauchen wir die Spaltenreihenfolge

SELECT
    ORDER_ID,
    COLUMN_NAME,
    TYPE
FROM TABLE(
    INFER_SCHEMA(
        LOCATION => '@ENERGY.RAW.ENERGY_STAGE/eia860_plant.csv',
        FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_HEADER'
    )
)
ORDER BY ORDER_ID;

-- Folgende Spalten wollen wir behalten
/*
2	Plant Code	NUMBER(5, 0)
0	Utility ID	NUMBER(5, 0)
3	Plant Name	TEXT
6	State	TEXT
5	City	TEXT
8	County	TEXT
9	Latitude	TEXT
10	Longitude	TEXT
12	Balancing Authority Code	TEXT
34	Energy Storage	BOOLEAN

ACHTUNG: INFER SCHEMA fängt bei 0 an zu zählen, beim COPY INTO BEFEHL müssen wir daher jeweils eine Zahl höher gehen
*/


CREATE TABLE IF NOT EXISTS ENERGY.RAW.EIA860_PLANT (
    PLANT_ID NUMBER(5,0),
    UTILITY_ID NUMBER(5,0),
    PLANT_NAME VARCHAR,
    STATE VARCHAR,
    CITY VARCHAR,
    COUNTY VARCHAR,
    LATITUDE FLOAT,
    LONGITUDE FLOAT,
    NERC_REGION VARCHAR,
    IS_ENERGY_STORAGE BOOLEAN
);

COPY INTO ENERGY.RAW.EIA860_PLANT
FROM (
    SELECT
        $3,
        $1,
        $4,
        $7,
        $6,
        $9,
        TRY_TO_DOUBLE($10),
        TRY_TO_DOUBLE($11),
        $12,
        TRY_TO_BOOLEAN($35)
    FROM @ENERGY.RAW.ENERGY_STAGE/eia860_plant.csv
        (FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_CSV')
)
ON_ERROR = 'ABORT_STATEMENT';

SELECT COUNT(*)
FROM ENERGY.RAW.EIA860_PLANT; -- 17349 Zeilen

SELECT *
FROM ENERGY.RAW.EIA860_PLANT
LIMIT 10;

------------------------------------------------------------
-- Tabelle 3 EIA860_GENERATOR (Welche Leistung und Technologien haben die Generatoren)
------------------------------------------------------------
SELECT
    ORDER_ID,
    COLUMN_NAME,
    TYPE
FROM TABLE(
    INFER_SCHEMA(
        LOCATION => '@ENERGY.RAW.ENERGY_STAGE/eia860_generator.csv',
        FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_HEADER'
    )
)
ORDER BY ORDER_ID;

/*
folgende Spalten wollen wir nutzen
0	Utility ID	TEXT
2	Plant Code	NUMBER(6, 1)
6	Generator ID	TEXT
4	State	TEXT
5	County	TEXT
7	Technology	TEXT
8	Prime Mover	TEXT   
15	Nameplate Capacity (MW)	NUMBER(5, 1)       Nennleistung des Generators (alles in Megawatt)
17	Summer Capacity (MW)	TEXT               Verfügbare Leistung Sommer
18	Winter Capacity (MW)	TEXT                Verfügbare Leistung Winter
23	Status	TEXT
25	Operating Month	NUMBER(3, 1)         Monat der Inbetriebnahme
26	Operating Year	NUMBER(5, 1)         Jahr der Inbetriebnahme
30	Sector Name	TEXT
33	Energy Source 1	TEXT                   primär eingesetzter Energieträger
*/

CREATE TABLE IF NOT EXISTS ENERGY.RAW.EIA860_GENERATOR (
    UTILITY_ID NUMBER(5,0),
    PLANT_ID NUMBER(6,0),
    GENERATOR_ID VARCHAR,
    STATE VARCHAR,
    COUNTY VARCHAR,
    TECHNOLOGY VARCHAR,
    PRIME_MOVER VARCHAR,
    NAMEPLATE_CAPACITY_MW NUMBER(10,2),
    SUMMER_CAPACITY_MW NUMBER(10,2),
    WINTER_CAPACITY_MW NUMBER(10,2),
    STATUS VARCHAR,
    OPERATING_MONTH NUMBER(2,0),
    OPERATING_YEAR NUMBER(4,0),
    ENERGY_SOURCE_1 VARCHAR,
    SECTOR_NAME VARCHAR
);


COPY INTO ENERGY.RAW.EIA860_GENERATOR
FROM (
    SELECT
        TRY_TO_NUMBER($1),
        TRY_TO_NUMBER($3),
        $7,
        $5,
        $6,
        $8,
        $9,
        TRY_TO_NUMBER($16, 10, 2),
        TRY_TO_NUMBER($18, 10, 2),
        TRY_TO_NUMBER($19, 10, 2),
        $24,
        TRY_TO_NUMBER($26),
        TRY_TO_NUMBER($27),
        $34,
        $31
    FROM @ENERGY.RAW.ENERGY_STAGE/eia860_generator.csv
        (FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_CSV')
)
ON_ERROR = 'ABORT_STATEMENT';

SELECT COUNT(*)
FROM ENERGY.RAW.EIA860_GENERATOR;  -- 27919

SELECT *
FROM ENERGY.RAW.EIA860_GENERATOR
LIMIT 10;

------------------------------------------------------------
-- Tabelle 4 EIA923_GENERATION_FUEL (Daten zur Stromerzeugung und zum Brennstoffeinsatz)
------------------------------------------------------------

SELECT
    ORDER_ID,
    COLUMN_NAME,
    TYPE
FROM TABLE(
    INFER_SCHEMA(
        LOCATION => '@ENERGY.RAW.ENERGY_STAGE/eia923_generation_fuel.csv',
        FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_HEADER'
    )
)
ORDER BY ORDER_ID;

/*
Folgende Spalten wollen wir nutzen
0	Plant Id	NUMBER(5, 0)
3	Plant Name	TEXT
6	Plant State	TEXT
8	NERC Region	TEXT
16	Balancing Authority Code	TEXT
13	Reported Prime Mover	TEXT
14	Reported Fuel Type Code	TEXT  gemeldeter Energieträger
15	MER Fuel Type Code	TEXT
79	Netgen January	NUMBER(10, 3)
80	Netgen February	NUMBER(10, 3)
81	Netgen March	NUMBER(10, 3)
82	Netgen April	NUMBER(10, 3)
83	Netgen May	NUMBER(10, 3)
84	Netgen June	NUMBER(10, 3)
85	Netgen July	NUMBER(10, 3)
86	Netgen August	NUMBER(10, 3)
87	Netgen September	NUMBER(10, 3)
88	Netgen October	NUMBER(10, 3)
89	Netgen November	NUMBER(10, 3)
90	Netgen December	NUMBER(10, 3)
96	YEAR	NUMBER(4, 0)
*/

CREATE TABLE IF NOT EXISTS ENERGY.RAW.EIA923_GENERATION_FUEL (
    PLANT_ID NUMBER(5,0),
    PLANT_NAME VARCHAR,
    STATE VARCHAR,
    NERC_REGION VARCHAR,
    BA_CODE VARCHAR,
    PRIME_MOVER VARCHAR,
    REPORTED_FUEL_TYPE VARCHAR,
    MER_FUEL_TYPE VARCHAR,
    PHYSICAL_UNIT VARCHAR,

    NETGEN_JAN NUMBER(12,3),
    NETGEN_FEB NUMBER(12,3),
    NETGEN_MAR NUMBER(12,3),
    NETGEN_APR NUMBER(12,3),
    NETGEN_MAY NUMBER(12,3),
    NETGEN_JUN NUMBER(12,3),
    NETGEN_JUL NUMBER(12,3),
    NETGEN_AUG NUMBER(12,3),
    NETGEN_SEP NUMBER(12,3),
    NETGEN_OCT NUMBER(12,3),
    NETGEN_NOV NUMBER(12,3),
    NETGEN_DEC NUMBER(12,3),

    YEAR NUMBER(4,0)
);



COPY INTO ENERGY.RAW.EIA923_GENERATION_FUEL
FROM (
    SELECT
        $1::NUMBER(5,0),
        $4,
        $7,
        $9,
        $17,
        $14,
        $15,
        $16,
        $19,

        $80::NUMBER(12,3),
        $81::NUMBER(12,3),
        $82::NUMBER(12,3),
        $83::NUMBER(12,3),
        $84::NUMBER(12,3),
        $85::NUMBER(12,3),
        $86::NUMBER(12,3),
        $87::NUMBER(12,3),
        $88::NUMBER(12,3),
        $89::NUMBER(12,3),
        $90::NUMBER(12,3),
        $91::NUMBER(12,3),

        $97::NUMBER(4,0)

    FROM @ENERGY.RAW.ENERGY_STAGE/eia923_generation_fuel_clean.csv
        (FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_CSV')
)
ON_ERROR = 'ABORT_STATEMENT';

SELECT COUNT(*)
FROM ENERGY.RAW.EIA923_GENERATION_FUEL;  --- 18889

SELECT *
FROM ENERGY.RAW.EIA923_GENERATION_FUEL
LIMIT 10;

------------------------------------------------------------
-- Tabelle 5 EIA923_GENERATOR
------------------------------------------------------------

SELECT
    ORDER_ID,
    COLUMN_NAME,
    TYPE
FROM TABLE(
    INFER_SCHEMA(
        LOCATION => '@ENERGY.RAW.ENERGY_STAGE/eia923_generator.csv',
        FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_HEADER'
    )
)
ORDER BY ORDER_ID;

/*
0	Plant Id	NUMBER(5, 0)
2	Plant Name	TEXT
5	Plant State	TEXT
11	Generator Id	TEXT
12	Reported Prime Mover	TEXT
14	Net Generation January	NUMBER(10, 3)
15	Net Generation February	NUMBER(10, 3)
16	Net Generation March	NUMBER(10, 3)
17	Net Generation April	NUMBER(9, 3)
18	Net Generation May	NUMBER(9, 3)
19	Net Generation June	NUMBER(10, 3)
20	Net Generation July	NUMBER(10, 3)
21	Net Generation August	NUMBER(10, 3)
22	Net Generation September	NUMBER(10, 3)
23	Net Generation October	NUMBER(9, 3)
24	Net Generation November	NUMBER(10, 3)
25	Net Generation December	NUMBER(10, 3)
26	Net Generation Year To Date	NUMBER(11, 3)
28	YEAR	NUMBER(4, 0)
*/

CREATE TABLE IF NOT EXISTS ENERGY.RAW.EIA923_GENERATOR (
    PLANT_ID NUMBER(5,0),
    PLANT_NAME VARCHAR,
    STATE VARCHAR,
    GENERATOR_ID VARCHAR,
    PRIME_MOVER VARCHAR,

    NETGEN_JAN NUMBER(12,3),
    NETGEN_FEB NUMBER(12,3),
    NETGEN_MAR NUMBER(12,3),
    NETGEN_APR NUMBER(12,3),
    NETGEN_MAY NUMBER(12,3),
    NETGEN_JUN NUMBER(12,3),
    NETGEN_JUL NUMBER(12,3),
    NETGEN_AUG NUMBER(12,3),
    NETGEN_SEP NUMBER(12,3),
    NETGEN_OCT NUMBER(12,3),
    NETGEN_NOV NUMBER(12,3),
    NETGEN_DEC NUMBER(12,3),

    NETGEN_YTD NUMBER(12,3),
    YEAR NUMBER(4,0)
);

COPY INTO ENERGY.RAW.EIA923_GENERATOR
FROM (
    SELECT
        $1::NUMBER(5,0),
        $3,
        $6,
        $12,
        $13,

        $15::NUMBER(12,3),
        $16::NUMBER(12,3),
        $17::NUMBER(12,3),
        $18::NUMBER(12,3),
        $19::NUMBER(12,3),
        $20::NUMBER(12,3),
        $21::NUMBER(12,3),
        $22::NUMBER(12,3),
        $23::NUMBER(12,3),
        $24::NUMBER(12,3),
        $25::NUMBER(12,3),
        $26::NUMBER(12,3),

        $27::NUMBER(12,3),
        $29::NUMBER(4,0)

    FROM @ENERGY.RAW.ENERGY_STAGE/eia923_generator_clean.csv
        (FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_CSV')
)
ON_ERROR = 'ABORT_STATEMENT';

SELECT COUNT(*)
FROM ENERGY.RAW.EIA923_GENERATOR; -- 3495 Datensätze

------------------------------------------------------------
-- Tabelle 6 EIA923_FUEL_COSTS
------------------------------------------------------------

SELECT
    ORDER_ID,
    COLUMN_NAME,
    TYPE
FROM TABLE(
    INFER_SCHEMA(
        LOCATION => '@ENERGY.RAW.ENERGY_STAGE/eia923_fuel_costs_clean.csv',
        FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_HEADER'
    )
)
ORDER BY ORDER_ID;



CREATE OR REPLACE TABLE EIA923_FUEL_COSTS (
    YEAR NUMBER(4,0),
    MONTH NUMBER(2,0),
    PLANT_ID NUMBER(5,0),
    PLANT_NAME VARCHAR,
    PLANT_STATE VARCHAR,
    PURCHASE_TYPE VARCHAR,
    ENERGY_SOURCE VARCHAR,
    FUEL_GROUP VARCHAR,
    SUPPLIER VARCHAR,
    QUANTITY NUMBER(18,0),
    AVERAGE_HEAT_CONTENT NUMBER(10,3),
    FUEL_COST NUMBER(8,1),
    REGULATED VARCHAR,
    OPERATOR_NAME VARCHAR,
    OPERATOR_ID NUMBER(5,0),
    BALANCING_AUTHORITY_CODE VARCHAR
);

COPY INTO EIA923_FUEL_COSTS
FROM (
    SELECT
        $1::NUMBER(4,0),
        $2::NUMBER(2,0),
        $3::NUMBER(5,0),
        $4,
        $5,
        $6,
        $8,
        $9,
        $15,
        NULLIF($16, '.')::NUMBER(18,0),
        NULLIF($17, '.')::NUMBER(10,3),
        NULLIF($21, '.')::NUMBER(8,1),
        $22,
        $23,
        $24::NUMBER(5,0),
        $32
    FROM @ENERGY.RAW.ENERGY_STAGE/eia923_fuel_costs_clean.csv
)
FILE_FORMAT = (FORMAT_NAME = 'ENERGY.RAW.FF_ENERGY_CSV')
ON_ERROR = 'ABORT_STATEMENT';

SELECT COUNT(*)
FROM EIA923_FUEL_COSTS; -- 36789

SELECT *
FROM EIA923_FUEL_COSTS
LIMIT 10;
------------------------------------------------------------
-- Tabelle 7 EIA861_UTILITY
------------------------------------------------------------

SELECT
    ORDER_ID,
    COLUMN_NAME,
    TYPE
FROM TABLE(
    INFER_SCHEMA(
        LOCATION => '@ENERGY.RAW.ENERGY_STAGE/eia861_utility.csv',
        FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_HEADER'
    )
)
ORDER BY ORDER_ID;

CREATE OR REPLACE TABLE EIA861_UTILITY (
    DATA_YEAR NUMBER(4,0),
    UTILITY_ID NUMBER(5,0),
    UTILITY_NAME VARCHAR,
    STATE VARCHAR,
    OWNERSHIP_TYPE VARCHAR,
    NERC_REGION VARCHAR,
    GENERATION BOOLEAN,
    TRANSMISSION BOOLEAN,
    DISTRIBUTION BOOLEAN,
    WHOLESALE_MARKETING BOOLEAN,
    RETAIL_MARKETING BOOLEAN,
    BUNDLED BOOLEAN
);


COPY INTO EIA861_UTILITY
FROM (
    SELECT
        $1::NUMBER(4,0),
        $2::NUMBER(5,0),
        $3,
        $4,
        $5,
        $6,
        $23::BOOLEAN,
        $24::BOOLEAN,
        $26::BOOLEAN,
        $28::BOOLEAN,
        $29::BOOLEAN,
        $30::BOOLEAN
    FROM @ENERGY.RAW.ENERGY_STAGE/eia861_utility.csv
)
FILE_FORMAT = (FORMAT_NAME = 'ENERGY.RAW.FF_ENERGY_CSV')
ON_ERROR = 'ABORT_STATEMENT';

SELECT COUNT(*)
FROM EIA861_UTILITY;  --1718

SELECT *
FROM EIA861_UTILITY
LIMIT 10;
------------------------------------------------------------
-- Tabelle 8 EIA861_SALES
------------------------------------------------------------
SELECT
    ORDER_ID,
    COLUMN_NAME,
    TYPE
FROM TABLE(
    INFER_SCHEMA(
        LOCATION => '@ENERGY.RAW.ENERGY_STAGE/eia861_sales_clean.csv',
        FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_HEADER'
    )
)
ORDER BY ORDER_ID;


-- ein Abgleich mit der Originaldatei zeigt, dass beim Import ein paar Informationen verloren gegangen sind, daher wird es bei der Tabellenerstellung angepasst


CREATE OR REPLACE TABLE EIA861_SALES (
    DATA_YEAR NUMBER(4,0),
    UTILITY_ID NUMBER(6,1),
    UTILITY_NAME VARCHAR,
    PART VARCHAR,
    SERVICE_TYPE VARCHAR,
    DATA_TYPE VARCHAR,
    STATE VARCHAR,
    OWNERSHIP VARCHAR,
    BA_CODE VARCHAR,

    RESIDENTIAL_REVENUE NUMBER(12,1),
    RESIDENTIAL_SALES_MWH NUMBER(12,0),
    RESIDENTIAL_CUSTOMERS NUMBER(12,0),

    COMMERCIAL_REVENUE NUMBER(12,1),
    COMMERCIAL_SALES_MWH NUMBER(12,0),
    COMMERCIAL_CUSTOMERS NUMBER(12,0),

    INDUSTRIAL_REVENUE NUMBER(12,1),
    INDUSTRIAL_SALES_MWH NUMBER(12,0),
    INDUSTRIAL_CUSTOMERS NUMBER(12,0),

    TRANSPORTATION_REVENUE NUMBER(12,1),
    TRANSPORTATION_SALES_MWH NUMBER(12,0),
    TRANSPORTATION_CUSTOMERS NUMBER(12,0),

    TOTAL_REVENUE NUMBER(12,1),
    TOTAL_SALES_MWH NUMBER(12,0),
    TOTAL_CUSTOMERS NUMBER(12,0)
);

COPY INTO EIA861_SALES
FROM (
    SELECT
        $1::NUMBER(4,0),
        $2::NUMBER(6,1),
        $3,
        $4,
        $5,
        $6,
        $7,
        $8,
        $9,

        NULLIF($10, '.')::NUMBER(12,1),
        NULLIF($11, '.')::NUMBER(12,0),
        NULLIF($12, '.')::NUMBER(12,0),

        NULLIF($13, '.')::NUMBER(12,1),
        NULLIF($14, '.')::NUMBER(12,0),
        NULLIF($15, '.')::NUMBER(12,0),

        NULLIF($16, '.')::NUMBER(12,1),
        NULLIF($17, '.')::NUMBER(12,0),
        NULLIF($18, '.')::NUMBER(12,0),

        NULLIF($19, '.')::NUMBER(12,1),
        NULLIF($20, '.')::NUMBER(12,0),
        NULLIF($21, '.')::NUMBER(12,0),

        NULLIF($22, '.')::NUMBER(12,1),
        NULLIF($23, '.')::NUMBER(12,0),
        NULLIF($24, '.')::NUMBER(12,0)

    FROM @ENERGY.RAW.ENERGY_STAGE/eia861_sales_clean.csv
)
FILE_FORMAT = (FORMAT_NAME = 'ENERGY.RAW.FF_ENERGY_CSV')
ON_ERROR = 'ABORT_STATEMENT';

SELECT COUNT(*)
FROM EIA861_SALES;


------------------------------------------------------------
-- Tabelle 9 EIA861_AVERAGE_BILL
------------------------------------------------------------

SELECT
    ORDER_ID,
    COLUMN_NAME,
    TYPE
FROM TABLE(
    INFER_SCHEMA(
        LOCATION => '@ENERGY.RAW.ENERGY_STAGE/eia861_average_bill.csv',
        FILE_FORMAT => 'ENERGY.RAW.FF_ENERGY_HEADER'
    )
)
ORDER BY ORDER_ID;

CREATE OR REPLACE TABLE EIA861_AVERAGE_BILL (
    STATE VARCHAR,
    NUMBER_OF_CUSTOMERS NUMBER(9,0),
    AVG_MONTHLY_CONSUMPTION_KWH NUMBER(9,5),
    AVG_PRICE_CENTS_KWH NUMBER(8,6),
    AVG_MONTHLY_BILL_USD NUMBER(9,6)
);

COPY INTO EIA861_AVERAGE_BILL
FROM (
    SELECT
        $1,
        $2::NUMBER(9,0),
        $3::NUMBER(9,5),
        $4::NUMBER(8,6),
        $5::NUMBER(9,6)
    FROM @ENERGY.RAW.ENERGY_STAGE/eia861_average_bill.csv
)
FILE_FORMAT = (FORMAT_NAME = 'ENERGY.RAW.FF_ENERGY_CSV')
ON_ERROR = 'ABORT_STATEMENT';

SELECT COUNT(*)
FROM EIA861_AVERAGE_BILL;

SELECT *
FROM EIA861_AVERAGE_BILL
LIMIT 10;