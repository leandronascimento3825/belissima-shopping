// Celulares desenhados igual à referência (versão Muse do site):
// aparelho escuro inclinado, tela com loja/WhatsApp/Instagram/venda.
// Medidas em "px de design" da referência (celular 288, tela 520 de altura),
// escaladas para caber na largura disponível sem cortar o meio.
import 'dart:math' as math;

import 'package:flutter/material.dart';

const _roxo = Color(0xFF441559);
const _roxoEscuro = Color(0xFF350F45);
const _tinta = Color(0xFF2E0D3F);
const _tintaSuave = Color(0xFF6B5A73);
const _linha = Color(0xFFE3D9F2);
const _dourado = Color(0xFFD4A017);

double _rad(double graus) => graus * math.pi / 180;

/// Par de celulares inclinados e sobrepostos, como na referência.
/// [alturaVisivel] corta a parte de baixo (hero/Instagram); sem ela,
/// os celulares aparecem inteiros (afiliado).
class ParCelulares extends StatelessWidget {
  final Widget telaA;
  final Widget telaB;
  final double larguraA;
  final double larguraB;
  final double alturaTela;
  final double rotA;
  final double rotB;
  final double topoA;
  final double topoB;
  final double sobreposicao;
  final double? alturaVisivel;
  final bool claro; // aparelho branco (página de afiliado)

  const ParCelulares({
    super.key,
    required this.telaA,
    required this.telaB,
    this.larguraA = 288,
    this.larguraB = 288,
    this.alturaTela = 520,
    this.rotA = -6,
    this.rotB = 5,
    this.topoA = 26,
    this.topoB = 0,
    this.sobreposicao = 30,
    this.alturaVisivel,
    this.claro = false,
  });

  @override
  Widget build(BuildContext context) {
    final alturaAparelho = alturaTela + 22; // padding 11 em cima/embaixo
    final larguraTotal = larguraA + larguraB - sobreposicao;
    final alturaTotal = alturaVisivel ??
        math.max(topoA, topoB) + alturaAparelho + 30;
    return LayoutBuilder(builder: (context, caixa) {
      final escala = math.min(1.0, caixa.maxWidth / larguraTotal);
      return SizedBox(
        width: larguraTotal * escala,
        height: alturaTotal * escala,
        child: FittedBox(
          fit: BoxFit.fill,
          child: SizedBox(
            width: larguraTotal,
            height: alturaTotal,
            child: Stack(clipBehavior: Clip.hardEdge, children: [
              Positioned(
                left: 0,
                top: topoA,
                child: Transform.rotate(
                  angle: _rad(rotA),
                  child: _Aparelho(
                      largura: larguraA,
                      alturaTela: alturaTela,
                      claro: claro,
                      tela: telaA),
                ),
              ),
              Positioned(
                left: larguraA - sobreposicao,
                top: topoB,
                child: Transform.rotate(
                  angle: _rad(rotB),
                  child: _Aparelho(
                      largura: larguraB,
                      alturaTela: alturaTela,
                      claro: claro,
                      tela: telaB),
                ),
              ),
            ]),
          ),
        ),
      );
    });
  }
}

class _Aparelho extends StatelessWidget {
  final double largura;
  final double alturaTela;
  final Widget tela;
  final bool claro;
  const _Aparelho(
      {required this.largura,
      required this.alturaTela,
      required this.tela,
      this.claro = false});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: largura,
      padding: const EdgeInsets.all(11),
      decoration: BoxDecoration(
        color: claro ? Colors.white : const Color(0xFF1A051F),
        borderRadius: BorderRadius.circular(42),
        border: Border.all(
            color: claro ? const Color(0xFFD9D2E8) : _roxoEscuro),
        boxShadow: [
          BoxShadow(
              color: claro
                  ? const Color(0x33441559)
                  : const Color(0x802A0A38),
              blurRadius: 64,
              offset: const Offset(0, 36)),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(32),
        child: Container(
          height: alturaTela,
          color: const Color(0xFFF6F2FB),
          child: Column(children: [
            // notch
            Container(
              width: 92,
              height: 21,
              decoration: const BoxDecoration(
                color: Color(0xFF1A051F),
                borderRadius:
                    BorderRadius.vertical(bottom: Radius.circular(13)),
              ),
              alignment: Alignment.center,
              child: Container(
                width: 9,
                height: 9,
                decoration: const BoxDecoration(
                    color: Color(0xFF2C3550), shape: BoxShape.circle),
              ),
            ),
            Expanded(child: tela),
          ]),
        ),
      ),
    );
  }
}

