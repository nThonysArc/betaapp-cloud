# Cambios a aplicar en los repositorios existentes (Pasos 1 a 3 de la guia)

Se hacen DENTRO de `app/backend` y `app/frontend` (despues de agregarlos como submodulos), se hace commit
y push en cada repo, y luego en este repo: `git add app && git commit -m "chore: actualizar submodulos"`.

## BACKEND

### 1) pom.xml — agregar dentro de <dependencies>
```xml
<dependency>
    <groupId>io.micrometer</groupId>
    <artifactId>micrometer-registry-prometheus</artifactId>
</dependency>
```

### 2) src/main/resources/application.yml — reemplazar el bloque `management:` por:
```yaml
management:
  endpoints:
    web:
      exposure:
        include: ${MANAGEMENT_ENDPOINTS_EXPOSURE:health,info}
  endpoint:
    health:
      show-details: never
      probes:
        enabled: true
  metrics:
    tags:
      application: ${spring.application.name}
    distribution:
      percentiles-histogram:
        "[http.server.requests]": true
```

### 3) src/main/resources/application-prod.yml — agregar al final:
```yaml
springdoc:
  api-docs:
    enabled: false
  swagger-ui:
    enabled: false
```

### 4) src/main/java/pe/betaagroindustrial/avance/config/SecurityConfig.java
En el arreglo PUBLIC_ENDPOINTS (donde estan "/actuator/health", "/swagger-ui/**", "/v3/api-docs/**") agregar:
```java
"/actuator/health/**",
"/actuator/prometheus",
```

### 5) Dockerfile del backend
En la etapa final, agregar `curl` a la linea del apt-get y, antes de ENTRYPOINT, el HEALTHCHECK:
```dockerfile
RUN apt-get update \
 && apt-get install -y --no-install-recommends fontconfig fonts-dejavu-core curl \
 && rm -rf /var/lib/apt/lists/*

HEALTHCHECK --interval=15s --timeout=3s --start-period=90s --retries=3 CMD curl -fsS http://localhost:8080/actuator/health | grep -q UP || exit 1
```

### 6) Dejar de versionar el .env (PowerShell o Git Bash, dentro de app/backend)
```
git rm --cached .env
echo .env >> .gitignore
git add .gitignore
git commit -m "chore(security): stop tracking .env"
git push
```
Luego rotar el JWT_SECRET en Railway si ese valor se uso alli.

## FRONTEND

### Dockerfile — al final, despues de EXPOSE 8080:
```dockerfile
HEALTHCHECK --interval=15s --timeout=3s --start-period=10s --retries=3 CMD wget -qO- http://localhost:8080/index.html > /dev/null || exit 1
```
