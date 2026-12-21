import 'package:flutter_test/flutter_test.dart';
import 'package:noova_finance/data/models/category.dart';
import 'package:noova_finance/data/models/transaction.dart';
import 'package:noova_finance/features/voice/voice_parser.dart';

List<Category> cats() {
  Category c(int id, String name, TransactionType t) {
    final x = Category(name: name, type: t);
    x.id = id;
    return x;
  }

  return [
    c(1, 'Supermercado', TransactionType.expense),
    c(2, 'Gasolina', TransactionType.expense),
    c(3, 'Restaurante', TransactionType.expense),
    c(4, 'Gastos Médicos', TransactionType.expense),
    c(5, 'Salario', TransactionType.income),
    c(6, 'PANAPASS', TransactionType.expense),
    c(7, 'Otros Ingresos', TransactionType.income),
  ];
}

void main() {
  test('gasté 20.50 en supermercado', () {
    final d = parseVoice('gasté 20.50 en supermercado', cats())!;
    expect(d.type, TransactionType.expense);
    expect(d.amountBps, 205000);
    expect(d.categoryId, 1);
  });

  test('pagué 15 de gasolina ayer', () {
    final d = parseVoice('pagué 15 de gasolina ayer', cats())!;
    expect(d.type, TransactionType.expense);
    expect(d.amountBps, 150000);
    expect(d.categoryId, 2);
    expect(d.date.day, DateTime.now().subtract(const Duration(days: 1)).day);
  });

  test('compré café por 3,75', () {
    final d = parseVoice('compré café por 3,75', cats())!;
    expect(d.type, TransactionType.expense);
    expect(d.amountBps, 37500);
    expect(d.categoryId, 3);
  });

  test('recibí 2400 de salario', () {
    final d = parseVoice('recibí 2400 de salario', cats())!;
    expect(d.type, TransactionType.income);
    expect(d.amountBps, 24000000);
    expect(d.categoryId, 5);
  });

  test('gasto 12 panapass', () {
    final d = parseVoice('gasto 12 panapass', cats())!;
    expect(d.type, TransactionType.expense);
    expect(d.amountBps, 120000);
    expect(d.categoryId, 6);
  });

  test('ingreso 500 freelance', () {
    final d = parseVoice('ingreso 500 freelance', cats())!;
    expect(d.type, TransactionType.income);
    expect(d.amountBps, 5000000);
    expect(d.categoryId, 7);
  });

  test('sin monto -> null', () {
    expect(parseVoice('hola qué tal', cats()), isNull);
  });

  test('intent: crear categoria', () {
    final cmd = parseVoiceCommand('crear categoria Transporte', cats())!;
    expect(cmd.intent, VoiceIntent.category);
    expect(cmd.name, contains('transporte'));
  });

  test('intent: presupuesto supermercado 200', () {
    final cmd = parseVoiceCommand('presupuesto supermercado 200', cats())!;
    expect(cmd.intent, VoiceIntent.budget);
    expect(cmd.amountBps, 2000000);
    expect(cmd.name, contains('supermercado'));
  });

  test('intent: crear meta viaje 500', () {
    final cmd = parseVoiceCommand('crear meta viaje 500', cats())!;
    expect(cmd.intent, VoiceIntent.goal);
    expect(cmd.amountBps, 5000000);
    expect(cmd.name, contains('viaje'));
  });

  test('intent: suscripcion netflix 15', () {
    final cmd = parseVoiceCommand('suscripcion netflix 15', cats())!;
    expect(cmd.intent, VoiceIntent.subscription);
    expect(cmd.amountBps, 150000);
    expect(cmd.name, contains('netflix'));
  });

  test('decimal hablado "20 con 50"', () {
    final d = parseVoice('gasté 20 con 50 en supermercado', cats())!;
    expect(d.amountBps, 205000);
    expect(d.categoryId, 1);
  });

  test('decimal con moneda "20 dólares con 50 centavos"', () {
    final d = parseVoice('gasté 20 dólares con 50 centavos', cats())!;
    expect(d.amountBps, 205000);
  });

  test('decimal con coma de un dígito "20,5"', () {
    final d = parseVoice('pagué 20,5 de gasolina', cats())!;
    expect(d.amountBps, 205000);
    expect(d.categoryId, 2);
  });

  test('decimal "3 con 75"', () {
    final d = parseVoice('compré café por 3 con 75', cats())!;
    expect(d.amountBps, 37500);
    expect(d.categoryId, 3);
  });

  test('miles con coma "1,250" no se confunde con decimal', () {
    final d = parseVoice('pagué 1,250 de renta', cats())!;
    expect(d.amountBps, 12500000);
  });

  test('decimal en palabras "veinte con cincuenta"', () {
    final d = parseVoice('gasté veinte con cincuenta en restaurante', cats())!;
    expect(d.amountBps, 205000);
    expect(d.categoryId, 3);
  });
}
