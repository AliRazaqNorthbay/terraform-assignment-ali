resource "aws_s3_bucket" "static" {
  bucket = var.static_assets_bucket_name

  tags = merge(var.tags, {
    Name = "ecom-static-assets"
  })
}

resource "aws_s3_bucket_versioning" "static" {
  bucket = aws_s3_bucket.static.id

  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "static" {
  bucket = aws_s3_bucket.static.id

  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

resource "aws_s3_bucket_public_access_block" "static" {
  bucket = aws_s3_bucket.static.id

  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}

# --- LOGS BUCKET CONFIGURATION ---

resource "aws_s3_bucket" "logs" {
  bucket = var.logs_bucket_name

  tags = merge(var.tags, {
    Name = "ecom-logs"
  })
}

# 1. NEW: Required to tell S3 to pay attention to ACLs again
resource "aws_s3_bucket_ownership_controls" "logs" {
  bucket = aws_s3_bucket.logs.id
  rule {
    object_ownership = "BucketOwnerPreferred"
  }
}

# 2. UPDATED: Must set these to 'false' so the ACL isn't auto-rejected
resource "aws_s3_bucket_public_access_block" "logs" {
  bucket = aws_s3_bucket.logs.id

  block_public_acls       = false # Required for ACLs
  block_public_policy     = true
  ignore_public_acls      = false # Required for ACLs
  restrict_public_buckets = true
}

# 3. NEW: The "Magic" permission CloudFront is looking for
resource "aws_s3_bucket_acl" "logs" {
  depends_on = [
    aws_s3_bucket_ownership_controls.logs,
    aws_s3_bucket_public_access_block.logs,
  ]

  bucket = aws_s3_bucket.logs.id
  acl    = "log-delivery-write"
}

# --- Keep your existing versioning and encryption resources below ---
resource "aws_s3_bucket_versioning" "logs" {
  bucket = aws_s3_bucket.logs.id
  versioning_configuration {
    status = "Enabled"
  }
}

resource "aws_s3_bucket_server_side_encryption_configuration" "logs" {
  bucket = aws_s3_bucket.logs.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}