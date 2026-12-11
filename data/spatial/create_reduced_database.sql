-- Execute against the postgres maintenance database, outside a transaction.
-- Fresh local PostgreSQL 18 reduced demo only. Never drop an existing database.
\set ON_ERROR_STOP on
DO $preflight$
BEGIN
    IF current_database() <> 'postgres' OR inet_server_port() IS DISTINCT FROM 5432 THEN
        RAISE EXCEPTION 'Connect to postgres maintenance database on port 5432';
    END IF;
    IF current_setting('server_version_num')::integer / 10000 <> 18 THEN
        RAISE EXCEPTION 'PostgreSQL 18 required';
    END IF;
    IF EXISTS (SELECT 1 FROM pg_database WHERE datname = 'Final_Location_Analysis') THEN
        RAISE EXCEPTION 'Final_Location_Analysis already exists; refusing to overwrite';
    END IF;
END;
$preflight$;
CREATE DATABASE "Final_Location_Analysis" WITH TEMPLATE template0 ENCODING 'UTF8';
