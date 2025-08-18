# Adopted Operations Files

This directory contains adopted copies of all Docker, deployment, and integration scripts, assets, and templates. These files are frozen snapshots of the original implementation and should be used as a reference for the new implementation.

## Directory Structure

- `docker/`: Contains Docker-related files (Dockerfile, docker-compose files)
- `scripts/`: Contains shell scripts for various operations
- `templates/`: Contains template files (currently empty)
- `backend/`: Contains backend-specific files (e.g., Dockerfile.dev)

## Purpose

This directory serves as a reference for the original implementation while allowing for the creation of a new implementation. The files in this directory should not be modified directly; instead, they should be used as a reference when creating new versions of these files.

## Usage

To use these files as a reference for a new implementation:

1. Copy the relevant files to a new location
2. Make necessary modifications for the new implementation
3. Test thoroughly before deploying

## Last Updated

2025-08-17 - Initial adoption of files
