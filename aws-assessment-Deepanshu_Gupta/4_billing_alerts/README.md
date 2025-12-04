## Task 4 - Billing Alarms and Budget

This module configures AWS billing monitoring using CloudWatch and AWS Budgets. A CloudWatch billing alarm (in `us-east-1`) watches the `AWS/Billing` `EstimatedCharges` metric and sends notifications via SNS when your estimated charges cross a threshold. An AWS Budget is also created to alert you at 80% and 100% of a 100 INR monthly cost limit, sending email notifications to the address you configure.

Cost monitoring helps prevent unexpected charges caused by leaving resources running (for example, NAT Gateways, ALBs, RDS databases, or large EC2 instances). Before applying this Terraform, you must manually enable **Receive billing alerts** in the AWS Billing Preferences console. Capture screenshots of the CloudWatch billing alarm and the Budgets page after deployment.


