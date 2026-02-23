#!/bin/bash

# Script 06: Verificar Instalación
# Verifica que todo esté funcionando correctamente
# Ejecutar con: sudo bash 06_VERIFICAR_INSTALACION.sh

echo "=========================================="
echo "SCRIPT 06: VERIFICACIÓN DE INSTALACIÓN"
echo "=========================================="
echo ""

# Obtener IP pública
IPV4=$(curl -4 -s ifconfig.me)

# 1. Verificar PostgreSQL
echo "1. Verificando PostgreSQL..."
if systemctl is-active --quiet postgresql; then
    echo "   ✓ PostgreSQL está ejecutándose"
    PG_VERSION=$(su - postgres -c "psql --version" | cut -d' ' -f3)
    echo "   Versión: $PG_VERSION"
else
    echo "   ✗ PostgreSQL NO está ejecutándose"
fi
echo ""

# 2. Verificar servicios Odoo
echo "2. Verificando servicios de Odoo..."
for service in odoo-dev odoo-test odoo-prod; do
    if systemctl is-active --quiet $service; then
        echo "   ✓ $service está ejecutándose"
    else
        echo "   ✗ $service NO está ejecutándose"
    fi
done
echo ""

# 3. Verificar puertos
echo "3. Verificando puertos en escucha..."
PUERTOS=(8069 8070 8071 8072 8073 8074)
for puerto in "${PUERTOS[@]}"; do
    if ss -tlnp | grep -q ":$puerto "; then
        echo "   ✓ Puerto $puerto está escuchando"
    else
        echo "   ✗ Puerto $puerto NO está escuchando"
    fi
done
echo ""

# 4. Verificar Nginx
echo "4. Verificando Nginx..."
if systemctl is-active --quiet nginx; then
    echo "   ✓ Nginx está ejecutándose"
    NGINX_VERSION=$(nginx -v 2>&1 | cut -d'/' -f2)
    echo "   Versión: $NGINX_VERSION"
else
    echo "   ✗ Nginx NO está ejecutándose"
fi
echo ""

# 5. Verificar configuraciones de Nginx
echo "5. Verificando configuraciones de Nginx..."
for site in odoo-dev odoo-test odoo-prod; do
    if [ -L /etc/nginx/sites-enabled/$site ]; then
        echo "   ✓ $site está habilitado"
    else
        echo "   ✗ $site NO está habilitado"
    fi
done
echo ""

# 6. Verificar DNS
echo "6. Verificando resolución DNS..."
echo "   IP pública del servidor: $IPV4"
for domain in dev.bosoninnovation.com test.bosoninnovation.com prod.bosoninnovation.com; do
    # Intentar resolver con diferentes herramientas
    if command -v dig &> /dev/null; then
        RESOLVED_IP=$(dig +short $domain 2>/dev/null | tail -1)
    elif command -v nslookup &> /dev/null; then
        RESOLVED_IP=$(nslookup $domain 2>/dev/null | grep -A1 "Name:" | tail -1 | awk '{print $2}')
    elif command -v host &> /dev/null; then
        RESOLVED_IP=$(host $domain 2>/dev/null | grep "has address" | awk '{print $4}' | head -1)
    else
        RESOLVED_IP=""
    fi

    if [ -n "$RESOLVED_IP" ]; then
        if [ "$RESOLVED_IP" = "$IPV4" ]; then
            echo "   ✓ $domain → $RESOLVED_IP (correcto)"
        else
            echo "   ⚠ $domain → $RESOLVED_IP (esperado: $IPV4)"
        fi
    else
        echo "   ✗ $domain no resuelve"
    fi
done
echo ""

# 7. Verificar certificados SSL
echo "7. Verificando certificados SSL..."
for domain in dev.bosoninnovation.com test.bosoninnovation.com prod.bosoninnovation.com; do
    if [ -d "/etc/letsencrypt/live/$domain" ]; then
        EXPIRY=$(openssl x509 -enddate -noout -in /etc/letsencrypt/live/$domain/cert.pem 2>/dev/null | cut -d= -f2)
        if [ -n "$EXPIRY" ]; then
            echo "   ✓ Certificado SSL para $domain válido hasta: $EXPIRY"
        else
            echo "   ⚠ Certificado SSL para $domain existe pero no se puede leer"
        fi
    else
        echo "   ✗ No hay certificado SSL para $domain"
    fi
done
echo ""

# 8. Verificar UFW
echo "8. Verificando firewall (UFW)..."
if command -v ufw &> /dev/null; then
    UFW_STATUS=$(ufw status 2>/dev/null | head -1)
    echo "   $UFW_STATUS"
    echo ""
    echo "   Reglas activas:"
    ufw status numbered 2>/dev/null | grep -E '80|443|8069|8070|8071' || echo "   No se encontraron reglas específicas de Odoo"
