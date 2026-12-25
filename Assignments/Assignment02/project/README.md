# Assignment 02: Deploy a Multi-Tier Web Stack with Terraform and Nginx

**Course:** Cloud Computing
**University:** Fatima Jinnah Women University (FJWU)
**Cloud Provider:** Amazon Web Services (AWS)
**Infrastructure as Code:** Terraform
**Web Technologies:** Nginx and Apache HTTP Server
**AWS Region:** Asia Pacific (Singapore) — `ap-southeast-1`

---

## 1. Project Overview

This project deploys a multi-tier web infrastructure on Amazon Web Services (AWS) using Terraform.

The infrastructure consists of:

- One Virtual Private Cloud (VPC).
- One public subnet.
- One Internet Gateway.
- One route table with an internet route.
- Two security groups.
- One Nginx reverse proxy server.
- Three Apache backend servers.

Nginx acts as the entry point for incoming web traffic. It forwards requests to Apache backend servers using their private IP addresses.

The project demonstrates infrastructure automation, network isolation, HTTPS, reverse proxying, load balancing, caching, failover, custom error pages, rate limiting, and backend health monitoring.

## 2. Architecture

The following diagram illustrates the deployed infrastructure:

```mermaid
flowchart TD
    U["Web Client"] -->|HTTP / HTTPS| N["Nginx Reverse Proxy"]
    N -->|HTTP| W1["Apache Backend 1"]
    N -->|HTTP| W2["Apache Backend 2"]
    N -.->|Backup| W3["Apache Backend 3"]
    N --> C["Nginx Cache"]
    H["Health Monitoring Script"] --> W1
    H --> W2
    H --> W3
    subgraph AWS["AWS Cloud"]
        subgraph VPC["Project VPC"]
            subgraph SUBNET["Public Subnet"]
                N
                W1
                W2
                W3
            end
        end
    end
```

**Request flow:**

1. A client sends an HTTP or HTTPS request to the Nginx server.
2. HTTP requests are redirected to HTTPS.
3. Nginx receives the HTTPS request.
4. Nginx forwards the request to an Apache backend through its private IP address.
5. The backend returns the requested webpage.
6. Nginx sends the response to the client.

## 3. Technologies Used

| Technology | Purpose |
|---|---|
| AWS | Cloud infrastructure provider |
| Terraform | Infrastructure provisioning |
| Amazon VPC | Network isolation |
| EC2 | Virtual servers |
| Security Groups | Network traffic control |
| Internet Gateway | Internet connectivity |
| Nginx | Reverse proxy and load balancer |
| Apache HTTP Server | Backend web servers |
| OpenSSL | Self-signed SSL certificate |
| Bash | Automation and health monitoring |
| Git and GitHub | Version control |

## 4. Project Structure

The project is organized into reusable Terraform modules and supporting scripts.

```text
Assignment02/
├── project/
│   ├── main.tf
│   ├── variables.tf
│   ├── outputs.tf
│   ├── locals.tf
│   ├── providers.tf
│   ├── terraform.tfvars.example
│   ├── .gitignore
│   ├── README.md
│   ├── modules/
│   │   ├── networking/
│   │   ├── security/
│   │   └── webserver/
│   └── scripts/
│       ├── apache-setup.sh
│       ├── nginx-setup.sh
│       └── backend-health-check.sh
└── screenshots/
```

## 5. AWS Infrastructure

### 5.1 Virtual Private Cloud

A dedicated VPC provides an isolated network environment for the project.

| Component | Configuration |
|---|---|
| AWS Region | `ap-southeast-1` |
| Availability Zone | `ap-southeast-1a` |
| VPC CIDR | `10.0.0.0/16` |
| Public Subnet CIDR | `10.0.10.0/24` |
| Internet Gateway | Attached to the VPC |
| Route Table | Internet route through the Internet Gateway |

The public subnet allows the EC2 instances to communicate with the internet. Security group rules restrict access to the backend web services.

### 5.2 EC2 Instances

