===

# Dump

pg_dump -cC --inserts -U freecodecamp periodic_table > periodic_table.sql

===

# Restore

psql -U postgres < periodic_table.sql

===
