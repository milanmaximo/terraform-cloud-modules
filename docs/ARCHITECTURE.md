# Architecture Guide

Reference architectures and design patterns for cloud infrastructure.

## Three-Tier Web Application

Standard web application architecture with presentation, application, and data tiers.

```
┌─────────────────────────────────────────┐
│           Internet Gateway              │
└────────────┬────────────────────────────┘
             │
┌────────────▼────────────────────────────┐
│    Application Load Balancer (ALB)     │
│          (Public Subnets)               │
└────────────┬────────────────────────────┘
             │
┌────────────▼────────────────────────────┐
│     ECS Fargate / EKS Workloads        │
│         (Private Subnets)               │
└────────────┬────────────────────────────┘
             │
┌────────────▼────────────────────────────┐
│       RDS Aurora Serverless             │
│         (Private Subnets)               │
└─────────────────────────────────────────┘
```

### Components

- **VPC**: Multi-AZ with public and private subnets
- **ALB**: Load distribution and SSL termination
- **ECS Fargate**: Containerized application tier
- **Aurora Serverless**: Auto-scaling database
- **ElastiCache**: Session storage and caching
- **S3**: Static assets and backups
- **CloudFront**: Global content delivery

### Example Implementation

See `examples/simple-web-app/` for complete implementation.

## Kubernetes on AWS (EKS)

Production-grade Kubernetes cluster on AWS.

```
┌─────────────────────────────────────────┐
│              VPC (10.0.0.0/16)          │
│  ┌─────────────────────────────────┐   │
│  │  Public Subnets                 │   │
│  │  - NAT Gateways                 │   │
│  │  - Load Balancers               │   │
│  └─────────────────────────────────┘   │
│  ┌─────────────────────────────────┐   │
│  │  Private Subnets                │   │
│  │  - EKS Control Plane ENIs       │   │
│  │  - EKS Worker Nodes             │   │
│  │  - RDS Databases                │   │
│  └─────────────────────────────────┘   │
└─────────────────────────────────────────┘
```

### Components

- **EKS Control Plane**: Managed Kubernetes masters
- **Managed Node Groups**: Auto-scaled worker nodes
- **IRSA**: IAM Roles for Service Accounts
- **VPC CNI**: Pod networking
- **EBS CSI**: Persistent volumes
- **ALB Ingress Controller**: External access

### Add-ons

- **Cluster Autoscaler**: Auto-scale nodes
- **Metrics Server**: Resource metrics
- **CoreDNS**: DNS resolution
- **AWS Load Balancer Controller**: Service integration

### Example Implementation

See `examples/eks-cluster/` for complete implementation.

## Static Website with CDN

Global static website with CloudFront CDN.

```
┌──────────┐     ┌──────────────┐     ┌──────────┐
│  Route53 │────▶│  CloudFront  │────▶│ S3 Bucket│
│   (DNS)  │     │    (CDN)     │     │ (Origin) │
└──────────┘     └──────────────┘     └──────────┘
                        │
                 ┌──────▼───────┐
                 │   ACM SSL    │
                 │ Certificate  │
                 └──────────────┘
```

### Components

- **S3**: Static file hosting
- **CloudFront**: Global CDN with 400+ edge locations
- **Route53**: DNS management
- **ACM**: SSL/TLS certificates
- **WAF**: Web application firewall

### Features

- HTTPS by default
- Gzip compression
- Custom error pages
- Cache invalidation
- Geographic restrictions

### Example Implementation

See `examples/static-website/` for complete implementation.

## Microservices Architecture

Event-driven microservices with queuing and pub/sub.

```
┌─────────┐     ┌─────────┐     ┌─────────┐
│ Service │────▶│   SNS   │────▶│ Service │
│    A    │     │ (Topic) │     │    B    │
└─────────┘     └─────────┘     └─────────┘
                     │
                ┌────▼────┐
                │   SQS   │
                │ (Queue) │
                └────┬────┘
                     │
                ┌────▼────┐
                │ Service │
                │    C    │
                └─────────┘
```

### Components

- **ECS Fargate**: Containerized services
- **SNS**: Pub/sub messaging
- **SQS**: Message queuing with DLQ
- **API Gateway**: API management
- **Lambda**: Serverless functions
- **DynamoDB**: NoSQL database
- **ElastiCache**: Distributed cache

