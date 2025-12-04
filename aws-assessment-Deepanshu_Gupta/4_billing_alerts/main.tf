// Task 4 - AWS Billing Monitoring (CloudWatch Billing Alarm + AWS Budget)
// NOTE: Billing metrics are only available in us-east-1, so we use a provider alias for that region.

terraform {
  required_version = ">= 1.3.0"

  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.0"
    }
  }
}

// Default provider (region can be anything you normally use; not critical for billing resources)
provider "aws" {
  region = "ap-south-1"
}

// Billing provider alias - must be us-east-1 for AWS/Billing metrics and budgets
provider "aws" {
  alias  = "billing"
  region = "us-east-1"
}

// -----------------------------
// SNS Topic and Email Subscription
// -----------------------------

resource "aws_sns_topic" "billing_alerts" {
  provider = aws.billing

  name = "${var.name_prefix}_billing_alerts_topic"

  tags = {
    Name = "${var.name_prefix}_billing_alerts_topic"
  }
}

resource "aws_sns_topic_subscription" "email" {
  provider = aws.billing

  topic_arn = aws_sns_topic.billing_alerts.arn
  protocol  = "email"
  endpoint  = var.email
}

// -----------------------------
// CloudWatch Billing Alarm
// -----------------------------

resource "aws_cloudwatch_metric_alarm" "billing_inr_100" {
  provider = aws.billing

  alarm_name          = "${var.name_prefix}_billing_alarm_inr_100"
  alarm_description   = "Alert when estimated AWS charges exceed 100 INR"
  namespace           = "AWS/Billing"
  metric_name         = "EstimatedCharges"
  statistic           = "Maximum"
  period              = 21600              // 6 hours
  evaluation_periods  = 1
  threshold           = 100
  comparison_operator = "GreaterThanOrEqualToThreshold"

  // Billing metrics are only available in us-east-1 and are global.
  dimensions = {
    Currency = "INR"
  }

  alarm_actions = [
    aws_sns_topic.billing_alerts.arn,
  ]

  ok_actions = [
    aws_sns_topic.billing_alerts.arn,
  ]
}

// -----------------------------
// AWS Budget - 100 INR with 80% and 100% alerts
// -----------------------------

resource "aws_budgets_budget" "monthly_cost_inr" {
  provider = aws.billing

  name              = "${var.name_prefix}_monthly_budget_inr_100"
  budget_type       = "COST"
  time_unit         = "MONTHLY"
  limit_amount      = "100"
  limit_unit        = "INR"

  cost_filters = {
    // You can further scope this (e.g., by Service) if desired.
  }

  // 80% notification
  notification {
    comparison_operator       = "GREATER_THAN"
    notification_type         = "FORECASTED"
    threshold                 = 80
    threshold_type            = "PERCENTAGE"
    subscriber_email_addresses = [var.email]
  }

  // 100% notification
  notification {
    comparison_operator       = "GREATER_THAN"
    notification_type         = "ACTUAL"
    threshold                 = 100
    threshold_type            = "PERCENTAGE"
    subscriber_email_addresses = [var.email]
  }
}


