{% extends "base_local.sh" %}
{% block command %}
{%- if container_config.api_key %}
{%- if provider == "docker" %}
export SRI_TOKEN={{ container_config.api_key | shquote }}
{%- else %}
export APPTAINERENV_SRI_TOKEN={{ container_config.api_key | shquote }}
{%- endif %}
{%- endif %}
{%- if provider == "docker" %}
docker run -d {{ '--runtime nvidia --gpus all' if job_config.gres else '' }} \
  -p {{ container_config.port }}:{{ container_config.port }} \
{%- if container_config.api_key %}
  -e SRI_TOKEN \
{%- endif %}
  -v {{ mount }}:/data/audio \
  -v {{ container_config.model_dir }}:/data/models \
  --name {{ name }} \
  {{ image.docker_ref }} \
  launch \
  --model-dir /data/models \
  --model-id {{ model }} \
  {%- if container_config.revision %}
  --revision {{container_config.revision }} \
  {%- endif %}
  --host 0.0.0.0 \
  --port {{ container_config.port }}
{%- elif provider == 'apptainer' %}
apptainer instance run {{ ' --nv' if job_config.gres > 0 else '' }} \
  --env PYTHONNOUSERSITE=1 \
  --bind {{ mount }}:/data/audio \
  --bind {{ container_config.model_dir }}:/data/models \
  {{ profile.cache_dir }}/images/{{ image.sif }} \
  {{ name }} \
  launch \
  --model-dir /data/models \
  --model-id {{ model }} \
  {%- if container_config.revision %}
  --revision {{ container_config.revision }}\
  {%- endif %}
  --host 0.0.0.0 \
  --port {{ container_config.port }}
{%- endif %}
{%- endblock %}
