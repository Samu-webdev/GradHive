#!/bin/sh
set -e

export VIEW_COMPILED_PATH="${VIEW_COMPILED_PATH:-/tmp/views}"

mkdir -p "$VIEW_COMPILED_PATH" \
         storage/framework/cache/data \
         storage/framework/sessions \
         storage/framework/views \
         storage/logs \
         bootstrap/cache
chmod -R 775 storage bootstrap/cache "$VIEW_COMPILED_PATH"

php artisan config:clear
php artisan route:clear
php artisan migrate --force

echo "=== DIAG ==="
echo "RUN_SEED=${RUN_SEED:-NON DEFINI}"
echo "DEMO_PASSWORD defini: $([ -n "$DEMO_PASSWORD" ] && echo oui || echo NON)"
php artisan config:show gradhive || true
php artisan db:show --counts || true
echo "=== FIN DIAG ==="

if [ "$RUN_SEED" = "true" ]; then
  php artisan db:seed --force -vvv
fi

php artisan config:cache
php artisan route:cache

exec php artisan serve --host=0.0.0.0 --port="${PORT:-10000}"