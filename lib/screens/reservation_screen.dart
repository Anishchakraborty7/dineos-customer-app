import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/api_service.dart';

class ReservationScreen extends StatefulWidget {
  const ReservationScreen({super.key});
  @override
  State<ReservationScreen> createState() => _ReservationScreenState();
}

class _ReservationScreenState extends State<ReservationScreen> {
  final _nameCtrl      = TextEditingController();
  final _phoneCtrl     = TextEditingController();
  final _occasionCtrl  = TextEditingController();
  final _requestsCtrl  = TextEditingController();
  int _partySize = 2;
  DateTime? _date;
  TimeOfDay? _time;
  bool _submitting = false;
  String? _err;
  bool _success = false;

  @override
  Widget build(BuildContext context) {
    final cs  = Theme.of(context).colorScheme;
    final app = context.watch<AppProvider>();

    if (app.restaurant?.hasReservations == false) {
      return Scaffold(
        appBar: AppBar(title: const Text('Reservations')),
        body: const Center(
          child: Text('Reservations not available\nfor this restaurant.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, fontSize: 16)),
        ),
      );
    }

    if (_success) return _successView(cs);

    return Scaffold(
      appBar: AppBar(title: const Text('Reserve a Table')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _sectionLabel('Your Details'),
          const SizedBox(height: 12),
          TextField(controller: _nameCtrl,
              decoration: const InputDecoration(
                  labelText: 'Name *', prefixIcon: Icon(Icons.person_outline)),
              style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 12),
          TextField(controller: _phoneCtrl,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                  labelText: 'Phone *', prefixIcon: Icon(Icons.phone_outlined)),
              style: const TextStyle(color: Colors.white)),
          const SizedBox(height: 24),

          _sectionLabel('When?'),
          const SizedBox(height: 12),
          Row(children: [
            Expanded(child: _PickerTile(
              icon: Icons.calendar_today_outlined,
              label: _date == null ? 'Select Date' : '${_date!.day}/${_date!.month}/${_date!.year}',
              active: _date != null,
              onTap: () => _pickDate(),
              color: cs.primary,
            )),
            const SizedBox(width: 12),
            Expanded(child: _PickerTile(
              icon: Icons.access_time_outlined,
              label: _time == null ? 'Select Time' : _time!.format(context),
              active: _time != null,
              onTap: () => _pickTime(),
              color: cs.primary,
            )),
          ]),
          const SizedBox(height: 24),

          _sectionLabel('Party Size'),
          const SizedBox(height: 12),
          Row(mainAxisAlignment: MainAxisAlignment.center, children: [
            _CircleBtn(Icons.remove, () { if (_partySize > 1) setState(() => _partySize--); }),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(children: [
                Text('$_partySize', style: const TextStyle(
                    color: Colors.white, fontSize: 36, fontWeight: FontWeight.w800)),
                const Text('guests', style: TextStyle(color: Colors.white54, fontSize: 12)),
              ]),
            ),
            _CircleBtn(Icons.add, () { if (_partySize < 20) setState(() => _partySize++); }),
          ]),
          const SizedBox(height: 24),

          _sectionLabel('Special Occasion (optional)'),
          const SizedBox(height: 12),
          Wrap(spacing: 8, children: ['Birthday', 'Anniversary', 'Date Night', 'Business', 'Other']
              .map((o) => GestureDetector(
                    onTap: () => setState(() => _occasionCtrl.text = o),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 150),
                      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
                      margin: const EdgeInsets.only(bottom: 8),
                      decoration: BoxDecoration(
                        color: _occasionCtrl.text == o ? cs.primary : const Color(0xFF252535),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(o, style: TextStyle(
                          color: _occasionCtrl.text == o ? Colors.white : Colors.white60)),
                    ),
                  )).toList()),
          const SizedBox(height: 12),
          TextField(controller: _requestsCtrl,
              maxLines: 2,
              decoration: const InputDecoration(
                  labelText: 'Special Requests (optional)',
                  prefixIcon: Icon(Icons.note_outlined)),
              style: const TextStyle(color: Colors.white)),

          if (_err != null) ...[
            const SizedBox(height: 12),
            Container(padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.1),
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(color: Colors.red.withValues(alpha: 0.3))),
                child: Text(_err!, style: const TextStyle(color: Colors.red, fontSize: 13))),
          ],
          const SizedBox(height: 24),

          ElevatedButton(
            onPressed: _submitting ? null : _submit,
            child: _submitting
                ? const SizedBox(width: 20, height: 20,
                    child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2))
                : const Text('Request Reservation'),
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }

  Widget _successView(ColorScheme cs) => Scaffold(
    appBar: AppBar(title: const Text('Reservation Requested')),
    body: Center(
      child: Padding(
        padding: const EdgeInsets.all(32),
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Container(width: 100, height: 100,
              decoration: BoxDecoration(
                  color: cs.primary.withValues(alpha: 0.15), shape: BoxShape.circle),
              child: Icon(Icons.check_circle_outline, size: 56, color: cs.primary)),
          const SizedBox(height: 24),
          const Text('Reservation Requested!',
              style: TextStyle(color: Colors.white, fontSize: 22, fontWeight: FontWeight.w800)),
          const SizedBox(height: 12),
          const Text("We'll confirm your table shortly via phone.",
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.white54, height: 1.6)),
          const SizedBox(height: 32),
          ElevatedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Back to Menu'),
          ),
        ]),
      ),
    ),
  );

  Future<void> _pickDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: DateTime.now().add(const Duration(days: 1)),
      firstDate: DateTime.now(),
      lastDate: DateTime.now().add(const Duration(days: 90)),
    );
    if (d != null) setState(() => _date = d);
  }

  Future<void> _pickTime() async {
    final t = await showTimePicker(context: context, initialTime: const TimeOfDay(hour: 19, minute: 0));
    if (t != null) setState(() => _time = t);
  }

  Future<void> _submit() async {
    if (_nameCtrl.text.trim().isEmpty  || _phoneCtrl.text.trim().isEmpty || _date == null || _time == null) {
      setState(() => _err = 'Please fill Name, Phone, Date and Time'); return;
    }
    setState(() { _submitting = true; _err = null; });
    try {
      final dateStr = '${_date!.year}-${_date!.month.toString().padLeft(2,'0')}-${_date!.day.toString().padLeft(2,'0')}';
      final timeStr = '${_time!.hour.toString().padLeft(2,'0')}:${_time!.minute.toString().padLeft(2,'0')}';
      await ApiService().makeReservation(
        guestName: _nameCtrl.text.trim(),
        guestPhone: _phoneCtrl.text.trim(),
        partySize: _partySize,
        date: dateStr, time: timeStr,
        occasion: _occasionCtrl.text.isEmpty ? null : _occasionCtrl.text,
        requests: _requestsCtrl.text.isEmpty ? null : _requestsCtrl.text.trim(),
      );
      if (mounted) setState(() => _success = true);
    } on ApiException catch (e) {
      setState(() => _err = e.message);
    } catch (_) {
      setState(() => _err = 'Failed to submit reservation. Check your connection.');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  Widget _sectionLabel(String t) => Text(t,
      style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.w700));

  @override
  void dispose() {
    _nameCtrl.dispose(); _phoneCtrl.dispose();
    _occasionCtrl.dispose(); _requestsCtrl.dispose(); super.dispose();
  }
}

class _PickerTile extends StatelessWidget {
  final IconData icon; final String label; final bool active;
  final VoidCallback onTap; final Color color;
  const _PickerTile({required this.icon, required this.label, required this.active,
      required this.onTap, required this.color});
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: AnimatedContainer(
      duration: const Duration(milliseconds: 200),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: active ? color.withValues(alpha: 0.15) : const Color(0xFF252535),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: active ? color : Colors.transparent),
      ),
      child: Row(children: [
        Icon(icon, color: active ? color : Colors.white54, size: 18),
        const SizedBox(width: 8),
        Expanded(child: Text(label, style: TextStyle(
            color: active ? Colors.white : Colors.white54, fontSize: 13))),
      ]),
    ),
  );
}

class _CircleBtn extends StatelessWidget {
  final IconData icon; final VoidCallback onTap;
  const _CircleBtn(this.icon, this.onTap);
  @override
  Widget build(BuildContext context) => GestureDetector(
    onTap: onTap,
    child: Container(width: 40, height: 40,
        decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.primary, shape: BoxShape.circle),
        child: Icon(icon, color: Colors.white)),
  );
}
