data "aws_caller_identity" "current" {}

resource "aws_s3_bucket" "audit_log_bucket" {
  bucket        = "xfusion-compliance-audit-logs-${data.aws_caller_identity.current.account_id}"
  force_destroy = true
}


resource "aws_s3_bucket_public_access_block" "audit_log_bucket_block" {
  bucket = aws_s3_bucket.audit_log_bucket.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}


resource "aws_s3_bucket_server_side_encryption_configuration" "audit_log_encryption" {
  bucket = aws_s3_bucket.audit_log_bucket.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}


resource "aws_cloudtrail" "compliance_trail" {
  name                          = "xfusion-compliance-trail"
  s3_bucket_name                = aws_s3_bucket.audit_log_bucket.id
  include_global_service_events = true
  is_multi_region_trail         = true # لمراقبة جميع الـ Regions فوراً
  enable_log_file_validation    = true # للتأكد من عدم التلاعب بالـ Logs

  depends_on = [aws_s3_bucket_policy.allow_cloudtrail_logging]
}


resource "aws_s3_bucket_policy" "allow_cloudtrail_logging" {
  bucket = aws_s3_bucket.audit_log_bucket.id

  policy = jsonencode({
    Version = "2012-10-17"
    Statement = [
      {
        Sid    = "AWSCloudTrailAclCheck"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:GetBucketAcl"
        Resource = "${aws_s3_bucket.audit_log_bucket.arn}"
      },
      {
        Sid    = "AWSCloudTrailWrite"
        Effect = "Allow"
        Principal = {
          Service = "cloudtrail.amazonaws.com"
        }
        Action   = "s3:PutObject"
        Resource = "${aws_s3_bucket.audit_log_bucket.arn}/AWSLogs/${data.aws_caller_identity.current.account_id}/*"
        Condition = {
          StringEquals = {
            "s3:x-amz-acl" = "bucket-owner-full-control"
          }
        }
      }
    ]
  })
}
# 5. تفعيل خدمة AWS Security Hub المركزية للأمن والـ Compliance
resource "aws_securityhub_account" "compliance_hub" {}

# 6. تفعيل معيار CIS AWS Foundations Benchmark (المرتبط بـ SOC 2 و ISO 27001)
resource "aws_securityhub_standards_subscription" "cis_benchmark" {
  depends_on    = [aws_securityhub_account.compliance_hub]
  standards_arn = "arn:aws:securityhub:us-east-1::standards/cis-aws-foundations-benchmark/v1.4.0"
}

# 7. تفعيل معيار AWS Foundational Security Best Practices لزيادة حماية الـ Resource
resource "aws_securityhub_standards_subscription" "aws_best_practices" {
  depends_on    = [aws_securityhub_account.compliance_hub]
  standards_arn = "arn:aws:securityhub:us-east-1::standards/aws-foundational-security-best-practices/v1.0.0"
}