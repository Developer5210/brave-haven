//

import 'package:app/app/themes/app_colors.dart';
import 'package:flutter/material.dart';

import '../../../../app/themes/colors.dart';
import '../../../../app/themes/text_styles.dart';
import '../../../core/service_locator.dart';
import '../../ai_module/data/datasources/ai_local_datasource.dart';
import '../../ai_module/domain/entities/sos_entity.dart';
import '../../ai_module/presentation/widgets/partner_detail/sos_card.dart';

class ManualSosListScreen extends StatefulWidget {
  const ManualSosListScreen({Key? key}) : super(key: key);

  @override
  State<ManualSosListScreen> createState() => _ManualSosListScreenState();
}

class _ManualSosListScreenState extends State<ManualSosListScreen> {
  static const String _manualSosProfileId = 'manual-sos';
  List<SosEntity>? _sosList;
  bool _isLoading = true;
  String? _errorMessage;

  @override
  void initState() {
    super.initState();
    _loadSos();
  }

  Future<void> _loadSos() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    final result = await sl<AiLocalDatasource>().getAllSos();

    result.fold(
      (failure) {
        setState(() {
          _isLoading = false;
          _errorMessage = failure.message;
        });
      },
      (models) {
        // Filter for manual-sos profile
        final filtered = models
            .map((model) => model.toEntitySafe())
            .where((either) => either.isRight())
            .map(
              (either) =>
                  either.getOrElse(() => throw StateError('unreachable')),
            )
            .where((entity) => entity.profileId == _manualSosProfileId)
            .toList();

        setState(() {
          _sosList = filtered;
          _isLoading = false;
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Manual SOS Alerts'),
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
      ),
      body: _buildBody(),
    );
  }

  Widget _buildBody() {
    if (_isLoading) {
      return const Center(
        child: CircularProgressIndicator(color: MyAppColors.primary),
      );
    }

    if (_errorMessage != null) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            const Icon(Icons.error_outline, size: 64, color: Colors.red),
            const SizedBox(height: 16),
            Text(_errorMessage!, style: AppStyles.body2()),
          ],
        ),
      );
    }

    if (_sosList == null || _sosList!.isEmpty) {
      return Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(Icons.sos, size: 80, color: Colors.grey[400]),
            const SizedBox(height: 24),
            Text(
              'No Manual SOS Alerts',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                color: Colors.grey[700],
              ),
            ),
            const SizedBox(height: 12),
            Text(
              'Manual SOS alerts will appear here.',
              textAlign: TextAlign.center,
              style: TextStyle(fontSize: 16, color: Colors.grey[600]),
            ),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _sosList!.length,
      itemBuilder: (context, index) {
        final sos = _sosList![index];
        return Padding(
          padding: const EdgeInsets.only(bottom: 16),
          child: SosCard(sos: sos, onDelete: () {}),
        );
      },
    );
  }
}
