#!/bin/bash

# Script 03: Crear Servicios Systemd
# Crea servicios systemd para odoo-dev, odoo-test, odoo-prod
# Ejecutar con: sudo bash 03_CREAR_SERVICIOS.sh

if [ "$EUID" -ne 0 ]; then
    echo "Este script debe ejecutarse con sudo"
    exit 1
fi

echo "=========================================="
echo "SCRIPT 03: CREACIÓN DE SERVICIOS SYSTEMD"
echo "=========================================="
echo ""

# Crear servicio para Desarrollo
echo "1. Creando servicio odoo-dev..."
cat > /etc/systemd/system/odoo-dev.service << EOF
[Unit]
Description=Odoo 18 Development
Documentation=https://www.odoo.com
After=network.target postgresql.service
Requires=postgresql.service

[Service]
Type=simple
User=odoo
Group=odoo
ExecStart=/opt/odoo/venv/bin/python3 /opt/odoo/odoo18/odoo-bin -c /opt/odoo/dev/odoo.conf
WorkingDirectory=/opt/odoo/odoo18
StandardOutput=journal+console
StandardError=journal+console
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

echo "   ✓ Servicio odoo-dev creado"
echo ""

# Crear servicio para Testing
echo "2. Creando servicio odoo-test..."
cat > /etc/systemd/system/odoo-test.service << EOF
[Unit]
Description=Odoo 18 Testing
Documentation=https://www.odoo.com
After=network.target postgresql.service
Requires=postgresql.service

[Service]
Type=simple
User=odoo
Group=odoo
ExecStart=/opt/odoo/venv/bin/python3 /opt/odoo/odoo18/odoo-bin -c /opt/odoo/test/odoo.conf
WorkingDirectory=/opt/odoo/odoo18
StandardOutput=journal+console
StandardError=journal+console
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

echo "   ✓ Servicio odoo-test creado"
echo ""

# Crear servicio para Producción
echo "3. Creando servicio odoo-prod..."
cat > /etc/systemd/system/odoo-prod.service << EOF
[Unit]
Description=Odoo 18 Production
Documentation=https://www.odoo.com
After=network.target postgresql.service
Requires=postgresql.service

[Service]
Type=simple
User=odoo
Group=odoo
ExecStart=/opt/odoo/venv/bin/python3 /opt/odoo/odoo18/odoo-bin -c /opt/odoo/prod/odoo.conf
WorkingDirectory=/opt/odoo/odoo18
StandardOutput=journal+console
StandardError=journal+console
Restart=on-failure
RestartSec=10

[Install]
WantedBy=multi-user.target
EOF

echo "   ✓ Servicio odoo-prod creado"
echo ""

# Recargar systemd
echo "4. Recargando configuración de systemd..."
systemctl daemon-reload
echo "   ✓ Systemd recargado"
echo ""

# Habilitar servicios para inicio automático
echo "5. Habilitando servicios para inicio automático..."
systemctl enable odoo-dev
systemctl enable odoo-test
systemctl enable odoo-prod
echo "   ✓ Servicios habilitados"
echo ""

# Iniciar servicios
echo "6. Iniciando servicios..."
echo "   Iniciando odoo-dev..."
systemctl start odoo-dev
sleep 3

echo "   Iniciando odoo-test..."
systemctl start odoo-test
sleep 3

echo "   Iniciando odoo-prod..."
systemctl start odoo-prod
sleep 3

echo "   ✓ Servicios iniciados"
echo ""

# Verificar estado de servicios
echo "7. Verificando estado de servicios..."
echo ""
echo "   === ODOO DEVELOPMENT ==="
systemctl status odoo-dev --no-pager -l | head -10
echo ""

echo "   === ODOO TESTING ==="
systemctl status odoo-test --no-pager -l | head -10
echo ""

echo "   === ODOO PRODUCTION ==="
systemctl status odoo-prod --no-pager -l | head -10
echo ""

# Verificar puertos
echo "8. Verificando puertos en escucha..."
ss -tlnp | grep -E ':(8069|8070|8071|8072|8073|8074) ' || echo "   Esperando a que los servicios escuchen en los puertos..."
sleep 5
ss -tlnp | grep -E ':(8069|8070|8071|8072|8073|8074) '
echo ""

echo "=========================================="
echo "SERVICIOS SYSTEMD CREADOS E INICIADOS"
echo "=========================================="
echo ""
echo "Resumen:"
echo "  ✓ Servicio odoo-dev creado y ejecutándose"
echo "  ✓ Servicio odoo-test creado y ejecutándose"
echo "  ✓ Servicio odoo-prod creado y ejecutándose"
echo "  ✓ Servicios configurados para inicio automático"
echo ""
echo "Puertos:"
echo "  - Development: 8069 (http), 8072 (longpolling)"
echo "  - Testing:     8070 (http), 8073 (longpolling)"
echo "  - Production:  8071 (http), 8074 (longpolling)"
echo ""
echo "Comandos útiles:"
echo "  sudo systemctl status odoo-dev"
echo "  sudo systemctl restart odoo-dev"
echo "  sudo journalctl -u odoo-dev -f"
echo ""
echo "Siguiente paso:"
echo "  sudo bash 04_CONFIGURAR_NGINX.sh"
echo ""
