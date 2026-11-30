import 'package:flutter/material.dart';

import '../models/cidade.dart';
import '../models/previsao.dart';
import '../services/open_meteo_service.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const Color _azulEscuro = Color(0xFF123B5D);
  static const Color _azul = Color(0xFF2878A8);
  static const Color _textoSecundario = Color(0xFF718395);

  final OpenMeteoService _servico = OpenMeteoService();
  final TextEditingController _cidadeController = TextEditingController(
    text: 'São Sebastião do Paraíso',
  );

  late Cidade _cidadeSelecionada;
  late Future<Previsao> _futurePrevisao;
  bool _buscandoCidade = false;
  bool _atualizandoPrevisao = false;

  @override
  void initState() {
    super.initState();
    _cidadeSelecionada = const Cidade(
      nome: 'São Sebastião do Paraíso',
      estado: 'Minas Gerais',
      pais: 'Brasil',
      latitude: -20.917101,
      longitude: -46.991779,
      fusoHorario: 'America/Sao_Paulo',
    );
    _futurePrevisao = _servico.buscarPrevisao(_cidadeSelecionada);
  }

  @override
  void dispose() {
    _cidadeController.dispose();
    super.dispose();
  }

  Future<void> _buscarCidade() async {
    final consulta = _cidadeController.text.trim();
    if (consulta.length < 2) {
      _mostrarMensagem('Digite pelo menos duas letras para pesquisar.');
      return;
    }

    setState(() => _buscandoCidade = true);
    try {
      final cidades = await _servico.buscarCidades(consulta);
      if (!mounted) return;

      if (cidades.isEmpty) {
        _mostrarMensagem('Nenhuma cidade encontrada. Tente outro nome.');
        return;
      }

      final cidade = cidades.length == 1
          ? cidades.first
          : await _selecionarCidade(cidades);

      if (!mounted || cidade == null) return;
      _selecionarCidadeEncontrada(cidade);
    } catch (erro) {
      if (mounted) {
        _mostrarMensagem(_mensagemErro(erro, 'Não foi possível pesquisar a cidade.'));
      }
    } finally {
      if (mounted) setState(() => _buscandoCidade = false);
    }
  }

  Future<Cidade?> _selecionarCidade(List<Cidade> cidades) {
    return showModalBottomSheet<Cidade>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(26)),
      ),
      builder: (context) {
        final altura = MediaQuery.sizeOf(context).height * 0.65;
        return SafeArea(
          child: SizedBox(
            height: altura,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 20, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Center(
                    child: Container(
                      width: 42,
                      height: 4,
                      decoration: BoxDecoration(
                        color: const Color(0xFFD8E1E9),
                        borderRadius: BorderRadius.circular(20),
                      ),
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Selecione a cidade',
                    style: TextStyle(
                      color: _azulEscuro,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Encontramos mais de um local com esse nome.',
                    style: TextStyle(color: _textoSecundario),
                  ),
                  const SizedBox(height: 12),
                  Expanded(
                    child: ListView.separated(
                      itemCount: cidades.length,
                      separatorBuilder: (_, __) => const Divider(height: 1),
                      itemBuilder: (context, index) {
                        final cidade = cidades[index];
                        return ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 5,
                          ),
                          leading: const CircleAvatar(
                            backgroundColor: Color(0xFFEAF3F9),
                            child: Icon(Icons.location_city, color: _azul),
                          ),
                          title: Text(
                            cidade.nome,
                            style: const TextStyle(fontWeight: FontWeight.w700),
                          ),
                          subtitle: Text(
                            cidade.descricaoLocal.isEmpty
                                ? 'Localidade encontrada'
                                : cidade.descricaoLocal,
                          ),
                          trailing: const Icon(Icons.chevron_right),
                          onTap: () => Navigator.pop(context, cidade),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  void _selecionarCidadeEncontrada(Cidade cidade) {
    setState(() {
      _cidadeSelecionada = cidade;
      _cidadeController.text = cidade.nome;
      _futurePrevisao = _servico.buscarPrevisao(cidade);
    });
  }

  Future<void> _atualizarPrevisao() async {
    // Evita disparar várias requisições simultâneas ao tocar repetidamente
    // no botão ou puxar a tela para atualizar.
    if (_atualizandoPrevisao) return;

    final novaConsulta = _servico.buscarPrevisao(_cidadeSelecionada);
    setState(() {
      _atualizandoPrevisao = true;
      _futurePrevisao = novaConsulta;
    });

    try {
      await novaConsulta;
    } catch (erro, stackTrace) {
      // O FutureBuilder mostra o erro na interface. O log permite identificar
      // a causa real caso a falha aconteça durante a execução no terminal.
      debugPrint('Erro ao atualizar previsão: $erro');
      debugPrintStack(stackTrace: stackTrace);
    } finally {
      if (mounted) {
        setState(() => _atualizandoPrevisao = false);
      }
    }
  }

  void _mostrarMensagem(String mensagem) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(mensagem)));
  }

  String _mensagemErro(Object erro, String padrao) {
    final texto = erro.toString();
    if (texto.contains('TimeoutException')) {
      return 'A conexão demorou demais. Verifique a internet e tente novamente.';
    }
    if (texto.contains('SocketException')) {
      return 'Sem conexão com a internet. Confira sua rede.';
    }
    return texto.replaceFirst('Exception: ', '').isEmpty
        ? padrao
        : texto.replaceFirst('Exception: ', '');
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        titleSpacing: 20,
        title: const Row(
          children: [
            Icon(Icons.cloud_outlined, size: 26),
            SizedBox(width: 9),
            Text(
              'Clima Agora',
              style: TextStyle(fontWeight: FontWeight.w800, letterSpacing: -0.3),
            ),
          ],
        ),
        actions: [
          IconButton(
            onPressed: _atualizandoPrevisao ? null : _atualizarPrevisao,
            tooltip: 'Atualizar previsão',
            icon: _atualizandoPrevisao
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : const Icon(Icons.refresh_rounded),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 4, 20, 14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'Previsão do tempo',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: _azulEscuro,
                      letterSpacing: -0.7,
                    ),
                  ),
                  const SizedBox(height: 4),
                  const Text(
                    'Pesquise uma cidade e acompanhe o clima.',
                    style: TextStyle(color: _textoSecundario, fontSize: 14),
                  ),
                  const SizedBox(height: 15),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _cidadeController,
                          textInputAction: TextInputAction.search,
                          onSubmitted: (_) => _buscarCidade(),
                          decoration: const InputDecoration(
                            hintText: 'Digite o nome da cidade',
                            prefixIcon: Icon(Icons.search_rounded),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      SizedBox(
                        height: 55,
                        width: 57,
                        child: FilledButton(
                          onPressed: _buscandoCidade ? null : _buscarCidade,
                          style: FilledButton.styleFrom(
                            backgroundColor: _azulEscuro,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(17),
                            ),
                            padding: EdgeInsets.zero,
                          ),
                          child: _buscandoCidade
                              ? const SizedBox(
                                  height: 21,
                                  width: 21,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2.2,
                                    color: Colors.white,
                                  ),
                                )
                              : const Icon(Icons.arrow_forward_rounded),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            Expanded(
              child: FutureBuilder<Previsao>(
                future: _futurePrevisao,
                builder: (context, snapshot) {
                  if (snapshot.connectionState == ConnectionState.waiting) {
                    return const Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          CircularProgressIndicator(),
                          SizedBox(height: 14),
                          Text(
                            'Carregando previsão...',
                            style: TextStyle(color: _textoSecundario),
                          ),
                        ],
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return _buildErro(snapshot.error ?? 'Erro desconhecido');
                  }

                  final previsao = snapshot.data;
                  if (previsao == null) {
                    return _buildErro('A API não retornou dados para esta cidade.');
                  }

                  return _buildConteudo(previsao);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildErro(Object erro) {
    return ListView(
      physics: const AlwaysScrollableScrollPhysics(),
      padding: const EdgeInsets.all(24),
      children: [
        const SizedBox(height: 65),
        const Icon(Icons.cloud_off_rounded, size: 66, color: Color(0xFF9AAAB8)),
        const SizedBox(height: 16),
        const Text(
          'Não foi possível carregar a previsão',
          textAlign: TextAlign.center,
          style: TextStyle(
            color: _azulEscuro,
            fontSize: 18,
            fontWeight: FontWeight.w800,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          _mensagemErro(erro, 'Ocorreu um erro inesperado.'),
          textAlign: TextAlign.center,
          style: const TextStyle(color: _textoSecundario),
        ),
        const SizedBox(height: 20),
        Center(
          child: FilledButton.icon(
            onPressed: _atualizarPrevisao,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Tentar novamente'),
          ),
        ),
      ],
    );
  }

  Widget _buildConteudo(Previsao previsao) {
    final agora = previsao.atual;
    final horas = _proximasHoras(previsao.porHora);

    return RefreshIndicator(
      onRefresh: _atualizarPrevisao,
      color: _azul,
      child: ListView(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
        children: [
          _cartaoAtual(agora),
          const SizedBox(height: 17),
          _tituloSecao('Detalhes de agora', 'Condições atuais'),
          const SizedBox(height: 11),
          GridView.count(
            crossAxisCount: 2,
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.72,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            children: [
              _cartaoIndicador(
                icone: Icons.water_drop_outlined,
                titulo: 'Umidade',
                valor: '${agora.umidade}%',
              ),
              _cartaoIndicador(
                icone: Icons.grain_rounded,
                titulo: 'Precipitação',
                valor: '${_numero(agora.precipitacao)} mm',
              ),
              _cartaoIndicador(
                icone: Icons.umbrella_outlined,
                titulo: 'Chuva',
                valor: '${_numero(agora.chuva)} mm',
              ),
              _cartaoIndicador(
                icone: Icons.air_rounded,
                titulo: 'Vento',
                valor: '${_numero(agora.velocidadeVento)} km/h',
              ),
            ],
          ),
          const SizedBox(height: 24),
          _tituloSecao('Acompanhe as mudanças', 'Próximas horas'),
          const SizedBox(height: 11),
          if (horas.isEmpty)
            _avisoSemDados('Não há previsão horária disponível.')
          else
            SizedBox(
              height: 145,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                itemCount: horas.length,
                separatorBuilder: (_, __) => const SizedBox(width: 10),
                itemBuilder: (context, index) => _cartaoHora(horas[index]),
              ),
            ),
          const SizedBox(height: 24),
          _tituloSecao('Planeje seus próximos dias', 'Próximos dias'),
          const SizedBox(height: 11),
          if (previsao.porDia.isEmpty)
            _avisoSemDados('Não há previsão diária disponível.')
          else
            Card(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 5),
                child: Column(
                  children: [
                    for (var i = 0; i < previsao.porDia.length; i++) ...[
                      _linhaDia(previsao.porDia[i], i == 0),
                      if (i != previsao.porDia.length - 1)
                        const Divider(height: 1, color: Color(0xFFEDF1F5)),
                    ],
                  ],
                ),
              ),
            ),
          const SizedBox(height: 18),
          const Center(
            child: Text(
              'Dados meteorológicos: Open-Meteo',
              style: TextStyle(color: _textoSecundario, fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }

  Widget _cartaoAtual(CondicoesAtuais atual) {
    final local = _cidadeSelecionada.descricaoLocal;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(22, 21, 22, 22),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(27),
        gradient: const LinearGradient(
          colors: [Color(0xFF153F64), Color(0xFF287EAC)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: const [
          BoxShadow(
            color: Color(0x22205B83),
            blurRadius: 18,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const Icon(Icons.location_on_outlined, color: Color(0xFFD9ECF7), size: 18),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  _cidadeSelecionada.nome,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
          if (local.isNotEmpty) ...[
            const SizedBox(height: 3),
            Padding(
              padding: const EdgeInsets.only(left: 23),
              child: Text(
                local,
                style: const TextStyle(color: Color(0xFFD4E6F1), fontSize: 12),
              ),
            ),
          ],
          const SizedBox(height: 22),
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'AGORA',
                      style: TextStyle(
                        color: Color(0xFFC7E5F5),
                        fontSize: 11,
                        letterSpacing: 1.5,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      '${_numero(atual.temperatura)}°',
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 58,
                        height: 1.05,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -2.5,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      _descricaoClima(atual.codigoClima),
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Atualizado às ${_formatarHora(atual.horario)}',
                      style: const TextStyle(
                        color: Color(0xFFD4E6F1),
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Icon(
                _iconeClima(atual.codigoClima),
                size: 88,
                color: const Color(0xFFFFD979),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _tituloSecao(String titulo, String subtitulo) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Text(
            titulo,
            style: const TextStyle(
              color: _azulEscuro,
              fontSize: 17,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
        Text(
          subtitulo,
          style: const TextStyle(color: _textoSecundario, fontSize: 11),
        ),
      ],
    );
  }

  Widget _cartaoIndicador({
    required IconData icone,
    required String titulo,
    required String valor,
  }) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(13),
        child: Row(
          children: [
            Container(
              height: 38,
              width: 38,
              decoration: BoxDecoration(
                color: const Color(0xFFEAF3F9),
                borderRadius: BorderRadius.circular(13),
              ),
              child: Icon(icone, color: _azul, size: 20),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    titulo,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(color: _textoSecundario, fontSize: 11),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Text(
                      valor,
                      style: const TextStyle(
                        color: _azulEscuro,
                        fontSize: 17,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _cartaoHora(PrevisaoPorHora hora) {
    final icone = hora.chuva > 0 || hora.precipitacao > 0
        ? Icons.grain_rounded
        : Icons.wb_sunny_outlined;
    return Container(
      width: 105,
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 9),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE5ECF2)),
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            _formatarHora(hora.horario),
            style: const TextStyle(
              color: _textoSecundario,
              fontSize: 12,
              fontWeight: FontWeight.w600,
            ),
          ),
          Icon(icone, color: const Color(0xFFE9AA35), size: 25),
          Text(
            '${_numero(hora.temperatura)}°',
            style: const TextStyle(
              color: _azulEscuro,
              fontSize: 18,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(
            '${hora.probabilidadeChuva}% chuva',
            style: const TextStyle(color: _textoSecundario, fontSize: 10),
          ),
        ],
      ),
    );
  }

  Widget _linhaDia(PrevisaoPorDia dia, bool primeiro) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 13),
      child: Row(
        children: [
          SizedBox(
            width: 62,
            child: Text(
              primeiro ? 'Hoje' : _diaDaSemana(dia.data),
              style: const TextStyle(
                color: _azulEscuro,
                fontWeight: FontWeight.w700,
                fontSize: 13,
              ),
            ),
          ),
          Icon(_iconeClima(dia.codigoClima), color: const Color(0xFFE9AA35), size: 23),
          const SizedBox(width: 7),
          Expanded(
            child: Text(
              '${dia.probabilidadeMaximaChuva}% chuva',
              style: const TextStyle(color: _textoSecundario, fontSize: 11),
            ),
          ),
          Text(
            '${_numero(dia.temperaturaMinima)}°',
            style: const TextStyle(
              color: _textoSecundario,
              fontWeight: FontWeight.w600,
              fontSize: 13,
            ),
          ),
          const SizedBox(width: 13),
          Text(
            '${_numero(dia.temperaturaMaxima)}°',
            style: const TextStyle(
              color: _azulEscuro,
              fontWeight: FontWeight.w800,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  Widget _avisoSemDados(String mensagem) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Text(
          mensagem,
          style: const TextStyle(color: _textoSecundario),
        ),
      ),
    );
  }

  List<PrevisaoPorHora> _proximasHoras(List<PrevisaoPorHora> horas) {
    final agora = DateTime.now();
    final futuras = horas.where((hora) {
      final data = DateTime.tryParse(hora.horario);
      return data != null && data.isAfter(agora.subtract(const Duration(hours: 1)));
    }).toList();
    return (futuras.isEmpty ? horas : futuras).take(12).toList();
  }

  String _numero(double valor) {
    final texto = valor.toStringAsFixed(1).replaceAll('.', ',');
    return texto.endsWith(',0') ? texto.substring(0, texto.length - 2) : texto;
  }

  String _formatarHora(String horario) {
    final partes = horario.split('T');
    if (partes.length < 2 || partes[1].length < 5) return '--:--';
    return partes[1].substring(0, 5);
  }

  String _diaDaSemana(String data) {
    final dia = DateTime.tryParse(data);
    if (dia == null) return data;
    const nomes = [
      'seg.',
      'ter.',
      'qua.',
      'qui.',
      'sex.',
      'sáb.',
      'dom.',
    ];
    return nomes[dia.weekday - 1];
  }

  IconData _iconeClima(int codigo) {
    if (codigo == 0) return Icons.wb_sunny_rounded;
    if (codigo <= 3) return Icons.wb_cloudy_rounded;
    if (codigo == 45 || codigo == 48) return Icons.foggy;
    if (codigo >= 51 && codigo <= 57) return Icons.grain_rounded;
    if ((codigo >= 61 && codigo <= 67) || (codigo >= 80 && codigo <= 82)) {
      return Icons.umbrella_rounded;
    }
    if ((codigo >= 71 && codigo <= 77) || (codigo >= 85 && codigo <= 86)) {
      return Icons.ac_unit_rounded;
    }
    if (codigo >= 95) return Icons.thunderstorm_rounded;
    return Icons.cloud_rounded;
  }

  String _descricaoClima(int codigo) {
    if (codigo == 0) return 'Céu limpo';
    if (codigo == 1) return 'Predominantemente limpo';
    if (codigo == 2) return 'Parcialmente nublado';
    if (codigo == 3) return 'Nublado';
    if (codigo == 45 || codigo == 48) return 'Neblina';
    if (codigo >= 51 && codigo <= 57) return 'Garoa';
    if (codigo >= 61 && codigo <= 67) return 'Chuva';
    if (codigo >= 71 && codigo <= 77) return 'Neve';
    if (codigo >= 80 && codigo <= 82) return 'Pancadas de chuva';
    if (codigo >= 85 && codigo <= 86) return 'Pancadas de neve';
    if (codigo >= 95) return 'Tempestade';
    return 'Condição variável';
  }
}
