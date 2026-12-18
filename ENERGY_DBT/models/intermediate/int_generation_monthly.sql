SELECT
    PLANT_ID,
    NUCLEAR_UNIT_ID,
    PLANT_NAME,
    STATE,
    YEAR,
    PRIME_MOVER,
    REPORTED_FUEL_TYPE,
    MER_FUEL_TYPE,

    CASE MONTH
        WHEN 'NETGEN_JAN' THEN 1
        WHEN 'NETGEN_FEB' THEN 2
        WHEN 'NETGEN_MAR' THEN 3
        WHEN 'NETGEN_APR' THEN 4
        WHEN 'NETGEN_MAY' THEN 5
        WHEN 'NETGEN_JUN' THEN 6
        WHEN 'NETGEN_JUL' THEN 7
        WHEN 'NETGEN_AUG' THEN 8
        WHEN 'NETGEN_SEP' THEN 9
        WHEN 'NETGEN_OCT' THEN 10
        WHEN 'NETGEN_NOV' THEN 11
        WHEN 'NETGEN_DEC' THEN 12
    END AS MONTH,

    GENERATION_MWH

FROM {{ ref('stg_eia923_generation_fuel') }}

UNPIVOT (
    GENERATION_MWH
    FOR MONTH IN (
        NETGEN_JAN,
        NETGEN_FEB,
        NETGEN_MAR,
        NETGEN_APR,
        NETGEN_MAY,
        NETGEN_JUN,
        NETGEN_JUL,
        NETGEN_AUG,
        NETGEN_SEP,
        NETGEN_OCT,
        NETGEN_NOV,
        NETGEN_DEC
    )
)

-- aus den Spalten einzelne Zeilen machen, um später besser analysieren zu können