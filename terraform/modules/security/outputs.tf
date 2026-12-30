output "alb_sg_id" { value = aws_security_group.alb.id }
output "frontend_sg_id" { value = aws_security_group.frontend.id }
output "backend_sg_id" { value = aws_security_group.backend.id }
output "database_sg_id" { value = aws_security_group.database.id }
output "ecs_execution_role_arn" { value = aws_iam_role.ecs_execution.arn }
output "ecs_task_role_arn" { value = aws_iam_role.ecs_task.arn }
output "ecs_task_role_name" { value = aws_iam_role.ecs_task.name }
output "ecs_execution_role_name" { value = aws_iam_role.ecs_execution.name }
