# ShopSense BI
E-commerce business intelligence platform. Status: foundation (phases 1-5, partial).

## Run
    cp .env.example .env      # set POSTGRES_PASSWORD
    docker compose up --build
API docs: http://localhost:8000/docs - health: /api/v1/health and /api/v1/health/db

## Test
    python -m venv .venv && source .venv/bin/activate
    pip install -r backend/requirements.txt
    pytest

Data: Brazilian E-Commerce Public Dataset by Olist (not committed; check its licence on Kaggle)
https://www.kaggle.com/datasets/olistbr/brazilian-ecommerce
