#!/bin/bash
# Export Qwen3-0.6B model for ExecuTorch
# Usage: ./export_qwen.sh

set -e

# Run the python script to prepare (load and save) the model
echo "Preparing model using Unsloth..."
python3 prepare_model.py

# Check if phone_model directory exists
if [ ! -d "phone_model" ]; then
    echo "Error: phone_model directory not found. prepare_model.py might have failed."
    exit 1
fi

echo "Converting weights..."
python3 -m executorch.examples.models.qwen3.convert_weights "phone_model" pytorch_model_converted.bin

echo "Downloading config..."
curl -L -o 0.6B_config.json https://raw.githubusercontent.com/pytorch/executorch/main/examples/models/qwen3/config/0_6b_config.json

echo "Exporting to PTE..."
python3 -m executorch.examples.models.llama.export_llama \
    --model "qwen3_0_6b" \
    --checkpoint pytorch_model_converted.bin \
    --params 0.6B_config.json \
    --output_name qwen3_0.6B_model.pte \
    -kv --use_sdpa_with_kv_cache -X --xnnpack-extended-ops \
    --max_context_length 1024 --max_seq_length 128 --dtype fp32 \
    --metadata '{"get_bos_id":199999, "get_eos_ids":[200020,199999]}'

echo "Export complete: qwen3_0.6B_model.pte"
