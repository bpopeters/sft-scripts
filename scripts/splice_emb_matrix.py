import argparse
from transformers import AutoModelForCausalLM


def main(args):
    base_model = AutoModelForCausalLM.from_pretrained(args.base_model)
    trained_model = AutoModelForCausalLM.from_pretrained(args.trained_model)
    trained_emb = trained_model.model.embed_tokens.weight.data
    trained_lm_head = trained_model.lm_head.weight.data
    base_model.model.embed_tokens.weight.data.copy_(trained_emb)
    base_model.lm_head.weight.data.copy_(trained_lm_head)
    base_model.save_pretrained(args.spliced_model)


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description="Splice embedding matrix from base and trained models.")
    parser.add_argument("--base-model", type=str, required=True, help="Path to the base model.")
    parser.add_argument("--trained-model", type=str, required=True, help="Path to the trained model.")
    parser.add_argument("--spliced-model", type=str, required=True, help="Path to save the spliced model.")
    args = parser.parse_args()
    main(args)