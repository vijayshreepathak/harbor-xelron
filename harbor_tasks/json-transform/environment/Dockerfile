FROM python:3.12-slim

# working directory for the task
WORKDIR /app

# install tools the agent might use; keep image minimal
RUN apt-get update && apt-get install -y --no-install-recommends \
    curl \
    jq \
    && rm -rf /var/lib/apt/lists/*

# no tests/ or solution/ copied here; Harbor will mount them at runtime
# copy any environment-only files (like the input) into the image
COPY input.json /app/input.json

# set non-root user (optional)
# RUN useradd -m harboruser
# USER harboruser

# default cmd is not necessary; Harbor starts containers interactively for agents
