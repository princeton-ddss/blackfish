{% extends "base_slurm.sh" %}
{% block command %}

XDG_RUNTIME_DIR=""
{%- if container_config.api_key %}
export APPTAINERENV_SRI_TOKEN={{ container_config.api_key | shquote }}
{%- endif %}

apptainer run {{ ' --nv' if job_config.gres > 0 else '' }} \
  --env PYTHONNOUSERSITE=1 \
  --bind {{ mount }}:/data/audio \
  --bind {{ container_config.model_dir }}:/data/models \
  {{ profile.cache_dir }}/images/{{ image.sif }} \
  launch \
  --model-dir /data/models \
  --model-id {{ model }} \
  --revision {{ container_config.revision }} \
  --host 0.0.0.0 \
  --port $port
{%- endblock %}
