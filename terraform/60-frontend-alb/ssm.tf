resource "aws_ssm_parameter" "frontend_target_group_arn" {
  name        = "/roboshop/dev/frontend_target_group_arn"
  description = "RoboShop frontend NLB target group ARN for TargetGroupBinding"
  type        = "String"
  value       = aws_lb_target_group.frontend.arn

  tags = {
    Project     = "roboshop"
    Environment = "dev"
    ManagedBy   = "Terraform"
  }
}