Widget _avatar(String letra, {Color fundo = _dourado, Color cor = _tinta}) {
  return Container(
    width: 38,
    height: 38,
    decoration: BoxDecoration(color: fundo, shape: BoxShape.circle),
    alignment: Alignment.center,
    child: Text(letra,
        style: TextStyle(
            color: cor, fontWeight: FontWeight.w700, fontSize: 17)),
  );
}

// ---------- tela: pedido no WhatsApp ----------
class TelaWhatsApp extends StatelessWidget {
  final bool varianteEntenda;
  const TelaWhatsApp({super.key, this.varianteEntenda = false});

  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Container(
        color: const Color(0xFF075E54),
        padding: const EdgeInsets.fromLTRB(13, 12, 13, 12),
        child: Row(children: [
          _avatar('C', fundo: Colors.white, cor: const Color(0xFF075E54)),
          const SizedBox(width: 9),
          const Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text('Cliente — Ana Paula',
                style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 15)),
            Text('online',
                style: TextStyle(color: Color(0xFFBFE8D8), fontSize: 11.5)),
          ]),
        ]),
      ),
      Expanded(
        child: Container(
          color: const Color(0xFFECE5DD),
          padding: const EdgeInsets.fromLTRB(10, 12, 10, 12),
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Center(
                  child: Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                    decoration: BoxDecoration(
                        color: const Color(0xFFFDF3C6),
                        borderRadius: BorderRadius.circular(8)),
                    child: const Text('Hoje',
                        style: TextStyle(
                            color: Color(0xFF5C5320),
                            fontSize: 11,
                            fontWeight: FontWeight.w600)),
                  ),
                ),
                const SizedBox(height: 8),
                _bolha(
                  recebida: true,
                  filho: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                            varianteEntenda
                                ? 'Novo Pedido'
                                : 'Novo pedido — Belíssima Shopping',
                            style: const TextStyle(
                                fontWeight: FontWeight.w700,
                                color: _roxo,
                                fontSize: 13)),
                        const SizedBox(height: 6),
                        const Divider(
                            height: 1, color: Color(0xFFD8D2C4)),
                        const SizedBox(height: 6),
                        _linhaPedido(
                            varianteEntenda
                                ? 'Vestido floral · Tam. M'
                                : 'Vestido floral · M',
                            varianteEntenda ? 'Qtd: 1' : '1x'),
                        _linhaPedido(
                            'Kit perfumaria', varianteEntenda ? 'Qtd: 1' : '1x'),
                        _linhaPedido('Entrega',
                            varianteEntenda ? 'Retirada' : 'a combinar'),
                        if (varianteEntenda)
                          _linhaPedido('Pagamento', 'Cartão de crédito',
                              negrito: true),
                        const Align(
                            alignment: Alignment.centerRight,
                            child: Text('10:02',
                                style: TextStyle(
                                    color: Color(0xFF7A7A6D), fontSize: 10))),
                      ]),
                ),
                const SizedBox(height: 8),
                if (!varianteEntenda) ...[
                  _bolha(
                      recebida: true,
                      texto:
                          'Oi! Fiz o pedido pela sua loja no shopping 😊',
                      hora: '10:02'),
                  const SizedBox(height: 8),
                  _bolha(
                      recebida: false,
                      texto: 'Pedido recebido! Já separo pra você 👍',
                      hora: '10:05 ✓✓'),
                  const SizedBox(height: 8),
                  _bolha(
                      recebida: false,
                      texto: 'Prefere retirar na loja ou receber em casa?',
                      hora: '10:05 ✓✓'),
                ] else ...[
                  _bolha(
                      recebida: false,
                      texto:
                          'Obrigado por adquirir nossos produtos! Seu pedido estará disponível em 30 minutos, ok?',
                      hora: '10:05 ✓✓'),
                  const SizedBox(height: 8),
                  _bolha(recebida: true, texto: 'Ótimo!!! 😊', hora: '10:06'),
                ],
              ]),
        ),
      ),
      Container(
        color: const Color(0xFFECE5DD),
        padding: const EdgeInsets.fromLTRB(10, 0, 10, 12),
        child: Container(
          padding: const EdgeInsets.fromLTRB(14, 6, 6, 6),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(999)),
          child: Row(children: [
            const Expanded(
                child: Text('Mensagem',
                    style: TextStyle(color: Color(0xFF8A8A8A), fontSize: 13))),
            Container(
              width: 26,
              height: 26,
              decoration: const BoxDecoration(
                  color: Color(0xFF25D366), shape: BoxShape.circle),
              child: const Icon(Icons.send, color: Colors.white, size: 13),
            ),
          ]),
        ),
      ),
    ]);
  }

  Widget _linhaPedido(String a, String b, {bool negrito = false}) {
    final estilo = TextStyle(
        fontSize: 12.5,
        color: _tinta,
        fontWeight: negrito ? FontWeight.w700 : FontWeight.normal);
    return Padding(
      padding: const EdgeInsets.only(bottom: 2),
      child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [Text(a, style: estilo), Text(b, style: estilo)]),
    );
  }

  Widget _bolha(
      {required bool recebida, String? texto, String? hora, Widget? filho}) {
    return Align(
      alignment: recebida ? Alignment.centerLeft : Alignment.centerRight,
      child: Container(
        constraints: const BoxConstraints(maxWidth: 215),
        padding: const EdgeInsets.fromLTRB(10, 8, 10, 8),
        decoration: BoxDecoration(
          color: recebida ? Colors.white : const Color(0xFFDCF8C6),
          borderRadius: BorderRadius.circular(10),
          boxShadow: const [
            BoxShadow(color: Color(0x14000000), blurRadius: 1)
          ],
        ),
        child: filho ??
            Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text(texto!,
                  style: const TextStyle(fontSize: 12.5, color: _tinta, height: 1.45)),
              Align(
                  alignment: Alignment.centerRight,
                  child: Text(hora!,
                      style: const TextStyle(
                          color: Color(0xFF7A7A6D), fontSize: 10))),
            ]),
      ),
    );
  }
}

