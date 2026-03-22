import 'package:flutter/material.dart';
import 'package:geocoding/geocoding.dart';
import 'package:geolocator/geolocator.dart';
import 'package:intl/intl.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../../ui/widgets/app_scaffold.dart';
import '../auth/auth_store.dart';
import '../inventory/inventory_store.dart';
import '../logistics/trucks_store.dart';
import 'reservations_page.dart';
import 'reservations_store.dart';
import '../../services/notifications_service.dart';

class ReservationCreatePage extends StatefulWidget {
  const ReservationCreatePage({super.key, required this.truck});

  final Truck truck;

  @override
  State<ReservationCreatePage> createState() => _ReservationCreatePageState();
}

class _InventoryItemTile extends StatelessWidget {
  const _InventoryItemTile({required this.item, required this.onAddPhoto, required this.onRemove});

  final ReservationInventoryItem item;
  final VoidCallback onAddPhoto;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      elevation: 0,
      color: theme.colorScheme.surfaceContainerHighest,
      child: ListTile(
        leading: Container(
          width: 44,
          height: 44,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            color: theme.colorScheme.primaryContainer,
          ),
          child: Icon(Icons.inventory_2_outlined, color: theme.colorScheme.onPrimaryContainer),
        ),
        title: Text(item.name),
        subtitle: Text(
          '${item.quantity} • ${item.photoPaths.isEmpty ? '0 photo' : '${item.photoPaths.length} photo(s)'}${item.description == null ? '' : '\n${item.description}'}',
        ),
        isThreeLine: item.description != null,
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              tooltip: 'Ajouter photo',
              onPressed: onAddPhoto,
              icon: const Icon(Icons.add_a_photo_outlined),
            ),
            IconButton(
              tooltip: 'Supprimer',
              onPressed: onRemove,
              icon: const Icon(Icons.delete_outline),
            ),
          ],
        ),
      ),
    );
  }
}

class _ReservationCreatePageState extends State<ReservationCreatePage> {
  DateTime _date = DateTime.now().add(const Duration(hours: 2));
  int _hours = 3;
  bool _quickRide = false;

  double? _pickupLat;
  double? _pickupLng;
  bool _locating = false;

  final List<ReservationInventoryItem> _inventory = [];
  final _itemName = TextEditingController();
  final _itemQty = TextEditingController(text: '1');
  final _itemDesc = TextEditingController();

  final _pickup = TextEditingController(text: 'Kinshasa - Gombe');
  final _dropoff = TextEditingController(text: 'Kinshasa - Limete');

