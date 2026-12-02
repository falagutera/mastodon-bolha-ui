# Bolha UI para o Mastodon

Um tema acolhedor para a interface web do Mastodon 5, feito para o [bolha.us](https://bolha.us) e as
outras comunidades da [bolha.io](https://bolha.io). Um tema, oito cores: cada uma tinge a página em
volta das colunas, a página atual vira uma bolha cheia e os textos e títulos usam Ubuntu.

Funciona na **coluna única**, na **interface avançada** (várias colunas) e no celular, no **claro,
escuro e alto contraste**, seguindo as preferências de aparência de cada pessoa.

[English](README.md) · Site: [ui.bolha.us](https://ui.bolha.us)

![Bolha UI, amarelo, escuro, coluna única](screenshots/home-dark.png)

| Claro | No celular |
|---|---|
| ![Bolha UI, amarelo, claro](screenshots/home-light.png) | ![Bolha UI no celular: amarelo claro e lagoa escuro](screenshots/phone.png) |

![As oito cores, no claro e no escuro](screenshots/colours.png)

| Interface avançada, claro | Interface avançada, escuro |
|---|---|
| ![Interface avançada, claro](screenshots/advanced-light.png) | ![Interface avançada, escuro](screenshots/advanced-dark.png) |

<sub>Prints de um servidor de teste com o fork do Mastodon do bolha.us, com pessoas e posts inventados.
A hora exata, os ícones coloridos de visibilidade e o cartão da barra lateral são do fork, não do
tema.</sub>

## O que vem

- **Oito cores** num tema só: amarelo (o padrão), laranja, vermelho, cereja, roxo, lagoa, verde e
  grafite, escolhidas em *Preferências › Aparência*.
- **Duas variantes**: *Bolha UI*, com o espaçamento do Mastodon 5, e *Bolha UI Expandido*, o mesmo tema
  com 10px entre as colunas da interface avançada (o Mastodon 5 usa 4px; o 4.x usava 10px).
- **Claro, escuro e alto contraste** em cada cor, conforme a preferência da pessoa (ou o sistema). A
  esteira confere o contraste da paleta (WCAG AA, 4,5:1).
- **Ubuntu e Ubuntu Mono** embutidas no tema. Quem liga *Usar a fonte padrão do sistema* continua com
  a fonte do sistema.
- **Pequeno e fácil de manter**: um bloco de variáveis por cor e poucas regras sobre o tema padrão.
- Para o **Mastodon 5** (desenvolvido na 5.0.0-rc.3). O Mastodon 4.6 e o 4.7 ficam na
  [Bolha UI 1.2](https://gitlab.gutocarvalho.net/open/bolha/mastodon-bolha-ui/-/tree/v1.2.0).

## Instalação

### 1. Como tema no servidor (recomendado)

Precisa de acesso ao código do Mastodon no servidor (instalação
[a partir do código](https://docs.joinmastodon.org/admin/install/), em geral `/home/mastodon/live`).

```sh
# como o usuário mastodon
cd ~
curl -fsSL "https://gitlab.gutocarvalho.net/open/bolha/mastodon-bolha-ui/-/jobs/artifacts/v2.1.0/raw/mastodon-bolha-ui.tar.gz?job=release" | tar -xz
./mastodon-bolha-ui-2.1.0-*/install.sh ~/live

cd ~/live
RAILS_ENV=production bundle exec rails assets:precompile
exit

# como root
systemctl restart mastodon-web mastodon-sidekiq mastodon-streaming
```

O `install.sh` copia o tema, as fontes e os nomes para dentro do Mastodon e acrescenta duas entradas (`bolha-ui` e
`bolha-ui-expanded`) no `config/themes.yml`; não mexe em mais nada, e para sem mudar nada se não for o Mastodon 5. Use
`--dry-run` para ver o que ele faria e `--uninstall` para remover.

Depois, cada pessoa escolhe *Bolha UI*, e então uma cor, em *Preferências › Aparência*. Para virar o
padrão do site: *Administração › Configurações do servidor › Aparência › Tema padrão*.

### 2. Com Docker

As imagens oficiais já vêm com os assets compilados, então o tema pede uma imagem própria, feita a
partir do código do Mastodon com o tema dentro:

```sh
git clone https://github.com/mastodon/mastodon.git && cd mastodon
git checkout v5.0.0                      # a versão que você usa
curl -fsSL "https://gitlab.gutocarvalho.net/open/bolha/mastodon-bolha-ui/-/jobs/artifacts/v2.1.0/raw/mastodon-bolha-ui.tar.gz?job=release" | tar -xz -C ..
../mastodon-bolha-ui-2.1.0-*/install.sh .
docker build -t meu-registry/mastodon:v5.0.0-bolha-ui .
```

Use essa imagem no `web` e nos `sidekiq` (o `streaming` não muda).

### 3. Como CSS personalizado (sem acesso ao servidor)

Cole o [`dist/bolha-ui.css`](dist/bolha-ui.css) (ou o [`dist/bolha-ui-expanded.css`](dist/bolha-ui-expanded.css),
para colunas mais espaçadas) em *Administração › Configurações do servidor ›
Aparência › CSS personalizado*. Ele tem as oito cores; aparece o amarelo, a menos que a página já esteja
numa cor de mesmo nome. Vale para
todo mundo, por cima do tema de cada um. O mesmo arquivo serve como estilo pessoal com a extensão
[Stylus](https://github.com/openstyles/stylus). Nesse modo não há fontes embutidas: a Ubuntu aparece
onde estiver instalada, a fonte do sistema nos outros casos.

## Vindo da 1.x

Rode o `install.sh` da 2.x no Mastodon 5: ele remove os arquivos e as duas entradas da 1.x no
`themes.yml`. A *Bolha UI GCN* deixou de existir e virou a cor vermelha, com os mesmos vermelhos. Para
mover as contas que usavam os temas antigos, há um script no repositório:

```sh
# na pasta do Mastodon, depois da atualização
RAILS_ENV=production bundle exec rails runner /caminho/scripts/migrate-1.x.rb            # só conta
APPLY=1 RAILS_ENV=production bundle exec rails runner /caminho/scripts/migrate-1.x.rb    # muda as contas
```

Ele também move contas do Tangerine UI para a cor mais próxima, para servidores que vão trocá-lo, e não
mexe em quem usa outro tema. Não vem no pacote da release: pegue no repositório.

## Versões

As versões têm a forma `X.Y.Z-BUILD`: `X.Y.Z` vem do arquivo `VERSION` (SemVer) e `BUILD` é o número
da pipeline do GitLab que gerou a release. Cada tag `vX.Y.Z` publica um pacote com essa versão
embutida, que é o que os comandos acima baixam; uma cópia do `main` mostra `X.Y.Z-dev`. O tema
mostra a versão em tudo que tiver a classe `bolha-ui-version` (no bolha.us, no rodapé da barra
lateral). O que mudou em cada versão está no [CHANGELOG.md](CHANGELOG.md).

## Mais

Arquitetura, testes, segurança e licenças estão no [README em inglês](README.md). Licença AGPL-3.0;
fontes Ubuntu sob a Ubuntu Font Licence 1.0. Problemas de segurança: contato@gutocarvalho.net.
