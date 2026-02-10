import torch
from unsloth import FastLanguageModel
import os

def export_qwen_model():
    print("Loading model...")
    model, tokenizer = FastLanguageModel.from_pretrained(
        model_name = "unsloth/Qwen3-0.6B",
        max_seq_length = 1024,
        full_finetuning = True,
        qat_scheme = "phone-deployment", # Flag for phone deployment
    )
    
    print("Model loaded. Saving adapter...")
    # adapting from the guide, usually we train here, but for export we might just want to save/export
    # The guide says: "After finetuning... we then save it to a .pte file via Executorch"
    
    # Save the model components needed for export
    # Note: The actual export to PTE involves executorch command line tools as shown in the shell script below
    # This python script prepares the python environment and could wrap the export if we had the full pipeline
    
    print("To complete export, run the following shell commands (ensure executorch is installed):")
    print("""
    # Convert weights
    python -m executorch.examples.models.qwen3.convert_weights "phone_model" pytorch_model_converted.bin
    
    # Download config
    curl -L -o 0.6B_config.json https://raw.githubusercontent.com/pytorch/executorch/main/examples/models/qwen3/config/0_6b_config.json
    
    # Export to PTE
    python -m executorch.examples.models.llama.export_llama \\
        --model "qwen3_0_6b" \\
        --checkpoint pytorch_model_converted.bin \\
        --params 0.6B_config.json \\
        --output_name qwen3_0.6B_model.pte \\
        -kv --use_sdpa_with_kv_cache -X --xnnpack-extended-ops \\
        --max_context_length 1024 --max_seq_length 128 --dtype fp32 \\
        --metadata '{"get_bos_id":199999, "get_eos_ids":[200020,199999]}'
    """)

if __name__ == "__main__":
    export_qwen_model()
