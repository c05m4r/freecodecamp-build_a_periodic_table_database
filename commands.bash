===

psql --username=freecodecamp --dbname=periodic_table -c "\dt"

             List of relations
 Schema |    Name    | Type  |    Owner     
--------+------------+-------+--------------
 public | elements   | table | freecodecamp
 public | properties | table | freecodecamp
(2 rows)

===

psql --username=freecodecamp --dbname=periodic_table

===

\d+ elements
                                           Table "public.properties"
    Column     |         Type          | Collation | Nullable | Default | Storage  | Stats target | Description 
---------------+-----------------------+-----------+----------+---------+----------+--------------+-------------
 atomic_number | integer               |           | not null |         | plain    |              | 
 type          | character varying(30) |           |          |         | extended |              | 
 weight        | numeric(9,6)          |           | not null |         | main     |              | 
 melting_point | numeric               |           |          |         | main     |              | 
 boiling_point | numeric               |           |          |         | main     |              | 
Indexes:
    "properties_pkey" PRIMARY KEY, btree (atomic_number)
    "properties_atomic_number_key" UNIQUE CONSTRAINT, btree (atomic_number)
Access method: heap

===

\d+ properties

                                           Table "public.properties"
    Column     |         Type          | Collation | Nullable | Default | Storage  | Stats target | Description 
---------------+-----------------------+-----------+----------+---------+----------+--------------+-------------
 atomic_number | integer               |           | not null |         | plain    |              | 
 type          | character varying(30) |           |          |         | extended |              | 
 weight        | numeric(9,6)          |           | not null |         | main     |              | 
 melting_point | numeric               |           |          |         | main     |              | 
 boiling_point | numeric               |           |          |         | main     |              | 
Indexes:
    "properties_pkey" PRIMARY KEY, btree (atomic_number)
    "properties_atomic_number_key" UNIQUE CONSTRAINT, btree (atomic_number)
Access method: heap

===

SELECT * FROM elements;
SELECT * FROM properties;

===

ALTER TABLE properties
  RENAME COLUMN weight TO atomic_mass;

ALTER TABLE properties
  RENAME COLUMN melting_point TO melting_point_celsius;

ALTER TABLE properties
  RENAME COLUMN boiling_point TO boiling_point_celsius;

ALTER TABLE properties
  ALTER COLUMN melting_point_celsius SET NOT NULL,
  ALTER COLUMN boiling_point_celsius SET NOT NULL;

ALTER TABLE elements
  ADD CONSTRAINT elements_symbol_key UNIQUE (symbol),
  ADD CONSTRAINT elements_name_key UNIQUE (name);

ALTER TABLE elements
  ALTER COLUMN symbol SET NOT NULL,
  ALTER COLUMN name SET NOT NULL;

ALTER TABLE properties
  ADD CONSTRAINT properties_atomic_number_fkey
    FOREIGN KEY (atomic_number) REFERENCES elements(atomic_number);

CREATE TABLE types (
  type_id SERIAL PRIMARY KEY,
  type VARCHAR(30) NOT NULL
);

INSERT INTO types(type)
SELECT DISTINCT type FROM properties ORDER BY type;

===

ALTER TABLE properties
  ADD COLUMN type_id INT;

UPDATE properties p
SET type_id = (
  SELECT t.type_id FROM types t WHERE t.type = p.type
);

ALTER TABLE properties
  ALTER COLUMN type_id SET NOT NULL;

ALTER TABLE properties
  ADD CONSTRAINT properties_type_id_fkey
    FOREIGN KEY (type_id) REFERENCES types(type_id);

===

UPDATE elements
SET symbol = upper(left(symbol, 1)) || substring(symbol FROM 2);

ALTER TABLE properties ALTER COLUMN atomic_mass SET DATA TYPE DECIMAL(9,0);
ALTER TABLE properties ALTER COLUMN atomic_mass SET DATA TYPE DECIMAL;

===

INSERT INTO elements(atomic_number, symbol, name)
VALUES (9, 'F', 'Fluorine');

WITH nonmetal AS (
  SELECT type_id FROM types WHERE type = 'nonmetal'
)
INSERT INTO properties(atomic_number, atomic_mass, melting_point_celsius, boiling_point_celsius, type_id)
VALUES (
  9,
  18.998,
  -220,
  -188.1,
  (SELECT type_id FROM nonmetal)
);

===

INSERT INTO elements(atomic_number, symbol, name)
VALUES (10, 'Ne', 'Neon');

WITH nonmetal AS (
  SELECT type_id FROM types WHERE type = 'nonmetal'
)
INSERT INTO properties(atomic_number, atomic_mass, melting_point_celsius, boiling_point_celsius, type_id)
VALUES (
  10,
  20.18,
  -248.6,
  -246.1,
  (SELECT type_id FROM nonmetal)
);

===

ALTER TABLE properties
  ALTER COLUMN atomic_mass TYPE NUMERIC;

UPDATE properties AS p
SET atomic_mass = v.atomic_mass
FROM (VALUES
  (1, 1.008),
  (2, 4.0026),
  (3, 6.94),
  (4, 9.0122),
  (5, 10.81),
  (6, 12.011),
  (7, 14.007),
  (8, 15.999),
  (9, 18.998),
  (10, 20.18)
) AS v(atomic_number, atomic_mass)
WHERE p.atomic_number = v.atomic_number;

===

ALTER TABLE properties
  DROP COLUMN type;

DELETE FROM properties WHERE atomic_number = 1000;
DELETE FROM elements WHERE atomic_number = 1000;

===

mkdir -p ./periodic_table
git init
touch README.md
git add .
git commit -m "Initial commit"
git add atomic_mass.txt
git commit -m "feat: added atomic_mass.txt"
chmod +x element.sh
git add element.sh 
git commit -m "feat: added element.sh"
pg_dump -cC --inserts -U freecodecamp periodic_table > periodic_table.sql
git add periodic_table.sql
git commit -m "feat: added periodic_table.sql"
git add commands.bash
git commit -m "feat: added commands.bash"
git checkout -b main
git branch -d master

===

psql -U postgres < periodic_table.sql

===
