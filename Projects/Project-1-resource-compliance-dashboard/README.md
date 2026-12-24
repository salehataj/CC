# AWS Resource Inventory and Compliance Dashboard

## 1. Introduction

This project implements a live, read-only AWS Resource Inventory and Compliance Dashboard. It monitors selected EC2 instances and displays their operational status, required tags, security group exposure, and HTTP health-check results.

The infrastructure is provisioned using Terraform, configured using Ansible, and monitored by a Bash collector that uses the AWS CLI. Nginx provides trusted HTTPS access to the dashboard.

## 2. Project Objectives

- Provision AWS infrastructure using Terraform.
- Configure EC2 instances using Ansible.
- Discover AWS instances using Ansible dynamic inventory.
- Monitor required AWS resource tags.
- Detect unexpected public network access.
- Check EC2 instance states.
- Perform HTTP health checks on managed servers.
- Publish a live JSON compliance report.
- Display inventory and compliance results through a browser dashboard.
- Automatically refresh dashboard data without reloading the page.
- Secure dashboard access using HTTPS.
- Verify PASS, FAIL, and recovery scenarios.

## 3. Architecture

The project contains three EC2 instances:

1. Dashboard server: hosts Nginx, the dashboard interface, and the compliance collector.
2. Managed server 1: monitored by the collector.
3. Managed server 2: monitored by the collector.

Terraform creates the AWS infrastructure. Ansible configures the servers. A scheduled Bash collector retrieves AWS information and performs compliance checks. The dashboard reads the generated JSON report over HTTPS.

### Data flow

1. Terraform provisions the VPC, subnet, security groups, and EC2 instances.
2. Ansible discovers and configures the managed servers.
3. Ansible configures the dashboard server.
4. Cron schedules the Bash collector to run every minute.
5. The collector checks EC2 states, required tags, security group rules, and HTTP health.
6. The collector publishes the completed JSON report.
7. The browser dashboard retrieves the report over HTTPS.
8. JavaScript refreshes the displayed information automatically every 10 seconds.

## 4. Technologies Used

| Technology | Purpose |
|---|---|
| AWS EC2 | Virtual servers |
| AWS VPC | Network isolation |
| AWS Security Groups | Network access control |
| AWS IAM | Read-only monitoring permissions |
| Terraform | Infrastructure as Code |
| Ansible | Server configuration and automation |
| Ansible Dynamic Inventory | Automatic EC2 discovery |
| Bash | Compliance collection script |
| AWS CLI | AWS resource information |
| Nginx | Web server and HTTPS |
| HTML | Dashboard structure |
| CSS | Dashboard styling |
| JavaScript | Live data updates |
| JSON | Compliance report format |
| Git and GitHub | Version control |

## 5. AWS Infrastructure

The project provisions:

- One VPC.
- One public subnet.
- One internet gateway.
- One route table.
- Three EC2 instances.
- Security groups for controlled access.
- An IAM role and instance profile for read-only AWS monitoring access.

### Required resource tags

The collector checks these required tags:

- Project
- Environment
- Owner
- ManagedBy

Resources missing required tags are reported as non-compliant.

## 6. Project Structure

```text
Project-1-resource-compliance-dashboard/
|
|-- ansible/
|   |-- inventory/
|   |-- roles/
|   |   |-- baseline/
|   |   |-- dashboard/
|   |-- site.yml
|   |-- dashboard.yml
|
|-- dashboard/
|
|-- docs/
|
|-- evidence/
|
|-- report/
|
|-- reports/
|
|-- scripts/
|   |-- collect_compliance.sh
|   |-- deploy_ansible.sh
|
|-- terraform/
|   |-- modules/
|   |   |-- compute/
|   |   |-- network/
|   |-- main.tf
|   |-- variables.tf
|   |-- locals.tf
|   |-- outputs.tf
|
|-- .gitignore
|-- ansible.cfg
|-- README.md
```

Private configuration files, SSH keys, TLS private keys, Terraform state, and local environment files are excluded from Git.

## 7. Environment Preparation

The project requires:

- Terraform
- AWS CLI
- Python 3
- Ansible
- Boto3
- Amazon AWS Ansible collection
- Git
- OpenSSL
- SSH client

