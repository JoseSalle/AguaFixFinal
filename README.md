# AguaFix API

API en NestJS para registrar reportes de fugas de agua en la vía pública. Usa PostgreSQL con
TypeORM (migraciones, `synchronize: false`), guarda las fotos en S3 y avisa por correo con
nodemailer.

## Integrantes

- José Alberto Vargas Chavez
- César Alberto Cázares Chaván

## Endpoints

| Método | Ruta | Descripción |
|---|---|---|
| GET | `/` | Health check |
| POST | `/auth/register` | Registro (`name`, `email`, `password`, `isNotificationEnabled`) |
| POST | `/auth/login` | Login (`email`, `password`), responde con el id del usuario |
| GET | `/users` | Lista de usuarios (sin contraseña) |
| POST | `/reports` | Crea un reporte (multipart: `address`, `description`, `severity`, `reporterPhone` y el archivo `photo`), responde con `photoUrl` |
| GET | `/reports` | Lista de reportes con su `photoUrl` |

## Desarrollo local

```bash
cp .env.example .env   # llenar valores reales
npm ci
npm run start:dev
```

En local el SDK de AWS lee `AWS_ACCESS_KEY_ID` y `AWS_SECRET_ACCESS_KEY` del `.env`. En la EC2 no
hacen falta: usa el rol IAM de la instancia.

## Docker

```bash
docker compose up -d   # API en http://localhost (puerto 80 -> 3000)
```

La imagen se publica en Docker Hub como `<DOCKER_USER>/agua-fix-api:latest`.

## Despliegue continuo

`.github/workflows/docker-publish.yml` se ejecuta en cada push a `main`:

1. `build-and-push`: login en Docker Hub, construye la imagen y la publica con el tag `latest`.
2. `deploy`: entra por SSH a la EC2 como `ubuntu` y ejecuta
   `cd /opt/aguafix && docker compose pull && docker compose up -d`.

Secrets del repositorio: `DOCKER_USER`, `DOCKER_PASSWORD`, `EC2_HOST` (hostname de No-IP) y
`EC2_SSH_KEY` (llave privada con finales de línea LF).

La infraestructura (EC2, S3, IAM, No-IP) está en la carpeta [`infra/`](infra/) de este repositorio (Terraform).
