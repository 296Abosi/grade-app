import 'dart:io';

void main() {
  print('==============================');
  print('   Grade Calculator Startup   ');
  print('==============================');
  print('Choose a mode:');
  print('1. Console Mode');
  print('2. GUI Mode');
  stdout.write('Enter choice (1 or 2): ');

  final choice = stdin.readLineSync();

  if (choice == '1') {
    print('\nLaunching Console Mode...');
    Process.run('dart', ['run', 'bin/console_mode.dart']).then((result) {
      stdout.write(result.stdout);
      stderr.write(result.stderr);
    });
  } else if (choice == '2') {
    print('\nLaunching GUI Mode...');
    Process.run('dart', ['run', 'bin/gui_mode.dart']).then((result) {
      stdout.write(result.stdout);
      stderr.write(result.stderr);
    });
  } else {
    print('Invalid choice. Exiting.');
  }
}