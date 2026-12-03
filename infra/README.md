# AguaFix Infra

Infraestructura de AguaFix con Terraform: EC2 (Ubuntu 24.04) con Docker que levanta la API
(`<docker_user>/agua-fix-api:latest`) y PostgreSQL con compose, bucket S3 para las fotos, rol IAM
para subirlas sin llaves, security group (22 y 80), key pair y dominio No-IP actualizado al arrancar.

## Requisitos
- Terraform >= 1.6 y AWS CLI configurado (`aws configure`) con permisos de EC2, S3 e IAM.
- Hostname creado en [noip.com](https://www.noip.com).
- Llave SSH: `ssh-keygen -t ed25519 -f ~/.ssh/aguafix -N ""`.
- Imagen `agua-fix-api` publica en Docker Hub.

## Uso
```bash
cd infra
cp terraform.tfvars.example terraform.tfvars   # llenar valores reales
terraform init
terraform plan
terraform apply
```

Outputs: `public_ip`, `api_url` (dominio No-IP), `ssh_command`, `bucket_name`.
La API responde en `api_url` unos minutos despues del apply (instalacion de Docker y pull de la imagen).
Log del arranque en la EC2: `sudo cat /var/log/cloud-init-output.log`.

## Secrets para el repo de la API (GitHub Actions)
| Secret | Valor |
|---|---|
| `EC2_HOST` | hostname de No-IP |
| `EC2_SSH_KEY` | contenido de `~/.ssh/aguafix` (finales de linea LF) |

El workflow entra como `ubuntu` y ejecuta `cd /opt/aguafix && docker compose pull && docker compose up -d`.

## Destruir
```bash
terraform destroy
```

Nunca subir `terraform.tfvars`, `*.tfstate` ni llaves SSH.
