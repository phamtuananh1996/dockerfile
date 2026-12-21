FROM php:8.4.29-fpm-alpine

RUN mkdir -p /var/www/html

WORKDIR /var/www/html

COPY --from=composer:latest /usr/bin/composer /usr/local/bin/composer

RUN sed -i "s/user = www-data/user = root/g" /usr/local/etc/php-fpm.d/www.conf
RUN sed -i "s/group = www-data/group = root/g" /usr/local/etc/php-fpm.d/www.conf
RUN echo "php_admin_flag[log_errors] = on" >> /usr/local/etc/php-fpm.d/www.conf
# Set the PHP upload limits in php.ini
COPY ./php/upload.ini /usr/local/etc/php/conf.d/

RUN apk add libxml2-dev libpng-dev libzip-dev libwebp-dev freetype-dev libjpeg-turbo-dev icu-dev icu-data-full

RUN apk add --no-cache mariadb-client zip

RUN docker-php-ext-configure gd --with-jpeg --with-webp --with-freetype && docker-php-ext-install gd pdo pdo_mysql soap bcmath zip intl

RUN apk add --no-cache $PHPIZE_DEPS curl \
    && pecl install redis \
    && docker-php-ext-enable redis
    
USER root

CMD ["php-fpm", "-y", "/usr/local/etc/php-fpm.conf", "-R"]
