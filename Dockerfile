# Android 2.3.7 (Gingerbread) build environment
#
# Toolchain: Java 6 + GCC/G++ 4.4 + Python 2 + 32-bit runtime

ARG UBUNTU_RELEASE=12.04
FROM ubuntu:${UBUNTU_RELEASE}

ARG TARGET_BRANCH=android-2.3.7

LABEL org.opencontainers.image.title="AOSP ${TARGET_BRANCH} build environment" \
      aosp.branch="${TARGET_BRANCH}"

ENV DEBIAN_FRONTEND=noninteractive \
    JAVA_HOME=/usr/lib/jvm/java-6-openjdk-amd64 \
    USE_CCACHE=1 \
    CCACHE_DIR=/ccache \
    LANG=C \
    LC_ALL=C

# Precise repositories moved to old-releases after end of life.
RUN sed -i 's|archive.ubuntu.com|old-releases.ubuntu.com|g; s|security.ubuntu.com|old-releases.ubuntu.com|g' /etc/apt/sources.list

RUN apt-get update && apt-get install -y --no-install-recommends \
        build-essential gcc-4.4 g++-4.4 gcc-4.4-multilib g++-4.4-multilib \
        openjdk-6-jdk \
        python python2.7 \
        git-core gnupg flex bison gperf zip unzip curl \
        zlib1g-dev libc6-dev libc6-dev-i386 \
        ia32-libs lib32z1-dev lib32ncurses5-dev lib32readline-gplv2-dev \
        lib32stdc++6 lib32gcc1 \
        x11proto-core-dev libx11-dev libgl1-mesa-dev \
        tofrodos pngcrush schedtool xsltproc libxml2-utils python-markdown \
        ccache \
    && rm -rf /var/lib/apt/lists/*

# Multiarch systems lack /usr/include/asm; GB host tools need asm/errno.h.
RUN ln -sfn /usr/include/x86_64-linux-gnu/asm /usr/include/asm

# Build GB host tools with GCC 4.4 by default; 4.6 remains available.
RUN update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-4.6 46 \
 && update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-4.6 46 \
 && update-alternatives --install /usr/bin/gcc gcc /usr/bin/gcc-4.4 44 \
 && update-alternatives --install /usr/bin/g++ g++ /usr/bin/g++-4.4 44 \
 && update-alternatives --set gcc /usr/bin/gcc-4.4 \
 && update-alternatives --set g++ /usr/bin/g++-4.4 \
 && update-alternatives --install /usr/bin/javac javac "$JAVA_HOME/bin/javac" 600 \
 && update-alternatives --install /usr/bin/java java "$JAVA_HOME/bin/java" 600 \
 && update-alternatives --install /usr/bin/jar jar "$JAVA_HOME/bin/jar" 600 \
 && update-alternatives --install /usr/bin/javadoc javadoc "$JAVA_HOME/bin/javadoc" 600

# Create a non-root builder matching the usual host UID/GID.
RUN addgroup --gid 1000 builder \
 && adduser --disabled-password --gecos "" --uid 1000 --gid 1000 builder \
 && mkdir -p /ccache "/home/builder/${TARGET_BRANCH}" \
 && chown -R builder:builder /ccache "/home/builder/${TARGET_BRANCH}"

USER builder
ENV HOME=/home/builder
WORKDIR /home/builder/${TARGET_BRANCH}
CMD ["/bin/bash"]
