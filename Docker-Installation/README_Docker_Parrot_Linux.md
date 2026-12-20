# Docker Installation on Parrot Linux

A step-by-step Docker Engine installation and verification guide for a
Parrot Linux VM.

## 1. Lab environment

  Item                 Value
  -------------------- ---------------------
  Linux distribution   Parrot Linux
  VM RAM               8 GB
  vCPU                 2
  Disk                 128 GB
  Purpose              DevOps learning lab

> Parrot Linux is Debian-based. This guide uses the Docker packages
> provided by the configured Parrot/Debian APT repositories. Package
> versions and availability can vary by Parrot release.

## 2. Check your Linux distribution

Open a terminal or connect to the VM over SSH.

``` bash
cat /etc/os-release
uname -r
whoami
```

Check whether Docker is already installed:

``` bash
docker --version
```

If the command returns `command not found`, continue with the
installation.

## 3. Update package lists

``` bash
sudo apt update
```

Optionally upgrade installed packages:

``` bash
sudo apt upgrade -y
```

Install basic certificate and download utilities:

``` bash
sudo apt install -y ca-certificates curl
```

## 4. Install Docker Engine

Install Docker from the Parrot/Debian package repository:

``` bash
sudo apt install -y docker.io
```

Check the installed version:

``` bash
docker --version
```

> Do not add an Ubuntu Docker repository to Parrot Linux. If you
> specifically require the latest Docker CE release rather than the
> distribution package, first confirm your Parrot release's Debian base
> and follow Docker's official Debian installation instructions.

## 5. Install Docker Compose (optional)

Check whether the Compose v2 plugin is available:

``` bash
sudo apt install -y docker-compose
```

Then check:

``` bash
docker compose version
```

Depending on the package version, the legacy command may instead be
available:

``` bash
docker-compose --version
```

Use the command that is actually installed. Compose is optional for
running individual containers, but useful for multi-container
applications.

## 6. Start and enable Docker

Start Docker now and configure it to start automatically at boot:

``` bash
sudo systemctl enable --now docker
```

Check the service:

``` bash
sudo systemctl status docker --no-pager
```

Expected status:

``` text
Active: active (running)
```

If Docker is not active, inspect its logs:

``` bash
sudo journalctl -u docker -n 100 --no-pager
```

## 7. Run Docker commands without sudo (optional)

By default, use `sudo` for Docker commands. If you want your regular
user to run Docker commands without `sudo`, add that user to the
`docker` group:

``` bash
sudo usermod -aG docker "$USER"
```

Apply the new group membership:

``` bash
newgrp docker
```

Check your groups:

``` bash
groups
```

> **Security warning:** Membership in the `docker` group grants
> root-equivalent control over the host. Only add trusted users. If you
> do not want to grant this access, skip this section and continue using
> `sudo docker ...`.

## 8. Verify Docker installation

Check the Docker client version:

``` bash
docker --version
```

Check Docker service status:

``` bash
sudo systemctl is-active docker
```

Check Docker engine information:

``` bash
docker info
```

List running containers:

``` bash
docker ps
```

## 9. Run the Hello World test container

Run:

``` bash
docker run --rm hello-world
```

Docker will download the small test image if it is not already present,
create a container, run it, and remove the container when it exits.

A successful run displays a message beginning with:

``` text
Hello from Docker!
```

This confirms that the Docker client can communicate with the Docker
Engine and run a container.

## 10. Run an Nginx test container (optional)

Download the Nginx image:

``` bash
docker pull nginx:alpine
```

Start a container in the background and map host port `8080` to
container port `80`:

``` bash
docker run -d \
  --name nginx-test \
  -p 8080:80 \
  nginx:alpine
```

Check that it is running:

``` bash
docker ps
```

Test it locally from the VM:

``` bash
curl http://127.0.0.1:8080
```

You should receive Nginx HTML output.

Stop and remove the test container:

