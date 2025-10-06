# Demo JupyterHub Docker image
#
# This should only be used for demo or testing and not as a base image to build on.
#
# It includes the notebook package and it uses the DummyAuthenticator and the SimpleLocalProcessSpawner.
FROM quay.io/jupyterhub/jupyterhub-onbuild:main

# general ubuntu deps
RUN apt-get update && \
    apt-get install -y --no-install-recommends \
    wget \
    curl \
    git \
    jq \
    tzdata \
    build-essential \
    python3-dev \
    zlib1g-dev \
    libbz2-dev \
    liblzma-dev \
    libfuse2 \
    crun \
    runc \
    cryptsetup-bin \
    fuse \
    fuse2fs \
    uidmap \
    squashfs-tools \
    samtools \
    docker.io \
    && rm -rf /var/lib/apt/lists/*

# time zone
RUN export TZ=America/New_York && \
    cp /usr/share/zoneinfo/$TZ /etc/localtime && echo $TZ > /etc/timezone

# for binaries
ENV PATH=/bin:$PATH

# vg (latest release)
WORKDIR /bin

RUN set -e; \
    VG_URL=$(curl -s https://api.github.com/repos/vgteam/vg/releases/latest | jq -r '.assets[] | select(.name=="vg") | .browser_download_url'); \
    wget --quiet "$VG_URL" -O vg && \
    chmod +x vg

# Remove unrelated tools (Nextflow, PGGB, pafplot, samtools, R, panacus)

# singularity
WORKDIR /build

RUN apt-get update && \
    apt-get install -y --no-install-recommends software-properties-common && \
    add-apt-repository -y ppa:apptainer/ppa && \
    apt-get update && \
    apt-get install -y --no-install-recommends apptainer && \
    rm -rf /var/lib/apt/lists/*

# maybe this helps for "loop device" limit
RUN sed -i -e 's/shared loop devices = no/shared loop devices = yes/' /etc/apptainer/apptainer.conf

# # I thought this would help even more for the "loop device" issue but it made it worse
# RUN sed -i -e 's/shared loop devices = no/shared loop devices = yes/' /etc/singularity/singularity.conf && \
#     sed -i -e 's/max loop devices = 256/max loop devices = 8/' /etc/singularity/singularity.conf

# Python modules for Giraffe-DeepVariant workflow
RUN python3 -m pip install --no-cache-dir notebook snakemake pandas cyvcf2 miniwdl

# miniwdl runtime defaults: enable Apptainer inside the container
ENV MINIWDL__SINGULARITY__ENABLED=false
ENV MINIWDL__SINGULARITY__EXECUTABLE=apptainer
ENV MINIWDL__SINGULARITY__OPTIONS=--containall
ENV MINIWDL__DOCKER__ENABLED=true
ENV MINIWDL__DOCKER__SWARM__ENABLED=false
ENV MINIWDL__FILE_IO__CHOWN=false
ENV MINIWDL__FILE_IO__ROOT=/data

# RUN conda install -c conda-forge jupyter jupyterhub

# Create a demo user
WORKDIR /srv/jupyterhub

RUN useradd --create-home demo
RUN chown demo .

# Allow the demo user to access the Docker socket when mounted from host
RUN groupadd -f docker && usermod -aG docker demo

USER demo
