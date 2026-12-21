FROM php:8.2.37-fpm-alpine

RUN mkdir -p /var/www/html

WORKDIR /var/www/html

COPY --from=composer:latest /usr/bin/composer /usr/local/bin/composer

RUN sed -i "s/user = www-data/user = root/g" /usr/local/etc/php-fpm.d/www.conf
RUN sed -i "s/group = www-data/group = root/g" /usr/local/etc/php-fpm.d/www.conf
RUN echo "php_admin_flag[log_errors] = on" >> /usr/local/etc/php-fpm.d/www.conf

RUN apk add libxml2-dev libzip-dev

RUN docker-php-ext-install pdo pdo_mysql soap zip

RUN apk update && apk add --no-cache supervisor mariadb-client

RUN mkdir -p "/etc/supervisor/logs"

COPY ./supervisord/supervisord.conf /etc/supervisor/supervisord.conf

RUN apk add --no-cache $PHPIZE_DEPS \
    && pecl install redis \
    && docker-php-ext-enable redis
    
USER root

CMD ["/usr/bin/supervisord", "-n", "-c",  "/etc/supervisor/supervisord.conf"]
