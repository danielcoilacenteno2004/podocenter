#!/bin/sh
# Primer arranque del contenedor de desarrollo: crea el rol de la aplicación
# sin superusuario ni BYPASSRLS, como el pipeline (.github/workflows/ci.yml)
# y la producción (docs/DESPLIEGUE.md). Un superusuario se salta siempre las
# políticas de seguridad por fila, y con él las pruebas de aislamiento entre
# centros fallan o, peor, pasan sin probar nada.
# CREATEDB hace falta para que pytest cree su base de pruebas.
set -eu
psql -v ON_ERROR_STOP=1 --username "$POSTGRES_USER" --dbname postgres \
     -v clave="$PODO_PASSWORD" <<'SQL'
CREATE ROLE podo LOGIN PASSWORD :'clave' CREATEDB NOSUPERUSER NOBYPASSRLS;
CREATE DATABASE podocenter OWNER podo;
SQL
