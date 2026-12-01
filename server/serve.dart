// Small local API for the Manager app. Uses only dart: libraries, so from the
// project folder it runs with:
//
//   dart run server/serve.dart
//
// Data is kept in memory and resets when the server stops. Each user gets
// their own copy of the sample data. Users come from server/users.json
// (ignored by git), or from users.example.json if that file doesn't exist.

import 'dart:convert';
import 'dart:io';
import 'dart:math';

Future<void> main() async {
  final port = int.tryParse(Platform.environment['PORT'] ?? '') ?? 8080;
  final api = _Api(await _loadUsers());

  // Loopback only, so Windows doesn't ask about the firewall.
  // The Android emulator still reaches it at 10.0.2.2.
  final HttpServer server;
  try {
    server = await HttpServer.bind(InternetAddress.loopbackIPv4, port);
  } on SocketException {
    // Usually the server from an earlier F5 in VS Code is still running.
    // Same "running on" text, so VS Code goes ahead and starts the app.
    stdout.writeln(
      'Manager API running on http://127.0.0.1:$port '
      '(port already in use, keeping the server that is already there)',
    );
    return;
  }
  stdout.writeln('Manager API running on http://127.0.0.1:$port');

  await for (final request in server) {
    await api.handle(request);
  }
}

class _User {
  _User(this.id, this.username, this.password, this.displayName);

  final String id;
  final String username;
  final String password;
  final String displayName;

  Map<String, Object?> toJson() {
    return {'id': id, 'username': username, 'displayName': displayName};
  }
}

Future<Map<String, _User>> _loadUsers() async {
  var file = File.fromUri(Platform.script.resolve('users.json'));
  if (!file.existsSync()) {
    stdout.writeln('No server/users.json, using users.example.json');
    file = File.fromUri(Platform.script.resolve('users.example.json'));
  }
  final list = jsonDecode(await file.readAsString()) as List<dynamic>;
  return {
    for (final item in list.cast<Map<String, dynamic>>())
      item['username'] as String: _User(
        item['id'] as String,
        item['username'] as String,
        item['password'] as String,
        item['displayName'] as String,
      ),
  };
}

class _Api {
  _Api(this._users);

  final Map<String, _User> _users;
  // token -> username. Lost on restart, so the app has to log in again.
  final _sessions = <String, String>{};
  final _transactions = <String, List<Map<String, Object?>>>{};
  // "username/transactionId" -> receipt photo
  final _receipts = <String, _Receipt>{};
  final _random = Random.secure();
  var _nextId = 1;

  Future<void> handle(HttpRequest request) async {
    final response = request.response;
    // CORS, otherwise the app in Chrome can't call us
    response.headers
      ..set('Access-Control-Allow-Origin', '*')
      ..set('Access-Control-Allow-Methods', 'GET, POST, PUT, DELETE, OPTIONS')
      ..set(
        'Access-Control-Allow-Headers',
        'Authorization, Content-Type, Accept',
      );

    try {
      if (request.method == 'OPTIONS') {
        response.statusCode = HttpStatus.noContent;
      } else {
        await _route(request);
      }
    } on FormatException catch (e) {
      _send(response, HttpStatus.badRequest, {'error': e.message});
    } catch (e) {
      stderr.writeln('Error: $e');
      _send(response, HttpStatus.internalServerError, {
        'error': 'Server error',
      });
    }
    await response.close();
    stdout.writeln(
      '${request.method} ${request.uri.path} -> ${response.statusCode}',
    );
  }

