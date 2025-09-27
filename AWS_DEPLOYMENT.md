# AWS Deployment Guide

This guide will help you deploy the Research Paper Management System to AWS using GitHub Actions and AWS services.

## 🏗️ Architecture Overview

The system is deployed using:
- **AWS ECS Fargate** - Container orchestration
- **AWS ECR** - Container registry
- **AWS CloudFormation** - Infrastructure as Code
- **AWS Application Load Balancer** - Traffic distribution
- **AWS VPC** - Network isolation
- **GitHub Actions** - CI/CD pipeline

## 📋 Prerequisites

### 1. AWS Account Setup
- Create an AWS account
- Set up AWS CLI on your local machine
- Configure AWS credentials

### 2. GitHub Repository Setup
- Push your code to a GitHub repository
- Set up GitHub Secrets for AWS credentials

## 🔧 Setup Instructions

### Step 1: Configure AWS Credentials

1. **Create IAM User:**
   ```bash
   aws iam create-user --user-name research-paper-deploy
   ```

2. **Attach Policies:**
   ```bash
   aws iam attach-user-policy --user-name research-paper-deploy --policy-arn arn:aws:iam::aws:policy/AmazonECS_FullAccess
   aws iam attach-user-policy --user-name research-paper-deploy --policy-arn arn:aws:iam::aws:policy/AmazonEC2ContainerRegistryFullAccess
   aws iam attach-user-policy --user-name research-paper-deploy --policy-arn arn:aws:iam::aws:policy/CloudFormationFullAccess
   aws iam attach-user-policy --user-name research-paper-deploy --policy-arn arn:aws:iam::aws:policy/ElasticLoadBalancingFullAccess
   ```

3. **Create Access Keys:**
   ```bash
   aws iam create-access-key --user-name research-paper-deploy
   ```

### Step 2: Configure GitHub Secrets

In your GitHub repository, go to Settings → Secrets and variables → Actions, and add:

- `AWS_ACCESS_KEY_ID`: Your AWS access key
- `AWS_SECRET_ACCESS_KEY`: Your AWS secret key

### Step 3: Deploy Infrastructure

The deployment is automated through GitHub Actions, but you can also deploy manually:

```bash
# Make the script executable
chmod +x scripts/deploy.sh

# Run the deployment script
./scripts/deploy.sh
```

## 🚀 Deployment Process

### Automatic Deployment (GitHub Actions)

1. **Push to main branch** - Triggers automatic deployment
2. **Create Pull Request** - Triggers testing and preview deployment
3. **Manual trigger** - Use GitHub Actions workflow_dispatch

### Manual Deployment

1. **Build and push images:**
   ```bash
   # Build backend
   docker build -t research-paper-management-backend ./backend
   
   # Build frontend
   docker build -t research-paper-management-frontend ./frontend
   
   # Build MySQL
   docker build -t research-paper-management-mysql -f Dockerfile.mysql .
   ```

2. **Deploy infrastructure:**
   ```bash
   aws cloudformation deploy \
     --template-file aws/cloudformation-template.yml \
     --stack-name research-paper-management \
     --capabilities CAPABILITY_NAMED_IAM
   ```

## 📊 Monitoring and Management

### View Application Logs
```bash
# Get ECS cluster name
aws ecs list-clusters

# Get service name
aws ecs list-services --cluster research-paper-management-cluster

# View logs
aws logs describe-log-groups --log-group-name-prefix /aws/ecs/research-paper-management
```

### Scale Application
```bash
# Update service desired count
aws ecs update-service \
  --cluster research-paper-management-cluster \
  --service research-paper-management-service \
  --desired-count 3
```

### Update Application
```bash
# Force new deployment
aws ecs update-service \
  --cluster research-paper-management-cluster \
  --service research-paper-management-service \
  --force-new-deployment
```

## 🔍 Troubleshooting

### Common Issues

1. **Deployment fails with "No space left on device"**
   - Increase ECS task memory allocation
   - Check CloudFormation template for resource limits

2. **Application not accessible**
   - Check security group rules
   - Verify load balancer target group health
   - Check ECS service status

3. **Database connection issues**
   - Verify MySQL container is running
   - Check database credentials
   - Ensure proper network configuration

### Debug Commands

```bash
# Check ECS service status
aws ecs describe-services \
  --cluster research-paper-management-cluster \
  --services research-paper-management-service

# Check task status
aws ecs list-tasks \
  --cluster research-paper-management-cluster \
  --service-name research-paper-management-service

# Get task details
aws ecs describe-tasks \
  --cluster research-paper-management-cluster \
  --tasks <TASK_ARN>

# Check load balancer
aws elbv2 describe-load-balancers \
  --names research-paper-management-alb
```

## 💰 Cost Optimization

### Estimated Monthly Costs (us-east-1)
- **ECS Fargate (1 vCPU, 2GB RAM)**: ~$30
- **Application Load Balancer**: ~$20
- **ECR Storage (1GB)**: ~$1
- **CloudWatch Logs**: ~$5
- **Data Transfer**: ~$5

**Total: ~$60/month**

### Cost Optimization Tips
1. Use Fargate Spot for non-production workloads
2. Set up CloudWatch alarms for cost monitoring
3. Use smaller instance types for development
4. Implement auto-scaling based on demand

## 🔒 Security Best Practices

1. **Network Security**
   - Use private subnets for database containers
   - Implement security groups with least privilege
   - Enable VPC Flow Logs

2. **Container Security**
   - Use specific image tags instead of 'latest'
   - Scan images for vulnerabilities
   - Implement resource limits

3. **Access Control**
   - Use IAM roles with minimal permissions
   - Enable MFA for AWS console access
   - Rotate access keys regularly

## 📈 Scaling and Performance

### Horizontal Scaling
```bash
# Scale to 3 instances
aws ecs update-service \
  --cluster research-paper-management-cluster \
  --service research-paper-management-service \
  --desired-count 3
```

### Vertical Scaling
Update the CloudFormation template to increase:
- CPU allocation
- Memory allocation
- Database resources

### Auto Scaling
Add auto-scaling configuration to the CloudFormation template:
```yaml
AutoScalingGroup:
  Type: AWS::AutoScaling::AutoScalingGroup
  Properties:
    MinSize: 1
    MaxSize: 10
    DesiredCapacity: 3
```

## 🎯 Next Steps

1. **Set up monitoring** with CloudWatch dashboards
2. **Implement CI/CD** with multiple environments
3. **Add SSL/TLS** certificates for HTTPS
4. **Set up backup** strategies for the database
5. **Implement logging** and alerting

## 📞 Support

For issues or questions:
1. Check the troubleshooting section above
2. Review AWS CloudFormation stack events
3. Check ECS service and task logs
4. Verify security group and network ACL configurations

---

**Happy Deploying! 🚀**
