# Conferência dos requisitos da atividade

| Requisito do slide | Situação / onde foi implementado |
|---|---|
| Buscar cidade por nome | Implementado em `lib/services/open_meteo_service.dart` — `buscarCidades`. |
| Geocoding API com `count=10`, `language=pt` e `format=json` | Implementado em `lib/services/open_meteo_service.dart`. |
| Usar latitude e longitude da cidade encontrada | Implementado em `lib/models/cidade.dart` e no método `buscarPrevisao`. |
| Consultar temperatura, umidade, precipitação, chuva e vento atuais | Implementado no service e em `lib/models/previsao.dart`. |
| Consultar dados horários | Implementado com temperatura, probabilidade de precipitação, precipitação e chuva. |
| Consultar dados diários | Implementado com máxima, mínima, precipitação acumulada e probabilidade máxima. |
| Tratar carregamento e erro | Implementado com `FutureBuilder` em `lib/screens/home_screen.dart`. |
| Permitir tentar novamente/atualizar | Implementado com botão na AppBar, botão no estado de erro e `RefreshIndicator`. |
| Separar model, service e screen | Implementado nas pastas `lib/models`, `lib/services` e `lib/screens`. |
| Incluir prints do aplicativo | Seis capturas estão na pasta `screenshots` e são referenciadas no `README.md`. |
| Publicar repositório público e entregar o link | **Pendente:** publicar esta versão no GitHub e enviar o link público no AVA. |

A implementação inclui `weather_code` adicional para representar a condição meteorológica com ícones e descrições. Os parâmetros solicitados no slide continuam presentes.

## Verificações que ainda dependem do computador do aluno

O conteúdo-fonte foi inspecionado, mas a execução de `flutter analyze`, `flutter test` e a compilação não foram realizadas neste ambiente, pois o Flutter/Dart CLI não está instalado aqui. Execute esses comandos no computador em que o Flutter está configurado antes de enviar a atividade.
