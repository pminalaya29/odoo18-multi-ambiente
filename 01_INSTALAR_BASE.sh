#!/bin/bash

# Script 01: Instalación Base de Odoo 18
# Instala PostgreSQL 15, dependencias, clona Odoo 18 y configura el entorno base
# Ejecutar con: sudo bash 01_INSTALAR_BASE.sh

if [ "$EUID" -ne 0 ]; then
    echo "Este script debe ejecutarse con sudo"
    exit 1
fi

echo "=========================================="
echo "SCRIPT 01: INSTALACIÓN BASE DE ODOO 18"
echo "=========================================="
echo ""

# Actualizar sistema
echo "1. Actualizando sistema..."
apt-get update
apt-get upgrade -y
echo "   ✓ Sistema actualizado"
echo ""

# Instalar PostgreSQL 15
echo "2. Instalando PostgreSQL 15..."
apt-get install -y postgresql-15 postgresql-client-15
systemctl start postgresql
systemctl enable postgresql
echo "   ✓ PostgreSQL 15 instalado y ejecutándose"
echo ""

# Crear usuario odoo en PostgreSQL
echo "3. Configurando usuario de PostgreSQL..."
su - postgres -c "createuser -s odoo" 2>/dev/null || echo "   (Usuario odoo ya existe)"
echo "   ✓ Usuario odoo configurado en PostgreSQL"
echo ""

# Configurar PostgreSQL para conexión local
echo "4. Configurando autenticación de PostgreSQL..."
PG_HBA="/etc/postgresql/15/main/pg_hba.conf"
# Backup del archivo original
cp $PG_HBA ${PG_HBA}.backup

# Asegurar que las conexiones locales usen 'trust'
sed -i 's/^local.*all.*postgres.*peer/local   all             postgres                                peer/' $PG_HBA
sed -i 's/^local.*all.*all.*peer/local   all             all                                     trust/' $PG_HBA

systemctl restart postgresql
echo "   ✓ PostgreSQL configurado para conexiones locales"
echo ""

# Instalar dependencias del sistema
echo "5. Instalando dependencias del sistema..."
apt-get install -y \
    python3 \
    python3-pip \
    python3-dev \
    python3-venv \
    python3-wheel \
    libxml2-dev \
    libxslt1-dev \
    libldap2-dev \
    libsasl2-dev \
    libtiff5-dev \
    libjpeg-dev \
    libopenjp2-7-dev \
    zlib1g-dev \
    libfreetype6-dev \
    liblcms2-dev \
    libwebp-dev \
    libharfbuzz-dev \
    libfribidi-dev \
    libxcb1-dev \
    libpq-dev \
    libssl-dev \
    libffi-dev \
    build-essential \
    git \
    wget \
    node-less \
    npm \
    dnsutils \
    curl

echo "   ✓ Dependencias del sistema instaladas"
echo ""

# Instalar wkhtmltopdf
echo "6. Instalando wkhtmltopdf..."
WKHTMLTOX_VERSION="0.12.6.1-3"
WKHTMLTOX_DEB="wkhtmltox_${WKHTMLTOX_VERSION}.bookworm_amd64.deb"

if [ ! -f /usr/local/bin/wkhtmltopdf ]; then
    cd /tmp
    wget -q https://github.com/wkhtmltopdf/packaging/releases/download/${WKHTMLTOX_VERSION}/${WKHTMLTOX_DEB}
    apt-get install -y ./${WKHTMLTOX_DEB}
    rm ${WKHTMLTOX_DEB}
    echo "   ✓ wkhtmltopdf instalado"
else
    echo "   ✓ wkhtmltopdf ya está instalado"
fi
echo ""

# Crear usuario del sistema para Odoo
echo "7. Creando usuario del sistema 'odoo'..."
adduser --system --home=/opt/odoo --group odoo 2>/dev/null || echo "   (Usuario odoo ya existe)"
echo "   ✓ Usuario del sistema configurado"
echo ""

# Crear estructura de directorios
echo "8. Creando estructura de directorios..."
mkdir -p /opt/odoo/{dev,test,prod}
mkdir -p /var/log/odoo
chown -R odoo:odoo /opt/odoo
chown -R odoo:odoo /var/log/odoo
echo "   ✓ Directorios creados"
echo ""

# Clonar Odoo 18 desde GitHub
echo "9. Clonando Odoo 18 desde GitHub..."
if [ ! -d /opt/odoo/odoo18 ]; then
    su - odoo -s /bin/bash -c "git clone https://www.github.com/odoo/odoo --depth 1 --branch 18.0 /opt/odoo/odoo18"
    echo "   ✓ Odoo 18 clonado exitosamente"