Python dependencies are installed in a virtual environment.

Activate the environment:

```bash
source .venv/bin/activate
```

Authenticate with AWS:

```bash
aws login --remote --region ap-southeast-1
```

Verify authentication:

```bash
aws sts get-caller-identity
```

## 8. Terraform Deployment

Terraform is used to provision and manage AWS infrastructure.

Initialize Terraform:

```bash
cd terraform
terraform init
```

Format configuration files:

```bash
terraform fmt -recursive
```

Validate configuration:

```bash
terraform validate
```

Review the proposed infrastructure changes:

```bash
terraform plan
```

Deploy the infrastructure:

```bash
terraform apply
```

The Terraform deployment workflow also invokes the Ansible deployment script through the Terraform deployment resource. This automates server configuration after infrastructure provisioning.

## 9. Ansible Configuration

Ansible configures the EC2 instances using reusable roles and playbooks.

The project uses Amazon EC2 dynamic inventory to discover instances based on their AWS tags.

Check managed instances:

```bash
ansible-inventory -i ansible/inventory/aws_ec2.aws_ec2.yml --graph
```

Check dashboard inventory:

```bash
ansible-inventory -i ansible/inventory/aws_dashboard.aws_ec2.yml --graph
```

Check playbook syntax:

```bash
ansible-playbook ansible/site.yml --syntax-check
```

Ansible performs baseline configuration and installs the required dashboard components.

## 10. Compliance Collector

The Bash collector uses AWS CLI commands to retrieve information about in-scope EC2 instances.

It checks:

1. Required AWS tags.
2. EC2 instance state.
3. Unexpected public network access.
4. Security group rules.
5. HTTP health-check results.

The collector generates a JSON report containing the collection timestamp, instance information, findings, and compliance results.

The collector uses atomic report publishing so that incomplete collection results do not replace the last valid report. A completed compliance FAIL report is still published.

### Compliance results

- PASS: all required checks pass.
- FAIL: one or more compliance checks fail.
- Collection error: the collector cannot complete a valid collection.

The collector returns exit code 0 for a compliant scan, a nonzero code for compliance violations, and a separate error code for collection failures.

## 11. Automatic Scheduling

Cron automatically executes the collector every minute.

The scheduled job is configured on the dashboard server.

This provides continuous monitoring without requiring the user to execute the collector manually.

The dashboard retrieves updated information independently of the collector schedule.

## 12. Nginx and HTTPS Security

Nginx provides secure dashboard access.

The configuration:

- Redirects HTTP traffic to HTTPS.
- Preserves the requested URL path and query string.
- Serves dashboard pages over HTTPS.
- Serves the JSON compliance report over HTTPS.
- Uses a trusted certificate matching the dashboard address.
- Keeps raw monitoring reports outside the public web root.

The dashboard is accessed using HTTPS on port 443.

## 13. Dashboard Features

The dashboard provides:

- AWS resource inventory.
- EC2 instance identifiers.
- Private IP addresses.
- Instance states.
- Required tag status.
- Security group exposure findings.
- HTTP health-check results.
- Overall compliance status.
- Collection timestamp.
- Stale-data warning.

JavaScript fetches the latest JSON report every 10 seconds without reloading the page.

If the report is older than two minutes or fetching fails, the dashboard displays a stale-data warning.

## 14. Testing and Verification

The following tests were performed.

### Test 1: Infrastructure deployment

Terraform successfully provisioned the required AWS infrastructure.

### Test 2: Ansible configuration

Ansible successfully discovered and configured the managed instances and dashboard server.

### Test 3: Initial compliance scan

The collector discovered all three EC2 instances and generated an overall PASS report.

### Test 4: Missing required tag

The Owner tag was temporarily removed from a managed instance.

The next scheduled scan detected the missing tag and reported FAIL.

### Test 5: Compliance recovery

The Owner tag was restored.

A subsequent scheduled scan automatically reported PASS.

### Test 6: HTTPS redirect

HTTP requests were redirected to HTTPS while preserving the requested path and query string.

### Test 7: Automatic dashboard refresh

