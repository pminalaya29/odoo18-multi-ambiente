#!/bin/bash

# Script para limpiar completamente Odoo y PostgreSQL
# Ejecutar con: sudo bash 00_LIMPIAR_TODO.sh

if [ "$EUID" -ne 0 ]; then
    echo "Este script debe ejecutarse con sudo"
    exit 1
fi

echo "=========================================="
echo "LIMPIEZA COMPLETA DE ODOO Y POSTGRESQL"
echo "=========================================="
echo ""
echo "Este script eliminará:"
echo "  - Servicios de Odoo (dev, test, prod)"
echo "  - Usuario y directorios de Odoo"
echo "  - PostgreSQL 15 y todas sus bases de datos"
echo "  - Configuraciones de Nginx para Odoo"
echo "  - Certificados SSL de Odoo"
echo ""
read -p "¿Estás seguro de continuar? (escribe 'SI' para confirmar): " confirmacion

if [ "$confirmacion" != "SI" ]; then
    echo "Operación cancelada."
    exit 0
fi

echo ""
echo "Iniciando limpieza..."
echo ""

# 1. Detener y eliminar servicios de Odoo
echo "1. Deteniendo servicios de Odoo..."
systemctl stop odoo-dev odoo-test odoo-prod 2>/dev/null
systemctl disable odoo-dev odoo-test odoo-prod 2>/dev/null
rm -f /etc/systemd/system/odoo-dev.service
rm -f /etc/systemd/system/odoo-test.service
rm -f /etc/systemd/system/odoo-prod.service
systemctl daemon-reload
echo "   ✓ Servicios eliminados"

# 2. Eliminar usuario y directorios de Odoo
echo "2. Eliminando usuario y directorios de Odoo..."
pkill -u odoo 2>/dev/null
sleep 2
userdel -r odoo 2>/dev/null
rm -rf /opt/odoo
rm -rf /var/log/odoo
echo "   ✓ Usuario y directorios eliminados"

# 3. Eliminar PostgreSQL
echo "3. Eliminando PostgreSQL..."
systemctl stop postgresql 2>/dev/null
apt-get purge -y postgresql postgresql-* 2>/dev/null
rm -rf /var/lib/postgresql
rm -rf /etc/postgresql
deluser postgres 2>/dev/null
echo "   ✓ PostgreSQL eliminado"

# 4. Eliminar configuraciones de Nginx
echo "4. Eliminando configuraciones de Nginx..."
rm -f /etc/nginx/sites-available/odoo-dev-boson
rm -f /etc/nginx/sites-available/odoo-test-boson
rm -f /etc/nginx/sites-available/odoo-prod-boson
rm -f /etc/nginx/sites-enabled/odoo-dev-boson
rm -f /etc/nginx/sites-enabled/odoo-test-boson
rm -f /etc/nginx/sites-enabled/odoo-prod-boson
systemctl reload nginx 2>/dev/null
echo "   ✓ Configuraciones de Nginx eliminadas"

# 5. Eliminar certificados SSL
echo "5. Eliminando certificados SSL..."
certbot delete --cert-name dev.bosoninnovation.com 2>/dev/null
certbot delete --cert-name test.bosoninnovation.com 2>/dev/null
certbot delete --cert-name prod.bosoninnovation.com 2>/dev/null
echo "   ✓ Certificados SSL eliminados"

# 6. Limpiar paquetes huérfanos
echo "6. Limpiando paquetes huérfanos..."
apt-get autoremove -y
apt-get autoclean
echo "   ✓ Paquetes limpiados"

# 7. Eliminar archivos de instalación antiguos
echo "7. Eliminando archivos de instalación antiguos..."
cd /home/root29
rm -f 00_INDICE.txt
rm -f ABRIR_FIREWALL_LOCAL.sh
rm -f ARQUITECTURA.txt
rm -f BACKUP_README.md
rm -f CONFIGURAR_UFW_ODOO.sh
rm -f CONTINUAR_INSTALACION.sh
rm -f CONTINUAR_INSTALACION_DEPS.sh
rm -f DIAGNOSTICO_VENV.sh
rm -f EJECUTAR_INSTALACION.sh
rm -f FIX_FINAL_SETUPTOOLS.sh
rm -f FIX_GEVENT_VERSION.sh
rm -f GUIA_BOSONINNOVATION.md
rm -f GUIA_RAPIDA.txt
rm -f INICIO_RAPIDO_BOSONINNOVATION.txt
rm -f INSTALAR_ZOPE_Y_DEPS.sh
rm -f INSTRUCCIONES_CONTABO.md
rm -f INSTRUCCIONES_FIREWALL_PROVEEDOR.md
rm -f README_INSTALACION_ODOO.md
rm -f RECREAR_VENV_COMPLETO.sh
rm -f REGENERAR_METADATA_VENV.sh
rm -f SOLUCION_FINAL_SIN_PKG_RESOURCES.sh
rm -f TEST_Y_INICIAR_ODOO.sh
rm -f backup.sh
rm -f backup_crontab.txt
rm -f backup_rsync.sh
rm -f configure_firewall.sh
rm -f configure_odoo_environments.sh
rm -f create_systemd_services.sh
rm -f deploy_bosoninnovation.sh
rm -f diagnostico_conectividad.sh
rm -f fix_cbor2_and_install.sh
rm -f fix_postgresql_connection.sh
rm -f install_all.sh
rm -f install_odoo18_multi_env.sh
rm -f restore.sh
rm -f setup_nginx_bosoninnovation.sh
rm -f setup_nginx_proxy.sh
rm -f setup_ssl_certificates.sh
rm -f start_odoo_dev.sh
rm -f start_odoo_prod.sh
rm -f start_odoo_test.sh
rm -f update_odoo_proxy_mode.sh
rm -f verificar_firewall_proveedor.sh
rm -f verify_dns_setup.sh
rm -f verify_installation.sh
echo "   ✓ Archivos de instalación eliminados"

echo ""
echo "=========================================="
echo "LIMPIEZA COMPLETADA"
echo "=========================================="
echo ""
echo "El sistema está limpio y listo para una instalación nueva."
echo ""
echo "Archivos que permanecen:"
echo "  - 00_LIMPIAR_TODO.sh (este script)"
echo ""
echo "Para instalar Odoo desde cero, ejecuta:"
echo "  sudo bash 01_INSTALAR_ODOO_COMPLETO.sh"
echo ""
