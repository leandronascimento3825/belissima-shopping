// Belíssima Shopping — site de apresentação convertido para Flutter/Dart.
// Gera versão web (flutter build web) e APK Android do mesmo código.
// Banco de dados: formulário de afiliado salva no Firestore (REST) na
// coleção separada 'belissima_afiliados'. Ver lib/config.dart e README.md.
import 'dart:async';
import 'dart:convert';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:url_launcher/url_launcher.dart';

import 'celulares.dart';
import 'config.dart';
import 'termos.dart';

const roxo = Color(0xFF441559); // roxo escuro da Belíssima
const roxoEscuro = Color(0xFF350F45);
const dourado = Color(0xFFD4A017);
const verdeAgua = Color(0xFF2EC4A6);
const laranja = Color(0xFFFF8A00);
const lilasClaro = Color(0xFFF1E8F7);
const whats = '5588994045274';

Future<void> abrirWhats(String mensagem) async {
  final uri = Uri.parse(
      'https://wa.me/$whats?text=${Uri.encodeComponent(mensagem)}');
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}

void main() => runApp(const BelissimaApp());

class BelissimaApp extends StatelessWidget {
  const BelissimaApp({super.key});
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Belíssima Shopping',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: roxo),
        scaffoldBackgroundColor: Colors.white,
      ),
      home: const PaginaInicial(),
    );
  }
}

// ---------- peças reutilizáveis ----------

class LogoNome extends StatelessWidget {
  final bool claro;
  const LogoNome({super.key, this.claro = true});
  @override
  Widget build(BuildContext context) {
    return FittedBox(
      fit: BoxFit.scaleDown,
      alignment: Alignment.centerLeft,
      child: Row(mainAxisSize: MainAxisSize.min, children: [
      Container(
        decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: Colors.black, width: 1)),
        child: ClipOval(
          child: Image.asset('assets/logo-redonda.png',
              width: 76, height: 76, fit: BoxFit.cover),
        ),
      ),
      const SizedBox(width: 12),
      Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text('Belíssima',
            style: TextStyle(
                color: claro ? dourado : roxo,
                fontSize: 22,
                fontWeight: FontWeight.w800,
                height: 1)),
        Text('SHOPPING',
            style: TextStyle(
                color: claro ? dourado : roxo,
                fontSize: 13,
                letterSpacing: 3,
                height: 1.1)),
      ]),
      ]),
    );
  }
}

class BotaoLaranja extends StatelessWidget {
  final String texto;
  final VoidCallback onPressed;
  final Color cor;
  const BotaoLaranja(this.texto, this.onPressed,
      {super.key, this.cor = laranja});
  @override
  Widget build(BuildContext context) {
    return ElevatedButton(
      onPressed: onPressed,
      style: ElevatedButton.styleFrom(
        backgroundColor: cor,
        foregroundColor: Colors.white,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(30)),
      ),
      child: Text(texto,
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
    );
  }
}

Widget secao({required Color fundo, required Widget filho}) {
  return Container(
    width: double.infinity,
    color: fundo,
    padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
    child: Center(
      child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 1100), child: filho),
    ),
  );
}

Widget tituloSecao(String texto, {Color cor = roxo}) => Text(texto,
    textAlign: TextAlign.center,
    style: TextStyle(
        color: cor, fontSize: 30, fontWeight: FontWeight.w800, height: 1.15));

// Carrossel automático em loop infinito (anda sozinho, emenda sem salto).
class CarrosselLoop extends StatefulWidget {
  final List<Widget> itens;
  final double altura;
  final double larguraItem;
  const CarrosselLoop(
      {super.key,
      required this.itens,
      required this.altura,
      required this.larguraItem});
  @override
  State<CarrosselLoop> createState() => _CarrosselLoopState();
}

