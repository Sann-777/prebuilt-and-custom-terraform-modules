# Terraform AWS Infrastructure with Prebuilt & Custom Modules

This project demonstrates how to:
1. Use a **prebuilt Terraform module** to create a VPC.
2. Build a **custom Terraform module** to provision:
   - EC2 instances
   - S3 buckets
   - DynamoDB tables
3. Configure the setup for **multiple environments**:
   - Production
   - Staging
   - Development
4. Apply **custom requirements** for each environment:
   - Different number of EC2 instances
   - Different storage sizes
   - Environment-specific S3 buckets
   - Environment-specific DynamoDB tables
5. Use **variables** to make the configuration reusable as a **template**.

---

## 1. Project Structure


├── custom-modules
│   ├── dynamodb.tf         # DynamoDB resource definition
│   ├── ec2.tf              # EC2 resource definition
│   ├── s3.tf               # S3 bucket resource definition
│   └── variables.tf        # Input variables for custom module
├── main.tf                 # Root module configuration
├── providers.tf            # AWS provider configuration
├── terraform.tf            # Terraform settings
├── vpc.tf                  # VPC module

---

## 2. Prebuilt VPC Module

A prebuilt Terraform VPC module from the **Terraform Registry** is used to quickly provision a fully functional VPC with subnets, route tables, and an internet gateway.

Example (`vpc.tf`):
```hcl
module "vpc" {
  source = "terraform-aws-modules/vpc/aws"

  name = "automated-vpc"
  cidr = "10.0.0.0/16"

  azs             = ["us-east-2a", "us-east-2b"]
  private_subnets = ["10.0.1.0/24", "10.0.2.0/24"]
  public_subnets  = ["10.0.101.0/24", "10.0.102.0/24"]

  enable_nat_gateway = true
  enable_vpn_gateway = true

  tags = {
    Terraform = "true"
    Environment = var.env
  }
}
````

---

## 3. Custom Module – EC2, S3, DynamoDB

### Features:

* Creates **EC2 instances** with variable instance count and storage per environment.
* Creates **S3 buckets** named with a consistent convention:

  ```
  <environment>-<project>-bucket
  ```
* Creates **DynamoDB tables** with environment-based naming:

  ```
  <environment>-<project>-table
  ```
* Uses **variables** for:

  * Environment selection (`dev`, `stg`, `pro`)
  * Instance type
  * Instance count
  * AMI ID
  * Hash key
  * Bucket name prefix
  * DynamoDB table name prefix

Example (`custom-modules/ec2.tf`):

```hcl
resource "aws_instance" "my_instance" {
    
    count = var.instance_count
    
    depends_on = [ aws_security_group.my_security_group, aws_key_pair.my_key ]
    
    key_name = aws_key_pair.my_key.key_name
    security_groups = [aws_security_group.my_security_group.name]
    instance_type = var.instance_type
    ami = var.ec2_ami_id

    root_block_device {
        volume_size = var.env == "prd" ? 20 : 10
        volume_type = "gp3"
    }
    tags = {
        Name = "${var.env}-automated-instance-${count.index + 1}"
        Environment = var.env
    }
}
```

---

## 4. Environment-Specific Configurations

### Variables Example (`custom-modules/variables.tf`):

```hcl
variable "env" {
    description = "This is the environment for the custom modules"
    type = string
}

variable "bucket_name" {
    description = "This is the name of the s3 bucket"
    type = string
}

variable "instance_count" {
    description = "This is the number of EC2 instances to create"
    type = number
}

variable "instance_type" {
    description = "This is the instance type for the EC2 instances"
    type = string
}

variable "ec2_ami_id" {
    description = "This is the AMI ID for the EC2 instances"
    type = string
}

variable "hash_key" {
    description = "This is the hash key for the DynamoDB table"
    type = string
}
```

---

## 5. Using the Custom Module in `main.tf`

```hcl
module "dev-infra" {
    source = "./custom-modules"
    env = "dev"
    bucket_name = "sann-module-bucket"
    instance_count = 1
    instance_type = "t3.micro"
    ec2_ami_id = "ami-0d1b5a8c13042c939" # Ubuntu
    hash_key = "studentID"
}
```

---

## 6. Deploying the Infrastructure

### Step 1 – Initialize Terraform

```bash
terraform init
```

### Step 2 – Validate Configuration

```bash
terraform validate
```

### Step 3 – Plan Deployment

```bash
terraform plan
```

### Step 4 – Apply Deployment

```bash
terraform apply
```

---

## 7. Best Practices Followed

* **Variables for reusability** – Environment, sizes, names.
* **Naming convention** – `<env>-<project>-<resource>`.
* **Module structure** – Separate logic for EC2, S3, DynamoDB.
* **Terraform Registry** – Leveraging community-tested modules for VPC creation.
* **Git hygiene** – Excluding keys and state files from version control.

---

## 8. Example `.gitignore`

```
*.tfstate
*.tfstate.backup
*.tfstate.*.backup
.terraform/
.terraform.lock.hcl
terra-key
terra-key.pub
```

---

## 9. Summary

With this project:

* A **VPC** is created using a prebuilt module for speed and reliability.
* A **custom module** provisions EC2, S3, and DynamoDB with flexible, environment-based settings.
* Resource configurations are easily reusable across environments via variables.
* Proper naming conventions ensure clarity and organization in AWS.