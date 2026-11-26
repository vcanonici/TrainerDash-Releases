<p align="center">
  <img src="images/banner.png" alt="TrainerDash — painel de corrida para rolos inteligentes" width="100%">
</p>

<p align="center">
  <a href="https://github.com/vcanonici/TrainerDash-Releases/releases/latest"><img alt="Última versão" src="https://img.shields.io/github/v/release/vcanonici/TrainerDash-Releases?label=vers%C3%A3o&color=00e0c6"></a>
  <img alt="macOS 10.14+" src="https://img.shields.io/badge/macOS-10.14%2B-3aa0ff">
  <img alt="Windows 10/11" src="https://img.shields.io/badge/Windows-10%20%7C%2011-3aa0ff">
  <img alt="Linux" src="https://img.shields.io/badge/Linux-x64-3aa0ff">
  <img alt="Bluetooth FTMS" src="https://img.shields.io/badge/Bluetooth-FTMS%20%7C%20Zwift%20Click-ff8a1f">
</p>

**TrainerDash** transforma a sua bike de rolo num **cockpit de carro de corrida**. Ele conecta no seu rolo
inteligente Bluetooth e no Zwift Click e mostra tudo num painel fluido com ponteiros de verdade. Grava cada dado num
banco local e entrega análises de treino. Roda **offline**, no seu computador, **sem conta e sem assinatura**.

<p align="center"><img src="images/dashboard.png" alt="Painel durante um intervalo ERG" width="100%"></p>

## Baixar

| Sistema | Como instalar |
| --- | --- |
| **macOS 10.14 Mojave ou mais novo** (Intel e Apple Silicon) | Baixe o **`.dmg`** da [última versão](https://github.com/vcanonici/TrainerDash-Releases/releases/latest) e arraste o TrainerDash para Aplicativos |
| **Windows 10 / 11** | Baixe e rode o **`-setup.exe`** da [última versão](https://github.com/vcanonici/TrainerDash-Releases/releases/latest) |
| **Linux** (Ubuntu, Debian, Fedora, Arch, openSUSE) | `curl -fsSL https://raw.githubusercontent.com/vcanonici/TrainerDash-Releases/main/install.sh \| bash` |

> **Primeira abertura no Mac:** o app ainda não é assinado pela Apple. Abra com **clique direito → Abrir → Abrir**
> uma única vez. No Windows, se aparecer o SmartScreen, clique em **Mais informações → Executar assim mesmo**.

**Atualização automática.** O TrainerDash verifica as novas versões sozinho e avisa no topo:
- **Windows e Linux:** um clique em *Atualizar agora* baixa, confere a assinatura SHA-256 e instala.
- **Mac:** o `.dmg` novo é baixado e aberto, pronto para arrastar para Aplicativos.

## O que ele faz

- 🏎️ **Painel de corrida**:
  - Cadência no centro, velocidade e potência nas laterais, com mínimo e máximo da sessão.
  - Mostradores de resistência, marcha, inclinação e nível no rolo.
  - Ponteiros com inércia de carro a 60/120 Hz e luzes de troca pela cadência.
- 🎮 **Zwift Click, igual em todos os modos**:
  - **+ / −** resistência, **▲ / ▼** marcha, **◀ ▶** inclinação.
  - Cada clique é um **override manual de 30 s**; depois o sistema reassume e **só aumenta a carga**.
  - **A** começa, **Z** termina, **Y** pausa de verdade (solta o rolo), **B** registra que você bebeu água.
- 🎛️ **Modos**:
  - Manual.
  - Automático: câmbio estilo carro pela cadência.
  - SIM: rotas GPX.
  - ERG: treinos `.zwo`.
  - **Queima de gordura**.
  - Livre.
- 💀 **Frases motivacionais** pesadas, com humor negro, e elogios quando você segura a cadência; dá para escrever as suas.
- 💾 **Tudo gravado no seu computador**: cada dado do rolo e do Click, segundo a segundo, e as notas de cada pedalada.
- 📈 **Análises**:
  - Zonas, melhores esforços e kcal.
  - Replay com zoom.
  - Forma e fadiga (CTL/ATL/TSB), curva de potência e FTP estimado.
  - Comparação de pedaladas.
- 📤 **Exportação**: **.FIT** (Strava, Garmin Connect, intervals.icu), CSV, JSON, **exportar tudo** e **backup do banco**.

| Câmbio e override | Preparo |
| --- | --- |
| ![Override](images/override.png) | ![Preparo](images/setup.png) |
| **Replay da sessão** | **Evolução** |
| ![Sessão](images/session.png) | ![Evolução](images/evolution.png) |

## Aparelhos

| Aparelho | Situação |
| --- | --- |
| **Elite Rivo** | ✅ testado: SIM, ERG, nível 0–20 |
| Outros rolos **FTMS** (Wahoo KICKR, Tacx Neo/Flux, Elite Suito/Direto, Saris H3, Zwift Hub…) | 🟡 devem funcionar (mesmo padrão); [conte como foi](https://github.com/vcanonici/TrainerDash-Releases/issues/new) |
| Rolos e medidores só com **Cycling Power** | 🟡 só leitura (modo Livre) |
| **Zwift Click V2** (as duas unidades) | ✅ testado |
| Zwift Click V1 | 🟡 implementado |

Sem rolo por perto? Use o **Simulado** no topo para conhecer o app.

## Seus dados

Tudo fica no seu computador:
- **macOS**: `~/Library/Application Support/TrainerDash`
- **Windows**: `%APPDATA%\TrainerDash`
- **Linux**: `~/.config/TrainerDash`

Nada é enviado para lugar nenhum. Em **Sessões → Exportar tudo / Backup do banco** você leva tudo com você.

## Problemas e sugestões

Abra uma [issue](https://github.com/vcanonici/TrainerDash-Releases/issues). Ajuda muito colar as linhas da
caixa **Eventos**, no rodapé do app.

---

O TrainerDash é gratuito para uso pessoal. Este repositório publica apenas os instaladores; o código-fonte é
mantido em privado. Ele não é afiliado à Elite, Zwift, Wahoo, Garmin nem a nenhuma outra marca citada.