class _CarrosselLoopState extends State<CarrosselLoop> {
  final _ctrl = ScrollController();
  Timer? _timer;
  bool _segurando = false;
  double _larguraAtual = 260;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(milliseconds: 50), (_) {
      if (!_ctrl.hasClients || _segurando) return;
      final conjunto = _larguraAtual * widget.itens.length;
      var novo = _ctrl.offset + 2.5; // ~50px/s
      if (novo >= conjunto) novo -= conjunto;
      _ctrl.jumpTo(novo);
    });
  }

  void _mover(double direcao) {
    if (!_ctrl.hasClients) return;
    final conjunto = _larguraAtual * widget.itens.length;
    var novo = _ctrl.offset + direcao * _larguraAtual;
    if (novo >= conjunto) novo -= conjunto;
    if (novo < 0) novo += conjunto;
    _ctrl.animateTo(novo,
        duration: const Duration(milliseconds: 350), curve: Curves.easeOut);
  }

  Widget _seta(IconData icone, double direcao) {
    return Material(
      color: Colors.white,
      shape: const CircleBorder(),
      elevation: 3,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => _mover(direcao),
        child: SizedBox(
          width: 40,
          height: 40,
          child: Icon(icone, color: roxo, size: 26),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final repetidos = [...widget.itens, ...widget.itens, ...widget.itens];
    return LayoutBuilder(builder: (context, caixa) {
      // Cartão central inteiro, com uma espiada dos lados e espaço p/ setas.
      final largura = widget.larguraItem < caixa.maxWidth - 64
          ? widget.larguraItem
          : caixa.maxWidth - 64;
      _larguraAtual = largura;
      return Listener(
        onPointerDown: (_) => _segurando = true,
        onPointerUp: (_) => _segurando = false,
        onPointerCancel: (_) => _segurando = false,
        child: SizedBox(
          height: widget.altura,
          child: Stack(alignment: Alignment.center, children: [
            ListView.builder(
              controller: _ctrl,
              scrollDirection: Axis.horizontal,
              physics: const NeverScrollableScrollPhysics(),
              padding:
                  EdgeInsets.symmetric(horizontal: (caixa.maxWidth - largura) / 2),
              itemCount: repetidos.length,
              itemBuilder: (_, i) =>
                  SizedBox(width: largura, child: repetidos[i]),
            ),
            Positioned(
                left: 0, child: _seta(Icons.chevron_left, -1)),
            Positioned(
                right: 0, child: _seta(Icons.chevron_right, 1)),
          ]),
        ),
      );
    });
  }
}

// ---------- página inicial ----------

const categorias = <(String, String)>[
  ('Moda feminina', 'cel-moda-feminina.webp'),
  ('Moda masculina', 'cel-moda-masculina.webp'),
  ('Calçados', 'cel-calcados.webp'),
  ('Beleza', 'cel-beleza.webp'),
  ('Perfumaria', 'cel-perfumaria.webp'),
  ('Mercado', 'cel-mercado.webp'),
  ('Lanches', 'cel-lanches.webp'),
  ('Eletrônicos', 'cel-eletronicos.webp'),
  ('Casa e decoração', 'cel-casa-decoracao.webp'),
  ('Moda infantil', 'cel-moda-infantil.webp'),
  ('Esportes', 'cel-esportes.webp'),
  ('Pet shop', 'cel-pet-shop.webp'),
  ('Papelaria', 'cel-papelaria.webp'),
  ('Farmácia', 'cel-farmacia.webp'),
  ('Joias e bijuterias', 'cel-joias-bijuterias.webp'),
  ('Bolsas e acessórios', 'cel-bolsas-acessorios.webp'),
  ('Móveis', 'cel-moveis.webp'),
  ('Autopeças', 'cel-autopecas.webp'),
  ('Floricultura', 'cel-floricultura.webp'),
  ('Ótica', 'cel-otica.webp'),
];

class PaginaInicial extends StatelessWidget {
  const PaginaInicial({super.key});

  @override
  Widget build(BuildContext context) {
    final chaveDemo = GlobalKey();
    final chavePlanos = GlobalKey();
    void irPara(GlobalKey chave) {
      final ctx = chave.currentContext;
      if (ctx != null) {
        Scrollable.ensureVisible(ctx,
            duration: const Duration(milliseconds: 600),
            curve: Curves.easeInOut);
      }
    }
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          // Abertura roxa: logo + nome (sem menu), título, Ver Demo, celulares.
          Container(
            width: double.infinity,
            color: roxo,
            padding: const EdgeInsets.fromLTRB(24, 20, 24, 0),
            child: Center(
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 1100),
                child: Column(children: [
                  const Align(
                      alignment: Alignment.centerLeft, child: LogoNome()),
                  const SizedBox(height: 24),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                    decoration: BoxDecoration(
                        color: roxoEscuro,
                        borderRadius: BorderRadius.circular(30)),
                    child: const Text('Shopping online de lojas',
                        style: TextStyle(color: verdeAgua, fontSize: 15)),
                  ),
                  const SizedBox(height: 18),
                  const Text.rich(
                    TextSpan(children: [
                      TextSpan(text: 'Tenha uma '),
                      TextSpan(
                          text: 'loja profissional',
                          style: TextStyle(color: verdeAgua)),
                      TextSpan(text: ' para apresentar seus produtos e '),
                      TextSpan(
                          text: 'aumente suas vendas.',
                          style: TextStyle(color: verdeAgua)),
                    ]),
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.w800,
                        height: 1.15),
                  ),
                  const SizedBox(height: 16),
                  const Row(mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.check_circle, color: verdeAgua, size: 20),
                        SizedBox(width: 8),
                        Text('Sem taxas ou comissões',
                            style:
                                TextStyle(color: Colors.white, fontSize: 17)),
                      ]),
                  const SizedBox(height: 22),
                  BotaoLaranja('Ver Demo', () => irPara(chaveDemo)),
                  const SizedBox(height: 30),
                  // Igual ao modelo: foto realista de dois celulares
                  // inclinados (WhatsApp à esquerda, loja à direita),
                  // aparelhos inteiros, sem caixa/limite cortando.
                  LayoutBuilder(builder: (context, constraints) {
                    final largura = constraints.maxWidth > 640
                        ? 640.0
                        : constraints.maxWidth;
                    return Image.asset(
                      'assets/hero-celulares.png',
                      width: largura,
                      fit: BoxFit.contain,
                    );
                  }),
                  const SizedBox(height: 28),
                ]),
              ),
            ),
          ),

          // Demonstração
          secao(
            fundo: Colors.white,
            filho: Column(key: chaveDemo, children: [
              tituloSecao('Veja na prática como a Belíssima Shopping funciona:'),
              const SizedBox(height: 12),
              const Text(
                  'Sua loja dentro do shopping, vendendo pelo WhatsApp. Toque no botão e veja, logo abaixo, as lojas de diversos segmentos que já vendem com a Belíssima Shopping.',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17)),
            ]),
          ),

          // Faixa segmentos + carrossel de lojas-modelo
          secao(
            fundo: roxo,
            filho: Column(children: [
              tituloSecao(
                  'Clientes de diversos segmentos, em todos os lugares do país!',
                  cor: Colors.white),
              const SizedBox(height: 18),
              BotaoLaranja('Crie seu catálogo', () => irPara(chavePlanos)),
              const SizedBox(height: 26),
              CarrosselLoop(
                altura: 330,
                larguraItem: 260,
                itens: [
                  _cardLoja('assets/cat-moda.webp', 'Moda',
                      'Maria Bonita Modas',
                      'Modelo de loja de moda: vitrine com fotos, destaques e pedido no WhatsApp.'),
                  _cardLoja('assets/cat-beleza.jpg', 'Beleza',
                      'Essência Perfumaria',
                      'Modelo de loja de beleza: perfumes e maquiagens organizados por categoria.'),
                  _cardLoja('assets/cat-lanches.jpg', 'Lanches',
                      'Sabor da Praça Lanches',
                      'Modelo de lanchonete: cardápio na vitrine e pedido direto no WhatsApp.'),
                  _cardLoja('assets/cat-calcados.jpg', 'Calçados',
                      'Passo Certo Calçados',
                      'Modelo de loja de calçados: tênis, sandálias e sapatos em destaque.'),
                  _cardLoja('assets/cat-mercado.jpg', 'Mercado',
                      'Mercadinho Sobral',
                      'Modelo de mercado: as compras do dia a dia em uma vitrine só.'),
                  _cardLoja('assets/cat-casa.jpg', 'Casa',
                      'Casa Bela Decorações',
                      'Modelo de loja de casa: utilidades e decoração com a cara da loja.'),
                ],
              ),
            ]),
          ),

          // 20 modelos de categorias
          secao(
            fundo: Colors.white,
            filho: Column(children: [
              tituloSecao('Veja como a sua loja pode ficar'),
              const SizedBox(height: 10),
              const Text(
                  'Tem um modelo de vitrine para cada segmento. Encontre o seu:',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17)),
              const SizedBox(height: 24),
              CarrosselLoop(
                altura: 520,
                larguraItem: 250,
                itens: [
                  for (final c in categorias)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Column(children: [
                        Expanded(
                            child: Image.asset('assets/celulares/${c.$2}',
                                fit: BoxFit.contain)),
                        const SizedBox(height: 10),
                        Text(c.$1,
                            style: const TextStyle(
                                color: roxo,
                                fontSize: 17,
                                fontWeight: FontWeight.bold)),
                      ]),
                    ),
                ],
              ),
            ]),
          ),

          // Entenda como te ajuda a vender 1-2-3
          secao(
            fundo: Colors.white,
            filho: Column(children: [
              tituloSecao('Entenda como a Belíssima Shopping te ajuda a vender!'),
              const SizedBox(height: 24),
              LayoutBuilder(builder: (context, caixa) {
                final passos = [
                  _passo('1', 'O cliente vê seu link nas redes sociais'),
                  _passo('2',
                      'Ele acessa sua loja virtual e escolhe os produtos com facilidade'),
                  _passo('3',
                      'Os pedidos chegam de forma organizada no seu WhatsApp'),
                ];
                if (caixa.maxWidth > 720) {
                  return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        for (final p in passos) Expanded(child: p),
                      ]);
                }
                return Column(children: passos);
              }),
              const SizedBox(height: 6),
              BotaoLaranja('Crie seu catálogo', () => irPara(chavePlanos)),
              const SizedBox(height: 42),
              // Igual ao modelo: celulares realistas inteiros inclinados
              // sobre círculo lilás, card Instagram atrás no centro.
              LayoutBuilder(builder: (context, caixa) {
                final largura = caixa.maxWidth > 680 ? 680.0 : caixa.maxWidth;
                return Image.asset('assets/entenda-celulares.jpg',
                    width: largura, fit: BoxFit.contain);
              }),
            ]),
          ),

          // Vitrine online
          secao(
            fundo: lilasClaro,
            filho: Column(children: [
              tituloSecao('Crie sua vitrine online e agilize suas vendas!'),
              const SizedBox(height: 20),
              LayoutBuilder(builder: (context, caixa) {
                final texto = Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                          'Com a Belíssima Shopping, você exibe seus produtos online e integra facilmente ao WhatsApp e à sacolinha do Instagram.',
                          style: TextStyle(fontSize: 17)),
                      const SizedBox(height: 18),
                      _check(
                          'Integre seu catálogo à sacolinha do Instagram e exponha seus produtos sem taxas ou comissões.'),
                      _check(
                          'Crie sua vitrine online em 5 minutos e comece a vender de forma simples e organizada.'),
                      _check(
                          'Receba seu pedido organizado no WhatsApp e esqueça PDF, respostas repetidas e conversas perdidas.'),
                      const SizedBox(height: 10),
                      BotaoLaranja('Crie seu catálogo', () => irPara(chavePlanos)),
                    ]);
                final foto = ClipRRect(
                  borderRadius: BorderRadius.circular(20),
                  child: Image.asset('assets/mulher-celular-cafe.jpg',
                      height: 380, width: 320, fit: BoxFit.cover),
                );
                if (caixa.maxWidth > 760) {
                  return Row(
                      crossAxisAlignment: CrossAxisAlignment.center,
                      children: [
                        Expanded(child: texto),
                        const SizedBox(width: 36),
                        foto,
                      ]);
                }
                return Column(children: [
                  texto,
                  const SizedBox(height: 22),
                  Center(child: foto),
                ]);
              }),
            ]),
          ),

          // Sacolinha Instagram: degradê roxo → rosa cobrindo a
          // SEÇÃO INTEIRA de ponta a ponta, igual ao modelo
          // (sem retângulo atrás dos celulares, sem sacola).
          Container(
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                colors: [
                  Color(0xFF441559),
                  Color(0xFF7A1E7A),
                  Color(0xFFC22E8A),
                  Color(0xFFE03A8C),
                ],
                stops: [0, 0.45, 0.8, 1],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            padding: const EdgeInsets.fromLTRB(0, 50, 0, 0),
            child: Column(children: [
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 20),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 1100),
                    child: Column(children: [
                      tituloSecao(
                          'Integre seu catálogo à sacolinha do Instagram!',
                          cor: Colors.white),
                      const SizedBox(height: 14),
                      const Text(
                          'A Belíssima Shopping pode ser integrada à ferramenta de compras do Instagram, mas os benefícios do nosso catálogo não param por aí...',
                          textAlign: TextAlign.center,
                          style:
                              TextStyle(color: Colors.white, fontSize: 17)),
                      const SizedBox(height: 20),
                      BotaoLaranja(
                          'Crie seu catálogo', () => irPara(chavePlanos)),
                    ]),
                  ),
                ),
              ),
              const SizedBox(height: 36),
              // Celulares com fundo transparente sobre o mesmo
              // degradê, grandes, cortados embaixo na borda da seção.
              LayoutBuilder(builder: (context, caixa) {
                final largura =
                    caixa.maxWidth > 760 ? 760.0 : caixa.maxWidth;
                return Image.asset('assets/instagram-celulares.png',
                    width: largura, fit: BoxFit.contain);
              }),
            ]),
          ),

          // Planos
          secao(
            fundo: roxoEscuro,
            filho: Column(key: chavePlanos, children: [
              tituloSecao('Conheça nossos planos para atacado ou varejo',
                  cor: Colors.white),
              const SizedBox(height: 8),
              const Text('Catálogo online de produtos',
                  style: TextStyle(color: Colors.white70, fontSize: 17)),
              const SizedBox(height: 28),
              _plano(
                nome: 'Plano Professional',
                subtitulo: 'Sem taxas ou custos extras',
                incluidos: const [
                  'Receba seus pedidos ilimitados no WhatsApp',
                  'Integre com a sua loja do Instagram',
                  'Disponibilize informações detalhadas do produto de forma automática',
                  'Gerencie os pedidos pelo celular ou computador',
                  'Monte o seu catálogo pronto em poucos minutos',
                  'Integre com Google Analytics e Pixel do Facebook',
                  'Produtos ilimitados',
                  'Controle de estoque',
                  'Variação de Produto',
                  'Cupom de desconto',
                  '3 fotos por produtos',
                ],
                excluidos: const [
                  'Grade de produtos',
                  'Vídeos (Reels, Youtube e Vimeo)',
                  'Número adicional',
                  'Múltiplas categorias para produtos',
                  'Edição de pedidos',
                  'Notificador de pedidos',
                ],
              ),
              const SizedBox(height: 28),
              _plano(
                nome: 'Plano Premium',
                subtitulo: 'Mais recursos e funcionalidades',
                selo: 'O favorito de +60% das empresas',
                incluidos: const [
                  'Receba seus pedidos ilimitados no WhatsApp',
                  'Integre com a sua loja do Instagram',
                  'Disponibilize informações detalhadas do produto de forma automática',
                  'Gerencie os pedidos pelo celular ou computador',
                  'Monte o seu catálogo pronto em poucos minutos',
                  'Integre com Google Analytics e Pixel do Facebook',
                  'Produtos ilimitados',
                  'Controle de estoque',
                  'Variação de Produto',
                  'Cupom de desconto',
                  'Fotos ilimitadas',
                  'Grade de produtos',
                  'Vídeos (Reels, Youtube e Vimeo)',
                  'Número adicional',
                  'Múltiplas categorias para produtos',
                  'Edição de pedidos',
                  'Notificador de pedidos',
                ],
                excluidos: const [],
              ),
              const SizedBox(height: 32),
              // Garantia
              Center(
                  child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 640),
                child: Container(
                width: double.infinity,
                padding: const EdgeInsets.all(24),
                decoration: BoxDecoration(
                    color: lilasClaro,
                    borderRadius: BorderRadius.circular(20)),
                child: const Column(children: [
                  CircleAvatar(
                      radius: 30,
                      backgroundColor: roxo,
                      child: Icon(Icons.check, color: Colors.white, size: 32)),
                  SizedBox(height: 14),
                  Text('Garantia de 7 dias!',
                      style: TextStyle(
                          color: roxo,
                          fontSize: 26,
                          fontWeight: FontWeight.w800)),
                  SizedBox(height: 10),
                  Text(
                      'Se por algum motivo você desistir de vender mais com a nossa plataforma, nós reembolsamos o valor integralmente.',
                      textAlign: TextAlign.center,
                      style: TextStyle(fontSize: 16)),
                ]),
                ),
              )),
              const SizedBox(height: 20),
              GestureDetector(
                onTap: () =>
                    abrirWhats('Olá! Fiquei com dúvidas sobre a Belíssima Shopping.'),
                child: const Text.rich(
                  TextSpan(children: [
                    TextSpan(text: 'Ficou com dúvidas? '),
                    TextSpan(
                        text: 'Fale conosco!',
                        style: TextStyle(
                            decoration: TextDecoration.underline,
                            fontWeight: FontWeight.bold)),
                  ]),
                  style: TextStyle(color: Colors.white, fontSize: 17),
                ),
              ),
            ]),
          ),

          // Depoimentos
          secao(
            fundo: Colors.white,
            filho: Column(children: [
              tituloSecao('+5000 lojistas'),
              const SizedBox(height: 6),
              const Text('já garantiram seus catálogos online de vendas!',
                  style: TextStyle(fontSize: 17)),
              const SizedBox(height: 24),
              CarrosselLoop(
                altura: 430,
                larguraItem: 340,
                itens: [
                  _depoimento('Camila Braga', 'Braga Mesa Posta',
                      'O apoio da Belíssima Shopping, que é uma plataforma simples, super simples de usar, qualquer pessoa consegue usar a Belíssima Shopping e é assim num dia só se consegue abrir o seu negócio. Em uma madrugada eu cadastrei tudo. Peguei todas as fotos dos meus produtos e fui cadastrando, é muito rápido, é muito prático. O custo-benefício é super bom, é bem acessível!'),
                  _depoimento('Milena Andrade', 'Lena Bijoux',
                      'Eu fiz uma Live e vou ter que dar esse parabéns, o suporte de vocês ajudou em tudo, super rápido. Eu conheci a Belíssima Shopping pela sacolinha do Instagram. Quando eu vi o vídeo de apresentação eu fiquei apaixonada pela facilidade, como explicava tudo tão prático, rápido — é tudo que uma empreendedora precisa.'),
                  _depoimento('Adriano Fontes', 'Atacadão da Construção',
                      'Vale a pena, foi o investimento que eu fiz no início da pandemia e vou renovar. A atenção de vocês faz toda diferença! Dá para ver que é uma empresa séria e idônea no trabalho, que traz uma solução com o suporte que faz toda a diferença.'),
                ],
              ),
            ]),
          ),

          // FAQ
          secao(
            fundo: roxo,
            filho: Column(children: [
              tituloSecao('Dúvidas frequentes', cor: Colors.white),
              const SizedBox(height: 20),
              for (final f in faqPrincipal)
                _faqItem(f.$1, f.$2,
                    escuro: true,
                    textoLink: f.$1.startsWith('Vocês possuem parcerias')
                        ? ' Quero ser um afiliado!'
                        : null,
                    aoTocarLink: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => const PaginaAfiliado()))),
            ]),
          ),

          _rodape(context),
        ]),
      ),
    );
  }

  Widget _cardLoja(String img, String cat, String nome, String desc) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Container(
        decoration: BoxDecoration(
            color: Colors.white, borderRadius: BorderRadius.circular(18)),
        clipBehavior: Clip.antiAlias,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Image.asset(img, height: 140, width: double.infinity,
              fit: BoxFit.cover),
          Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(cat,
                      style: const TextStyle(
                          color: verdeAgua, fontWeight: FontWeight.bold)),
                  Text(nome,
                      style: const TextStyle(
                          color: roxo,
                          fontSize: 18,
                          fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  Text(desc, style: const TextStyle(fontSize: 14)),
                ]),
          ),
        ]),
      ),
    );
  }

  Widget _passo(String n, String texto) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
      child: Column(children: [
        CircleAvatar(
            radius: 34,
            backgroundColor: lilasClaro,
            child: Text(n,
                style: const TextStyle(
                    color: roxo, fontSize: 30, fontWeight: FontWeight.w800))),
        const SizedBox(height: 12),
        Text(texto,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w600)),
      ]),
    );
  }

  Widget _check(String texto) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.check_circle, color: verdeAgua),
        const SizedBox(width: 10),
        Expanded(child: Text(texto, style: const TextStyle(fontSize: 16))),
      ]),
    );
  }

  Widget _plano({
    required String nome,
    required String subtitulo,
    String? selo,
    required List<String> incluidos,
    required List<String> excluidos,
  }) {
    return Center(
        child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 640),
      child: Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(20)),
      child: Column(children: [
        if (selo != null) ...[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
            decoration: BoxDecoration(
                color: verdeAgua, borderRadius: BorderRadius.circular(30)),
            child: Text(selo,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold)),
          ),
          const SizedBox(height: 14),
        ],
        Text(nome,
            style: const TextStyle(
                color: roxo, fontSize: 26, fontWeight: FontWeight.w800)),
        Text(subtitulo, style: const TextStyle(fontSize: 16)),
        const SizedBox(height: 18),
        for (final i in incluidos)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              const Icon(Icons.check_circle, color: verdeAgua, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(i, style: const TextStyle(fontSize: 15))),
            ]),
          ),
        for (final e in excluidos)
          Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: Row(children: [
              const Icon(Icons.check_circle, color: Colors.pink, size: 20),
              const SizedBox(width: 10),
              Expanded(
                  child: Text(e,
                      style: const TextStyle(
                          fontSize: 15,
                          color: Colors.grey,
                          decoration: TextDecoration.lineThrough))),
            ]),
          ),
        const SizedBox(height: 16),
        const Text('Valor do plano', style: TextStyle(fontSize: 15)),
        const Text('Consulte',
            style: TextStyle(
                color: roxo, fontSize: 34, fontWeight: FontWeight.w800)),
        const Text('valores e condições ao contratar o plano'),
        const SizedBox(height: 18),
        BotaoLaranja(
            'Comece agora',
            () => abrirWhats(
                'Olá! Quero começar com o $nome da Belíssima Shopping. Pode me passar valores e condições?')),
      ]),
      ),
        ));
  }

  Widget _depoimento(String nome, String loja, String texto) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 10),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
            color: lilasClaro, borderRadius: BorderRadius.circular(20)),
        child: Column(children: [
          const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            Icon(Icons.star, color: Colors.amber),
            Icon(Icons.star, color: Colors.amber),
            Icon(Icons.star, color: Colors.amber),
            Icon(Icons.star, color: Colors.amber),
            Icon(Icons.star, color: Colors.amber),
          ]),
          const SizedBox(height: 14),
          Expanded(
              child: Text('“$texto”',
                  style: const TextStyle(fontSize: 15, height: 1.4))),
          const SizedBox(height: 14),
          CircleAvatar(
              backgroundColor: roxo,
              child: Text(nome[0],
                  style: const TextStyle(color: Colors.white))),
          const SizedBox(height: 8),
          Text(nome, style: const TextStyle(fontWeight: FontWeight.bold)),
          Text(loja),
        ]),
      ),
    );
  }
}

