output "server_public_ips" {
  description = "Public IP addresses of the web servers"
  value       = aws_instance.web[*].public_ip
}

output "website_url" {
  description = "Open this in the browser"
  value       = "http://${aws_lb.web.dns_name}"
}