``` bash
docker rm -f nginx-test
```

If you need to access the test page from another machine, allow TCP port
8080 only from a trusted source in the VM or cloud firewall. Do not
expose test services publicly without a security review.

## 11. Essential Docker commands

  Command                        Purpose
  ------------------------------ ------------------------------------
  `docker --version`             Display Docker version
  `docker info`                  Display Docker Engine details
  `docker ps`                    List running containers
  `docker ps -a`                 List all containers
  `docker images`                List local images
  `docker pull nginx`            Download an image
  `docker run hello-world`       Run a test container
  `docker logs <container>`      View container logs
  `docker stop <container>`      Stop a running container
  `docker start <container>`     Start a stopped container
  `docker restart <container>`   Restart a container
  `docker rm <container>`        Remove a stopped container
  `docker rmi <image>`           Remove an image
  `docker stats`                 View live container resource usage
  `docker inspect <container>`   Inspect container configuration

## 12. Useful service-management commands

Start Docker:

``` bash
sudo systemctl start docker
```

Stop Docker:

``` bash
sudo systemctl stop docker
```

Restart Docker:

``` bash
sudo systemctl restart docker
```

Enable Docker at boot:

``` bash
sudo systemctl enable docker
```

Check Docker status:

``` bash
sudo systemctl status docker --no-pager
```

Follow Docker service logs:

``` bash
sudo journalctl -u docker -f
```

## 13. Troubleshooting

### A. Docker command not found

``` bash
sudo apt update
sudo apt install -y docker.io
```

### B. Docker service is not running

``` bash
sudo systemctl status docker --no-pager
sudo journalctl -u docker -n 100 --no-pager
sudo systemctl restart docker
```

### C. Permission denied when running Docker

Try:

``` bash
sudo docker ps
```

If this works, the issue is likely user permissions. If you chose to use
the `docker` group, log out and back in after adding your user, then
check:

``` bash
groups
```

Remember that Docker group membership grants root-equivalent privileges.

### D. Port 8080 is already in use

Choose another host port, for example `8081`:

``` bash
docker run -d \
  --name nginx-test \
  -p 8081:80 \
  nginx:alpine
```

Test it:

``` bash
curl http://127.0.0.1:8081
```

### E. Inspect Docker disk usage

``` bash
docker system df
```

Do not run broad prune commands without checking what they will remove.
Commands such as `docker system prune -a` can delete unused images and
other resources you may want to keep.

## 14. Security checklist

-   Keep Docker packages updated.
-   Give `docker` group access only to trusted users.
-   Do not expose the Docker daemon on TCP port `2375`.
-   Do not mount sensitive host directories into containers
    unnecessarily.
-   Avoid running containers as root when the image supports a non-root
    user.
-   Use trusted images and review image tags before deployment.
-   Restrict published container ports with host and cloud firewalls.
-   Do not store passwords, access tokens, or private keys in
    Dockerfiles or container images.

## 15. Installation completion checklist

-   [ ] Confirmed Parrot Linux release.
-   [ ] Updated APT package lists.
-   [ ] Installed `docker.io`.
-   [ ] Started and enabled Docker service.
-   [ ] Checked Docker service status.
-   [ ] Ran `docker info`.
-   [ ] Successfully ran `docker run --rm hello-world`.
-   [ ] Optionally tested Nginx and removed the test container.
-   [ ] Reviewed Docker group and network security implications.

## Official documentation

-   Docker Engine installation: https://docs.docker.com/engine/install/
-   Docker Engine on Debian:
    https://docs.docker.com/engine/install/debian/
-   Docker post-installation steps:
    https://docs.docker.com/engine/install/linux-postinstall/
-   Docker Compose: https://docs.docker.com/compose/

------------------------------------------------------------------------

*Document purpose: Personal DevOps lab runbook. Validate package
availability and commands against your installed Parrot Linux release
before reusing this guide on another system.*
