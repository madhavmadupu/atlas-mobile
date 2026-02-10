#!/bin/bash
# Download and export a small test model (stories110M) for ExecuTorch
# Usage: ./get_test_model.sh

set -e

echo "Installing python dependencies..."
pip3 install executorch --upgrade

echo "Downloading model and tokenizer..."
curl -C - -Ls "https://huggingface.co/karpathy/tinyllamas/resolve/main/stories110M.pt" --output stories110M.pt
curl -C - -Ls "https://raw.githubusercontent.com/karpathy/llama2.c/master/tokenizer.model" --output tokenizer.model

echo "Creating params.json..."
touch params.json
echo '{"dim": 768, "multiple_of": 32, "n_heads": 12, "n_layers": 12, "norm_eps": 1e-05, "vocab_size": 32000}' > params.json

echo "Exporting model to PTE format..."
python3 -m executorch.extension.llm.export.export_llm \
    base.checkpoint=stories110M.pt \
    base.params=params.json \
    model.dtype_override="fp16" \
    export.output_name=stories110M.pte \
    model.use_kv_cache=True

echo "Done! Created stories110M.pte and tokenizer.model"
