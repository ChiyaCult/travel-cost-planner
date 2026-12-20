FROM denoland/deno:2.9.9
# Root nur beim Bauen (Pakete installieren); der Container läuft als deno.
USER root
RUN apt-get update \
 && apt-get install -y --no-install-recommends tesseract-ocr tesseract-ocr-jpn \
 && rm -rf /var/lib/apt/lists/*
WORKDIR /app
COPY deno.json deno.lock ./
COPY src ./src
RUN deno cache --frozen src/main.ts \
 && chown -R deno:deno /deno-dir \
 && mkdir /data && chown deno:deno /data
USER deno
ENV DB_PATH=/data/app.sqlite PORT=8000
VOLUME /data
EXPOSE 8000
CMD ["deno", "run", "--frozen", "--cached-only", "--allow-net", "--allow-read=/data", "--allow-write=/data", "--allow-env", "--allow-run=tesseract", "src/main.ts"]