Widget _faqItem(String pergunta, String resposta,
    {bool escuro = false, String? textoLink, VoidCallback? aoTocarLink}) {
  final corTexto = escuro ? Colors.white : Colors.black;
  return Center(
    child: ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 860),
      child: Column(children: [
        Theme(
          data: ThemeData(dividerColor: Colors.transparent),
          child: ExpansionTile(
            tilePadding: const EdgeInsets.symmetric(horizontal: 8),
            childrenPadding: EdgeInsets.zero,
            iconColor: verdeAgua,
            collapsedIconColor: verdeAgua,
            title: Text(pergunta,
                style: TextStyle(
                    color: corTexto,
                    fontSize: 16,
                    fontWeight: FontWeight.bold)),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(8, 0, 8, 16),
                child: Align(
                    alignment: Alignment.centerLeft,
                    child: textoLink == null
                        ? Text(resposta, style: TextStyle(color: corTexto))
                        : Text.rich(TextSpan(children: [
                            TextSpan(
                                text: resposta,
                                style: TextStyle(color: corTexto)),
                            TextSpan(
                                text: textoLink,
                                style: const TextStyle(
                                    color: verdeAgua,
                                    fontWeight: FontWeight.bold,
                                    decoration: TextDecoration.underline),
                                recognizer: TapGestureRecognizer()
                                  ..onTap = aoTocarLink),
                          ]))),
              ),
            ],
          ),
        ),
        Divider(
            height: 1,
            color: escuro ? Colors.white24 : Colors.black12),
      ]),
    ),
  );
}

