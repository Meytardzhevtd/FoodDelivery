\set ON_ERROR_STOP on
BEGIN;
\ir 01_schema.sql
\ir data.sql
\ir functions/1.sql
\ir functions/2.sql
\ir views/1.sql
\ir views/2.sql
\ir views/3.sql
COMMIT;

