# Clima Agora — Aplicativo de Previsão do Tempo

Aplicativo desenvolvido em Flutter para a atividade avaliativa da Aula 9 — APIs remotas. Permite pesquisar uma cidade e consultar condições atuais, previsão por hora e previsão diária usando os serviços do Open-Meteo.

**Status do repositório:** esta versão ainda precisa ser publicada em um repositório público do GitHub. Depois de publicar, insira aqui o link do repositório.

## Funcionalidades

- Pesquisa de cidades pelo nome com a API de Geocoding do Open-Meteo.
- Seleção da cidade/estado/país quando a pesquisa retorna localidades com nomes semelhantes.
- Consulta de temperatura, umidade relativa, precipitação, chuva e velocidade do vento atuais.
- Previsão para as próximas horas, com temperatura, probabilidade de precipitação e chuva.
- Previsão diária com temperaturas máxima e mínima, precipitação e probabilidade máxima de chuva.
- Indicadores de carregamento, mensagens de erro, tentativa novamente e atualização manual.
- Organização em camadas `models`, `services` e `screens`, conforme a estrutura apresentada na Aula 9.

## APIs utilizadas

**Geocoding**

`https://geocoding-api.open-meteo.com/v1/search`

Parâmetros usados: `name`, `count=10`, `language=pt` e `format=json`.

**Forecast**

`https://api.open-meteo.com/v1/forecast`

A consulta usa a latitude e a longitude da cidade selecionada, além das variáveis atuais, horárias e diárias solicitadas na atividade. A implementação também consulta `weather_code` para representar as condições meteorológicas na interface.

## Capturas de tela do aplicativo

### 1. Tela inicial — São Sebastião do Paraíso

![Tela inicial do Clima Agora](screenshots/01_tela_inicial.png)

### 2. Previsão por hora e previsão diária

![Previsão horária e diária](screenshots/02_previsao_horaria_diaria.png)

### 3. Consulta de previsão — Passos (MG)

![Previsão de Passos](screenshots/03_pesquisa_passos.png)

### 4. Consulta de previsão — Tóquio

![Previsão de Tóquio](screenshots/04_pesquisa_toquio.png)

### 5. Tratamento de pesquisa sem resultados

![Mensagem de cidade não encontrada](screenshots/05_busca_sem_resultado.png)

### 6. Seleção entre localidades com nomes semelhantes

![Seleção de cidade](screenshots/06_selecao_de_cidade.png)

## Organização do código

```text
lib/
├── main.dart
├── models/
│   ├── cidade.dart
│   └── previsao.dart
├── services/
│   └── open_meteo_service.dart
└── screens/
    └── home_screen.dart

test/
└── models/
    └── previsao_test.dart
```

- **Model:** representa cidade e dados meteorológicos, incluindo conversão do JSON em objetos Dart.
- **Service:** realiza as requisições HTTP para as APIs e trata as respostas.
- **Screen:** apresenta a interface e controla pesquisa, carregamento, erros e atualização.

## Como executar

Este pacote contém os arquivos-fonte e o script `montar_projeto.ps1`, que cria a estrutura Flutter para Android e Web no Windows.

1. Extraia o pacote.
2. Abra a pasta `Entrega_Clima_Agora` no VS Code.
3. Abra um terminal PowerShell nessa pasta e execute:

```powershell
Set-ExecutionPolicy -Scope Process -ExecutionPolicy Bypass
.\montar_projeto.ps1
```

4. Entre na pasta gerada e execute o app no Chrome:

```powershell
cd previsao_tempo_app
flutter run -d chrome
```

Para conferir a análise estática e o teste dos modelos:

```powershell
flutter analyze
flutter test
```

O script inclui a permissão `android.permission.INTERNET` no manifesto principal do Android.

## Dependências

- Flutter / Dart
- Pacote `http`
- Open-Meteo Geocoding API
- Open-Meteo Forecast API

## Créditos

Os dados de geocodificação e meteorologia são fornecidos pelo [Open-Meteo](https://open-meteo.com/). Projeto acadêmico, sem vínculo institucional com o serviço.
