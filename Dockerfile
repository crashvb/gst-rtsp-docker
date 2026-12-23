FROM crashvb/supervisord:202612232218@sha256:d8f812a2b7e3ff7aa1d7f61448f70da3e92eb20564fc0bcc5169805397f26600 AS builder
# hadolint ignore=DL3003
RUN docker-apt build-essential git libgstrtspserver-1.0-dev && \
	git clone https://github.com/johnnyxwan/gst-rtsp-cli.git && \
	cd gst-rtsp-cli && \
	make

FROM crashvb/supervisord:202612232218@sha256:d8f812a2b7e3ff7aa1d7f61448f70da3e92eb20564fc0bcc5169805397f26600
ARG org_opencontainers_image_created=undefined
ARG org_opencontainers_image_revision=undefined
LABEL \
	org.opencontainers.image.authors="Richard Davis <crashvb@gmail.com>" \
	org.opencontainers.image.base.digest="sha256:d8f812a2b7e3ff7aa1d7f61448f70da3e92eb20564fc0bcc5169805397f26600" \
	org.opencontainers.image.base.name="crashvb/supervisord:202612232218" \
	org.opencontainers.image.created="${org_opencontainers_image_created}" \
	org.opencontainers.image.description="Image containing GStreamer RTSP Server." \
	org.opencontainers.image.licenses="Apache-2.0" \
	org.opencontainers.image.source="https://github.com/crashvb/gst-rtsp-docker" \
	org.opencontainers.image.revision="${org_opencontainers_image_revision}" \
	org.opencontainers.image.title="crashvb/gst-rtsp" \
	org.opencontainers.image.url="https://github.com/crashvb/gst-rtsp-docker"

# Install packages, download files ...
COPY --from=builder /gst-rtsp-cli/dist/gst-rtsp-cli /usr/local/bin/
COPY gst-rtsp-wrapper /usr/local/bin/
RUN docker-apt gstreamer1.0-plugins-bad gstreamer1.0-plugins-good gstreamer1.0-plugins-ugly gstreamer1.0-tools gstreamer1.0-libav gstreamer1.0-rtsp libgstrtspserver-1.0-0

# Configure: gst-rtsp
ENV GST_RTSP_CONFIG=/etc/gst-rtsp
RUN mkdir --parent ${GST_RTSP_CONFIG}

# Configure: supervisor
#COPY supervisord.gst-rtsp.conf /etc/supervisor/conf.d/gst-rtsp.conf

# Configure: healthcheck
COPY healthcheck.gst-rtsp /etc/healthcheck.d/gst-rtsp

EXPOSE 554/tcp

VOLUME ${GST_RTSP_CONFIG}
