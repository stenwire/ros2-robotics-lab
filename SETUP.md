# ROS2 Humble + Gazebo Docker Setup Guide

This guide covers how to set up and run the ROS2 Humble + Gazebo Harmonic Docker environment on Windows, macOS, and Ubuntu.

---

## Prerequisites (All Platforms)

- [Docker Desktop](https://www.docker.com/products/docker-desktop/) installed and running
- [Git](https://git-scm.com/) installed
- This repository cloned locally

```bash
git clone <repo-url>
cd ROS
```

---

## Windows

### 1. Install an X Server (VcXsrv)

Download and install **VcXsrv** from:
https://sourceforge.net/projects/vcxsrv/

### 2. Launch XLaunch

1. Open **XLaunch** from the Start Menu
2. Select **"Multiple windows"** → click Next
3. Select **"Start no client"** → click Next
4. Check **"Disable access control"** → click Next
5. Click **Finish**

A small X icon will appear in your system tray — the X server is now running.

### 3. Fix Shell Script Line Endings

Windows uses CRLF line endings, which break Linux shell scripts inside Docker. Run this once in PowerShell to fix `init.sh`:

```powershell
$file = ".\ros2_humble_ws\init.sh"
$content = [System.IO.File]::ReadAllText($file)
$fixed = $content -replace "`r`n", "`n"
[System.IO.File]::WriteAllText($file, $fixed, [System.Text.UTF8Encoding]::new($false))
```

To prevent this issue in future edits, add a `.gitattributes` file at the project root:

```
*.sh text eol=lf
```

### 4. Set the DISPLAY Variable and Start the Container

Open PowerShell, navigate to the project folder, and run:

```powershell
$env:DISPLAY = "host.docker.internal:0.0"
docker-compose up
```

### 5. Open a Shell in the Container

In a new PowerShell window:

```powershell
docker exec -it ros2_humble_gazebo_harmonic bash
```

### 6. Launch Gazebo

Inside the container:

```bash
ign gazebo
```

The Gazebo GUI will appear on your Windows desktop via VcXsrv.

---

## macOS

### 1. Install XQuartz

Download and install **XQuartz** from:
https://www.xquartz.org/

After installing, **log out and back in** (or reboot) for XQuartz to take effect.

### 2. Allow Network Connections in XQuartz

1. Open **XQuartz**
2. Go to **Preferences → Security**
3. Check **"Allow connections from network clients"**
4. Restart XQuartz

### 3. Allow Local Docker Connections

In a terminal:

```bash
xhost +localhost
```

### 4. Set the DISPLAY Variable and Start the Container

```bash
export DISPLAY=host.docker.internal:0
docker-compose up
```

### 5. Open a Shell in the Container

In a new terminal:

```bash
docker exec -it ros2_humble_gazebo_harmonic bash
```

### 6. Launch Gazebo

Inside the container:

```bash
ign gazebo
```

---

## Ubuntu

### 1. Allow Docker to Access the X Server

```bash
xhost +local:docker
```

### 2. Start the Container

```bash
docker-compose up
```

> The `DISPLAY` environment variable is already set on Ubuntu — no manual configuration needed.

### 3. Open a Shell in the Container

In a new terminal:

```bash
docker exec -it ros2_humble_gazebo_harmonic bash
```

### 4. Launch Gazebo

Inside the container:

```bash
ign gazebo
```

---

## Using the Makefile

If you have `make` installed, you can use shortcut commands instead of typing `docker` commands manually:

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
├── docker-compose.yml       # Defines the container configuration
├── Makefile                 # Shortcut commands
├── README.md                # Project overview and quick start
├── SETUP.md                 # This file
└── ros2_humble_ws/
    └── init.sh              # Startup script run when the container starts
```

## What's Inside the Container

| Component | Version |
|---|---|
| ROS2 | Humble |
| Gazebo | Harmonic (via `ros-humble-ros-gz`) |
| Base image | `ros:humble` |

The container:
- Sources ROS2 and workspace setup files automatically via `.bashrc`
- Sets `GZ_SIM_RESOURCE_PATH` to include your workspace for custom models
- Mounts `./ros2_humble_ws` to `/ros2_humble_ws/src` inside the container

## Common Issues

| Problem | Cause | Fix |
|---|---|---|
| `bad interpreter: /bin/bash^M` | CRLF line endings in `.sh` file | Run `make fix-endings` or the PowerShell fix in Step 3 (Windows) |
| `xhost: command not found` | `xhost` is Linux-only | Use VcXsrv (Windows) or XQuartz (macOS) instead |
| Gazebo opens but no display | X server not running or `DISPLAY` not set | Ensure VcXsrv/XQuartz is running and `DISPLAY` is exported |
| Container exits immediately | Script error in `init.sh` | Check for CRLF issues or syntax errors in the script |
