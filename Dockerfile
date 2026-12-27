FROM python:3.15.3-alpine@sha256:13776e2caf0d34b5e76aedb7cec8682d4912b694e2cfda15ec7391124c1d211b AS builder

# Prevent Python from writing out pyc files
ENV PYTHONDONTWRITEBYTECODE=1

# Keep Python from buffering stdin/stdout
ENV PYTHONUNBUFFERED=1

# Enable custom virtual environment
ENV VIRTUAL_ENV=/opt/venv
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

# renovate: datasource=pypi depName=pip versioning=pep440
ARG PIP_VERSION="26.3.1"

# Set the working directory
WORKDIR /app

# Add requirements file
COPY requirements.txt .

# Install requirements
RUN python3 -m venv ${VIRTUAL_ENV} && \
    pip install --no-cache-dir --upgrade pip=="${PIP_VERSION}" && \
    pip install --no-cache-dir -r requirements.txt && \
    pip uninstall -y pip


FROM python:3.15.3-alpine@sha256:13776e2caf0d34b5e76aedb7cec8682d4912b694e2cfda15ec7391124c1d211b

# renovate: datasource=repology depName=alpine_3_24/firefox versioning=loose
ARG FIREFOX_VERSION="161.0.1-r0"

# renovate: datasource=repology depName=alpine_3_24/font-noto versioning=loose
ARG FONT_MOTO_VERSION="2026.12.01-r0"

# renovate: datasource=repology depName=alpine_edge/geckodriver versioning=loose
ARG GECKODRIVER_VERSION="0.37.1-r1"

# renovate: datasource=repology depName=alpine_3_24/openssl versioning=loose
ARG OPENSSL_VERSION="3.5.10-r0"

# renovate: datasource=repology depName=alpine_3_24/expat versioning=loose
ARG EXPAT_VERSION="2.11.0-r0"

# renovate: datasource=repology depName=alpine_3_24/sqlite versioning=loose
ARG SQLITE_VERSION="3.54.1-r1"

# renovate: datasource=repology depName=alpine_3_24/util-linux versioning=loose
ARG UTIL_LINUX_VERSION="2.42.4-r3"

# renovate: datasource=repology depName=alpine_3_24/zlib versioning=loose
ARG ZLIB_VERSION="1.4-r0"

# renovate: datasource=repology depName=alpine_3_24/busybox versioning=loose
ARG BUSYBOX_VERSION="1.38.0-r13"

# Install required packages and apply fixes for vulnerabilities reported by Trivy
RUN apk add --no-cache \
      busybox="${BUSYBOX_VERSION}" \
      busybox-binsh="${BUSYBOX_VERSION}" \
      firefox="${FIREFOX_VERSION}" \
      font-noto="${FONT_MOTO_VERSION}" \
      libcrypto3="${OPENSSL_VERSION}" \
      libexpat="${EXPAT_VERSION}" \
      libssl3="${OPENSSL_VERSION}" \
      libuuid="${UTIL_LINUX_VERSION}" \
      sqlite-libs="${SQLITE_VERSION}" \
      ssl_client="${BUSYBOX_VERSION}" \
      zlib="${ZLIB_VERSION}" && \
    apk add --no-cache --repository=https://dl-cdn.alpinelinux.org/alpine/edge/community geckodriver="${GECKODRIVER_VERSION}" && \
    ln -s /usr/bin/geckodriver /usr/local/bin/geckodriver && \
    pip uninstall -y pip && \
    rm -rf /var/cache/apk/* /tmp/*

# Enable custom virtual environment
ENV VIRTUAL_ENV=/opt/venv
ENV PATH="$VIRTUAL_ENV/bin:$PATH"

# Copy dependencies from previous stage
COPY --from=builder $VIRTUAL_ENV $VIRTUAL_ENV

# Set the working directory
WORKDIR /app

# Copy and set the entrypoint bash script
COPY renew.py .
ENTRYPOINT ["python3", "renew.py"]
