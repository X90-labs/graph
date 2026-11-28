FROM golang:1.25-alpine AS development
WORKDIR /app
COPY go.mod go.sum ./
RUN go mod download
COPY . .
ENV ENGINE_HOST=0.0.0.0 ENGINE_PORT=8081
EXPOSE 8081
CMD ["go", "run", "./cmd/engine"]

FROM development AS build
RUN CGO_ENABLED=0 go build -mod=readonly -trimpath -o /graph-engine ./cmd/engine

FROM scratch AS runtime
COPY --from=build /graph-engine /graph-engine
ENV ENGINE_HOST=0.0.0.0 ENGINE_PORT=8081
USER 65532:65532
EXPOSE 8081
ENTRYPOINT ["/graph-engine"]