  Future<void> _route(HttpRequest request) async {
    final response = request.response;
    final segments = request.uri.pathSegments;

    if (request.method == 'POST' && segments.join('/') == 'login') {
      return _login(request);
    }

    final username = _sessions[_tokenOf(request)];
    if (username == null) {
      _send(response, HttpStatus.unauthorized, {'error': 'Not signed in'});
      return;
    }

    switch ((request.method, segments)) {
      case ('POST', ['logout']):
        _sessions.remove(_tokenOf(request));
        response.statusCode = HttpStatus.noContent;
      case ('GET', ['transactions']):
        _send(response, HttpStatus.ok, _transactionsOf(username));
      case ('POST', ['transactions']):
        await _create(request, username);
      case ('PUT', ['transactions', final id]):
        await _update(request, username, id);
      case ('DELETE', ['transactions', final id]):
        _transactionsOf(username).removeWhere((t) => t['id'] == id);
        _receipts.remove('$username/$id');
        response.statusCode = HttpStatus.noContent;
      case ('PUT', ['transactions', final id, 'receipt']):
        await _saveReceipt(request, username, id);
      case ('GET', ['transactions', final id, 'receipt']):
        _sendReceipt(response, _receipts['$username/$id']);
      case ('GET', ['budgets']):
        _send(response, HttpStatus.ok, _sampleBudgets);
      default:
        _send(response, HttpStatus.notFound, {'error': 'Not found'});
    }
  }

  Future<void> _saveReceipt(
    HttpRequest request,
    String username,
    String id,
  ) async {
    final exists = _transactionsOf(username).any((t) => t['id'] == id);
    if (!exists) {
      _send(request.response, HttpStatus.notFound, {'error': 'Not found'});
      return;
    }
    final bytes = <int>[];
    await for (final chunk in request) {
      bytes.addAll(chunk);
      // A phone photo after resizing in the app is far below this
      if (bytes.length > _maxReceiptBytes) {
        _send(request.response, HttpStatus.requestEntityTooLarge, {
          'error': 'Photo too large',
        });
        return;
      }
    }
    final type = request.headers.contentType;
    if (bytes.isEmpty || type == null || type.primaryType != 'image') {
      throw const FormatException('Expected an image');
    }
    _receipts['$username/$id'] = _Receipt(bytes, type.mimeType);
    request.response.statusCode = HttpStatus.noContent;
  }

  void _sendReceipt(HttpResponse response, _Receipt? receipt) {
    if (receipt == null) {
      _send(response, HttpStatus.notFound, {'error': 'No receipt'});
      return;
    }
    response
      ..statusCode = HttpStatus.ok
      ..headers.contentType = ContentType.parse(receipt.contentType)
      ..add(receipt.bytes);
  }

  Future<void> _create(HttpRequest request, String username) async {
    final body = _validTransaction(await _readBody(request));
    final saved = {...body, 'id': 'tx-${_nextId++}'};
    _transactionsOf(username).add(saved);
    _send(request.response, HttpStatus.created, saved);
  }

  Future<void> _update(HttpRequest request, String username, String id) async {
    final list = _transactionsOf(username);
    final index = list.indexWhere((t) => t['id'] == id);
    if (index == -1) {
      _send(request.response, HttpStatus.notFound, {'error': 'Not found'});
      return;
    }
    final body = _validTransaction(await _readBody(request));
    final saved = {...body, 'id': id};
    list[index] = saved;
    _send(request.response, HttpStatus.ok, saved);
  }

  Future<void> _login(HttpRequest request) async {
    final body = await _readBody(request);
    final user = _users[body['username']];
    if (user == null || user.password != body['password']) {
      _send(request.response, HttpStatus.unauthorized, {
        'error': 'Wrong username or password',
      });
      return;
    }
    final bytes = List<int>.generate(32, (_) => _random.nextInt(256));
    final token = base64Url.encode(bytes);
    _sessions[token] = user.username;
    _send(request.response, HttpStatus.ok, {
      'token': token,
      'user': user.toJson(),
    });
  }

  String? _tokenOf(HttpRequest request) {
    final header = request.headers.value(HttpHeaders.authorizationHeader);
    if (header == null || !header.startsWith('Bearer ')) {
      return null;
    }
    return header.substring('Bearer '.length);
  }

  List<Map<String, Object?>> _transactionsOf(String username) {
    return _transactions.putIfAbsent(
      username,
      () => [for (final t in _sampleTransactions) {...t}],
    );
  }

  Future<Map<String, dynamic>> _readBody(HttpRequest request) async {
    final json = jsonDecode(await utf8.decodeStream(request));
    if (json is! Map<String, dynamic>) {
      throw const FormatException('Expected a JSON object');
    }
    return json;
  }

