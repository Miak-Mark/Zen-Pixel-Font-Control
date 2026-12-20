# 👾 Zen Pixel Font Control

**Controle Granular da Tipografia do Zen Browser**

*Faça a interface se adaptar à sua fonte — e não o contrário.*

![Versão | 1.0.0](https://img.shields.io/badge/Vers%C3%A3o-1.0.0-8b92c8) ![Status | Validado Localmente](https://img.shields.io/badge/Status-Validado%20Localmente-4c9a83) ![Alvo | Linux](https://img.shields.io/badge/Alvo-Linux-4c9a83) ![Windows | Beta](https://img.shields.io/badge/Windows-Beta-8b92c8)

[English](README.md) · **Português (Brasil)**

---

> **Totalmente Independente.** Não precisa do Customize Font Size, de outros Zen Mods ou da fonte Pixel Code. Se o mod original estiver instalado, desative-o ou remova-o apenas para evitar conflitos de CSS. Se não estiver instalado, ignore essa etapa.
>
> **Versão 1.0.0 Validada Localmente:** instalação, controles de tamanho e redução das fontes confirmados por um usuário no Debian 13 / KDE Plasma. Projeto não oficial, ainda não publicado no catálogo. A compatibilidade com outros ambientes permanece não verificada.

## Instalador para Windows 10/11 (beta)

[Baixe o ZIP para Windows](Zen-Pixel-Font-Control-Windows-beta.zip) e extraia todo o conteúdo. No Zen, abra **about:support**, localize **Pasta do perfil** e copie o caminho da pasta que contém **prefs.js**. Feche o Zen por completo e dê dois cliques em **Setup-Windows.cmd**. Escolha **Instalar**, **Alternativa CSS** (sem os controles de Zen Mods) ou **Desinstalar**, cole o caminho e confira a operação antes de confirmar. Se necessário, ative **toolkit.legacyUserProfileCustomizations.stylesheets** em **about:config** para carregar as personalizações CSS.

O instalador não precisa de administrador, Python nem internet. Antes de editar, cria uma pasta **zpf-backup-…** dentro do perfil selecionado. O atalho abre o PowerShell com `-ExecutionPolicy Bypass` só para aquela execução, então a política padrão de scripts do Windows não o bloqueia e a configuração do sistema continua igual. O ciclo do script foi testado em um perfil descartável com PowerShell 7 no Linux; ainda não foram validados no Windows nativo o atalho, o Windows PowerShell 5.1 e a aparência no navegador.

Como **alternativa manual no Windows**, ative a preferência de CSS acima, feche o Zen e faça uma cópia dos arquivos CSS existentes. Acrescente o conteúdo de `fallback-chrome.css` a `<perfil>/chrome/userChrome.css` e o de `internal-pages.css` a `<perfil>/chrome/userContent.css`, criando os arquivos que faltarem. Não sobrescreva suas regras nem use essa alternativa junto com a instalação pelo painel. Esse modo não adiciona os controles ao Zen Mods.

## 🖼️ Demonstração

![Zen Pixel Font Control v1.0.0 — configurações de tamanho das fontes no Zen Mods](assets/zen-mod-demo.png)

*Janela real de configuração no Debian 13 / KDE Plasma, recortada para mostrar apenas o mod. A interface utiliza a fonte Pixel Code (opcional).*

---

## 📖 Visão Geral

O Zen Pixel Font Control permite ajustar o tamanho das fontes da interface sem interferir na tipografia dos sites. É especialmente útil para fontes pixeladas e monoespaçadas, cujas proporções visuais diferem de fontes convencionais.

O pacote combina um mod local com um CSS separado para páginas internas. Também oferece um modo alternativo que utiliza diretamente os arquivos CSS do perfil, sem o carregador de Zen Mods.

| Área | Padrão | Ajuste |
| --- | ---: | --- |
| Abas | 11 px | Mod |
| Espaços de Trabalho | 11 px | Mod |
| Pesquisa na Página | 11 px | Mod |
| Rodapé dos Espaços | 11 px | Mod |
| Menus e Painéis | 11 px | Mod |
| Barra de Endereços | 11 px | Mod |
| Texto das Páginas Internas | 11 px | CSS Separado |
| Títulos das Páginas Internas | 15 px | CSS Separado |

**Tamanhos Disponíveis no Mod:** 8, 9, 10, 11, 12, 13, 14 e 16 px.

## Requisitos

- Zen Browser em Linux (ambiente pretendido: Debian 13 / KDE).
- Python 3 para executar o instalador, sem bibliotecas Python adicionais.
- Acesso à pasta do perfil com seu usuário normal.

Não inclui fontes nem executáveis do navegador. Não usa rede durante a instalação, `sudo`, pacotes APT ou alterações no KDE. O instalador utiliza `/proc` e APIs POSIX; outras plataformas não foram validadas.

---

## Instalação Recomendada — Mod Local + CSS para Páginas Internas

1. **Somente se o Customize Font Size estiver instalado:** desative-o ou remova-o no Zen Mods para evitar conflitos. Caso contrário, ignore esta etapa. O instalador não depende dele e recusa a instalação se detectar o original ativo. Os valores antigos `cfs.*` não são modificados pelo instalador.
2. Abra `about:config`, pesquise `toolkit.legacyUserProfileCustomizations.stylesheets`, anote seu valor original e, se for `false`, altere para `true`. Necessário para o CSS das páginas internas. Não altere DPI, zoom ou as fontes dos sites.
3. Abra `about:support`. Em Informações básicas do aplicativo, clique em **Abrir pasta** ao lado de **Pasta do perfil**. Copie o caminho absoluto da pasta que contém `prefs.js`. Isso evita escolher o perfil errado (inclusive Flatpak).
4. Extraia o ZIP do pacote ou do repositório. Abra um terminal na pasta extraída onde está `manage.py`. Feche todas as janelas do Zen, inclusive outras instâncias. Se estiver lendo estas instruções no Zen, abra este README no Okular antes de fechar.
5. Defina o caminho do perfil, substituindo apenas o texto de exemplo (mantenha as aspas):

   ```bash
   PERFIL='/caminho/real/do/perfil'
   ```

6. Simule, sem gravar nada:

   ```bash
   python3 manage.py install "$PERFIL"
   ```

7. Se o caminho e o modo estiverem corretos, execute:

   ```bash
   python3 manage.py install "$PERFIL" --apply
   ```

   O script gera uma pasta de backup `zpf-backup-*` no perfil. Preserva os outros mods e o conteúdo CSS existente; acrescenta um bloco marcado ao `userContent.css`. Não modifica `prefs.js` diretamente. A escrita é atômica por arquivo, não uma transação global: se ocorrer erro, não prossiga sem verificar o backup.
8. Reabra o Zen. Em Zen Mods, encontre **Zen Pixel Font Control**. Desative e reative o novo mod uma vez para forçar a reconstrução do `zen-themes.css` (o Zen nem sempre regenera esse arquivo apenas ao reiniciar). Não edite o CSS gerado manualmente. Se o mod estiver ausente, use o modo alternativo abaixo.
9. No novo mod, selecione os tamanhos nos menus suspensos (8–16 px). Valores iniciais: 11 px em seis grupos. Opções: 8, 9, 10, 11, 12, 13, 14 e 16 px. Se o painel não permitir alteração, use `about:config` e procure `mod.zenpixel.size.`: altere somente as preferências existentes como texto, por exemplo `10px` (escolha um dos valores oferecidos). Reabra ou desative/reative o mod se necessário. Não crie as propriedades caso o mod nem tenha carregado; use o modo alternativo.

## O que É Controlado

- `tabs`, `workspace`, `find`, `footer`, `menus`, `address`: controles separados no mod, 11 px inicialmente. O código usa consultas `-moz-pref` e uma alternativa baseada no atributo DOM de preferências do Zen. Há valores CSS de reserva, inclusive sem o sistema de preferências.
- `userContent.css`: apenas `about:preferences`, `about:config` e `about:addons`. 11 px para texto, 15 px para títulos. Ajuste as variáveis `--zpf-internal-size` e `--zpf-internal-heading` no bloco instalado em `<perfil>/chrome/userContent.css` (ou no arquivo `internal-pages.css` antes de instalar). Exemplo: 10px e 14px. A reinstalação substitui o bloco gerenciado; guarde seus valores personalizados. Reabra a página ou reinicie o Zen. O mod não transfere as preferências da janela principal a esses documentos; portanto, esse ajuste é manual.
- O tamanho proporcional definido para sites permanece intocado, seja qual for seu valor. Não há regras para chatgpt.com ou outras páginas web. As fontes, os pesos, as cores e a suavização não são substituídos.
- Não altera dimensões físicas de ícones SVG, layout geral, DPI ou todos os documentos privilegiados. Alguns controles nativos/shadow DOM podem não seguir os seletores; depende da versão do Zen.

---

## Modo Alternativo (sem Depender do Sistema de Zen Mods)

Se o mod não aparecer ou não aplicar as regras mesmo após alterná-lo, use o mesmo pacote com o Zen fechado e o original ausente ou desativado:

```bash
python3 manage.py fallback "$PERFIL"
python3 manage.py fallback "$PERFIL" --apply
```

O modo alternativo desativa o nosso mod registrado, se existir, e coloca as regras diretamente no `userChrome.css` (sem depender das preferências do catálogo). As páginas internas continuam sob `userContent.css`. Para mudar os tamanhos neste modo, edite as seis variáveis `--zpf-*` no bloco marcado do `<perfil>/chrome/userChrome.css` e reinicie. O painel Zen Mods não controla esse modo. Não utilize ambos os modos simultaneamente. Se necessário, o método oficial de edição ao vivo (link em Fontes) permite inspecionar seletores; não é necessário habilitar depuração para a instalação.

## Desinstalação

No Zen, desative Zen Pixel Font Control se estiver registrado. Feche o navegador. Execute:

```bash
python3 manage.py uninstall "$PERFIL"
python3 manage.py uninstall "$PERFIL" --apply
```

Isso remove apenas a entrada local e os blocos delimitados do pacote, guarda os arquivos do mod em backup e preserva outros CSS/mods. Reabra o Zen. Se você o manteve instalado e desejar voltar a utilizá-lo, reative o Customize Font Size original. Se a preferência `toolkit.legacyUserProfileCustomizations.stylesheets` era `false` antes e nenhum outro CSS depende dela, restaure-a para `false`. Se a aparência antiga persistir, alterne um mod existente para regenerar o CSS, ou reinicie. Não apague a pasta chrome inteira. Em caso de erro de instalação, com Zen fechado restaure os arquivos afetados da pasta de backup indicada (não substitua dados posteriores sem conferir). O pacote não apaga preferências `mod.zenpixel.size.*` residuais; são inertes sem o CSS e podem ser removidas individualmente no about:config, se desejado.

---

## Origem e Diagnóstico

O original tem quatro seletores, três rótulos repetidos e usa `--cfs-icon-size-footer` no CSS para a preferência `cfs.font.size.footer` (a variável correspondente seria `--cfs-font-size-footer`). Não cobre as páginas internas. A implementação local usa nomes próprios, seletores mais específicos e preferências dropdown, evitando conflito com o original. Não foi possível reproduzir o motivo exato de os campos de texto do original não serem editáveis.

**Créditos:** joadr, autor do Customize Font Size. Desenvolvimento e documentação com auxílio do ChatGPT. Não há vínculo oficial com Zen Browser, Mozilla ou o autor original. Consulte `LICENSE.txt` para o aviso MIT do catálogo e o crédito original; o repositório individual inspecionado não apresentava licença separada. Os quatro seletores de origem foram conferidos na versão do catálogo oficial, distribuída sob MIT; o repositório individual não é utilizado como fonte separada de licença.

### Fontes Consultadas
- Original: https://github.com/joadr/zen-customize-fonts-size
- Código do Catálogo: https://github.com/zen-browser/theme-store/tree/main/themes/d23733fa-983e-4680-8869-bf5b292d4fe6
- Licença do Catálogo: https://github.com/zen-browser/theme-store/blob/main/LICENSE (MIT; aviso incluído)
- Preferências Oficiais: https://docs.zen-browser.app/themes-store/themes-marketplace-preferences
- Edição Local Oficial: https://docs.zen-browser.app/guides/live-editing
- Carregador: https://github.com/zen-browser/desktop/blob/dev/src/zen/mods/ZenMods.mjs
- Instalação de Mod Local: https://github.com/zen-browser/desktop/discussions/14169
- Tutorial Comunitário: https://www.reddit.com/r/zen_browser/comments/1m1noft/guide_create_a_local_mod_to_customize_your/
- Tipografia Firefox: https://source.firefox.dev/docs/browser/components/storybook/docs/README.typography.stories.html
- Personalização Firefox: https://support.mozilla.org/en-US/kb/firefox-advanced-customization-and-configuration

## Validação e Limites

### Testes de Desenvolvimento

Resultados registrados durante o desenvolvimento da v1.0.0:

| Verificação | Resultado Registrado |
| --- | --- |
| Sintaxe do Instalador Python | Aprovada |
| Preferências JSON | Seis controles, oito tamanhos cada; valores padrão válidos e regras CSS correspondentes |
| Estrutura do CSS | Regras e declarações verificadas com tinycss2 |
| Perfil Fictício, Usuário sem Privilégios Administrativos | Simulação, instalação, modo alternativo, reinstalação e desinstalação aprovados |
| Preservação das Configurações Existentes | Regras CSS e entradas de outros mods preservadas no teste |
| Criação de Backups | Backups criados nas quatro operações efetivas |

Esses são resultados de testes de desenvolvimento, não uma certificação independente de compatibilidade.

### Teste em Navegador Real

**Validação em Navegador Real — 13/12/2026 (data local):** um usuário no Debian 13 / KDE Plasma confirmou instalação, reconhecimento no Zen Mods, diminuição do texto das páginas internas e funcionamento dos ajustes de tamanho após testar e reiniciar o Zen. O resultado foi relatado pelo usuário e ilustrado pela captura recortada na seção Demonstração; a versão exata do navegador e medições individuais não foram registradas.

**Limites:** ainda não foram validados outros sistemas, versões do Zen, reprodução independente ou instalação exclusivamente pelo catálogo. O CSS separado de páginas internas continua exigindo instalação local. O modo alternativo reduz a dependência do carregador de mods.

---

*Fontes pequenas. Grandes possibilidades.* 👾
