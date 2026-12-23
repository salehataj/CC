# AWS Resource Inventory and Compliance Dashboard

## 1. Project Overview

The AWS Resource Inventory and Compliance Dashboard is a live, read-only HTTPS web application that monitors AWS EC2 instances and checks their compliance status.

The project uses:

- **Terraform** to provision AWS infrastructure.
- **Ansible** to configure the dashboard and managed EC2 instances.
- **AWS CLI and Bash** to collect inventory and compliance information.
- **Nginx** to serve the dashboard over HTTPS.
- **HTML, CSS and JavaScript** to display live inventory and compliance results.
- **systemd timers** to schedule automatic compliance collection.
- **Git and GitHub** for version control and collaboration.

The dashboard automatically retrieves the latest compliance report every 10 seconds without requiring a page reload. The collector runs independently every 60 seconds.

## 2. Project Architecture

The infrastructure consists of:

- One AWS VPC.
- One public subnet.
- One Internet Gateway.
- One route table.
- One dashboard EC2 instance.
- Two managed EC2 instances.
- Security groups controlling network access.
- An IAM read-only role attached to the dashboard instance.

### Architecture workflow

1. Terraform creates the AWS network and EC2 infrastructure.
2. Ansible configures Nginx on the two managed instances.
3. Ansible deploys the HTTPS dashboard on the dashboard instance.
4. A Bash script uses AWS CLI to retrieve EC2 and security-group information.
5. The collector checks instance states, required tags, security-group rules and Nginx health.
6. A JSON compliance report is generated.
7. A systemd timer executes the collector every 60 seconds.
8. Browser JavaScript retrieves the latest JSON report every 10 seconds.
9. The dashboard displays PASS or FAIL and updates automatically.

## 3. Directory Structure

```text
Project-1-resource-compliance-dashboard/
│
├── terraform/
│   ├── main.tf
│   ├── variables.tf
│   ├── locals.tf
│   ├── outputs.tf
│   └── modules/
│       ├── network/
│       └── compute/
│
├── ansible/
│   ├── inventory/
│   ├── roles/
│   │   ├── baseline/
│   │   └── dashboard/
│   ├── site.yml
│   └── dashboard.yml
│
├── scripts/
│   └── collect_compliance.sh
│
├── dashboard/
├── reports/
├── screenshots/
├── docs/
├── report/
├── ansible.cfg
├── .gitignore
└── README.md
```

## 4. Prerequisites

Before deployment, install or configure:

- AWS account with permission to create the required resources.
- AWS CLI.
- Terraform.
- Ansible.
- Python and the required Ansible AWS dependencies.
- Git.
- SSH key pair for EC2 access.

Configure AWS authentication and verify the account:

```bash
aws sts get-caller-identity
```

The project uses the AWS Singapore region:

```text
ap-southeast-1
```

## 5. Terraform Deployment

Navigate to the Terraform directory:

```bash
cd terraform
```

Create the local variable file named `terraform.tfvars` with the approved client IP addresses:

```hcl
dashboard_allowed_cidr = "YOUR_BROWSER_PUBLIC_IP/32"
ssh_allowed_cidr       = "YOUR_CODESPACE_PUBLIC_IP/32"
```

The project uses an existing SSH key pair. Ensure its public key is available at the path configured by the Terraform compute module.

Initialize Terraform:

```bash
terraform init
```

Format and validate the configuration:

```bash
terraform fmt -recursive
terraform validate
```

Review the planned infrastructure:

```bash
terraform plan
```

Create the infrastructure:

```bash
terraform apply
```

Review the outputs:

```bash
terraform output
```

Check the managed resources:

```bash
terraform state list
```

Terraform creates the VPC, subnet, routing, security groups, IAM resources and EC2 instances.

## 6. Ansible Configuration

Return to the project root:

```bash
cd ..
```

Activate the Python virtual environment if one is configured:

```bash
source .venv/bin/activate
```

Install required Python packages and the AWS collection if they are not already installed:

```bash
python -m pip install boto3 botocore
ansible-galaxy collection install amazon.aws
```

### 6.1 Dynamic inventory

The project uses the `amazon.aws.aws_ec2` dynamic inventory plugin.

Managed inventory:

```bash
ansible-inventory -i ansible/inventory/aws_ec2.aws_ec2.yml --graph
```

Dashboard inventory:

```bash
ansible-inventory -i ansible/inventory/aws_dashboard.aws_ec2.yml --graph
```

The inventory filters instances using project, environment, role and running-state tags.

### 6.2 Configure managed instances

Run the baseline playbook:

```bash
ansible-playbook -i ansible/inventory/aws_ec2.aws_ec2.yml ansible/site.yml
```

This playbook:

- Installs Nginx.
- Enables and starts the Nginx service.
- Deploys an individual health page.
- Verifies the health endpoint.

Run it again to verify idempotency:

```bash
ansible-playbook -i ansible/inventory/aws_ec2.aws_ec2.yml ansible/site.yml
```