// ---------- tela: a loja (Maria Bonita Modas) ----------
class TelaLoja extends StatelessWidget {
  final bool comDestaque;
  const TelaLoja({super.key, this.comDestaque = false});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Container(
        padding: const EdgeInsets.fromLTRB(14, 13, 14, 12),
        decoration: const BoxDecoration(
          gradient: LinearGradient(
              colors: [_roxo, Color(0xFF2A0A38)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight),
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Row(children: [
            _avatar('M'),
            const SizedBox(width: 9),
            const Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Maria Bonita Modas',
                      style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w700,
                          fontSize: 15)),
                  Text('MODA · SOBRAL',
                      style: TextStyle(
                          color: Color(0xFFE8C874),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          letterSpacing: 1)),
                ]),
          ]),
          const SizedBox(height: 8),
          const Text('Moda feminina com novidades toda semana.',
              style: TextStyle(color: Color(0xFFE7DCF5), fontSize: 12)),
        ]),
      ),
      Container(
        margin: const EdgeInsets.fromLTRB(11, 10, 11, 0),
        padding: const EdgeInsets.symmetric(horizontal: 13, vertical: 7),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _linha),
            borderRadius: BorderRadius.circular(999)),
        child: const Row(children: [
          Expanded(
              child: Text('Buscar produto…',
                  style: TextStyle(color: Color(0xFF9A8FB5), fontSize: 12))),
          Icon(Icons.search, size: 14, color: Color(0xFF9A8FB5)),
        ]),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(11, 9, 11, 0),
        child: Wrap(spacing: 6, runSpacing: 6, children: [
          _chip(comDestaque ? 'Categorias' : 'Destaques', ligado: true),
          _chip('Moda'),
          _chip('Beleza'),
          _chip('Calçados'),
        ]),
      ),
      if (comDestaque)
        const Padding(
          padding: EdgeInsets.fromLTRB(11, 11, 11, 0),
          child: Text('PRODUTOS EM DESTAQUE',
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.2,
                  fontSize: 11,
                  color: _tinta)),
        ),
      Padding(
        padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
        child: _gradeProdutos(),
      ),
      const Spacer(),
      Container(
        margin: const EdgeInsets.fromLTRB(11, 0, 11, 12),
        padding: const EdgeInsets.symmetric(vertical: 10),
        decoration: BoxDecoration(
            color: const Color(0xFF25D366),
            borderRadius: BorderRadius.circular(999)),
        child: const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(Icons.chat, color: Colors.white, size: 16),
          SizedBox(width: 7),
          Text('Pedir no WhatsApp',
              style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.w700,
                  fontSize: 13.5)),
        ]),
      ),
    ]);
  }

  Widget _chip(String texto, {bool ligado = false}) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 3),
      decoration: BoxDecoration(
        color: ligado ? _roxo : Colors.white,
        border: Border.all(color: ligado ? _roxo : _linha),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(texto,
          style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: ligado ? Colors.white : _roxo)),
    );
  }
}