Widget _rodape(BuildContext context, {bool claro = false}) {
  final fundo = claro ? Colors.white : roxo;
  final cor = claro ? Colors.black : Colors.white;
  return Container(
    width: double.infinity,
    color: fundo,
    padding: const EdgeInsets.symmetric(vertical: 28, horizontal: 20),
    child: Column(children: [
      Text('Copyright © 2026 | Belíssima Shopping',
          style: TextStyle(color: cor)),
      const SizedBox(height: 8),
      GestureDetector(
        onTap: () => abrirWhats('Olá! Vim pelo site da Belíssima Shopping.'),
        child: Text(
            claro
                ? 'Fale conosco via WhatsApp (88) 99404-5274'
                : 'Fale conosco via WhatsApp',
            style: TextStyle(color: cor)),
      ),
      const SizedBox(height: 8),
      GestureDetector(
        onTap: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const PaginaTermos())),
        child: const Text('Termos de Uso e Políticas de Privacidade',
            style: TextStyle(
                color: verdeAgua, decoration: TextDecoration.underline)),
      ),
    ]),
  );
}

const faqPrincipal = <(String, String)>[
  ('Qual a forma de pagamento?',
      'Você pode pagar com cartão de crédito em até 12x ou PIX.'),
  ('Como irei receber os meus pedidos?',
      'Seus pedidos serão enviados para o WhatsApp do seu negócio.'),
  ('Precisa instalar algum aplicativo?',
      'Não, você consegue acessar por celular ou computador sem necessidade de baixar aplicativo.'),
  ('A Belíssima Shopping é um aplicativo?',
      'Não, seus clientes irão ter acesso aos seus produtos através de um site personalizado da sua loja dentro da Belíssima Shopping.'),
  ('Posso ter um endereço minhaloja.com.br?',
      'Sim, você pode registrar seu domínio e redirecionar para a Belíssima Shopping.'),
  ('Posso ter a sacolinha do Instagram?',
      'Sim, ajudamos você com um super tutorial demonstrando passo a passo como habilitar a função de vendas do Instagram, assim você consegue com que seus seguidores e clientes comprem seus produtos sem sair da rede social e impulsionar suas vendas!'),
  ('Serve para qualquer tipo de negócio?',
      'Sim, a Belíssima Shopping é para qualquer tipo de negócio como: lojas de roupas, serviços, produtos, imobiliárias e muitos outros.'),
  ('Como posso solicitar o cancelamento?',
      'O cancelamento com reembolso é no prazo de 7 dias após a contratação do plano, após esse período realizamos somente o cancelamento do serviço sem cobrança de multa. Para planos parcelados em cartão após o prazo de 7 dias se não houver cancelamento de contrato dentro desse prazo, não é mais possível cancelar as parcelas futuras. Sendo assim, a cobrança continua até final de contrato.'),
  ('Vocês possuem parcerias com agências ou afiliados?',
      'Sim, Participe do nosso programa de Afiliados, divulgue a Belíssima Shopping e aumente seus rendimentos hoje mesmo.'),
];

