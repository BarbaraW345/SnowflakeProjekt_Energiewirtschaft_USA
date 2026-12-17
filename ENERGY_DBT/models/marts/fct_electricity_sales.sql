SELECT
    DATA_YEAR,
    UTILITY_ID,
    UTILITY_NAME,
    STATE,
    PART,
    SERVICE_TYPE,
    DATA_TYPE,
    CUSTOMER_CLASS,
    REVENUE,
    SALES_MWH,
    CUSTOMERS
FROM {{ ref('int_electricity_sales_long') }}