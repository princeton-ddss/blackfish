{% extends "base_local.sh" %}
{% block command %}
{%- if container_config.api_key %}
{%- if provider == "docker" %}
export VLLM_API_KEY={{ container_config.api_key | shquote }}
{%- else %}
export APPTAINERENV_VLLM_API_KEY={{ container_config.api_key | shquote }}
{%- endif %}
{%- endif %}
{%- if provider == "docker" %}
docker run -d {{ '--runtime nvidia --gpus all' if job_config.gres else '' }} \
  -p {{ container_config.port }}:{{ container_config.port }} \
{%- if container_config.api_key %}
  -e VLLM_API_KEY \
{%- endif %}
  -v {{ container_config.model_dir }}:/data \
  --name {{ name }} \
  {{ image.docker_ref }} \
  /data/snapshots/{{ container_config['revision'] }} \
  --port {{ container_config.port }} \
  --revision {{ container_config.revision }} \
  --trust-remote-code \
{%- elif provider == 'apptainer' %}
export SINGULARITY_NO_EVAL=1
apptainer instance run {{ ' --nv' if job_config.gres > 0 else '' }} \
  --env PYTHONNOUSERSITE=1 \
  --bind {{ container_config.model_dir }}:/data \
  {{ profile.cache_dir }}/images/{{ image.sif }} \
  {{ name }} \
  /data/snapshots/{{ container_config['revision'] }} \
  --port {{ container_config.port }} \
  --revision {{ container_config.revision }} \
  --trust-remote-code \
{%- endif %}
{%- if container_config.launch_kwargs %}
  {{ container_config.launch_kwargs }}
{%- endif %}
{%- endblock %}
