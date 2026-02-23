#!/bin/bash

# Script 02: Configuración de Ambientes Odoo
# Crea archivos de configuración para dev, test y prod
# Ejecutar con: sudo bash 02_CONFIGURAR_AMBIENTES.sh

if [ "$EUID" -ne 0 ]; then
    echo "Este script debe ejecutarse con sudo"
    exit 1
fi

echo "=========================================="
echo "SCRIPT 02: CONFIGURACIÓN DE AMBIENTES"
echo "=========================================="
echo ""

# Función para generar contraseña aleatoria
generate_password() {
    tr -dc 'A-Za-z0-9!@#$%^&*' < /dev/urandom | head -c 32
}

# Configurar ambiente de desarrollo
echo "1. Configurando ambiente de DESARROLLO..."
DEV_MASTER_PASSWD=$(generate_password)

cat > /opt/odoo/dev/odoo.conf << EOF
[options]
# Configuración de Odoo Development
admin_passwd = ${DEV_MASTER_PASSWD}

# Database
db_host = False
db_port = False
db_user = odoo
db_password = False
db_name = False
db_filter = ^%d$
dbfilter = ^%d$
list_db = True

# Servidor
http_interface = 127.0.0.1
http_port = 8069
longpolling_port = 8072
proxy_mode = True

# Logging
logfile = /var/log/odoo/odoo-dev.log
log_level = info

# Addons
addons_path = /opt/odoo/odoo18/addons

# Workers (ajustar según recursos del servidor)
workers = 2
max_cron_threads = 1
EOF

chown odoo:odoo /opt/odoo/dev/odoo.conf
chmod 640 /opt/odoo/dev/odoo.conf

echo "   ✓ Configuración de desarrollo creada"
echo "   Master Password (DEV): ${DEV_MASTER_PASSWD}"
echo ""

# Configurar ambiente de pruebas
echo "2. Configurando ambiente de TESTING..."
TEST_MASTER_PASSWD=$(generate_password)

cat > /opt/odoo/test/odoo.conf << EOF
[options]
# Configuración de Odoo Testing
admin_passwd = ${TEST_MASTER_PASSWD}

# Database
db_host = False
db_port = False
db_user = odoo
db_password = False
db_name = False
db_filter = ^%d$
dbfilter = ^%d$
list_db = True

# Servidor
http_interface = 127.0.0.1
http_port = 8070
longpolling_port = 8073
proxy_mode = True

# Logging
logfile = /var/log/odoo/odoo-test.log
log_level = info

# Addons
addons_path = /opt/odoo/odoo18/addons

# Workers
workers = 2
max_cron_threads = 1
EOF

chown odoo:odoo /opt/odoo/test/odoo.conf
chmod 640 /opt/odoo/test/odoo.conf

echo "   ✓ Configuración de testing creada"
echo "   Master Password (TEST): ${TEST_MASTER_PASSWD}"
echo ""

# Configurar ambiente de producción
echo "3. Configurando ambiente de PRODUCCIÓN..."
PROD_MASTER_PASSWD=$(generate_password)

cat > /opt/odoo/prod/odoo.conf << EOF
[options]
# Configuración de Odoo Production
admin_passwd = ${PROD_MASTER_PASSWD}

# Database
db_host = False
db_port = False
db_user = odoo
db_password = False
db_name = False
db_filter = ^%d$
dbfilter = ^%d$
list_db = True

# Servidor
http_interface = 127.0.0.1
http_port = 8071
longpolling_port = 8074
proxy_mode = True

# Logging
logfile = /var/log/odoo/odoo-prod.log
log_level = warn

# Addons
addons_path = /opt/odoo/odoo18/addons

# Workers (más workers para producción)
workers = 4
max_cron_threads = 2
EOF

chown odoo:odoo /opt/odoo/prod/odoo.conf
chmod 640 /opt/odoo/prod/odoo.conf

echo "   ✓ Configuración de producción creada"
echo "   Master Password (PROD): ${PROD_MASTER_PASSWD}"
echo ""

# Guardar contraseñas en archivo seguro
echo "4. Guardando contraseñas maestras..."
cat > /opt/odoo/MASTER_PASSWORDS.txt << EOF
========================================
CONTRASEÑAS MAESTRAS DE ODOO
========================================
Generadas: $(date)

DESARROLLO (dev.bosoninnovation.com):
${DEV_MASTER_PASSWD}

TESTING (test.bosoninnovation.com):
${TEST_MASTER_PASSWD}

PRODUCCIÓN (prod.bosoninnovation.com):
${PROD_MASTER_PASSWD}

========================================
IMPORTANTE: Guarda este archivo en un lugar seguro
========================================
EOF

chown root:root /opt/odoo/MASTER_PASSWORDS.txt
chmod 600 /opt/odoo/MASTER_PASSWORDS.txt

echo "   ✓ Contraseñas guardadas en /opt/odoo/MASTER_PASSWORDS.txt"
echo ""

# Verificar configuraciones
echo "5. Verificando configuraciones..."
echo "   Archivos creados:"
ls -lh /opt/odoo/dev/odoo.conf
ls -lh /opt/odoo/test/odoo.conf
ls -lh /opt/odoo/prod/odoo.conf
echo ""

echo "=========================================="
echo "CONFIGURACIÓN DE AMBIENTES COMPLETADA"
echo "=========================================="
echo ""
echo "Resumen:"
echo "  ✓ Ambiente de desarrollo configurado (puerto 8069)"
echo "  ✓ Ambiente de testing configurado (puerto 8070)"
echo "  ✓ Ambiente de producción configurado (puerto 8071)"
echo "  ✓ Contraseñas maestras generadas y guardadas"
echo ""
echo "IMPORTANTE:"
echo "  Las contraseñas maestras están en:"
echo "  /opt/odoo/MASTER_PASSWORDS.txt"
echo ""
echo "  Para verlas ejecuta:"
echo "  sudo cat /opt/odoo/MASTER_PASSWORDS.txt"
echo ""
echo "Siguiente paso:"
echo "  sudo bash 03_CREAR_SERVICIOS.sh"
echo ""
