terraform {
  required_version = ">= 1.7.0"
  required_providers {
    aws = {
      source  = "hashicorp/aws"
      version = "~> 5.30"
    }
  }
}

provider "aws" {
  region = var.aws_region
}

provider "aws" {
  alias  = "us_east_1"
  region = "us-east-1"
}

module "s3_bucket" {
  source = "../../aws/s3"

  bucket_name          = var.domain_name
  enable_versioning    = true
  enable_website       = true
  website_index_document = "index.html"
  website_error_document = "error.html"

  cors_rules = [{
    allowed_headers = ["*"]
    allowed_methods = ["GET", "HEAD"]
    allowed_origins = ["https://${var.domain_name}"]
    expose_headers  = ["ETag"]
    max_age_seconds = 3000
  }]

  tags = local.common_tags
}

module "cloudfront" {
  source = "../../aws/cloudfront"

  aliases             = [var.domain_name]
  comment             = "CloudFront distribution for ${var.domain_name}"
  enabled             = true
  is_ipv6_enabled     = true
  default_root_object = "index.html"
  price_class         = var.cloudfront_price_class

  origin_domain_name = module.s3_bucket.bucket_regional_domain_name
  origin_id          = "S3-${var.domain_name}"
  origin_access_control_id = ""

  viewer_certificate = {
    acm_certificate_arn      = var.acm_certificate_arn
    minimum_protocol_version = "TLSv1.2_2021"
    ssl_support_method       = "sni-only"
  }

  default_cache_behavior = {
    allowed_methods        = ["GET", "HEAD", "OPTIONS"]
    cached_methods         = ["GET", "HEAD"]
    target_origin_id       = "S3-${var.domain_name}"
    viewer_protocol_policy = "redirect-to-https"
    compress               = true
    default_ttl            = 3600
    max_ttl                = 86400
    min_ttl                = 0
  }

  custom_error_responses = [
    {
      error_code            = 404
      response_code         = 404
      response_page_path    = "/error.html"
      error_caching_min_ttl = 300
    },
    {
      error_code            = 403
      response_code         = 403
      response_page_path    = "/error.html"
      error_caching_min_ttl = 300
    }
  ]

  geo_restriction = {
    restriction_type = "none"
    locations        = []
  }

  tags = local.common_tags
}

module "route53" {
  source = "../../aws/route53"

  zone_name = var.domain_name
  records = [
    {
      name    = ""
      type    = "A"
      alias   = {
        name                   = module.cloudfront.distribution_domain_name
        zone_id                = module.cloudfront.distribution_hosted_zone_id
        evaluate_target_health = false
      }
    },
    {
      name    = ""
      type    = "AAAA"
      alias   = {
        name                   = module.cloudfront.distribution_domain_name
        zone_id                = module.cloudfront.distribution_hosted_zone_id
        evaluate_target_health = false
      }
    }
  ]

  tags = local.common_tags
}

locals {
  common_tags = {
    Project     = var.domain_name
    Environment = var.environment
    ManagedBy   = "Terraform"
  }
}