  bool _loading = false;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _autofillPickupFromGps();
  }

  @override
  void dispose() {
    _itemName.dispose();
    _itemQty.dispose();
    _itemDesc.dispose();
    _pickup.dispose();
    _dropoff.dispose();
    super.dispose();
  }

  double get _total => widget.truck.pricePerHour * _hours;

  Future<void> _autofillPickupFromGps() async {
    setState(() => _locating = true);
    try {
      final enabled = await Geolocator.isLocationServiceEnabled();
      if (!enabled) return;

      var perm = await Geolocator.checkPermission();
      if (perm == LocationPermission.denied) {
        perm = await Geolocator.requestPermission();
      }
      if (perm == LocationPermission.denied || perm == LocationPermission.deniedForever) {
        return;
      }

      final pos = await Geolocator.getCurrentPosition();
      final places = await placemarkFromCoordinates(pos.latitude, pos.longitude);

      final place = places.isEmpty ? null : places.first;
      final parts = <String>[];
      if (place?.street != null && place!.street!.trim().isNotEmpty) parts.add(place.street!.trim());
      if (place?.subLocality != null && place!.subLocality!.trim().isNotEmpty) parts.add(place.subLocality!.trim());
      if (place?.locality != null && place!.locality!.trim().isNotEmpty) parts.add(place.locality!.trim());
      if (place?.administrativeArea != null && place!.administrativeArea!.trim().isNotEmpty) parts.add(place.administrativeArea!.trim());
      if (place?.country != null && place!.country!.trim().isNotEmpty) parts.add(place.country!.trim());

      final addr = parts.isEmpty ? 'Position actuelle' : parts.join(', ');
      if (!mounted) return;

      setState(() {
        _pickupLat = pos.latitude;
        _pickupLng = pos.longitude;
        _pickup.text = addr;
      });
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  void _clearInventory() {
    setState(() => _inventory.clear());
  }

  void _addItem() {
    final name = _itemName.text.trim();
    final qty = int.tryParse(_itemQty.text.trim()) ?? 1;
    final desc = _itemDesc.text.trim();
    if (name.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Nom de l\'objet requis.')));
      return;
    }

    setState(() {
      _inventory.insert(
        0,
        ReservationInventoryItem(
          name: name,
          quantity: qty <= 0 ? 1 : qty,
          description: desc.isEmpty ? null : desc,
          photoPaths: const [],
        ),
      );
      _itemName.clear();
      _itemQty.text = '1';
      _itemDesc.clear();
    });
  }

  Future<void> _addPhoto(int index) async {
    final x = await _picker.pickImage(source: ImageSource.camera, imageQuality: 85);
    if (x == null) return;
    if (!mounted) return;

    setState(() {
      final old = _inventory[index];
      _inventory[index] = ReservationInventoryItem(
        name: old.name,
        quantity: old.quantity,
        description: old.description,
        photoPaths: [x.path, ...old.photoPaths],
      );
    });
  }

  void _importFromCartons() {
    final inv = context.read<InventoryStore>();
    final items = <ReservationInventoryItem>[];

    for (final c in inv.cartons) {
      for (final it in c.items) {
        if (it.name.trim().isEmpty) continue;
        items.add(
          ReservationInventoryItem(
            name: it.name.trim(),
            quantity: it.quantity <= 0 ? 1 : it.quantity,
            description: it.location == null ? null : 'Pièce: ${it.location}',
            photoPaths: const [],
          ),
        );
      }
    }

    if (items.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Aucun objet trouvé dans les cartons.')));
      return;
    }

    setState(() {
      _inventory
        ..clear()
        ..addAll(items);
    });
  }

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _date,
      firstDate: DateTime.now().subtract(const Duration(days: 0)),
      lastDate: DateTime.now().add(const Duration(days: 365)),
    );
    if (d == null) return;

    if (!mounted) return;
    final t = await showTimePicker(context: context, initialTime: TimeOfDay.fromDateTime(_date));
    if (t == null) return;

    setState(() {
      _date = DateTime(d.year, d.month, d.day, t.hour, t.minute);
    });
  }

  Future<void> _confirm() async {
    final notifications = context.read<NotificationsService>();
    if (_pickup.text.trim().isEmpty || _dropoff.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Adresse départ/arrivée requise.')));
      return;
    }

    if (!_quickRide && _inventory.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Ajoute au moins 1 objet à l’inventaire avant de réserver.')));
      return;
    }

    setState(() => _loading = true);
    try {
      final r = Reservation.create(
        truck: widget.truck,
        createdBy: context.read<AuthStore>().email,
        startAt: _date,
        durationHours: _hours,
        pickup: _pickup.text.trim(),
        dropoff: _dropoff.text.trim(),
        inventory: List.unmodifiable(_inventory),
        type: _quickRide ? 'ride' : 'reservation',
        pickupLat: _pickupLat,
        pickupLng: _pickupLng,
      );
      await context.read<ReservationsStore>().add(r);

      await notifications.notifyNewMission(
            title: 'Nouvelle mission',
            body: '${widget.truck.name}: ${r.pickup} → ${r.dropoff}',
          );

      if (!mounted) return;
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ReservationsPage()));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final df = DateFormat('dd/MM/yyyy • HH:mm');

    return AppScaffold(
      title: 'Réserver',
      child: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              gradient: LinearGradient(
                colors: [
                  theme.colorScheme.primary,
                  theme.colorScheme.tertiary,
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              ),
            ),
            child: Row(
              children: [
                Container(
                  width: 52,
                  height: 52,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(18),
                    color: Colors.white.withValues(alpha: 0.18),
                  ),
                  child: const Icon(Icons.local_shipping, color: Colors.white),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(widget.truck.name, style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                        '${widget.truck.capacityM3.toStringAsFixed(0)} m³ • ${widget.truck.pricePerHour.toStringAsFixed(0)} \$/h',
                        style: theme.textTheme.bodyMedium?.copyWith(color: Colors.white.withValues(alpha: 0.85)),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Card(
            elevation: 0,
            color: theme.colorScheme.surfaceContainerHighest,
            child: ListTile(
              leading: const Icon(Icons.event_outlined),
              title: const Text('Date & heure'),
              subtitle: Text(df.format(_date)),
              trailing: const Icon(Icons.chevron_right),
              onTap: _pickDate,
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: theme.colorScheme.surfaceContainerHighest,
            ),
            child: Row(
              children: [
                const Icon(Icons.timelapse_outlined),
                const SizedBox(width: 10),
                const Expanded(child: Text('Durée (heures)')),
                IconButton(
                  onPressed: _hours <= 1 ? null : () => setState(() => _hours -= 1),
                  icon: const Icon(Icons.remove_circle_outline),
                ),
                Text('$_hours', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                IconButton(
                  onPressed: _hours >= 12 ? null : () => setState(() => _hours += 1),
                  icon: const Icon(Icons.add_circle_outline),
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(22),
              color: theme.colorScheme.surfaceContainerHighest,
            ),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Course rapide', style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
                      const SizedBox(height: 4),
                      Text(
                        'Commander sans inventaire (juste départ/arrivée).',
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ],
                  ),
                ),
                Switch.adaptive(
                  value: _quickRide,
                  onChanged: (v) => setState(() => _quickRide = v),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _pickup,
            decoration: const InputDecoration(
              labelText: 'Adresse départ',
              prefixIcon: Icon(Icons.trip_origin),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: Text(
                  _locating
                      ? 'Localisation en cours...'
                      : (_pickupLat == null ? 'Départ: manuel (GPS non disponible)' : 'Départ auto (GPS) OK'),
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
              TextButton.icon(
                onPressed: _locating ? null : _autofillPickupFromGps,
                icon: const Icon(Icons.gps_fixed, size: 18),
                label: const Text('Auto'),
              ),
            ],
          ),
          const SizedBox(height: 10),
          TextField(
            controller: _dropoff,
            decoration: const InputDecoration(
              labelText: 'Adresse arrivée',
              prefixIcon: Icon(Icons.location_on_outlined),
            ),
          ),
          if (!_quickRide) ...[
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(child: Text('Inventaire à emporter', style: theme.textTheme.titleMedium)),
                FilledButton.tonalIcon(
                  onPressed: _importFromCartons,
                  icon: const Icon(Icons.download_outlined),
                  label: const Text('Importer'),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(22),
                color: theme.colorScheme.surfaceContainerHighest,
              ),
              child: Column(
                children: [
                  TextField(
                    controller: _itemName,
                    decoration: const InputDecoration(
                      labelText: 'Objet',
                      prefixIcon: Icon(Icons.category_outlined),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          controller: _itemQty,
                          keyboardType: TextInputType.number,
                          decoration: const InputDecoration(
                            labelText: 'Quantité',
                            prefixIcon: Icon(Icons.exposure_plus_1_outlined),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextField(
                          controller: _itemDesc,
                          decoration: const InputDecoration(
                            labelText: 'Description (optionnel)',
                            prefixIcon: Icon(Icons.notes_outlined),
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: FilledButton.icon(
                          onPressed: _addItem,
                          icon: const Icon(Icons.add),
                          label: const Text('Ajouter à la liste'),
                        ),
                      ),
                      const SizedBox(width: 10),
                      FilledButton.tonalIcon(
                        onPressed: _inventory.isEmpty ? null : _clearInventory,
                        icon: const Icon(Icons.delete_outline),
                        label: const Text('Vider'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            if (_inventory.isEmpty)
              Card(
                elevation: 0,
                color: theme.colorScheme.surfaceContainerHighest,
                child: const ListTile(
                  leading: Icon(Icons.checklist_outlined),
                  title: Text('Aucun objet ajouté'),
                  subtitle: Text('Ajoute au moins un objet (avec ou sans photos).'),
                ),
              ),
            for (int i = 0; i < _inventory.length; i++)
              _InventoryItemTile(
                item: _inventory[i],
                onAddPhoto: () => _addPhoto(i),
                onRemove: () => setState(() => _inventory.removeAt(i)),
              ),
          ],
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              color: theme.colorScheme.surfaceContainerHighest,
            ),
            child: Row(
              children: [
                const Expanded(child: Text('Total')),
                Text('${_total.toStringAsFixed(0)} \$', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w900)),
              ],
            ),
          ),
          const SizedBox(height: 14),
          FilledButton.icon(
            onPressed: (_loading || (!_quickRide && _inventory.isEmpty)) ? null : _confirm,
            icon: const Icon(Icons.check_circle_outline),
            label: const Text('Confirmer la réservation'),
            style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14)),
          ),
          const SizedBox(height: 10),
          Text(
            'MVP: paiement + confirmation chauffeur à intégrer ensuite.',
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
        ],
      ),
    );
  }
}
