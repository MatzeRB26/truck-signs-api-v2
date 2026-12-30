FROM python:3.12-slim

# netcat is needed for the DB wait-loop in entrypoint.sh
# (it is not included in the slim image)
RUN apt-get update \
    && apt-get install -y --no-install-recommends netcat-openbsd \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

COPY requirements.txt .
RUN pip install --no-cache-dir -r requirements.txt

COPY . /app

# make the entrypoint script executable
RUN chmod +x entrypoint.sh

EXPOSE 8020

ENTRYPOINT ["./entrypoint.sh"]
