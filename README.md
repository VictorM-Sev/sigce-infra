# SIGCE Infra - Nginx reverse proxy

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
