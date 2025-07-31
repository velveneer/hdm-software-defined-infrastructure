#!/bin/bash
set -e

# Update package index and upgrade existing packages
apt update && apt -y upgrade

# Install nginx
apt -y install nginx

# Start nginx immediately
systemctl start nginx

# Enable nginx to start on boot
systemctl enable nginx