Widget _gradeProdutos() {
  const produtos = [
    ('assets/cat-moda.webp', 'Vestido floral'),
    ('assets/cat-beleza.jpg', 'Kit perfumaria'),
    ('assets/cat-calcados.jpg', 'Tênis casual'),
    ('assets/cat-casa.jpg', 'Kit decoração'),
  ];
  return GridView.count(
    crossAxisCount: 2,
    shrinkWrap: true,
    physics: const NeverScrollableScrollPhysics(),
    mainAxisSpacing: 8,
    crossAxisSpacing: 8,
    childAspectRatio: 0.98,
    children: [
      for (final (img, nome) in produtos)
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: _linha),
            borderRadius: BorderRadius.circular(11),
          ),
          clipBehavior: Clip.antiAlias,
          child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(
                    child: Image.asset(img, fit: BoxFit.cover)),
                Padding(
                  padding: const EdgeInsets.fromLTRB(8, 5, 8, 2),
                  child: Text(nome,
                      style: const TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                          color: _tinta)),
                ),
                Container(
                  margin: const EdgeInsets.fromLTRB(8, 0, 8, 7),
                  padding: const EdgeInsets.symmetric(vertical: 3),
                  decoration: BoxDecoration(
                      color: const Color(0xFFE8F8EE),
                      borderRadius: BorderRadius.circular(6)),
                  child: const Text('Comprar',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                          color: Color(0xFF128C4A),
                          fontSize: 11,
                          fontWeight: FontWeight.w700)),
                ),
              ]),
        ),
    ],
  );
}

