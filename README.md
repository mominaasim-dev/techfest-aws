# FJWU Tech Fest website as code

Terraform creates the AWS infrastructure and Ansible configures the web servers.

## Architecture

```mermaid
flowchart TD
  U[Visitors] -->|HTTP 80| ALB[Application Load Balancer]
  subgraph VPC[VPC 10.0.0.0/16]
    ALB --> W1[web-1 in public subnet 10.0.1.0/24, AZ a]
    ALB --> W2[web-2 in public subnet 10.0.2.0/24, AZ b]
  end
  A[Control machine: Terraform and Ansible] -->|SSH 22, my IP only| W1
  A -->|SSH 22, my IP only| W2
  A -->|state| S3[(S3 bucket)]
```

## Decisions

- **Network:** VPC 10.0.0.0/16 with two /24 public subnets in different zones. The load balancer needs two zones. Private subnets would need a NAT gateway, which costs money.
- **Web server:** Nginx, because it is light and simple for a static page. Files are sent with the Ansible template and copy modules over SSH.
- **Load balancer:** AWS ALB, because it is managed, health checks the servers and is removed by Terraform.
- **Secrets:** the private key stays in ~/.ssh, outside the repository. .gitignore blocks state, tfvars and keys. State is in a private, encrypted, versioned S3 bucket with locking.
- **Cost:** t3.micro servers, size and count limited by validation rules, tags on resources, and terraform destroy after use. The ALB and public IPs are charged per hour.
- **Extra feature:** a GitHub Actions workflow checks Terraform formatting and validity and the Ansible syntax.
- **Limitation:** HTTP on the servers is open to everyone because the task asks for it. In production it would allow only the load balancer, and use HTTPS.

## Run

1. Create an SSH key: `ssh-keygen -t ed25519 -f ~/.ssh/techfest_key`
2. Create an S3 bucket and set its name in `terraform/versions.tf`.
3. Copy `terraform.tfvars.example` to `terraform.tfvars` and set your IP.
4. `cd terraform && terraform init && terraform apply`
5. `cd .. && bash scripts/make_inventory.sh`
6. `cd ansible && ansible web -m ping && ansible-playbook playbook.yml`

## Remove

`cd terraform && terraform destroy`
