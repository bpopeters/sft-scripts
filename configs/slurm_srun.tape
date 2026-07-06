submitter slurm_srun :: COMMANDS
                :: TASK REALIZATION CONFIGURATION {
    action run > exit_code {
        # Returns true iff the first parameter
        # is the name of a defined variable
        # and the variable is not empty
        function var_defined {
            eval '[[ -n "${'$1':-}" ]]'
        }

        # define script
        wrapper="ducttape_job.sh"

        echo "#!/bin/bash" > $wrapper
        echo "set -e # stop on errors" >> $wrapper
        echo "set -o pipefail # stop on pipeline errors" >> $wrapper
        echo "set -u # stop on undeclared variables" >> $wrapper

        # print actual jobs
        echo "$COMMANDS" >> $wrapper

        SLURM_ARGS="--job-name=$TASK"
        if (var_defined cpus); then
            SLURM_ARGS+=" -c $cpus"
        fi
        if (var_defined gres); then
            SLURM_ARGS+=" --gres=$gres"
        fi
        if (var_defined nodes); then
            SLURM_ARGS+=" --nodes=$nodes"
        fi
        if (var_defined cpus_per_task); then
            SLURM_ARGS+=" --cpus-per-task=$cpus_per_task"
        fi
        if (var_defined gpus_per_node); then
            SLURM_ARGS+=" --gpus-per-node=$gpus_per_node"
        fi
        if (var_defined mem); then
            SLURM_ARGS+=" --mem=$mem"
        fi
        if (var_defined time); then
            SLURM_ARGS+=" --time=$time"
        fi
        if (var_defined nodelist); then
            SLURM_ARGS+=" --nodelist=$nodelist"
        fi
        if (var_defined exclude); then
            SLURM_ARGS+=" --exclude=$exclude"
        fi
        if (var_defined C); then
            SLURM_ARGS+=" -C $C"
        fi
        if (var_defined partition); then
            SLURM_ARGS+=" --partition=$partition"
        fi
        if (var_defined account); then
            SLURM_ARGS+=" --account=$account"
        fi
        if (var_defined qos); then
            SLURM_ARGS+=" --qos=$qos"
        fi
        if (var_defined dependency); then
            SLURM_ARGS+=" --dependency=$dependency"
        fi
        echo $SLURM_ARGS

        srun $SLURM_ARGS bash $wrapper
  }
}
