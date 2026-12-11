# Deployment Guide

## Production Build

The production build uses a multi-stage Docker build process:

1. **Build Stage**: Compiles TypeScript and builds the React app
2. **Runtime Stage**: Serves static files with nginx

## SSL/HTTPS Configuration

HTTPS is **opt-in**. By default the production container serves plain HTTP on port 80 and needs no certificates, volumes or extra configuration. At startup the entrypoint picks a mode and logs one line saying which:

- **HTTPS**: when `SSL_ENABLED` is not `false` **and** both the certificate and the key exist at `SSL_CERT_PATH` / `SSL_KEY_PATH`. Port 443 serves the app and port 80 redirects to HTTPS (except `/healthz`).
- **HTTP only**: otherwise.

The nginx config lives in `nginx/`: `http.conf`, `https.conf` and the shared `site.conf`. The entrypoint installs one of the first two and runs `nginx -t` before starting.

### Setting Up SSL Certificates

1. **Obtain SSL certificates** (Let's Encrypt, custom CA, or self-signed for testing)

2. **Place certificates in `./ssl`** (git-ignored):
   ```bash
   mkdir -p ssl
   cp your-cert.pem ssl/cert.pem
   cp your-key.pem ssl/key.pem
   ```

3. **Start production.** `docker-compose.prod.yml` already mounts `./ssl` read-only at `/etc/nginx/ssl`. Set `SSL_DIR` in `.env.production` to use another folder.
   ```bash
   ./dock prod
   ```

To run plain `docker`, mount the certificates yourself (see Manual Deployment below). Set `SSL_ENABLED=false` to force HTTP only even when certificates are present.

### Let's Encrypt Certificates

For Let's Encrypt certificates:

```bash
# Install certbot (on host)
sudo apt-get install certbot

# Obtain certificates
sudo certbot certonly --standalone -d yourdomain.com

# Copy certificates to project
sudo cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem ssl/cert.pem
sudo cp /etc/letsencrypt/live/yourdomain.com/privkey.pem ssl/key.pem
```

### Environment Variables

Production variables are optional. Copy `.env.production.example` to `.env.production` (git-ignored) to set them:

- `NODE_ENV`: `production`
- `HTTP_PORT`: host port for HTTP (default: 80)
- `HTTPS_PORT`: host port for HTTPS (default: 443)
- `SSL_ENABLED`: set `false` to force HTTP only (default: unset, meaning HTTPS if certificates exist)
- `SSL_DIR`: host folder holding `cert.pem` and `key.pem` (default: `./ssl`)
- `SSL_CERT_PATH`: certificate path inside the container (default: `/etc/nginx/ssl/cert.pem`)
- `SSL_KEY_PATH`: key path inside the container (default: `/etc/nginx/ssl/key.pem`)
- `VITE_API_URL`: production API URL (baked into the bundle at build time)

## Deploying to Production

### Using Docker Compose

1. **Build and start production container:**
   ```bash
   ./dock prod
   ```

2. **Or use Docker Compose directly:**
   ```bash
   docker compose -f docker-compose.prod.yml up --build -d
   ```

### Manual Deployment

1. **Build the production image:**
   ```bash
   docker build -f Dockerfile.prod -t app-prod .
   ```

2. **Run it over HTTP** (no volumes needed):
   ```bash
   docker run -d -p 80:80 --name app-prod app-prod
   curl -fsS localhost/healthz   # ok
   ```

3. **Or with HTTPS**, mounting certificates:
   ```bash
   docker run -d \
     -p 80:80 \
     -p 443:443 \
     -v $(pwd)/ssl:/etc/nginx/ssl:ro \
     --name app-prod \
     app-prod
   ```

### Production Checklist

- [ ] (If using HTTPS) certificates mounted and the startup log says HTTPS mode
- [ ] Environment variables set in `.env.production` (optional)
- [ ] Security headers verified in `nginx/site.conf`
- [ ] `/healthz` returns `ok`
- [ ] (If using HTTPS) HTTP to HTTPS redirect working
- [ ] Static assets being served correctly
- [ ] Container restart policy set (`unless-stopped`)
- [ ] Logs being collected/monitored
- [ ] Resource limits configured (if needed)

## Nginx Configuration

The production nginx configuration (`nginx/`) includes:

- **Health endpoint**: `GET /healthz` returns `200 ok` (used by the Compose healthcheck)
- **HTTP to HTTPS redirect** (only in HTTPS mode)
- **Security headers**:
  - Strict-Transport-Security
  - X-Frame-Options
  - X-Content-Type-Options
  - X-XSS-Protection
  - Referrer-Policy
- **Gzip compression** for text assets
- **Static asset caching** (1 year for immutable assets)
- **SPA routing support** (all routes serve index.html)

## Scaling Considerations

### Horizontal Scaling

For horizontal scaling:
- Use a load balancer (nginx, HAProxy, cloud load balancer)
- Deploy multiple container instances
- Ensure SSL termination at load balancer or each instance

### Vertical Scaling

- Adjust Docker resource limits
- Monitor container resource usage: `./dock status`
- Optimize build size and runtime memory

## Monitoring

### Container Health

Check container status:
```bash
./dock status
```

View logs:
```bash
./dock logs
```

### Resource Monitoring

Monitor resource usage:
```bash
docker stats <container-name>   # or ./dock status
```

## Certificate Renewal

For Let's Encrypt certificates (90-day expiration):

1. **Set up automatic renewal:**
   ```bash
   sudo certbot renew --dry-run
   ```

2. **Create renewal script:**
   ```bash
   #!/bin/bash
   certbot renew
   cp /etc/letsencrypt/live/yourdomain.com/fullchain.pem /path/to/project/ssl/cert.pem
   cp /etc/letsencrypt/live/yourdomain.com/privkey.pem /path/to/project/ssl/key.pem
   docker compose -f docker-compose.prod.yml restart app-prod
   ```

3. **Add to crontab:**
   ```bash
   0 0 * * * /path/to/renewal-script.sh
   ```

## Troubleshooting

**Container won't start:**
- Check nginx logs: `./dock logs` (the first line says which mode it started in)
- If you expected HTTPS but got HTTP, check that both certificate files exist and `SSL_ENABLED` is not `false`

**SSL errors:**
- Verify certificates are valid
- Check certificate paths in `.env.production`
- Ensure certificates are mounted correctly

**404 errors on routes:**
- Verify `nginx/site.conf` includes SPA routing (`try_files`)
- Check that build output is correct

**Performance issues:**
- Enable gzip compression (already configured)
- Verify static asset caching
- Check container resource limits

