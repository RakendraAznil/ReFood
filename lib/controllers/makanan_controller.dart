import 'package:flutter/material.dart';

import '../models/makanan_model.dart';
import 'tenant_catalog_controller.dart';

class MakananController extends ChangeNotifier {
  MakananController(this._tenantCatalog) {
    _tenantCatalog.addListener(_onCatalogChanged);
    _refresh(notify: false);
  }

  final TenantCatalogController _tenantCatalog;
  String _keyword = '';
  List<Makanan> _makananDitampilkan = <Makanan>[];

  List<Makanan> get daftarMakanan => _makananDitampilkan;

  void cariMakanan(String keyword) {
    _keyword = keyword.trim().toLowerCase();
    _refresh();
  }

  void _onCatalogChanged() => _refresh();

  void _refresh({bool notify = true}) {
    _makananDitampilkan = _tenantCatalog.foods
        .where((food) => food.name.toLowerCase().contains(_keyword))
        .map(
          (food) => Makanan(
            nama: food.name,
            kantin: food.storeName ?? 'Gerai ReFood',
            diskon: 0,
            stok: food.stock,
            hargaDiskon: food.price.toString(),
            hargaAsli: food.price.toString(),
            icon: Icons.fastfood,
            warnaBg: const Color(0xFFE8F8F0),
            gambarBytes: food.imageBytes,
          ),
        )
        .toList(growable: false);
    if (notify) notifyListeners();
  }

  @override
  void dispose() {
    _tenantCatalog.removeListener(_onCatalogChanged);
    super.dispose();
  }
}
