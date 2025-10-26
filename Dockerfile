# ./Dockerfile
FROM webkul/bagisto:2.2.9

# Cần git + unzip để composer hoạt động
RUN apt-get update && apt-get install -y git unzip && rm -rf /var/lib/apt/lists/*

# Cài composer
RUN php -r "copy('https://getcomposer.org/installer','composer-setup.php');" \
 && php composer-setup.php --install-dir=/usr/local/bin --filename=composer \
 && rm composer-setup.php

WORKDIR /var/www/html

# Bật cài alpha/dev cho Bagisto Visual (yêu cầu minimum-stability=dev, prefer-stable=true)
RUN composer config minimum-stability dev \
 && composer config prefer-stable true

# Script khởi động: cài Visual + theme lần đầu, lần sau bỏ qua (idempotent)
COPY docker/run-bagisto.sh /usr/local/bin/run-bagisto
RUN chmod +x /usr/local/bin/run-bagisto

