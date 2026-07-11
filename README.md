# Uber Analytics — MVP (Fase 1)

App Flutter para motoristas de aplicativo acompanharem lucratividade das
corridas: ganho bruto, combustível, lucro líquido, R$/hora, custo por km e
progresso da meta diária/mensal — tudo com **entrada manual** por enquanto.

Este é o ponto de partida descrito na Fase 1 do documento de arquitetura
(`arquitetura-app-uber-analytics.md`). A leitura automática da tela do Uber
(Accessibility Service + overlay) é a Fase 2 e ainda não está implementada
aqui — o app já está estruturado para receber esse módulo depois sem
retrabalho (veja a seção "Próximos passos").

## Como rodar

Pré-requisitos: [Flutter SDK](https://docs.flutter.dev/get-started/install) instalado e um emulador/dispositivo Android configurado.

```bash
cd uber_analytics
flutter pub get
flutter run
```

## O que já funciona

- **Nova corrida** (manual): informa valor, km e duração → o app já mostra
  na hora se "compensa" ou não, com base nos limites configurados.
- **Dashboard do dia**: ganho bruto, combustível, lucro líquido, R$/hora,
  km rodados, custo por km, progresso da meta diária e quanto falta para a
  meta mensal.
- **Relatório semanal**: gráfico de faturamento por dia da semana, com
  destaque para o melhor dia.
- **Configurações**: preço do litro, consumo médio do carro, custo do
  passe, metas diária/mensal, e os limites de R$/km e R$/hora que definem
  se uma corrida "compensa".

Os dados ficam salvos localmente em SQLite (`sqflite`), então tudo
funciona 100% offline.

## Estrutura

```
lib/
├── core/calculo_service.dart       ← todas as fórmulas (lucro, R$/h, etc.)
├── data/
│   ├── db/app_database.dart        ← schema SQLite
│   ├── models/                     ← Trip, Abastecimento, Despesa
│   └── repositories/               ← acesso a dados + configurações
├── features/
│   ├── dashboard/                  ← tela "Hoje"
│   ├── nova_corrida/                ← formulário de registro manual
│   ├── relatorios/                 ← gráfico semanal (fl_chart)
│   └── configuracoes/              ← preços, metas, limites
└── main.dart
```

## Próximos passos (Fase 2 em diante)

1. **Abastecimentos**: falta a tela de UI para `FinancasRepository` (o
   repositório já existe, só falta o formulário — é o mesmo padrão da
   tela de Nova Corrida).
2. **Captura automática**: criar `UberAccessibilityService.kt` e
   `OverlayManager.kt` em `android/app/.../kotlin/`, expor via
   `MethodChannel`/`EventChannel` em `lib/core/native_bridge.dart` (ainda
   não criado), e então a tela de Nova Corrida passa a poder ser
   pré-preenchida automaticamente em vez de digitada.
3. **GPS para km reais**: adicionar `geolocator`, popular o campo `kmReal`
   do `Trip` durante a corrida.
4. **Relatório mensal + consumo médio real**: já há a base
   (`FinancasRepository.consumoMedioKmPorLitro`), falta a tela.

Isso segue exatamente o roadmap do documento de arquitetura.
