# Use a slim Python 3.11 image as the base.
FROM python:3.11-slim

# Install system-level dependencies required for building faiss-cpu from source.
RUN apt-get update && apt-get install -y \
    build-essential \
    cmake \
    libomp-dev \
    swig \
    && rm -rf /var/lib/apt/lists/*

# Set the working directory inside the container.
WORKDIR /app

# Copy the requirements file into the working directory.
COPY requirements.txt .

# Install all Python dependencies
RUN pip install --no-cache-dir -r requirements.txt

# Install PyTorch (CPU version only)
RUN pip install --no-cache-dir --extra-index-url https://download.pytorch.org/whl/cpu \
    torch==2.0.1+cpu

# Copy the rest of your application code into the container.
COPY . .

# Expose for local dev (Render ignores this but it's useful locally)
EXPOSE 5000

# Start with Gunicorn, binding to Render's provided PORT
CMD exec gunicorn --workers=1 --timeout=120 --bind=0.0.0.0:$PORT run:app