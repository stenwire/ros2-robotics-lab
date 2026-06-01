# Hands-On Workshop: TurtleBot3 Simulation in Gazebo

A Dockerized ROS2 Humble + Gazebo Harmonic environment for running TurtleBot3 simulations without installing ROS2 directly on your machine.

---

## What's Inside

| Component | Version |
|---|---|
| ROS2 | Humble |
| Gazebo | Harmonic (via `ros-humble-ros-gz`) |
| Base image | `ros:humble` (Ubuntu 22.04) |

The container comes pre-configured with:
- ROS2 demo nodes (C++ and Python)
- Gazebo Harmonic simulator with X11 GUI forwarding
- Workspace mounted at `/ros2_humble_ws/src`
- Auto-sourced ROS2 and workspace setup on shell start
- `GZ_SIM_RESOURCE_PATH` set to include your workspace for custom models

---

## Quick Start

### 1. Clone the repository

```bash
git clone <repo-url>
cd ROS
```

### 2. Set up X11 forwarding (for Gazebo GUI)

| Platform | Tool | Notes |
|---|---|---|
| Windows | [VcXsrv](https://sourceforge.net/projects/vcxsrv/) | Launch XLaunch with "Disable access control" checked |
| macOS | [XQuartz](https://www.xquartz.org/) | Enable "Allow connections from network clients" in Preferences |
| Ubuntu | Built-in | Run `xhost +local:docker` |

See [SETUP.md](SETUP.md) for detailed per-platform instructions.

### 3. Start the container

**Windows (PowerShell)**
```powershell
$env:DISPLAY = "host.docker.internal:0.0"
docker-compose up -d
```

**macOS**
```bash
export DISPLAY=host.docker.internal:0
docker-compose up -d
```

**Ubuntu**
```bash
xhost +local:docker
docker-compose up -d
```

### 4. Open a shell in the container

```bash
docker exec -it ros2_humble_gazebo_harmonic bash
```

### 5. Launch Gazebo

```bash
ign gazebo
```

---

## Using the Makefile

If you have `make` installed, common commands are available as shortcuts:

```bash
make help        # Show all available commands
make build       # Build the Docker image
make up          # Start the container in the background
make shell       # Open a bash shell in the container
make gazebo      # Launch Gazebo directly
make logs        # Tail container logs
make down        # Stop and remove the container
make clean       # Remove container, image, and volumes
make fix-endings # Fix CRLF line endings in .sh files (Windows)
```

> **Windows users:** `make` requires [Git Bash](https://gitforwindows.org/), WSL, or [Make for Windows](https://gnuwin32.sourceforge.net/packages/make.htm).

---

## Project Structure

```
ROS/
├── Dockerfile               # Builds the ROS2 Humble + Gazebo image
├── docker-compose.yml       # Container configuration
├── Makefile                 # Shortcut commands
├── SETUP.md                 # Detailed setup guide (Windows, macOS, Ubuntu)
├── README.md                # This file
└── ros2_humble_ws/
    └── init.sh              # Startup script run when the container starts
```

---

## Common Issues

| Problem | Cause | Fix |
|---|---|---|
| `bad interpreter: /bin/bash^M` | CRLF line endings in `.sh` file | Run `make fix-endings` or see SETUP.md Step 3 (Windows) |
| `xhost: command not found` | `xhost` is Linux-only | Use VcXsrv (Windows) or XQuartz (macOS) |
| Gazebo opens but no display | X server not running or `DISPLAY` not set | Ensure VcXsrv/XQuartz is running and `DISPLAY` is exported |
| Container exits immediately | Script error in `init.sh` | Check for CRLF issues or syntax errors |

For full troubleshooting, see [SETUP.md](SETUP.md).
