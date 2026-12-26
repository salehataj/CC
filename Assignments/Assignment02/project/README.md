# Terraform Multi-Tier Web Stack — Project Documentation

## 1. Project Overview

This directory contains the Terraform implementation for Cloud Computing Assignment 02 at Fatima Jinnah Women University.

The project deploys a multi-tier web architecture on Amazon Web Services (AWS). Terraform is used to provision the infrastructure, while EC2 User Data scripts configure the web servers automatically.

The architecture consists of:
- One public Nginx reverse proxy.
- Two primary Apache backend servers.
- One backup Apache backend server.
- AWS networking and security resources.

**AWS Region:** Asia Pacific (Singapore) — `ap-southeast-1`

## 2. Architecture

```text
                 Internet
                    |
                    |
             Nginx Reverse Proxy
                HTTP :80
               HTTPS :443
                    |
             Apache Upstream
                    |
          +---------+---------+
          |         |         |
        Web-1     Web-2     Web-3
       Primary   Primary   Backup
```

Nginx acts as the public entry point and forwards requests to the private Apache backend servers.

Web-1 and Web-2 handle normal traffic. Web-3 is configured as the backup server for failover.

## 3. Terraform Project Structure

The project is organized into reusable Terraform modules and configuration files.

- **Root configuration:** Defines the main infrastructure, variables, local values and outputs.
- **Networking module:** Configures the public subnet, Internet Gateway and routing.
- **Security module:** Defines separate security groups for Nginx and Apache.
- **Webserver module:** Reusable module for provisioning and configuring EC2 web servers.
- **Scripts:** Contains startup and configuration scripts used by EC2 instances.

## 4. Infrastructure Components

| Component | Purpose |
|---|---|
| VPC | Provides the AWS virtual network |
| Public subnet | Hosts the public-facing Nginx server |
| Internet Gateway | Enables internet connectivity |
| Route table | Controls network routing |
| Nginx security group | Controls proxy access |
| Backend security group | Restricts Apache access |
| Nginx EC2 | Public reverse proxy |
| Apache EC2 instances | Backend web servers |

## 5. Server Configuration

### Nginx Reverse Proxy

Nginx is configured to provide:

- HTTP-to-HTTPS redirection.
- HTTPS using a self-signed TLS certificate.
- Reverse proxy functionality.
- Load balancing using the `least_conn` method.
- Response caching.
- Backup backend failover.
- Security response headers.
- A health endpoint.

### Apache Backend Servers

Three Apache servers provide backend web content.

- `web-1`: Primary backend.
- `web-2`: Primary backend.
- `web-3`: Backup backend.

Each backend provides an identifiable response so that load balancing and failover can be tested.

## 6. Advanced Nginx Features

The implementation includes:

1. **Caching:** Demonstrates cache MISS and HIT responses.
2. **Load balancing:** Distributes requests between primary backends.
3. **Failover:** Activates the backup backend when both primary servers are unavailable.
4. **Custom error pages:** Handles HTTP 404, 502 and 503 responses.
5. **Rate limiting:** Restricts excessive requests to the backend-check endpoint.
6. **Health monitoring:** A Bash script periodically checks backend availability and records health status in a log file.

## 7. Deployment and Validation

The following commands are used when setting up the project in an environment with Terraform and AWS CLI configured.

```bash
terraform init
terraform fmt -check -recursive
terraform validate
terraform plan
```

Review the execution plan before deploying.

```bash
terraform apply
```

After deployment, inspect the Terraform outputs and verify the web servers and Nginx configuration.

**Important:** AWS deployment can incur charges. Only apply the infrastructure when required for testing and when the AWS account and region have been verified.

## 8. Testing

The implementation was tested for:

- Successful HTTPS access.
- HTTP-to-HTTPS redirection.
- Responses from both primary Apache servers.
- Load-balancing behavior.
- Cache MISS and HIT responses.
- Backup server activation.
- Restoration of primary backends.
- TLS certificate and security headers.
- Custom error responses.
- HTTP 429 rate-limit responses.
- Backend health monitoring and recovery logging.

Screenshots documenting the tests are maintained in the assignment's `screenshots/` directory.

## 9. Security Considerations

- Apache backend access is restricted to the Nginx security group.
- SSH access is restricted to the authorized Codespace IP address.
- HTTP requests are redirected to HTTPS.
- Security response headers are configured in Nginx.
- Sensitive credentials and Terraform state files must not be committed to GitHub.
- The lab uses a self-signed certificate, which is not equivalent to a publicly trusted production certificate.

## 10. Cleanup

After completing the tests, the Terraform-managed AWS resources were destroyed to prevent unnecessary ongoing infrastructure charges.

For a future deployment, first inspect the Terraform destroy plan and verify that it targets only the assignment resources.

```bash
terraform plan -destroy
terraform destroy
```

## 11. Technologies Used

- Amazon Web Services (AWS)
- Terraform
- Git and GitHub
- GitHub Codespaces
- Nginx
- Apache HTTP Server
- Amazon Linux 2023
- Bash
- OpenSSL
- AWS CLI

---

**Course:** Cloud Computing  
**Assignment:** Assignment 02 — Deploy a Multi-Tier Web Stack with Terraform and Nginx  
**Department:** Software Engineering  
**University:** Fatima Jinnah Women University  
**GitHub:** [salehataj/CC](https://github.com/salehataj/CC)
