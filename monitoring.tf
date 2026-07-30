resource "aws_sns_topic" "cpu_alarm" {
  name = "cpu_alarm"
}

resource "aws_sns_topic_subscription" "email" {
  topic_arn = aws_sns_topic.cpu_alarm.arn
  protocol  = "email"
  endpoint  = var.sns_email
}

resource "aws_cloudwatch_metric_alarm" "cpu" {
  alarm_name          = "alarm-cpu-ec2"
  comparison_operator = "GreaterThanOrEqualToThreshold"
  evaluation_periods  = 1
  metric_name         = "CPUUtilization"
  namespace           = "AWS/EC2"
  period              = 300
  statistic           = "Average"
  threshold           = var.cpu_threshold
  alarm_description   = "Alarma cuando CPU supera el umbral definido"
  alarm_actions       = [aws_sns_topic.cpu_alarm.arn]

  dimensions = {
    InstanceId = aws_instance.bastion.id
  }

  depends_on                = [aws_instance.bastion]
  insufficient_data_actions = []
}
