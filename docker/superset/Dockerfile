FROM apache/superset:6.1.0
USER root
RUN pip install --no-cache-dir "trino[sqlalchemy]"
COPY entrypoint.sh /app/docker/entrypoint.sh
RUN chmod +x /app/docker/entrypoint.sh
USER superset
