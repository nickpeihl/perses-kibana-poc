## Perses + Kibana exporter demo (turn-key)

This is a minimal “demo mode” environment for viewing a **Kibana-exported Perses dashboard** without installing Perses plugins or running `percli` locally.

It starts:

- **Elasticsearch** (security disabled) with a tiny seeded dataset
- **Perses** with:
  - seeded `local_db/` containing a `foo` project, a default Elasticsearch datasource, and a `logs-web-traffic` dashboard
  - bundled plugin archives (core panels + `ElasticsearchEsql`)

### Run it

```bash
cd ~/Development/Elastic/playground-demos/perses-kibana-demo
docker compose up -d --build
```

Then open:

- `http://localhost:8080/projects/foo/dashboards/logs-web-traffic`

### Notes

- **Bundling the ES|QL plugin artifact is fine** for a demo image. Perses loads plugin schemas and frontend modules from the plugin archives on startup; baking the `ElasticsearchEsql-*.tar.gz` into the image is the same as copying it into `plugins-archive/` locally.
- If you update the ES|QL plugin implementation, rebuild the demo image (`docker compose build perses`).
- Elasticsearch is exposed on `http://localhost:19200` to avoid conflicting with any locally-running dev clusters on `:9200`.
- Seeding defaults to **5000 docs over 14 days**. You can override with:
  - `DOCS` (default `5000`)
  - `SPAN_DAYS` (default `14`)

### Cleanup

```bash
docker compose down -v
```

### Troubleshooting

If you see a Perses UI runtime error (for example after you’ve edited seed files), reset everything:

```bash
docker compose down -v
docker compose up -d --build
```

