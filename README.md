*This project has been created as part of the 42 curriculum by haiqbal.*

# Inception

## Description

Inception is a system administration project that uses Docker to set up a small
infrastructure composed of different services. The entire project runs inside a
Virtual Machine and uses Docker Compose to orchestrate the containers.

The infrastructure consists of:
- **NGINX** — the only entry point, using TLSv1.2/TLSv1.3 on port 443
- **WordPress + php-fpm** — the web application
- **MariaDB** — the database

## Project Description

### Docker vs Virtual Machines
Virtual Machines emulate entire hardware and run a full OS, making them heavy
but fully isolated. Docker containers share the host OS kernel, making them
lightweight and faster to start, but with less isolation than VMs.

### Secrets vs Environment Variables
Environment variables are visible in the process environment and can be exposed
in logs. Docker secrets are mounted as files inside containers at runtime,
making them more secure for sensitive data like passwords.

### Docker Network vs Host Network
Docker network creates an isolated virtual network between containers, so they
can communicate with each other without exposing ports to the host. Host network
removes this isolation and shares the host's network directly — forbidden in
this project.

### Docker Volumes vs Bind Mounts
Docker named volumes are managed by Docker and stored in Docker's directory.
Bind mounts map a host directory directly into the container. This project uses
named volumes configured to store data in /home/haiqbal/data, as required by
the subject.

## Instructions

### Prerequisites
- Docker and Docker Compose installed
- Domain haiqbal.42.fr mapped to the VM's reachable IP address in /etc/hosts
- Secrets files present in the secrets/ folder
- Local configuration copied from srcs/.env.example to srcs/.env
- Local TLS certificate and key generated as described in DEV_DOC.md

### Running the project
```bash
make
```

### Stopping the project
```bash
make down
```

### Full cleanup
```bash
make fclean
```

### Accessing the site
- Website: https://haiqbal.42.fr
- Admin panel: https://haiqbal.42.fr/wp-admin

## Resources

- [Docker documentation](https://docs.docker.com)
- [NGINX documentation](https://nginx.org/en/docs/)
- [WordPress CLI](https://wp-cli.org/)
- [MariaDB documentation](https://mariadb.com/kb/en/)
- [php-fpm documentation](https://www.php.net/manual/en/install.fpm.php)

### AI Usage
Claude AI was used to assist with:
- Understanding Docker networking and volume concepts
- Debugging container configuration issues
- Writing shell scripts for container initialization
- Structuring the project layout

All generated content was reviewed, tested, and understood before use.