// ---------- tela: produto no Instagram (sacolinha, celular de trás) ----------
class TelaInstagram extends StatelessWidget {
  const TelaInstagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      color: Colors.white,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(12, 11, 12, 9),
          child: Row(children: [
            const Icon(Icons.chevron_left, size: 18, color: _tinta),
            const SizedBox(width: 8),
            Container(
              width: 28,
              height: 28,
              decoration:
                  const BoxDecoration(color: _dourado, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const Text('C',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 13, color: _tinta)),
            ),
            const SizedBox(width: 8),
            const Expanded(
                child: Text('casabeladecoracoes',
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: _tinta))),
            const Text('•••',
                style: TextStyle(color: _tintaSuave, letterSpacing: 1.5)),
          ]),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 11),
          child: Row(children: [
            Expanded(child: _caixaBusca('Categorias ▾')),
            const SizedBox(width: 6),
            _caixaBusca('Pesquisar'),
          ]),
        ),
        Container(
          margin: const EdgeInsets.fromLTRB(11, 11, 11, 0),
          decoration: BoxDecoration(borderRadius: BorderRadius.circular(10)),
          clipBehavior: Clip.antiAlias,
          child: Stack(children: [
            Image.asset('assets/cat-casa.jpg',
                height: 210, width: double.infinity, fit: BoxFit.cover),
            Positioned(
              left: 0,
              right: 0,
              bottom: 0,
              child: Container(
                color: const Color(0xB8140C22),
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
                child: const Text('Quadro decorativo para a sala',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: 11.5,
                        fontWeight: FontWeight.w600)),
              ),
            ),
          ]),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 10, 12, 0),
          child: Row(children: [
            Icon(Icons.favorite_border, size: 19, color: _tinta),
            SizedBox(width: 13),
            Icon(Icons.chat_bubble_outline, size: 19, color: _tinta),
            SizedBox(width: 13),
            Icon(Icons.send_outlined, size: 19, color: _tinta),
          ]),
        ),
        const Padding(
          padding: EdgeInsets.fromLTRB(12, 6, 12, 0),
          child: Text.rich(
            TextSpan(children: [
              TextSpan(
                  text: 'casabeladecoracoes ',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              TextSpan(
                  text:
                      'Viu no Instagram? Toque na sacolinha e veja o produto na loja dentro da Belíssima Shopping.'),
            ]),
            style: TextStyle(fontSize: 12, color: Color(0xFF4A2F55), height: 1.45),
          ),
        ),
      ]),
    );
  }

  Widget _caixaBusca(String texto) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: const Color(0xFFE0D6EF)),
          borderRadius: BorderRadius.circular(8)),
      child: Text(texto,
          style: const TextStyle(
              fontSize: 11, color: _tintaSuave, fontWeight: FontWeight.w500)),
    );
  }
}

// ---------- tela: loja da frente (sacolinha) ----------
class TelaLojaFrente extends StatelessWidget {
  const TelaLojaFrente({super.key});

  @override
  Widget build(BuildContext context) {
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(14, 11, 14, 2),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(Icons.menu, size: 19, color: _tinta),
              Icon(Icons.shopping_bag_outlined, size: 19, color: _tinta),
            ]),
      ),
      Center(
        child: Container(
          width: 86,
          height: 86,
          margin: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(
            color: _dourado,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFF0E4BB), width: 3),
          ),
          alignment: Alignment.center,
          child: const Text('M',
              style: TextStyle(
                  fontSize: 34, fontWeight: FontWeight.w700, color: _tinta)),
        ),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(12, 9, 12, 0),
        child: Text('Maria Bonita Modas',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontWeight: FontWeight.w700, fontSize: 16, color: _tinta)),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(16, 5, 16, 0),
        child: Text(
            'Moda feminina com novidades toda semana. Pedidos e encomendas pelo WhatsApp da loja.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 11.5, color: _tintaSuave, height: 1.45)),
      ),
      Container(
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFDDD2F0)),
            borderRadius: BorderRadius.circular(10)),
        child: const Text('Categorias',
            style: TextStyle(
                fontSize: 12.5, fontWeight: FontWeight.w600, color: _tinta)),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(11, 14, 11, 0),
        child: Text('PRODUTOS EM DESTAQUE',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                fontSize: 11,
                color: _tinta)),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(11, 10, 11, 10),
        child: _gradeProdutos(),
      ),
    ]);
  }
}

// ---------- telas do afiliado: loja + venda realizada ----------
class TelaLojaAfiliado extends StatelessWidget {
  const TelaLojaAfiliado({super.key});

