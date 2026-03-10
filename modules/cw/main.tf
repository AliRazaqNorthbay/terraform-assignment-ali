resource "aws_cloudwatch_dashboard" "main" {
  dashboard_name = "ecom-dashboard-ali"

  dashboard_body = jsonencode({
    widgets = [
      {
        "type" : "metric",
        "x" : 0,
        "y" : 0,
        "width" : 12,
        "height" : 6,
        "properties" : {
          "region" : "us-east-1", # ADDED REGION
          "title" : "ALB Request Count & Latency",
          "metrics" : [
            ["AWS/ApplicationELB", "RequestCount", "LoadBalancer", var.alb_arn_suffix],
            ["AWS/ApplicationELB", "TargetResponseTime", "LoadBalancer", var.alb_arn_suffix]
          ],
          "stat" : "Average",
          "period" : 300,
          "view" : "timeSeries"
        }
      },
      {
        "type" : "metric",
        "x" : 12,
        "y" : 0,
        "width" : 12,
        "height" : 6,
        "properties" : {
          "region" : "us-east-1", # ADDED REGION
          "title" : "ASG CPU Utilization",
          "metrics" : [
            ["AWS/EC2", "CPUUtilization", "AutoScalingGroupName", var.asg_name]
          ],
          "stat" : "Average",
          "period" : 300,
          "view" : "timeSeries"
        }
      },
      {
        "type" : "metric",
        "x" : 0,
        "y" : 6,
        "width" : 12,
        "height" : 6,
        "properties" : {
          "region" : "us-east-1", # ADDED REGION
          "title" : "RDS CPU & Connections",
          "metrics" : [
            ["AWS/RDS", "CPUUtilization", "DBInstanceIdentifier", var.rds_identifier],
            ["AWS/RDS", "DatabaseConnections", "DBInstanceIdentifier", var.rds_identifier]
          ],
          "stat" : "Average",
          "period" : 300,
          "view" : "timeSeries"
        }
      },
      {
        "type" : "metric",
        "x" : 12,
        "y" : 6,
        "width" : 12,
        "height" : 6,
        "properties" : {
          "region" : "us-east-1", # ADDED REGION
          "title" : "Redis CPU Utilization",
          "metrics" : [
            ["AWS/ElastiCache", "CPUUtilization", "ReplicationGroupId", var.redis_replication_group_id]
          ],
          "stat" : "Average",
          "period" : 300,
          "view" : "timeSeries"
        }
      }
    ]
  })
}