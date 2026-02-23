#!/bin/bash

# Script para corregir el problema de puertos duplicados
# Ejecutar con: sudo bash CORREGIR_PUERTOS.sh

if [ "$EUID" -ne 0 ]; then
    echo "Este script debe ejecutarse con sudo"
    exit 1
fi

echo "=========================================="
echo "CORRIGIENDO PUERTOS DUPLICADOS"
echo "=========================================="
echo ""

echo "Problema detectado:"
echo "  - Los servicios test y prod están intentando usar el puerto 8072"
echo "  - Este puerto ya está en uso por el servicio dev"
echo ""
echo "Solución:"
echo "  - Dev usará el puerto 8072 (longpolling)"
echo "  - Test usará el puerto 8073 (longpolling)"
echo "  - Prod usará el puerto 8074 (longpolling)"
echo ""

# Detener todos los servicios
echo "1. Deteniendo servicios de Odoo..."
systemctl stop odoo-dev odoo-test odoo-prod
sleep 2
echo "   ✓ Servicios detenidos"
echo ""

# Verificar que los archivos de configuración existen
echo "2. Verificando archivos de configuración..."
if [ ! -f /opt/odoo/dev/odoo.conf ]; then
    echo "   ✗ No se encuentra /opt/odoo/dev/odoo.conf"
    exit 1
fi
if [ ! -f /opt/odoo/test/odoo.conf ]; then
    echo "   ✗ No se encuentra /opt/odoo/test/odoo.conf"
    exit 1
fi
if [ ! -f /opt/odoo/prod/odoo.conf ]; then
    echo "   ✗ No se encuentra /opt/odoo/prod/odoo.conf"
    exit 1
fi
echo "   ✓ Archivos de configuración encontrados"
echo ""

# Verificar puertos actuales
echo "3. Verificando puertos configurados..."
echo "   Dev longpolling: $(grep longpolling_port /opt/odoo/dev/odoo.conf | awk '{print $3}')"
echo "   Test longpolling: $(grep longpolling_port /opt/odoo/test/odoo.conf | awk '{print $3}')"
echo "   Prod longpolling: $(grep longpolling_port /opt/odoo/prod/odoo.conf | awk '{print $3}')"
echo ""

# Corregir configuración de test si es necesario
echo "4. Corrigiendo configuración de TEST..."
TEST_PORT=$(grep longpolling_port /opt/odoo/test/odoo.conf | awk '{print $3}')
if [ "$TEST_PORT" != "8073" ]; then
    sed -i 's/^longpolling_port = .*/longpolling_port = 8073/' /opt/odoo/test/odoo.conf
    echo "   ✓ Puerto de test corregido a 8073"
else
    echo "   ✓ Puerto de test ya está correcto (8073)"
fi
echo ""

# Corregir configuración de prod si es necesario
echo "5. Corrigiendo configuración de PROD..."
PROD_PORT=$(grep longpolling_port /opt/odoo/prod/odoo.conf | awk '{print $3}')
if [ "$PROD_PORT" != "8074" ]; then
    sed -i 's/^longpolling_port = .*/longpolling_port = 8074/' /opt/odoo/prod/odoo.conf
    echo "   ✓ Puerto de prod corregido a 8074"
else
    echo "   ✓ Puerto de prod ya está correcto (8074)"
fi
echo ""

# Verificar puertos corregidos
echo "6. Verificando puertos corregidos..."
echo "   Dev longpolling: $(grep longpolling_port /opt/odoo/dev/odoo.conf | awk '{print $3}')"
echo "   Test longpolling: $(grep longpolling_port /opt/odoo/test/odoo.conf | awk '{print $3}')"
echo "   Prod longpolling: $(grep longpolling_port /opt/odoo/prod/odoo.conf | awk '{print $3}')"
echo ""

# Reiniciar servicios
echo "7. Reiniciando servicios..."
systemctl start odoo-dev
sleep 3
systemctl start odoo-test
sleep 3
systemctl start odoo-prod
sleep 3
echo "   ✓ Servicios reiniciados"
echo ""

# Verificar estado
echo "8. Verificando estado de servicios..."
echo ""
echo "   === ODOO DEV ==="
systemctl is-active odoo-dev && echo "   ✓ odoo-dev está corriendo" || echo "   ✗ odoo-dev NO está corriendo"
echo ""
echo "   === ODOO TEST ==="
systemctl is-active odoo-test && echo "   ✓ odoo-test está corriendo" || echo "   ✗ odoo-test NO está corriendo"
echo ""
echo "   === ODOO PROD ==="
systemctl is-active odoo-prod && echo "   ✓ odoo-prod está corriendo" || echo "   ✗ odoo-prod NO está corriendo"
echo ""

# Verificar puertos escuchando
echo "9. Verificando puertos en escucha..."
ss -tlnp | grep -E ':(8069|8070|8071|8072|8073|8074) '
echo ""

# Verificar logs de errores
echo "10. Verificando logs de errores recientes..."
echo ""
echo "   === Últimos errores de DEV ==="
journalctl -u odoo-dev -n 5 --no-pager | grep -i error || echo "   Sin errores recientes"
echo ""
echo "   === Últimos errores de TEST ==="
journalctl -u odoo-test -n 5 --no-pager | grep -i error || echo "   Sin errores recientes"
echo ""
echo "   === Últimos errores de PROD ==="
journalctl -u odoo-prod -n 5 --no-pager | grep -i error || echo "   Sin errores recientes"
echo ""

echo "=========================================="
echo "CORRECCIÓN COMPLETADA"
echo "=========================================="
echo ""
echo "Si algún servicio no está corriendo, revisa los logs:"
echo "  sudo journalctl -u odoo-dev -n 50"
echo "  sudo journalctl -u odoo-test -n 50"
echo "  sudo journalctl -u odoo-prod -n 50"
echo ""
