// sync_tab.dart

import 'package:app/app/routes/route_names.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/themes/text_styles.dart';
import '../../../../app/themes/colors.dart';
import '../../../../core/service_locator.dart';
import '../../../../shared/widgets/button.dart';
import '../../../../shared/widgets/spaces.dart';
import '../../../profile/domain/usecases/auth_usecases.dart';
import '../../../profile/presentation/bloc/profile_bloc.dart';
import '../../../profile/presentation/bloc/profile_event.dart';
import '../../../profile/presentation/bloc/profile_state.dart';
import '../../../sync/domain/repositories/sync_repository.dart';
import '../../../sync/domain/usecases/sync_usecases.dart';
import '../bloc/sync_bloc.dart';
import '../bloc/sync_event.dart';
import '../bloc/sync_state.dart';

class SyncTab extends StatelessWidget {
  const SyncTab({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => SyncBloc(),
      child: const _SyncTabContent(),
    );
  }
}

class _SyncTabContent extends StatefulWidget {
  const _SyncTabContent();

  @override
  State<_SyncTabContent> createState() => _SyncTabContentState();
}

class _SyncTabContentState extends State<_SyncTabContent> {
  @override
  void initState() {
    super.initState();
    // Load sync status when screen opens
    context.read<SyncBloc>().add(LoadSyncStatusEvent());
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<SyncBloc, SyncState>(
      listener: (context, state) {
        if (state is SyncError && !state.isNetworkError) {
          _showErrorDialog(
            context,
            message: state.message,
            failedRecordId: state.failedRecordId,
            collection: state.currentCollection,
          );
        }

        if (state is SyncCompleted) {
          context.read<SyncBloc>().add(LoadSyncStatusEvent());
        }

        if (state is DownloadCompleted) {
          context.read<ProfileBloc>().add(LoadProfileEvent());
          context.read<SyncBloc>().add(LoadSyncStatusEvent());
        }
      },
      builder: (context, state) {
        if (state is DownloadInProgress) {
          return _buildDownloadingUI(context, state);
        }

        if (state is DownloadCompleted) {
          return _buildDownloadCompletedUI(context);
        }

        if (state is SyncInProgress) {
          return _buildSyncingUI(context, state);
        }

        if (state is SyncCompleted) {
          return _buildCompletedUI(context);
        }

        if (state is SyncError && state.isNetworkError) {
          return _buildNetworkErrorUI(context, state);
        }

        if (state is SyncStatusLoaded) {
          return _buildIdleUIWithStatus(context, state.unsyncedCounts);
        }

        return _buildIdleUI(context);
      },
    );
  }

