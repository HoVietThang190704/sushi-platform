#!/bin/sh
# =============================================================================
# Sushi Platform - Production PostgreSQL Schemas and Roles Initialization
# Runs automatically on first container startup when postgres_data is empty.
# =============================================================================
set -eu

IDENTITY_PASS="${IDENTITY_DB_PASSWORD:-$POSTGRES_PASSWORD}"
CATALOG_PASS="${CATALOG_DB_PASSWORD:-$POSTGRES_PASSWORD}"
ORDERING_PASS="${ORDERING_DB_PASSWORD:-$POSTGRES_PASSWORD}"
INVENTORY_PASS="${INVENTORY_DB_PASSWORD:-$POSTGRES_PASSWORD}"
PURCHASING_PASS="${PURCHASING_DB_PASSWORD:-$POSTGRES_PASSWORD}"
FINANCE_PASS="${FINANCE_DB_PASSWORD:-$POSTGRES_PASSWORD}"

psql -v ON_ERROR_STOP=1 \
  --username "$POSTGRES_USER" \
  --dbname "$POSTGRES_DB" \
  -v identity_pass="$IDENTITY_PASS" \
  -v catalog_pass="$CATALOG_PASS" \
  -v ordering_pass="$ORDERING_PASS" \
  -v inventory_pass="$INVENTORY_PASS" \
  -v purchasing_pass="$PURCHASING_PASS" \
  -v finance_pass="$FINANCE_PASS" <<'EOSQL'

CREATE EXTENSION IF NOT EXISTS "pgcrypto";

-- 1. Create service schemas
CREATE SCHEMA IF NOT EXISTS identity;
CREATE SCHEMA IF NOT EXISTS catalog;
CREATE SCHEMA IF NOT EXISTS ordering;
CREATE SCHEMA IF NOT EXISTS inventory;
CREATE SCHEMA IF NOT EXISTS purchasing;
CREATE SCHEMA IF NOT EXISTS finance;

-- 2. Create or update service roles safely using psql variables
SELECT format(
  'DO $do$ BEGIN IF NOT EXISTS (SELECT FROM pg_catalog.pg_roles WHERE rolname = %L) THEN CREATE ROLE %I WITH LOGIN PASSWORD %L; ELSE ALTER ROLE %I WITH LOGIN PASSWORD %L; END IF; END $do$;',
  role_name, role_name, role_pass, role_name, role_pass
)
FROM (VALUES
  ('identity_app',   :'identity_pass'),
  ('catalog_app',    :'catalog_pass'),
  ('ordering_app',   :'ordering_pass'),
  ('inventory_app',  :'inventory_pass'),
  ('purchasing_app', :'purchasing_pass'),
  ('finance_app',    :'finance_pass')
) AS roles(role_name, role_pass)
\gexec

-- 3. Grant schema permissions
GRANT ALL ON SCHEMA identity TO identity_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA identity GRANT ALL ON TABLES TO identity_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA identity GRANT ALL ON SEQUENCES TO identity_app;

GRANT ALL ON SCHEMA catalog TO catalog_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA catalog GRANT ALL ON TABLES TO catalog_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA catalog GRANT ALL ON SEQUENCES TO catalog_app;

GRANT ALL ON SCHEMA ordering TO ordering_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA ordering GRANT ALL ON TABLES TO ordering_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA ordering GRANT ALL ON SEQUENCES TO ordering_app;

GRANT ALL ON SCHEMA inventory TO inventory_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA inventory GRANT ALL ON TABLES TO inventory_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA inventory GRANT ALL ON SEQUENCES TO inventory_app;

GRANT ALL ON SCHEMA purchasing TO purchasing_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA purchasing GRANT ALL ON TABLES TO purchasing_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA purchasing GRANT ALL ON SEQUENCES TO purchasing_app;

GRANT ALL ON SCHEMA finance TO finance_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA finance GRANT ALL ON TABLES TO finance_app;
ALTER DEFAULT PRIVILEGES IN SCHEMA finance GRANT ALL ON SEQUENCES TO finance_app;

EOSQL
