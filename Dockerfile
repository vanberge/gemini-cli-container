# Use the latest version of Ubuntu as the base image
FROM ubuntu:latest

# Prevent interactive prompts during package installation
ENV DEBIAN_FRONTEND=noninteractive

# Install dependencies, Node and npm
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
        curl \
        ca-certificates \
        gnupg && \
    # Import the NodeSource repository key
    curl -fsSL https://deb.nodesource.com/gpgkey/nodesource-repo.gpg.key | gpg --dearmor -o /etc/apt/keyrings/nodesource.gpg && \
    # Set the NodeSource repository for Node 20 LTS
    NODE_MAJOR=20 && \
    echo "deb [signed-by=/etc/apt/keyrings/nodesource.gpg] https://deb.nodesource.com/node_$NODE_MAJOR.x nodistro main" | tee /etc/apt/sources.list.d/nodesource.list && \
    # Update and install Node.js (this includes npm)
    apt-get update && \
    apt-get install -y nodejs && \
    # Clean up APT cache to reduce image size
    apt-get clean && \
    rm -rf /var/lib/apt/lists/*

# Install Google Cloud SDK (gcloud)
# This is required for project-level authentication via Application Default Credentials (ADC)
RUN echo "deb [signed-by=/usr/share/keyrings/cloud.google.gpg] https://packages.cloud.google.com/apt cloud-sdk main" | tee -a /etc/apt/sources.list.d/google-cloud-sdk.list && \
    curl https://packages.cloud.google.com/apt/doc/apt-key.gpg | apt-key --keyring /usr/share/keyrings/cloud.google.gpg add - && \
    apt-get update && \
    apt-get install -y google-cloud-sdk

# Configuration
# Set a placeholder environment variable for your Google Cloud Project ID.
# YOU MUST replace "YOUR_PROJECT_ID" when running the container or use --build-arg
# ENV GOOGLE_CLOUD_PROJECT=""
# ENV GEMINI_API_KEY=""

# Install Gemini CLI
RUN npm install -g @google/gemini-cli

# Optional: Verify the installation
RUN gemini --version

# Set the default command to /bin/bash so when the container runs,
CMD ["/bin/bash"]

# Instructions to use this:
# 1. Build the image: docker build -t gemini-cli-ubuntu .
# 2. Run the container: docker run -it -e GOOGLE_CLOUD_PROJECT='your-project-id' -e GEMINI_API_KEY='your-gemini-api-key' gemini-cli-ubuntu
# 3. Inside the container, run: gemini