// ---------- página de afiliado ----------

class PaginaAfiliado extends StatefulWidget {
  const PaginaAfiliado({super.key});
  @override
  State<PaginaAfiliado> createState() => _PaginaAfiliadoState();
}

class _PaginaAfiliadoState extends State<PaginaAfiliado> {
  final _formKey = GlobalKey<FormState>();
  final _chaveForm = GlobalKey();
  final _nome = TextEditingController();
  final _email = TextEditingController();
  final _telefone = TextEditingController();
  String? _estado;
  bool _enviando = false;

  static const estados = [
    'Acre', 'Alagoas', 'Amapá', 'Amazonas', 'Bahia', 'Ceará',
    'Distrito Federal', 'Espírito Santo', 'Goiás', 'Maranhão',
    'Mato Grosso', 'Mato Grosso do Sul', 'Minas Gerais', 'Pará',
    'Paraíba', 'Paraná', 'Pernambuco', 'Piauí', 'Rio de Janeiro',
    'Rio Grande do Norte', 'Rio Grande do Sul', 'Rondônia', 'Roraima',
    'Santa Catarina', 'São Paulo', 'Sergipe', 'Tocantins',
  ];

  void _irParaFormulario() {
    final ctx = _chaveForm.currentContext;
    if (ctx != null) {
      Scrollable.ensureVisible(ctx,
          duration: const Duration(milliseconds: 600));
    }
  }

