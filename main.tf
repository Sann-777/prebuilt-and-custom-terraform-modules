module "dev-infra" {
    source = "./custom-modules"
    env = "dev"
    bucket_name = "sann-module-bucket"
    instance_count = 1
    instance_type = "t3.micro"
    ec2_ami_id = "ami-0d1b5a8c13042c939" # Ubuntu
    hash_key = "studentID"
}

module "prd-infra" {
    source = "./custom-modules"
    env = "prd"
    bucket_name = "sann-module-bucket"
    instance_count = 2
    instance_type = "t2.micro"
    ec2_ami_id = "ami-0d1b5a8c13042c939" # Ubuntu
    hash_key = "studentID"
}

module "stg-infra" {
    source = "./custom-modules"
    env = "stg"
    bucket_name = "sann-module-bucket"
    instance_count = 1
    instance_type = "t3.small"
    ec2_ami_id = "ami-0d1b5a8c13042c939" # Ubuntu
    hash_key = "studentID"
}