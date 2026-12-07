# Diseno de red (SIMULADO - no desplegado)

VPC 10.40.0.0/16 en 2 zonas de disponibilidad.

| Subred | CIDR | Contenido | Ruta |
|---|---|---|---|
| Publica | 10.40.1.0/24 | Balanceador HTTPS, frontend, NAT | 0.0.0.0/0 -> Internet Gateway |
| Privada de aplicacion | 10.40.2.0/24 | Backend Spring Boot | Salida por NAT; entrada solo desde sg-web |
| Privada de datos | 10.40.3.0/24 | PostgreSQL 16 | Solo trafico local; sin IP publica |

Security Groups: sg-web 443 <- 0.0.0.0/0; sg-api 8080 <- sg-web; sg-db 5432 <- sg-api.

Estado: SIMULADO. En Railway la red la gestiona el proveedor. En Docker Compose se demuestra la
segmentacion con las redes publica, app, datos (internal) y observ.
