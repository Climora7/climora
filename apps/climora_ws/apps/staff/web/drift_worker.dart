import 'package:drift/wasm.dart';

// يُبنى إلى web/drift_worker.js بالأمر:
//   dart compile js -O4 web/drift_worker.dart -o web/drift_worker.js
void main() => WasmDatabase.workerMainForOpen();
