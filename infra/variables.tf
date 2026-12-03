variable "aws_region" {
  description = "Region de AWS donde se crea todo"
  type        = string
  default     = "us-east-1"
}

variable "instance_type" {
  description = "Tipo de instancia EC2"
  type        = string
  default     = "t3.micro"
}

variable "public_key_path" {
  description = "Ruta de la llave publica SSH que se sube como key pair"
  type        = string
  default     = "~/.ssh/aguafix.pub"
}

variable "bucket_name" {
  description = "Nombre unico global del bucket para las fotos de los reportes"
  type        = string
}

variable "docker_user" {
  description = "Usuario de Docker Hub duenio de la imagen agua-fix-api"
  type        = string
}

variable "db_user" {
  description = "Usuario de PostgreSQL"
  type        = string
  default     = "aguafix"
}

variable "db_name" {
  description = "Nombre de la base de datos"
  type        = string
  default     = "aguafix"
}

variable "db_password" {
  description = "Contrasenia de PostgreSQL"
  type        = string
  sensitive   = true

  validation {
    # docker compose interpreta $ en el .env y ' rompe el script
    condition     = !can(regex("['$]", var.db_password))
    error_message = "db_password no puede contener ' ni $."
  }
}

variable "mailer_service" {
  description = "Servicio de correo de nodemailer"
  type        = string
  default     = "Gmail"
}

variable "mailer_user" {
  description = "Correo que envia las notificaciones"
  type        = string
  sensitive   = true
}

variable "mailer_password" {
  description = "App password del correo"
  type        = string
  sensitive   = true
}

variable "maintenance_email" {
  description = "Correo que recibe los reportes nuevos"
  type        = string
  sensitive   = true
}

variable "noip_user" {
  description = "Usuario de No-IP"
  type        = string
  sensitive   = true
}

variable "noip_password" {
  description = "Contrasenia de No-IP"
  type        = string
  sensitive   = true

  validation {
    # va entre comillas simples en el curl del user_data
    condition     = !strcontains(var.noip_password, "'")
    error_message = "noip_password no puede contener '."
  }
}

variable "noip_hostname" {
  description = "Hostname creado en noip.com, por ejemplo aguafix-equipo1.ddns.net"
  type        = string
  sensitive   = true
}
