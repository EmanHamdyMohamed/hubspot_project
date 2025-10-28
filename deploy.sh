#!/bin/bash

# Configuration
PROJECT_ID="kai-developer-test"
REGION="us-central1"
FUNCTION_NAME="hubspot-cron"
SCHEDULER_NAME="hubspot-scheduler"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${YELLOW}🚀 Deploying HubSpot Cron Function to Google Cloud Functions${NC}"

# Enable required APIs
echo -e "${YELLOW}🔧 Enabling required APIs${NC}"
gcloud services enable cloudfunctions.googleapis.com
gcloud services enable cloudscheduler.googleapis.com

# Deploy Cloud Function
echo -e "${YELLOW}🚀 Deploying Cloud Function${NC}"
gcloud functions deploy ${FUNCTION_NAME} \
    --runtime python312 \
    --trigger-http \
    --allow-unauthenticated \
    --region ${REGION} \
    --entry-point hubspot_cron

# Get function URL
# FUNCTION_URL=$(gcloud functions describe ${FUNCTION_NAME} --region=${REGION} --format="value(httpsTrigger.url)")
FUNCTION_URL="https://${REGION}-${PROJECT_ID}.cloudfunctions.net/${FUNCTION_NAME}"

echo -e "${GREEN}Function deployed at: ${FUNCTION_URL}${NC}"

# Create or update Cloud Scheduler job
echo -e "${YELLOW}⏰ Setting up Cloud Scheduler job${NC}"
if gcloud scheduler jobs describe ${SCHEDULER_NAME} --location=${REGION} --project=${PROJECT_ID} >/dev/null 2>&1; then
    echo -e "${YELLOW}⚙️  Updating existing Cloud Scheduler job${NC}"
    gcloud scheduler jobs update http ${SCHEDULER_NAME} \
        --location=${REGION} \
        --schedule="0 * * * *" \
        --uri="${FUNCTION_URL}" \
        --http-method=POST \
        --time-zone="UTC" \
        --description="Run HubSpot contact updates every hour"
else
    echo -e "${YELLOW}🚀 Creating Cloud Scheduler job${NC}"
    gcloud scheduler jobs create http ${SCHEDULER_NAME} \
        --location=${REGION} \
        --schedule="0 * * * *" \
        --uri="${FUNCTION_URL}" \
        --http-method=POST \
        --time-zone="UTC" \
        --description="Run HubSpot contact updates every hour"
fi

echo -e "${GREEN}🎉 Deployment complete!${NC}"
echo -e "${YELLOW}📝 Next steps:${NC}"
echo -e "1. Set HubSpot secret: gcloud secrets create hubspot-secrets --data-file=- <<< 'access-token=your-token'"
echo -e "2. Test the function: curl -X POST ${FUNCTION_URL}"
echo -e "3. Check logs: gcloud functions logs read ${FUNCTION_NAME} --region=${REGION}"
echo -e "4. Monitor scheduler: gcloud scheduler jobs list --location=${REGION}"
