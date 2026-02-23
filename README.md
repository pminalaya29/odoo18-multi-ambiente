# Instalación de Odoo 18 Community - Multi Ambiente

Sistema completo de instalación de Odoo 18 con PostgreSQL 15 para 3 ambientes (Desarrollo, Testing, Producción).

## Características

- ✅ Odoo 18 Community Edition
- ✅ PostgreSQL 15
- ✅ 3 Ambientes independientes (dev, test, prod)
- ✅ Nginx como reverse proxy
- ✅ Certificados SSL automáticos (Let's Encrypt)
- ✅ Servicios systemd para cada ambiente
- ✅ Correcciones aplicadas (cbor2, gevent, zope.interface)
- ✅ Configuración UFW incluida

## Dominios

- **Desarrollo:** dev.bosoninnovation.com
- **Testing:** test.bosoninnovation.com
- **Producción:** prod.bosoninnovation.com

## Requisitos Previos

1. **Servidor VPS con Debian 12 (Bookworm)**
2. **Mínimo 2 GB RAM** (recomendado 4 GB)
3. **Mínimo 20 GB de disco**
4. **Acceso root o sudo**
5. **Registros DNS configurados** apuntando a la IP del servidor
6. **Puertos abiertos en firewall del proveedor:**
   - 22 (SSH)
   - 80 (HTTP)
   - 443 (HTTPS)

## Instalación Rápida

### Opción 1: Instalación Automática Completa

```bash
sudo bash INSTALAR_TODO.sh
```

Este script ejecutará todo el proceso de instalación de forma automática.

---

### Opción 2: Instalación Paso a Paso

Si prefieres ejecutar cada paso manualmente:

#### Paso 1: Instalación Base
```bash
sudo bash 01_INSTALAR_BASE.sh
```
Instala:
- PostgreSQL 15
- Dependencias del sistema
- wkhtmltopdf
- Odoo 18 desde GitHub
- Entorno virtual de Python
- Correcciones de cbor2 y gevent

#### Paso 2: Configuración de Ambientes
```bash
sudo bash 02_CONFIGURAR_AMBIENTES.sh
```
Crea:
- Archivos de configuración para dev, test, prod
- Contraseñas maestras únicas para cada ambiente
- Configuración optimizada de workers

#### Paso 3: Creación de Servicios
```bash
sudo bash 03_CREAR_SERVICIOS.sh
```
Crea:
- Servicios systemd para cada ambiente
- Configuración de inicio automático
- Inicia todos los servicios

#### Paso 4: Configuración de Nginx
```bash
sudo bash 04_CONFIGURAR_NGINX.sh
```
Configura:
- Nginx como reverse proxy
- Virtual hosts para cada dominio
- Preparación para SSL

#### Paso 5: Instalación de SSL
```bash
sudo bash 05_INSTALAR_SSL.sh
```
Instala:
- Certificados SSL de Let's Encrypt
- Renovación automática
- Redirección HTTP → HTTPS

#### Paso 6: Verificación
```bash
sudo bash 06_VERIFICAR_INSTALACION.sh
```
Verifica:
- Estado de todos los servicios
- Conectividad
- Certificados SSL
- Configuración DNS

---

## Estructura de Archivos

```
/opt/odoo/
├── odoo18/                    # Código fuente de Odoo
├── venv/                      # Entorno virtual Python
├── dev/
│   └── odoo.conf             # Configuración desarrollo
├── test/
│   └── odoo.conf             # Configuración testing
├── prod/
│   └── odoo.conf             # Configuración producción
└── MASTER_PASSWORDS.txt      # Contraseñas maestras

/var/log/odoo/
├── odoo-dev.log              # Logs desarrollo
├── odoo-test.log             # Logs testing
└── odoo-prod.log             # Logs producción

/etc/systemd/system/
├── odoo-dev.service          # Servicio desarrollo
├── odoo-test.service         # Servicio testing
└── odoo-prod.service         # Servicio producción

/etc/nginx/sites-available/
├── odoo-dev                  # Config Nginx desarrollo
├── odoo-test                 # Config Nginx testing
└── odoo-prod                 # Config Nginx producción
```

## Puertos Utilizados

| Ambiente | HTTP | Longpolling | Dominio |
|----------|------|-------------|---------|
| Development | 8069 | 8072 | dev.bosoninnovation.com |
| Testing | 8070 | 8073 | test.bosoninnovation.com |
| Production | 8071 | 8074 | prod.bosoninnovation.com |

**Nota:** Los puertos solo escuchan en 127.0.0.1 (localhost). El acceso externo es a través de Nginx (puertos 80/443).

## Comandos Útiles

### Ver Estado de Servicios
```bash
sudo systemctl status odoo-dev
sudo systemctl status odoo-test
sudo systemctl status odoo-prod
```

### Reiniciar Servicios
```bash
sudo systemctl restart odoo-dev
sudo systemctl restart odoo-test
sudo systemctl restart odoo-prod
```

### Ver Logs en Tiempo Real
```bash
sudo journalctl -u odoo-dev -f
sudo tail -f /var/log/odoo/odoo-dev.log
```

### Ver Contraseñas Maestras
```bash
sudo cat /opt/odoo/MASTER_PASSWORDS.txt
```

### Verificar Puertos
```bash
ss -tlnp | grep -E ':(8069|8070|8071)'
```

### Verificar Certificados SSL
```bash
sudo certbot certificates
```

### Renovar Certificados SSL Manualmente
```bash
sudo certbot renew
```

## Configuración de Firewall (UFW)

Si UFW no tiene los puertos configurados, ejecuta:

```bash
sudo ufw allow 22/tcp    # SSH
sudo ufw allow 80/tcp    # HTTP
sudo ufw allow 443/tcp   # HTTPS
sudo ufw enable
```

**Nota:** Los puertos de Odoo (8069-8074) NO deben exponerse directamente. El acceso es solo a través de Nginx.

## Acceso a Odoo

Después de la instalación completa:

1. Abre tu navegador
2. Accede a uno de los dominios:
   - https://dev.bosoninnovation.com
   - https://test.bosoninnovation.com
   - https://prod.bosoninnovation.com
3. Verás la pantalla de creación de base de datos
4. Usa la contraseña maestra del archivo `/opt/odoo/MASTER_PASSWORDS.txt`

## Crear Base de Datos en Odoo

1. Accede al dominio correspondiente
2. Completa el formulario:
   - **Master Password:** (del archivo MASTER_PASSWORDS.txt)
   - **Database Name:** odoo_dev (o odoo_test, odoo_prod)
   - **Email:** tu correo electrónico
   - **Password:** contraseña de administrador
   - **Phone Number:** opcional
   - **Language:** Spanish (España)
   - **Country:** España
   - **Demo data:** No (para producción)
3. Haz clic en "Create database"
4. Espera 1-2 minutos mientras se crea la base de datos

## Limpieza Completa

Si necesitas empezar desde cero:

```bash
sudo bash 00_LIMPIAR_TODO.sh
```

Este script eliminará:
- Servicios de Odoo
- Usuario y directorios de Odoo
- PostgreSQL y todas las bases de datos
- Configuraciones de Nginx
- Certificados SSL
- Archivos de instalación antiguos

## Solución de Problemas

### Servicio no inicia
```bash
# Ver logs detallados
sudo journalctl -u odoo-dev -n 50

# Verificar configuración
sudo -u odoo /opt/odoo/venv/bin/python3 /opt/odoo/odoo18/odoo-bin -c /opt/odoo/dev/odoo.conf --test-enable
```

### Error de conexión a PostgreSQL
```bash
# Verificar que PostgreSQL está corriendo
sudo systemctl status postgresql

# Verificar usuario odoo en PostgreSQL
sudo -u postgres psql -c "\du"
```

### Certificado SSL no se instala
```bash
# Verificar DNS
dig +short dev.bosoninnovation.com

# Verificar que Nginx está corriendo
sudo systemctl status nginx

# Verificar puerto 80 abierto
sudo ufw status
```

### Puerto 80/443 no accesible desde internet
1. Verifica el firewall del proveedor VPS
2. Asegúrate de que los puertos estén abiertos en el panel de control
3. Contacta al soporte si es necesario

## Actualizaciones de Odoo

Para actualizar Odoo a una versión más reciente:

```bash
# Detener servicios
sudo systemctl stop odoo-dev odoo-test odoo-prod

# Actualizar código
sudo -u odoo git -C /opt/odoo/odoo18 pull

# Actualizar dependencias
sudo -u odoo /opt/odoo/venv/bin/pip install --upgrade -r /opt/odoo/odoo18/requirements.txt

# Reiniciar servicios
sudo systemctl start odoo-dev odoo-test odoo-prod
```

## Backup y Restauración

### Backup de Base de Datos
Desde la interfaz de Odoo:
1. Ve a "Gestor de bases de datos"
2. Selecciona tu base de datos
3. Haz clic en "Backup"
4. Descarga el archivo .zip

### Restauración desde interfaz
1. Ve a "Gestor de bases de datos"
2. Haz clic en "Restore"
3. Sube el archivo .zip
4. Completa el formulario

## Seguridad

### Recomendaciones:
1. ✅ Cambia las contraseñas maestras periódicamente
2. ✅ Usa contraseñas fuertes para las cuentas de administrador
3. ✅ Mantén Odoo y el sistema actualizado
4. ✅ Configura backups automáticos
5. ✅ Monitorea los logs regularmente
6. ✅ Limita el acceso SSH (cambia puerto, usa llaves SSH)
7. ✅ Configura fail2ban para prevenir ataques de fuerza bruta

## Soporte

Para problemas con:
- **Odoo:** https://www.odoo.com/documentation/18.0/
- **Nginx:** https://nginx.org/en/docs/
- **PostgreSQL:** https://www.postgresql.org/docs/15/
- **Let's Encrypt:** https://letsencrypt.org/docs/

## Información Técnica

- **Sistema Operativo:** Debian 12 (Bookworm)
- **Odoo:** 18.0 Community
- **PostgreSQL:** 15
- **Python:** 3.11
- **Nginx:** 1.22+
- **Certbot:** 2.1+

## Licencia

Este conjunto de scripts está bajo MIT License.
Odoo está bajo LGPL-3.0 License.

---

**Creado para Boson Innovation**
**Fecha:** 2026-02-22
