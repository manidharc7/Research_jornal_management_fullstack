# 🚀 AWS Deployment Guide - Research Paper Management System

## ⚠️ **BEFORE Running CloudFormation Deploy**

Your CloudFormation template references ECR images that don't exist yet. Follow these steps:

### **Step 1: Create ECR Repositories**

```bash
# Set your AWS region
export AWS_REGION="ap-south-1"
export AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)

# Create ECR repositories
aws ecr create-repository --repository-name research-paper-management-backend --region $AWS_REGION
aws ecr create-repository --repository-name research-paper-management-frontend --region $AWS_REGION
aws ecr create-repository --repository-name research-paper-management-mysql --region $AWS_REGION
```

### **Step 2: Build and Push Docker Images**

```bash
# Login to ECR
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# Build and push Backend
cd backend
docker build -t research-paper-management-backend .
docker tag research-paper-management-backend:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-backend:latest
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-backend:latest

# Build and push Frontend
cd ../frontend
docker build -t research-paper-management-frontend .
docker tag research-paper-management-frontend:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-frontend:latest
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-frontend:latest

# Build and push MySQL (if you have a custom MySQL image)
cd ..
docker build -t research-paper-management-mysql -f Dockerfile.mysql .
docker tag research-paper-management-mysql:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-mysql:latest
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-mysql:latest
```

### **Step 3: Update CloudFormation Template**

Update the ECR image references in your CloudFormation template to use the correct account ID and region.

### **Step 4: Deploy CloudFormation**

```bash
aws cloudformation deploy \
  --template-file aws/cloudformation-template.yml \
  --stack-name research-paper-management \
  --capabilities CAPABILITY_NAMED_IAM \
  --region ap-south-1
```

## 🎯 **What Happens After Deployment**

### **1. Infrastructure Created (5-10 minutes)**
- VPC with public/private subnets
- Application Load Balancer
- ECS Cluster with Fargate
- Security Groups and IAM Roles
- CloudWatch Log Groups

### **2. ECS Service Deployment (10-15 minutes)**
- ECS tasks will start pulling images from ECR
- MySQL container starts first
- Backend container starts after MySQL
- Frontend container starts after backend
- Load balancer health checks begin

### **3. Application Access**
- **Load Balancer DNS**: Available in CloudFormation outputs
- **Frontend**: `http://<ALB-DNS>/`
- **Backend API**: `http://<ALB-DNS>/api/`

### **4. Monitoring & Logs**
- **CloudWatch Logs**: `/aws/ecs/research-paper-management`
- **ECS Service**: Monitor task health
- **Load Balancer**: Check target group health

## 🔧 **Post-Deployment Verification**

### **1. Check ECS Service Status**
```bash
aws ecs describe-services \
  --cluster research-paper-management-cluster \
  --services research-paper-management-service \
  --region ap-south-1
```

### **2. Check Load Balancer Health**
```bash
aws elbv2 describe-target-health \
  --target-group-arn <TARGET_GROUP_ARN> \
  --region ap-south-1
```

### **3. Test Application**
```bash
# Get Load Balancer DNS
ALB_DNS=$(aws cloudformation describe-stacks \
  --stack-name research-paper-management \
  --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerDNS`].OutputValue' \
  --output text \
  --region ap-south-1)

# Test health endpoint
curl http://$ALB_DNS/api/health

# Test frontend
curl http://$ALB_DNS/
```

## 🚨 **Common Issues & Solutions**

### **Issue 1: ECR Images Not Found**
- **Solution**: Ensure images are pushed to ECR before deployment
- **Check**: `aws ecr describe-images --repository-name research-paper-management-backend`

### **Issue 2: ECS Tasks Failing to Start**
- **Solution**: Check CloudWatch logs for container startup errors
- **Check**: ECS service events and task definition

### **Issue 3: Load Balancer Health Checks Failing**
- **Solution**: Verify backend health endpoint is accessible
- **Check**: Security group rules and container port mappings

### **Issue 4: Database Connection Issues**
- **Solution**: Ensure MySQL container is running and accessible
- **Check**: Database connection string and credentials

## 📊 **Monitoring Setup**

### **1. CloudWatch Alarms**
```bash
# Create alarm for ECS service
aws cloudwatch put-metric-alarm \
  --alarm-name "ECS-Service-Health" \
  --alarm-description "ECS Service Health Check" \
  --metric-name "RunningTaskCount" \
  --namespace "AWS/ECS" \
  --statistic "Average" \
  --period 300 \
  --threshold 1 \
  --comparison-operator "LessThanThreshold" \
  --evaluation-periods 2 \
  --region ap-south-1
```

### **2. Application Logs**
- **Backend Logs**: `/aws/ecs/research-paper-management/backend`
- **Frontend Logs**: `/aws/ecs/research-paper-management/frontend`
- **MySQL Logs**: `/aws/ecs/research-paper-management/mysql`

## 🎉 **Success Indicators**

✅ **CloudFormation Stack**: `CREATE_COMPLETE` status
✅ **ECS Service**: `ACTIVE` with running tasks
✅ **Load Balancer**: Healthy targets
✅ **Application**: Accessible via ALB DNS
✅ **Database**: MySQL container running and accessible
✅ **API**: Health endpoint responding
✅ **Frontend**: React app loading successfully

## 🔄 **Next Steps After Deployment**

1. **Test all functionality**:
   - User registration/login
   - Paper submission
   - Review assignment
   - Admin dashboard

2. **Set up monitoring**:
   - CloudWatch alarms
   - Application performance monitoring
   - Error tracking

3. **Configure domain** (optional):
   - Route 53 hosted zone
   - SSL certificate via ACM
   - Custom domain mapping

4. **Backup strategy**:
   - RDS for MySQL (if migrating from container)
   - S3 for file storage
   - Automated backups

---

**Ready to deploy? Start with Step 1 above! 🚀**
