resource "aws_route53_zone" "zone" {
  name          = var.domain_name
  comment       = var.comment
  force_destroy = var.force_destroy

  tags = {
    Name        = "${var.project_name}-route53-${var.environment}"
    Project     = var.project_name
    Environment = var.environment
  }
}

resource "aws_route53_record" "alb_alias" {
  zone_id = aws_route53_zone.zone.zone_id
  name    = var.domain_name # sentiment.liatr.io
  type    = "A"

  alias {
    name                   = aws_lb.this.dns_name
    zone_id                = aws_lb.this.zone_id
    evaluate_target_health = true
  }
}

resource "aws_route53_record" "docs_subdomain" {
  count   = var.docs_target != "" ? 1 : 0
  zone_id = aws_route53_zone.zone.zone_id
  name    = "docs.${var.domain_name}" # docs.sentiment.liatr.io
  type    = "CNAME"
  ttl     = 300
  records = [var.docs_target]
}