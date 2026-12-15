import 'dart:async';
import 'dart:convert';
import 'package:dartssh2/dartssh2.dart';
import 'package:test/test.dart';
import 'ssh_test_utils.dart';

void main() {
  test(
    'SSH client reuse MOTD behavior (requires SSH server)',
    () async {
      await _runTest();
    },
    skip: !shouldRunSSHIntegrationTests
        ? 'Set ENABLE_SSH_INTEGRATION_TESTS=1 to run SSH integration tests'
        : null,
  );
}

Future<void> _runTest() async {
  final socket = await SSHSocket.connect(
    sshTestHost,
    22,
    timeout: const Duration(seconds: 5),
  );
  final client = SSHClient(
    socket,
    username: sshTestUser,
    identities: await loadTestIdentities(),
  );

  try {
    // Test 1: PTY FIRST
    final session1 = await client.shell(pty: const SSHPtyConfig(type: 'xterm'));
    final out1 = StringBuffer();
    final sub1 = session1.stdout
        .cast<List<int>>()
        .transform(utf8.decoder)
        .listen(out1.write);
    await Future<void>.delayed(const Duration(seconds: 5));
    await sub1.cancel();
    session1.close();
    final fullOut1 = out1.toString();

    // Test 2: Non-PTY SECOND (on same client)
    final session2 = await client.shell();
    final out2 = StringBuffer();
    final sub2 = session2.stdout
        .cast<List<int>>()
        .transform(utf8.decoder)
        .listen(out2.write);
    await Future<void>.delayed(const Duration(seconds: 5));
    await sub2.cancel();
    session2.close();
    final fullOut2 = out2.toString();

    // Verify: First channel gets MOTD, second doesn't
    expect(
      fullOut1.length,
      greaterThan(1000),
      reason: 'First channel should have full MOTD',
    );
    expect(
      fullOut2.length,
      lessThan(500),
      reason: 'Second channel on same client gets truncated',
    );
  } finally {
    await client.close();
    await socket.close();
  }
}
