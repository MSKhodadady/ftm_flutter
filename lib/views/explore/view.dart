import 'package:material_ui/material_ui.dart';
import 'package:ftm_flutter/icon/zicon_outline_icons.dart';
import 'package:ftm_flutter/views/explore/model.dart';
import 'package:ftm_flutter/widget/add_tag_files.dart';
import 'package:ftm_flutter/widget/edit_file_tag.dart';
import 'package:ftm_flutter/widget/file_tag_row.dart';
import 'package:ftm_flutter/widget/tag_autocomplete/tag_autocomplete.dart';
import 'package:ftm_flutter/widget/yes_no_dialog.dart';
import 'package:provider/provider.dart';

class ExploreView extends StatefulWidget {
  const ExploreView({super.key});

  @override
  State<ExploreView> createState() => _ExploreViewState();
}

class _ExploreViewState extends State<ExploreView> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((timeStamp) {
      final vm = context.read<ExploreViewModel>();
      vm.refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<ExploreViewModel>();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
        onPressed: () async {
          vm.refresh();
        },
        mini: true,
        child: const Icon(Icons.refresh),
      ),
      appBar: vm.selectedFiles.isEmpty
          ? null
          : AppBar(
              leadingWidth: 200,
              leading: Container(
                margin: const EdgeInsets.only(left: 5),
                child: Row(
                  children: [
                    TextButton(
                      onPressed: () => vm.selectDeselectAll(),
                      child: Text(
                        vm.allSelected ? "Select All" : "Deselect All",
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () async {
                    final newTags = await showDialog<List<String>>(
                      context: context,
                      builder: (context) => const AddTagFiles(),
                    );

                    vm.addTags(newTags);
                  },
                  child: const Text("Add Tag"),
                ),
                TextButton(
                  onPressed: () async {
                    final res = await showDialog<bool?>(
                      context: context,
                      builder: (context) =>
                          const YesNoDialog(quest: "Move to Trash?"),
                    );

                    if (res == true) {
                      vm.moveToTrash();
                    }
                  },
                  child: const Text("Trash"),
                ),
              ],
            ),
      body: ListView(
        children: [
          //: tag chooser
          vm.selectedFiles.isEmpty
              ? Container(
                  padding: const EdgeInsets.all(10),
                  child: TagAutocomplete(
                    onSubmitted: (tag) {
                      vm.onAddTags(tag);
                    },
                    chosenTags: vm.chosenTags,
                  ),
                )
              : const SizedBox.shrink(),
          //: chosen tags
          AnimatedSize(
            duration: const Duration(milliseconds: 500),
            child: SizedBox(
              height: vm.chosenTags.isEmpty ? 0 : 40,
              child: ListView(
                scrollDirection: Axis.horizontal,
                children: vm.chosenTags
                    .map(
                      (e) => Container(
                        padding: const EdgeInsets.only(left: 5),
                        child: Chip(
                          label: Text(e),
                          color: WidgetStatePropertyAll(
                            Theme.of(context).colorScheme.secondary,
                          ),
                          side: const BorderSide(color: Colors.transparent),
                          onDeleted: () {
                            vm.removeTag(e);
                          },
                          visualDensity: VisualDensity.compact,
                        ),
                      ),
                    )
                    .toList(),
              ),
            ),
          ),
          //: fileTags
          vm.files != null
              ? Container(
                  margin: const EdgeInsets.only(bottom: 100),
                  child: Column(
                    children: vm.files!
                        .map(
                          (e) => FileTagRow(
                            ft: e,
                            onTagClick: (tag) => vm.onAddTags(tag),
                            actions: [
                              IconButton(
                                icon: const Icon(ZiconOutline.pen),
                                onPressed: () async {
                                  var k = await showDialog<ActionResult>(
                                    context: context,
                                    builder: (context) {
                                      return EditFileTag(
                                        oldFileTag: e,
                                        isImport: false,
                                      );
                                    },
                                  );

                                  if (k is Changed) {
                                    await vm.changeTagsOfFile(e, k.newFileTag);
                                  }
                                },
                              ),
                            ],
                            isSelected: vm.selectedFiles.isEmpty
                                ? null
                                : vm.selectedFiles.any(
                                    (element) => element.equals(e),
                                  ),
                            onSelect: (isAdded) => vm.onSelectFile(isAdded, e),
                          ),
                        )
                        .toList(),
                  ),
                )
              : const Text("No Data"),
        ],
      ),
    );
  }
}
