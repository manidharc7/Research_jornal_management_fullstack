#!/bin/bash

# AWS Deployment Script for Research Paper Management System
# This script deploys the infrastructure and application to AWS

set -e

# Configuration
AWS_REGION="us-east-1"
STACK_NAME="research-paper-management"
ECR_REPOSITORY="research-paper-management"
ECS_CLUSTER="research-paper-management-cluster"
ECS_SERVICE="research-paper-management-service"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Function to print colored output
print_status() {
    echo -e "${GREEN}[INFO]${NC} $1"
}

print_warning() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

print_error() {
    echo -e "${RED}[ERROR]${NC} $1"
}

# Check if AWS CLI is installed
check_aws_cli() {
    if ! command -v aws &> /dev/null; then
        print_error "AWS CLI is not installed. Please install it first."
        exit 1
    fi
    print_status "AWS CLI is installed"
}

# Check if Docker is installed
check_docker() {
    if ! command -v docker &> /dev/null; then
        print_error "Docker is not installed. Please install it first."
        exit 1
    fi
    print_status "Docker is installed"
}

# Create ECR repositories
create_ecr_repositories() {
    print_status "Creating ECR repositories..."
    
    # Create backend repository
    aws ecr create-repository \
        --repository-name ${ECR_REPOSITORY}-backend \
        --region ${AWS_REGION} \
        --image-scanning-configuration scanOnPush=true \
        2>/dev/null || print_warning "Backend repository already exists"
    
    # Create frontend repository
    aws ecr create-repository \
        --repository-name ${ECR_REPOSITORY}-frontend \
        --region ${AWS_REGION} \
        --image-scanning-configuration scanOnPush=true \
        2>/dev/null || print_warning "Frontend repository already exists"
    
    # Create MySQL repository
    aws ecr create-repository \
        --repository-name ${ECR_REPOSITORY}-mysql \
        --region ${AWS_REGION} \
        --image-scanning-configuration scanOnPush=true \
        2>/dev/null || print_warning "MySQL repository already exists"
    
    print_status "ECR repositories created/verified"
}

# Build and push Docker images
build_and_push_images() {
    print_status "Building and pushing Docker images..."
    
    # Get ECR login token
    aws ecr get-login-password --region ${AWS_REGION} | docker login --username AWS --password-stdin ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com
    
    # Build and push backend
    print_status "Building backend image..."
    docker build -t ${ECR_REPOSITORY}-backend:latest ./backend
    docker tag ${ECR_REPOSITORY}-backend:latest ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}-backend:latest
    docker push ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}-backend:latest
    
    # Build and push frontend
    print_status "Building frontend image..."
    docker build -t ${ECR_REPOSITORY}-frontend:latest ./frontend
    docker tag ${ECR_REPOSITORY}-frontend:latest ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}-frontend:latest
    docker push ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}-frontend:latest
    
    # Build and push MySQL
    print_status "Building MySQL image..."
    docker build -t ${ECR_REPOSITORY}-mysql:latest -f Dockerfile.mysql .
    docker tag ${ECR_REPOSITORY}-mysql:latest ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}-mysql:latest
    docker push ${AWS_ACCOUNT_ID}.dkr.ecr.${AWS_REGION}.amazonaws.com/${ECR_REPOSITORY}-mysql:latest
    
    print_status "All images built and pushed successfully"
}

# Deploy CloudFormation stack
deploy_infrastructure() {
    print_status "Deploying infrastructure with CloudFormation..."
    
    aws cloudformation deploy \
        --template-file aws/cloudformation-template.yml \
        --stack-name ${STACK_NAME} \
        --parameter-overrides \
            VpcCIDR=10.0.0.0/16 \
            PublicSubnet1CIDR=10.0.1.0/24 \
            PublicSubnet2CIDR=10.0.2.0/24 \
            PrivateSubnet1CIDR=10.0.3.0/24 \
            PrivateSubnet2CIDR=10.0.4.0/24 \
        --capabilities CAPABILITY_NAMED_IAM \
        --region ${AWS_REGION}
    
    print_status "Infrastructure deployed successfully"
}

# Update ECS service
update_ecs_service() {
    print_status "Updating ECS service..."
    
    aws ecs update-service \
        --cluster ${ECS_CLUSTER} \
        --service ${ECS_SERVICE} \
        --force-new-deployment \
        --region ${AWS_REGION}
    
    print_status "ECS service update initiated"
}

# Wait for deployment to complete
wait_for_deployment() {
    print_status "Waiting for deployment to complete..."
    
    aws ecs wait services-stable \
        --cluster ${ECS_CLUSTER} \
        --services ${ECS_SERVICE} \
        --region ${AWS_REGION}
    
    print_status "Deployment completed successfully"
}

# Get application URL
get_application_url() {
    print_status "Getting application URL..."
    
    ALB_DNS=$(aws cloudformation describe-stacks \
        --stack-name ${STACK_NAME} \
        --query 'Stacks[0].Outputs[?OutputKey==`LoadBalancerDNS`].OutputValue' \
        --output text \
        --region ${AWS_REGION})
    
    print_status "Application is available at: http://${ALB_DNS}"
}

# Main deployment function
main() {
    print_status "Starting AWS deployment for Research Paper Management System"
    
    # Get AWS account ID
    AWS_ACCOUNT_ID=$(aws sts get-caller-identity --query Account --output text)
    print_status "AWS Account ID: ${AWS_ACCOUNT_ID}"
    
    # Check prerequisites
    check_aws_cli
    check_docker
    
    # Deploy infrastructure
    create_ecr_repositories
    build_and_push_images
    deploy_infrastructure
    
    # Update and wait for deployment
    update_ecs_service
    wait_for_deployment
    
    # Get application URL
    get_application_url
    
    print_status "Deployment completed successfully! 🎉"
}

# Run main function
main "$@"
