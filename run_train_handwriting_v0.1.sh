#!/usr/bin/env bash
# Launch FluxFill inpaint LoRA training in the gaeun_T2I_v0.1 container.
#
# GPU: host GPU 3 is exposed via `--gpus device=3`, so inside the container it is
# the only visible device (index 0). Do NOT set CUDA_VISIBLE_DEVICES=3 here.
#
# Logging: tensorboard (no wandb account needed). Event files land in ./logs.
#   tensorboard --logdir /mnt/data/gaeun/workspace/AVIP/repo/T2ITrainer/logs
set -euo pipefail

REPO=/mnt/data/gaeun/workspace/AVIP/repo/T2ITrainer
NAME=gaeun_T2I_v0.1
IMAGE=cnai/t2itrainer:gaeun_T2I_v0.1

docker rm -f "$NAME" >/dev/null 2>&1 || true

docker run -d \
  --name "$NAME" \
  --gpus '"device=3"' \
  --shm-size=128g \
  -v "$REPO":/workspace \
  -v "$REPO/huggingface":/workspace/huggingface \
  -v /mnt/data/dajin:/mnt/data/dajin:ro \
  -w /workspace \
  "$IMAGE" \
  --seed 4321 \
  --mixed_precision bf16 \
  --report_to tensorboard \
  --lr_warmup_steps 0 \
  --output_dir ./flux-fill-lora \
  --save_name handwriting \
  --train_data_dir /workspace/data/handwriting_diptych \
  --optimizer adamw \
  --lr_scheduler cosine \
  --learning_rate 0.0001 \
  --train_batch_size 4 \
  --repeats 10 \
  --gradient_accumulation_steps 1 \
  --num_train_epochs 10 \
  --save_model_epochs 1 \
  --validation_epochs 1 \
  --rank 32 \
  --skip_epoch 0 \
  --skip_step 0 \
  --gradient_checkpointing \
  --validation_ratio 0.1 \
  --pretrained_model_name_or_path /mnt/data/dajin/workspace/proj_pola/T2ITrainer/flux_models/fill \
  --resolution 512 \
  --caption_dropout 0.1 \
  --cosine_restarts 1 \
  --max_time_steps 0 \
  --blocks_to_swap 10 \
  --mask_dropout 0 \
  --reg_ratio 0.7

echo "Started container: $NAME"
echo "Follow logs: docker logs -f $NAME"
