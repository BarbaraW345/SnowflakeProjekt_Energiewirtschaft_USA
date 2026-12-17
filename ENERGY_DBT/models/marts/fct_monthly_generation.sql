SELECT
    g.PLANT_ID,
    g.NUCLEAR_UNIT_ID,
    g.YEAR,
    g.MONTH,
    g.PRIME_MOVER,
    g.REPORTED_FUEL_TYPE,
    g.MER_FUEL_TYPE,
    g.GENERATION_MWH

FROM {{ ref('int_generation_monthly') }} g

INNER JOIN {{ ref('dim_plant') }} p
    ON g.PLANT_ID = p.PLANT_ID   ----- es werden nur Datensätze übernommen, für die es ein passendes Kraftwerk in dim_plant gibt

WHERE g.PLANT_ID <> 99999

-- die Plant ID muss ausgeschlossen werden, es handelt sich hier um aggregierte Werte,
-- die das Bild verfälschen würden

-- auch Anlagen, die in 2025 nichts produziert haben, werden hier ausgeschlossen

-- Eine Zeile beschreibt die Stromerzeugung eines Kraftwerks für einen bestimmten Monat, eine Antriebstechnologie
-- und eine Brennstoffkombination – gegebenenfalls zusätzlich unterschieden nach Kernkraftwerkseinheit.