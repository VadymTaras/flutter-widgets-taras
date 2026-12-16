import '../models/product.dart';
import '../models/user.dart';

const double kPadding = 16;
const double kRadius = 14;
const Duration kFast = Duration(milliseconds: 180);

const demoUser = User(
  name: 'Вадим Тарас',
  email: 'v.taras@example.com',
  role: 'Студент, група аІк43',
);

const demoProducts = <Product>[
  Product(id: 'p1', title: 'Механічна клавіатура', description: 'Hot-swap, лінійні перемикачі', price: 2499, colorSeed: 0),
  Product(id: 'p2', title: 'Бездротова миша', description: '8000 DPI, до 70 годин', price: 1199, colorSeed: 1),
  Product(id: 'p3', title: 'Монітор 27"', description: 'IPS, 144 Гц, USB-C', price: 9800, colorSeed: 2),
  Product(id: 'p4', title: 'Навушники', description: 'Закриті, шумопоглинання', price: 3350, colorSeed: 3),
  Product(id: 'p5', title: 'Веб-камера', description: 'Full HD, автофокус', price: 1450, colorSeed: 4),
  Product(id: 'p6', title: 'Док-станція USB-C', description: 'HDMI, Ethernet, 100 Вт', price: 2100, colorSeed: 5),
];
