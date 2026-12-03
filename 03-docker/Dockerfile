FROM php:8.4-apache
RUN docker-php-ext-install pdo_mysql \
 && a2enmod headers \
 && echo "ServerTokens Prod\nServerSignature Off" > /etc/apache2/conf-enabled/zz-hardening.conf \
 && echo "expose_php = Off" > /usr/local/etc/php/conf.d/zz-hardening.ini
COPY app/ /var/www/html/
RUN chown -R root:www-data /var/www/html && chmod -R 640 /var/www/html/*.php