  // Salva no Firestore (coleção belissima_afiliados) via REST.
  // Se o Firebase ainda não estiver configurado (lib/config.dart),
  // cai para o WhatsApp, como no site atual. Retorna true se salvou no banco.
  Future<bool> _salvarNoBanco() async {
    if (!FirebaseConfig.configurado) return false;
    final url = Uri.parse(
        'https://firestore.googleapis.com/v1/projects/${FirebaseConfig.projectId}'
        '/databases/(default)/documents/${FirebaseConfig.colecaoAfiliados}'
        '?key=${FirebaseConfig.apiKey}');
    final corpo = jsonEncode({
      'fields': {
        'nome': {'stringValue': _nome.text.trim()},
        'email': {'stringValue': _email.text.trim()},
        'telefone': {'stringValue': _telefone.text.trim()},
        'estado': {'stringValue': _estado ?? ''},
        'origem': {'stringValue': 'site-flutter'},
        'criadoEm': {
          'timestampValue': DateTime.now().toUtc().toIso8601String()
        },
      }
    });
    try {
      final r = await http
          .post(url,
              headers: {'Content-Type': 'application/json'}, body: corpo)
          .timeout(const Duration(seconds: 15));
      return r.statusCode >= 200 && r.statusCode < 300;
    } catch (_) {
      return false;
    }
  }

