# Instalación Automatizada de Odoo 18 Multi-Ambiente

Sistema completo de instalación y configuración de Odoo 18 Community Edition con PostgreSQL 15, diseñado para desplegar 3 ambientes independientes (Desarrollo, Testing, Producción) en un servidor Debian 12.

## 🚀 Características

- ✅ **Odoo 18 Community Edition** - Última versión estable
- ✅ **PostgreSQL 15** - Base de datos optimizada
- ✅ **3 Ambientes Aislados** - Dev, Test, Prod completamente separados
- ✅ **Nginx Reverse Proxy** - Seguridad y rendimiento
- ✅ **SSL Automático** - Certificados Let's Encrypt con renovación automática
- ✅ **Systemd Services** - Inicio automático y gestión de servicios
- ✅ **Todas las Correcciones Aplicadas** - cbor2, gevent, zope.interface, etc.
- ✅ **Seguridad Mejorada** - Puertos protegidos, firewall configurado

## 📋 Requisitos

- **Sistema Operativo:** Debian 12 (Bookworm)
- **RAM:** Mínimo 2 GB (recomendado 4 GB)
- **Disco:** Mínimo 20 GB
- **Acceso:** Root o sudo
- **Dominios:** 3 dominios configurados apuntando al servidor
- **Firewall VPS:** Puertos 22, 80, 443 abiertos

## 📦 Contenido del Repositorio

### Scripts Principales

| Script | Descripción | Tiempo |
|--------|-------------|--------|
| `00_LIMPIAR_TODO.sh` | Limpia instalación completa del sistema | 1 min |
| `01_INSTALAR_BASE.sh` | Instala PostgreSQL, Odoo y dependencias | 10-15 min |
| `02_CONFIGURAR_AMBIENTES.sh` | Configura los 3 ambientes | 1 min |
| `03_CREAR_SERVICIOS.sh` | Crea servicios systemd | 2 min |
| `04_CONFIGURAR_NGINX.sh` | Configura Nginx reverse proxy | 1 min |
| `05_INSTALAR_SSL.sh` | Instala certificados SSL | 2-3 min |
| `06_VERIFICAR_INSTALACION.sh` | Verifica la instalación completa | 1 min |
| **`INSTALAR_TODO.sh`** | **Script maestro - ejecuta todo** | **15-25 min** |

### Scripts de Corrección (opcional)

| Script | Uso |
|--------|-----|
| `CORREGIR_PUERTOS.sh` | Corrige conflictos de puertos en instalación existente |
| `CORREGIR_DB_FILTER.sh` | Corrige configuración de filtro de base de datos |

### Documentación

| Archivo | Contenido |
|---------|-----------|
| `README.md` | Documentación completa de uso |
| `ARQUITECTURA_PROYECTO.txt` | Arquitectura técnica detallada |
| `INICIO_RAPIDO.txt` | Guía rápida de instalación |
| `RESUMEN_FINAL.txt` | Resumen de instalación y verificaciones |
| `CORRECCIONES_APLICADAS.txt` | Historial de correcciones |

## 🔧 Instalación Rápida

### Paso 1: Clonar el repositorio

```bash
cd /home/root29
git clone https://github.com/TU_USUARIO/odoo18-multi-ambiente.git
cd odoo18-multi-ambiente
```

### Paso 2: Dar permisos de ejecución

```bash
chmod +x *.sh
```

### Paso 3: Ejecutar instalación completa

```bash
# Opción A: Instalación automática (recomendado)
sudo bash INSTALAR_TODO.sh

# Opción B: Paso a paso
sudo bash 01_INSTALAR_BASE.sh
sudo bash 02_CONFIGURAR_AMBIENTES.sh
sudo bash 03_CREAR_SERVICIOS.sh
sudo bash 04_CONFIGURAR_NGINX.sh
sudo bash 05_INSTALAR_SSL.sh
sudo bash 06_VERIFICAR_INSTALACION.sh
```

### Paso 4: Ver contraseñas maestras

```bash
sudo cat /opt/odoo/MASTER_PASSWORDS.txt
```

### Paso 5: Acceder a Odoo

- **Desarrollo:** https://dev.tudominio.com
- **Testing:** https://test.tudominio.com
- **Producción:** https://prod.tudominio.com

## 🏗️ Arquitectura

```
Internet → Firewall VPS → UFW → Nginx:443 (SSL) → Odoo (localhost:806x) → PostgreSQL
                                    ↓
                    ┌───────────────┼───────────────┐
                    ↓               ↓               ↓
                 Dev:8069       Test:8070       Prod:8071
                 LP:8072        LP:8073         LP:8074
```

### Puertos y Servicios

