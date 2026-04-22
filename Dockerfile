FROM postgres:15-alpine

# Copiar todos los scripts de inicialización al entrypoint de PostgreSQL.
# Se ejecutarán automáticamente en orden alfabético al arrancar el contenedor.
COPY init-scripts/ /docker-entrypoint-initdb.d/

# Puerto estándar de PostgreSQL
EXPOSE 5432