### Patterns

- **Fan-out**: SNS to multiple SQS queues
- **Dead Letter Queue**: Failed message handling
- **Circuit Breaker**: Fault tolerance
- **Saga Pattern**: Distributed transactions

## Multi-Region Architecture

High availability across regions.

```
┌─────────────────────────────────────────┐
│          Route53 (Health Checks)        │
└──────────┬─────────────────┬────────────┘
           │                 │
  ┌────────▼────────┐ ┌─────▼──────────┐
  │   us-east-1     │ │   eu-west-1    │
  │  ┌──────────┐   │ │  ┌──────────┐  │
  │  │   EKS    │   │ │  │   EKS    │  │
  │  └──────────┘   │ │  └──────────┘  │
  │  ┌──────────┐   │ │  ┌──────────┐  │
  │  │  Aurora  │◀──┼─┼─▶│  Aurora  │  │
  │  │  Global  │   │ │  │  Global  │  │
  │  └──────────┘   │ │  └──────────┘  │
  └─────────────────┘ └─────────────────┘
```

### Components

- **Route53**: Health-based routing
- **Aurora Global Database**: Multi-region replication
- **S3 Cross-Region Replication**: Asset replication
- **ECR Replication**: Container image distribution
- **Secrets Manager Replication**: Secret replication

### Failover

- Automated health checks
- Automatic failover
- RPO: < 1 second
- RTO: < 1 minute

## Security Architecture

Defense in depth approach.

```
┌─────────────────────────────────────────┐
│             CloudFront + WAF            │ ← Layer 7
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│              Network ACL                │ ← Layer 4
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│           Security Groups               │ ← Instance
└──────────────┬──────────────────────────┘
               │
┌──────────────▼──────────────────────────┐
│          IAM + IRSA Policies            │ ← Identity
└─────────────────────────────────────────┘
```

### Layers

1. **Edge Protection**: CloudFront + WAF
2. **Network**: NACLs + Security Groups
3. **Identity**: IAM policies + IRSA
4. **Data**: Encryption at rest (KMS)
5. **Transit**: TLS/SSL encryption
6. **Monitoring**: CloudWatch + CloudTrail

## Monitoring Architecture

Comprehensive observability.

```
┌─────────────────────────────────────────┐
│         Application Logs                │
└──────────┬──────────────────────────────┘
           │
┌──────────▼──────────────────────────────┐
│         CloudWatch Logs                 │
└──────────┬──────────────────────────────┘
           │
┌──────────▼──────────────────────────────┐
│      Log Aggregation (S3)               │
└──────────┬──────────────────────────────┘
           │
┌──────────▼──────────────────────────────┐
│    Metrics & Dashboards                 │
│    (CloudWatch / Grafana)               │
└─────────────────────────────────────────┘
```

### Components

- **CloudWatch Logs**: Centralized logging
- **CloudWatch Metrics**: Resource metrics
- **CloudWatch Alarms**: Automated alerts
- **SNS**: Alert notifications
- **Lambda**: Log processing
- **S3**: Long-term storage

## Cost Optimization

### Reserved Capacity Strategy

- **On-Demand**: Variable workloads (20%)
- **Reserved**: Baseline capacity (60%)
- **Spot**: Batch/fault-tolerant (20%)

### Scaling Strategy

- **Horizontal**: Add more instances
- **Vertical**: Larger instance types
- **Auto Scaling**: Dynamic adjustment
- **Scheduled**: Predictable patterns

### Storage Tiers

- **S3 Standard**: Frequent access
- **S3 IA**: Infrequent access (>30 days)
- **S3 Glacier**: Archive (>90 days)
- **S3 Intelligent-Tiering**: Automatic

## Performance Optimization

### Caching Strategy

```
Client ────▶ CloudFront ────▶ ALB ────▶ App ────▶ Database
   TTL: 1 day      TTL: 1 hour    ElastiCache
```

### Database Optimization

- **Read Replicas**: Scale read operations
- **Aurora Serverless**: Auto-scaling capacity
- **ElastiCache**: Query result caching
- **Connection Pooling**: Reuse connections

### Network Optimization

- **CloudFront**: Edge caching
- **VPC Endpoints**: Private AWS connectivity
- **Direct Connect**: Dedicated connection
- **Transit Gateway**: Hub-and-spoke networking
