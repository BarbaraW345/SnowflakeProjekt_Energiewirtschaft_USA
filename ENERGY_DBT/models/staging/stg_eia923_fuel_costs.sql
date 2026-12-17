SELECT
    YEAR,
    MONTH,
    PLANT_ID,
    PLANT_STATE,
    PURCHASE_TYPE,
    ENERGY_SOURCE,
    FUEL_GROUP,
    QUANTITY,
    AVERAGE_HEAT_CONTENT,
    FUEL_COST,
    REGULATED

FROM {{ source('energy_raw', 'eia923_fuel_costs') }}
