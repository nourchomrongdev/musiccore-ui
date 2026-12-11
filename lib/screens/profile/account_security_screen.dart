import 'package:frontend/app.dart';
import 'package:http/http.dart' as http;

class AccountSecurityScreen extends StatefulWidget {
  const AccountSecurityScreen({super.key});

  @override
  State<AccountSecurityScreen> createState() => _AccountSecurityScreenState();
}

class _AccountSecurityScreenState extends State<AccountSecurityScreen> {
  bool _isLoading = true;
  String? _error;
  List<dynamic> _activeSessions = [];
  List<dynamic> _loginHistory = [];

  @override
  void initState() {
    super.initState();
    _loadSecurityData();
  }

  Future<void> _loadSecurityData() async {
    setState(() {
      _isLoading = true;
      _error = null;
    });

    try {
      final auth = context.read<AuthController>();
      final response = await http.get(
        Uri.parse('${ApiConfig.baseUrl}/user/security'),
        headers: auth.authHeaders,
      );

      final body = response.body.isNotEmpty ? jsonDecode(response.body) : {};

      if (response.statusCode == 200) {
        setState(() {
          _activeSessions = body['active_sessions'] as List<dynamic>? ?? [];
          _loginHistory = body['login_history'] as List<dynamic>? ?? [];
          _isLoading = false;
        });
        return;
      }

      setState(() {
        _error = body['message']?.toString() ?? 'Failed to load account security.';
        _isLoading = false;
      });
    } catch (e) {
      setState(() {
        _error = 'Server unreachable. Please try again later.';
        _isLoading = false;
      });
    }
  }

  Future<void> _revokeSession(Map<String, dynamic> session) async {
    final id = session['id'];
    if (id == null) return;

    final auth = context.read<AuthController>();

    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/user/security/sessions/$id'),
        headers: auth.authHeaders,
      );

      final body = response.body.isNotEmpty ? jsonDecode(response.body) : {};

      if (!mounted) return;

      if (response.statusCode == 200) {
        TopNotification.show(context, body['message']?.toString() ?? 'Session revoked.');

        if (body['revoked_current_session'] == true) {
          await auth.logout();
          if (!mounted) return;
          Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
          return;
        }

        await _loadSecurityData();
        return;
      }

