import 'package:flutter_test/flutter_test.dart';
import 'package:machinetest/features/products/products.dart';

void main() {
  group('ProductModel', () {
    test('parses complete DummyJSON payload and computes original price', () {
      final model = ProductModel.fromJson({
        'id': 1,
        'title': 'Essence Mascara Lash Princess',
        'description': 'Volumizing mascara.',
        'category': 'beauty',
        'price': 9.99,
        'discountPercentage': 10.0,
        'rating': 4.5,
        'stock': 99,
        'brand': 'Essence',
        'sku': 'BEA-001',
        'weight': 4,
        'dimensions': {'width': 15.14, 'height': 13.08, 'depth': 22.99},
        'meta': {'barcode': '5784719087687'},
        'warrantyInformation': '1 week warranty',
        'shippingInformation': 'Ships in 3-5 days',
        'availabilityStatus': 'In Stock',
        'returnPolicy': 'No return policy',
        'minimumOrderQuantity': 2,
        'tags': ['beauty', 'mascara'],
        'thumbnail': 'https://example.com/thumb.webp',
        'images': ['https://example.com/1.webp', 'https://example.com/2.webp'],
        'reviews': [
          {
            'rating': 5,
            'comment': 'Great!',
            'reviewerName': 'Alex',
            'date': '2025-04-30',
          },
        ],
      });

      expect(model.id, 1);
      expect(model.brand, 'Essence');
      expect(model.formattedPrice, '\$9.99');
      expect(model.originalPrice, closeTo(11.10, 0.01));
      expect(model.formattedCategory, 'Beauty');
      expect(model.galleryImages.length, 2);
      expect(model.reviews.length, 1);
      expect(model.weight, 4);
      expect(model.dimensions?.formatted, '15.1 × 13.1 × 23.0 cm');
      expect(model.barcode, '5784719087687');

      final roundTrip = ProductModel.fromJson(model.toJson());
      expect(roundTrip, model);
    });

    test('falls back safely when optional brand or images are missing', () {
      final model = ProductModel.fromJson({
        'id': 7,
        'title': 'Fresh Apples',
        'description': 'Crisp apples.',
        'category': 'groceries',
        'price': 2.5,
        'rating': 4.2,
        'stock': 15,
        'thumbnail': 'https://example.com/apple.webp',
      });

      expect(model.brand, 'Unbranded');
      expect(model.galleryImages, ['https://example.com/apple.webp']);
      expect(model.discountPercentage, 0.0);
    });
  });
}
