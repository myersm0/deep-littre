#!/usr/bin/env bash
# usage: tools/benchmark/run_development.sh <prompt.toml> <source_dir>
set -euo pipefail

prompt="$1"
source_dir="$2"
samples=(
	decomposition_development_002
	decomposition_development_004
	decomposition_development_005
)
models=(qwen4:35b-a3b gemma4:31b)

for model in "${models[@]}"; do
	for sample in "${samples[@]}"; do
		julia --project=. tools/benchmark/predict.jl \
			"$source_dir" "benchmark/samples/${sample}" "$prompt" \
			--model "$model" --think on \
			--max-answer-tokens 16384 --context-length 32768 --seed 20261207
	done
done

tools/benchmark/score_development.sh "$prompt"
