

```markdown
# Funmi — Serverless Text-to-Speech AWS Project

Convert user input (text) into natural-sounding audio using AWS Cloud Services.  
This project is a **capstone** designed to demonstrate modern cloud architecture, serverless computing, and full-stack development principles.

---

##  Project Overview

Funmi-text-to-speech is a serverless application that accepts text (e.g., blog posts, book chapters, or articles) and generates natural-sounding audio. The app can be used to read aloud while driving, exercising, or multitasking.

The system leverages **AWS Lambda, Amazon Polly, API Gateway, and S3, with infrastructure provisioned via Terraform. A lightweight frontend allows users to enter text and play back generated audio.

---

##  Objectives

- Learn serverless architectures on AWS.  
- Provision resources using Infrastructure as Code Terraform.  
- Implement AWS Lambda functions that integrate with Amazon Polly.  
- Host a static frontend (S3 + CloudFront).  
- Secure APIs with IAM best practices, handle CORS, add logging & monitoring.  
- Optimize costs using lifecycle policies and resource tuning.

---

##  Features

- Text-to-speech conversion via Amazon Polly  
- Serverless backend with AWS Lambda + API Gateway  
- Static frontend hosted on S3 + CloudFront  
- Audio storage and retrieval with S3 pre-signed URLs  
- Deployment automation with Terraform  
- Monitoring with CloudWatch Logs & Metrics  

---

##  Architecture

```

User (Browser)
↓
Frontend (S3 + CloudFront)
↓
API Gateway (HTTP/REST API)
↓
AWS Lambda (text processing + Polly integration)
↓
Amazon Polly → S3 (store audio files)
↓
Frontend plays or downloads audio via pre-signed URL

```

---

##  Repository Structure

```

Funmi-Text-to-Speech-AWS-Project/
├── frontend/           # Web UI (React or static JS)
├── src/lambda/         # Lambda function (Python + Boto3)
├── terraform/          # Terraform IaC templates
├── cloudformation/     # Optional CloudFormation templates
├── scripts/            # Deployment scripts (e.g., deploy.sh)
├── diagrams/           # Architecture diagram
├── tests/              # Unit and integration tests
└── README.md

````

---

## ⚙ Getting Started

### Prerequisites
- AWS account with permissions for Lambda, S3, Polly, API Gateway, IAM  
- AWS CLI installed and configured (`aws configure`)  
- Terraform or CloudFormation installed  
- Node.js & npm/yarn (for frontend development)  

### Setup

1. Clone the repo
   ```bash
   git clone https://github.com/silveystella/Funmi-Text-to-Speech-AWS-Project.git
   cd Funmi-Text-to-Speech-AWS-Project
````

 ### 2. Configure AWS CLIaws configure
### 3. Deploy Infrastructure./deploy.sh infra
### 4. Deploy Frontend./deploy.sh frontend
### 5. TestGet the website URL from Terraform outputs.
Open in browser → Enter text → Convert → Play or Download.


---

NOTE - Open the frontend/script.js and make sure that your API Gateway is correct



---

##  API Contract

**POST** `/v1/tts`

* **Request JSON:**

  ```json
  {
    "text": "Hello world",
    "voice": "Joanna",
    "format": "mp3"
  }
  ```

* **Response JSON:**

  ```json
  {
    "audioUrl": "https://bucket.s3.amazonaws.com/audio.mp3",
    "expiresIn": 3600
  }
  ```

---

##  Security & IAM

* Use **least privilege** IAM roles (Lambda only allowed `polly:SynthesizeSpeech`, `s3:PutObject/GetObject`, `logs:*`).
* Enable **S3 encryption** (SSE).
* Enforce **CORS policies** for frontend calls.
* Add throttling & rate-limits in API Gateway.

---

##  Monitoring & Optimization

* **CloudWatch Logs & Metrics** for Lambda and API Gateway.
* **CloudWatch Alarms** for errors/high durations.
* **S3 lifecycle policies** to move old audio files to Glacier or delete.
* Tune Lambda memory/timeout for performance vs. cost.

---
## Future EnhancementsCustom domain + HTTPS with Route 53 + ACM + CloudFront.
Add authentication (Amazon Cognito).
Monitoring via CloudWatch dashboards & alarms.
Cost optimization with S3 lifecycle rules & CloudFront caching.

##  Resources

* [Terraform Docs](https://developer.hashicorp.com/terraform/docs)
* [Boto3 Amazon Polly](https://boto3.amazonaws.com/v1/documentation/api/latest/reference/services/polly.html)
* [AWS Lambda Docs](https://docs.aws.amazon.com/lambda/index.html)
* [AWS S3 Docs](https://docs.aws.amazon.com/s3/)
* [MDN Web Audio API](https://developer.mozilla.org/en-US/docs/Web/API/Web_Audio_API)

---

##  License

This project is open source under the **MIT License**.

**Author**: [silveystella](https://github.com/silveystella)