  Future<void> _cadastrar() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    setState(() => _enviando = true);
    final salvou = await _salvarNoBanco();
    if (!mounted) return;
    setState(() => _enviando = false);
    final msg = 'Olá! Quero ser afiliado da Belíssima Shopping.\n'
        'Nome: ${_nome.text.trim()}\n'
        'Email: ${_email.text.trim()}\n'
        'Telefone/WhatsApp: ${_telefone.text.trim()}\n'
        'Estado: ${_estado ?? ''}';
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(salvou
            ? 'Cadastro salvo! Conclua o processo pelo WhatsApp.'
            : 'Abrindo o WhatsApp para concluir seu cadastro.')));
    await abrirWhats(msg);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          secao(
            fundo: Colors.white,
            filho: Column(children: [
              const Align(
                  alignment: Alignment.centerLeft,
                  child: LogoNome(claro: false)),
              const SizedBox(height: 24),
              const Text.rich(
                TextSpan(children: [
                  TextSpan(text: 'Seja um afiliado\ne aumente seus\n'),
                  TextSpan(
                      text: 'rendimentos', style: TextStyle(color: verdeAgua)),
                  TextSpan(text: '\nhoje mesmo'),
                ]),
                textAlign: TextAlign.center,
                style: TextStyle(
                    color: roxo, fontSize: 36, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 18),
              const Text(
                  'Se tornando um afiliado e parceiro da Belíssima Shopping, você ajuda lojistas de todo o Brasil a vender online e ainda ganha por isso!',
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 17)),
              const SizedBox(height: 22),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
                decoration: BoxDecoration(
                    color: const Color(0xFFF2F2F2),
                    borderRadius: BorderRadius.circular(16)),
                child: const Text('Indicou  >  Lojista comprou  >  Você ganhou!',
                    style:
                        TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
              ),
              const SizedBox(height: 22),
              BotaoLaranja('Quero começar a lucrar', _irParaFormulario,
                  cor: const Color(0xFFFFB300)),
              const SizedBox(height: 36),
              // Igual à referência: loja à esquerda, venda realizada
              // no celular verde à direita, inteiros.
              const ParCelulares(
                telaA: TelaLojaAfiliado(),
                telaB: TelaVenda(),
                claro: true,
              ),
            ]),
          ),
          secao(
            fundo: Colors.white,
            filho: Column(children: [
              tituloSecao('Você recebe até\n25% por indicação\na cada venda!'),
              const SizedBox(height: 14),
              const Text('Entenda como funciona a nossa afiliação:',
                  style: TextStyle(fontSize: 17)),
              const SizedBox(height: 24),
              _cardPasso(Icons.assignment, 'Faça seu cadastro',
                  'Faça um pré-cadastro clicando ',
                  linkTexto: 'aqui',
                  textoDepoisLink:
                      ', preencha os dados necessários e conclua o processo via WhatsApp.',
                  aoTocar: _irParaFormulario),
              _cardPasso(Icons.mark_email_read, 'Receba a confirmação',
                  'Enviamos as informações por e-mail e WhatsApp e você também pode verificar o seu link de divulgação no painel do WhatsApp.'),
              _cardPasso(Icons.attach_money, 'Divulgue e comece a lucrar',
                  'Em posse do seu link, é hora de divulgar que você é um afiliado através do WhatsApp, das principais redes sociais e do seu ciclo de amigos, família e trabalho.'),
            ]),
          ),
          secao(
            fundo: roxo,
            filho: Column(children: [
              tituloSecao('E mais!', cor: Colors.white),
              const SizedBox(height: 16),
              const Text(
                  'Seu perfil será analisado e você poderá ser selecionado para se tornar um parceiro premium, indicado para montar nossas lojas e oferecer outros serviços com ganhos de até 100%.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              const Text(
                  'Você pode participar de campanhas se quiser ter acesso a bônus, brindes, pontos e mais lucros!',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: verdeAgua, fontSize: 17)),
            ]),
          ),
          secao(
            fundo: Colors.white,
            filho: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  tituloSecao('Conheça a Belíssima Shopping!'),
                  const SizedBox(height: 16),
                  const Text(
                      'Nascemos com o propósito de ajudar lojistas a vender online de um jeito fácil, sem burocracias ou taxas e com pedidos que chegam diretamente no WhatsApp de um jeito simples e organizado. A nossa plataforma de vendas permite que empreendedores controlem seus pedidos, seu estoque de produtos, seu processo de vendas e muito mais!',
                      style: TextStyle(fontSize: 17)),
                  const SizedBox(height: 22),
                  _stat('+4', 'anos de mercado'),
                  _stat('5', 'países alcançados'),
                  _stat('+4500', 'lojistas atendidos'),
                  const SizedBox(height: 26),
                  const _CelularNotebook(),
                ]),
          ),
          // Formulário de afiliado (salva no banco de dados)
          secao(
            fundo: lilasClaro,
            filho: Column(key: _chaveForm, children: [
              tituloSecao('Cadastre-se agora e seja um afiliado'),
              const SizedBox(height: 24),
              Form(
                key: _formKey,
                child: Column(children: [
                  _campo(_nome, 'Nome completo', 'Digite seu nome'),
                  _campo(_email, 'Email', 'Digite seu email',
                      teclado: TextInputType.emailAddress,
                      validador: (v) =>
                          (v == null || !v.contains('@'))
                              ? 'Digite um email válido'
                              : null),
                  _campo(_telefone, 'Telefone/WhatsApp',
                      'Digite seu telefone',
                      teclado: TextInputType.phone),
                  Padding(
                    padding: const EdgeInsets.only(bottom: 16),
                    child: DropdownButtonFormField<String>(
                      initialValue: _estado,
                      decoration: const InputDecoration(
                          labelText: 'Estado',
                          border: OutlineInputBorder(),
                          filled: true,
                          fillColor: Colors.white),
                      hint: const Text('Selecionar...'),
                      items: [
                        for (final e in estados)
                          DropdownMenuItem(value: e, child: Text(e))
                      ],
                      onChanged: (v) => setState(() => _estado = v),
                      validator: (v) =>
                          v == null ? 'Selecione seu estado' : null,
                    ),
                  ),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _enviando ? null : _cadastrar,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: verdeAgua,
                        foregroundColor: Colors.white,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(30)),
                      ),
                      child: Text(_enviando ? 'Enviando...' : 'Cadastre-se',
                          style: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold)),
                    ),
                  ),
                ]),
              ),
            ]),
          ),
          secao(
            fundo: roxo,
            filho: Column(children: [
              tituloSecao('Dúvidas frequentes', cor: Colors.white),
              const SizedBox(height: 20),
              for (final f in faqAfiliado)
                _faqItem(f.$1, f.$2, escuro: true),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: () => Navigator.of(context).pop(),
                child: const Text('Voltar para a página inicial',
                    style: TextStyle(
                        color: Colors.white,
                        decoration: TextDecoration.underline)),
              ),
            ]),
          ),
          _rodape(context, claro: true),
        ]),
      ),
    );
  }

  Widget _campo(TextEditingController c, String label, String hint,
      {TextInputType? teclado, String? Function(String?)? validador}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: TextFormField(
        controller: c,
        keyboardType: teclado,
        decoration: InputDecoration(
            labelText: label,
            hintText: hint,
            border: const OutlineInputBorder(),
            filled: true,
            fillColor: Colors.white),
        validator: validador ??
            (v) => (v == null || v.trim().isEmpty) ? 'Preencha este campo' : null,
      ),
    );
  }

  Widget _cardPasso(IconData icone, String titulo, String texto,
      {VoidCallback? aoTocar, String? linkTexto, String? textoDepoisLink}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 18),
      child: GestureDetector(
        onTap: aoTocar,
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(22),
          decoration: BoxDecoration(
              color: lilasClaro, borderRadius: BorderRadius.circular(20)),
          child: Column(children: [
            CircleAvatar(
                radius: 30,
                backgroundColor: Colors.white,
                child: Icon(icone, color: verdeAgua, size: 30)),
            const SizedBox(height: 14),
            Text(titulo,
                style: const TextStyle(
                    color: roxo, fontSize: 20, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            linkTexto == null
                ? Text(texto,
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16))
                : Text.rich(
                    TextSpan(children: [
                      TextSpan(text: texto),
                      TextSpan(
                          text: linkTexto,
                          style: const TextStyle(
                              color: verdeAgua,
                              fontWeight: FontWeight.bold,
                              decoration: TextDecoration.underline),
                          recognizer: TapGestureRecognizer()
                            ..onTap = aoTocar),
                      TextSpan(text: textoDepoisLink ?? ''),
                    ]),
                    textAlign: TextAlign.center,
                    style: const TextStyle(fontSize: 16)),
          ]),
        ),
      ),
    );
  }

  Widget _stat(String numero, String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Row(children: [
        const Icon(Icons.check_circle, color: verdeAgua),
        const SizedBox(width: 12),
        Text(numero,
            style: const TextStyle(
                color: roxo, fontSize: 28, fontWeight: FontWeight.w800)),
        const SizedBox(width: 10),
        Text(label, style: const TextStyle(fontSize: 17)),
      ]),
    );
  }
}