The dashboard timestamp updated automatically without a manual browser reload.

### Test 8: Stale-data warning

The collector scheduling service was temporarily paused and an old report was used for the test.

The dashboard displayed a stale-data warning.

After normal scheduling was restored and a fresh report was generated, the warning disappeared.

### Test 9: Ansible repeatability

The configuration playbooks were executed again to verify that the servers remained correctly configured without unintended changes.

## 15. Security Measures

The project follows these security practices:

- Read-only AWS permissions for monitoring.
- Restricted SSH access.
- Restricted dashboard network access.
- HTTPS dashboard communication.
- Required resource tagging.
- No AWS credentials committed to GitHub.
- No SSH private keys committed to GitHub.
- No TLS private keys committed to GitHub.
- Terraform state and private variable files excluded from version control.
- Raw monitoring reports kept outside the public web directory.

## 16. Git and GitHub

Git is used to track project development.

The project source code is maintained in GitHub.

The repository uses version control to preserve changes and support collaboration.

Private credentials, keys, state files, and local configuration files are excluded using `.gitignore`.

## 17. Fresh Codespace and Viva Demonstration

To reproduce the deployment in a fresh Codespace:

1. Open the GitHub repository in a new Codespace.
2. Install or prepare the required tools.
3. Restore the required private deployment files securely.
4. Update network allowlist values for the new Codespace and browser IP addresses.
5. Authenticate with AWS.
6. Initialize Terraform.
7. Run the deployment command.

Main deployment command:

```bash
cd /workspaces/CC/Projects/Project-1-resource-compliance-dashboard/terraform && terraform apply
```

The Terraform workflow provisions infrastructure and invokes Ansible configuration automatically.

A fresh deployment must use a clean Terraform state. Do not restore an old state file after destroying the original AWS infrastructure.

## 18. Troubleshooting

### AWS authentication problem

Verify authentication:

```bash
aws sts get-caller-identity
```

### Terraform initialization problem

Run:

```bash
terraform init
```

### Ansible inventory problem

Check:

```bash
ansible-inventory -i ansible/inventory/aws_ec2.aws_ec2.yml --graph
```

### SSH connection problem

Verify the SSH key path and file permissions. Also check the Codespace IP allowlist in the Terraform variables.

### Dashboard not updating

Check the latest JSON report, collector log, cron service, and browser network access.

### HTTPS problem

Verify the dashboard certificate, certificate trust, and Nginx configuration.

## 19. AWS Cost Management

AWS resources can incur charges while running.

After project demonstration and submission:

1. Review the Terraform destroy plan.
2. Destroy project-owned infrastructure.
3. Verify that project-owned EC2 instances and networking resources have been removed.
4. Check for leftover storage, public IP addresses, or other chargeable resources.
5. Keep the project source code and encrypted private backup separately.

## 20. Project Limitations

- Monitoring is focused on the configured EC2 resources.
- The collector runs once per minute.
- Dashboard data is refreshed every 10 seconds.
- The project performs read-only monitoring and does not automatically remediate violations.
- Health checks depend on the configured HTTP endpoints.

## 21. Expected Outcome

The completed system provides a centralized view of selected AWS resources and their compliance status.

It automatically discovers resources, checks their configuration, detects compliance violations, and displays the latest results through a secure web dashboard.

## 22. Conclusion

The AWS Resource Inventory and Compliance Dashboard demonstrates Infrastructure as Code, configuration management, automated monitoring, AWS security practices, and web-based reporting.

Terraform provisions the infrastructure, Ansible configures the servers, Bash and AWS CLI perform compliance monitoring, and Nginx provides secure HTTPS access to the dashboard.

The project demonstrates automated deployment, continuous compliance checks, violation detection, recovery verification, and live dashboard updates.

## 23. Project Information

**Project:** AWS Resource Inventory and Compliance Dashboard
**Cloud Provider:** Amazon Web Services
**Region:** Asia Pacific (Singapore) — ap-southeast-1
**Infrastructure Tool:** Terraform
**Configuration Tool:** Ansible
**Monitoring:** Bash and AWS CLI
**Web Server:** Nginx
**Dashboard:** HTML, CSS, and JavaScript
