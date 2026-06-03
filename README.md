# CoursePlayer

Aplicativo iOS de catálogo de aulas com reprodução de vídeo em **HLS**. Listagem, detalhe da aula e player customizado com controles sobrepostos, seek e feedback de estados de carregamento, buffer e erro.

A camada de dados consome JSON no bundle; o contrato de repositório permite substituir a origem por API REST sem alterar Domain nem Presentation.

## Demo

![Demonstração do CoursePlayer](docs/demo.gif)

> Adicione um GIF em `docs/demo.gif` (recomendado: 720×1280, ~15–30 s, fluxo lista → detalhe → play/seek).

## Screenshots

| Lista de aulas | Tela de detalhes | Player em reprodução |
| :---: | :---: | :---: |
| ![Lista de aulas](docs/screenshots/lesson-list.png) | ![Tela de detalhes](docs/screenshots/lesson-detail.png) | ![Player em reprodução](docs/screenshots/player-playing.png) |

Arquivos esperados:

- `docs/screenshots/lesson-list.png`
- `docs/screenshots/lesson-detail.png`
- `docs/screenshots/player-playing.png`

## Features

- **HLS Streaming** — reprodução de streams `.m3u8`
- **AVPlayer** — engine de playback com `AVPlayerItem` e `AVPlayerLayer`
- **Playback Controls** — play/pause, seek ±10s, barra de progresso com arraste, auto-hide
- **Progress Tracking** — tempo atual e duração com atualização periódica
- **Buffering Handling** — estado dedicado via `timeControlStatus`
- **Error Handling** — falhas de item e URLs inválidas mapeadas na UI
- **MVVM** — Views SwiftUI + ViewModels `@Observable` / `@MainActor`
- **Repository Pattern** — abstração da fonte de aulas (`LessonRepositoryProtocol`)
- **Dependency Injection** — composição em `AppDependencies`
- **Unit Tests** — use cases, ViewModels, mapper e estados de playback (Swift Testing)

## Arquitetura

O app segue **MVVM** com separação **Data · Domain · Presentation · Playback**:

| Camada | Responsabilidade |
|--------|------------------|
| **Presentation** | SwiftUI, ViewModels, estados de UI |
| **Domain** | Entidades, contratos de repositório, use cases |
| **Data** | DTOs, mapeamento, loader JSON, `LessonRepository` |
| **Playback** | `AVLessonPlayer` — KVO, progresso, lifecycle |
| **Core** | `AppDependencies`, tema, utilitários |

### MVVM

Views observam ViewModels. ViewModels dependem apenas de protocolos (`LessonRepositoryProtocol`, `VideoPlayback`), sem JSON nem detalhes de `AVFoundation` na lógica de apresentação.

### Repository Pattern

`LessonRepository` encapsula a origem dos dados. Implementação atual: `BundleLessonLoader`; evolução natural: cliente HTTP com o mesmo contrato.

### Use Cases

`FetchLessonsUseCase` centraliza a listagem de aulas e desacopla a ViewModel de cache, paginação ou filtros futuros.

### Injeção de dependências

`AppDependencies` é criado em `CoursePlayerApp` e fornece ViewModels às telas. Previews (`#if DEBUG`) e testes usam doubles dedicados.

```text
Presentation → Domain ← Data
                 ↑
            Playback (VideoPlayback)
```

## Tecnologias

| Área | Stack |
|------|--------|
| UI | SwiftUI, Observation (`@Observable`) |
| Mídia | AVFoundation (`AVPlayer`, `AVPlayerItem`, `AVPlayerLayer`) |
| Concorrência | Swift Concurrency (`async`/`await`) |
| Testes | Swift Testing |
| Mínimo | iOS 17+, Xcode 16+ |

O player é **custom em SwiftUI** (sem AVKit). Combine não é utilizado neste repositório.

## Getting Started

```bash
git clone https://github.com/ArthurFerreira04/CoursePlayer.git
cd CoursePlayer
open CoursePlayer.xcodeproj
```

1. Selecione um simulador ou dispositivo (iOS 17+).
2. **Run** (⌘R) para executar o app.
3. **Test** (⌘U) para rodar os testes unitários.

Stream HLS de referência (aulas de demonstração):

```text
https://test-streams.mux.dev/x36xhzz/x36xhzz.m3u8
```

## Estrutura do Projeto

```text
CoursePlayer/
├── App/
├── Core/
├── Data/
│   ├── DTOs/
│   ├── Mappers/
│   ├── Repositories/
│   └── Services/
├── Domain/
│   ├── Entities/
│   ├── Repositories/
│   └── UseCases/
├── Presentation/
│   ├── ViewModels/
│   └── Views/
├── Playback/
├── Resources/
└── Mocks/                 # #if DEBUG — previews

CoursePlayerTests/
├── Mappers/
├── UseCases/
├── ViewModels/
├── Playback/
└── Support/               # mocks de teste

docs/
├── demo.gif
└── screenshots/
    ├── lesson-list.png
    ├── lesson-detail.png
    └── player-playing.png
```

Pastas do app são sincronizadas com o Xcode via `PBXFileSystemSynchronizedRootGroup`.

## Decisões Técnicas

**Playback isolado (`AVLessonPlayer`)**  
KVO, periodic time observer e `teardown` ficam fora da SwiftUI. Observers são removidos no `deinit`; callbacks são limpos no `teardown` para evitar retain cycles.

**DTO + mapper**  
O contrato JSON usa `videoUrl` (string); o domínio expõe `URL` validada na camada Data.

**Estados explícitos**  
`LoadState` e `PlaybackState` evitam flags booleanas conflitantes na UI.

**Mocks fora do Release**  
`PreviewMocks` e `MockData` compilam apenas em `#if DEBUG`. Doubles de teste residem em `CoursePlayerTests/Support`.

## Roadmap

- API REST com cache e retry
- Picture-in-Picture e áudio em background
- Persistência de progresso por aula
- Legendas WebVTT e seleção de faixa de áudio
- Testes de integração do `AVLessonPlayer`
- Pacotes SPM (Domain + Playback)

## Contributing

Issues e pull requests são bem-vindos. Para mudanças visíveis na UI, inclua screenshots ou GIF atualizado em `docs/`.

## License

Código disponível sob os termos descritos no repositório. Consulte o arquivo de licença do projeto, se aplicável.
