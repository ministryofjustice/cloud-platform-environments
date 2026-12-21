locals {
  security_hsts_max_age       = 31536000
  security_referrer_policy    = "strict-origin-when-cross-origin"
  security_permissions_policy = "camera=(), microphone=(), geolocation=()"
}

resource "aws_cloudfront_response_headers_policy" "frontend_security" {
  provider = aws.virginia

  name = "${var.namespace}-frontend-security"

  remove_headers_config {
    items {
      header = "Server"
    }

    items {
      header = "x-amz-replication-status"
    }

    items {
      header = "x-amz-server-side-encryption"
    }

    items {
      header = "x-amz-server-side-encryption-aws-kms-key-id"
    }

    items {
      header = "x-amz-server-side-encryption-bucket-key-enabled"
    }

    items {
      header = "x-amz-version-id"
    }
  }

  security_headers_config {
    strict_transport_security {
      access_control_max_age_sec = local.security_hsts_max_age
      include_subdomains         = false
      preload                    = false
      override                   = true
    }

    content_type_options {
      override = true
    }

    referrer_policy {
      referrer_policy = local.security_referrer_policy
      override        = true
    }
  }

  custom_headers_config {
    items {
      header   = "Permissions-Policy"
      value    = local.security_permissions_policy
      override = true
    }

    # Review browser console violations before replacing this with an enforced CSP.
    items {
      header   = "Content-Security-Policy-Report-Only"
      value    = "default-src 'self'; base-uri 'self'; object-src 'none'; frame-ancestors 'none'; script-src 'self' 'sha256-UgYKZfHkY5QC6ruQA6xNKggdrLsbVah0YWTO2byiApg=' 'sha256-OBTN3RiyCV4Bq7dFqZ5a2pAXjnCcCYeTJMO2I/LYKeo=' 'sha256-NdL40tk3EClypKoM8hJz9hWJ9Cj7+LDAHZChLzi169s='; connect-src 'self' https://cis-pp.apps.live.cloud-platform.service.justice.gov.uk https://o345774.ingest.us.sentry.io; style-src 'self'; style-src-elem 'self' 'sha256-LIRGrE7DI57kPmRm0bzhd4saAx/pCOrzJNYZIklSVyk=' 'sha256-cJUBhQPEW+O7+PAZUHiwm1+OdkmD0bWMUq/knNQGWmk='"
      override = true
    }
  }
}

# -----------------------------------------------------------------------------
# CloudFront Origin Access Control (us-east-1)
# -----------------------------------------------------------------------------
resource "aws_cloudfront_origin_access_control" "frontend" {
  provider = aws.virginia

  name                              = "${var.environment}-frontend-oac"
  description                       = "Origin Access Control for ${var.environment} frontend S3 bucket"
  origin_access_control_origin_type = "s3"
  signing_behavior                  = "always"
  signing_protocol                  = "sigv4"
}

# Next.js exports each page as <route>/index.html. S3's REST origin does
# not resolve directory indexes, so rewrite page requests without redirecting.
resource "aws_cloudfront_function" "frontend_routes" {
  provider = aws.virginia

  name    = "${var.environment}-frontend-routes"
  runtime = "cloudfront-js-2.0"
  comment = "Resolve Next.js static page routes to their exported index documents"
  publish = true
  code    = <<-JAVASCRIPT
    function handler(event) {
      var request = event.request;
      var uri = request.uri;
      if (uri.indexOf('/_next/') === 0) {
        return request;
      }
      if (uri.charAt(uri.length - 1) === '/') {
        request.uri += 'index.html';
      } else if (uri.substring(uri.lastIndexOf('/') + 1).indexOf('.') === -1) {
        request.uri += '/index.html';
      }
      return request;
    }
  JAVASCRIPT
}