  @override
  Widget build(BuildContext context) {
    const produtos = [
      (
        'assets/cat-casa.jpg',
        'Samsung J4 Plus',
        'Samsung J4 Plus 32gb Acompanha carregador película Capinha (...)'
      ),
      (
        'assets/cat-beleza.jpg',
        'MINI SYSTEM BLUETOOTH 50W DOTCELL DC-52170',
        'MINI SYSTEM BLUETOOTH 50W DOTCELL DC-52170 O Mini System (...)'
      ),
      (
        'assets/cat-calcados.jpg',
        'Caixa De Som Klimaster Lançamento 15w',
        'Potencia 15w RMS Bluetooth 5.0 Tempo de reprodução (...)'
      ),
    ];
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      const Padding(
        padding: EdgeInsets.fromLTRB(14, 11, 14, 2),
        child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Icon(Icons.menu, size: 19, color: _tinta),
              Icon(Icons.shopping_bag_outlined, size: 19, color: _tinta),
            ]),
      ),
      Center(
        child: Container(
          width: 86,
          height: 86,
          margin: const EdgeInsets.only(top: 12),
          decoration: BoxDecoration(
            color: _roxo,
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFE6E0F7), width: 3),
          ),
          alignment: Alignment.center,
          child: const Icon(Icons.shopping_bag_outlined,
              color: Colors.white, size: 42),
        ),
      ),
      const SizedBox(height: 10),
      _linhaInfo(Icons.lock_outline, 'Pedido mínimo de R\$ 50,00'),
      _linhaInfo(Icons.local_shipping_outlined,
          'Entrega Grátis em pedidos a partir de R\$ 100,00'),
      _linhaInfo(null, 'Entregas em canoas, apenas 10,00'),
      Container(
        margin: const EdgeInsets.fromLTRB(12, 12, 12, 0),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        decoration: BoxDecoration(
            color: Colors.white,
            border: Border.all(color: const Color(0xFFDDD2F0)),
            borderRadius: BorderRadius.circular(10)),
        child: const Row(children: [
          Expanded(
              child: Text('Categorias',
                  style: TextStyle(
                      fontSize: 12.5,
                      fontWeight: FontWeight.w600,
                      color: _tinta))),
          Icon(Icons.keyboard_arrow_down, size: 15, color: _tintaSuave),
          SizedBox(width: 6),
          Icon(Icons.search, size: 14, color: _tintaSuave),
        ]),
      ),
      const Padding(
        padding: EdgeInsets.fromLTRB(11, 14, 11, 0),
        child: Text('PRODUTOS EM DESTAQUE',
            textAlign: TextAlign.center,
            style: TextStyle(
                fontWeight: FontWeight.w700,
                letterSpacing: 1.2,
                fontSize: 11,
                color: _tinta)),
      ),
      Padding(
        padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
        child: GridView.count(
          crossAxisCount: 3,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 6,
          crossAxisSpacing: 6,
          childAspectRatio: 0.52,
          children: [
            for (final (img, nome, desc) in produtos)
              Container(
                decoration: BoxDecoration(
                  color: Colors.white,
                  border: Border.all(color: _linha),
                  borderRadius: BorderRadius.circular(11),
                ),
                clipBehavior: Clip.antiAlias,
                child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Image.asset(img, height: 44, fit: BoxFit.cover),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(5, 4, 5, 1),
                        child: Text(nome,
                            style: const TextStyle(
                                fontWeight: FontWeight.w600,
                                fontSize: 9.5,
                                height: 1.3,
                                color: _tinta)),
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(5, 0, 5, 5),
                        child: Text(desc,
                            style: const TextStyle(
                                fontSize: 8.5,
                                color: _tintaSuave,
                                height: 1.35)),
                      ),
                    ]),
              ),
          ],
        ),
      ),
    ]);
  }

  Widget _linhaInfo(IconData? icone, String texto) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(14, 0, 14, 3),
      child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        if (icone != null) ...[
          Icon(icone, size: 12, color: _tintaSuave),
          const SizedBox(width: 5),
        ],
        Flexible(
          child: Text(texto,
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 11, color: Color(0xFF4A2F55), height: 1.4)),
        ),
      ]),
    );
  }
}

