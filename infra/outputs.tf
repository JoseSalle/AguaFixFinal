output "public_ip" {
  description = "IP publica de la EC2"
  value       = aws_instance.api.public_ip
}

output "api_url" {
  description = "URL de la API con el dominio de No-IP"
  value       = "http://${nonsensitive(var.noip_hostname)}"
}

output "ssh_command" {
  description = "Comando para entrar a la EC2"
  value       = "ssh -i ${trimsuffix(var.public_key_path, ".pub")} ubuntu@${aws_instance.api.public_ip}"
}

output "bucket_name" {
  description = "Bucket de las fotos (AWS_BUCKET_NAME de la API)"
  value       = aws_s3_bucket.fotos.bucket
}
