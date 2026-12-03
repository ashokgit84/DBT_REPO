{{
    config(
        materialized='incremental',
        unique_key='CUSTOMER_ID',
        incremental_strategy='merge'
    )
}}

SELECT

    CUSTOMER_ID,

    CONCAT(
        FIRST_NAME,
        '-',
        LAST_NAME
    ) AS FULL_NAME,

    CURRENT_TIMESTAMP() AS LOAD_TS,

    CURRENT_USER() AS LOAD_USER,

    UPDATED_TS

FROM {{ ref('stg_customer') }}

{% if is_incremental() %}

WHERE UPDATED_TS >= (
    SELECT COALESCE(
        MAX(UPDATED_TS),
        '1900-01-01'::TIMESTAMP_NTZ
    )
    FROM {{ this }}
)

{% endif %}


