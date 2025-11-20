resource "aws_acm_certificate" "sentiment_cert" {
  domain_name               = var.host          # *.sentiment.liatr.io
  subject_alternative_names = [var.domain_name] # sentiment.liatr.io
  validation_method         = "DNS"

  lifecycle {
    create_before_destroy = true
  }
  tags = {
    Name        = "${var.project_name}-cert-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_route53_record" "sentiment_cert" {
  for_each = {
    for dvo in aws_acm_certificate.sentiment_cert.domain_validation_options : dvo.domain_name => {
      name   = dvo.resource_record_name
      record = dvo.resource_record_value
      type   = dvo.resource_record_type
    }
  }

  allow_overwrite = true
  name            = each.value.name
  records         = [each.value.record]
  ttl             = 60
  type            = each.value.type
  zone_id         = aws_route53_zone.zone.zone_id
}

resource "aws_acm_certificate_validation" "sentiment_cert" {
  certificate_arn         = aws_acm_certificate.sentiment_cert.arn
  validation_record_fqdns = [for record in aws_route53_record.sentiment_cert : record.fqdn]
}