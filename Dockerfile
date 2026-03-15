FROM ubuntu:24.04

ARG GODOT_VERSION=4.6.1-stable

ENV DEBIAN_FRONTEND=noninteractive \
    GODOT_VERSION=${GODOT_VERSION} \
    DOTNET_NOLOGO=1 \
    DOTNET_CLI_TELEMETRY_OPTOUT=1

# Install base dependencies
RUN apt-get update && apt-get install -y --no-install-recommends \
    ca-certificates \
    wget \
    libfontconfig1 \
    libgl1 \
    libx11-6 \
    libxcursor1 \
    libxi6 \
    libxinerama1 \
    libxrandr2 \
    libxrender1 \
    && rm -rf /var/lib/apt/lists/*

# Install .NET 9.0 SDK
RUN wget -q https://dot.net/v1/dotnet-install.sh -O /tmp/dotnet-install.sh \
    && chmod +x /tmp/dotnet-install.sh \
    && /tmp/dotnet-install.sh --channel 9.0 --install-dir /usr/share/dotnet \
    && ln -s /usr/share/dotnet/dotnet /usr/bin/dotnet \
    && rm /tmp/dotnet-install.sh

# Install wasm-tools workload
RUN dotnet workload install wasm-tools

# Set up directory structure
RUN mkdir -p /opt/godot/bin \
    /opt/godot/templates \
    /opt/godot/nuget \
    /root/.local/share/godot/export_templates

# Copy pre-built artifacts
COPY godot-editor /opt/godot/bin/godot
COPY web_release.zip /opt/godot/templates/
COPY web_debug.zip /opt/godot/templates/
COPY GodotSharp /opt/godot/bin/GodotSharp
COPY nuget /opt/godot/nuget

RUN chmod +x /opt/godot/bin/godot

# Configure NuGet source for Godot packages
RUN dotnet nuget add source /opt/godot/nuget --name GodotLocal

COPY entrypoint.sh /opt/godot/entrypoint.sh
RUN chmod +x /opt/godot/entrypoint.sh

WORKDIR /project

ENTRYPOINT ["/opt/godot/entrypoint.sh"]
