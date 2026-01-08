# Jupyter SciPy Notebook with custom packages
# Based on: https://hub.docker.com/r/jupyter/scipy-notebook
# Note: quay.io is the actively maintained registry

FROM quay.io/jupyter/scipy-notebook:latest

# Switch to root only for package installation
USER root

# Install any system-level dependencies if needed (uncomment as necessary)
# RUN apt-get update && apt-get install -y --no-install-recommends \
#     some-package \
#     && apt-get clean \
#     && rm -rf /var/lib/apt/lists/*

# Switch back to non-root user (jovyan is the default in jupyter stacks)
USER ${NB_UID}

# Set JupyterLab to dark mode by default
COPY --chown=${NB_UID}:${NB_GID} overrides.json /opt/conda/share/jupyter/lab/settings/overrides.json

# Copy and install Python packages from requirements file
COPY --chown=${NB_UID}:${NB_GID} python_packages.txt /tmp/python_packages.txt

# Install packages as non-root user
# Using --no-cache-dir to reduce image size
RUN pip install --no-cache-dir -r /tmp/python_packages.txt && \
    rm /tmp/python_packages.txt

# Set working directory to notebooks mount point
WORKDIR /home/jovyan/notebooks

# Expose Jupyter port (will be bound to localhost only via docker-compose)
EXPOSE 8888

# The base image already has a proper entrypoint and CMD
# Token authentication is enabled by default
