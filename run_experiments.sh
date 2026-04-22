#!/bin/bash

WAIT_PIDS=("$@")  # accept multiple PIDs

SCRIPTS=(
    "finetune_perturb_clean_only.py --unfreeze-layers 2 --phase2-epochs 30"
    "perturb_finetune_v3.py --unfreeze-layers 4 --phase2-epochs 60 --phase2-scheduler plateau --hidden-dims 2048 512 --variants-per-snippet 1 --aux-weight 0.0 --phase2-batch 128 --save-cache"
    "perturb_finetune_v3.py --unfreeze-layers 4 --phase2-epochs 60 --phase2-scheduler cosine --hidden-dims 2048 512 --variants-per-snippet 1 --aux-weight 0.0 --phase2-batch 128"
    "perturb_finetune_v3.py --unfreeze-layers 4 --phase2-epochs 60 --phase2-scheduler cosine --hidden-dims 2048 512 --variants-per-snippet 4 --aux-weight 0.3 --phase2-batch 128"
)

if [ ${#WAIT_PIDS[@]} -gt 0 ]; then
    echo "Waiting for PIDs ${WAIT_PIDS[*]} to finish..."
    for pid in "${WAIT_PIDS[@]}"; do
        while kill -0 "$pid" 2>/dev/null; do
            sleep 30
        done
        echo "PID $pid done."
    done
    echo "All current processes done. Starting experiments..."
fi

for entry in "${SCRIPTS[@]}"; do
    script=$(echo "$entry" | awk '{print $1}')
    session="${script%.py}"
    
    echo "Starting $script in tmux session '$session'..."
    tmux new-session -d -s "$session" "uv run $entry"
    
    echo "Waiting for $script to finish..."
    while tmux has-session -t "$session" 2>/dev/null; do
        sleep 30
    done
    
    echo "$script finished. Moving to next..."
done

echo "All experiments done!"