# -----------------------------------------------------------------------------
# CloudFront Distribution (global service, defined in us-east-1)
# -----------------------------------------------------------------------------
# checkov:skip=CKV2_AWS_42:Custom SSL certificate optional - using CloudFront default or provided ACM certificate
# checkov:skip=CKV2_AWS_47:WAF Log4j AMR configuration not required - WAF rules managed separately
resource "aws_cloudfront_distribution" "frontend" {
  #checkov:skip=CKV_AWS_310:Single S3 origin static frontend - origin failover not required
  #checkov:skip=CKV_AWS_374:Geo restriction not required - access controlled via WAF IP allowlist
  provider = aws.virginia

  enabled             = true
  comment             = "${var.environment} Frontend Distribution"
  default_root_object = "index.html"
  price_class         = var.cloudfront_price_class
  web_acl_id          = aws_wafv2_web_acl.frontend.arn

  # Custom domain aliases - required for CloudFront to respond to custom domain
  aliases = var.use_custom_certificate ? [var.cloudfront_alias] : []

  # Access logging configuration (S3)
  # Logs include geo-location blocks and all request details
  logging_config {
    include_cookies = false
    bucket          = aws_s3_bucket.cloudfront_logs.bucket_regional_domain_name
    prefix          = "cloudfront/"
  }

  origin {
    domain_name              = aws_s3_bucket.frontend.bucket_regional_domain_name
    origin_id                = "${var.environment}-s3-origin"
    origin_access_control_id = aws_cloudfront_origin_access_control.frontend.id
  }

  default_cache_behavior {
    allowed_methods            = ["GET", "HEAD", "OPTIONS"]
    cached_methods             = ["GET", "HEAD"]
    target_origin_id           = "${var.environment}-s3-origin"
    response_headers_policy_id = aws_cloudfront_response_headers_policy.frontend_security.id

    function_association {
      event_type   = "viewer-request"
      function_arn = aws_cloudfront_function.frontend_routes.arn
    }

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "https-only"
    min_ttl                = 0
    default_ttl            = 0 # Don't cache by default - let S3 metadata control caching
    max_ttl                = 86400
    compress               = true
  }

  # Cache behavior for static assets (/_next/static/) - long cache
  ordered_cache_behavior {
    path_pattern               = "/_next/static/*"
    allowed_methods            = ["GET", "HEAD"]
    cached_methods             = ["GET", "HEAD"]
    target_origin_id           = "${var.environment}-s3-origin"
    response_headers_policy_id = aws_cloudfront_response_headers_policy.frontend_security.id

    forwarded_values {
      query_string = false
      cookies {
        forward = "none"
      }
    }

    viewer_protocol_policy = "https-only"
    min_ttl                = 31536000 # 1 year - static files are hashed
    default_ttl            = 31536000
    max_ttl                = 31536000
    compress               = true
  }

  # Retain the existing homepage fallback for missing objects. Exported page
  # routes are resolved by frontend_routes before reaching the S3 origin.
  custom_error_response {
    error_code            = 403
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 0
  }

  custom_error_response {
    error_code            = 404
    response_code         = 200
    response_page_path    = "/index.html"
    error_caching_min_ttl = 0
  }

  # Geo restriction is enforced via the GeoRestriction rule in the WAF web ACL
  # (waf.tf) instead of here, so it can carry its own custom 403 response and
  # isn't masked by the 403 -> /index.html custom_error_response above.
  restrictions {
    geo_restriction {
      restriction_type = "none"
      locations        = []
    }
  }

  viewer_certificate {
    cloudfront_default_certificate = var.use_custom_certificate ? false : (var.acm_certificate_arn == "" ? true : false)
    acm_certificate_arn            = var.use_custom_certificate ? aws_acm_certificate.frontend[0].arn : (var.acm_certificate_arn != "" ? var.acm_certificate_arn : null)
    ssl_support_method             = var.use_custom_certificate || var.acm_certificate_arn != "" ? "sni-only" : null
    minimum_protocol_version       = var.use_custom_certificate || var.acm_certificate_arn != "" ? "TLSv1.2_2021" : null
  }

  tags = merge(var.tags, {
    Name = "${var.environment}-frontend-distribution"
  })

  depends_on = [aws_acm_certificate_validation.frontend]
}

resource "kubernetes_secret" "cloudfront_output" {
  metadata {
    name      = "cloudfront-output"
    namespace = var.namespace
  }

  data = {
    cloudfront_alias           = var.cloudfront_alias
    cloudfront_url             = aws_cloudfront_distribution.frontend.domain_name
    cloudfront_distribution_id = aws_cloudfront_distribution.frontend.id
  }
}
