# Use PHP 8.2 with Apache
FROM php:8.2-apache

# Install system dependencies
RUN apt-get update && apt-get install -y \
    git \
    curl \
    libpng-dev \
    libonig-dev \
    libxml2-dev \
    zip \
    unzip \
    libzip-dev \
    && docker-php-ext-install pdo_mysql mbstring exif pcntl bcmath gd zip

# Enable Apache mod_rewrite
RUN a2enmod rewrite

# Set working directory
WORKDIR /var/www/html

# Install Composer
COPY --from=composer:latest /usr/bin/composer /usr/bin/composer

# Copy composer files first
COPY composer.json composer.lock ./

# Create vendor directory and autoloader
RUN mkdir -p /var/www/html/vendor/composer && \
    echo '<?php' > /var/www/html/vendor/autoload.php && \
    echo '// Autoloader for Workopia PHP' >> /var/www/html/vendor/autoload.php && \
    echo 'spl_autoload_register(function ($class) {' >> /var/www/html/vendor/autoload.php && \
    echo '    $prefix = "Framework\\\\";' >> /var/www/html/vendor/autoload.php && \
    echo '    $base_dir = __DIR__ . "/../Framework/";' >> /var/www/html/vendor/autoload.php && \
    echo '    $len = strlen($prefix);' >> /var/www/html/vendor/autoload.php && \
    echo '    if (strncmp($prefix, $class, $len) !== 0) return;' >> /var/www/html/vendor/autoload.php && \
    echo '    $relative_class = substr($class, $len);' >> /var/www/html/vendor/autoload.php && \
    echo '    $file = $base_dir . str_replace("\\\\", "/", $relative_class) . ".php";' >> /var/www/html/vendor/autoload.php && \
    echo '    if (file_exists($file)) require $file;' >> /var/www/html/vendor/autoload.php && \
    echo '});' >> /var/www/html/vendor/autoload.php && \
    echo 'spl_autoload_register(function ($class) {' >> /var/www/html/vendor/autoload.php && \
    echo '    $prefix = "App\\\\";' >> /var/www/html/vendor/autoload.php && \
    echo '    $base_dir = __DIR__ . "/../App/";' >> /var/www/html/vendor/autoload.php && \
    echo '    $len = strlen($prefix);' >> /var/www/html/vendor/autoload.php && \
    echo '    if (strncmp($prefix, $class, $len) !== 0) return;' >> /var/www/html/vendor/autoload.php && \
    echo '    $relative_class = substr($class, $len);' >> /var/www/html/vendor/autoload.php && \
    echo '    $file = $base_dir . str_replace("\\\\", "/", $relative_class) . ".php";' >> /var/www/html/vendor/autoload.php && \
    echo '    if (file_exists($file)) require $file;' >> /var/www/html/vendor/autoload.php && \
    echo '});' >> /var/www/html/vendor/autoload.php

# Create init script to ensure vendor directory exists
RUN echo '#!/bin/bash' > /usr/local/bin/init-vendor.sh && \
    echo 'mkdir -p /var/www/html/vendor/composer' >> /usr/local/bin/init-vendor.sh && \
    echo 'if [ ! -f /var/www/html/vendor/autoload.php ]; then' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "<?php" > /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "// Autoloader for Workopia PHP" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "spl_autoload_register(function (\\$class) {" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    \\$prefix = \\"Framework\\\\\\\\\\";" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    \\$base_dir = __DIR__ . \\"/../Framework/\\";" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    \\$len = strlen(\\$prefix);" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    if (strncmp(\\$prefix, \\$class, \\$len) !== 0) return;" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    \\$relative_class = substr(\\$class, \\$len);" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    \\$file = \\$base_dir . str_replace(\\"\\\\\\\\\\", \\"/\\", \\$relative_class) . \\".php\\";" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    if (file_exists(\\$file)) require \\$file;" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "});" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "spl_autoload_register(function (\\$class) {" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    \\$prefix = \\"App\\\\\\\\\\";" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    \\$base_dir = __DIR__ . \\"/../App/\\";" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    \\$len = strlen(\\$prefix);" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    if (strncmp(\\$prefix, \\$class, \\$len) !== 0) return;" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    \\$relative_class = substr(\\$class, \\$len);" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    \\$file = \\$base_dir . str_replace(\\"\\\\\\\\\\", \\"/\\", \\$relative_class) . \\".php\\";" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "    if (file_exists(\\$file)) require \\$file;" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo '  echo "});" >> /var/www/html/vendor/autoload.php' >> /usr/local/bin/init-vendor.sh && \
    echo 'fi' >> /usr/local/bin/init-vendor.sh && \
    chmod +x /usr/local/bin/init-vendor.sh

# Copy application code
COPY . .

# Ensure vendor directory exists and has correct permissions
RUN mkdir -p vendor && chown -R www-data:www-data /var/www/html \
    && chmod -R 755 /var/www/html

# Configure Apache
RUN echo '<VirtualHost *:80>\n\
    DocumentRoot /var/www/html/public\n\
    <Directory /var/www/html/public>\n\
        AllowOverride All\n\
        Require all granted\n\
    </Directory>\n\
</VirtualHost>' > /etc/apache2/sites-available/000-default.conf

# Expose port 80
EXPOSE 80

# Start Apache with vendor initialization
CMD ["/bin/bash", "-c", "/usr/local/bin/init-vendor.sh && apache2-foreground"]
