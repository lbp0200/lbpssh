import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:dartssh2/dartssh2.dart';
import 'package:test/test.dart';
import 'ssh_test_utils.dart';

void main() {
  test(
    'Direct SSH connection (requires SSH server)',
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
  SSHClient? client;
  SSHSession? session;

  try {
    final identities = await loadTestIdentities();
    if (identities.isEmpty) {
      fail('No SSH identities found');
    }

    client = SSHClient(
      socket,
      username: sshTestUser,
      identities: identities,
      keepAliveInterval: const Duration(seconds: 30),
    );

    session = await client.shell(pty: const SSHPtyConfig(type: 'xterm'));

    final output = StringBuffer();
    session.stdout.cast<List<int>>().transform(utf8.decoder).listen((data) {
      output.write(data);
    }, onError: (Object e) => stderr.writeln('STDOUT ERROR: $e'));

    // Wait for welcome banner
    await Future<void>.delayed(const Duration(seconds: 6));

    final full = output.toString();
    final lines = full.split('\n');

    expect(
      full.length,
      greaterThan(1000),
      reason: 'Should have substantial output',
    );
    expect(lines.length, greaterThan(20), reason: 'Should have many lines');
    expect(full.contains('Linux'), isTrue, reason: 'Should contain Linux info');
    expect(
      full.contains('Last login:'),
      isTrue,
      reason: 'Should have login marker',
    );
  } finally {
    session?.close();
    await client?.close();
    await socket.close();
  }
}
