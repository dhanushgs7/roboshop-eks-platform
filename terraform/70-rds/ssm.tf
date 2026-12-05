resource "aws_ssm_parameter" "rds_endpoint" {
  name        = "/roboshop/dev/rds_endpoint"
  description = "RoboShop development RDS endpoint"
  type        = "String"
  value       = module.db.db_instance_address

  tags = {
    Project     = "roboshop"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
