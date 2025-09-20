#!/bin/bash
 
# TTS Pipeline Deployment Script
set -e
 
echo "🚀 Starting Funmi's TTS Pipeline Deployment..."
 
# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color
 
# Check if required tools are installed
check_prerequisites() {
    echo -e "${BLUE}Checking prerequisites...${NC}"
    
    if ! command -v aws &> /dev/null; then
        echo -e "${RED}❌ AWS CLI not found. Please install it first.${NC}"
        exit 1
    fi
    
    if ! command -v terraform &> /dev/null; then
        echo -e "${RED}❌ Terraform not found. Please install it first.${NC}"
        exit 1
    fi
    
    # Check AWS credentials
    if ! aws sts get-caller-identity &> /dev/null; then
        echo -e "${RED}❌ AWS credentials not configured. Run 'aws configure' first.${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ Prerequisites check passed${NC}"
}
 
# Deploy infrastructure
deploy_infrastructure() {
    echo -e "${BLUE}Deploying infrastructure with Terraform...${NC}"
    
    cd terraform
    
    # Initialize Terraform
    echo "Initializing Terraform..."
    terraform init
    
    # Plan deployment
    echo "Planning deployment..."
    terraform plan -out=tfplan
    
    # Apply deployment
    echo "Applying deployment..."
    terraform apply tfplan
    
    # Get outputs
    echo -e "${YELLOW}📄 Deployment outputs:${NC}"
    API_URL=$(terraform output -raw api_gateway_url)
    FRONTEND_BUCKET=$(terraform output -raw frontend_bucket_name)
    WEBSITE_URL=$(terraform output -raw frontend_website_url)
    
    echo "API Gateway URL: $API_URL"
    echo "Frontend Bucket: $FRONTEND_BUCKET"
    echo "Website URL: http://$WEBSITE_URL"
    
    cd ..
    
    # Save outputs to file
    cat > deployment_info.txt << EOF
API_GATEWAY_URL=$API_URL
FRONTEND_BUCKET=$FRONTEND_BUCKET
WEBSITE_URL=$WEBSITE_URL
EOF
    
    echo -e "${GREEN}✅ Infrastructure deployed successfully${NC}"
}
 
# Update frontend with API URL
update_frontend() {
    echo -e "${BLUE}Updating frontend with API URL...${NC}"
    
    # Read the API URL from deployment info
    if [ -f "deployment_info.txt" ]; then
        source deployment_info.txt
        
        # Update the script.js file with the actual API URL
        sed -i.bak "s|https://your-api-id.execute-api.us-east-1.amazonaws.com|$API_GATEWAY_URL|g" frontend/script.js
        
        echo -e "${GREEN}✅ Frontend updated with API URL: $API_GATEWAY_URL${NC}"
    else
        echo -e "${RED}❌ deployment_info.txt not found. Please run infrastructure deployment first.${NC}"
        exit 1
    fi
}
 
# Deploy frontend
deploy_frontend() {
    echo -e "${RED}MAKE SURE TOUR API GATEWAY IS CORRECT OM YOUR SCRIPT.JS...${NC}"

     echo -e "${BLUE}Deploying frontend to S3...${NC}"

    if [ -f "deployment_info.txt" ]; then
        source deployment_info.txt
        
        # Sync frontend files to S3
        aws s3 sync frontend/ s3://$FRONTEND_BUCKET/ \
            --exclude "*.DS_Store" \
            --cache-control "public, max-age=86400"
        
        echo -e "${GREEN}✅ Frontend deployed successfully${NC}"
        echo -e "${YELLOW}🌐 Website URL: http://$WEBSITE_URL${NC}"
    else
        echo -e "${RED}❌ deployment_info.txt not found. Please run infrastructure deployment first.${NC}"
        exit 1
    fi
}
 
# Test the deployment
test_deployment() {
    echo -e "${BLUE}Testing deployment...${NC}"
    
    if [ -f "deployment_info.txt" ]; then
        source deployment_info.txt
        
        # Test API endpoint
        echo "Testing API endpoint..."
        response=$(curl -s -o /dev/null -w "%{http_code}" \
            -X POST "$API_GATEWAY_URL/synthesize" \
            -H "Content-Type: application/json" \
            -d '{"text": "Hello world test", "voice_id": "Joanna"}')
        
        if [ "$response" -eq 200 ]; then
            echo -e "${GREEN}✅ API test passed${NC}"
        else
            echo -e "${YELLOW}⚠️  API test returned status: $response${NC}"
        fi
        
        # Test website
        echo "Testing website accessibility..."
        website_response=$(curl -s -o /dev/null -w "%{http_code}" "http://$WEBSITE_URL")
        
        if [ "$website_response" -eq 200 ]; then
            echo -e "${GREEN}✅ Website test passed${NC}"
        else
            echo -e "${YELLOW}⚠️  Website test returned status: $website_response${NC}"
        fi
        
    else
        echo -e "${RED}❌ deployment_info.txt not found. Please run infrastructure deployment first.${NC}"
        exit 1
    fi
}
 
# Cleanup function
cleanup() {
    echo -e "${BLUE}Cleaning up temporary files...${NC}"
    cd terraform
    rm -f tfplan
    rm -f lambda_function.zip
    cd ..
    echo -e "${GREEN}✅ Cleanup completed${NC}"
}
 
# Main execution
main() {
    case "${1:-all}" in
        "prereq")
            check_prerequisites
            ;;
        "infra")
            check_prerequisites
            deploy_infrastructure
            ;;
        "frontend")
            update_frontend
            deploy_frontend
            ;;
        "test")
            test_deployment
            ;;
        "cleanup")
            cleanup
            ;;
        "all")
            check_prerequisites
            deploy_infrastructure
            update_frontend
            deploy_frontend
            test_deployment
            cleanup
            ;;
        *)
            echo "Usage: $0 [prereq|infra|frontend|test|cleanup|all]"
            echo "  prereq   - Check prerequisites only"
            echo "  infra    - Deploy infrastructure only"
            echo "  frontend - Deploy frontend only"
            echo "  test     - Test deployment"
            echo "  cleanup  - Clean up temporary files"
            echo "  all      - Full deployment (default)"
            exit 1
            ;;
    esac
}
 
main "$@"