### 6.3 Configure the dashboard

Run:

```bash
ansible-playbook -i ansible/inventory/aws_dashboard.aws_ec2.yml ansible/dashboard.yml
```

The dashboard role configures Nginx, HTTPS, dashboard pages, JavaScript, the Bash collector and systemd timer.

## 7. Compliance Collection

The Bash collector is deployed to the dashboard EC2 instance.

Its main responsibilities are:

- Retrieve EC2 inventory using AWS CLI.
- Retrieve security-group rules.
- Check the expected number of instances.
- Verify required tags.
- Check instance states.
- Check permitted network ports.
- Verify Nginx health on managed instances.
- Generate a sanitized JSON report.
- Preserve the previous valid report if collection fails.

Required tags:

| Tag | Expected value |
|---|---|
| Project | aws-resource-compliance-dashboard |
| Environment | development |
| Owner | ProjectOwner |
| ManagedBy | Terraform |

The collector runs automatically through a systemd timer every 60 seconds.

Check the timer on the dashboard EC2 instance:

```bash
sudo systemctl status aws-compliance-collector.timer
```

Check the latest service execution:

```bash
sudo systemctl status aws-compliance-collector.service
```

View collector logs:

```bash
sudo journalctl -u aws-compliance-collector.service -n 30 --no-pager
```

The generated report is stored outside the public Nginx document root.

## 8. Dashboard Access and Features

Open the dashboard using the public IP address shown by Terraform:

```text
https://YOUR_DASHBOARD_PUBLIC_IP/
```

The dashboard provides:

- EC2 instance inventory.
- Instance IDs and private IP addresses.
- Instance states.
- Required tag information.
- Exposed security-group ports.
- Nginx health status.
- Overall compliance status.
- Last collection timestamp.
- Automatic refresh and stale-report warning.

### HTTPS configuration

HTTP traffic is redirected to HTTPS using Nginx.

The project uses a self-signed lab certificate. The certificate must be trusted by the test browser to avoid certificate trust warnings. The private key must remain protected and must never be committed to Git.

## 9. Compliance Testing

The dashboard was tested under normal, failed and recovered conditions.

### Test 1: Normal operation

All three EC2 instances were running, required tags were present, security-group rules were compliant and Nginx was healthy.

Expected result: **PASS**

### Test 2: Controlled violation

Nginx was stopped on one managed EC2 instance.

The scheduled collector detected the failed health check and updated the compliance report.

Expected result: **FAIL**

### Test 3: Remediation

Nginx was restarted using Ansible.

The next scheduled collection detected the restored health endpoint. The browser displayed the updated PASS result automatically.

Expected result: **PASS**

No manual page reload was required.

## 10. Security Measures

- Infrastructure is provisioned through Terraform.
- SSH access is restricted to an approved client IP.
- Dashboard HTTP access redirects to HTTPS.
- Managed-instance HTTP health checks are restricted to the dashboard security group.
- The dashboard uses an IAM read-only role for EC2 inventory access.
- AWS credentials are not stored on the dashboard EC2 instance.
- Private keys and certificates are excluded from Git.
- Terraform state and real variable files are excluded from Git.
- The compliance dashboard is read-only and does not modify AWS resources.

## 11. Git and Version Control

The project uses feature branches and pull requests.

Implemented feature branches:

- `feature/project-structure-security`
- `feature/terraform-infrastructure`
- `feature/ansible-configuration`
- `feature/project-documentation`

Changes are reviewed and merged into `main` through GitHub pull requests.

## 12. Troubleshooting

| Problem | Suggested check |
|---|---|
| Terraform authentication failure | Run `aws sts get-caller-identity` |
| Terraform validation failure | Run `terraform fmt -recursive` and `terraform validate` |
| Ansible cannot find instances | Check dynamic inventory and AWS region |
| SSH connection failure | Check SSH key and security-group source IP |
| Nginx health check fails | Check `systemctl status nginx` on the managed instance |
| Dashboard unavailable | Check Nginx service and EC2 security-group rules |
| Compliance report becomes stale | Check systemd timer and collector logs |
| Dashboard shows FAIL | Inspect the compliance report and remediate the reported violation |

## 13. AWS Cleanup

After capturing all required screenshots and completing the report, destroy the Terraform-managed infrastructure.

Navigate to the Terraform directory:

```bash
cd terraform
```

Review the destroy plan:

```bash
terraform plan -destroy
```

Destroy the resources:

```bash
terraform destroy
```

Confirm that Terraform-managed resources have been removed:

```bash
terraform state list
```

Also verify in AWS that no project-related EC2 instances, volumes, security groups, key pairs or other chargeable resources remain.

Do not delete the project source code, screenshots or sanitized report evidence.

## 14. Project Status

**Implementation and live testing completed.**

The Terraform infrastructure, Ansible configuration, automated Bash collector, scheduled compliance checks and live HTTPS dashboard have been deployed and tested.

The controlled violation and remediation test successfully demonstrated automatic FAIL and PASS transitions.

