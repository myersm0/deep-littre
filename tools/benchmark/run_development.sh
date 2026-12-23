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
runs=(
	"qwen4:35b-a3b outcome-first"
	"gemma4:31b nodes-first"
)

for run in "${runs[@]}"; do
	read -r model order <<< "$run"
	for sample in "${samples[@]}"; do
		julia --project=. tools/benchmark/predict.jl \
			"$source_dir" "benchmark/samples/${sample}" "$prompt" \
			--model "$model" --answer-order "$order" --think on \
			--max-answer-tokens 16384 --context-length 32768 --seed 20261207
	done
done

tools/benchmark/score_development.sh "$prompt"
