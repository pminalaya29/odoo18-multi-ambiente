#!/bin/bash

# Script 04: Configurar Nginx
# Configura Nginx como reverse proxy para Odoo
# Ejecutar con: sudo bash 04_CONFIGURAR_NGINX.sh

if [ "$EUID" -ne 0 ]; then
    echo "Este script debe ejecutarse con sudo"
    exit 1
fi

echo "=========================================="
echo "SCRIPT 04: CONFIGURACIÓN DE NGINX"
echo "=========================================="
echo ""

# Verificar si Nginx está instalado
echo "1. Verificando instalación de Nginx..."
if ! command -v nginx &> /dev/null; then
    echo "   Nginx no está instalado. Instalando..."
    apt-get update
    apt-get install -y nginx
    echo "   ✓ Nginx instalado"
else
    echo "   ✓ Nginx ya está instalado"
fi
echo ""

# Configurar Nginx para Development
echo "2. Configurando Nginx para DEVELOPMENT (dev.bosoninnovation.com)..."
cat > /etc/nginx/sites-available/odoo-dev << 'EOF'
# Odoo Development - dev.bosoninnovation.com
upstream odoo_dev {
    server 127.0.0.1:8069;
}

upstream odoo_dev_longpolling {
    server 127.0.0.1:8072;
}

# HTTP (redirección a HTTPS - se configurará con SSL)
server {
    listen 80;
    server_name dev.bosoninnovation.com;

    # Permitir que certbot valide el dominio
    location /.well-known/acme-challenge/ {
        root /var/www/html;
    }

    # Temporal: permitir acceso HTTP hasta que SSL esté configurado
    location / {
        proxy_pass http://odoo_dev;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_redirect off;
    }

    location /longpolling {
        proxy_pass http://odoo_dev_longpolling;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_redirect off;
    }
}
EOF

echo "   ✓ Configuración de dev.bosoninnovation.com creada"
echo ""

# Configurar Nginx para Testing
echo "3. Configurando Nginx para TESTING (test.bosoninnovation.com)..."
cat > /etc/nginx/sites-available/odoo-test << 'EOF'
# Odoo Testing - test.bosoninnovation.com
upstream odoo_test {
    server 127.0.0.1:8070;
}

upstream odoo_test_longpolling {
    server 127.0.0.1:8073;
}

# HTTP (redirección a HTTPS - se configurará con SSL)
server {
    listen 80;
    server_name test.bosoninnovation.com;

    # Permitir que certbot valide el dominio
    location /.well-known/acme-challenge/ {
        root /var/www/html;
    }

    # Temporal: permitir acceso HTTP hasta que SSL esté configurado
    location / {
        proxy_pass http://odoo_test;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_redirect off;
    }

    location /longpolling {
        proxy_pass http://odoo_test_longpolling;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_redirect off;
    }
}
EOF

echo "   ✓ Configuración de test.bosoninnovation.com creada"
echo ""

# Configurar Nginx para Production
echo "4. Configurando Nginx para PRODUCTION (prod.bosoninnovation.com)..."
cat > /etc/nginx/sites-available/odoo-prod << 'EOF'
# Odoo Production - prod.bosoninnovation.com
upstream odoo_prod {
    server 127.0.0.1:8071;
}

upstream odoo_prod_longpolling {
    server 127.0.0.1:8074;
}

# HTTP (redirección a HTTPS - se configurará con SSL)
server {
    listen 80;
    server_name prod.bosoninnovation.com;

    # Permitir que certbot valide el dominio
    location /.well-known/acme-challenge/ {
        root /var/www/html;
    }

    # Temporal: permitir acceso HTTP hasta que SSL esté configurado
    location / {
        proxy_pass http://odoo_prod;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_redirect off;
    }

    location /longpolling {
        proxy_pass http://odoo_prod_longpolling;
        proxy_set_header Host $host;
        proxy_set_header X-Real-IP $remote_addr;
        proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
        proxy_set_header X-Forwarded-Proto $scheme;
        proxy_redirect off;
    }
}
EOF

echo "   ✓ Configuración de prod.bosoninnovation.com creada"
echo ""

# Habilitar sitios
echo "5. Habilitando sitios en Nginx..."
ln -sf /etc/nginx/sites-available/odoo-dev /etc/nginx/sites-enabled/
ln -sf /etc/nginx/sites-available/odoo-test /etc/nginx/sites-enabled/
ln -sf /etc/nginx/sites-available/odoo-prod /etc/nginx/sites-enabled/
echo "   ✓ Sitios habilitados"
echo ""

# Verificar configuración de Nginx
echo "6. Verificando configuración de Nginx..."
nginx -t
if [ $? -eq 0 ]; then
    echo "   ✓ Configuración de Nginx válida"
else
    echo "   ✗ Error en la configuración de Nginx"
    exit 1
fi
echo ""

# Reiniciar Nginx
echo "7. Reiniciando Nginx..."
systemctl restart nginx
systemctl enable nginx
echo "   ✓ Nginx reiniciado y habilitado"
echo ""

# Verificar estado de Nginx
echo "8. Verificando estado de Nginx..."
systemctl status nginx --no-pager -l | head -10
echo ""

# Probar conectividad
echo "9. Probando conectividad..."
IPV4=$(curl -4 -s ifconfig.me)
echo "   IP pública del servidor: $IPV4"
echo ""
echo "   Probando http://localhost (Nginx)..."
curl -I http://localhost 2>&1 | head -5
echo ""

echo "=========================================="
echo "NGINX CONFIGURADO CORRECTAMENTE"
echo "=========================================="
echo ""
echo "Resumen:"
echo "  ✓ Nginx instalado y configurado"
echo "  ✓ Reverse proxy configurado para dev.bosoninnovation.com"
echo "  ✓ Reverse proxy configurado para test.bosoninnovation.com"
echo "  ✓ Reverse proxy configurado para prod.bosoninnovation.com"
echo ""
echo "Acceso temporal (HTTP):"
echo "  - http://dev.bosoninnovation.com"
echo "  - http://test.bosoninnovation.com"
echo "  - http://prod.bosoninnovation.com"
echo ""
echo "IMPORTANTE:"
echo "  Los sitios están accesibles por HTTP."
echo "  Para habilitar HTTPS con SSL, ejecuta:"
echo ""
echo "Siguiente paso:"
echo "  sudo bash 05_INSTALAR_SSL.sh"
echo ""
