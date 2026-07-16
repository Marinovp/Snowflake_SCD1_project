resource "random_id" "bucket_suffix" {
  byte_length = 4
}

## New Bucket with force destroy set to true to allow for bucket deletion even if it contains objects
resource "aws_s3_bucket" "scd_bucket" {
  bucket        = "scd1-data-${random_id.bucket_suffix.hex}"
  force_destroy = true
  tags = {
    Name        = "scd1-data-${random_id.bucket_suffix.hex}"
    Environment = var.environment
  }
}

## Create folder inside the bucket
resource "aws_s3_object" "data" {
  # Use the bucket id instead of the deprecated bucket attribute
  bucket = aws_s3_bucket.scd_bucket.id
  key    = "data/"

  content_type = "application/x-directory"
}

## Encrypt the S3 bucket with KMS
resource "aws_s3_bucket_server_side_encryption_configuration" "scd_bucket" {
  bucket = aws_s3_bucket.scd_bucket.id
  rule {
    apply_server_side_encryption_by_default {
      sse_algorithm = "AES256"
    }
  }
}

# Block public access for the S3 bucket
resource "aws_s3_bucket_public_access_block" "scd_bucket" {
  bucket                  = aws_s3_bucket.scd_bucket.id
  block_public_acls       = true
  block_public_policy     = true
  ignore_public_acls      = true
  restrict_public_buckets = true
}
