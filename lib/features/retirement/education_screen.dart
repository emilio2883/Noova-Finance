import 'package:flutter/material.dart';

import 'package:noova_finance/theme/app_theme.dart';
import '../../core/utils/i18n_lite.dart';

class EducationScreen extends StatelessWidget {
  const EducationScreen({super.key});

  static const _cards = [
    ('Interés compuesto', 'El rendimiento también genera rendimiento con el tiempo. Empezar antes importa más que aportar mucho al final.'),
    ('Inflación', 'El dinero de hoy compra menos mañana. Por eso el simulador usa rendimiento real (rendimiento menos inflación).'),
    ('Comisiones', 'Una comisión anual reduce tu capital compuesto. En el motor, la comisión RESTA del rendimiento.'),
    ('Riesgo vs retorno', 'Mayor retorno esperado suele implicar más volatilidad. La tolerancia al riesgo debe reflejar tu horizonte.'),
    ('Renta vitalicia vs retiro programado', 'La renta vitalicia garantiza pagos de por vida; el retiro programado depende de cuánto dure tu capital.'),
    ('Deducción fiscal PJP', 'Los aportes a un PJP pueden deducir hasta el 10% del ingreso anual o US\$15,000, lo que reduce impuestos.'),
  ];

  static const _guide = [
    ('Capital proyectado', 'Lo que tendrías al retirarte con tus aportes y rendimiento.'),
    ('Capital necesario', 'Ingreso deseado anual dividido entre la tasa de retiro.'),
    ('Brecha', 'Diferencia entre el capital necesario y el proyectado.'),
    ('Aporte requerido', 'Aporte mensual extra para cerrar la brecha.'),
    ('Tasa de reemplazo', 'Ingreso estimado como porcentaje de tu ingreso actual.'),
    ('Readiness', 'Cobertura del objetivo (0–100). No es una probabilidad.'),
    ('Rendimiento nominal', 'Tasa antes de comisión e inflación.'),
    ('Rendimiento real', 'Rendimiento después de comisión e inflación.'),
    ('Comisión', 'Costo anual del producto o proveedor.'),
    ('Inflación', 'Aumento general de precios; reduce el poder de compra.'),
    ('Tasa de retiro', 'Porcentaje anual que retiras del capital (regla del 4% = 4%).'),
    ('PJP', 'Plan de Jubilación Privada con beneficio fiscal en Panamá.'),
  ];

  @override
  Widget build(BuildContext context) {
    final c = context.app.colors;
    return Scaffold(
      appBar: AppBar(title: Text(tr(context, 'Educación financiera', 'Financial education'))),
      body: ListView(
        padding: const EdgeInsets.all(12),
        children: [
          Text('Conceptos clave',
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.textSecondary)),
          const SizedBox(height: 8),
          for (final card in _cards)
            Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(Icons.lightbulb_outline, color: c.primary),
                title: Text(card.$1,
                    style: const TextStyle(fontWeight: FontWeight.w600)),
                subtitle: Text(card.$2, style: const TextStyle(fontSize: 12)),
              ),
            ),
          const SizedBox(height: 8),
          Text(tr(context, 'Guía rápida (12 conceptos)', 'Quick guide (12 concepts)'),
              style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                  color: c.textSecondary)),
          const SizedBox(height: 4),
          for (final e in _guide)
            ExpansionTile(
              tilePadding: const EdgeInsets.symmetric(horizontal: 8),
              childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              title: Text(e.$1, style: const TextStyle(fontSize: 13)),
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(e.$2,
                      style: TextStyle(fontSize: 12, color: c.textSecondary)),
                ),
              ],
            ),
        ],
      ),
    );
  }
}
