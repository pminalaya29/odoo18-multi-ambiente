#!/bin/bash

# Script para corregir el db_filter y list_db
# Ejecutar con: sudo bash CORREGIR_DB_FILTER.sh

if [ "$EUID" -ne 0 ]; then
    echo "Este script debe ejecutarse con sudo"
    exit 1
fi

echo "=========================================="
echo "CORRIGIENDO DB_FILTER Y LIST_DB"
echo "=========================================="
echo ""

echo "Problema:"
echo "  El db_filter está muy restrictivo y list_db=False"
echo "  Esto impide crear bases de datos desde la web"
echo ""
echo "Solución:"
echo "  - Cambiar db_filter a ^%d$ (usa el dominio como filtro)"
echo "  - Cambiar list_db a True"
echo ""

# Verificar que los archivos existen
if [ ! -f /opt/odoo/dev/odoo.conf ] || [ ! -f /opt/odoo/test/odoo.conf ] || [ ! -f /opt/odoo/prod/odoo.conf ]; then
    echo "✗ No se encontraron los archivos de configuración"
    exit 1
fi

# Detener servicios
echo "1. Deteniendo servicios..."
systemctl stop odoo-dev odoo-test odoo-prod
sleep 2
echo "   ✓ Servicios detenidos"
echo ""

# Backup de configuraciones
echo "2. Creando backup de configuraciones..."
cp /opt/odoo/dev/odoo.conf /opt/odoo/dev/odoo.conf.backup.$(date +%Y%m%d_%H%M%S)
cp /opt/odoo/test/odoo.conf /opt/odoo/test/odoo.conf.backup.$(date +%Y%m%d_%H%M%S)
cp /opt/odoo/prod/odoo.conf /opt/odoo/prod/odoo.conf.backup.$(date +%Y%m%d_%H%M%S)
echo "   ✓ Backups creados"
echo ""

# Actualizar DEV
echo "3. Actualizando configuración de DEV..."
sed -i 's/^db_filter = .*/db_filter = ^%d$/' /opt/odoo/dev/odoo.conf
sed -i 's/^dbfilter = .*/dbfilter = ^%d$/' /opt/odoo/dev/odoo.conf
sed -i 's/^list_db = .*/list_db = True/' /opt/odoo/dev/odoo.conf

# Añadir dbfilter si no existe
if ! grep -q "^dbfilter = " /opt/odoo/dev/odoo.conf; then
    sed -i '/^db_filter = /a dbfilter = ^%d$' /opt/odoo/dev/odoo.conf
fi

echo "   ✓ DEV actualizado"
echo ""

# Actualizar TEST
echo "4. Actualizando configuración de TEST..."
sed -i 's/^db_filter = .*/db_filter = ^%d$/' /opt/odoo/test/odoo.conf
sed -i 's/^dbfilter = .*/dbfilter = ^%d$/' /opt/odoo/test/odoo.conf
sed -i 's/^list_db = .*/list_db = True/' /opt/odoo/test/odoo.conf

# Añadir dbfilter si no existe
if ! grep -q "^dbfilter = " /opt/odoo/test/odoo.conf; then
    sed -i '/^db_filter = /a dbfilter = ^%d$' /opt/odoo/test/odoo.conf
fi

echo "   ✓ TEST actualizado"
echo ""

# Actualizar PROD
echo "5. Actualizando configuración de PROD..."
sed -i 's/^db_filter = .*/db_filter = ^%d$/' /opt/odoo/prod/odoo.conf
sed -i 's/^dbfilter = .*/dbfilter = ^%d$/' /opt/odoo/prod/odoo.conf
sed -i 's/^list_db = .*/list_db = True/' /opt/odoo/prod/odoo.conf

# Añadir dbfilter si no existe
if ! grep -q "^dbfilter = " /opt/odoo/prod/odoo.conf; then
    sed -i '/^db_filter = /a dbfilter = ^%d$' /opt/odoo/prod/odoo.conf
fi

echo "   ✓ PROD actualizado"
echo ""

# Mostrar cambios
echo "6. Verificando cambios..."
echo ""
echo "   === DEV ==="
grep -E "^(db_filter|dbfilter|list_db)" /opt/odoo/dev/odoo.conf
echo ""
echo "   === TEST ==="
grep -E "^(db_filter|dbfilter|list_db)" /opt/odoo/test/odoo.conf
echo ""
echo "   === PROD ==="
grep -E "^(db_filter|dbfilter|list_db)" /opt/odoo/prod/odoo.conf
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
echo "8. Verificando estado..."
systemctl is-active odoo-dev && echo "   ✓ odoo-dev corriendo" || echo "   ✗ odoo-dev NO corriendo"
systemctl is-active odoo-test && echo "   ✓ odoo-test corriendo" || echo "   ✗ odoo-test NO corriendo"
systemctl is-active odoo-prod && echo "   ✓ odoo-prod corriendo" || echo "   ✗ odoo-prod NO corriendo"
echo ""

echo "=========================================="
echo "CORRECCIÓN COMPLETADA"
echo "=========================================="
echo ""
echo "Cambios aplicados:"
echo "  ✓ db_filter = ^%d$ (usa el dominio para filtrar)"
echo "  ✓ dbfilter = ^%d$ (compatibilidad)"
echo "  ✓ list_db = True (permite crear/listar DBs)"
echo ""
echo "¿Qué significa ^%d$?"
echo "  %d = nombre del dominio sin puntos ni guiones"
echo "  dev.bosoninnovation.com → devbosoninnovationcom"
echo "  Solo mostrará bases de datos con ese nombre"
echo ""
echo "Ahora puedes acceder a:"
echo "  https://dev.bosoninnovation.com"
echo "  https://test.bosoninnovation.com"
echo "  https://prod.bosoninnovation.com"
echo ""
echo "Y crear bases de datos con nombre:"
echo "  - devbosoninnovationcom (para dev)"
echo "  - testbosoninnovationcom (para test)"
echo "  - prodbosoninnovationcom (para prod)"
echo ""
echo "Los backups están en:"
echo "  /opt/odoo/dev/odoo.conf.backup.*"
echo "  /opt/odoo/test/odoo.conf.backup.*"
echo "  /opt/odoo/prod/odoo.conf.backup.*"
echo ""
