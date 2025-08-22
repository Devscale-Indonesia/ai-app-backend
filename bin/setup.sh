#!/bin/bash

# Source utility functions
source "$(dirname "$0")/utils.sh"

# Function to check if command exists
command_exists() {
    command -v "$1" >/dev/null 2>&1
}

# Function to get Python version
get_python_version() {
    if command_exists python3; then
        python3 --version 2>&1 | grep -oE '[0-9]+\.[0-9]+' | head -1
    else
        echo "0.0"
    fi
}

# Function to compare versions
version_ge() {
    printf '%s\n%s\n' "$2" "$1" | sort -V -C
}

print_info "Starting setup process..."

# Check if Python 3.12 is installed
print_info "Checking Python 3.12 installation..."
PYTHON_VERSION=$(get_python_version)

if version_ge "$PYTHON_VERSION" "3.12"; then
    print_info "Python $PYTHON_VERSION is installed (>= 3.12 required)"
else
    print_warning "Python 3.12 or higher not found. Current version: $PYTHON_VERSION"
    print_info "Installing Python 3.12..."
    
    # Check if we're on macOS
    if [[ "$OSTYPE" == "darwin"* ]]; then
        # Check if Homebrew is installed
        if command_exists brew; then
            print_info "Installing Python 3.12 via Homebrew..."
            brew install python@3.12
        else
            print_error "Homebrew not found. Please install Homebrew first or install Python 3.12 manually."
            exit 1
        fi
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        # Linux installation
        if command_exists apt-get; then
            print_info "Installing Python 3.12 via apt..."
            sudo apt-get update
            sudo apt-get install -y python3.12 python3.12-venv python3.12-pip
        elif command_exists yum; then
            print_info "Installing Python 3.12 via yum..."
            sudo yum install -y python3.12 python3.12-venv python3.12-pip
        else
            print_error "Package manager not found. Please install Python 3.12 manually."
            exit 1
        fi
    else
        print_error "Unsupported operating system. Please install Python 3.12 manually."
        exit 1
    fi
fi

# Check if uv is installed
print_info "Checking uv installation..."
if command_exists uv; then
    print_info "uv is already installed"
    uv --version
else
    print_warning "uv not found. Installing uv..."
    
    # Install uv using the official installer
    if command_exists curl; then
        print_info "Installing uv via curl..."
        curl -LsSf https://astral.sh/uv/install.sh | sh
        
        # Add uv to PATH for current session
        export PATH="$HOME/.cargo/bin:$PATH"
        
        # Check if installation was successful
        if command_exists uv; then
            print_info "uv installed successfully"
            uv --version
        else
            print_error "Failed to install uv. Please install manually."
            exit 1
        fi
    else
        print_error "curl not found. Please install curl or install uv manually."
        exit 1
    fi
fi

# Run uv sync
print_info "Running uv sync..."
if uv sync; then
    print_info "uv sync completed successfully"
else
    print_error "uv sync failed"
    exit 1
fi

# Run database migrations
print_info "Running database migrations..."
if uv run alembic upgrade head; then
    print_info "Database migrations completed successfully"
else
    print_error "Database migrations failed"
    exit 1
fi

print_info "Setup completed successfully!"
print_info "You may need to restart your terminal or run 'source ~/.bashrc' (or ~/.zshrc) to use uv if it was just installed."