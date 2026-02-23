#!/bin/bash

# Script Maestro: Instalación Completa de Odoo 18
# Ejecuta todos los scripts de instalación en orden
# Ejecutar con: sudo bash INSTALAR_TODO.sh

if [ "$EUID" -ne 0 ]; then
    echo "Este script debe ejecutarse con sudo"
    exit 1
fi

# Colores para output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

clear

echo "=========================================="
echo "  INSTALACIÓN COMPLETA DE ODOO 18"
echo "  con 3 ambientes: Dev, Test, Prod"
echo "=========================================="
echo ""
echo "Este script ejecutará los siguientes pasos:"
echo ""
echo "  1. Instalación base (PostgreSQL, Odoo, dependencias)"
echo "  2. Configuración de ambientes (dev, test, prod)"
echo "  3. Creación de servicios systemd"
echo "  4. Configuración de Nginx como reverse proxy"
echo "  5. Instalación de certificados SSL (Let's Encrypt)"
echo "  6. Verificación final de la instalación"
echo ""
echo -e "${YELLOW}ADVERTENCIA: Este proceso puede tardar 15-30 minutos${NC}"
echo ""
read -p "¿Deseas continuar? (s/N): " continuar

if [ "$continuar" != "s" ] && [ "$continuar" != "S" ]; then
    echo "Instalación cancelada."
    exit 0
fi

# Función para ejecutar script con manejo de errores
ejecutar_script() {
    local script=$1
    local nombre=$2

    echo ""
    echo -e "${BLUE}=========================================="
    echo -e "Ejecutando: $nombre"
    echo -e "==========================================${NC}"
    echo ""

    if [ -f "$script" ]; then
        bash "$script"
        if [ $? -eq 0 ]; then
            echo -e "${GREEN}✓ $nombre completado exitosamente${NC}"
            return 0
        else
            echo -e "${RED}✗ Error en $nombre${NC}"
            echo -e "${YELLOW}¿Deseas continuar con la siguiente etapa? (s/N)${NC}"
            read -p "> " continuar_error
            if [ "$continuar_error" != "s" ] && [ "$continuar_error" != "S" ]; then
                echo "Instalación detenida."
                exit 1
            fi
            return 1
        fi
    else
        echo -e "${RED}✗ Script no encontrado: $script${NC}"
        exit 1
    fi
}

# Timestamp de inicio
INICIO=$(date +%s)

# Ejecutar scripts en orden
ejecutar_script "/home/root29/01_INSTALAR_BASE.sh" "Instalación Base"
ejecutar_script "/home/root29/02_CONFIGURAR_AMBIENTES.sh" "Configuración de Ambientes"
ejecutar_script "/home/root29/03_CREAR_SERVICIOS.sh" "Creación de Servicios"
ejecutar_script "/home/root29/04_CONFIGURAR_NGINX.sh" "Configuración de Nginx"

# Preguntar si se desea instalar SSL
echo ""
echo -e "${YELLOW}=========================================="
echo -e "Instalación de Certificados SSL"
echo -e "==========================================${NC}"
echo ""
echo "Para instalar certificados SSL, es necesario que:"
echo "  1. Los dominios estén correctamente configurados en DNS"
echo "  2. Los dominios apunten a la IP pública de este servidor"
echo "  3. El puerto 80 esté abierto en el firewall"
echo ""
read -p "¿Deseas instalar certificados SSL ahora? (s/N): " instalar_ssl

if [ "$instalar_ssl" = "s" ] || [ "$instalar_ssl" = "S" ]; then
    ejecutar_script "/home/root29/05_INSTALAR_SSL.sh" "Instalación de SSL"
else
    echo -e "${YELLOW}Saltando instalación de SSL.${NC}"
    echo "Puedes instalarlo más tarde ejecutando:"
    echo "  sudo bash /home/root29/05_INSTALAR_SSL.sh"
fi

# Verificación final
ejecutar_script "/home/root29/06_VERIFICAR_INSTALACION.sh" "Verificación Final"

# Timestamp de fin
FIN=$(date +%s)
DURACION=$((FIN - INICIO))
MINUTOS=$((DURACION / 60))
SEGUNDOS=$((DURACION % 60))

echo ""
echo -e "${GREEN}=========================================="
echo -e "INSTALACIÓN COMPLETADA"
echo -e "==========================================${NC}"
echo ""
echo "Tiempo total: ${MINUTOS}m ${SEGUNDOS}s"
echo ""
echo -e "${BLUE}Próximos pasos:${NC}"
echo ""
echo "1. Ver las contraseñas maestras:"
echo "   sudo cat /opt/odoo/MASTER_PASSWORDS.txt"
echo ""
echo "2. Acceder a Odoo:"
if [ "$instalar_ssl" = "s" ] || [ "$instalar_ssl" = "S" ]; then
    echo "   - https://dev.bosoninnovation.com"
    echo "   - https://test.bosoninnovation.com"
    echo "   - https://prod.bosoninnovation.com"
else
    echo "   - http://dev.bosoninnovation.com"
    echo "   - http://test.bosoninnovation.com"
    echo "   - http://prod.bosoninnovation.com"
fi
echo ""
echo "3. Crear tu primera base de datos en Odoo"
echo ""
echo "4. Comandos útiles:"
echo "   - Ver estado:  sudo systemctl status odoo-dev"
echo "   - Reiniciar:   sudo systemctl restart odoo-dev"
echo "   - Ver logs:    sudo journalctl -u odoo-dev -f"
echo ""
echo -e "${GREEN}¡Instalación exitosa!${NC}"
echo ""
