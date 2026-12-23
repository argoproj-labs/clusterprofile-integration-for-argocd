# syntax=docker/dockerfile:1
# Include source dependencies from go.mod alongside the final image SBOM.
ARG BUILDKIT_SBOM_SCAN_CONTEXT=true
FROM --platform=$BUILDPLATFORM golang:1.26.12 AS builder

WORKDIR /workspace
ARG TARGETOS
ARG TARGETARCH

COPY go.mod go.mod
COPY go.sum go.sum
RUN go mod download

COPY *.go ./

ARG VERSION=dev
ARG GIT_COMMIT=unknown
ARG BUILD_DATE=unknown
RUN CGO_ENABLED=0 GOOS=${TARGETOS} GOARCH=${TARGETARCH} go build -a \
    -ldflags="-X main.version=${VERSION} -X main.gitCommit=${GIT_COMMIT} -X main.buildDate=${BUILD_DATE}" \
    -o manager .

FROM gcr.io/distroless/static:nonroot
WORKDIR /
COPY --from=builder /workspace/manager .
USER 65532:65532

ENTRYPOINT ["/manager"]