The infrastructure contains four EC2 instances.

| Server | Role | Operating System |
|---|---|---|
| Nginx | Reverse proxy and load balancer | Amazon Linux |
| web-1 | Apache backend | Amazon Linux |
| web-2 | Apache backend | Amazon Linux |
| web-3 | Apache backup backend | Amazon Linux |

The instances use the configured EC2 instance type and Amazon Machine Image (AMI) defined in the Terraform variables.

### 5.3 Security Groups

Two security groups control access to the infrastructure.

**Nginx Security Group**

| Protocol | Port | Source | Purpose |
|---|---:|---|---|
| TCP | 22 | Codespace public IP `/32` | SSH administration |
| TCP | 80 | `0.0.0.0/0` | HTTP requests and HTTPS redirection |
| TCP | 443 | `0.0.0.0/0` | HTTPS requests |
| All | All | Outbound | Outgoing communication |

**Backend Security Group**

| Protocol | Port | Source | Purpose |
|---|---:|---|---|
| TCP | 22 | Codespace public IP `/32` | SSH administration |
| TCP | 80 | Nginx Security Group | Backend HTTP traffic |
| All | All | Outbound | Outgoing communication |

Backend HTTP access is restricted to the Nginx security group. This prevents direct public access to the Apache web services through their HTTP ports.

The Codespace IP address used for SSH access must be updated if the Codespace's public egress IP changes.

## 6. Terraform Implementation

Terraform is used to provision the AWS infrastructure through Infrastructure as Code (IaC).

The root configuration uses separate modules to organize the infrastructure.

### 6.1 Networking Module

The networking module creates:

- A VPC.
- A public subnet.
- An Internet Gateway.
- An internet route in the VPC's main route table.

### 6.2 Security Module

The security module creates:

- Nginx security group.
- Backend security group.
- Inbound and outbound traffic rules.

### 6.3 Webserver Module

The webserver module provisions EC2 instances and configures their key pairs and startup scripts.

The configuration uses Terraform `templatefile()` to pass required values to the setup scripts.

Instance metadata access is configured to require IMDSv2.

### 6.4 Terraform Commands

Run these commands from the project directory in the Codespace.

Initialize Terraform:

```bash
terraform init
```

Validate the configuration:

```bash
terraform validate
```

Review the execution plan:

```bash
terraform plan
```

Deploy the infrastructure:

```bash
terraform apply
```

Review deployed resources:

```bash
terraform state list
```

Display Terraform outputs:

```bash
terraform output
```

**Note:** The deployment command creates billable AWS resources. Only deploy when required for the assignment.

## 7. Apache Backend Configuration

The `apache-setup.sh` script configures each backend server.

The script performs the following operations:

1. Installs Apache HTTP Server.
2. Enables the Apache service.
3. Starts the Apache service.
4. Retrieves instance metadata using IMDSv2.
5. Creates a webpage identifying the backend server.

Each backend displays its own server identity, allowing requests to be distinguished during load-balancing tests.

The Apache service runs on TCP port 80.

## 8. Nginx Reverse Proxy and Load Balancing

Nginx acts as the reverse proxy between web clients and the Apache backend servers.

The Nginx configuration uses an upstream group containing the private IP addresses of the backend instances.

The primary backends use the `least_conn` load-balancing method. The third backend is configured as a backup server.

**Important deployment note:** The initial Nginx bootstrap configuration contains placeholder upstream addresses. After deployment, the upstream addresses must be updated to the actual private IP addresses assigned to the backend EC2 instances. The deployed configuration must then be tested and reloaded.

Example upstream configuration:

```nginx
upstream apache_backend {
    least_conn;
    zone apache_backend 64k;

    server BACKEND_1_PRIVATE_IP:80 max_fails=1 fail_timeout=5s;
    server BACKEND_2_PRIVATE_IP:80 max_fails=1 fail_timeout=5s;
    server BACKEND_3_PRIVATE_IP:80 backup max_fails=1 fail_timeout=5s;

    keepalive 16;
}
```

