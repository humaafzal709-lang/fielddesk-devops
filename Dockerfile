FROM node:22-alpine AS build
WORKDIR /app
COPY web web
COPY ops ops
ARG REVISION=local
RUN REVISION="$REVISION" node ops/build.mjs
FROM node:22-alpine
WORKDIR /app
ENV PORT=8080
COPY --from=build /app/dist dist
COPY ops/server.mjs ops/server.mjs
USER node
EXPOSE 8080
HEALTHCHECK --interval=15s CMD node -e "fetch('http://localhost:'+process.env.PORT+'/health.json').then(r=>process.exit(r.ok?0:1)).catch(()=>process.exit(1))"
CMD ["node","ops/server.mjs"]
