#!/bin/bash

# AWS ECR Setup Script for Research Paper Management System
# This script creates ECR repositories and builds/pushes Docker images

set -e

# Configuration
AWS_REGION="ap-south-1"
STACK_NAME="research-paper-management"

echo "🚀 Setting up ECR repositories and Docker images for Research Paper Management System"
echo "=================================================================================="

# Get AWS Account ID
AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
echo "📋 AWS Account ID: $AWS_ACCOUNT_ID"
echo "🌍 AWS Region: $AWS_REGION"

# Create ECR repositories
echo ""
echo "📦 Creating ECR repositories..."

aws ecr create-repository --repository-name research-paper-management-backend --region $AWS_REGION --output table || echo "Backend repository already exists"
aws ecr create-repository --repository-name research-paper-management-frontend --region $AWS_REGION --output table || echo "Frontend repository already exists"
aws ecr create-repository --repository-name research-paper-management-mysql --region $AWS_REGION --output table || echo "MySQL repository already exists"

# Login to ECR
echo ""
echo "🔐 Logging into ECR..."
aws ecr get-login-password --region $AWS_REGION | docker login --username AWS --password-stdin $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com

# Build and push Backend
echo ""
echo "🔧 Building and pushing Backend image..."
cd backend
docker build -t research-paper-management-backend .
docker tag research-paper-management-backend:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-backend:latest
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-backend:latest
echo "✅ Backend image pushed successfully"

# Build and push Frontend
echo ""
echo "🎨 Building and pushing Frontend image..."
cd ../frontend
docker build -t research-paper-management-frontend .
docker tag research-paper-management-frontend:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-frontend:latest
docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-frontend:latest
echo "✅ Frontend image pushed successfully"

# Build and push MySQL (if Dockerfile.mysql exists)
echo ""
echo "🗄️ Building and pushing MySQL image..."
cd ..
if [ -f "Dockerfile.mysql" ]; then
    docker build -t research-paper-management-mysql -f Dockerfile.mysql .
    docker tag research-paper-management-mysql:latest $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-mysql:latest
    docker push $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-mysql:latest
    echo "✅ MySQL image pushed successfully"
else
    echo "⚠️ Dockerfile.mysql not found, using standard MySQL image"
fi

echo ""
echo "🎉 ECR setup complete!"
echo ""
echo "📋 Next steps:"
echo "1. Run: aws cloudformation deploy --template-file aws/cloudformation-template.yml --stack-name $STACK_NAME --capabilities CAPABILITY_NAMED_IAM --region $AWS_REGION"
echo "2. Monitor deployment in AWS Console"
echo "3. Check ECS service status once deployment completes"
echo ""
echo "🔗 ECR Repository URLs:"
echo "Backend:  $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-backend:latest"
echo "Frontend: $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-frontend:latest"
echo "MySQL:    $AWS_ACCOUNT_ID.dkr.ecr.$AWS_REGION.amazonaws.com/research-paper-management-mysql:latest"
