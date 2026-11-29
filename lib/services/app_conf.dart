import 'dart:async';
import 'package:ftm_flutter/util/io.dart';
import 'dart:convert';
import 'dart:io';
import 'package:ftm_flutter/models/app_conf.dart';
import 'package:ftm_flutter/models/driver.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:synchronized/synchronized.dart';

const _desktopAppConfDir = '.ftm'; //: for windows, linux, mac os
const _mainConfFileName = 'app-conf.json';

abstract interface class OnAppConfChange {
  void onAppChange(AppConf ac);
}

class AppConfService {
  final List<OnAppConfChange> _listeners = [];
  AppConf? _current;
  final _readAppConfLock = Lock();

  void subscribeToChanges(OnAppConfChange item) {
    _listeners.add(item);
  }

  void unsubscribe(OnAppConfChange value) {
    _listeners.remove(value);
  }

  static Future<String> _getMainConfPath() async {
    if (isDesktop()) {
      return p.join(getHomePath(), _desktopAppConfDir, _mainConfFileName);
    } else {
      final supportDir = await getApplicationSupportDirectory();
      return p.join(
        supportDir.path,
        _mainConfFileName,
      );
    }
  }

  Future<AppConf> readAppConf({bool force = false}) async {
    return _readAppConfLock.synchronized(() async {
      if (_current == null || force) {
        final mainConfPath = await _getMainConfPath();
        final mainConfFile = File(mainConfPath);

        AppConf mc;
        if (!mainConfFile.existsSync()) {
          await mainConfFile.parent.create(recursive: true);
          mc = AppConf.appStarter();
        } else {
          mc = AppConf.fromJson(await mainConfFile.readAsString());
        }

        _current = mc;
        await _writeAndNotify(mc);
      }

      return _current!;
    });
  }

  Future<void> _writeAndNotify(AppConf newAc) async {
    final path = await _getMainConfPath();
    final mainConfFile = File(path);
    await mainConfFile.writeAsString(jsonEncode(newAc.toMap()));

    _current = newAc;

    //: NOTIFY
    for (var e in _listeners) {
      e.onAppChange(newAc);
    }
  }

  Future<AppConf> addDriver(Driver newDriver) async {
    final ac = await readAppConf();

    if (ac.drivers.any(
      (element) =>
          element.name == newDriver.name || element.path == newDriver.path,
    )) {
      throw DriverExistsException(
          sameName: ac.drivers.any(
            (element) => element.name == newDriver.name,
          ),
          samePath: ac.drivers.any(
            (element) => element.path == newDriver.path,
          ));
    }

    final newAC = AppConf([...ac.drivers, newDriver], ac.currentDriver);

    _writeAndNotify(newAC);

    return newAC;
  }

  Future<AppConf> renameDriver(String driverName, String newName) async {
    final ac = await readAppConf();

    final neoDs = ac.drivers
        .map(
          (e) => e.name == driverName
              ? Driver(name: newName, path: e.path, type: e.type)
              : e,
        )
        .toList();

    var newAc = AppConf(
      neoDs,
      ac.currentDriver == driverName ? newName : ac.currentDriver,
    );

    _writeAndNotify(newAc);

    return newAc;
  }

  Future<AppConf> deleteDriver(String driverName) async {
    final ac = await readAppConf();

    if (ac.drivers.length < 2) {
      throw Exception("one-driver");
    }

    if (ac.currentDriver == driverName) {
      throw Exception("current");
    }

    var neoDs =
        ac.drivers.where((element) => element.name != driverName).toList();

    var newAc = AppConf(neoDs, ac.currentDriver);
    _writeAndNotify(newAc);

    return newAc;
  }

  Future<AppConf> setCurrentDriver(String driverName) async {
    final ac = await readAppConf();

    if (!ac.drivers.any((element) => element.name == driverName)) {
      throw DriverNotFoundException();
    }

    var newAc = AppConf(ac.drivers, driverName);
    _writeAndNotify(newAc);

    return newAc;
  }
}

class DriverExistsException extends Error {
  final bool sameName;
  final bool samePath;

  DriverExistsException({required this.sameName, required this.samePath});
}

class DriverNotFoundException extends Error {}
