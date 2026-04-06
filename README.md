# Homelab Infrastructure

Infraestructura propia construida desde cero con VPS en Vultr y servidor local, 
interconectados mediante Cloudflare Tunnel sin IP pública.

## Demo

> Video walkthrough: [próximamente]

## Arquitectura general
Internet → Cloudflare → VPS Vultr (Caddy) → Cloudflare Tunnel → Servidor local
↓
Reverse SSH Tunnel
## Componentes

### VPS Vultr
- Sistema: Ubuntu 22.04
- Web server: Caddy (config modular)
- Node.js app: workschedule en :8081
- Reverse SSH tunnel hacia servidor local

### Servidor local
- Sistema: Ubuntu 22.04
- Docker: n8n en :5678, PostgreSQL en :5432
- Nginx: portfolio estático
- Cloudflared: tunnel hacia Cloudflare

### Red
- Dominio: endanus.online (Cloudflare)
- SSL: Cloudflare Flexible
- Zero Trust SSH con One-time PIN

## Servicios activos

| Servicio | URL |
|---|---|
| Portfolio | portfolio.endanus.online |
| n8n | n8n.endanus.online |
| Workschedule | workschedule.endanus.online |
| SSH seguro | ssh.endanus.online |

## Stack

| Herramienta | Uso |
|---|---|
| Cloudflare Tunnel | Exponer servicios sin IP pública |
| Caddy | Reverse proxy en VPS |
| Docker | Contenedores en servidor local |
| n8n | Automatización y webhooks |
| PostgreSQL | Base de datos |

## Autor

Daniel Acevedo — [portfolio.endanus.online](https://portfolio.endanus.online)