class TelaVenda extends StatelessWidget {
  const TelaVenda({super.key});

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        gradient: LinearGradient(
            colors: [Color(0xFF23CF62), Color(0xFF0EA968)],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter),
      ),
      padding: const EdgeInsets.fromLTRB(16, 20, 16, 16),
      child: Column(children: [
        const Text('Venda Realizada',
            style: TextStyle(
                color: Colors.white,
                fontSize: 17,
                fontWeight: FontWeight.w700)),
        const SizedBox(height: 3),
        const Text('Há 2 minutos',
            style: TextStyle(color: Color(0xE0FFFFFF), fontSize: 11.5)),
        const SizedBox(height: 12),
        const Text('R\$ 2.840,00',
            style: TextStyle(
                color: Colors.white,
                fontSize: 26,
                fontWeight: FontWeight.w800)),
        const SizedBox(height: 8),
        const Text('25 pessoas compraram seu produto Belíssima Shopping',
            textAlign: TextAlign.center,
            style: TextStyle(
                color: Colors.white,
                fontSize: 13.5,
                fontWeight: FontWeight.w600,
                height: 1.5)),
        const SizedBox(height: 14),
        const Icon(Icons.shopping_bag, color: Colors.white, size: 110),
        const Spacer(),
        Container(
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(999)),
          child: Row(mainAxisAlignment: MainAxisAlignment.end, children: [
            Container(
              width: 34,
              height: 34,
              decoration: const BoxDecoration(
                  color: Color(0xFFF4C542), shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const Text('\$',
                  style: TextStyle(
                      fontWeight: FontWeight.w800,
                      fontSize: 17,
                      color: Color(0xFF7A5A00))),
            ),
          ]),
        ),
      ]),
    );
  }
}

// ---------- card Instagram atrás dos celulares do "Entenda" ----------
class CardInstagram extends StatelessWidget {
  const CardInstagram({super.key});

  @override
  Widget build(BuildContext context) {
    return Transform.rotate(
      angle: _rad(-1.5),
      child: Container(
        width: 312,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: const [
            BoxShadow(
                color: Color(0x2E441559), blurRadius: 36, offset: Offset(0, 16))
          ],
        ),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Row(children: [
            Icon(Icons.chevron_left, size: 16, color: _tinta),
            Expanded(
                child: Text('mariabonitamodas',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        fontWeight: FontWeight.w700,
                        fontSize: 13.5,
                        color: _tinta))),
            Text('•••', style: TextStyle(color: _tintaSuave, letterSpacing: 1.5)),
          ]),
          const SizedBox(height: 12),
          Row(children: [
            Container(
              width: 52,
              height: 52,
              decoration:
                  const BoxDecoration(color: _dourado, shape: BoxShape.circle),
              alignment: Alignment.center,
              child: const Text('M',
                  style: TextStyle(
                      fontWeight: FontWeight.w700, fontSize: 21, color: _tinta)),
            ),
            const SizedBox(width: 14),
            const Expanded(
              child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    _Stat('128', 'posts'),
                    _Stat('2.431', 'seguidores'),
                    _Stat('96', 'seguindo'),
                  ]),
            ),
          ]),
          const SizedBox(height: 10),
          const Text.rich(
            TextSpan(children: [
              TextSpan(
                  text: 'Maria Bonita Modas\n',
                  style: TextStyle(fontWeight: FontWeight.w700)),
              TextSpan(text: 'Moda feminina · Sobral — CE\n'),
              TextSpan(
                  text: 'Ver loja na Belíssima Shopping',
                  style: TextStyle(
                      color: Color(0xFF2B5EA7), fontWeight: FontWeight.w600)),
            ]),
            style: TextStyle(fontSize: 12, color: _tinta, height: 1.45),
          ),
        ]),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  final String numero;
  final String rotulo;
  const _Stat(this.numero, this.rotulo);
  @override
  Widget build(BuildContext context) {
    return Column(children: [
      Text(numero,
          style: const TextStyle(
              fontWeight: FontWeight.w700, fontSize: 14.5, color: _tinta)),
      Text(rotulo, style: const TextStyle(fontSize: 11, color: _tintaSuave)),
    ]);
  }
}
