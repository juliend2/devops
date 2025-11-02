#!/bin/bash
apt-get update
apt-get install -y apache2 php php-mysqli git

# Clone your PHP website here
cd /var/www/html
rm -rf *
git clone https://github.com/Azure-Samples/php-docs-hello-world.git .
chown -R www-data:www-data /var/www/html

systemctl enable apache2
systemctl restart apache2

