FROM python:3.12-alpine AS builder

WORKDIR /app

RUN apk upgrade --no-cache \
    && apk add --no-cache gcc musl-dev libffi-dev \
       libxml2-dev libxslt-dev postgresql-dev

COPY requirements.txt .

RUN pip install --no-cache-dir --prefix=/install -r requirements.txt

FROM python:3.12-alpine

WORKDIR /app

RUN apk upgrade --no-cache \
    && apk add --no-cache libpq libxml2 libxslt \
    && addgroup -S appgroup \
    && adduser -S appuser -G appgroup

COPY --from=builder /install /usr/local
COPY --chown=appuser:appgroup main.py /app/

USER appuser

EXPOSE 4000

CMD ["python", "main.py"]