  // The app validates too, but never trust the client
  Map<String, Object?> _validTransaction(Map<String, dynamic> json) {
    final title = json['title'];
    final amount = json['amount'];
    final type = json['type'];
    final category = json['category'];
    final date = json['date'];
    final note = json['note'];
    if (title is! String || title.trim().isEmpty) {
      throw const FormatException('title is required');
    }
    if (amount is! num || amount <= 0) {
      throw const FormatException('amount must be a positive number');
    }
    if (type != 'income' && type != 'expense') {
      throw const FormatException('type must be income or expense');
    }
    if (category is! String || date is! String) {
      throw const FormatException('category and date are required');
    }
    DateTime.parse(date);
    return {
      'title': title.trim(),
      'amount': amount,
      'type': type,
      'category': category,
      'date': date,
      if (note is String) 'note': note,
    };
  }

  void _send(HttpResponse response, int status, Object body) {
    response
      ..statusCode = status
      ..headers.contentType = ContentType.json
      ..write(jsonEncode(body));
  }
}

const _maxReceiptBytes = 5 * 1024 * 1024;

class _Receipt {
  _Receipt(this.bytes, this.contentType);

  final List<int> bytes;
  final String contentType;
}

const _sampleBudgets = [
  {'id': 'b-1', 'category': 'groceries', 'limit': 300},
  {'id': 'b-2', 'category': 'eatingOut', 'limit': 60},
  {'id': 'b-3', 'category': 'transport', 'limit': 100},
  {'id': 'b-4', 'category': 'shopping', 'limit': 200},
  {'id': 'b-5', 'category': 'bills', 'limit': 150},
  {'id': 'b-6', 'category': 'entertainment', 'limit': 80},
];

// Same as FakeTransactionRepository, so both modes start from $5,240.50
const _sampleTransactions = [
  {
    'id': 'tx-a1',
    'title': 'Opening balance',
    'amount': 3703.29,
    'type': 'income',
    'category': 'other',
    'date': '2026-10-01',
  },
  {
    'id': 'tx-a2',
    'title': 'Paycheck',
    'amount': 2000,
    'type': 'income',
    'category': 'salary',
    'date': '2026-10-02',
  },
  {
    'id': 'tx-a3',
    'title': 'Electric Bill',
    'amount': 85,
    'type': 'expense',
    'category': 'bills',
    'date': '2026-10-04',
  },
  {
    'id': 'tx-a4',
    'title': 'Gym Membership',
    'amount': 50,
    'type': 'expense',
    'category': 'health',
    'date': '2026-10-06',
  },
  {
    'id': 'tx-a5',
    'title': 'Streaming Service',
    'amount': 15.99,
    'type': 'expense',
    'category': 'subscriptions',
    'date': '2026-10-08',
  },
  {
    'id': 'tx-a6',
    'title': 'Clothing',
    'amount': 120,
    'type': 'expense',
    'category': 'shopping',
    'date': '2026-10-12',
  },
  {
    'id': 'tx-a7',
    'title': 'Pet Food',
    'amount': 40,
    'type': 'expense',
    'category': 'pets',
    'date': '2026-10-15',
  },
  {
    'id': 'tx-a8',
    'title': 'Venmo Transfer',
    'amount': 25,
    'type': 'income',
    'category': 'other',
    'date': '2026-10-18',
  },
  {
    'id': 'tx-a9',
    'title': 'Movie Tickets',
    'amount': 30,
    'type': 'expense',
    'category': 'entertainment',
    'date': '2026-10-21',
  },
  {
    'id': 'tx-a10',
    'title': 'Restaurant',
    'amount': 62.3,
    'type': 'expense',
    'category': 'eatingOut',
    'date': '2026-10-24',
  },
  {
    'id': 'tx-a11',
    'title': 'Gas',
    'amount': 35,
    'type': 'expense',
    'category': 'transport',
    'date': '2026-10-27',
  },
  {
    'id': 'tx-a12',
    'title': 'Coffee',
    'amount': 4.5,
    'type': 'expense',
    'category': 'eatingOut',
    'date': '2026-10-29',
  },
  {
    'id': 'tx-a13',
    'title': 'Groceries',
    'amount': 45,
    'type': 'expense',
    'category': 'groceries',
    'date': '2026-10-30',
  },
];