else
    echo "   UFW no está instalado"
fi
echo ""

# 9. Pruebas de conectividad local
echo "9. Probando conectividad local..."
echo ""
echo "   Probando http://localhost (Nginx)..."
HTTP_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost 2>&1)
if [ "$HTTP_RESPONSE" = "301" ] || [ "$HTTP_RESPONSE" = "302" ] || [ "$HTTP_RESPONSE" = "200" ] || [ "$HTTP_RESPONSE" = "303" ]; then
    echo "   ✓ Nginx responde (HTTP $HTTP_RESPONSE)"
else
    echo "   ✗ Nginx no responde correctamente (HTTP $HTTP_RESPONSE)"
fi
echo ""

echo "   Probando http://localhost:8069 (Odoo Dev)..."
DEV_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8069 2>&1)
if [ "$DEV_RESPONSE" = "303" ] || [ "$DEV_RESPONSE" = "200" ]; then
    echo "   ✓ Odoo Dev responde (HTTP $DEV_RESPONSE)"
else
    echo "   ✗ Odoo Dev no responde correctamente (HTTP $DEV_RESPONSE)"
fi
echo ""

echo "   Probando http://localhost:8070 (Odoo Test)..."
TEST_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8070 2>&1)
if [ "$TEST_RESPONSE" = "303" ] || [ "$TEST_RESPONSE" = "200" ]; then
    echo "   ✓ Odoo Test responde (HTTP $TEST_RESPONSE)"
else
    echo "   ✗ Odoo Test no responde correctamente (HTTP $TEST_RESPONSE)"
fi
echo ""

echo "   Probando http://localhost:8071 (Odoo Prod)..."
PROD_RESPONSE=$(curl -s -o /dev/null -w "%{http_code}" http://localhost:8071 2>&1)
if [ "$PROD_RESPONSE" = "303" ] || [ "$PROD_RESPONSE" = "200" ]; then
    echo "   ✓ Odoo Prod responde (HTTP $PROD_RESPONSE)"
else
    echo "   ✗ Odoo Prod no responde correctamente (HTTP $PROD_RESPONSE)"
fi
echo ""

# 10. Resumen de logs
echo "10. Últimas líneas de logs de Odoo..."
echo ""
echo "   === ODOO DEVELOPMENT ==="
tail -5 /var/log/odoo/odoo-dev.log 2>/dev/null || journalctl -u odoo-dev -n 5 --no-pager 2>/dev/null || echo "   No se encontraron logs"
echo ""

echo "   === ODOO TESTING ==="
tail -5 /var/log/odoo/odoo-test.log 2>/dev/null || journalctl -u odoo-test -n 5 --no-pager 2>/dev/null || echo "   No se encontraron logs"
echo ""

echo "   === ODOO PRODUCTION ==="
tail -5 /var/log/odoo/odoo-prod.log 2>/dev/null || journalctl -u odoo-prod -n 5 --no-pager 2>/dev/null || echo "   No se encontraron logs"
echo ""

echo "=========================================="
echo "VERIFICACIÓN COMPLETADA"
echo "=========================================="
echo ""
echo "RESUMEN DE INSTALACIÓN:"
echo ""
echo "Servicios:"
echo "  - PostgreSQL 15: $(systemctl is-active postgresql)"
echo "  - Odoo Dev:      $(systemctl is-active odoo-dev)"
echo "  - Odoo Test:     $(systemctl is-active odoo-test)"
echo "  - Odoo Prod:     $(systemctl is-active odoo-prod)"
echo "  - Nginx:         $(systemctl is-active nginx)"
echo ""
echo "Acceso a Odoo:"
if [ -d "/etc/letsencrypt/live/dev.bosoninnovation.com" ]; then
    echo "  - Development: https://dev.bosoninnovation.com"
    echo "  - Testing:     https://test.bosoninnovation.com"
    echo "  - Production:  https://prod.bosoninnovation.com"
else
    echo "  - Development: http://dev.bosoninnovation.com"
    echo "  - Testing:     http://test.bosoninnovation.com"
    echo "  - Production:  http://prod.bosoninnovation.com"
fi
echo ""
echo "Contraseñas maestras:"
echo "  sudo cat /opt/odoo/MASTER_PASSWORDS.txt"
echo ""
echo "Comandos útiles:"
echo "  - Ver estado:     sudo systemctl status odoo-dev"
echo "  - Reiniciar:      sudo systemctl restart odoo-dev"
echo "  - Ver logs:       sudo journalctl -u odoo-dev -f"
echo "  - Ver logs:       sudo tail -f /var/log/odoo/odoo-dev.log"
echo ""
echo "Próximos pasos:"
echo "  1. Acceder a cualquiera de los dominios"
echo "  2. Crear tu primera base de datos"
echo "  3. Instalar módulos según tus necesidades"
echo ""
