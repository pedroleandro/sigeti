FROM php:8.2-apache

# Instala extensões PHP necessárias
RUN apt-get update && apt-get install -y \
    libpng-dev \
    libjpeg-dev \
    libzip-dev \
    unzip \
    git \
    && docker-php-ext-install pdo pdo_mysql zip gd \
    && apt-get clean \
    && rm -rf /var/lib/apt/lists/*

# Composer copiado da imagem oficial
COPY --from=composer:2 /usr/bin/composer /usr/bin/composer

# Habilita mod_rewrite do Apache (necessário para o .htaccess funcionar)
RUN a2enmod rewrite

# Configura o Apache para permitir .htaccess na pasta do projeto
RUN echo '<Directory /var/www/html/sigeti>\n\
    AllowOverride All\n\
    Require all granted\n\
</Directory>' > /etc/apache2/conf-available/sigeti.conf \
    && a2enconf sigeti

# Aponta o DocumentRoot para a pasta do projeto
RUN sed -i 's|DocumentRoot /var/www/html|DocumentRoot /var/www/html/sigeti|' /etc/apache2/sites-available/000-default.conf

WORKDIR /var/www/html/sigeti

# Copia os arquivos do projeto
COPY . .

# Instala as dependências PHP (se a pasta vendor não existir)
RUN if [ ! -d "vendor" ]; then composer install --no-interaction --optimize-autoloader; fi

# Permissões para o Apache
RUN chown -R www-data:www-data /var/www/html/sigeti \
    && chmod -R 755 /var/www/html/sigeti

EXPOSE 80