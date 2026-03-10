resource "aws_cloudfront_origin_access_identity" "this" {
  comment = "OAI for ecommerce static assets"
}

data "aws_iam_policy_document" "s3_static_policy" {
  statement {
    actions   = ["s3:GetObject"]
    resources = ["${var.static_assets_bucket_arn}/*"]

    principals {
      type        = "CanonicalUser"
      identifiers = [aws_cloudfront_origin_access_identity.this.s3_canonical_user_id]
    }
  }
}

resource "aws_s3_bucket_policy" "static" {
  bucket = var.static_assets_bucket_name
  policy = data.aws_iam_policy_document.s3_static_policy.json
}

resource "aws_cloudfront_distribution" "this" {
  enabled             = true
  is_ipv6_enabled     = true
  comment             = "E-commerce CloudFront distribution"
  default_root_object = "health.php"

  origin {
    domain_name = "${var.static_assets_bucket_name}.s3.amazonaws.com"
    origin_id   = "s3-static-origin"

    s3_origin_config {
      origin_access_identity = aws_cloudfront_origin_access_identity.this.cloudfront_access_identity_path
    }
  }

  origin {
    domain_name = var.alb_dns_name
    origin_id   = "alb-app-origin"

    custom_origin_config {
      http_port              = 80
      https_port             = 443
      origin_protocol_policy = "http-only"
      origin_ssl_protocols   = ["TLSv1.2"]
    }
  }

  # Default behavior: dynamic traffic to ALB
  default_cache_behavior {
    target_origin_id       = "alb-app-origin"
    viewer_protocol_policy = "redirect-to-https"

    allowed_methods  = ["GET", "HEAD", "OPTIONS", "PUT", "POST", "PATCH", "DELETE"]
    cached_methods   = ["GET", "HEAD"]
    compress         = true
    min_ttl          = 0
    default_ttl      = 0
    max_ttl          = 0

    forwarded_values {
      query_string = true

      cookies {
        forward = "all"
      }
    }
  }

  # Static assets behavior: /static/* -> S3
  ordered_cache_behavior {
    path_pattern           = "/static/*"
    target_origin_id       = "s3-static-origin"
    viewer_protocol_policy = "redirect-to-https"
    compress               = true

    allowed_methods = ["GET", "HEAD", "OPTIONS"]
    cached_methods  = ["GET", "HEAD"]

    forwarded_values {
      query_string = false

      cookies {
        forward = "none"
      }
    }

    min_ttl     = 0
    default_ttl = 86400
    max_ttl     = 31536000
  }

  price_class = "PriceClass_All"

  logging_config {
    bucket          = "${var.logs_bucket_name}.s3.amazonaws.com"
    prefix          = "cloudfront/"
    include_cookies = true
  }

  # Use the default CloudFront certificate (no custom ACM cert)
  viewer_certificate {
    cloudfront_default_certificate = true
    minimum_protocol_version       = "TLSv1.2_2021"
  }

  restrictions {
    geo_restriction {
      restriction_type = "none"
    }
  }

  tags = merge(var.tags, {
    Name = "ecom-cloudfront"
  })
}

