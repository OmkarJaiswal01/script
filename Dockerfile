# Use official Microsoft PowerShell image
FROM mcr.microsoft.com/powershell:latest

# Set working directory in container
WORKDIR /app

# Copy the script into container
COPY set-signature.ps1 .

# Default command to run your script
CMD ["pwsh", "./set-signature.ps1"]