  // NEW: Download UI
  Widget _buildDownloadingUI(BuildContext context, DownloadInProgress state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Center(child: Text('Downloading Data', style: AppStyles.heading2())),
          const SizedBox(height: 40),
          Text('Currently Downloading:', style: AppStyles.body()),
          const SizedBox(height: 8),
          Row(
            children: [
              const SizedBox(
                width: 24,
                height: 24,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Text(state.currentCollection, style: AppStyles.body()),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: state.percentage / 100,
              minHeight: 12,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(
                MyAppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${state.percentage.toStringAsFixed(0)}% Complete',
            style: AppStyles.body2(),
          ),
          if (state.totalRecords > 0) ...[
            const SizedBox(height: 8),
            Text(
              'Downloaded ${state.downloadedRecords} of ${state.totalRecords}',
              style: AppStyles.body3(),
            ),
          ],
          const SizedBox(height: 40),
          Text(
            'Please wait while we download your data from cloud...',
            style: AppStyles.body3(color: MyAppColors.textGrey),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
        ],
      ),
    );
  }

  // NEW: Download Completed UI
  Widget _buildDownloadCompletedUI(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.cloud_download, color: Colors.green, size: 80),
          const SizedBox(height: 24),
          Text('Download Completed!', style: AppStyles.heading2()),
          const SizedBox(height: 12),
          Text(
            'Your cloud data has been downloaded successfully.',
            style: AppStyles.body2(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          MyButtons.basic(
            height: 55,
            onPressed: () {
              context.read<SyncBloc>().add(LoadSyncStatusEvent());
            },
            title: 'Continue',
          ),
        ],
      ),
    );
  }

  Widget _buildIdleUIWithStatus(BuildContext context, Map<String, int> counts) {
    return BlocBuilder<ProfileBloc, ProfileState>(
      builder: (context, profileState) {
        // NEW: Check if download is needed
        final needsDownload = _needsDownload(profileState);
        print('needsDownload: $needsDownload');

        return SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 40),
              if (needsDownload) ...[
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.orange.shade50,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(color: Colors.orange),
                  ),
                  child: Column(
                    children: [
                      const Icon(
                        Icons.cloud_download,
                        color: Colors.orange,
                        size: 40,
                      ),
                      const SizedBox(height: 12),
                      Text(
                        'Cloud Data Available',
                        style: AppStyles.body(color: Colors.orange.shade900),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'You have data in cloud that needs to be downloaded before syncing.',
                        style: AppStyles.body3(),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 16),
                      MyButtons.basic(
                        height: 50,
                        onPressed: () async {
                          final userId = await sl<GetCurrentUserIdUseCase>()
                              .call(param: null);
                          if (userId != null) {
                            context.read<SyncBloc>().add(
                              StartDownloadEvent(userId: userId),
                            );
                          }
                        },
                        title: 'Download Now',
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 32),
              ],

              _buildSectionWithStatus(
                title: 'Interest Profiles',
                subtitle:
                    'Sync data from your saved profiles to get the latest analysis.',
                unsyncedCount: counts['interest_profiles'] ?? 0,
              ),
              const SizedBox(height: 32),
              _buildSectionWithStatus(
                title: 'AI Messages',
                subtitle:
                    'Sync your AI conversation history and analysis data.',
                unsyncedCount: counts['ai_messages'] ?? 0,
              ),
              const SizedBox(height: 32),
              _buildSectionWithStatus(
                title: 'Notes',
                subtitle: 'Sync your personal notes securely.',
                unsyncedCount: counts['notes'] ?? 0,
              ),
              const SizedBox(height: 32),
              _buildSectionWithStatus(
                title: 'Other Data',
                subtitle:
                    'Contacts, wake words, evidence, and emergency history.',
                unsyncedCount:
                    (counts['trusted_contacts'] ?? 0) +
                    (counts['wake_words'] ?? 0) +
                    (counts['evidence'] ?? 0) +
                    (counts['sos_history'] ?? 0),
              ),
              const SizedBox(height: 40),
              MyButtons.outline(
                height: 55,
                textColor: MyAppColors.error,
                borderColor: MyAppColors.error,
                onPressed: () async {
                  await _showLogoutConfirmation(context);
                },
                title: 'Log out',
              ),
              const SizedBox(height: 16),
              MyButtons.basic(
                height: 55,
                onPressed: needsDownload
                    ? () async {
                        final userId = await sl<GetCurrentUserIdUseCase>().call(
                          param: null,
                        );
                        if (userId != null) {
                          context.read<SyncBloc>().add(
                            StartDownloadEvent(userId: userId),
                          );
                        }
                      }
                    : () async {
                        final isLoggedIn = await sl<CheckAuthStateUseCase>()
                            .call(param: null);
                        if (!isLoggedIn) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('Please login to sync'),
                              backgroundColor: Colors.red,
                            ),
                          );
                          return;
                        }

                        // ✅ Check if all data is already synced
                        final syncStatusResult =
                            await sl<GetUnsyncedCountsUseCase>().call(
                              param: null,
                            );
                        bool mReturn = false;
                        syncStatusResult.fold(
                          (error) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              SnackBar(
                                content: Text('Error: ${error.message}'),
                                backgroundColor: Colors.green,
                              ),
                            );
                            mReturn = true;
                          },
                          (counts) {
                            final totalUnsynced =
                                (counts['interest_profiles'] ?? 0) +
                                (counts['ai_messages'] ?? 0) +
                                (counts['notes'] ?? 0) +
                                (counts['trusted_contacts'] ?? 0) +
                                (counts['wake_words'] ?? 0) +
                                (counts['evidence'] ?? 0) +
                                (counts['sos_history'] ?? 0);

                            if (totalUnsynced == 0) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('All data is already synced'),
                                  backgroundColor: Colors.green,
                                ),
                              );
                              mReturn = true;
                            }
                          },
                        );

                        if (mReturn) return;

                        final hasNetwork = await _checkNetwork(context);
                        if (!hasNetwork) return;

                        context.read<SyncBloc>().add(StartSyncEvent());
                      },
                title: needsDownload ? 'Download First' : 'Start Sync',
              ),
              const SizedBox(height: 20),
            ],
          ),
        );
      },
    );
  }

  // NEW: Check if download is needed
  bool _needsDownload(ProfileState state) {
    print(state);
    if (state is ProfileLoaded) {
      return state.isLoggedIn && !(state.user.downloaded);
    } else if (state is AuthStateChanged) {
      return state.isLoggedIn && !(state.user.downloaded);
    }
    return false;
  }

  // NEW: Logout Confirmation with Unsynced Data Warning
  Future<void> _showLogoutConfirmation(BuildContext context) async {
    // Get unsynced record details
    final detailsResult = await sl<GetUnsyncedRecordDetailsUseCase>().call(
      param: null,
    );

    detailsResult.fold(
      (error) {
        // Show simple logout confirmation
        _showSimpleLogoutDialog(context);
      },
      (details) {
        if (details.isEmpty) {
          // No unsynced data, show simple confirmation
          _showSimpleLogoutDialog(context);
        } else {
          // Has unsynced data, show warning
          _showUnsyncedDataWarningDialog(context, details);
        }
      },
    );
  }

  // NEW: Simple Logout Dialog (No Unsynced Data)
  void _showSimpleLogoutDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MyAppColors.white,
        title: Row(
          children: [
            Icon(Icons.logout, color: MyAppColors.error, size: 28),
            const SizedBox(width: 12),
            Text('Logout', style: AppStyles.body()),
          ],
        ),
        content: Text(
          'All local data will be permanently deleted. Are you sure?',
          style: AppStyles.body2(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppStyles.body2()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<ProfileBloc>().add(LogoutEvent());
              context.goNamed(MyRouteNames.notes);
            },
            child: Text(
              'Logout',
              style: AppStyles.body2(color: MyAppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  // NEW: Unsynced Data Warning Dialog
  void _showUnsyncedDataWarningDialog(
    BuildContext context,
    Map<String, List<String>> details,
  ) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: MyAppColors.white,
        title: Row(
          children: [
            const Icon(Icons.warning_amber, color: Colors.orange, size: 28),
            const SizedBox(width: 12),
            Text('Unsynced Data Warning', style: AppStyles.body()),
          ],
        ),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'You have unsynced data that will be permanently deleted if you logout:',
                style: AppStyles.body2(color: MyAppColors.error),
              ),
              const SizedBox(height: 16),
              ...details.entries.map((entry) {
                return Padding(
                  padding: const EdgeInsets.only(bottom: 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '${entry.key}:',
                        style: AppStyles.body2(
                          color: MyAppColors.textPrimary,
                        ).copyWith(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 4),
                      ...entry.value
                          .take(3)
                          .map(
                            (item) => Padding(
                              padding: const EdgeInsets.only(left: 8, top: 2),
                              child: Text('• $item', style: AppStyles.body3()),
                            ),
                          ),
                      if (entry.value.length > 3)
                        Padding(
                          padding: const EdgeInsets.only(left: 8, top: 2),
                          child: Text(
                            '• ... and ${entry.value.length - 3} more',
                            style: AppStyles.body3(color: MyAppColors.textGrey),
                          ),
                        ),
                    ],
                  ),
                );
              }).toList(),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.red.shade50,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: Colors.red.shade200),
                ),
                child: Text(
                  '⚠️ All this data will be permanently lost!',
                  style: AppStyles.body3(color: Colors.red.shade900),
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppStyles.body2()),
          ),
          TextButton(
            onPressed: () async {
              Navigator.pop(ctx);
              // Start sync first
              final isLoggedIn = await sl<CheckAuthStateUseCase>().call(
                param: null,
              );
              if (isLoggedIn) {
                context.read<SyncBloc>().add(StartSyncEvent());
              }
            },
            child: Text(
              'Sync Now',
              style: AppStyles.body2(color: MyAppColors.primary),
            ),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              // Show final confirmation
              _showFinalLogoutConfirmation(context);
            },
            child: Text(
              'Delete & Logout',
              style: AppStyles.body2(color: MyAppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  // NEW: Final Logout Confirmation (After Warning)
  void _showFinalLogoutConfirmation(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: MyAppColors.white,
        title: Text('Final Confirmation', style: AppStyles.body()),
        content: Text(
          'Are you absolutely sure? This action cannot be undone.',
          style: AppStyles.body2(),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: Text('Cancel', style: AppStyles.body2()),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<ProfileBloc>().add(LogoutEvent());
              context.goNamed(MyRouteNames.notes);
            },
            child: Text(
              'Yes, Delete Everything',
              style: AppStyles.body2(color: MyAppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSectionWithStatus({
    required String title,
    required String subtitle,
    required int unsyncedCount,
  }) {
    final bool isSynced = unsyncedCount == 0;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppStyles.body()),
        const SizedBox(height: 8),
        Text(subtitle, style: AppStyles.body3()),
        const SpaceH4(),
        Row(
          children: [
            Icon(
              isSynced ? Icons.check_circle : Icons.access_time,
              color: isSynced ? Colors.green : Colors.orange,
              size: 18,
            ),
            const SizedBox(width: 8),
            Text(
              isSynced
                  ? 'All synced'
                  : '$unsyncedCount record${unsyncedCount != 1 ? 's' : ''} pending',
              style: AppStyles.body3(),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildIdleUI(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 15.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          _buildSection(
            title: 'Interest Profiles',
            subtitle:
                'Sync data from your saved profiles to get the latest analysis, insights, and flag updates.',
            statusIcon: Icons.access_time,
            statusColor: Colors.orange,
            statusText: 'Not synced yet',
          ),
          const SizedBox(height: 32),
          _buildSection(
            title: 'AI Messages',
            subtitle: 'Sync your AI conversation history and analysis data.',
            statusIcon: Icons.access_time,
            statusColor: Colors.orange,
            statusText: 'Not synced yet',
          ),
          const SizedBox(height: 32),
          _buildSection(
            title: 'Notes',
            subtitle: 'Sync your personal notes securely.',
            statusIcon: Icons.access_time,
            statusColor: Colors.orange,
            statusText: 'Not synced yet',
          ),
          const SizedBox(height: 32),
          _buildSection(
            title: 'Other Data',
            subtitle: 'Contacts, wake words, evidence, and emergency history.',
            statusIcon: Icons.access_time,
            statusColor: Colors.orange,
            statusText: 'Not synced yet',
          ),
          const Spacer(),
          MyButtons.outline(
            height: 55,
            textColor: MyAppColors.error,
            borderColor: MyAppColors.error,
            onPressed: () async {
              await _showLogoutConfirmation(context);
            },
            title: 'Log out',
          ),
          const SizedBox(height: 16),
          MyButtons.basic(
            height: 55,
            onPressed: () async {
              final isLoggedIn = await sl<CheckAuthStateUseCase>().call(
                param: null,
              );
              if (!isLoggedIn) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Please login to sync'),
                    backgroundColor: Colors.red,
                  ),
                );
                return;
              }

              final hasNetwork = await _checkNetwork(context);

              if (!hasNetwork) return;

              context.read<SyncBloc>().add(StartSyncEvent());
            },
            title: 'Start Sync',
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildSyncingUI(BuildContext context, SyncInProgress state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 40),
          Center(child: Text('Syncing Data', style: AppStyles.heading2())),
          const SizedBox(height: 40),
          Text('Currently Syncing:', style: AppStyles.body()),
          const SizedBox(height: 8),
          Row(
            children: [
              _getSyncIcon(state.status),
              const SizedBox(width: 12),
              Expanded(
                child: Text(state.currentCollection, style: AppStyles.body()),
              ),
            ],
          ),
          const SizedBox(height: 24),
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: LinearProgressIndicator(
              value: state.percentage / 100,
              minHeight: 12,
              backgroundColor: Colors.grey[300],
              valueColor: const AlwaysStoppedAnimation<Color>(
                MyAppColors.primary,
              ),
            ),
          ),
          const SizedBox(height: 12),
          Text(
            '${state.percentage.toStringAsFixed(0)}% Complete',
            style: AppStyles.body2(),
          ),
          if (state.totalRecords > 0) ...[
            const SizedBox(height: 8),
            Text(
              'Syncing record ${state.syncedRecords} of ${state.totalRecords}',
              style: AppStyles.body3(),
            ),
          ],
          const SizedBox(height: 40),
          Text(
            'Please stay on this screen',
            style: AppStyles.body3(color: MyAppColors.textGrey),
            textAlign: TextAlign.center,
          ),
          const Spacer(),
          MyButtons.outline(
            height: 55,
            textColor: MyAppColors.error,
            borderColor: MyAppColors.error,
            onPressed: () {
              context.read<SyncBloc>().add(CancelSyncEvent());
            },
            title: 'Cancel Sync',
          ),
          const SizedBox(height: 20),
        ],
      ),
    );
  }

  Widget _buildCompletedUI(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.check_circle, color: Colors.green, size: 80),
          const SizedBox(height: 24),
          Text('Sync Completed!', style: AppStyles.heading2()),
          const SizedBox(height: 12),
          Text(
            'All your data has been synced successfully.',
            style: AppStyles.body2(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          MyButtons.basic(
            height: 55,
            onPressed: () {
              Navigator.pop(context);
            },
            title: 'Done',
          ),
        ],
      ),
    );
  }

  Widget _buildNetworkErrorUI(BuildContext context, SyncError state) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 20.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Icon(Icons.wifi_off, color: Colors.orange, size: 80),
          const SizedBox(height: 24),
          Text('No Internet Connection', style: AppStyles.heading2()),
          const SizedBox(height: 12),
          Text(
            'Please check your internet connection and try again.',
            style: AppStyles.body2(),
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 40),
          MyButtons.basic(
            height: 55,
            onPressed: () async {
              final hasNetwork = await _checkNetwork(context);
              if (hasNetwork) {
                context.read<SyncBloc>().add(RetrySyncEvent());
              }
            },
            title: 'Retry',
          ),
        ],
      ),
    );
  }

  Widget _buildSection({
    required String title,
    required String subtitle,
    required IconData statusIcon,
    required Color statusColor,
    required String statusText,
  }) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: AppStyles.body()),
        const SizedBox(height: 8),
        Text(subtitle, style: AppStyles.body3()),
        const SpaceH4(),
        Row(
          children: [
            Icon(statusIcon, color: statusColor, size: 18),
            const SizedBox(width: 8),
            Text(statusText, style: AppStyles.body3()),
          ],
        ),
      ],
    );
  }

  Widget _getSyncIcon(SyncStatus status) {
    switch (status) {
      case SyncStatus.completed:
        return const Icon(Icons.check_circle, color: Colors.green, size: 24);
      case SyncStatus.error:
      case SyncStatus.networkError:
        return const Icon(Icons.error, color: Colors.red, size: 24);
      default:
        return const SizedBox(
          width: 24,
          height: 24,
          child: CircularProgressIndicator(strokeWidth: 2),
        );
    }
  }

  Future<bool> _checkNetwork(BuildContext context) async {
    return true;
  }

  void _showErrorDialog(
    BuildContext context, {
    required String message,
    String? failedRecordId,
    required String collection,
  }) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (ctx) => AlertDialog(
        backgroundColor: MyAppColors.white,
        title: Row(
          children: [
            const Icon(Icons.error_outline, color: Colors.red, size: 28),
            const SizedBox(width: 12),
            Text('Sync Error', style: AppStyles.body()),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Failed to sync: $collection', style: AppStyles.body2()),
            const SizedBox(height: 8),
            Text(message, style: AppStyles.body3()),
            if (failedRecordId != null) ...[
              const SizedBox(height: 8),
              Text(
                'Record ID: $failedRecordId',
                style: AppStyles.body3(color: MyAppColors.textGrey),
              ),
            ],
          ],
        ),
        actions: [
          TextButton(
            onPressed: () {
              Navigator.pop(ctx);
              context.read<SyncBloc>().add(RetrySyncEvent());
            },
            child: Text('Try Again', style: AppStyles.body2()),
          ),
          if (failedRecordId != null)
            TextButton(
              onPressed: () {
                Navigator.pop(ctx);
                final tableName = _getTableName(collection);
                final idColumn = _getIdColumn(collection);
                context.read<SyncBloc>().add(
                  ForceDeleteAndContinueEvent(
                    tableName: tableName,
                    idColumn: idColumn,
                    recordId: failedRecordId,
                  ),
                );
              },
              child: Text(
                'Force Sync',
                style: AppStyles.body2(color: MyAppColors.error),
              ),
            ),
        ],
      ),
    );
  }

  String _getTableName(String collection) {
    switch (collection) {
      case 'Interest Profiles':
        return 'interest_profiles';
      case 'AI Messages':
        return 'ai_messages';
      case 'Notes':
        return 'notes';
      case 'Trusted Contacts':
        return 'trusted_contacts';
      case 'Wake Words':
        return 'wake_words';
      case 'Evidence':
        return 'evidence';
      case 'SOS History':
        return 'sos_history';
      default:
        return collection.toLowerCase().replaceAll(' ', '_');
    }
  }

  String _getIdColumn(String collection) {
    switch (collection) {
      case 'Interest Profiles':
        return 'profile_id';
      case 'AI Messages':
        return 'message_id';
      case 'Notes':
        return 'notes_id';
      case 'Trusted Contacts':
        return 'contact_id';
      case 'Wake Words':
        return 'wake_word_id';
      case 'Evidence':
        return 'evidence_id';
      case 'SOS History':
        return 'sos_id';
      default:
        return 'id';
    }
  }
}

// ========== Logout Dialog (REMOVED - functionality moved to _showLogoutConfirmation) ==========
