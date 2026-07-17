# Multi-stage Dockerfile for Headscale
# Build context: headscale/ directory
#
#   docker build -t mynet/headscale:v1 .
#

FROM golang:1.26.4-alpine AS build-env

WORKDIR /go/src/headscale

# Install build dependencies
RUN apk add --no-cache git

# Copy go module files and vendor directory for dependency caching
COPY go.mod go.sum ./
COPY vendor/ ./vendor/

# Copy source code
COPY . .

ARG VERSION="dev"
ARG TARGETARCH

RUN CGO_ENABLED=0 GOARCH=$TARGETARCH go build \
    -mod=vendor \
    -ldflags "-X main.version=${VERSION}" \
    -o /ko-app/headscale \
    ./cmd/headscale

FROM gcr.io/distroless/static-debian12:nonroot

COPY --from=build-env /ko-app/headscale /ko-app/headscale

# Expose the ports configured in docker-compose
# 8080: HTTP API, 9090: Metrics / gRPC
EXPOSE 8080 9090

ENTRYPOINT ["/ko-app/headscale"]
