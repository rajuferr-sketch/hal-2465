<p align="center">
  <img src="assets/hero.png" alt="ECC-Forge — il sistema operativo per agent harness, edizione forgiata" width="100%" />
</p>

<p align="center">
  <strong>ECC-Forge</strong> — edizione curata e "catalog-first" del sistema operativo per agent harness ECC
</p>

<p align="center">
  <a href="README.md">English</a> |
  <a href="README.it-IT.md">Italiano</a> |
  <a href="CATALOG.md">Catalogo</a> |
  <a href="docs/UPSTREAM-FORK.md">Differenze rispetto all'upstream</a>
</p>

<p align="center">
  <img alt="Licenza" src="https://img.shields.io/badge/licenza-MIT-blue.svg" />
  <img alt="Skill" src="https://img.shields.io/badge/skill-328-2ea44f.svg" />
  <img alt="Comandi" src="https://img.shields.io/badge/comandi-99-blueviolet.svg" />
  <img alt="Stack di regole" src="https://img.shields.io/badge/stack%20di%20regole-22-orange.svg" />
  <img alt="Agenti" src="https://img.shields.io/badge/agenti-72-informational.svg" />
</p>

---

**ECC-Forge** è un fork di [affaan-m/ECC](https://github.com/affaan-m/ECC) (MIT) che conserva l'intero carico di contenuti — skill, comandi, regole, agenti e hook — e aggiunge sopra uno strato di ingegneria: un catalogo dei contenuti generato automaticamente, CI anti-deriva del catalogo, linting strutturale, un task runner unificato e documentazione pensata per l'onboarding in pochi minuti. La pagina principale del repository è il README upstream (preservato identico) con un banner Forge in cima; questo documento è la panoramica concisa in italiano (l'edizione inglese è [docs/FORGE-OVERVIEW.md](docs/FORGE-OVERVIEW.md)).

L'harness offre a qualunque agente di coding supportato (Claude Code, Codex, Cursor, Gemini CLI, OpenCode, Qwen, Zed, Windsurf, Kiro e altri) un sistema operativo condiviso: accesso a 72 agenti, 328 skill e 99 comandi, più hook, regole per linguaggio, memoria, apprendimento continuo e scanning di sicurezza. Gli agenti sono specializzati in pianificazione, revisione, riparazione di build, sicurezza, architettura e lavoro di dominio.

## Indice

- [Avvio rapido](#avvio-rapido)
- [Cosa contiene](#cosa-contiene)
- [Il livello Forge (novità rispetto all'upstream)](#il-livello-forge-novità-rispetto-allupstream)
- [Mappa dei contenuti](#mappa-dei-contenuti)
- [Piattaforme supportate](#piattaforme-supportate)
- [Profili di installazione](#profili-di-installazione)
- [Manutenzione del catalogo](#manutenzione-del-catalogo)
- [Contribuire](#contribuire)
- [Attribuzione e licenza](#attribuzione-e-licenza)

## Avvio rapido

```bash
git clone <url-del-tuo-fork> ecc-forge
cd ecc-forge
./install.sh          # installer interattivo (runtime Node.js)
```

Poi, dentro un agente supportato:

```text
/ecc-guide            # visita guidata dell'harness
/catalog              # sfoglia il catalogo dei contenuti
/code-review          # revisione strutturata delle modifiche locali o di una PR
feature-dev mio task  # specifica → piano → task → implementazione → revisione
```

Vuoi un'impronta minimale? Installa solo ciò che serve a un repository:

```bash
node scripts/catalog.js profiles            # elenca i profili curati
node scripts/catalog.js components --family language
```

## Cosa contiene

| incluso | Quantità | Cosa ti dà |
|---|---|---|
| Skill | 328 skill | TDD, ricerca, sicurezza, documentazione, frontend, dati, ML, operations e altro |
| Agenti | 72 agenti | Pianificazione, revisione, riparazione di build, sicurezza, architettura e lavoro di dominio |
| Comandi | 99 comandi | Comandi slash mantenuti su tutti gli harness supportati |
| Stack di regole | 22 stack | Stile, pattern, testing, sicurezza e hook per ogni linguaggio |
| Hook (governance) | multi-runtime | Automazione e enforcement a runtime (Claude Code, Codex, Qoder, Antigravity…) |
| Workflow | orchestrazione | Workflow orchestrati multi-passaggio di revisione e build |
| Pipeline CI | 17 workflow | CI upstream più i gate Forge (catalog-sync, forge-lint) |
| Guide e documenti | 40+ documenti | Riferimenti di architettura, guide piattaforme, manifest del fork |

Il punto di accesso unico per esplorare tutto è **[CATALOG.md](CATALOG.md)** — rigenerato dall'albero dei file, mai obsoleto.

## Il livello Forge (novità rispetto all'upstream)

Tutto ciò che l'upstream fornisce è preservato. L'edizione Forge aggiunge:

1. **[CATALOG.md](CATALOG.md)** — indice generato automaticamente di ogni skill, comando, stack di regole e agente, con descrizioni e link. Rigenerato da `scripts/generate-catalog.py`.
2. **CI anti-deriva del catalogo** — `.github/workflows/catalog-sync.yml` fa fallire una PR che aggiunge o rinomina contenuti senza aggiornare il catalogo.
3. **Linting strutturale** — `.github/workflows/forge-lint.yml` verifica a ogni push il parsing di ogni file YAML e JSON, che i link markdown risolvano, il markdownlint dei documenti Forge e la validità di `CITATION.cff`, così un frontmatter malformato o un link rotto non finisce mai su `main`.
4. **Task runner** — un `Makefile` con `make catalog`, `make catalog-check`, `make verify` (gate completo: controlli Forge + validatori upstream + la suite JS da 9542 asserzioni), `make lint`, `make stats`, `make install`.
5. **Letture brevi** — la panoramica concisa è questa pagina (edizione inglese: [docs/FORGE-OVERVIEW.md](docs/FORGE-OVERVIEW.md)); il README upstream completo è preservato identico in prima pagina con il banner Forge (copia archiviata anche in `docs/upstream-README.md`).
6. **Trasparenza del fork** — `docs/UPSTREAM-FORK.md` documenta ogni differenza dall'upstream, così i re-sync restano indolori.
7. **`catalog/registry.json`** — lista dei componenti leggibile dalle macchine, per tooling e plugin per editor.
8. **`CITATION.cff`** — citabilità per ricerca e uso accademico.
9. **Config editor** — `.editorconfig` per mantenere i contributi coerenti tra editor.
10. **Parità con la CI upstream** — il fork passa **l'intera suite CI upstream in locale**: 9542 asserzioni JS, 752 + 122 test Python, tutti i 14 validatori di contenuto, `catalog:check`, `command-registry:check`, markdownlint ed eslint con zero errori (gli unici miss locali richiedono `ssh-keygen`). La ricevuta è [docs/FORGE-VERIFICATION.md](docs/FORGE-VERIFICATION.md), e `make verify` riesegue il nucleo in un solo comando.

Dettaglio completo: [docs/UPSTREAM-FORK.md](docs/UPSTREAM-FORK.md).

## Mappa dei contenuti

```text
ECC-Forge/
|-- agents/        # 72 subagent specializzati per delega
|-- skills/        # 328 workflow riutilizzabili caricati a domanda
|-- commands/      # 99 shim di comandi slash mantenuti
|-- rules/         # 22 stack di linguaggio: stile, pattern, testing, sicurezza, hook
|-- hooks/         # governance degli hook su più runtime (Claude Code, Codex, Qoder, Antigravity…)
|-- workflows/     # workflow di orchestrazione (orch-review e altri)
|-- docs/          # guide, riferimenti di architettura, note sul fork upstream
|-- scripts/       # runtime dell'installer, generatore del catalogo, tool di manutenzione
|-- integrations/  # integrazioni esterne (aura, …)
|-- src/llm/       # livello di astrazione dei provider LLM (Python)
|-- docker/        # profili di valutazione sandbox
`-- CATALOG.md     # l'indice generato di tutto quanto sopra
```

## Piattaforme supportate

L'harness si installa in (per manifest upstream): Claude Code, Codex CLI, Cursor, Windsurf, Gemini CLI, OpenCode, Zed, Qoder, Kiro, Qwen, Trae, Antigravity, Copilot, Hermes e altri — con adattatori per runtime nelle directory dotfile alla radice del repository.

## Profili di installazione

- **baseline** — fondazione condivisa: workflow git, code review, sicurezza, testing
- **language** — stack di regole per linguaggio (22)
- **framework** — React, Vue, Angular, Nuxt, Next.js, FastAPI, Django, Rails, Spring Boot, Quarkus, …
- **capability** — TDD, e2e, accessibilità, deployment, pipeline cost-aware, …
- **agents** — il roster di 72 persone

```bash
node scripts/catalog.js profiles      # li sfoglia tutti
./install.sh --profile baseline       # installazione curata
```

## Manutenzione del catalogo

Dopo aver aggiunto, rinominato o rimosso una skill, un comando, uno stack di regole o un agente:

```bash
make catalog          # rigenera CATALOG.md + catalog/registry.json
make catalog-check    # verifica la freschezza (ciò che esegue la CI)
```

## Contribuire

1. Fork, branch (`feat/<scope>-<slug>`).
2. Aggiungi o modifica contenuti — una skill richiede `skills/<nome>/SKILL.md` con frontmatter YAML (`name`, `description`).
3. Esegui `make catalog && make lint`.
4. Apri una PR; la CI valida struttura, freschezza del catalogo e profili di installazione.

Linee guida: [CONTRIBUTING.md](CONTRIBUTING.md) · Codice di condotta: [CODE_OF_CONDUCT.md](CODE_OF_CONDUCT.md) · Sicurezza: [SECURITY.md](SECURITY.md)

## Attribuzione e licenza

MIT © 2026 Affaan Mustafa (upstream [affaan-m/ECC](https://github.com/affaan-m/ECC)), con i contributi del livello Forge rilasciati sotto la stessa licenza. Vedi [LICENSE](LICENSE).

Questo progetto non è affiliato né approvato dall'autore upstream oltre i termini della licenza MIT. Tutto il contenuto upstream è preservato con attribuzione; il README upstream è archiviato in `docs/upstream-README.md`.
