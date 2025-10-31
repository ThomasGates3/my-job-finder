# SES Email Verification (for sender email)
resource "aws_sesv2_account_vdmc_attributes" "main" {
  count = var.enable_ses ? 1 : 0

  # VirtualDeliveryOptions is empty by default
  # Configure as needed for your use case
}

# SES Email Identity (sender email)
resource "aws_ses_domain_identity" "main" {
  count  = var.enable_ses ? 1 : 0
  domain = "myjobfinder.com"  # Change to your domain
}

# SES Domain Verification Token
resource "aws_route53_record" "ses_verification_token" {
  count   = var.enable_ses ? 0 : 0  # Disabled by default - requires Route53 zone
  zone_id = var.route53_zone_id
  name    = "_amazonses.${aws_ses_domain_identity.main[0].domain}"
  type    = "TXT"
  ttl     = 600
  records = [aws_ses_domain_identity_verification.main[0].verification_token]
}

# SES Domain Verification
resource "aws_ses_domain_identity_verification" "main" {
  count      = var.enable_ses ? 1 : 0
  domain     = aws_ses_domain_identity.main[0].domain
  depends_on = [aws_route53_record.ses_verification_token]
}

# SES Domain DKIM
resource "aws_ses_domain_dkim" "main" {
  count  = var.enable_ses ? 1 : 0
  domain = aws_ses_domain_identity.main[0].domain
}

# SES DKIM Records
resource "aws_route53_record" "ses_dkim" {
  count   = var.enable_ses ? 0 : 0  # Disabled by default
  zone_id = var.route53_zone_id

  for_each = {
    for i, dkim_token in aws_ses_domain_dkim.main[0].dkim_tokens : i => dkim_token
  }

  name    = "${each.value}._domainkey.myjobfinder.com"
  type    = "CNAME"
  ttl     = 600
  records = ["${each.value}.dkim.amazonses.com"]
}

# SES Configuration Set (for bounce and complaint handling)
resource "aws_ses_configuration_set" "main" {
  count = var.enable_ses ? 1 : 0
  name  = "${local.project_name}-config-set"
}

# SES Configuration Set Event Destination (Bounces)
resource "aws_ses_event_destination" "bounce" {
  count                   = var.enable_ses ? 1 : 0
  name                    = "${local.project_name}-bounce"
  configuration_set_name  = aws_ses_configuration_set.main[0].name
  enabled                 = true
  matching_types          = ["Bounce"]
  type                    = "CloudWatch"

  cloudwatch_destination {
    default_value  = "default"
    dimension_name = "ses:configuration-set"
    value_source   = "messageTag"
  }
}

# SES Configuration Set Event Destination (Complaints)
resource "aws_ses_event_destination" "complaint" {
  count                   = var.enable_ses ? 1 : 0
  name                    = "${local.project_name}-complaint"
  configuration_set_name  = aws_ses_configuration_set.main[0].name
  enabled                 = true
  matching_types          = ["Complaint"]
  type                    = "CloudWatch"

  cloudwatch_destination {
    default_value  = "default"
    dimension_name = "ses:configuration-set"
    value_source   = "messageTag"
  }
}

# CloudWatch Alarm for SES Bounce Rate
resource "aws_cloudwatch_metric_alarm" "ses_bounce_rate" {
  count               = var.enable_ses ? 1 : 0
  alarm_name          = "${local.project_name}-ses-bounce-rate"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "Bounce"
  namespace           = "AWS/SES"
  period              = "300"
  statistic           = "Sum"
  threshold           = "10"
  alarm_description   = "Alert when SES bounce rate is high"
  treat_missing_data  = "notBreaching"

  tags = local.common_tags
}

# CloudWatch Alarm for SES Complaint Rate
resource "aws_cloudwatch_metric_alarm" "ses_complaint_rate" {
  count               = var.enable_ses ? 1 : 0
  alarm_name          = "${local.project_name}-ses-complaint-rate"
  comparison_operator = "GreaterThanThreshold"
  evaluation_periods  = "1"
  metric_name         = "Complaint"
  namespace           = "AWS/SES"
  period              = "300"
  statistic           = "Sum"
  threshold           = "5"
  alarm_description   = "Alert when SES complaint rate is high"
  treat_missing_data  = "notBreaching"

  tags = local.common_tags
}
