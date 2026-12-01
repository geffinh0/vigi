# Vigi Família em um container (VPS + DuckDNS)

O painel é um site estático. O container compila com o Flutter e serve com
nginx, **isolado do resto da VPS**: projeto, container (`vigi-familia`) e rede
próprios, com a porta aberta só em `127.0.0.1`. Nada que já roda lá é tocado.

## 1. Subir

```bash
git clone https://github.com/geffinh0/vigi.git && cd vigi
git checkout ccr-a75af69d-fl1bzx     # ou main, depois do merge

# Porta 8088 já usada? Escolha outra:  export VIGI_FAMILIA_PORT=9090
docker compose -f deploy/familia/docker-compose.yml up -d --build
curl http://127.0.0.1:${VIGI_FAMILIA_PORT:-8088}/healthz      # → ok
```

O primeiro build leva alguns minutos (baixa o Flutter, ~2 GB de imagem; precisa
de uns 3 GB livres durante a compilação). Para atualizar, é só `git pull` e
repetir o `up -d --build`. Para tirar do ar: `docker compose -f
deploy/familia/docker-compose.yml down`.

## 2. DuckDNS e HTTPS

1. Em <https://www.duckdns.org>, crie o subdomínio e aponte para o IP da VPS.
2. Abra as portas 80 e 443 no firewall da VPS, se ainda não estiverem abertas.
3. Coloque um proxy com HTTPS na frente do container, **o que a VPS já usa**:
   - Caddy: `deploy/familia/Caddyfile.exemplo`
   - nginx no host: `deploy/familia/nginx-proxy.exemplo.conf` + `certbot`
   - Traefik / Nginx Proxy Manager: aponte o domínio para `127.0.0.1:8088`
     (ou para o container `vigi-familia`, porta 80, se estiver na mesma rede).

HTTPS não é opcional: o navegador só instala o PWA, registra o service worker e
mostra notificações em endereço seguro.

## 3. Liberar o endereço no Supabase

Supabase → **Authentication → URL Configuration**:

- **Site URL**: `https://seu-nome.duckdns.org`
- **Redirect URLs**: `https://seu-nome.duckdns.org/**`

Sem isso, o link do e-mail de confirmação de cadastro leva a um endereço errado.

## 4. Conferir

Abra o endereço, crie uma conta, vincule pelo código do app e confira o painel.
Se o painel mostrar a versão antiga depois de atualizar, recarregue com
Ctrl+Shift+R (o service worker guarda a versão anterior até a próxima visita).
