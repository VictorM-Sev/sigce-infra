# SIGCE Infra - Nginx reverse proxy

<<<<<<< HEAD
Repositorio de infraestructura para publicar SIGCE mediante Coolify. Este recurso contiene únicamente Nginx; PostgreSQL, frontend y backend se despliegan como recursos separados en Coolify.

## Arquitectura

```text
Internet
   |
   | HTTPS :443
   v
Coolify Proxy (Traefik: certificado TLS y entrada pública)
   |
   | HTTP interno :80
   v
Nginx (este repositorio)
   |-- /api/v1/*  --> sigce-api:4000  (NestJS)
   `-- /*         --> sigce-web:3000  (Next.js)
                         |
                         `-- Backend también accesible por la red interna

Backend --> PostgreSQL:5432
```

> Coolify/Traefik continúa siendo el proxy de entrada público. No desactives el proxy de Coolify ni publiques el puerto 80/443 de este contenedor en el host. Nginx es el proxy inverso interno de SIGCE.

## Requisitos previos en Coolify

1. El servidor debe tener Coolify operativo y su red Docker compartida `coolify` disponible.
2. El backend debe estar desplegado en la misma red y tener el alias de red `sigce-api`, escuchando en el puerto interno `4000`.
3. El frontend debe estar desplegado en la misma red y tener el alias de red `sigce-web`, escuchando en el puerto interno `3000`.
4. Los tres recursos deben poder comunicarse por la red `coolify`. No utilices las IP internas de los contenedores: pueden cambiar durante un redeploy.

En este repositorio se asumen los alias `sigce-api` y `sigce-web`. Si tus recursos usan otros alias, cambia estas dos líneas en `nginx/default.conf`:

```nginx
set $sigce_frontend sigce-web:3000;
set $sigce_backend  sigce-api:4000;
```

## Desplegar en Coolify

1. Sube este directorio a un repositorio Git de GitHub, por ejemplo `sigce-infra`.
2. En Coolify entra al proyecto y al entorno `production`.
3. Selecciona **New Resource → Docker Compose** y conecta el repositorio `sigce-infra`.
4. Selecciona la rama de producción (por ejemplo `main`).
5. Configura el directorio base como `/` y el archivo Compose como `/docker-compose.yml`.
6. Verifica que Coolify despliegue el servicio `nginx` y que el puerto interno expuesto sea `80`.
7. Asigna el dominio público al servicio `nginx`, por ejemplo `https://sigce.tudominio.com`. Coolify/Traefik debe encargarse del certificado TLS.
8. Despliega Nginx después de que frontend y backend estén activos y sus alias de red estén configurados.

No agregues `ports: "80:80"` ni `ports: "443:443"` a este Compose. El proxy de Coolify necesita administrar esos puertos en el host.

## Rutas

| Solicitud pública | Destino interno |
|---|---|
| `/` y demás páginas | `sigce-web:3000` |
| `/api/v1` | `sigce-api:4000` |
| `/api/v1/*` | `sigce-api:4000` |

La configuración conserva el prefijo `/api/v1`, que coincide con el `API_PREFIX=api/v1` del backend incluido en el repositorio de SIGCE.

## Variables de frontend relacionadas

En el recurso frontend, utiliza `NEXT_PUBLIC_USE_MOCKS=false` como argumento de compilación para producción.

El frontend incluido en SIGCE define `API_URL` en `next.config.ts` para su regla de rewrites. Si el servidor Next.js necesita llamar al backend directamente a través de esa regla, configura `API_URL=http://sigce-api:4000` como argumento de compilación. Las solicitudes del navegador a `/api/v1/*` que entren por el dominio público serán dirigidas por Nginx directamente al backend.

## Verificación

Desde un equipo que pueda acceder al dominio:

```bash
# Frontend
curl -I https://sigce.tudominio.com/

# API: health
curl -i https://sigce.tudominio.com/api/v1/health

# API: readiness (incluye comprobación de PostgreSQL)
curl -i https://sigce.tudominio.com/api/v1/ready
```

Respuestas esperadas: HTTP `200`. El endpoint `/api/v1/ready` debe devolver un estado `ready` y `database: up` cuando PostgreSQL esté disponible.

En el servidor Linux puedes inspeccionar el contenedor y sus logs desde Docker:

```bash
docker ps
docker logs --tail 100 NOMBRE_O_ID_DEL_CONTENEDOR_NGINX
```

## Notas de seguridad y operación

- No expongas PostgreSQL ni los puertos internos 3000/4000 directamente a Internet.
- Mantén el puerto 80/443 del host bajo el control del proxy de Coolify.
- Guarda secretos en las variables de entorno de Coolify; no los subas a Git.
- El healthcheck `/nginx-health` comprueba Nginx sin depender de que los servicios de aplicación estén disponibles.
- Nginx utiliza el DNS interno de Docker (`127.0.0.11`) para volver a resolver los alias tras recrearse los contenedores.
- Este repositorio no configura almacenamiento S3, correo ni PostgreSQL; esos servicios se gestionan por separado.
=======
Este repositorio despliega Nginx como proxy inverso interno de SIGCE mediante Coolify.

## Estructura

```text
sigce-infra/
├── Dockerfile
├── docker-compose.yml
└── nginx/
    └── default.conf
```

## ¿Por qué se utiliza Dockerfile?

La configuración `nginx/default.conf` se copia dentro de la imagen durante la compilación. Esto evita el bind mount de un archivo del repositorio en tiempo de ejecución, que puede fallar en Coolify cuando el archivo no está presente en la ruta esperada del servidor.

## Requisitos

- La red Docker externa `coolify` debe existir.
- El frontend debe compartir esa red y tener el alias `sigce-web`, escuchando en `3000`.
- El backend debe compartir esa red y tener el alias `sigce-api`, escuchando en `4000`.
- No publicar los puertos 80/443 de este contenedor en el host. Coolify/Traefik administra la entrada pública y HTTPS.

## Configuración en Coolify

1. Sube el contenido de esta carpeta a la raíz del repositorio Git.
2. En Coolify crea un recurso Docker Compose y conecta el repositorio.
3. Configura la rama correcta.
4. Base Directory: `/`.
5. Docker Compose Location: `/docker-compose.yml`.
6. Expón el puerto interno `80` y asigna el dominio al servicio `nginx`.
7. Despliega después de que frontend y backend estén activos y tengan los alias requeridos.

## Enrutamiento

- `/` y el resto de rutas web se envían a `sigce-web:3000`.
- `/api/v1` y `/api/v1/*` se envían a `sigce-api:4000`.

## Verificación

```bash
curl -I https://sigce.tudominio.com/
curl -i https://sigce.tudominio.com/api/v1/health
curl -i https://sigce.tudominio.com/api/v1/ready
```

Cambia `sigce.tudominio.com` por el dominio real configurado en Coolify.
>>>>>>> correction
