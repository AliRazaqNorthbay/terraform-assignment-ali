terraform {
   backend "s3" {
    bucket         = "terraform-final-assessment-tfstate-aliprod"
    key            = "production/terraform.tfstate"
    region         = "us-east-1"
    dynamodb_table = "terraform-final-assessment-locks-aliprod"
    encrypt        = true
  }
}