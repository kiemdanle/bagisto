#!/usr/bin/env bash
set -euo pipefail

cd /var/www/html

# Bảo đảm storage & cache writable
chown -R www-data:www-data storage bootstrap/cache || true

FLAG="storage/installed_visual.flag"

if [ ! -f "$FLAG" ]; then
  echo "[init] Installing Bagisto Visual + theme (first run)..."
  # Cài gói Visual (editor) + 1 theme mẫu (chọn 1 trong 2: visual-debut hoặc visual-velocity)
  composer require bagistoplus/visual -W || { echo "Composer install visual failed"; exit 1; }

  # Theme mẫu Debut (nhẹ, chuẩn): 
  composer require bagistoplus/visual-debut -W || true
  php artisan vendor:publish --tag="visual-assets" || true
  php artisan vendor:publish --tag="visual-debut-assets" || true

  # (Tuỳ chọn) dùng theme Velocity bản tương thích Visual:
  # composer require bagistoplus/visual-velocity -W || true
  # php artisan vendor:publish --tag="visual-velocity-assets" || true

  # Optimize lần đầu
  php artisan optimize || true

  # Đặt cờ
  touch "$FLAG"
  echo "[init] Visual installed."
else
  echo "[init] Visual already installed, skipping."
fi

# Chạy tiến trình mặc định (apache + supervisord của image gốc)
exec /usr/bin/supervisord -c /etc/supervisor/supervisord.conf

