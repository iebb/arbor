<div align="center">

# Arbor

**A experiência do Explorador de Arquivos do Windows, criada nativamente para o macOS.**

[English](../../README.md) · [简体中文](README.zh-Hans.md) · [繁體中文](README.zh-Hant.md) · [日本語](README.ja.md) · [한국어](README.ko.md) · [Español](README.es.md) · [Français](README.fr.md) · [Deutsch](README.de.md) · **Português (Brasil)** · [Italiano](README.it.md) · [Русский](README.ru.md) · [Nederlands](README.nl.md) · [Polski](README.pl.md) · [Türkçe](README.tr.md) · [Українська](README.uk.md) · [Tiếng Việt](README.vi.md) · [ไทย](README.th.md) · [Bahasa Indonesia](README.id.md) · [Svenska](README.sv.md) · [العربية](README.ar.md)

[![CI](https://github.com/iebb/arbor/actions/workflows/ci.yml/badge.svg?branch=master)](https://github.com/iebb/arbor/actions/workflows/ci.yml)
![macOS 14+](https://img.shields.io/badge/macOS-14%2B-000000?logo=apple&logoColor=white)
![Swift + AppKit](https://img.shields.io/badge/Swift-AppKit-F05138?logo=swift&logoColor=white)
![Languages: 20](https://img.shields.io/badge/languages-20-2EA44F)
![License: MIT](https://img.shields.io/badge/license-MIT-blue)
[![Website](https://img.shields.io/badge/website-arbor.ieb.app-ec4899)](https://arbor.ieb.app)

Recortar e colar de verdade (`⌘X` / `⌘V`) · `Enter` para abrir · `F2` para renomear · Barra de endereços com digitação direta · Gerenciador 7z/ZIP/TAR integrado · Modo de painel duplo · Lixeira e etiquetas do Finder · 20 idiomas · Velocidade nativa do AppKit

<br/>

**[Baixar a versão mais recente](https://github.com/iebb/arbor/releases/latest)** · **[Site](https://arbor.ieb.app)** · **[Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795)** · **[Beta pública no TestFlight](https://testflight.apple.com/join/hhZMEqaN)**

```bash
brew install --cask iebb/tap/arbor
```

<br/>

![Modo de exibição Detalhes do Arbor com o painel de detalhes](../screenshots/details-en.png)

</div>

---

## Por que o Arbor?

Trocar o Windows pelo macOS costuma significar reaprender décadas de memória muscular no gerenciamento de arquivos. O **Arbor** traz para o Mac todo o fluxo de trabalho do Explorador de Arquivos do Windows 11 — escrito do zero em **Swift e AppKit** (sem Electron, sem web views) para continuar rápido, leve e nativo, com abas do macOS, Visualização Rápida, arrastar e soltar com o Finder e Modo Escuro.

- **A memória muscular de sempre:** `⌘X` / `⌘V` recorta e move arquivos de verdade (itens recortados ficam esmaecidos e `Esc` cancela), `Enter` abre, `F2` renomeia (selecionando apenas o nome, sem a extensão) e `Backspace` volta.
- **O layout completo do Explorador:** árvore de pastas à esquerda, barra de endereços clicável com digitação direta de caminhos e de `cmd`/`zsh`, barra de menus opcional dentro da janela, modo de painel duplo (`⌥⌘2`), 8 layouts de ícones, lista, detalhes e conteúdo, grupos recolhíveis, painéis de visualização e de detalhes, e barra de status.
- **Arquivos compactados e ferramentas avançadas integrados:** compacte e extraia `.7z`, `.zip`, `.tar.gz`, `.tar.bz2`, `.tar.xz` e `.tar` com uma caixa de diálogo **Adicionar ao Arquivo** no estilo do 7-Zip, clique duas vezes em um arquivo compactado para navegar por ele como uma pasta, use o menu dinâmico **Novo ▸** e as **Propriedades** com várias abas (nome de arquivo editável, EXIF, somas de verificação SHA-256/MD5, permissões POSIX).
- **20 idiomas:** English, 简体中文, 繁體中文, 日本語, 한국어, Español, Français, Deutsch, Português (Brasil), Italiano, Русский, Nederlands, Polski, Türkçe, Українська, Tiếng Việt, ไทย, Bahasa Indonesia, Svenska e العربية — selecionáveis nos ajustes, com a terminologia autêntica do Explorador de Arquivos do Windows 11.

---

## Capturas de tela

| Ícones grandes e painel de detalhes (Modo Escuro) | Opções de Pasta (ajustes) |
| :---: | :---: |
| ![Fotos no Arbor em Modo Escuro](../screenshots/photos-dark-en.png) | ![Opções de Pasta do Arbor](../screenshots/settings-en.png) |

| Grupos recolhíveis | Caixa de diálogo Propriedades |
| :---: | :---: |
| ![Grupos recolhíveis do Arbor](../screenshots/grouped-en.png) | ![Propriedades do Arbor](../screenshots/properties-en.png) |

<div align="center">

![Modo de exibição Este Mac do Arbor](../screenshots/thismac-en.png)

</div>

<details>
<summary><strong>简体中文界面截图 / Capturas de tela em chinês simplificado</strong></summary>

<br/>

| 详细信息与详细信息窗格 | 深色模式大图标 |
| :---: | :---: |
| ![Arbor 中文详细信息](../screenshots/details-zh.png) | ![Arbor 中文深色模式](../screenshots/photos-dark-zh.png) |

| 文件夹选项 | 文件属性 |
| :---: | :---: |
| ![Arbor 文件夹选项](../screenshots/settings-zh.png) | ![Arbor 属性](../screenshots/properties-zh.png) |

</details>

---

## Recursos

### Janela e navegação
- **Abas nativas do macOS e modo de painel duplo** — `⌘T`, o botão `+` da barra de abas, `⇧⌘T` Reabrir Aba Fechada, Duplicar Aba, Fechar Outras Abas, ou **clique do meio** em qualquer pasta; desative as abas nos ajustes se preferir janelas com uma única pasta. Divida qualquer janela lado a lado com `⌥⌘2` (`F6` alterna o foco) ou ative a clássica **barra de menus dentro da janela**, abaixo da barra de título.
- **Barra de endereços com trilha de navegação e digitação direta** — Botões Voltar, Avançar, Acima e Atualizar; segmentos de caminho clicáveis com menus suspensos de subpastas; menu de excedentes `«` automático; clique com o botão direito em Voltar/Avançar para ver o histórico. Clique em um espaço vazio (ou pressione `⌘L` / `⌥D` / `F4`) para digitar caminhos com preenchimento automático de pastas (`~`, caminhos relativos, caminhos entre aspas, `This Mac`, `Trash`, `\\server\share`, `smb://…`) ou execute `cmd` / `zsh` para abrir o Terminal na pasta atual.
- **Pesquisa e filtros com o Spotlight** — Pesquisa na pasta atual e nas subpastas enquanto você digita usando o Spotlight (`MDQuery`), com recurso automático ao sistema de arquivos para volumes não indexados, itens ocultos e arquivos ZIP. Aceita curingas (`*.pdf`, `IMG_????.jpg`) e sintaxe de filtros (`kind:image`, `ext:pdf`, `tag:Red`, `size:>10MB`, `modified:week`).
- **Painel de navegação e Lixeira** — Início, iCloud Drive, pastas fixadas no Acesso rápido, pastas frequentes, Este Mac › unidades › pastas, e **Lixeira** (navegue pelos itens excluídos, use **Colocar de volta** para devolvê-los à pasta original, arraste e solte na Lixeira e **Esvaziar Lixeira…**).
- **Barra de comandos e barra de status** — `Novo ▾` · Recortar · Copiar · Colar · Renomear · Compartilhar · Excluir · `Classificar ▾` · `Exibir ▾` · `⋯` · Visualizar · Detalhes, além da contagem de itens em tempo real, da quantidade e tamanho da seleção e de botões rápidos para Detalhes / Ícones grandes.

### Modos de exibição e painéis
- **Os 8 layouts do Explorador** (`⌃⇧1`…`8`, zoom suave com `⌘+` / `⌘−`) — Ícones extra grandes, grandes, médios e pequenos, Lista, **Detalhes**, Lado a lado e **Conteúdo**. Cada pasta lembra seu próprio layout, ordem de classificação e agrupamento.
- **Modo Detalhes e espaço vazio como no Windows** — Nome (com os **pontos coloridos das etiquetas do Finder**), Data de modificação, Tipo, Tamanho (em KB, como no Explorador), Etiquetas, Data de criação e Pasta (nos resultados da pesquisa). Classificação natural (`file2` antes de `file10`), pastas primeiro, mostrar/ocultar colunas, reordená-las arrastando e *Ajustar Todas as Colunas*. Clicar, clicar com o botão direito ou arrastar uma seleção depois da última coluna age como o espaço vazio da pasta, exatamente como no Explorador do Windows.
- **Grupos recolhíveis** — Agrupe por Nome, Data de modificação (*Hoje*, *Ontem*, *Semana passada*…), Tipo ou Tamanho (*Minúsculo*, *Pequeno*, *Médio*…). Clique no cabeçalho de um grupo para recolhê-lo ou expandi-lo, ou clique com o botão direito para recolher/expandir todos.
- **Painel de visualização (`⌥P`) e painel de detalhes (`⌥⇧P`)** — Painel de visualização com a Visualização Rápida, ou painel de detalhes no estilo do Windows 11 com miniaturas grandes, tipo de arquivo, tamanho exato em bytes, tamanho da pasta e contagem de itens em tempo real, etiquetas do Finder, dimensões de imagens e vídeos, duração de áudio e vídeo, número de páginas de PDFs, datas e local.
- **Este Mac** — Visão geral rápida das pastas do usuário, das unidades montadas com barras de capacidade arredondadas, dos locais de rede mapeados e dos favoritos.

### Operações com arquivos e arquivos compactados
- **Recortar, copiar e colar de verdade** — Funciona com o Finder pela área de transferência do sistema; itens recortados ficam esmaecidos até serem colados (pressione `Esc` para cancelar). Suporta **Colar atalho (alias)** e a nomenclatura `name - Copy.ext` ao colar no mesmo lugar.
- **Tratamento inteligente de conflitos e mesclagem de pastas** — Substituir, Ignorar ou Manter Ambos, com *Fazer isso para todos os itens atuais*. Pastas existentes podem ser mescladas (a pergunta é feita uma vez no nível superior; subpastas são mescladas sem perguntar e só há confirmação para arquivos em conflito).
- **Arrastar e soltar** — No mesmo volume move, entre volumes diferentes copia; mantenha `⌥` pressionada para copiar ou `⌘` para mover. Funciona dentro do Arbor, entre abas e painéis, sobre a Lixeira na barra lateral e com o Finder.
- **Serviços dos apps instalados** — O menu de clique direito tem um submenu **Serviços ▸** com os serviços de arquivo e as Ações Rápidas do Automator que os apps instalados e seus próprios fluxos de trabalho oferecem para a seleção (ferramentas de comparação, terminais, compactadores…), incluindo os que a Apple limita ao Finder, já que o Arbor ocupa o lugar do Finder. Serviços desativados em Ajustes do Sistema › Teclado › Atalhos de Teclado › Serviços ficam ocultos, e os recém-instalados aparecem em até 30 segundos. Extensões do Finder (como os menus do Dropbox ou do OneDrive) só funcionam dentro do Finder e, por isso, não podem aparecer. Escolha o layout do menu em Opções de Pasta › Visualizar: menu completo com os serviços agrupados (padrão), menu completo com os serviços listados um a um, ou o menu curto do Windows 11 com **Mostrar mais opções**. Clicar com o botão direito segurando `⌥` ou pressionar `⇧F10` sempre abre o menu completo.
- **Renomeação direta e em lote** — `F2` ou um segundo clique lento seleciona apenas o nome, sem a extensão. Selecione vários itens e renomeie um deles para gerar `Holiday (1).jpg`, `Holiday (2).jpg`… Avisa antes de alterar uma extensão visível.
- **Menu `Novo ▸` inteligente** — Modelos de Texto, Markdown, Texto Formatado, Script de Shell e Arquivo ZIP sempre disponíveis, além de modelos do Word, Excel, PowerPoint, LibreOffice e WPS detectados automaticamente e exibidos só quando instalados, e modelos personalizados em `~/Library/Application Support/Arbor/Templates/`.
- **Gerenciador de arquivos 7z, ZIP e TAR integrado** — Clique duas vezes em arquivos `.zip`, `.7z`, `.tar.gz`, `.tar.bz2`, `.tar.xz` ou `.tar` para navegar por eles como pastas, com Visualização Rápida pela barra de espaço e extração de itens individuais. Compacte com formatos rápidos ou com a caixa de diálogo **Adicionar ao Arquivo…** no estilo do 7-Zip (nível de compressão, LZMA2/PPMd, arquivos sólidos, divisão em volumes, exclusão de metadados e proteção por senha — AES-256 quando o 7-Zip está instalado).
- **Abrir com para arquivos e pastas** — Clique com o botão direito em qualquer arquivo, pasta, combinação dos dois ou no espaço vazio de uma pasta para ver **Abrir com ▸**. A lista mostra os apps que informam ao macOS que podem abrir todos os itens selecionados, com o padrão do macOS primeiro no caso de arquivos. **Escolher outro aplicativo…** abre um seletor com todos os apps instalados em Fixados, Sugeridos e Outros apps, com pesquisa. O app que você abrir por ele fica fixado no topo de Abrir com para aquele tipo de arquivo (pastas têm sua própria lista) até você desafixá-lo, e qualquer app pode ser ocultado da lista. Para arquivos de um mesmo tipo, o seletor também pode tornar um app o padrão do macOS (**Sempre usar este app para abrir arquivos .ext**) e desfazer isso com **Remover padrão**, voltando ao app que o macOS usava antes de o Arbor alterá-lo. Propriedades mostra **Abre com … Alterar…**, que abre o mesmo seletor. O Arbor não tem conhecimento embutido de nenhum app, então um editor ou IDE recém-instalado aparece assim que o macOS o reconhece.
- **Etiquetas do Finder e Propriedades com várias abas** — Atribua etiquetas coloridas do macOS (`Red`…`Gray` ou etiquetas personalizadas) pelo menu de clique direito **Etiquetas ▸**, veja os pontos coloridos em todos os layouts e filtre com `tag:` na pesquisa. **Propriedades** (`⌥Return` / `⌘I`) oferece um campo de nome de arquivo editável em toda a largura, as abas **Geral**, **Detalhes** (EXIF e somas de verificação SHA-256/MD5 sob demanda) e **Permissões** POSIX em tempo real.
- **Exclusão segura, Lixeira e Desfazer/Refazer completos** — `Delete` / `⌘⌫` move para a Lixeira; `⇧Delete` / `⌥⌘⌫` exclui permanentemente após confirmação; `⇧⌘⌫` esvazia a Lixeira. `⌘Z` / `⇧⌘Z` em todo o app desfaz e refaz cópias, movimentações, renomeações, exclusões, novas pastas/arquivos e compactações.

### Rede, tecla de atalho e Opções de Pasta
- **Compartilhamentos de rede** — Conectar ao Servidor (`⌘K`) e Mapear unidade de rede para SMB, NFS, WebDAV e FTP (`\\server\share` ou `smb://server/share`), com reconexão opcional ao iniciar.
- **Abra de qualquer lugar** — Tecla de atalho global opcional (por exemplo, `⌥⌘E`, como `Win+E`) e *Abrir o Arbor ao iniciar sessão*.
- **Opções de Pasta (`⌘,`)** — A caixa de diálogo de 3 abas do Explorador (*Geral*, *Exibir*, *Pesquisar*) com OK / Cancelar / Aplicar e Restaurar Padrões: local de abertura, abrir com um clique (com sublinhado ao apontar), caixas de seleção de item, modo de exibição compacto, ocultar as extensões dos tipos de arquivo conhecidos, arquivos ocultos e arquivos protegidos do sistema operacional, restaurar as janelas anteriores ao iniciar, comportamento da tecla Backspace, digitar para pesquisar e muito mais.
- **Botões de janela no estilo do Windows (opcional)** — Em Opções de Pasta › Exibir, é possível trocar os botões de semáforo pelos botões Minimizar, Maximizar / Restaurar Tamanho e Fechar do Windows 11, à direita da barra de título, com o Fechar vermelho ao passar o ponteiro. Desativado por padrão.
- **Boas-vindas na primeira abertura** — Uma única página para escolher botões de janela no estilo Mac ou Windows, o menu de clique direito completo ou curto e se as extensões de arquivo aparecem, além de **Usar o Arbor em vez do Finder** e **Abrir o Arbor ao iniciar sessão**. Para vê-la de novo: Ajuda › **Mostrar Boas-vindas Novamente**.
- **Use o Arbor no lugar do Finder** — Opções de Pasta › Geral › **Tornar o Arbor padrão** envia ao Arbor os comandos **Mostrar no Finder** e similares de outros apps (de editores, dos downloads dos navegadores etc.) e pede ao macOS que também abra pastas com o Arbor. As versões recentes do macOS mantêm o Finder para pastas abertas pela Mesa, pelo Dock e por alguns apps, e a caixa de diálogo mostra o que entrou em vigor. **Restaurar Finder** desfaz a alteração. (Não disponível na edição da App Store.)

---

## Atalhos de teclado

Os atalhos do Explorador funcionam junto com os atalhos padrão do Mac (em um teclado de Mac, Alt é `⌥`):

| Ação | Explorador | Mac |
| --- | --- | --- |
| Abrir o item selecionado | `Enter` | `⌘↓` |
| Abrir pasta em nova aba | Clique do meio | |
| Abrir pasta no primeiro app fixado (Abrir com) | | Clique duplo com `⌥` |
| Voltar / Avançar | `⌥←` / `⌥→`, `Backspace` | `⌘[` / `⌘]` |
| Subir um nível | `⌥↑` | `⌘↑` |
| Renomear | `F2` | |
| Recortar / Copiar / Colar | | `⌘X` / `⌘C` / `⌘V` |
| Cancelar um Recortar pendente | `Esc` | `Esc` |
| Copiar como caminho | | `⌥⌘C` |
| Desfazer / Refazer | | `⌘Z` / `⇧⌘Z` |
| Excluir para a Lixeira | `Delete (⌦)` | `⌘⌫` |
| Excluir permanentemente | `⇧Delete` | `⌥⌘⌫` |
| Esvaziar Lixeira | | `⇧⌘⌫` |
| Nova pasta / Novo arquivo de texto | `⌃⇧N` | `⇧⌘N` / `⌥⌘N` |
| Editar a barra de endereços | `⌥D`, `F4` | `⌘L`, `⇧⌘G` |
| Pesquisar | `F3` | `⌘F` |
| Atualizar | `F5` | `⌘R` |
| Propriedades | `⌥Enter` | `⌘I` |
| Menu de clique direito completo | `⇧F10` | Clique direito com `⌥` |
| Painel de visualização | `⌥P` | `⌥⌘P` |
| Painel de detalhes | `⌥⇧P` | `⇧⌥⌘P` |
| Painel Duplo / alternar o foco do painel | `F6` | `⌥⌘2` |
| Visualização Rápida | | `Space`, `⌘Y` |
| Trocar de layout (1…8) / zoom | `⌃⇧1`…`8` | `⌘+` / `⌘−` |
| Conectar ao Servidor | | `⌘K` |
| Primeiro / último item | `Home` / `End` | |
| Nova aba / reabrir / duplicar / fechar aba | | `⌘T` / `⇧⌘T` / — / `⌘W` |
| Este Mac / Início / Itens ocultos | | `⇧⌘C` / `⇧⌘H` / `⇧⌘.` |

---

## Edições

O Arbor gera duas edições a partir do mesmo código-fonte:

| | Download direto (`Arbor`) | Mac App Store (`Arbor Files`) |
| --- | --- | --- |
| **Distribuição** | GitHub Releases (notarizado), Homebrew | [Mac App Store](https://apps.apple.com/app/arbor-files/id6840088795) (grátis) · [Beta pública no TestFlight](https://testflight.apple.com/join/hhZMEqaN) |
| **Sandbox** | Não (usa as permissões de pasta padrão do macOS / Acesso Total ao Disco) | Sim (pede permissão na primeira vez que você abre uma pasta e a mantém por meio de um marcador com escopo de segurança) |
| **Atualizações** | Atualizações automáticas via Sparkle | App Store |
| **Definir como visualizador de pastas padrão** | Sim | Não (restrição do sandbox) |

---

## Compilar a partir do código-fonte

**Requisitos:** macOS 14+, Xcode 16+ e [XcodeGen](https://github.com/yonaskolb/XcodeGen) (`brew install xcodegen`).

```bash
make run      # generate Arbor.xcodeproj, build Debug, and launch Arbor
make test     # run all unit tests
make app      # build Release Arbor.app into build/
```

Abrir em uma pasta ou idioma específico:

```bash
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor ~/Downloads
build/DerivedData/Build/Products/Debug/Arbor.app/Contents/MacOS/Arbor -AppleLanguages "(zh-Hans)"
```

### Arquitetura

```text
Arbor/
  App/            AppDelegate (windows, tabs, key monitor), MainMenu, BrowserWindowController
  Core/           Pure, unit-tested model: FileItem, Location, NavigationHistory, ViewSettings
                  & FileGrouping, NameGenerator, Format, PathResolver, Preferences
  Services/       DirectoryLoader, async DirectoryWatcher, Spotlight SearchService, VolumeService,
                  IconCache, ThumbnailProvider, FileClipboard, FileOperations, TransferPlanner,
                  NetworkLocations, GlobalHotKey, Distribution (Edition, SandboxAccess, Sparkle)
  UI/
    Browser/      BrowserViewController (+Commands, +Menus, +Delegates) — single command path
    AddressBar/   Breadcrumbs, path editing with autocomplete, search box
    CommandBar/   Command bar and status bar
    NavigationPane/ Lazy folder tree with auto-reveal and drag-and-drop
    Content/      ItemPresenter protocol, DetailsViewController, IconGridViewController (7 layouts),
                  ThisMacViewController, PreviewPaneController, DetailsPaneController
    Panels/       Properties, Folder Options, transfer progress
  Resources/      Assets, Info plists, 20 localizations (*.lproj)
ArborTests/       Unit tests for Core, Search, Grouping, Folder Merge, Network, and Clipboard
```

---

## Licença

O Arbor é um software de código aberto lançado sob a [Licença MIT](../../LICENSE).
