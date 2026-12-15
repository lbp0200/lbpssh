import 'dart:async';
import 'dart:convert';
import 'package:dartssh2/dartssh2.dart';
import 'package:test/test.dart';
import 'ssh_test_utils.dart';

void main() {
  test(
    'Pre-exec consumes MOTD (requires SSH server)',
    () async {
      await _runTest();
    },
    skip: !shouldRunSSHIntegrationTests
        ? 'Set ENABLE_SSH_INTEGRATION_TESTS=1 to run SSH integration tests'
        : null,
  );
}

Future<void> _runTest() async {
  await _testShellOnly();
  await _testWithPreExec();
}

Future<void> _testShellOnly() async {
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
    final session = await client.shell(pty: const SSHPtyConfig(type: 'xterm'));
    final out = StringBuffer();
    session.stdout.cast<List<int>>().transform(utf8.decoder).listen(out.write);
    await Future<void>.delayed(const Duration(seconds: 5));
    session.close();

    final full = out.toString();
    expect(
      full.length,
      greaterThan(100),
      reason: 'Shell-only should get substantial MOTD',
    );
  } finally {
    await client.close();
    await socket.close();
  }
}

Future<void> _testWithPreExec() async {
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
    // Run pre-shell commands to consume MOTD
    final shellSession = await client.execute(r'echo $SHELL');
    await shellSession.stdout.drain<void>();
    shellSession.close();

    final pwdSession = await client.execute('pwd');
    await pwdSession.stdout.drain<void>();
    pwdSession.close();

    // Now create shell — MOTD should be truncated
    final session = await client.shell(pty: const SSHPtyConfig(type: 'xterm'));
    final out = StringBuffer();
    session.stdout.cast<List<int>>().transform(utf8.decoder).listen(out.write);
    await Future<void>.delayed(const Duration(seconds: 5));
    session.close();

    final full = out.toString();
    expect(full.length, lessThan(500), reason: 'Pre-exec should consume MOTD');
  } finally {
    await client.close();
    await socket.close();
  }
}
