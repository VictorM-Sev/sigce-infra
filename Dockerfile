FROM nginx:1.28-alpine

# Copia la configuración de Nginx dentro de la imagen durante el build.
# Así evitamos montar un archivo del repositorio como bind mount en runtime.
COPY nginx/default.conf /etc/nginx/conf.d/default.conf
