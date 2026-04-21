output "alb_dns_name" {
  description = "DNS name of the application load balancer."
  value       = aws_lb.app.dns_name
}

output "application_url" {
  description = "Application URL."
  value       = var.create_route53_record ? "http://${var.domain_name}" : "http://${aws_lb.app.dns_name}"
}

output "db_private_ip" {
  description = "Private IP of the MariaDB instance."
  value       = aws_instance.db.private_ip
}

output "memcached_private_ip" {
  description = "Private IP of the Memcached instance."
  value       = aws_instance.memcached.private_ip
}

output "rabbitmq_private_ip" {
  description = "Private IP of the RabbitMQ instance."
  value       = aws_instance.rabbitmq.private_ip
}
