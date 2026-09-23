FROM golang:1.26-alpine AS builder
WORKDIR /app
ENV CGO_ENABLED=0 GOOS=linux GOARCH=amd64
COPY go.mod go.sum ./
RUN go mod download
COPY . .
RUN go build -ldflags="-w -s" -o server main.go

FROM alpine:3.19
RUN apk add --no-cache ca-certificates tzdata curl postgresql-client gzip jq bash && addgroup -S appgroup && adduser -S appuser -G appgroup
WORKDIR /app
COPY --from=builder /app/server /app/server
COPY --from=builder /app/scripts /app/scripts
RUN mkdir -p /app/backups && chmod -R +x /app/scripts/*.sh && chown -R appuser:appgroup /app
USER appuser
EXPOSE 8080
STOPSIGNAL SIGTERM
CMD ["/app/server"]
