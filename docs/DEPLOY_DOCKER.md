# Vigi Família em um container (VPS + DuckDNS)

Pensado para uma VPS que **já roda outros projetos** e para ser **temporário**.
O Vigi sobe em dois containers próprios (`vigi-familia-painel` e
`vigi-familia-https`), com rede e volume próprios:

- **Não usa as portas 80, 443 nem 8088**, e não toca no proxy existente.
- O HTTPS é do próprio Vigi, na porta **8443**, com certificado do Let's
  Encrypt emitido pelo desafio DNS do DuckDNS. Por isso não precisa das portas
  80/443.
- O endereço final é `https://seu-nome.duckdns.org:8443`.

## 1. DuckDNS

1. Em <https://www.duckdns.org>, crie um subdomínio apontando para o IP da VPS.
2. Anote o **token** (aparece no topo da página).

## 2. Subir

```bash
git clone https://github.com/geffinh0/vigi.git && cd vigi/deploy/familia
git checkout ccr-a75af69d-fl1bzx     # ou main, depois do merge
cp .env.example .env && nano .env    # domínio e token do DuckDNS

docker compose up -d --build
docker compose logs -f https         # espere "certificate obtained successfully"
```

O primeiro build leva alguns minutos (baixa o Flutter, ~2 GB de imagem). Se a
VPS tiver firewall (`ufw status` ou o firewall do painel do provedor), libere a
porta **8443/tcp**.

Teste: `curl -I https://seu-nome.duckdns.org:8443`. O painel responde 200.

## 3. Liberar o endereço no Supabase

Supabase → **Authentication → URL Configuration**:

- **Site URL**: `https://seu-nome.duckdns.org:8443`
- **Redirect URLs**: `https://seu-nome.duckdns.org:8443/**`

Sem isso, o link do e-mail de confirmação de cadastro leva a um endereço errado.

## 4. Atualizar

```bash
git pull && docker compose up -d --build
```

Se o painel mostrar a versão antiga, recarregue com Ctrl+Shift+R.

## 5. Remover tudo (quando acabar a apresentação)

```bash
cd vigi/deploy/familia
docker compose down --rmi all --volumes   # containers, imagens, rede e certificado
cd ../../.. && rm -rf vigi                # a pasta do clone
```

Depois, no Supabase, volte o Site URL ao valor anterior. O token do DuckDNS
pode ser regenerado no site se você quiser invalidar o que ficou no `.env`.
O cache de build do Docker é compartilhado com seus outros projetos; só rode
`docker builder prune` se tiver certeza.
