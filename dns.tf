#Route53
data "aws_route53_zone" "example_route53_zone" {
  name         = "infra-portfolio.com"
  private_zone = false
}

resource "aws_route53_record" "example_route53_record" {
  zone_id = data.aws_route53_zone.example_route53_zone.zone_id
  name    = "infra-portfolio.com"
  type    = "A"

  alias {
    name                   = aws_lb.alb.dns_name
    zone_id                = aws_lb.alb.zone_id
    evaluate_target_health = true
  }
}