| Servicio | Puerto | Binding | Acceso |
|----------|--------|---------|--------|
| SSH | 22 | 0.0.0.0 | Externo |
| HTTP | 80 | 0.0.0.0 | Externo (redirect HTTPS) |
| HTTPS | 443 | 0.0.0.0 | Externo |
| Odoo Dev | 8069 | 127.0.0.1 | Solo Nginx |
| Odoo Test | 8070 | 127.0.0.1 | Solo Nginx |
| Odoo Prod | 8071 | 127.0.0.1 | Solo Nginx |
| PostgreSQL | Socket | Local | Solo Odoo |

## 🔒 Seguridad

- **Capas de Firewall:** VPS + UFW local
- **SSL/TLS:** Certificados Let's Encrypt con renovación automática
- **Odoo Protegido:** Solo accesible via Nginx (127.0.0.1)
- **PostgreSQL:** Unix Socket, sin acceso remoto
- **Contraseñas Únicas:** Master password diferente por ambiente
- **Filtrado de BD:** Por dominio automático

## 📝 Configuración de Ambientes

| Ambiente | URL | Puerto | Workers | Log Level | Base de Datos |
|----------|-----|--------|---------|-----------|---------------|
| Desarrollo | dev.dominio.com | 8069 | 2 | info | nombre_dominio_dev |
| Testing | test.dominio.com | 8070 | 2 | info | nombre_dominio_test |
| Producción | prod.dominio.com | 8071 | 4 | warn | nombre_dominio_prod |

## 🛠️ Comandos Útiles

### Ver estado de servicios
```bash
sudo systemctl status odoo-dev
sudo systemctl status odoo-test
sudo systemctl status odoo-prod
```

### Reiniciar servicios
```bash
sudo systemctl restart odoo-dev
sudo systemctl restart odoo-test
sudo systemctl restart odoo-prod
```

### Ver logs en tiempo real
```bash
sudo journalctl -u odoo-dev -f
sudo tail -f /var/log/odoo/odoo-dev.log
```

### Verificar puertos
```bash
ss -tlnp | grep -E ':(8069|8070|8071)'
```

### Ver certificados SSL
```bash
sudo certbot certificates
```

## 🔄 Correcciones Aplicadas

Este sistema incluye soluciones para problemas comunes:

- ✅ **cbor2:** Actualizado de 5.4.2 a 5.6.4 (compatible Python 3.11)
- ✅ **gevent:** Parche aplicado para evitar problemas con pkg_resources
- ✅ **zope.interface:** Solución a problemas de entry points
- ✅ **PostgreSQL:** Configurado para Unix Socket seguro
- ✅ **db_filter:** Configurado como `^%d$` para filtrado por dominio
- ✅ **list_db:** Habilitado para gestión de bases de datos
- ✅ **Puertos:** Sin conflictos entre ambientes (8072, 8073, 8074)
- ✅ **dnsutils:** Instalado automáticamente

## 🗂️ Estructura de Archivos

```
/opt/odoo/
├── odoo18/                    # Código fuente de Odoo
├── venv/                      # Entorno virtual Python
├── dev/odoo.conf              # Config desarrollo
├── test/odoo.conf             # Config testing
├── prod/odoo.conf             # Config producción
└── MASTER_PASSWORDS.txt       # Contraseñas maestras

/var/log/odoo/
├── odoo-dev.log
├── odoo-test.log
└── odoo-prod.log

/etc/systemd/system/
├── odoo-dev.service
├── odoo-test.service
└── odoo-prod.service

/etc/nginx/sites-available/
├── odoo-dev
├── odoo-test
└── odoo-prod
```

## 🐛 Troubleshooting

### Servicio no inicia
```bash
sudo journalctl -u odoo-dev -n 100
sudo tail -f /var/log/odoo/odoo-dev.log
```

### Puerto en uso
```bash
sudo ss -tlnp | grep :8069
sudo systemctl restart odoo-dev
```

### No accesible desde web
1. Verificar Nginx: `sudo systemctl status nginx`
2. Verificar DNS: `dig dev.dominio.com`
3. Verificar firewall: `sudo ufw status`
4. Verificar firewall del proveedor VPS

### Error de SSL
```bash
sudo certbot renew
sudo systemctl restart nginx
```

## 📚 Documentación Adicional

- [Odoo 18 Documentation](https://www.odoo.com/documentation/18.0/)
- [PostgreSQL 15 Documentation](https://www.postgresql.org/docs/15/)
- [Nginx Documentation](https://nginx.org/en/docs/)
- [Let's Encrypt Documentation](https://letsencrypt.org/docs/)

## 🤝 Contribuciones

Las contribuciones son bienvenidas. Por favor:

1. Fork el proyecto
2. Crea una rama para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la rama (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la Licencia MIT. Ver archivo `LICENSE` para más detalles.

## ✨ Autor

**Boson Innovation**
- Desarrollado para instalación multi-ambiente de Odoo 18
- Fecha: Febrero 2026

## 🙏 Agradecimientos

- Odoo Community por el excelente ERP
- PostgreSQL Team
- Nginx Team
- Let's Encrypt / Certbot

---

**⭐ Si este proyecto te fue útil, dale una estrella en GitHub!**