Replace the placeholder addresses with the actual private IP addresses before using this example.

## 9. HTTPS and SSL Configuration

HTTPS is configured on the Nginx server.

The Nginx setup script installs OpenSSL and generates a self-signed SSL certificate.

The certificate includes the Nginx server's public IP address as a Subject Alternative Name (SAN).

The HTTPS configuration:

- Listens on TCP port 443.
- Uses the generated SSL certificate and private key.
- Supports TLS 1.2 and TLS 1.3.
- Redirects HTTP traffic to HTTPS.

Because the certificate is self-signed, browsers and clients may display a certificate trust warning. This is expected unless the certificate is explicitly trusted by the client.

## 10. HTTP Security Headers

The HTTPS server configuration includes the following response headers:

| Header | Purpose |
|---|---|
| `X-Content-Type-Options` | Helps prevent MIME-type sniffing |
| `X-Frame-Options` | Restricts framing of the webpage |
| `Referrer-Policy` | Controls referrer information |

These headers provide additional browser-side security protections.

## 11. Nginx Caching

Nginx caching reduces repeated requests to the backend servers.

The configuration uses a cache zone named `assignment_cache`.

The cache is configured with:

- A maximum cache size of 100 MB.
- An inactivity period of 60 minutes.
- A cache validity period of 10 minutes for HTTP 200 responses.
- GET and HEAD request caching.

The response header `X-Cache-Status` is used to identify the cache result.

Common cache statuses:

| Status | Meaning |
|---|---|
| MISS | The response was not available in the cache |
| HIT | The response was served from the cache |
| BYPASS | The request bypassed the cache |

The `/backend-check` endpoint has caching disabled so that repeated requests can be used for testing and monitoring.

## 12. Backend Failover

The Nginx upstream configuration defines two primary Apache servers and one backup server.

The backup backend is marked with the Nginx `backup` directive.

When both primary backends become unavailable, Nginx can forward requests to the backup server.

The failover test involves:

1. Stopping the Apache service on the first primary backend.
2. Stopping the Apache service on the second primary backend.
3. Sending a request through the Nginx public endpoint.
4. Verifying that the backup backend serves the response.
5. Restoring both primary Apache services.

This demonstrates backend redundancy and failover behavior.

## 13. Custom Error Pages

Custom error pages are configured for:

- HTTP 404 — Not Found.
- HTTP 502 — Bad Gateway.
- HTTP 503 — Service Unavailable.

The pages are stored under:

```text
/usr/share/nginx/html/errors/
```

The Nginx configuration uses `error_page` directives and an internal `/errors/` location to serve these pages.

Custom error pages provide meaningful responses instead of generic server error pages.

## 14. Request Rate Limiting

Nginx rate limiting is configured to control the number of incoming requests from an individual client IP address.

The configuration uses:

```nginx
limit_req_zone $binary_remote_addr zone=assignment_limit:10m rate=2r/s;
```

The `/backend-check` endpoint applies:

```nginx
limit_req zone=assignment_limit burst=3 nodelay;
limit_req_status 429;
```

This configuration allows a rate of two requests per second with a burst allowance of three requests.

Requests exceeding the configured limit can receive:

```text
HTTP 429 Too Many Requests
```

The rate-limiting test sends multiple rapid requests to verify the behavior.

## 15. Backend Health Monitoring

The project includes a Bash script:

```text
scripts/backend-health-check.sh
```

The script checks the availability of the three Apache backend servers using HTTP requests.

For each backend, it:

1. Sends an HTTP request to the backend's private IP address.
2. Checks whether the request succeeds.
3. Records a `HEALTHY` or `FAILED` status.
4. Writes the result to the health monitoring log.

The log file on the Nginx server is:

```text
/var/log/backend-health.log
```

Run a single health check:

```bash
sudo /usr/local/bin/backend-health-check.sh --once
```

Start continuous monitoring:

```bash
sudo nohup /usr/local/bin/backend-health-check.sh >/dev/null 2>&1 </dev/null &
```

View the monitoring log:

```bash
sudo tail -f /var/log/backend-health.log
```

The continuous monitoring script checks the backends every 30 seconds.

**Important:** The script contains backend private IP addresses from the deployed environment. These addresses must be updated if the infrastructure is recreated with different private IP addresses.

## 16. Testing and Verification

The following tests are performed to verify the infrastructure.

| Test | Expected Result |
|---|---|
| Terraform validation | Configuration is valid |
| VPC deployment | VPC and subnet are created |
| Security group verification | Required inbound rules are present |
| Apache backend access | Each backend serves its webpage |
| Nginx reverse proxy | Requests reach Apache backends |
| HTTP redirection | HTTP redirects to HTTPS |
| HTTPS access | Nginx serves HTTPS responses |
| Load balancing | Requests reach available primary backends |
| Cache MISS | First eligible request misses the cache |
| Cache HIT | Repeated eligible request uses the cache |
| Failover | Backup backend serves requests when both primary backends are unavailable |
| Custom 404 page | Missing resource displays the custom 404 page |
| Custom 502 page | Backend failure displays the custom 502 page |
| Rate limiting | Excessive requests can return HTTP 429 |
| Health monitoring | Backend health is recorded in the log |
| Recovery | Restored backend services report healthy |

## 17. Troubleshooting

### Terraform validation errors

Run:

```bash
terraform fmt -recursive
terraform validate
```

### SSH connection problems

Check:

- The EC2 instance is running.
- The correct private SSH key is being used.
- The Codespace public egress IP is allowed in the security group.
- The instance has a reachable public IP.

### Nginx configuration errors

Test the configuration:

```bash
sudo nginx -t
```

Reload Nginx after successful validation:

```bash
sudo systemctl reload nginx
```

Check the service:

```bash
sudo systemctl status nginx
```

### Apache backend problems

Check the Apache service:

```bash
sudo systemctl status httpd
```

Start the service if required:

```bash
sudo systemctl start httpd
```

### Nginx logs

View access logs:

```bash
sudo tail -25 /var/log/nginx/access.log
```

View error logs:

```bash
sudo tail -25 /var/log/nginx/error.log
```

## 18. Resource Cleanup

AWS resources should be destroyed after all required tests and screenshots have been completed.

From the project directory, review the Terraform-managed resources:

```bash
terraform state list
```

Review the destruction plan:

```bash
terraform plan -destroy
```

Destroy the infrastructure only after confirming that the assignment evidence is complete:

```bash
terraform destroy
```

Verify the Terraform state after destruction:

```bash
terraform state list
```

The state should contain no remaining managed resources.

**Important:** Do not delete Terraform state files manually as a substitute for destroying the infrastructure. Ensure the AWS resources are removed to avoid unnecessary charges.

## 19. Security and Submission Notes

- Never commit AWS access keys, secret keys, private SSH keys, SSL private keys, or Terraform state files.
- Keep `terraform.tfvars` out of version control.
- Use `terraform.tfvars.example` as a configuration template.
- Restrict SSH access to the required Codespace public IP.
- Restrict backend HTTP access to the Nginx security group.
- Use HTTPS for client-facing requests.
- Verify the infrastructure before capturing final screenshots.
- Destroy AWS resources after completing the assignment and verifying the evidence.

## 20. Conclusion

This project demonstrates how Terraform can automate the deployment of a multi-tier web infrastructure on AWS.

The solution combines VPC networking, EC2 instances, security groups, Nginx reverse proxying, Apache backend servers, HTTPS, load balancing, caching, failover, custom error handling, request rate limiting, and backend health monitoring.

The implementation provides practical experience with Infrastructure as Code, cloud networking, web server administration, and infrastructure testing.

---

**Assignment:** Cloud Computing — Assignment 02
**University:** Fatima Jinnah Women University
**Cloud Provider:** Amazon Web Services