      TopNotification.show(
        context,
        body['message']?.toString() ?? 'Failed to revoke session.',
        success: false,
      );
    } catch (e) {
      if (!mounted) return;
      TopNotification.show(context, 'Server unreachable. Please try again later.', success: false);
    }
  }

  Future<void> _logoutAllSessions() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Logout all sessions?'),
        content: const Text('You will be signed out on this device and every other active device.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Logout All'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    final auth = context.read<AuthController>();

    try {
      final response = await http.delete(
        Uri.parse('${ApiConfig.baseUrl}/user/security/sessions'),
        headers: auth.authHeaders,
      );

      final body = response.body.isNotEmpty ? jsonDecode(response.body) : {};

      if (!mounted) return;

      if (response.statusCode == 200) {
        TopNotification.show(context, body['message']?.toString() ?? 'All sessions logged out.');
        await auth.logout();
        if (!mounted) return;
        Navigator.pushNamedAndRemoveUntil(context, AppRoutes.login, (route) => false);
        return;
      }

      TopNotification.show(
        context,
        body['message']?.toString() ?? 'Failed to logout all sessions.',
        success: false,
      );
    } catch (e) {
      if (!mounted) return;
      TopNotification.show(context, 'Server unreachable. Please try again later.', success: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Account Security"),
        actions: [
          IconButton(
            tooltip: 'Refresh',
            onPressed: _isLoading ? null : _loadSecurityData,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: _buildBody(theme),
    );
  }

  Widget _buildBody(ThemeData theme) {
    if (_isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.error_outline, color: theme.colorScheme.error, size: 40),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              ElevatedButton(
                onPressed: _loadSecurityData,
                child: const Text('Try Again'),
              ),
            ],
          ),
        ),
      );
    }

    return RefreshIndicator(
      onRefresh: _loadSecurityData,
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(child: _sectionHeader(theme, 'Active Sessions')),
              TextButton.icon(
                onPressed: _activeSessions.isEmpty ? null : _logoutAllSessions,
                icon: const Icon(Icons.logout, size: 18),
                label: const Text('Logout All'),
              ),
            ],
          ),
          if (_activeSessions.isEmpty)
            _emptyTile(theme, Icons.devices, 'No active sessions found')
          else
            ..._activeSessions.map((session) => _sessionTile(session as Map<String, dynamic>)),
          const SizedBox(height: 24),
          _sectionHeader(theme, 'Login History'),
          if (_loginHistory.isEmpty)
            _emptyTile(theme, Icons.history, 'No login history found')
          else
            ..._loginHistory.map((entry) => _historyTile(entry as Map<String, dynamic>)),
        ],
      ),
    );
  }

  Widget _sectionHeader(ThemeData theme, String title) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 10),
      child: Text(
        title,
        style: theme.textTheme.titleMedium?.copyWith(
          color: theme.colorScheme.primary,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _sessionTile(Map<String, dynamic> session) {
    final theme = Theme.of(context);
    final isCurrent = session['is_current'] == true;
    final platform = _platformLabel(session);
    final loginTime = _formatDate(session['created_at']);
    final lastUsed = _formatDate(session['last_used_at']);
    final ipAddress = session['ip_address']?.toString();

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      leading: _iconBox(theme, _platformIcon(session)),
      title: Row(
        children: [
          Expanded(
            child: Text(
              session['device_name']?.toString().isNotEmpty == true
                  ? session['device_name'].toString()
                  : platform,
              style: const TextStyle(fontWeight: FontWeight.w600),
            ),
          ),
          if (isCurrent)
            Text(
              'Current',
              style: TextStyle(
                color: theme.colorScheme.primary,
                fontSize: 12,
                fontWeight: FontWeight.w700,
              ),
            ),
        ],
      ),
      subtitle: Text(
        '$platform\nLogin time $loginTime\nLast active $lastUsed${ipAddress == null ? '' : '\nIP $ipAddress'}',
        style: const TextStyle(fontSize: 12),
      ),
      isThreeLine: true,
      trailing: isCurrent
          ? null
          : IconButton(
              tooltip: 'Revoke session',
              icon: Icon(Icons.logout, color: theme.colorScheme.error),
              onPressed: () => _revokeSession(session),
            ),
    );
  }

  Widget _historyTile(Map<String, dynamic> entry) {
    final theme = Theme.of(context);
    final isCurrent = entry['is_current'] == true;
    final platform = _platformLabel(entry);

    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      leading: _iconBox(theme, _platformIcon(entry)),
      title: Text(
        isCurrent ? 'Current login' : platform,
        style: const TextStyle(fontWeight: FontWeight.w600),
      ),
      subtitle: Text(
        '$platform\nLogin time ${_formatDate(entry['created_at'])}',
        style: const TextStyle(fontSize: 12),
      ),
      isThreeLine: true,
    );
  }

  Widget _emptyTile(ThemeData theme, IconData icon, String text) {
    return ListTile(
      contentPadding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      leading: _iconBox(theme, icon),
      title: Text(text),
    );
  }

  Widget _iconBox(ThemeData theme, IconData icon) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Icon(icon, color: theme.colorScheme.primary),
    );
  }

  String _formatDate(dynamic value) {
    if (value == null || value.toString().isEmpty) {
      return 'Never';
    }

    final date = DateTime.tryParse(value.toString());
    if (date == null) {
      return value.toString();
    }

    final local = date.toLocal();
    final month = local.month.toString().padLeft(2, '0');
    final day = local.day.toString().padLeft(2, '0');
    final hour = local.hour.toString().padLeft(2, '0');
    final minute = local.minute.toString().padLeft(2, '0');

    return '${local.year}-$month-$day $hour:$minute';
  }

  IconData _platformIcon(Map<String, dynamic> session) {
    final platform = session['platform']?.toString().toLowerCase() ?? '';

    if (platform.contains('android')) {
      return Icons.android;
    }
    if (platform.contains('ios')) {
      return Icons.phone_iphone;
    }
    if (platform.contains('windows') || platform.contains('linux') || platform.contains('macos')) {
      return Icons.computer;
    }

    return Icons.devices;
  }

  String _platformLabel(Map<String, dynamic> session) {
    final platform = session['platform']?.toString();
    final version = session['platform_version']?.toString();

    final platformText = platform == null || platform.isEmpty
        ? 'Unknown device'
        : platform[0].toUpperCase() + platform.substring(1);

    if (version == null || version.isEmpty) {
      return platformText;
    }

    return '$platformText - $version';
  }
}
