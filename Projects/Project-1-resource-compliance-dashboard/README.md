# AWS Resource Inventory and Compliance Dashboard

## Project Overview

This project builds a live, read-only HTTPS dashboard for monitoring AWS
EC2 resources and checking their compliance status.

Terraform provisions the AWS infrastructure. Ansible configures the
dashboard and managed instances. AWS CLI and Bash collect inventory and
compliance information. Browser JavaScript refreshes the dashboard
automatically without a manual page reload.

## Project Architecture

The infrastructure consists of:

- One VPC
- One public subnet
- One dashboard EC2 instance
- Two managed EC2 instances
- Security groups controlling permitted traffic

The dashboard checks required tags, instance states, exposed ports,
and Nginx health.

## Directory Structure

| Directory | Purpose |
|---|---|
| terraform/ | Terraform infrastructure configuration |
| terraform/modules/network/ | VPC, subnet, routing and security groups |
| terraform/modules/compute/ | Dashboard and managed EC2 instances |
| ansible/ | Ansible inventory, playbooks and roles |
| ansible/roles/baseline/ | Baseline configuration for managed instances |
| ansible/roles/dashboard/ | Dashboard server and Nginx configuration |
| scripts/ | Bash inventory and compliance collection scripts |
| dashboard/ | HTML, CSS and JavaScript dashboard files |
| reports/ | Generated inventory and compliance reports |
| screenshots/ | Required project evidence screenshots |
| docs/ | Architecture and supporting documentation |
| report/ | Final PDF project report |

## Required Technology

- AWS
- Terraform
- Ansible
- AWS CLI
- Bash
- Nginx
- HTML, CSS and plain JavaScript
- Git and GitHub

## Security

- AWS resources are provisioned through Terraform.
- SSH access is restricted to the approved client IP address.
- AWS credentials, private keys, Terraform state and real variable files
  must never be committed to Git.
- The dashboard is served over HTTPS.
- HTTP is used only to redirect requests to HTTPS.

## Deployment

Deployment instructions will be added after the Terraform and Ansible
implementation has been completed and tested.

## Project Status

Implementation in progress.
