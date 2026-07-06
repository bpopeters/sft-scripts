import "configs/slurm_srun.tape"

task Preprocess
    > config=config.yml
    > prepped_data
    :: prep_config_template=@
    :: model_dir=@
    :: base_model=@
    :: model_type=@
    :: tokenizer_type=@
    :: training_data=@
    :: validation_data=@
    :: training_data_dir=@
    :: validation_data_dir=@
    :: sequence_len=@
    :: eval_sample_packing=@
    :: dataset_processes=@
    :: hf_cache=@
    :: tmp_dir=@
    :: image=@
    :: .submitter=@
    :: .account=@
    :: .partition=$prep_partition
    :: .qos=$prep_qos
    :: .time=$prep_time
    :: .cpus_per_task=$prep_cpus_per_task
{

envsubst < $prep_config_template > $config
mkdir -p $prepped_data

module load singularity/4.1.5

singularity exec --nv \
    --bind $training_data_dir:/training-data \
    --bind $validation_data_dir:/validation-data \
    --bind $prepped_data:/prepped-data \
    --bind $model_dir:/models \
    --bind $tmp_dir:/tmp \
    --bind $hf_cache:/hf-cache \
    $image axolotl preprocess $config

}

task Train
    < prepped_data=@Preprocess
    > checkpoint
    > config=config.yml
    :: train_config_template=@
    :: model_dir=@
    :: base_model=@
    :: model_type=@
    :: tokenizer_type=@
    :: training_data=@
    :: validation_data=@
    :: training_data_dir=@
    :: validation_data_dir=@
    :: sequence_len=@
    :: gradient_accumulation_steps=@
    :: micro_batch_size=@
    :: eval_batch_size=@
    :: eval_sample_packing=@
    :: num_epochs=@
    :: learning_rate=@
    :: warmup_steps=@
    :: eval_steps=@
    :: save_steps=@
    :: weight_decay=@
    :: max_grad_norm=@
    :: embedding_lr_scale=@
    :: optimizer=@
    :: lr_scheduler=@
    :: train_on_inputs=@
    :: deepspeed_config=@
    :: dataset_processes=@
    :: hf_cache=@
    :: tmp_dir=@
    :: image=@
    :: .submitter=@
    :: .account=@
    :: .partition=$train_partition
    :: .qos=$train_qos
    :: .time=$train_time
    :: .cpus_per_task=$train_cpus_per_task
    :: .gres=$train_gres
    :: .ntasks=$train_ntasks
{

envsubst < $train_config_template > $config
mkdir -p $checkpoint

module load cuda/12.4 singularity/4.1.5

singularity exec --nv \
    --bind $prepped_data:/prepped-data \
    --bind $model_dir:/models \
    --bind $tmp_dir:/tmp \
    --bind $hf_cache:/hf-cache \
    $image accelerate launch --main_process_port 29501 -m axolotl.cli.train $config

}

### Define plans below this line ###
plan prep {
    reach Preprocess via (TokenizerSeed: *) * (BaseModel: *)
}

plan train_trapezoid {
    reach Train via (BaseModel: *) * (TokenizerSeed: *) * (LRScheduler: constant_with_warmup) * (LearningRate: *)
}