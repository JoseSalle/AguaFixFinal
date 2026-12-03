data "aws_ami" "ubuntu" {
  most_recent = true
  owners      = ["099720109477"] # Canonical

  filter {
    name   = "name"
    values = ["ubuntu/images/hvm-ssd-gp3/ubuntu-noble-24.04-amd64-server-*"]
  }
}

resource "aws_key_pair" "aguafix" {
  key_name   = "aguafix-key"
  public_key = file(pathexpand(var.public_key_path))
}

resource "aws_security_group" "aguafix" {
  name        = "aguafix-sg"
  description = "SSH y HTTP para la API de AguaFix"

  ingress {
    description = "SSH (GitHub Actions y administracion)"
    from_port   = 22
    to_port     = 22
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  ingress {
    description = "HTTP de la API"
    from_port   = 80
    to_port     = 80
    protocol    = "tcp"
    cidr_blocks = ["0.0.0.0/0"]
  }

  # Terraform quita la salida por defecto de AWS; sin esto no hay Docker Hub, No-IP, S3 ni correo
  egress {
    description = "Salida a internet"
    from_port   = 0
    to_port     = 0
    protocol    = "-1"
    cidr_blocks = ["0.0.0.0/0"]
  }
}

# ---------- S3: fotos de los reportes ----------

resource "aws_s3_bucket" "fotos" {
  bucket        = var.bucket_name
  force_destroy = true
}

resource "aws_s3_bucket_public_access_block" "fotos" {
  bucket                  = aws_s3_bucket.fotos.id
  block_public_acls       = true
  ignore_public_acls      = true
  block_public_policy     = false
  restrict_public_buckets = false
}

resource "aws_s3_bucket_policy" "fotos_publicas" {
  bucket     = aws_s3_bucket.fotos.id
  depends_on = [aws_s3_bucket_public_access_block.fotos]

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Sid       = "LecturaPublicaFotos"
      Effect    = "Allow"
      Principal = "*"
      Action    = "s3:GetObject"
      Resource  = "${aws_s3_bucket.fotos.arn}/*"
    }]
  })
}

# ---------- IAM: la EC2 sube fotos sin llaves en el .env ----------

resource "aws_iam_role" "api" {
  name = "aguafix-api-role"

  assume_role_policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect    = "Allow"
      Principal = { Service = "ec2.amazonaws.com" }
      Action    = "sts:AssumeRole"
    }]
  })
}

resource "aws_iam_role_policy" "subir_fotos" {
  name = "aguafix-subir-fotos"
  role = aws_iam_role.api.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [{
      Effect   = "Allow"
      Action   = "s3:PutObject"
      Resource = "${aws_s3_bucket.fotos.arn}/*"
    }]
  })
}

resource "aws_iam_instance_profile" "api" {
  name = "aguafix-api-profile"
  role = aws_iam_role.api.name
}

# ---------- EC2: API + PostgreSQL con docker compose ----------

resource "aws_instance" "api" {
  ami                    = data.aws_ami.ubuntu.id
  instance_type          = var.instance_type
  key_name               = aws_key_pair.aguafix.key_name
  vpc_security_group_ids = [aws_security_group.aguafix.id]
  iam_instance_profile   = aws_iam_instance_profile.api.name

  root_block_device {
    volume_size = 20
    volume_type = "gp3"
  }

  # hop 2: el contenedor de la API necesita llegar al metadata service para usar el rol IAM
  metadata_options {
    http_tokens                 = "required"
    http_put_response_hop_limit = 2
  }

  user_data = templatefile("${path.module}/user_data.sh.tftpl", {
    docker_user       = var.docker_user
    db_user           = var.db_user
    db_password       = var.db_password
    db_name           = var.db_name
    mailer_service    = var.mailer_service
    mailer_user       = var.mailer_user
    mailer_password   = var.mailer_password
    maintenance_email = var.maintenance_email
    aws_region        = var.aws_region
    bucket_name       = aws_s3_bucket.fotos.bucket
    noip_user         = var.noip_user
    noip_password     = var.noip_password
    noip_hostname     = var.noip_hostname
  })
  user_data_replace_on_change = true

  tags = {
    Name = "aguafix-api"
  }

  # Una AMI nueva de Ubuntu no debe recrear el servidor (se perderian la IP y los datos de Postgres)
  lifecycle {
    ignore_changes = [ami]
  }
}
