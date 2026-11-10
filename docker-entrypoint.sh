#!/bin/sh
# Arranque en el servidor: la primera vez crea la base de datos y después inicia el sistema
set -e

DIR=$(cd "$(dirname "$0")" && pwd)
DB_HOST=${DB_HOST:-localhost}
DB_PORT=${DB_PORT:-3306}
DB_USER=${DB_USER:-root}
DB_NAME=${DB_NAME:-transporte_db}

# La contraseña va en un archivo temporal para no escribirla en el comando
CNF=$(mktemp)
chmod 600 "$CNF"
printf '[client]\nhost=%s\nport=%s\nuser=%s\npassword=%s\n' "$DB_HOST" "$DB_PORT" "$DB_USER" "${DB_PASSWORD:-}" > "$CNF"

echo "Esperando la base de datos en $DB_HOST:$DB_PORT ..."
i=0
until mysql --defaults-extra-file="$CNF" -e "SELECT 1" >/dev/null 2>&1; do
  i=$((i + 1))
  if [ "$i" -ge 30 ]; then
    echo "No se pudo conectar a MySQL. Revise las variables DB_HOST, DB_PORT, DB_USER y DB_PASSWORD."
    exit 1
  fi
  sleep 2
done

if mysql --defaults-extra-file="$CNF" -e "SELECT 1 FROM $DB_NAME.usuario LIMIT 1" >/dev/null 2>&1; then
  echo "La base de datos ya existe, no se toca."
else
  echo "Creando la base de datos por primera vez ..."
  mysql --defaults-extra-file="$CNF" --init-command="SET time_zone='-05:00'" < "$DIR/transporte_db.sql"
  echo "Base de datos lista."
fi
rm -f "$CNF"

exec java -Duser.timezone=America/Panama -jar "$DIR/transporte-publico.jar"
