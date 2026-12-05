import 'package:file_picker/file_picker.dart';
import 'package:flutter/foundation.dart';
import 'package:ftm_flutter/models/selected_files_state.dart';
import 'package:ftm_flutter/models/file_tag.dart';
import 'package:ftm_flutter/repos/driver.dart';

class AddViewModel extends ChangeNotifier {
  SelectedFilesState selectedFilesState;
  DriverRepo driverRepo;

  AddViewModel({
    required this.selectedFilesState,
    required this.driverRepo,
  }) : super() {
    selectedFilesState.addListener(notifyListeners);
  }

  List<String> _chosenTags = [];
  List<String> get chosenTags => _chosenTags;
  List<FileTag> get selectedFiles => selectedFilesState.selectedFiles;

  Future<void> onPressAdd() async {
    final dd = await driverRepo.getCurrentDriver();

    final fts = selectedFilesState.selectedFiles.map(
      (e) => FileTag(
        e.fileName,
        {...e.tags, ...chosenTags}.toList(),
        e.path,
      ),
    );

    await driverRepo.insertFileTags(dd, fts);
  }

  void addChosenTag(String e) {
    _chosenTags.add(e);

    notifyListeners();
  }

  void removeChosenTag(String e) {
    _chosenTags = _chosenTags.where((element) => element != e).toList();

    notifyListeners();
  }

  void changeSelectedFile(FileTag oldFT, FileTag newFT) {
    selectedFilesState.changeFile(oldFT, newFT);
  }

  void removeSelectedFile(FileTag e) {
    selectedFilesState.remove(e);
  }

  void addSelectedFile(List<PlatformFile> result) {
    selectedFilesState.addFilePick(result);
  }

  @override
  void dispose() {
    selectedFilesState.removeListener(notifyListeners);
    super.dispose();
  }
}