// Celular inclinado ao lado de notebook, igual ao modelo (Conheça).
class _CelularNotebook extends StatelessWidget {
  const _CelularNotebook();
  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(builder: (context, caixa) {
      final largura = caixa.maxWidth > 640 ? 640.0 : caixa.maxWidth;
      return Center(
        child: SizedBox(
          width: largura,
          height: largura * 0.62,
          child: Stack(clipBehavior: Clip.none, children: [
            // notebook
            Positioned(
              right: 0,
              top: largura * 0.06,
              child: Column(children: [
                Container(
                  width: largura * 0.68,
                  height: largura * 0.44,
                  decoration: BoxDecoration(
                    color: const Color(0xFF2B2B33),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  padding: const EdgeInsets.all(10),
                  child: Container(
                    decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(8)),
                    child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          ClipOval(
                              child: Image.asset('assets/logo-redonda.png',
                                  width: 74, height: 74, fit: BoxFit.cover)),
                          const SizedBox(height: 10),
                          const Text('Belíssima Shopping',
                              style: TextStyle(
                                  color: roxo,
                                  fontWeight: FontWeight.w800,
                                  fontSize: 17)),
                          const SizedBox(height: 4),
                          const Text('Sua loja vendendo online',
                              style: TextStyle(
                                  color: Color(0xFF6B5A73), fontSize: 12.5)),
                        ]),
                  ),
                ),
                Container(
                  width: largura * 0.74,
                  height: 12,
                  decoration: const BoxDecoration(
                    color: Color(0xFF3A3A44),
                    borderRadius:
                        BorderRadius.vertical(bottom: Radius.circular(10)),
                  ),
                ),
              ]),
            ),
            // celular inclinado na frente, à esquerda
            Positioned(
              left: largura * 0.02,
              bottom: 0,
              child: Transform.rotate(
                angle: -0.10,
                child: Image.asset(
                    'assets/celulares/cel-moda-feminina.webp',
                    width: largura * 0.34,
                    fit: BoxFit.contain),
              ),
            ),
          ]),
        ),
      );
    });
  }
}


const faqAfiliado = <(String, String)>[
  ('O que é um Afiliado?',
      'O afiliado Belíssima Shopping pode ganhar dinheiro apenas divulgando produtos na internet. Toda venda realizada através dessa divulgação é atribuída ao afiliado e, após o faturamento, gera uma comissão!'),
  ('Preciso ter empresa registrada para ser afiliado?',
      'Não, você pode realizar o cadastro como pessoa física, informando seu CPF.'),
  ('O que é necessário para participar do programa de afiliados?',
      'É necessário ter uma conta bancária, nada mais que isso!'),
  ('Como funcionam os comissionamentos?',
      'Você recebe até 25% sobre a venda de planos pagos.'),
  ('Como acompanhar minhas comissões?',
      'Você pode acompanhar as comissões em sua área de afiliado, dentro da plataforma WhatsApp.'),
  ('Preciso estar associado a um plano pago para participar do sistema de afiliados?',
      'Não, você não precisa estar associado a um plano pago.'),
];

// ---------- termos ----------

class PaginaTermos extends StatelessWidget {
  const PaginaTermos({super.key});
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        child: Column(children: [
          secao(
            fundo: lilasClaro,
            filho: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: const Text('← Voltar para a página inicial',
                        style: TextStyle(
                            color: roxo,
                            decoration: TextDecoration.underline)),
                  ),
                  const SizedBox(height: 24),
                  tituloSecao('Termos e Condições de Uso – Belíssima Shopping'),
                  const SizedBox(height: 8),
                  const Center(child: Text('Versão 1.0 – dezembro/2026')),
                  const SizedBox(height: 20),
                  const Text(textoTermos,
                      style: TextStyle(fontSize: 15, height: 1.5)),
                ]),
          ),
          _rodape(context),
        ]),
      ),
    );
  }
}
