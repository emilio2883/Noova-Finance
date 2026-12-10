import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../data/models/retirement_holding.dart';
import '../../data/models/retirement_product.dart';
import '../../data/services/product_matcher.dart';
import 'retirement_providers.dart';

String _typeLabel(RetirementProductType t) => switch (t) {
      RetirementProductType.pjp => 'Plan de Jubilación Privada',
      RetirementProductType.rentaVitalicia => 'Renta vitalicia',
      RetirementProductType.fondoConservador => 'Fondo conservador',
      RetirementProductType.fondoBalanceado => 'Fondo balanceado',
      RetirementProductType.depositoPlazo => 'Depósito a plazo',
      RetirementProductType.cuentaAhorro => 'Cuenta de ahorros',
      RetirementProductType.etfInternacional => 'ETF internacional',
    };

String _liqLabel(RetirementLiquidity l) => switch (l) {
      RetirementLiquidity.muyBaja => 'Muy baja',
      RetirementLiquidity.baja => 'Baja',
      RetirementLiquidity.media => 'Media',
      RetirementLiquidity.alta => 'Alta',
      RetirementLiquidity.muyAlta => 'Muy alta',
    };

class ProductsScreen extends ConsumerStatefulWidget {
  const ProductsScreen({super.key});

  @override
  ConsumerState<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends ConsumerState<ProductsScreen> {
  RetirementHorizon _horizon = RetirementHorizon.largo;
  RiskTolerance _risk = RiskTolerance.media;
  LiquidityNeed _liq = LiquidityNeed.media;

  @override
  Widget build(BuildContext context) {
    final async = ref.watch(retirementProductsProvider);
    return Scaffold(
      appBar: AppBar(title: const Text('Comparador de productos')),
      body: async.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (e, _) => Center(child: Text('Error: $e')),
        data: (products) {
          final ranked = ProductMatcher.rank(products,
              horizonte: _horizon, riesgo: _risk, liquidez: _liq);
          return ListView(
            padding: const EdgeInsets.only(bottom: 24),
            children: [
              _filters(context),
              if (ranked.isNotEmpty) _best(context, ranked.first),
              for (var i = 0; i < ranked.length; i++)
                _productCard(context, ranked[i], best: i == 0),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(
                  'Datos indicativos del mercado panameño. No es una oferta ni asesoría personalizada.',
                  style: TextStyle(fontSize: 11),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _filters(BuildContext context) {
    return Card(
      margin: const EdgeInsets.all(8),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Column(
          children: [
            DropdownButtonFormField<RetirementHorizon>(
              key: const ValueKey('prod_horizon'),
              value: _horizon,
              isExpanded: true,
              decoration: const InputDecoration(labelText: 'Horizonte', isDense: true),
              items: const [
                DropdownMenuItem(value: RetirementHorizon.corto, child: Text('Corto (<3 años)')),
                DropdownMenuItem(value: RetirementHorizon.mediano, child: Text('Mediano (3–10 años)')),
                DropdownMenuItem(value: RetirementHorizon.largo, child: Text('Largo / retiro')),
              ],
              onChanged: (v) => setState(() => _horizon = v!),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<RiskTolerance>(
                    key: const ValueKey('prod_risk'),
                    value: _risk,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Riesgo', isDense: true),
                    items: const [
                      DropdownMenuItem(value: RiskTolerance.baja, child: Text('Baja')),
                      DropdownMenuItem(value: RiskTolerance.media, child: Text('Media')),
                      DropdownMenuItem(value: RiskTolerance.alta, child: Text('Alta')),
                    ],
                    onChanged: (v) => setState(() => _risk = v!),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: DropdownButtonFormField<LiquidityNeed>(
                    key: const ValueKey('prod_liquidity'),
                    value: _liq,
                    isExpanded: true,
                    decoration: const InputDecoration(labelText: 'Liquidez', isDense: true),
                    items: const [
                      DropdownMenuItem(value: LiquidityNeed.baja, child: Text('Baja')),
                      DropdownMenuItem(value: LiquidityNeed.media, child: Text('Media')),
                      DropdownMenuItem(value: LiquidityNeed.alta, child: Text('Alta')),
                    ],
                    onChanged: (v) => setState(() => _liq = v!),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _best(BuildContext context, ProductMatch match) {
    final c = context.app.colors;
    return Card(
      margin: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      color: c.primary.withValues(alpha: 0.08),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Icon(Icons.workspace_premium, color: c.primary),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('Mejor para ti (orientativo)',
                      style: TextStyle(fontWeight: FontWeight.w700)),
                  Text(match.product.nombre,
                      style: TextStyle(fontSize: 12, color: c.textSecondary)),
                ],
              ),
            ),
            Text('${match.score}/100',
                style: TextStyle(
                    fontWeight: FontWeight.bold, color: c.primary)),
          ],
        ),
      ),
    );
  }

  Widget _productCard(BuildContext context, ProductMatch match, {required bool best}) {
    final c = context.app.colors;
    final p = match.product;
    return Card(
      margin: const EdgeInsets.fromLTRB(8, 4, 8, 4),
      child: InkWell(
        onTap: () => _detail(context, p, match.score),
        borderRadius: context.app.radii.brMd,
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(p.nombre,
                        style: const TextStyle(
                            fontSize: 14, fontWeight: FontWeight.w700)),
                  ),
                  if (best)
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 6, vertical: 2),
                      decoration: BoxDecoration(
                          color: c.primary.withValues(alpha: 0.16),
                          borderRadius: context.app.radii.brSm),
                      child: Text('Mejor para ti',
                          style: TextStyle(fontSize: 9, color: c.primary)),
                    ),
                ],
              ),
              Text('${_typeLabel(p.tipo)} · ${p.proveedores}',
                  style: TextStyle(fontSize: 11, color: c.textSecondary)),
              const SizedBox(height: 6),
              Wrap(spacing: 10, runSpacing: 2, children: [
                Text('Retorno: ${p.retornoTexto}', style: const TextStyle(fontSize: 11)),
                Text('Comisión: ${p.comisionTexto}', style: const TextStyle(fontSize: 11)),
                Text('Riesgo: ${p.riesgo}/5', style: const TextStyle(fontSize: 11)),
                Text('Liquidez: ${_liqLabel(p.liquidez)}', style: const TextStyle(fontSize: 11)),
                if (p.beneficioFiscal)
                  Text('Fiscal: sí', style: TextStyle(fontSize: 11, color: c.success)),
              ]),
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: ClipRRect(
                      borderRadius: context.app.radii.brSm,
                      child: LinearProgressIndicator(
                        value: match.score / 100,
                        minHeight: 6,
                        backgroundColor: c.border,
                        valueColor: AlwaysStoppedAnimation(
                            best ? c.primary : c.secondary),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Text('${match.score}', style: const TextStyle(fontSize: 11)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _detail(BuildContext context, RetirementProduct p, int score) async {
    final c = context.app.colors;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (ctx) => Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(p.nombre,
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            Text('${_typeLabel(p.tipo)} · Compatibilidad $score/100',
                style: TextStyle(fontSize: 12, color: c.textSecondary)),
            const SizedBox(height: 12),
            _row('Proveedores', p.proveedores),
            _row('Retorno', p.retornoTexto),
            _row('Comisión', p.comisionTexto),
            _row('Riesgo', '${p.riesgo}/5'),
            _row('Liquidez', _liqLabel(p.liquidez)),
            _row('Beneficio fiscal', p.beneficioFiscalTexto),
            _row('Mínimo', p.minimoTexto),
            _row('Supervisor', p.supervisor),
            _row('Nota', p.nota),
            _row('Fuente / actualizado',
                '${p.fuenteUrl ?? "Datos indicativos"} · ${p.actualizadoEl.toIso8601String().substring(0, 10)}'),
            const SizedBox(height: 12),
            Text(
              'Datos indicativos: no constituyen una oferta, recomendación ni asesoría personalizada.',
              style: TextStyle(fontSize: 11, color: c.textSecondary),
            ),
            const SizedBox(height: 12),
            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const ValueKey('prod_mark_holding'),
                onPressed: () async {
                  final profile =
                      await ref.read(retirementProfileProvider.future);
                  final repo = await ref
                      .read(retirementHoldingRepoProvider.future);
                  await repo.insert(RetirementHolding(
                    profileId: profile?.id ?? 0,
                    productId: p.id,
                    saldoBps: 0,
                    notas: 'Marcado como contratado (seguimiento)',
                  ));
                  if (ctx.mounted) Navigator.pop(ctx);
                  if (context.mounted) {
                    ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                      content: const Text(
                          'Producto guardado para seguimiento (sin ejecutar compra).'),
                      action: SnackBarAction(
                        label: 'Ver seguimiento',
                        onPressed: () =>
                            context.push('/retirement/holdings'),
                      ),
                    ));
                  }
                },
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Marcar como contratado'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.only(bottom: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
                width: 100,
                child: Text(label,
                    style: const TextStyle(fontSize: 11, fontWeight: FontWeight.w600))),
            Expanded(child: Text(value, style: const TextStyle(fontSize: 11))),
          ],
        ),
      );
}
