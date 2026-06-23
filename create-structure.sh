#!/bin/bash

# Create folder structure for JStore

echo "Creating JStore folder structure..."

# Command layer
mkdir -p cmd/server

# Internal packages
mkdir -p internal/{admin,auth,brands,categories,config,database,emails,middleware,permissions,products,roles,search,storage,users,variants,vendors,wishlist}

# Web layer
mkdir -p web/static/{css,js,images}
mkdir -p web/templates/{layouts,pages,partials}

# Migrations
mkdir -p migrations

# Docker
mkdir -p docker

# Scripts
mkdir -p scripts

# Add .gitkeep to preserve empty directories
find . -type d -not -path './.git/*' -not -path './.*' | while read dir; do
  touch "$dir/.gitkeep"
done

echo "Folder structure created successfully"
echo ""
echo "To get started:"
echo "1. go mod download"
echo "2. make up"
echo "3. make migrate-up"