else
    echo "   ✓ Odoo 18 ya existe"
fi
echo ""

# Corregir requirements.txt - cambiar cbor2==5.4.2 a cbor2==5.6.4
echo "10. Corrigiendo requirements.txt (cbor2 version)..."
sed -i 's/cbor2==5.4.2/cbor2==5.6.4/' /opt/odoo/odoo18/requirements.txt
echo "   ✓ requirements.txt corregido (cbor2==5.6.4)"
echo ""

# Crear entorno virtual
echo "11. Creando entorno virtual de Python..."
if [ ! -d /opt/odoo/venv ]; then
    su - odoo -s /bin/bash -c "python3 -m venv /opt/odoo/venv"
    echo "   ✓ Entorno virtual creado"
else
    echo "   ✓ Entorno virtual ya existe"
fi
echo ""

# Instalar dependencias de Python
echo "12. Instalando dependencias de Python (esto puede tardar varios minutos)..."
su - odoo -s /bin/bash -c "/opt/odoo/venv/bin/pip install --upgrade pip setuptools wheel"
su - odoo -s /bin/bash -c "/opt/odoo/venv/bin/pip install -r /opt/odoo/odoo18/requirements.txt"
echo "   ✓ Dependencias de Python instaladas"
echo ""

# Forzar instalación de gevent 24.2.1 (versión compatible)
echo "13. Instalando gevent 24.2.1 (versión compatible)..."
su - odoo -s /bin/bash -c "/opt/odoo/venv/bin/pip install --force-reinstall gevent==24.2.1"
echo "   ✓ gevent 24.2.1 instalado"
echo ""

# Parchear gevent para evitar problemas con pkg_resources
echo "14. Aplicando parche a gevent/events.py..."
GEVENT_EVENTS="/opt/odoo/venv/lib/python3.11/site-packages/gevent/events.py"

if [ -f "$GEVENT_EVENTS" ]; then
    # Crear backup
    cp "$GEVENT_EVENTS" "${GEVENT_EVENTS}.backup"

    # Aplicar parche: comentar import de pkg_resources y crear función dummy
    cat > /tmp/gevent_patch.py << 'PYTHON_SCRIPT'
import sys

file_path = sys.argv[1]
with open(file_path, 'r') as f:
    content = f.read()

# Reemplazar la línea de importación
content = content.replace(
    'from pkg_resources import iter_entry_points',
    '# from pkg_resources import iter_entry_points  # DISABLED - causes issues\ndef iter_entry_points(*args, **kwargs): return []  # Dummy function'
)

with open(file_path, 'w') as f:
    f.write(content)

print("Parche aplicado exitosamente")
PYTHON_SCRIPT

    python3 /tmp/gevent_patch.py "$GEVENT_EVENTS"
    rm /tmp/gevent_patch.py
    echo "   ✓ Parche de gevent aplicado"
else
    echo "   ⚠ Archivo gevent/events.py no encontrado, saltando parche"
fi
echo ""

# Verificar instalación
echo "15. Verificando instalación..."
PYTHON_VERSION=$(su - odoo -s /bin/bash -c "/opt/odoo/venv/bin/python --version")
PIP_VERSION=$(su - odoo -s /bin/bash -c "/opt/odoo/venv/bin/pip --version" | cut -d' ' -f2)
ODOO_VERSION=$(su - odoo -s /bin/bash -c "cd /opt/odoo/odoo18 && git describe --tags")

echo "   Python: $PYTHON_VERSION"
echo "   Pip: $PIP_VERSION"
echo "   Odoo: $ODOO_VERSION"
echo ""

echo "=========================================="
echo "INSTALACIÓN BASE COMPLETADA"
echo "=========================================="
echo ""
echo "Resumen:"
echo "  ✓ PostgreSQL 15 instalado y configurado"
echo "  ✓ Usuario odoo creado en PostgreSQL y sistema"
echo "  ✓ Dependencias del sistema instaladas"
echo "  ✓ wkhtmltopdf instalado"
echo "  ✓ Odoo 18 clonado desde GitHub"
echo "  ✓ Entorno virtual creado"
echo "  ✓ Dependencias de Python instaladas"
echo "  ✓ Parche de gevent aplicado"
echo ""
echo "Siguiente paso:"
echo "  sudo bash 02_CONFIGURAR_AMBIENTES.sh"
echo ""
