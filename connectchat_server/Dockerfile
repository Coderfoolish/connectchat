FROM dart:3.14 AS build
WORKDIR /app
COPY pubspec.* ./
RUN dart pub get
COPY . .
RUN dart build cli --target=bin/server.dart --output=/out

FROM dart:3.14
WORKDIR /app
COPY --from=build /out/bundle /app/bundle
COPY config/development.yaml config/development.yaml
COPY migrations migrations
ENTRYPOINT ["/app/bundle/bin/server"]
