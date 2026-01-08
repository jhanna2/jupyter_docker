# Jupyter SciPy Notebook - Docker Setup

A secure, containerized Jupyter environment based on [jupyter/scipy-notebook](https://hub.docker.com/r/jupyter/scipy-notebook).

## Security Features

- **Localhost binding only**: Jupyter is only accessible at `127.0.0.1:8888`
- **Token authentication**: Enabled by default (never disabled)
- **Non-root execution**: Runs as `jovyan` user (UID 1000)
- **Minimal mounts**: Only specific directories are mounted
- **Capability dropping**: All Linux capabilities dropped
- **No privilege escalation**: `no-new-privileges` enforced

## Directory Structure

```
jupyter_docker/
├── Dockerfile              # Container definition
├── docker-compose.yml      # Service configuration
├── python_packages.txt     # Custom Python packages
├── .dockerignore           # Build context exclusions
├── .gitignore              # Git exclusions
├── README.md               # This file
├── notebooks/              # Your Jupyter notebooks
├── input_datasets/         # Input data (mounted read-only)
├── outputs/                # Generated outputs
└── experiment_artifacts/   # Models, checkpoints, logs
```

## Quick Start

### Windows (PowerShell)

```powershell
# Navigate to directory
cd C:\path\to\jupyter_docker

# Build the image
docker-compose build

# Start the container and get the access URL
docker-compose up -d; Start-Sleep 5; Write-Host "http://127.0.0.1:8888/lab?token=$((docker-compose logs jupyter 2>&1 | Select-String 'token=([a-f0-9]+)' | Select-Object -First 1).Matches.Groups[1].Value)"
```

### Linux / Mac (Bash)

```bash
# Navigate to directory
cd /path/to/jupyter_docker

# Build the image
docker-compose build

# Start the container and get the access URL
docker-compose up -d && sleep 5 && echo "http://127.0.0.1:8888/lab?token=$(docker-compose logs jupyter 2>&1 | grep -oE 'token=[a-f0-9]+' | head -1 | cut -d= -f2)"
```

### Access Jupyter

Click or copy the URL printed by the command above. It includes the token automatically.

## Stop & Start

### Windows (PowerShell)

```powershell
# Stop the container
docker-compose down

# Start it again
docker-compose up -d
```

### Linux / Mac (Bash)

```bash
# Stop the container
docker-compose down

# Start it again
docker-compose up -d
```

> **Note:** Your notebooks and data are saved in the mounted folders, so nothing is lost when you stop the container.

## Adding Python Packages

1. Edit `python_packages.txt`
2. Rebuild the image:

**PowerShell:**
```powershell
docker-compose build --no-cache
docker-compose up -d
```

**Bash:**
```bash
docker-compose build --no-cache
docker-compose up -d
```

## Common Commands

| Action | PowerShell | Bash |
|--------|------------|------|
| Start | `docker-compose up -d` | `docker-compose up -d` |
| Stop | `docker-compose down` | `docker-compose down` |
| View logs | `docker-compose logs -f` | `docker-compose logs -f` |
| Restart | `docker-compose restart` | `docker-compose restart` |
| Rebuild | `docker-compose build --no-cache` | `docker-compose build --no-cache` |
| Shell access | `docker-compose exec jupyter bash` | `docker-compose exec jupyter bash` |
| Find token | `docker-compose logs jupyter \| Select-String "token="` | `docker-compose logs jupyter \| grep "token="` |

## Making HTTP Requests from Notebooks

While the container doesn't accept incoming connections from the internet, you can **make outbound requests** normally:

```python
import requests

# Outbound requests work normally
response = requests.get("https://api.example.com/data")
```

The container has full network access for outgoing connections.

## Mount Points

| Host Path | Container Path | Mode | Purpose |
|-----------|---------------|------|---------|
| `./notebooks` | `/home/jovyan/notebooks` | rw | Jupyter notebooks |
| `./input_datasets` | `/home/jovyan/input_datasets` | ro | Input data (read-only) |
| `./outputs` | `/home/jovyan/outputs` | rw | Analysis outputs |
| `./experiment_artifacts` | `/home/jovyan/experiment_artifacts` | rw | ML artifacts |

## What's NOT Mounted (by design)

- Python `site-packages` - isolated in container
- Virtual environments - not needed
- System directories - security isolation
- Jupyter runtime directories - contained

## Git Version Control

The `.gitignore` is configured to:

| Folder | Tracked | Ignored |
|--------|---------|---------|
| `notebooks/` | `.gitkeep` only | All notebooks and contents |
| `input_datasets/` | `.gitkeep` only | All data files |
| `outputs/` | `.gitkeep` only | All generated outputs |
| `experiment_artifacts/` | `.gitkeep` only | All artifacts |

**What this means:**
- ✅ Folder structure is preserved when cloning the repo
- ✅ Your data, notebooks, and outputs stay private
- ✅ No risk of accidentally committing large files or sensitive data

The `.gitkeep` files are empty placeholder files that ensure Git tracks the folder structure.

## Resource Limits

Default limits (adjust in `docker-compose.yml`):
- Memory limit: 8GB
- Memory reservation: 2GB

## Troubleshooting

### Permission errors on mounted volumes

On Linux/Mac, you may need to set permissions:

```bash
chmod -R 777 notebooks outputs experiment_artifacts
```

Or match UID 1000:

```bash
chown -R 1000:100 notebooks outputs experiment_artifacts
```

### Container won't start

Check logs:

```bash
docker-compose logs jupyter
```

### Can't connect to Jupyter

Ensure you're using `127.0.0.1:8888` (not `localhost` on some systems).

## Base Image

This setup uses `quay.io/jupyter/scipy-notebook:latest` which includes:

- Python 3.x
- JupyterLab
- NumPy, SciPy, Pandas
- Matplotlib, Seaborn
- Scikit-learn, Scikit-image
- Sympy, Statsmodels
- And more...

See [full package list](https://jupyter-docker-stacks.readthedocs.io/en/latest/using/selecting.html#jupyter-scipy-notebook).
