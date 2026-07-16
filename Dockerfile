FROM pytorch/pytorch:2.3.1-cuda12.1-cudnn8-devel

ENV DEBIAN_FRONTEND=noninteractive \
    PYTHONUNBUFFERED=1 \
    PIP_NO_CACHE_DIR=1 \
    HF_HOME=./huggingface \
    HF_HUB_ENABLE_HF_TRANSFER=1 \
    NVIDIA_DRIVER_CAPABILITIES=compute,utility \
    NCCL_DEBUG=WARN

WORKDIR /workspace

RUN apt-get update \
    && apt-get install -y --no-install-recommends \
        git curl ca-certificates \
        build-essential pkg-config \
        ffmpeg \
        libgl1 libglib2.0-0 libsm6 libxrender1 libxext6 libx11-6 libxcb1 \
        libjpeg-dev libpng-dev \
    && rm -rf /var/lib/apt/lists/*

RUN conda install -y -c conda-forge nodejs=20 \
    && conda clean -afy

COPY requirements.txt /workspace/
COPY frontend/package*.json /workspace/frontend/

RUN python -m pip install --upgrade pip setuptools wheel \
    && python -m pip install --no-cache-dir -U git+https://github.com/huggingface/diffusers.git \
    && python -m pip install --no-cache-dir -r requirements.txt \
    && python -m pip install --no-cache-dir -U huggingface_hub hf_transfer wandb accelerate

RUN if [ -f frontend/package-lock.json ]; then cd frontend && npm ci; \
    elif [ -f frontend/package.json ]; then cd frontend && npm install; \
    else echo "No frontend/package.json; skipping frontend npm install"; fi

COPY . /workspace/

RUN if [ -f frontend/package.json ]; then cd frontend && npm run build; \
    else echo "No frontend/package.json; skipping frontend build"; fi

EXPOSE 8000 8001 8002 5173 7860

CMD ["python", "main_services.py"]