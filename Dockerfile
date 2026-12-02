FROM nginx:1.30.8-alpine
COPY site/index.html /usr/share/nginx/html/index.html