import 'package:file_picker/file_picker.dart';
import 'package:ftm_flutter/util/io.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ftm_flutter/icon/zicon_outline_icons.dart';
import 'package:ftm_flutter/views/add/model.dart';
import 'package:ftm_flutter/widget/chosen_tag_list.dart';
import 'package:ftm_flutter/widget/edit_file_tag.dart';
import 'package:ftm_flutter/widget/file_tag_row.dart';
import 'package:ftm_flutter/widget/tag_autocomplete/tag_autocomplete.dart';
import 'package:provider/provider.dart';

class AddPage extends StatelessWidget {
  const AddPage({
    super.key,
  });

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AddViewModel>();

    return Scaffold(
      floatingActionButton: FloatingActionButton(
          //: done selecting
          onPressed: () async {
            await vm.onPressAdd();
            if (context.mounted) {
              Navigator.pushNamed(context, '/explore');
            }
          },
          child: const Icon(Icons.add)),
      body: Container(
        margin: const EdgeInsets.only(bottom: 100),
        child: ListView(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              child: TagAutocomplete(
                title: "Choose tags for all selected files",
                chosenTags: vm.chosenTags,
                onSubmitted: (e) {
                  vm.addChosenTag(e);
                },
              ),
            ),
            //: tag list
            ChosenTagList(
                chosenTags: vm.chosenTags,
                onDeleted: (e) {
                  vm.removeChosenTag(e);
                }),
            //: selected files
            Column(
              children: vm.selectedFiles
                  .map((e) => FileTagRow(
                        ft: e,
                        onTagClick: (s) {},
                        actions: [
                          IconButton(
                            icon: const Icon(ZiconOutline.pen),
                            onPressed: () async {
                              var k = await showDialog<ActionResult>(
                                  context: context,
                                  builder: (context) {
                                    return EditFileTag(
                                      oldFileTag: e,
                                      isImport: true,
                                    );
                                  });

                              if (k is Changed) {
                                vm.changeSelectedFile(e, k.newFileTag);
                              }
                            },
                          ),
                          IconButton(
                            onPressed: () {
                              vm.removeSelectedFile(e);
                            },
                            icon: const Icon(ZiconOutline.trash),
                          )
                        ],
                      ))
                  .toList(),
            ),
            Container(
              margin: const EdgeInsets.all(10),
              child: OutlinedButton(
                style: ButtonStyle(
                    side: WidgetStateProperty.all(BorderSide(
                        color: Theme.of(context).colorScheme.secondary))),
                onPressed: () async {
                  if (isDesktop()) {
                    var result = await FilePicker.pickFiles();
                    vm.addSelectedFile(result);
                  } else {
                    Navigator.pushNamed(context, '/select-files');
                  }
                },
                child: Text(
                  "Add more Files ...",
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.onSecondary,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
