#!/usr/bin/env bash
set -euo pipefail
SRC="${SRC:-$HOME/agent-rules-books}"
OUT="$(cd "$(dirname "$0")" && pwd)/rules/engineering"
COMMIT=$(git -C "$SRC" rev-parse --short HEAD)

CODE='"**/*.{ts,tsx,js,jsx,mjs,cjs,vue,svelte,astro,py,go,rs,java,kt,kts,scala,php,rb,cs,fs,swift,dart,c,h,cc,cpp,hpp,m,ex,exs,erl,clj,lua,sh}"'

emit () { # file book paths-yaml
  local file=$1 book=$2 paths=$3
  {
    if [ -n "$paths" ]; then printf -- '---\npaths:\n%s\n---\n\n' "$paths"; fi
    cat "$SRC/$book/$book.mini.md"
    printf '\n---\nSource: ciembor/agent-rules-books (%s), `%s.mini.md` v0.6, MIT License, (c) 2026 Maciej Ciemborowicz.\n' "$COMMIT" "$book"
  } > "$OUT/$file"
}

emit 01-pragmatic-programmer.md the-pragmatic-programmer ""
emit 10-software-design.md a-philosophy-of-software-design "  - $CODE"
emit 11-refactoring.md refactoring "  - $CODE"
emit 12-legacy-code.md working-effectively-with-legacy-code "  - $CODE"
emit 20-clean-architecture.md clean-architecture "  - $CODE"

emit 30-domain-design.md domain-driven-design-distilled '  - "**/{domain,domains,entities,entity,aggregates,value-objects,valueobjects,bounded-contexts,contexts,use-cases,usecases,application}/**"
  - "**/*.{entity,aggregate,usecase,use-case,domain}.*"
  - "**/{CONTEXT,GLOSSARY,UBIQUITOUS_LANGUAGE,DOMAIN}.md"'

emit 40-data-systems.md designing-data-intensive-applications '  - "**/{migrations,migration,migrate,seeders,schema,schemas,db,database,prisma,drizzle,sql,repositories,repository,models,queue,queues,events,consumers,producers,projections,cache,jobs,workers}/**"
  - "**/*.{sql,prisma,graphql,gql,proto,avsc}"
  - "**/*{repository,Repository,model,Model,schema,Schema,migration,Migration,consumer,Consumer,producer,Producer,cache,Cache}.*"
  - "**/{knexfile,drizzle.config,ormconfig,typeorm.config}.*"
  - "**/{alembic.ini,schema.rb,structure.sql}"'

emit 50-production-reliability.md release-it '  - "**/{Dockerfile,Containerfile,Procfile,Caddyfile,Makefile,Jenkinsfile}"
  - "**/{docker-compose,compose}*.{yml,yaml}"
  - "**/{.github,.gitlab,.circleci,deploy,deployment,deployments,infra,infrastructure,k8s,kubernetes,helm,charts,terraform,ansible,ops,nginx,config,middleware,middlewares,clients,client,integrations,gateways,adapters,http,jobs,workers,queue,queues,cron,scheduler,webhooks}/**"
  - "**/*.{tf,tfvars,conf,service}"
  - "**/*{client,Client,gateway,Gateway,adapter,Adapter,worker,Worker,job,Job,webhook,Webhook,middleware,Middleware}.*"
  - "**/{.env.example,.env.sample,ecosystem.config.js,fly.toml,vercel.json,netlify.toml,render.yaml,app.yaml,serverless.yml}"'
