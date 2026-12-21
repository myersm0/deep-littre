#!/usr/bin/env bash
# usage: tools/benchmark/run_population_subset.sh <source_dir> [sample_dir]
set -euo pipefail

source_dir=$1
sample=${2:-benchmark/samples/decomposition_population_n244769_seed20260906_abc}
prompt=prompts/decomposition/v7.toml
runs=(
	"qwen4:35b-a3b outcome-first"
	"gemma4:31b nodes-first"
)

for run in "${runs[@]}"; do
	read -r model order <<< "$run"
	julia --project=. tools/benchmark/predict.jl "$source_dir" "$sample" "$prompt" \
		--model "$model" \
		--answer-order "$order" \
		--think on \
		--max-answer-tokens 16384 \
		--context-length 32768 \
		--seed 20261207
done
