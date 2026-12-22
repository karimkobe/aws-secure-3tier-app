`markdown
# Secure 3-Tier App on AWS

I built a three-tier web application on AWS with Terraform: only the load
balancer is public, my app servers run in private subnets, and my database
accepts connections only from the app tier.

## Architecture

```mermaid
flowchart LR
    Internet --> ALB[Application Load Balancer<br/>public subnets]
    ALB --> App[App servers - Auto Scaling<br/>private subnets, 2 AZs]
    App --> DB[(RDS PostgreSQL<br/>private subnets)]
    App -. outbound only .-> NAT[NAT Gateway]
    NAT -.-> Internet
