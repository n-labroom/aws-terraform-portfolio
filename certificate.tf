#ACM証明書
resource "aws_acm_certificate" "cert" {
  domain_name       = "infra-portfolio.com"
  validation_method = "DNS"

}

resource "aws_acm_certificate_validation" "cert" {
  certificate_arn = aws_acm_certificate.cert.arn
}