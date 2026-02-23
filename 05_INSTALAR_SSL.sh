#!/bin/bash

# Script 05: Instalar Certificados SSL
# Instala Let's Encrypt SSL para los 3 dominios
# Ejecutar con: sudo bash 05_INSTALAR_SSL.sh

if [ "$EUID" -ne 0 ]; then
    echo "Este script debe ejecutarse con sudo"
    exit 1
fi

echo "=========================================="
echo "SCRIPT 05: INSTALACIÓN DE CERTIFICADOS SSL"
echo "=========================================="
echo ""

# Verificar que los dominios estén apuntando a este servidor
echo "1. Verificando configuración DNS..."
IPV4=$(curl -4 -s ifconfig.me)
echo "   IP pública del servidor: $IPV4"
echo ""

# Instalar dnsutils si no está disponible
if ! command -v dig &> /dev/null; then
    echo "   Instalando dnsutils..."
    apt-get update -qq
    apt-get install -y dnsutils
fi

# Verificar cada dominio
for domain in dev.bosoninnovation.com test.bosoninnovation.com prod.bosoninnovation.com; do
    echo "   Verificando $domain..."

    # Intentar resolver el dominio
    if command -v dig &> /dev/null; then
        RESOLVED_IP=$(dig +short $domain 2>/dev/null | tail -1)
    elif command -v nslookup &> /dev/null; then
        RESOLVED_IP=$(nslookup $domain 2>/dev/null | grep -A1 "Name:" | tail -1 | awk '{print $2}')
    elif command -v host &> /dev/null; then
        RESOLVED_IP=$(host $domain 2>/dev/null | grep "has address" | awk '{print $4}' | head -1)
    else
        echo "   ⚠ No se pudo verificar DNS (falta dig/nslookup/host)"
        RESOLVED_IP=""
    fi

    if [ -z "$RESOLVED_IP" ]; then
        echo "   ⚠ ADVERTENCIA: $domain no resuelve o no se pudo verificar"
        read -p "   ¿Deseas continuar de todas formas? (s/N): " continuar
        if [ "$continuar" != "s" ] && [ "$continuar" != "S" ]; then
            echo "   Instalación cancelada."
            echo "   Verifica que el dominio esté configurado en DNS"
            exit 1
        fi
    elif [ "$RESOLVED_IP" != "$IPV4" ]; then
        echo "   ⚠ ADVERTENCIA: $domain apunta a $RESOLVED_IP (esperado: $IPV4)"
        read -p "   ¿Deseas continuar de todas formas? (s/N): " continuar
        if [ "$continuar" != "s" ] && [ "$continuar" != "S" ]; then
            echo "   Instalación cancelada. Corrige el DNS primero."
            exit 1
        fi
    else
        echo "   ✓ $domain apunta correctamente a $IPV4"
    fi
done
echo ""

# Instalar certbot
echo "2. Instalando certbot..."
if ! command -v certbot &> /dev/null; then
    apt-get update
    apt-get install -y certbot python3-certbot-nginx
    echo "   ✓ Certbot instalado"
else
    echo "   ✓ Certbot ya está instalado"
fi
echo ""

# Crear directorio para validación
echo "3. Preparando directorio para validación..."
mkdir -p /var/www/html/.well-known/acme-challenge
chown -R www-data:www-data /var/www/html
echo "   ✓ Directorio preparado"
echo ""

# Solicitar certificado para dev.bosoninnovation.com
echo "4. Solicitando certificado SSL para dev.bosoninnovation.com..."
certbot --nginx -d dev.bosoninnovation.com --non-interactive --agree-tos --email admin@bosoninnovation.com --redirect

if [ $? -eq 0 ]; then
    echo "   ✓ Certificado SSL para dev.bosoninnovation.com instalado"
else
    echo "   ✗ Error al instalar certificado para dev.bosoninnovation.com"
    echo "   Verifica que el dominio apunte correctamente y que el puerto 80 esté abierto"
fi
echo ""

# Solicitar certificado para test.bosoninnovation.com
echo "5. Solicitando certificado SSL para test.bosoninnovation.com..."
certbot --nginx -d test.bosoninnovation.com --non-interactive --agree-tos --email admin@bosoninnovation.com --redirect

if [ $? -eq 0 ]; then
    echo "   ✓ Certificado SSL para test.bosoninnovation.com instalado"
else
    echo "   ✗ Error al instalar certificado para test.bosoninnovation.com"
fi
echo ""

# Solicitar certificado para prod.bosoninnovation.com
echo "6. Solicitando certificado SSL para prod.bosoninnovation.com..."
certbot --nginx -d prod.bosoninnovation.com --non-interactive --agree-tos --email admin@bosoninnovation.com --redirect

if [ $? -eq 0 ]; then
    echo "   ✓ Certificado SSL para prod.bosoninnovation.com instalado"
else
    echo "   ✗ Error al instalar certificado para prod.bosoninnovation.com"
fi
echo ""

# Verificar renovación automática
echo "7. Configurando renovación automática de certificados..."
systemctl enable certbot.timer
systemctl start certbot.timer
echo "   ✓ Renovación automática configurada"
echo ""

# Verificar estado de certificados
echo "8. Verificando certificados instalados..."
certbot certificates
echo ""

# Reiniciar Nginx
echo "9. Reiniciando Nginx..."
systemctl restart nginx
echo "   ✓ Nginx reiniciado"
echo ""

# Verificar configuración final
echo "10. Verificando configuración final..."
nginx -t
echo ""

echo "=========================================="
echo "CERTIFICADOS SSL INSTALADOS"
echo "=========================================="
echo ""
echo "Resumen:"
echo "  ✓ Certbot instalado y configurado"
echo "  ✓ Certificados SSL solicitados para los 3 dominios"
echo "  ✓ Renovación automática habilitada"
echo "  ✓ Nginx configurado para redirección HTTPS"
echo ""
echo "Acceso HTTPS:"
echo "  - https://dev.bosoninnovation.com"
echo "  - https://test.bosoninnovation.com"
echo "  - https://prod.bosoninnovation.com"
echo ""
echo "IMPORTANTE:"
echo "  Los certificados se renovarán automáticamente cada 60 días."
echo "  Para renovar manualmente: sudo certbot renew"
echo ""
echo "Siguiente paso:"
echo "  sudo bash 06_VERIFICAR_INSTALACION.sh"
echo ""
