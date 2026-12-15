import 'dart:async';
import 'dart:convert';
import 'package:dartssh2/dartssh2.dart';
import 'package:test/test.dart';
import 'ssh_test_utils.dart';

void main() {
  test(
    'PTY vs NON-PTY comparison (requires SSH server)',
    () async {
      await _runComparison();
    },
    skip: !shouldRunSSHIntegrationTests
        ? 'Set ENABLE_SSH_INTEGRATION_TESTS=1 to run SSH integration tests'
        : null,
  );
}

Future<void> _runComparison() async {
  final identities = await loadTestIdentities();

  // Test 1: shell without PTY
  final socket1 = await SSHSocket.connect(
    sshTestHost,
    22,
    timeout: const Duration(seconds: 5),
  );
  final client1 = SSHClient(
    socket1,
    username: sshTestUser,
    identities: identities,
  );

  try {
    final session1 = await client1.shell();
    final out1 = StringBuffer();
    final sub1 = session1.stdout
        .cast<List<int>>()
        .transform(utf8.decoder)
        .listen(out1.write);
    await Future<void>.delayed(const Duration(seconds: 5));
    await sub1.cancel();
    session1.close();

    final fullOut1 = out1.toString();
    expect(
      fullOut1.split('\n').length,
      greaterThan(5),
      reason: 'Non-PTY should have full banner',
    );
  } finally {
    await client1.close();
    await socket1.close();
  }

  // Test 2: shell with PTY — fresh connection
  final socket2 = await SSHSocket.connect(
    sshTestHost,
    22,
    timeout: const Duration(seconds: 5),
  );
  final client2 = SSHClient(
    socket2,
    username: sshTestUser,
    identities: identities,
  );

  try {
    final session2 = await client2.shell(
      pty: const SSHPtyConfig(type: 'xterm'),
    );
    final out2 = StringBuffer();
    final sub2 = session2.stdout
        .cast<List<int>>()
        .transform(utf8.decoder)
        .listen(out2.write);
    await Future<void>.delayed(const Duration(seconds: 5));
    await sub2.cancel();
    session2.close();

    final fullOut2 = out2.toString();
    expect(
      fullOut2.split('\n').length,
      greaterThan(5),
      reason: 'PTY should have full banner',
    );
    expect(
      fullOut2.length,
      greaterThan(1000),
      reason: 'PTY output should be substantial',
    );
  } finally {
    await client2.close();
    await socket2.close();
  }
}
