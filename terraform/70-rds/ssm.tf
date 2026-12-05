resource "aws_ssm_parameter" "rds_endpoint" {
  name        = "/${var.project}/${var.environment}/rds_endpoint"
  description = "RoboShop RDS endpoint for Shipping"
  type        = "String"
  value       = module.db.db_instance_address

  tags = {
    Project     = var.project
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
