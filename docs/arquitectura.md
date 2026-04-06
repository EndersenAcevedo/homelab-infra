# Arquitectura del sistema

## Diagrama general
Internet
│
▼
Cloudflare (DNS + SSL + Proxy)
│
├──► VPS Vultr (140.82.26.227)
│         │
│         ├── Caddy (reverse proxy)
│         │     ├── portfolio.endanus.online → /var/www/portfolio
│         │     ├── n8n.endanus.online → tunnel:8443
│         │     ├── workschedule.endanus.online → :8081
│         │     └── pgadmin.endanus.online → tunnel:8444
│         │
│         ├── Node.js app (workschedule :8081)
│         └── Reverse SSH Tunnel → servidor local
│
└──► Cloudflare Tunnel
│
▼
Servidor local (192.168.1.8)
├── Nginx (:80) → portfolio
├── Docker: n8n (:5678)
├── Docker: PostgreSQL (:5432)
└── Cloudflared (systemd)
## VPS Vultr
- OS: Ubuntu 22.04
- RAM: 951MB / Disco: 23GB
- Web: Caddy con configs modulares en /etc/caddy/sites/
- Servicios: workschedule (Node.js), reverse SSH tunnel

## Servidor local
- OS: Ubuntu 22.04
- RAM: 3.8GB / Disco: 25GB / Cores: 2
- Docker: n8n + PostgreSQL
- Nginx para portfolio estático
- Cloudflared como servicio systemd

## Red y seguridad
- Sin IP pública en servidor local
- Todo el tráfico externo pasa por Cloudflare
- SSH protegido con Zero Trust + One-time PIN
- SSL Flexible en Cloudflare
