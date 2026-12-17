SELECT
    PLANT_ID,
    UTILITY_ID,
    PLANT_NAME,
    STATE,
    CITY,
    COUNTY,
    LATITUDE,
    LONGITUDE,
    NERC_REGION,
    IS_ENERGY_STORAGE

FROM {{ source('energy_raw', 'eia860_plant') }}
