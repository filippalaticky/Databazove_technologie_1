-- hodnotenie musí byť v intervale 1 – 5 (vráti riadky, ktoré pravidlo porušujú)
SELECT rating_id, rating
FROM {{ ref('fact_rating') }}
WHERE rating < 1 OR rating > 5
