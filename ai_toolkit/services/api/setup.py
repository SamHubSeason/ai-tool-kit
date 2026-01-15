#!/usr/bin/env python3
"""Setup script voor development."""
import os
import subprocess
import sys

def run_command(cmd, cwd=None):
    """Run a command and print output."""
    print(f"Running: {' '.join(cmd)}")
    result = subprocess.run(cmd, cwd=cwd, capture_output=True, text=True)
    if result.returncode != 0:
        print(f"Error: {result.stderr}")
        return False
    if result.stdout:
        print(result.stdout)
    return True

def main():
    print("AI Toolkit API Setup")
    print("=" * 50)
    
    # Check if .env exists
    if not os.path.exists(".env"):
        print("Creating .env from .env.example...")
        if os.path.exists(".env.example"):
            with open(".env.example", "r") as f:
                content = f.read()
            with open(".env", "w") as f:
                f.write(content)
            print("✓ .env created. Please update with your values.")
        else:
            print("✗ .env.example not found!")
            return 1
    
    # Install dependencies
    print("\nInstalling dependencies...")
    if not run_command([sys.executable, "-m", "pip", "install", "-e", "."]):
        return 1
    
    print("\n✓ Setup complete!")
    print("\nNext steps:")
    print("1. Update .env with your configuration")
    print("2. Start database: docker-compose up -d (from root)")
    print("3. Run migrations: alembic upgrade head")
    print("4. Start server: uvicorn app.main:app --reload")
    
    return 0

if __name__ == "__main__":
    sys.exit(main())

